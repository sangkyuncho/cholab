# Cho Lab Website Repository Audit

**Audit date:** September 2, 2026
**Repository:** `sangkyuncho/cholab`  
**Branch inspected:** `main`  
**Audit scope:** Repository structure, Hugo Blox architecture, content organization, media, local preview tooling, generated output, and deployment configuration.

## Executive summary

The Cho Lab website is a Hugo Blox (formerly Wowchemy) research-group site deployed under the GitHub Pages subpath:

`https://sangkyuncho.github.io/cholab/`

The site's architectural foundation is sound. Hugo successfully builds the repository, the lab-specific pages are organized coherently, and the local overrides are relatively small and understandable. The highest-priority maintenance issue is broken publication metadata: most older publications resolve their page date as year `0001`, which affects publication pages, SEO metadata, and the homepage's "Latest Publications" selection.

Other important follow-up work includes consolidating two competing GitHub Pages workflows, fixing malformed social and subpath links, removing inherited starter/demo content, and standardizing the Hugo version used locally and in CI.

The September 2 follow-up confirmed that the repository-backed Codespace
configuration now persists the `hsi` command, forwards port 1313, and requests
public visibility. A preview formatting issue was traced to
`scripts/serve-local-with-images.sh`: using `--baseURL "/"` still allowed Hugo
to emit `/cholab/` asset paths in this setup. The helper now uses the explicit
local base URL `http://localhost:1313/` (with the selected port substituted),
so forwarded root previews load their CSS, JavaScript, and media correctly.

The worktree also contains user changes to one publication and an untracked
citation view override; these were intentionally not altered during this
audit.

## Repository inventory

At the time of inspection, the repository contained:

- 126 tracked files
- 52 Markdown content files
- 11 author/team profiles
- 25 publications
- 7 news posts
- 17 global media files under `assets/media/`
- Approximately 35 MB of source content
- Approximately 48 MB in the locally generated, ignored `public/` directory

The major directories are:

```text
config/       Site URL, menus, appearance, features, and Hugo modules
content/      Lab pages, people, publications, news, events, and bundled media
assets/       SCSS and global media processed through Hugo Pipes
layouts/      Local templates and hooks overriding or extending Hugo Blox
static/       Files copied directly into the generated site
.github/      GitHub Actions for deployment and publication import
scripts/      Hugo installation and local-preview helpers
bin/          Short wrapper commands for local preview
images/       Repository documentation/preview imagery
public/       Generated website output; ignored by Git
resources/    Generated Hugo resource cache; ignored by Git
```

## Theme and configuration architecture

The theme is not stored in a conventional `themes/` directory. It is loaded through Hugo Modules, with versions pinned in `go.mod`:

- Hugo Blox Bootstrap v5 theme
- Decap CMS plugin
- Netlify integration plugin

The import order is configured in `config/_default/module.yaml`. Hugo merges the imported module files with the repository's local files. Local files under `layouts/` take precedence over matching upstream theme templates.

The primary configuration files are:

- `config/_default/hugo.yaml`: title, production base URL, output formats, taxonomies, Markdown rendering, imaging, and pagination
- `config/_default/menus.yaml`: main navigation
- `config/_default/params.yaml`: appearance, header/footer, search, maps, CMS, citations, and other site features
- `config/_default/languages.yaml`: English language configuration
- `config/_default/module.yaml`: Hugo Blox module imports

The production `baseURL` includes `/cholab/`, so all internal links and generated assets need to remain aware of this subpath.

## How the site is rendered

Home, Research, People, and Contact are Hugo Blox landing pages. Each has `type: landing` and a `sections` array in its front matter. The upstream landing-page template loops through those sections and dispatches each section to the corresponding block template.

The principal block types used here are:

- `slider`: hero images and carousels
- `collection`: queries, sorts, and displays publications or posts
- `people`: queries author profiles using `user_groups`
- `markdown`: renders Markdown and permitted raw HTML
- `contact`: renders contact information, coordinates, and a map

The site's main pages are composed as follows:

### Homepage

`content/_index.md`

- Three-slide hero carousel
- Two latest publications
- Two latest news posts
- "Meet the team" call-to-action

### Research

`content/research/index.md`

- Short banner slider
- Custom three-column research grid
- Two bundled JPG figures
- One bundled autoplaying MP4 research video
- Embedded YouTube presentation

The local `layouts/shortcodes/fileurl.html` shortcode resolves research media from the page bundle and falls back to a site-relative path when needed.

### People

`content/people/index.md`

- Dynamically queries profiles under `content/authors/`
- Groups profiles into Principal Investigator, Postdoctoral Fellows, Graduate Students, Undergraduate Students, and Alumni
- Sorts profiles using `Params.order`
- Displays a lab photograph beneath the people block

Each profile is a branch bundle containing `_index.md` and `avatar.jpg`. Literal coauthor names in publication metadata also generate Hugo author-taxonomy pages, which accounts for many of the generated pages not represented by standalone source files.

### News

`content/post/`

Each news item is a page bundle containing `index.md` and, usually, `featured.jpg` or `featured.png`. The homepage collection and the `/post/` section query these pages by date.

