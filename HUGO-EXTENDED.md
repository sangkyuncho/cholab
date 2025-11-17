# Installing Hugo Extended for this site

This repository requires the Hugo Extended build in order to process SCSS/SASS via the TOCSS pipeline.

I've added a small installer script at `scripts/install-hugo-extended.sh` that will:

- Download the Hugo Extended tarball for Linux x86_64 (default version: 0.148.0)
- Back up any existing `/usr/local/hugo/bin/hugo` binary to `/usr/local/hugo/bin/hugo.backup-YYYY-MM-DD_HH:MM:SS`
- Move the new binary into `/usr/local/hugo/bin/hugo`, set executable bits, and create/refresh `/usr/local/bin/hugo` symlink

Usage:

```bash
# install default version (0.148.0)
bash scripts/install-hugo-extended.sh

# install a specific version
bash scripts/install-hugo-extended.sh 0.148.0
```

Notes:

- The script requires `sudo` to move the binary into `/usr/local` and to create the symlink.
- After running the script, confirm with:

```bash
hugo version
```

- Consider adding the script to your Codespace `devcontainer.json` or CI setup so the extended binary is present automatically.

If you'd like, I can also add a small GitHub Actions job to assert `hugo version` includes "extended" as a CI check.
