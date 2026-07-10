#!/usr/bin/env bash
# Codex Enterprise Framework installer
# Usage:
#   bash scripts/setup.sh
#   bash scripts/setup.sh --project /path/to/project
#   bash scripts/setup.sh --no-global --project /path/to/project
#   bash scripts/setup.sh --target /tmp/codex-home --project /tmp/project

set -euo pipefail

FRAMEWORK_DIR="$(cd "$(dirname "$0")/.." && pwd)"
CODEX_DIR="$HOME/.codex"
PROJECT_DIR=""
INSTALL_GLOBAL=1
UNINSTALL=0
ASSUME_YES=0

usage() {
    cat <<'EOF'
Codex Enterprise Framework installer

Options:
  --project PATH   Install project rules and AI entry files into a project.
  --target PATH    Install global Codex rules into PATH instead of ~/.codex.
  --no-global      Skip global rule installation. Requires --project.
  --uninstall      Remove installed framework files.
  --yes            Skip uninstall confirmation.
  -h, --help       Show this help.

Examples:
  bash scripts/setup.sh
  bash scripts/setup.sh --project /path/to/project
  bash scripts/setup.sh --no-global --project /path/to/project
  bash scripts/setup.sh --uninstall --yes
  bash scripts/setup.sh --project /path/to/project --uninstall --yes
EOF
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --project)
            PROJECT_DIR="${2:-}"
            if [ -z "$PROJECT_DIR" ]; then
                echo "ERROR: --project requires a path" >&2
                exit 1
            fi
            shift 2
            ;;
        --target)
            CODEX_DIR="${2:-}"
            if [ -z "$CODEX_DIR" ]; then
                echo "ERROR: --target requires a path" >&2
                exit 1
            fi
            shift 2
            ;;
        --no-global)
            INSTALL_GLOBAL=0
            shift
            ;;
        --uninstall)
            UNINSTALL=1
            shift
            ;;
        --yes)
            ASSUME_YES=1
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "ERROR: unknown option: $1" >&2
            usage
            exit 1
            ;;
    esac
done

if [ "$INSTALL_GLOBAL" -eq 0 ] && [ -z "$PROJECT_DIR" ]; then
    echo "ERROR: --no-global requires --project" >&2
    exit 1
fi

timestamp() {
    date +"%Y%m%d-%H%M%S"
}

global_rule_names() {
    echo "AGENTS WORKFLOW LANGUAGE OUTPUT GIT PHP THINKPHP HYPERF DATABASE REDIS RABBITMQ REVIEW PERFORMANCE SECURITY"
}

template_names() {
    echo "design design-extended handoff handoffs-index plan review init-project"
}

confirm_uninstall() {
    local scope="$1"
    if [ "$ASSUME_YES" -eq 1 ]; then
        return 0
    fi

    if [ ! -t 0 ]; then
        echo "ERROR: uninstall requires --yes in non-interactive mode" >&2
        exit 1
    fi

    printf "Uninstall %s files? Type 'yes' to continue: " "$scope"
    local answer
    read -r answer
    if [ "$answer" != "yes" ]; then
        echo "Cancelled."
        exit 0
    fi
}

backup_file() {
    local target="$1"
    if [ ! -f "$target" ]; then
        return 0
    fi

    local backup_root="$CODEX_DIR/backups/$(timestamp)"
    mkdir -p "$backup_root"
    cp "$target" "$backup_root/$(basename "$target")"
}

backup_and_remove_file() {
    local target="$1"
    local backup_dir="$2"

    if [ ! -f "$target" ]; then
        return 0
    fi

    mkdir -p "$backup_dir"
    cp "$target" "$backup_dir/$(basename "$target")"
    rm "$target"
    echo "  REMOVED $target"
}