### Publications

`content/publication/`

Each publication is a page bundle containing citation front matter such as authors, date, DOI, journal, abstract, publication type, and attachment URLs. The `admin` author identifier is resolved to the principal investigator's profile; other author strings become author-taxonomy terms.

### Contact

`content/contact/index.md`

- Recruitment text
- Lab email and address
- Latitude and longitude
- Google Maps block

The repository includes a custom `body-end` hook that retries or repairs Google Maps initialization when the theme does not render the map reliably.

## Media behavior

Hugo treats media differently depending on its location:

- `assets/media/`: global media available to Hugo's resource pipeline; used by sliders, site imagery, and image processing
- Media beside a content file: page-bundle resources, such as author avatars, featured post images, and research figures
- `static/`: copied verbatim to the generated site without Hugo image processing
- `public/` and `resources/`: generated output/cache and ignored by Git

Notable media observations:

- `content/research/figure2.mp4` is approximately 20 MB.
- `content/post/251030 krystal stacia neri/featured.png` is approximately 5.3 MB.
- Several files in `assets/media/` are not referenced by current content and may be historical or intended for future use.
- `assets/media/icon.png` and `static/media/icon.png` are different files. The static version supplies the unprocessed `/media/icon.png` path used by the custom navbar CSS, while Hugo may use the asset version for processed site/SEO imagery.

## Local preview tooling

The repository includes:

- `bin/hs`: wrapper for `scripts/serve-local.sh`
- `bin/hsi`: wrapper for `scripts/serve-local-with-images.sh`
- `scripts/install-hugo-extended.sh`: installs an Extended Hugo binary
- `PREVIEW-ISSUES.md`: documents Codespaces base-URL and image-preview behavior

The Extended edition of Hugo is required because the theme compiles SCSS through Hugo Pipes.

At audit time, the Codespace used Hugo `0.152.2+extended`. Other repository files reference Hugo 0.135.0, 0.148.0, or `latest`; this version drift is discussed below.

## Build validation

A production build was generated in `/tmp`, leaving the repository's source and ignored output directories untouched.

The build completed successfully with:

- 283 pages
- 10 paginator pages
- 21 non-page bundle files
- 10 static files
- 43 processed images
- 6 aliases
- No fatal Hugo errors

Hugo 0.152.2 emitted one warning: the older pinned Hugo Blox SEO module contains a sitemap template that the installed Hugo version identifies as an unrecognized render-hook template.

## Prioritized findings

### 1. Publication dates and author notes are broken

**Priority: Highest**

Twenty-four older publication files use an empty author-note list item in this form:

```yaml
author_notes:
-

date: '2022-12-05T00:00:00Z'
```

The 2025 Nature publication has populated author notes and resolves correctly. The older publications retain their intended date inside `.Params.date`, but Hugo resolves their primary page `.Date` as the zero date. The rendered consequences include:

- Publication pages showing `January 0001`
- Structured SEO data containing `datePublished: 0001-01-01T00:00:00Z`
- The homepage collection sorting most publications as ties at the zero date
- The homepage showing the 2025 Nature paper followed by an effectively arbitrary older paper rather than the actual second-newest publication
- Empty author-note entries producing tooltips containing a dump of the publication's full parameter map

The likely first fix to test is removing `author_notes` when there are no notes or representing it as an empty list:

```yaml
author_notes: []
```

After changing this metadata, validation should include `hugo list all`, a production build, the homepage publication order, rendered publication dates, author-note tooltips, and JSON-LD `datePublished` values.

One additional metadata issue should be reviewed independently: `content/publication/2021_cho_jcb/index.md` has a date in 2017 despite its 2021 directory/title convention.

### 2. Two workflows deploy the same GitHub Pages site

**Priority: High**

Both of the following workflows run on pushes to `main` and deploy to the same Pages environment:

- `.github/workflows/deploy.yml`
- `.github/workflows/publish.yaml`

They share the same `pages` concurrency group, but both ultimately deploy an artifact. The workflows also differ materially:

- `deploy.yml` uses unpinned Hugo `latest`.
- `publish.yaml` pins Hugo `0.135.0`.
- Only `publish.yaml` injects the Google Maps API key.
- The two builds may not produce identical output.

These should be consolidated into one canonical deployment workflow.

### 3. Hugo versions are inconsistent

**Priority: High**

At audit time:

- Codespace installation: Hugo 0.152.2 Extended
- `HUGO-EXTENDED.md` and installer default: Hugo 0.148.0
- `publish.yaml`: Hugo 0.135.0
- `netlify.toml`: Hugo 0.135.0
- `deploy.yml`: Hugo `latest`

A single tested Extended Hugo version should be selected and used consistently across Codespaces, documentation, GitHub Actions, and any retained Netlify configuration.

### 4. Homepage links bypass the GitHub Pages subpath

**Priority: High**

The homepage hero's research button uses:

```yaml
url: ../research/
```

The team call-to-action uses:

```html
href="/people/"
```

