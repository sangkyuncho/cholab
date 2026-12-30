# Preview Issues & Solutions

## Image/Media Not Showing in Local Preview

### Problem
When running `hs` or `./bin/hs` for local preview, slide images, banners, and other media assets don't appear, but they work perfectly on the deployed site.

### Root Cause
**baseURL mismatch between preview and production:**

- **Preview**: Uses `http://localhost:1313/` (root path)
- **Production**: Uses `https://sangkyuncho.github.io/cholab/` (subpath)
- **Hugo Blox theme**: Expects the `/cholab/` subpath for proper image path generation

When `hs` script overrides baseURL to root, it breaks the theme's image processing pipeline.

### Evidence That Images Work on Live Site
✅ **Confirmed working on deployed site:**
```bash
curl -sI "https://sangkyuncho.github.io/cholab/media/slide1.jpg"
# Returns: HTTP/2 200 (1.2MB image successfully served)
```

✅ **Images are properly processed during build:**
- Source: `/assets/media/slide1.jpg` 
- Output: `/public/media/slide1.jpg`
- Build log shows: "Processed images │ 31"

### Solutions

#### Option 1: Use hsi Command (Recommended for Codespaces)
Use the `hsi` command for Codespaces-optimized preview with working images:
```bash
# Preview with working images at http://localhost:1313/ (root URL)
hsi
# or
./bin/hsi
```

This serves at the root URL with proper image handling, optimized for Codespaces port forwarding. The helper uses `--baseURL "/"`, binds to `0.0.0.0`, and serves port `1313` by default.

#### Option 2: Manual Hugo Command (if needed)
```bash
hugo server --baseURL "/" --bind 0.0.0.0 --port 1313 --appendPort=false
```

#### Option 3: Updated serve-local Script
```bash
# Use localhost with /cholab/ path for accurate preview
./scripts/serve-local-with-images.sh
```

#### Option 3: Ignore Preview Images, Trust Deployment
Since images are confirmed to work on the live site, you can:
1. Edit content ignoring missing preview images
2. Push changes knowing images will work correctly
3. Verify on deployed site: https://sangkyuncho.github.io/cholab/

### Quick Commands

**Preview with working images:**
```bash
hsi  # Start server at http://localhost:1313/ (root URL, Codespaces-optimized)
```

**Check if live site images work:**
```bash
curl -sI "https://sangkyuncho.github.io/cholab/media/slide1.jpg"
```

**Build and check processed images:**
```bash
hugo && ls -la public/media/
```

### Key Takeaway
**✅ Your images WILL work on the live site when you push changes.**

The preview issue is a local development quirk - not a deployment problem.

### Codespaces `hsi` troubleshooting notes
The repository's `.devcontainer/devcontainer.json` adds `/workspaces/cholab/bin` to
the Codespace terminal `PATH`, forwards port 1313, and marks it public. After
rebuilding the container, opening a new terminal should allow `hsi` to start the
preview server. `bin/hsi` remains the reliable fallback when working from the
repository root.

The container prints this reminder after it is created or rebuilt and whenever
it starts or restarts. It reminds you to use `hsi` (or `bin/hsi`) and to check
that port 1313 is Public in the Ports panel if the preview displays a 404.

### Browser reports HTTP 502
An HTTP 502 means the Codespaces forwarded URL cannot connect to a Hugo server. Start the server from the repository root and leave its terminal running:

```bash
bin/hsi
```

Wait for `Web Server is available at / (bind address 0.0.0.0)`, then open forwarded port `1313` from the Ports panel. If Hugo exits before that message, use the error printed in the terminal to diagnose the build or Hugo installation. If Hugo is serving locally but the forwarded URL still fails, confirm port `1313` is forwarded and Public, and open the active port's URL from the Ports panel. Port visibility does not start Hugo; both the server process and port forwarding must be active.

### Preview appears unformatted
If the page loads but has no styling or images, stop any existing Hugo process
and restart it with `bin/hsi`. The helper uses the root-relative `/` base URL so CSS, JavaScript, and media
resolve at the root of both localhost and the Codespaces-forwarded preview.
Opening an older preview URL can
still show stale HTML; use the **Open in Browser** action for the active port
from the Ports panel and refresh the page.

The `visibility: public` setting in `.devcontainer/devcontainer.json` applies
when the port is auto-forwarded, but Codespaces can retain an existing port's
visibility. If it changes back to Private, set port 1313 to Public in the Ports
panel; this is a Codespaces setting rather than a Hugo setting.

---
*Last updated: December 29, 2026*