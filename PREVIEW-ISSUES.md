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

This serves at the root URL with proper image handling, optimized for Codespaces port forwarding.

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
If `hsi` is not available in a new Codespace terminal, the following fixes were applied:

- Added `/workspaces/cholab/bin` to `PATH` in `~/.bashrc`.
- Created `~/.bash_profile` to source `~/.bashrc` for login shells.
- Added global symlinks for `hsi` and `hs` at `/usr/local/bin/hsi` and `/usr/local/bin/hs`.
- Installed Hugo and Go in the Codespace environment so the site can download modules and run preview.

After these changes, opening a new terminal should allow `hsi` to start the preview server automatically.

---
*Last updated: August 10, 2026*