The rendered `/people/` link points at the root of `sangkyuncho.github.io`, outside `/cholab/`. The research link can similarly escape the deployment subpath depending on browser resolution. These should be generated with Hugo-aware relative URLs or use paths that the relevant block passes through Hugo's URL helpers.

### 5. Team social links contain malformed and empty entries

**Priority: High**

Most profile email links contain a plain address instead of a `mailto:` URL. The theme therefore renders them as internal site paths such as:

```text
/cholab/vnguye72@jh.edu
```

Empty Twitter, Scholar, LinkedIn, GitHub, and email entries still render clickable icons that point back to the site homepage.

Recommended normalization:

- Add `mailto:` to real email links.
- Remove social list entries that have no URL instead of retaining `link: ''`.
- Verify copied contact details; Aahana Dash's profile currently appears to contain Jared Lee's email address.

### 6. Publications retain starter/demo content

**Priority: Medium-high**

All 25 publication files contain inherited starter fields or body text, including:

- `projects: [example]`
- `slides: example`
- "Click the Cite button above to demo..."
- "Create your slides in Markdown..."
- Placeholder full-text/supplementary-notes instructions
- Unsplash image captions even where no featured image exists

These should be removed or replaced with real publication-specific material. Empty associations should use `projects: []` and an empty/omitted `slides` value.

### 7. A public example event remains in the site

**Priority: Medium-high**

`content/event/example/index.md` is an inherited Wowchemy demonstration event scheduled for 2030. It contains a Stanford address, example.org URL, Lorem Ipsum, an Unsplash image, and starter instructions.

Although Events is not in the main menu, the page is generated, indexed, searchable, and appears in generated 404-page suggestions. It should be removed, drafted, or replaced with a real event.

### 8. Decap CMS may not be operational on GitHub Pages

**Priority: Medium**

`content/admin/index.md` generates a Decap CMS interface with:

```yaml
backend:
  name: git-gateway
```

The generated admin page loads Netlify Identity, while the primary deployment is GitHub Pages. Unless a Netlify Identity/Git Gateway service has separately been configured for this domain, `/admin/` will not provide a functioning editing login.

The CMS and Netlify modules/configuration should either be completed and documented or removed if content will be managed exclusively through Git and the editor.

### 9. Configuration contains placeholders and redundancy

**Priority: Medium**

Examples include:

- Placeholder repository URL: `https://github.com/<username>/<repository>`
- Empty SEO organization name and description
- Empty footer copyright notice
- A redundant nested `features.features.map` block beneath `features.map`
- Both GitHub Pages and Netlify deployment configuration despite GitHub Pages being the active target

These do not currently stop the build but make behavior harder to reason about.

### 10. Media performance can be improved

**Priority: Medium**

The research MP4 and large PNG/JPG files materially increase download and repository size. The research video is autoplayed in a square viewport, so a web-optimized derivative could substantially improve performance.

Potential work includes:

- Re-encoding MP4 media for web delivery
- Converting photographic PNGs to WebP or optimized JPEG where appropriate
- Reducing oversized source dimensions
- Reviewing whether Hugo imaging quality needs to remain at 100
- Removing confirmed unused media after a manual content review

### 11. Editorial cleanup

**Priority: Low-medium**

Visible copy items noted during inspection include:

- `an multidisciplinary` → `a multidisciplinary`
- `phemonon` → `phenomenon`
- `stomal populations` → likely `stromal populations`
- `disesase states` → `disease states`

Other editorial details worth checking include group/role consistency, postal address details, and publication dates.

### 12. Documentation cleanup

**Priority: Low**

- `README.md` contains a duplicated copy of the upstream Research Group Theme introduction.
- The repository still carries upstream starter metadata in `theme.toml` and the module name in `go.mod`.
- Preview documentation contains overlapping option numbering and historical troubleshooting notes that could eventually be simplified.

## Suggested order when work resumes

1. Fix and validate publication `author_notes` and date behavior.
2. Verify every publication's date and homepage ordering.
3. Remove publication demo text, example projects, and example slides.
4. Consolidate GitHub Pages deployment into one pinned workflow.
5. Correct homepage subpath links.
6. Normalize team email/social links and remove empty entries.
7. Remove or draft the example event.
8. Standardize the Hugo version across local and CI environments.
9. Review Decap CMS/Netlify components and either configure or remove them.
10. Optimize large media and complete editorial/configuration cleanup.

## Recommended validation after future changes

```bash
# Confirm repository state
git status --short --branch

# Inspect how Hugo resolves content dates
hugo list all

# Build the production site
hugo --gc --minify --environment production \
  --baseURL https://sangkyuncho.github.io/cholab/

# Start the Codespaces-friendly preview
./bin/hsi
```

For publication repairs, inspect at least:

- Homepage publication titles and order
- Publication display dates
- Author-note icons and tooltip text
- DOI and citation buttons
- JSON-LD `datePublished`
- `/publication/` sorting
- Generated author-taxonomy pages

## Repository state at audit completion

The original inspection concluded with:

```text
## main...origin/main
```

There were no uncommitted changes at that time. This `SITE-AUDIT.md` file was then added at the user's request to preserve the findings for future work.
