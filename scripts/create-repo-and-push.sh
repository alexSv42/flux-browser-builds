#!/usr/bin/env bash
# Creates github.com/$OWNER/flux-browser-builds (if missing) and pushes main.
# Prerequisite: git init, commit README.md, branch main (see ../README.md).
#
# Usage:
#   export GITHUB_TOKEN=ghp_xxxxxxxx
#   ./scripts/create-repo-and-push.sh

set -euo pipefail
OWNER="${GITHUB_OWNER:-alexSv42}"
REPO="${GITHUB_REPO:-flux-browser-builds}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if [[ -z "${GITHUB_TOKEN:-}" ]]; then
  echo "Set GITHUB_TOKEN (see https://github.com/settings/tokens)" >&2
  exit 1
fi

code="$(curl -sS -o /tmp/gh-create-flux-builds.json -w '%{http_code}' \
  -X POST \
  -H "Accept: application/vnd.github+json" \
  -H "Authorization: Bearer ${GITHUB_TOKEN}" \
  -H "X-GitHub-Api-Version: 2022-11-28" \
  "https://api.github.com/user/repos" \
  -d "{\"name\":\"${REPO}\",\"description\":\"FluxBrowser — public installers only\",\"private\":false,\"auto_init\":false}")"

if [[ "$code" == "201" ]]; then
  echo "Created ${OWNER}/${REPO}"
elif [[ "$code" == "422" ]]; then
  echo "Repo may already exist (422). Continuing to push…"
else
  echo "GitHub API returned HTTP $code" >&2
  cat /tmp/gh-create-flux-builds.json >&2 || true
  exit 1
fi

if ! git remote get-url origin &>/dev/null; then
  git remote add origin "git@github.com:${OWNER}/${REPO}.git"
else
  git remote set-url origin "git@github.com:${OWNER}/${REPO}.git"
fi
git push -u origin main
echo "Done. Remote: git@github.com:${OWNER}/${REPO}.git"
