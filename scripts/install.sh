#!/usr/bin/env bash
# finggu-skills installer
# Usage: curl -fsSL https://raw.githubusercontent.com/finggu/finggu-skills/main/scripts/install.sh | bash
# Or:    bash scripts/install.sh [--tool claude|cursor|windsurf|all] [--skills backend,frontend,database,devops,ai]

set -euo pipefail

# ─── Config ───────────────────────────────────────────────────────────────────
FINGGU_REPO_URL="https://github.com/finggu/finggu-skills"
FINGGU_RAW_URL="https://raw.githubusercontent.com/finggu/finggu-skills/main"
FINGGU_VERSION="1.0.0"
FINGGU_TEMP_DIR=$(mktemp -d)

# Colors
FINGGU_RED='\033[0;31m'
FINGGU_GREEN='\033[0;32m'
FINGGU_YELLOW='\033[1;33m'
FINGGU_BLUE='\033[0;34m'
FINGGU_BOLD='\033[1m'
FINGGU_NC='\033[0m'

# ─── Helpers ──────────────────────────────────────────────────────────────────
fingguFn_log()     { echo -e "${FINGGU_BLUE}[finggu-skills]${FINGGU_NC} $1"; }
fingguFn_success() { echo -e "${FINGGU_GREEN}✓${FINGGU_NC} $1"; }
fingguFn_warn()    { echo -e "${FINGGU_YELLOW}⚠${FINGGU_NC}  $1"; }
fingguFn_error()   { echo -e "${FINGGU_RED}✗${FINGGU_NC} $1"; exit 1; }

fingguFn_banner() {
  echo ""
  echo -e "${FINGGU_BOLD}╔══════════════════════════════════════╗${FINGGU_NC}"
  echo -e "${FINGGU_BOLD}║       finggu-skills  v${FINGGU_VERSION}          ║${FINGGU_NC}"
  echo -e "${FINGGU_BOLD}║  AI Skills for Fullstack Developers  ║${FINGGU_NC}"
  echo -e "${FINGGU_BOLD}╚══════════════════════════════════════╝${FINGGU_NC}"
  echo ""
}

fingguFn_cleanup() { rm -rf "$FINGGU_TEMP_DIR"; }
trap fingguFn_cleanup EXIT

# ─── Parse args ───────────────────────────────────────────────────────────────
FINGGU_TOOL="all"
FINGGU_SKILLS="all"

while [[ $# -gt 0 ]]; do
  case $1 in
    --tool)    FINGGU_TOOL="$2";   shift 2 ;;
    --skills)  FINGGU_SKILLS="$2"; shift 2 ;;
    --help|-h)
      echo "Usage: install.sh [--tool claude|cursor|windsurf|all] [--skills backend,frontend,database,devops,ai|all]"
      exit 0 ;;
    *) fingguFn_warn "Unknown option: $1"; shift ;;
  esac
done

# ─── Check prerequisites ──────────────────────────────────────────────────────
fingguFn_check_prereqs() {
  if ! command -v git &>/dev/null && ! command -v curl &>/dev/null; then
    fingguFn_error "Neither git nor curl is available. Install one and retry."
  fi
}

# ─── Download repo ────────────────────────────────────────────────────────────
fingguFn_download_repo() {
  fingguFn_log "Downloading finggu-skills..."
  if command -v git &>/dev/null; then
    git clone --depth 1 --quiet "$FINGGU_REPO_URL" "$FINGGU_TEMP_DIR/repo" \
      || fingguFn_error "Git clone failed. Check your internet connection."
  else
    curl -fsSL "${FINGGU_REPO_URL}/archive/refs/heads/main.tar.gz" \
      | tar -xz -C "$FINGGU_TEMP_DIR" --strip-components=1
    mv "$FINGGU_TEMP_DIR/finggu-skills-main" "$FINGGU_TEMP_DIR/repo"
  fi
  fingguFn_success "Downloaded successfully"
}

# ─── Install skill files ───────────────────────────────────────────────────────
fingguFn_install_skills() {
  local FINGGU_SRC="$FINGGU_TEMP_DIR/repo/skills"
  local FINGGU_DEST="./finggu-skills"

  mkdir -p "$FINGGU_DEST"

  if [[ "$FINGGU_SKILLS" == "all" ]]; then
    cp -r "$FINGGU_SRC"/* "$FINGGU_DEST/"
    fingguFn_success "Installed all skill categories"
  else
    IFS=',' read -ra FINGGU_CATS <<< "$FINGGU_SKILLS"
    for FINGGU_CAT in "${FINGGU_CATS[@]}"; do
      FINGGU_CAT=$(echo "$FINGGU_CAT" | xargs)
      if [[ -d "$FINGGU_SRC/$FINGGU_CAT" ]]; then
        cp -r "$FINGGU_SRC/$FINGGU_CAT" "$FINGGU_DEST/"
        fingguFn_success "Installed: $FINGGU_CAT"
      else
        fingguFn_warn "Unknown category: $FINGGU_CAT (skipped)"
      fi
    done
  fi
}

# ─── Install tool config ──────────────────────────────────────────────────────
fingguFn_install_claude() {
  mkdir -p ".claude"
  cp "$FINGGU_TEMP_DIR/repo/.claude/CLAUDE.md" ".claude/finggu-skills.md"
  fingguFn_success "Claude Code: .claude/finggu-skills.md installed"
}

fingguFn_install_cursor() {
  mkdir -p ".cursor/rules"
  cp "$FINGGU_TEMP_DIR/repo/.cursor/rules/finggu-fullstack.mdc" ".cursor/rules/finggu-fullstack.mdc"
  fingguFn_success "Cursor: .cursor/rules/finggu-fullstack.mdc installed"
}

fingguFn_install_windsurf() {
  mkdir -p ".windsurf/rules"
  cp "$FINGGU_TEMP_DIR/repo/.windsurf/rules/finggu-fullstack.md" ".windsurf/rules/finggu-fullstack.md"
  fingguFn_success "Windsurf: .windsurf/rules/finggu-fullstack.md installed"
}

# ─── Main ─────────────────────────────────────────────────────────────────────
fingguFn_main() {
  fingguFn_banner
  fingguFn_check_prereqs
  fingguFn_download_repo
  fingguFn_install_skills

  case "$FINGGU_TOOL" in
    claude)   fingguFn_install_claude ;;
    cursor)   fingguFn_install_cursor ;;
    windsurf) fingguFn_install_windsurf ;;
    all)
      fingguFn_install_claude
      fingguFn_install_cursor
      fingguFn_install_windsurf
      ;;
  esac

  echo ""
  echo -e "${FINGGU_BOLD}${FINGGU_GREEN}Installation complete!${FINGGU_NC}"
  echo ""
  echo "  Skills installed to: ./finggu-skills/"
  [[ "$FINGGU_TOOL" == "claude" || "$FINGGU_TOOL" == "all" ]]   && echo "  Claude Code rules:   .claude/finggu-skills.md"
  [[ "$FINGGU_TOOL" == "cursor" || "$FINGGU_TOOL" == "all" ]]   && echo "  Cursor rules:        .cursor/rules/finggu-fullstack.mdc"
  [[ "$FINGGU_TOOL" == "windsurf" || "$FINGGU_TOOL" == "all" ]] && echo "  Windsurf rules:      .windsurf/rules/finggu-fullstack.md"
  echo ""
  echo "  ⭐ If this helps you, star the repo: $FINGGU_REPO_URL"
  echo ""
}

fingguFn_main
