#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# claude-code-template install.sh
# Bootstraps Claude Code configuration in any project.
#
# Usage:
#   Remote:  curl -fsSL https://raw.githubusercontent.com/eiei114/claude-code-template/main/install.sh | bash
#   Local:   bash /path/to/claude-code-template/install.sh [options]
#
# Options:
#   --force           Overwrite existing files
#   --skip-skills     Skip skill installation
#   --skip-agents     Skip agent installation
#   --skip-rules      Skip rule installation
#   --skip-hooks      Skip hook installation
#   --takt            Run npx create-takt-sdd after install
#   --takt-skills     Install TAKT skills via npx skills add
# ============================================================

REPO_URL="https://github.com/eiei114/claude-code-template.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET_DIR="$(pwd)"
CLAUDE_DIR="${TARGET_DIR}/.claude"

# --- Parse flags ---
FORCE=false
SKIP_SKILLS=false
SKIP_AGENTS=false
SKIP_RULES=false
SKIP_HOOKS=false
INSTALL_TAKT=false
INSTALL_TAKT_SKILLS=false

for arg in "$@"; do
    case $arg in
        --force)           FORCE=true ;;
        --skip-skills)     SKIP_SKILLS=true ;;
        --skip-agents)     SKIP_AGENTS=true ;;
        --skip-rules)      SKIP_RULES=true ;;
        --skip-hooks)      SKIP_HOOKS=true ;;
        --takt)            INSTALL_TAKT=true ;;
        --takt-skills)     INSTALL_TAKT_SKILLS=true ;;
        -h|--help)
            echo "Usage: bash install.sh [--force] [--skip-skills] [--skip-agents] [--skip-rules] [--skip-hooks] [--takt] [--takt-skills]"
            exit 0
            ;;
    esac
done

# --- Determine source directory ---
CLEANUP=false
if [[ ! -d "${SCRIPT_DIR}/skills" ]]; then
    echo ">>> Installing from remote (cloning template repo)..."
    SOURCE_DIR=$(mktemp -d)
    git clone --depth 1 "${REPO_URL}" "${SOURCE_DIR}"
    CLEANUP=true
else
    SOURCE_DIR="${SCRIPT_DIR}"
fi

# --- Colors ---
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'

# --- Helper: copy with conflict handling ---
copy_tree() {
    local src="$1"
    local dst="$2"
    local label="$3"

    if [[ ! -e "${dst}" ]]; then
        cp -R "${src}" "${dst}"
        echo -e "  ${GREEN}[INSTALLED]${NC} ${label}"
    elif [[ "${FORCE}" == true ]]; then
        rm -rf "${dst}"
        cp -R "${src}" "${dst}"
        echo -e "  ${YELLOW}[OVERWRITTEN]${NC} ${label}"
    else
        echo -e "  ${YELLOW}[SKIPPED]${NC} ${label} (already exists, use --force to overwrite)"
    fi
}

# --- Create directory structure ---
mkdir -p "${CLAUDE_DIR}"/{skills,agents,rules,hooks,logs,sessions,bugs}

# --- Phase 1: Skills ---
if [[ "${SKIP_SKILLS}" != true ]]; then
    echo ""
    echo "=== Installing Skills ==="
    count=0
    for skill_dir in "${SOURCE_DIR}/skills/"*/; do
        [[ -d "${skill_dir}" ]] || continue
        skill_name=$(basename "${skill_dir}")
        copy_tree "${skill_dir}" "${CLAUDE_DIR}/skills/${skill_name}" "skills/${skill_name}"
        ((count++))
    done
    echo "  (${count} skills processed)"
fi

# --- Phase 2: Agents ---
if [[ "${SKIP_AGENTS}" != true ]]; then
    echo ""
    echo "=== Installing Agents ==="
    for agent_file in "${SOURCE_DIR}/agents/"*.md; do
        [[ -f "${agent_file}" ]] || continue
        agent_name=$(basename "${agent_file}")
        copy_tree "${agent_file}" "${CLAUDE_DIR}/agents/${agent_name}" "agents/${agent_name}"
    done
