# FluxBrowser — public installers

This repository is **public** and contains **release binaries only** (`.dmg`, `.exe`, `.AppImage`, `latest*.yml` for updates). It has **no application source code**.

The FluxBrowser app is built in a **private** repository. CI publishes tagged releases here so anyone can **download installers** and so [flux-browser-landing](https://github.com/alexSv42/flux-browser-landing) / Netlify can read **`/releases/latest`** without exposing the code repo.

## One-time setup

1. Create this repo on GitHub: **`YOUR_USER_OR_ORG/flux-browser-builds`**, visibility **Public**.
2. Initialize git and push this README:

   ```bash
   cd flux-browser-builds
   git init
   git branch -M main
   git add README.md scripts/create-repo-and-push.sh
   git commit -m "init public installers repo"
   chmod +x scripts/create-repo-and-push.sh
   export GITHUB_TOKEN=ghp_…   # classic repo scope or fine-grained create repo
   ./scripts/create-repo-and-push.sh
   ```

   Or create the empty repo in the GitHub UI and `git remote add origin …` + `git push -u origin main`.

3. In the **private app repo** → **Settings → Secrets and variables → Actions**, add:
   - **`PUBLIC_RELEASES_GITHUB_TOKEN`** — a [fine-grained PAT](https://github.com/settings/personal-access-tokens) with **Contents: Read and write** (and **Metadata: Read**) on **`flux-browser-builds` only**, or a **classic** PAT with **`repo`** scope limited to that repository.

CI will fail the publish step until this secret exists.

## Tags

Release **tags** (e.g. `v1.0.16`) are created on **this** repo when CI runs. They need not match commits in the private app repo; they only group downloadable assets.