copy_markdown_files() {
    local source_dir="$1"
    local target_dir="$2"

    mkdir -p "$target_dir"
    for file in "$source_dir"/*.md; do
        local filename
        filename="$(basename "$file")"
        backup_file "$target_dir/$filename"
        cp "$file" "$target_dir/$filename"
        echo "  OK $target_dir/$filename"
    done
}

install_global_rules() {
    echo "Installing global rules into: $CODEX_DIR"
    mkdir -p "$CODEX_DIR/templates"

    copy_markdown_files "$FRAMEWORK_DIR/global" "$CODEX_DIR"
    copy_markdown_files "$FRAMEWORK_DIR/templates" "$CODEX_DIR/templates"

    verify_global_rules
}

uninstall_global_rules() {
    confirm_uninstall "global"

    echo "Uninstalling global rules from: $CODEX_DIR"
    local backup_dir="$CODEX_DIR/backups/$(timestamp)/uninstall-global"

    local name
    for name in $(global_rule_names); do
        backup_and_remove_file "$CODEX_DIR/$name.md" "$backup_dir"
    done

    for name in $(template_names); do
        backup_and_remove_file "$CODEX_DIR/templates/$name.md" "$backup_dir/templates"
    done

    rmdir "$CODEX_DIR/templates" 2>/dev/null || true
    echo "Global uninstall complete. Backup: $backup_dir"
}

install_project_rules() {
    local project="$1"
    local rules_dir="$project/.cursor/rules"
    local project_codex_dir="$project/.codex"

    echo "Installing project rules into: $project"
    mkdir -p "$rules_dir" "$project_codex_dir"
    remove_legacy_project_rules "$project"

    for file in "$FRAMEWORK_DIR/cursor/rules"/*.mdc; do
        local filename
        filename="$(basename "$file")"
        if [ -f "$rules_dir/$filename" ]; then
            local backup_dir="$project/.codex/backups/$(timestamp)"
            mkdir -p "$backup_dir"
            cp "$rules_dir/$filename" "$backup_dir/$filename"
        fi
        cp "$file" "$rules_dir/$filename"
        echo "  OK $rules_dir/$filename"
    done

    if [ ! -f "$project_codex_dir/PROJECT.md" ]; then
        cp "$FRAMEWORK_DIR/examples/PROJECT.md" "$project_codex_dir/PROJECT.example.md"
        echo "  OK $project_codex_dir/PROJECT.example.md"
        echo "  NEXT create $project_codex_dir/PROJECT.md from templates/init-project.md"
    fi

    install_handoff_index "$project"

    verify_project_rules "$project"
}

install_handoff_index() {
    local project="$1"
    local handoff_dir="$project/.codex/handoffs"
    local index_file="$handoff_dir/README.md"

    mkdir -p "$handoff_dir"
    if [ ! -f "$index_file" ]; then
        cp "$FRAMEWORK_DIR/templates/handoffs-index.md" "$index_file"
        echo "  OK $index_file"
    fi
}

remove_legacy_project_rules() {
    local project="$1"
    local rules_dir="$project/.cursor/rules"
    local legacy=(
        00-codex-agent.mdc
        01-project-context.mdc
        02-output-quality.mdc
    )

    for name in "${legacy[@]}"; do
        local target="$rules_dir/$name"
        if [ -f "$target" ]; then
            local backup_dir="$project/.codex/backups/$(timestamp)"
            mkdir -p "$backup_dir"
            cp "$target" "$backup_dir/$name"
            rm "$target"
            echo "  REMOVED legacy $target"
        fi
    done
}

copy_project_adapter() {
    local source="$1"
    local target="$2"
    local project="$3"
    local filename
    filename="$(basename "$target")"

    if [ -f "$target" ]; then
        local backup_dir="$project/.codex/backups/$(timestamp)"
        mkdir -p "$backup_dir"
        cp "$target" "$backup_dir/$filename"
    fi

    cp "$source" "$target"
    echo "  OK $target"
}

install_project_adapters() {
    local project="$1"

    echo "Installing project AI entry files into: $project"
    copy_project_adapter "$FRAMEWORK_DIR/adapters/codex/AGENTS.md" "$project/AGENTS.md" "$project"
    copy_project_adapter "$FRAMEWORK_DIR/adapters/claude/CLAUDE.md" "$project/CLAUDE.md" "$project"
    copy_project_adapter "$FRAMEWORK_DIR/adapters/gemini/GEMINI.md" "$project/GEMINI.md" "$project"
}

uninstall_project_rules() {
    local project="$1"
    confirm_uninstall "project"

    echo "Uninstalling project integration from: $project"
    local backup_dir="$project/.codex/backups/$(timestamp)/uninstall-project"

    backup_and_remove_file "$project/AGENTS.md" "$backup_dir"
    backup_and_remove_file "$project/CLAUDE.md" "$backup_dir"
    backup_and_remove_file "$project/GEMINI.md" "$backup_dir"
    backup_and_remove_file "$project/.cursor/rules/00-codex-enterprise.mdc" "$backup_dir/cursor-rules"
    backup_and_remove_file "$project/.codex/PROJECT.example.md" "$backup_dir/codex"

    rmdir "$project/.cursor/rules" 2>/dev/null || true
    rmdir "$project/.cursor" 2>/dev/null || true

    echo "Project uninstall complete. Backup: $backup_dir"
    echo "Kept user files: .codex/PROJECT.md and .codex/handoffs/"
}

verify_global_rules() {
    local name
    for name in $(global_rule_names); do
        if [ ! -f "$CODEX_DIR/$name.md" ]; then
            echo "ERROR: missing $CODEX_DIR/$name.md" >&2
            exit 1
        fi
    done

    for name in $(template_names); do
        if [ ! -f "$CODEX_DIR/templates/$name.md" ]; then
            echo "ERROR: missing $CODEX_DIR/templates/$name.md" >&2
            exit 1
        fi
    done
}

verify_project_rules() {
    local project="$1"
    local required=(
        00-codex-enterprise.mdc
    )

    for name in "${required[@]}"; do
        if [ ! -f "$project/.cursor/rules/$name" ]; then
            echo "ERROR: missing $project/.cursor/rules/$name" >&2
            exit 1
        fi
    done

    if [ ! -f "$project/.codex/handoffs/README.md" ]; then
        echo "ERROR: missing $project/.codex/handoffs/README.md" >&2
        exit 1
    fi
}

verify_project_adapters() {
    local project="$1"
    local required=(
        AGENTS.md
        CLAUDE.md
        GEMINI.md
    )

    for name in "${required[@]}"; do
        if [ ! -f "$project/$name" ]; then
            echo "ERROR: missing $project/$name" >&2
            exit 1
        fi
    done
}

echo "Codex Enterprise Framework"
echo "Framework: $FRAMEWORK_DIR"

if [ "$UNINSTALL" -eq 1 ]; then
    if [ -n "$PROJECT_DIR" ]; then
        PROJECT_DIR="$(cd "$PROJECT_DIR" && pwd)"
        uninstall_project_rules "$PROJECT_DIR"
    else
        uninstall_global_rules
    fi
    exit 0
fi

if [ "$INSTALL_GLOBAL" -eq 1 ]; then
    install_global_rules
fi

if [ -n "$PROJECT_DIR" ]; then
    mkdir -p "$PROJECT_DIR"
    PROJECT_DIR="$(cd "$PROJECT_DIR" && pwd)"
    install_project_rules "$PROJECT_DIR"
    install_project_adapters "$PROJECT_DIR"
    verify_project_adapters "$PROJECT_DIR"
fi

echo ""
echo "Install complete."
echo ""
echo "Next steps:"
echo "  1. Open your business project in Codex, Cursor, Claude Code, or Gemini CLI."
echo "  2. Ensure .codex/PROJECT.md exists."
echo "  3. Ask: 先读取 ~/.codex/AGENTS.md 和 .codex/PROJECT.md，再处理我的需求。"
