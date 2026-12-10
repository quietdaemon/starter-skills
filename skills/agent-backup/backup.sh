#!/usr/bin/env bash
# agent-backup: commit + push your assistant's allowlisted config to a private git remote.
# Emits a single JSON status line on stdout. Costs zero LLM tokens.
#
# Setup:
#   1. cd into your agent's home dir and `git init` it.
#   2. Add an allowlist .gitignore (see SKILL.md).
#   3. Add a private remote (a deploy key with write access is recommended):
#        git remote add origin <YOUR_PRIVATE_REMOTE>
#   4. Set AGENT_HOME below (or pass it in the environment).
set -uo pipefail

AGENT_HOME="${AGENT_HOME:-$HOME/.your-agent}"   # <-- set this
BRANCH="${BRANCH:-main}"
SECRETS_FILE="${SECRETS_FILE:-.env}"           # must be ignored by git, or the backup stops

emit() { printf '%s\n' "$1"; }

cd "$AGENT_HOME" 2>/dev/null || { emit '{"ok": false, "error": "AGENT_HOME not found", "stage": "init"}'; exit 0; }

# Optional: rsync in any out-of-tree plugin source here before committing.
# rsync -a --delete <PLUGIN_SRC>/ "$AGENT_HOME/plugins/<name>/" 2>/dev/null || true

# Safety stop: never commit unless git is ignoring the secrets file. This catches a
# missing .gitignore (for example after restoring an old backup) and a secrets file
# that is already tracked.
if ! git check-ignore -q "$SECRETS_FILE"; then
  emit '{"ok": false, "error": "secrets file is not ignored: restore .gitignore before backing up (see SKILL.md, Restoring)", "stage": "safety"}'
  exit 0
fi

git add -A 2>/dev/null

if git diff --cached --quiet 2>/dev/null; then
  emit '{"ok": true, "changed": false, "commit": null, "files_changed": 0, "pushed": false}'
  exit 0
fi

FILES_CHANGED=$(git diff --cached --name-only | wc -l | tr -d ' ')
STAMP=$(date '+%Y-%m-%d %H:%M')

if ! git commit -q -m "backup: ${STAMP}" 2>/dev/null; then
  emit '{"ok": false, "error": "commit failed", "stage": "commit"}'
  exit 0
fi
COMMIT=$(git rev-parse --short HEAD)

if git push -q origin "$BRANCH" 2>/dev/null; then
  emit "{\"ok\": true, \"changed\": true, \"commit\": \"${COMMIT}\", \"files_changed\": ${FILES_CHANGED}, \"pushed\": true}"
else
  emit "{\"ok\": false, \"error\": \"push failed (check deploy key)\", \"stage\": \"push\", \"commit\": \"${COMMIT}\"}"
fi
