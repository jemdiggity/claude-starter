#!/usr/bin/env sh
set -e

# ── Configuration ─────────────────────────────────────────────────────────────
REPO="jemdiggity/claude-starter"
BRANCH="main"
BASE_URL="https://raw.githubusercontent.com/${REPO}/${BRANCH}"

# ── Validation ────────────────────────────────────────────────────────────────
STACK="$1"

if [ -z "$STACK" ]; then
  echo "Usage: setup.sh <stack>"
  echo ""
  echo "Available stacks: rust, python, typescript, vue"
  exit 1
fi

case "$STACK" in
  rust|python|typescript|vue) ;;
  *)
    echo "Error: unknown stack '$STACK'"
    echo "Available stacks: rust, python, typescript, vue"
    exit 1
    ;;
esac

if ! command -v jq >/dev/null 2>&1; then
  echo "Error: jq is required but not installed."
  echo ""
  echo "Install it with:"
  echo "  macOS:  brew install jq"
  echo "  Ubuntu: sudo apt install jq"
  echo "  Arch:   sudo pacman -S jq"
  exit 1
fi

if ! command -v curl >/dev/null 2>&1; then
  echo "Error: curl is required but not installed."
  exit 1
fi

# ── Fetch templates ───────────────────────────────────────────────────────────
echo "Setting up Claude Code for ${STACK}..."

TMPDIR_SETUP=$(mktemp -d)
trap 'rm -rf "$TMPDIR_SETUP"' EXIT

curl -fsSL "${BASE_URL}/base/settings.json" -o "${TMPDIR_SETUP}/base.json"
curl -fsSL "${BASE_URL}/${STACK}/settings.json" -o "${TMPDIR_SETUP}/stack.json"
curl -fsSL "${BASE_URL}/base/CLAUDE.md" -o "${TMPDIR_SETUP}/base-claude.md"
curl -fsSL "${BASE_URL}/${STACK}/CLAUDE.md" -o "${TMPDIR_SETUP}/stack-claude.md"
curl -fsSL "${BASE_URL}/base/.gitignore" -o "${TMPDIR_SETUP}/gitignore"

# ── Merge settings.json ──────────────────────────────────────────────────────
mkdir -p .claude

jq -s '
  {
    permissions: {
      allow: (.[0].permissions.allow + .[1].permissions.allow),
      deny: .[0].permissions.deny
    },
    sandbox: .[0].sandbox
  }
' "${TMPDIR_SETUP}/base.json" "${TMPDIR_SETUP}/stack.json" > .claude/settings.json

# ── Concatenate CLAUDE.md ─────────────────────────────────────────────────────
cat "${TMPDIR_SETUP}/base-claude.md" "${TMPDIR_SETUP}/stack-claude.md" > CLAUDE.md

# ── Append to .gitignore ─────────────────────────────────────────────────────
if [ -f .gitignore ]; then
  # Append only if the Claude section isn't already there
  if ! grep -q "Claude Code" .gitignore 2>/dev/null; then
    echo "" >> .gitignore
    cat "${TMPDIR_SETUP}/gitignore" >> .gitignore
  fi
else
  cp "${TMPDIR_SETUP}/gitignore" .gitignore
fi

# ── Done ──────────────────────────────────────────────────────────────────────
echo ""
echo "Done! Created:"
echo "  .claude/settings.json  (base + ${STACK} permissions)"
echo "  CLAUDE.md              (fill in your project details)"
echo "  .gitignore             (Claude Code entries)"
