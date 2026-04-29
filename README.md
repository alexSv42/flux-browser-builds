# FluxBrowser — public installers

This repository is **public** and contains **release binaries only** (`.dmg`, `.exe`, `latest*.yml` for updates). It has **no application source code**.

The FluxBrowser app is built in a **private** repository. CI publishes tagged releases here so anyone can **download installers** and so [flux-browser-landing](https://github.com/alexSv42/flux-browser-landing) / Netlify can read **`/releases/latest`** without exposing the code repo.

## Fastest: create GitHub repo + push

This copy is already a **git** repo with `main`.

**SSH push (recommended):** token is used **only** to create the empty repo via API; `git push` uses **`git@github.com`** (your SSH key).

```bash
cd flux-browser-builds
chmod +x scripts/create-and-push-with-token.sh scripts/push-ssh-only.sh
export GITHUB_TOKEN=ghp_…   # classic **repo** scope (one API call); or load from ../fluxbrowser/.env
./scripts/create-and-push-with-token.sh
```

**Repo already exists?** No token needed:

```bash
./scripts/push-ssh-only.sh
```

**Legacy:** `./scripts/create-repo-and-push.sh` — same as above (API + SSH push); requires `GITHUB_TOKEN` in the environment.

## One-time setup (rest)

1. In the **private app repo** → **Settings → Secrets and variables → Actions**, add:
   - **`PUBLIC_RELEASES_GITHUB_TOKEN`** — a [fine-grained PAT](https://github.com/settings/personal-access-tokens) with **Contents: Read and write** (and **Metadata: Read**) on **`flux-browser-builds` only**, or a **classic** PAT with **`repo`** scope limited to that repository.

CI will fail tagged releases until this secret exists (**electron-builder** uses it as **`GH_TOKEN`**).

2. **Netlify** (landing site) → environment **`GITHUB_REPOSITORY`** = **`alexSv42/flux-browser-builds`** → redeploy.

3. **Private app repo**: merge the release workflow, then `git tag v1.0.x && git push origin v1.0.x`.

## Alternative: SSH push

If you created the empty repo in the GitHub UI, use **`./scripts/create-repo-and-push.sh`** with SSH remote (see script header).

## Tags

Release **tags** (e.g. `v1.0.16`) are created on **this** repo when CI runs. They need not match commits in the private app repo; they only group downloadable assets.
