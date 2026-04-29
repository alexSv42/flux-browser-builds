#!/usr/bin/env bash
# Creates github.com/$OWNER/$REPO via API (if missing) and pushes current branch using the same token.
# Does NOT store the token in the remote URL after a successful push.
#
# Usage (from this directory):
#   export GITHUB_TOKEN=ghp_xxxxxxxx    # classic: repo scope | fine-grained: Contents R/W on this repo + create repo if needed
#   ./scripts/create-and-push-with-token.sh

set -euo pipefail
OWNER="${GITHUB_OWNER:-alexSv42}"
REPO="${GITHUB_REPO:-flux-browser-builds}"
TOKEN="${GITHUB_TOKEN:-}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

if [[ -z "$TOKEN" ]]; then
  echo "Set GITHUB_TOKEN (https://github.com/settings/tokens)" >&2
  exit 1
fi

code="$(curl -sS -o /tmp/gh-create-builds-repo.json -w '%{http_code}' \
  -X POST \
  -H "Accept: application/vnd.github+json" \
  -H "Authorization: Bearer ${TOKEN}" \
  -H "X-GitHub-Api-Version: 2022-11-28" \
  "https://api.github.com/user/repos" \
  -d "{\"name\":\"${REPO}\",\"description\":\"FluxBrowser — public installers only\",\"private\":false,\"auto_init\":false}")"

if [[ "$code" == "201" ]]; then
  echo "Created ${OWNER}/${REPO}"
elif [[ "$code" == "422" ]]; then
  echo "Repo ${OWNER}/${REPO} already exists (422). Continuing…"
else
  echo "GitHub API returned HTTP $code" >&2
  cat /tmp/gh-create-builds-repo.json >&2 || true
  exit 1
fi

if git remote get-url origin &>/dev/null; then
  git remote set-url origin "https://x-access-token:${TOKEN}@github.com/${OWNER}/${REPO}.git"
else
  git remote add origin "https://x-access-token:${TOKEN}@github.com/${OWNER}/${REPO}.git"
fi

git push -u origin main
git remote set-url origin "https://github.com/${OWNER}/${REPO}.git"
echo ""
echo "Pushed main to https://github.com/${OWNER}/${REPO}"
echo "Next (manual):"
echo "  1. Private flux-browser repo → Settings → Secrets → Actions → add PUBLIC_RELEASES_GITHUB_TOKEN"
echo "     (fine-grained PAT: Contents Read/Write on ${REPO} only)."
echo "  2. Netlify → Site env → GITHUB_REPOSITORY = ${OWNER}/${REPO} → redeploy landing."
echo "  3. flux-browser: merge workflow changes, tag v1.0.x, git push origin v1.0.x"
