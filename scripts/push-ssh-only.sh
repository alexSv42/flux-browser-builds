#!/usr/bin/env bash
# Push main to GitHub over SSH only. Use when the repo already exists (created in the UI or via API).
#
#   ./scripts/push-ssh-only.sh
#
# Requires: ssh-agent + GitHub SSH key (ssh -T git@github.com).

set -euo pipefail
OWNER="${GITHUB_OWNER:-alexSv42}"
REPO="${GITHUB_REPO:-flux-browser-builds}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

SSH_URL="git@github.com:${OWNER}/${REPO}.git"
if git remote get-url origin &>/dev/null; then
  git remote set-url origin "$SSH_URL"
else
  git remote add origin "$SSH_URL"
fi
git push -u origin main
echo "Pushed to ${SSH_URL}"
