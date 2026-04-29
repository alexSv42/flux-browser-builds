#!/usr/bin/env bash
# Creates github.com/$OWNER/$REPO via API (if missing) and pushes current branch using the same token.
# Does NOT store the token in the remote URL after a successful push.
#
# Token resolution (first non-empty wins):
#   1) Already-exported GITHUB_TOKEN or GH_TOKEN
#   2) flux-browser-builds/.env or ../fluxbrowser/.env → GITHUB_TOKEN | GH_TOKEN | FLUX_UPDATER_GITHUB_TOKEN
#
# Usage:
#   ./scripts/create-and-push-with-token.sh

set -euo pipefail
OWNER="${GITHUB_OWNER:-alexSv42}"
REPO="${GITHUB_REPO:-flux-browser-builds}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

load_env_file() {
  local f="$1"
  [[ -f "$f" ]] || return 0
  set +u
  set -a
  # shellcheck disable=SC1090
  source "$f"
  set +a
  set -u
}

load_env_file "$ROOT/.env"
load_env_file "$ROOT/../fluxbrowser/.env"

TOKEN="${GITHUB_TOKEN:-${GH_TOKEN:-${FLUX_UPDATER_GITHUB_TOKEN:-}}}"

if [[ -z "$TOKEN" ]]; then
  echo "No GitHub token found. Add to fluxbrowser/.env one of:" >&2
  echo "  GITHUB_TOKEN=ghp_…" >&2
  echo "  FLUX_UPDATER_GITHUB_TOKEN=ghp_…" >&2
  echo "or export GITHUB_TOKEN before running this script." >&2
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
echo "Next:"
echo "  1. flux-browser (private) → Actions secrets → PUBLIC_RELEASES_GITHUB_TOKEN (same PAT if it can write ${REPO})."
echo "  2. Netlify → GITHUB_REPOSITORY=${OWNER}/${REPO} → redeploy."
echo "  3. flux-browser: git tag v… && git push origin v…"