fi

# --- Phase 3: Rules ---
if [[ "${SKIP_RULES}" != true ]]; then
    echo ""
    echo "=== Installing Rules ==="
    for rule_file in "${SOURCE_DIR}/rules/"*.md; do
        [[ -f "${rule_file}" ]] || continue
        rule_name=$(basename "${rule_file}")
        copy_tree "${rule_file}" "${CLAUDE_DIR}/rules/${rule_name}" "rules/${rule_name}"
    done
fi

# --- Phase 4: Hooks ---
if [[ "${SKIP_HOOKS}" != true ]]; then
    echo ""
    echo "=== Installing Hooks ==="
    for hook_file in "${SOURCE_DIR}/hooks/"*.py; do
        [[ -f "${hook_file}" ]] || continue
        hook_name=$(basename "${hook_file}")
        copy_tree "${hook_file}" "${CLAUDE_DIR}/hooks/${hook_name}" "hooks/${hook_name}"
    done
fi

# --- Phase 5: Generate settings.json ---
echo ""
echo "=== Generating settings.json ==="
if [[ ! -f "${CLAUDE_DIR}/settings.json" ]] || [[ "${FORCE}" == true ]]; then
    cp "${SOURCE_DIR}/templates/settings.json.template" "${CLAUDE_DIR}/settings.json"
    echo -e "  ${GREEN}[INSTALLED]${NC} settings.json"
else
    echo -e "  ${YELLOW}[SKIPPED]${NC} settings.json (already exists)"
    echo "  HINT: To add hook entries, see templates/settings.json.template"
fi

# --- Phase 6: Generate CLAUDE.md ---
echo ""
echo "=== Generating CLAUDE.md ==="
if [[ ! -f "${TARGET_DIR}/CLAUDE.md" ]] || [[ "${FORCE}" == true ]]; then
    cp "${SOURCE_DIR}/templates/CLAUDE.md.template" "${TARGET_DIR}/CLAUDE.md"
    echo -e "  ${GREEN}[INSTALLED]${NC} CLAUDE.md (edit this to describe your project!)"
else
    echo -e "  ${YELLOW}[SKIPPED]${NC} CLAUDE.md (already exists)"
fi

# --- Phase 7: Optional TAKT/SDD ---
if [[ "${INSTALL_TAKT}" == true ]]; then
    echo ""
    echo "=== Installing TAKT/SDD ==="
    if command -v npx &>/dev/null; then
        npx create-takt-sdd --lang ja
        echo -e "  ${GREEN}[DONE]${NC} TAKT/SDD installed"
    else
        echo "  [ERROR] npx not found. Install Node.js first."
    fi
fi

if [[ "${INSTALL_TAKT_SKILLS}" == true ]]; then
    echo ""
    echo "=== Installing TAKT Skills ==="
    if command -v npx &>/dev/null; then
        for skill in takt-analyzer takt-facet-builder takt-optimizer takt-piece-builder takt-task-builder takt-workflow-builder takt-guide takt-issue-task takt-pr-review; do
            npx -y skills add j5ik2o/ai-tools --skill "${skill}" 2>/dev/null && \
                echo -e "  ${GREEN}[INSTALLED]${NC} ${skill}" || \
                echo -e "  ${YELLOW}[SKIPPED]${NC} ${skill}"
        done
    else
        echo "  [ERROR] npx not found. Install Node.js first."
    fi
fi

# --- Cleanup ---
if [[ "${CLEANUP}" == true ]]; then
    rm -rf "${SOURCE_DIR}"
fi

echo ""
echo "========================================="
echo "  Installation Complete!"
echo "========================================="
echo ""
echo "Next steps:"
echo "  1. Edit CLAUDE.md to describe your project"
echo "  2. Customize .claude/rules/ for your conventions"
echo "  3. Add project-specific error patterns to .claude/hooks/error-to-codex.py"
echo "  4. Run with --takt to add TAKT/SDD workflows"
