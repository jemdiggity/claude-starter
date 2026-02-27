# claude-starter

Per-stack Claude Code templates with a one-liner setup.

## Quick Start

```bash
curl -fsSL https://raw.githubusercontent.com/jemdiggity/claude-starter/main/setup.sh | sh -s <stack>
```

Run from the root of your project. Available stacks:

| Stack | Tools added |
|-------|------------|
| `rust` | cargo, maturin, rustup |
| `python` | uv, python, pytest, ruff, pip |
| `typescript` | npm, npx, node, bun |
| `vue` | pnpm, npx, node, firebase |

## What Gets Created

| File | Description |
|------|-------------|
| `.claude/settings.json` | Merged base + stack permissions |
| `CLAUDE.md` | Project guidance skeleton (fill in your details) |
| `.gitignore` | Claude Code entries (appended if file exists) |

## Base Permissions (all stacks)

**Allow:** git (add, commit, push, pull, status, diff, log, branch, checkout, switch, fetch, merge, stash, show, rev-parse, remote, worktree), gh, filesystem (ls, mkdir, cp, mv, cat, echo, which, env, test, chmod, wc), WebSearch, WebFetch for github.com

**Deny:** git push -f, git push --force, git reset --hard, git clean -f, git checkout -- ., rm -rf

**Sandbox:** enabled with autoAllowBashIfSandboxed

## Requirements

- [jq](https://jqlang.github.io/jq/) - for merging JSON templates
- curl

## Customizing

After setup, edit the generated files to fit your project:

- **`.claude/settings.json`** - Add project-specific tools (e.g., `tmux`, `docker`, `sqlite3`) or remove ones you don't need
- **`CLAUDE.md`** - Fill in the placeholder sections with your project's actual commands, architecture, and conventions
- **`.gitignore`** - The Claude entries are appended; your existing entries are preserved
