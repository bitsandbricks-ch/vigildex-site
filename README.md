# vigildex-site

Public vigildex.ch website, served by GitHub Pages. Plain HTML and CSS, no build step, no scripts, no trackers.

| Path | What |
| --- | --- |
| `site/` | The published files (`index.html`, `imprint.html`, `404.html`, `styles.css`, `favicon.svg`, self-hosted Inter font in `fonts/` under the OFL) |
| `.github/workflows/pages.yml` | Runs the check and deploys `site/` on every push to `main` |
| `tools/premerge.sh` | Local check before merging: pages parse, tags close, local links and anchors exist, no scripts or third-party assets |

Preview locally: `python3 -m http.server -d site 8000`, then open http://localhost:8000.

## Going live

1. The repository must be public: GitHub Pages on a private repository needs a paid plan.
2. Settings > Pages: set Source to "GitHub Actions".
3. Settings > Pages: set the custom domain `vigildex.ch` and tick "Enforce HTTPS" once the certificate is issued.
4. At the DNS host for vigildex.ch, add the GitHub Pages records: `A` records for the apex
   (185.199.108.153, 185.199.109.153, 185.199.110.153, 185.199.111.153) and, if wanted, a `CNAME` for
   `www` pointing to `bitsandbricks-ch.github.io`. Verify the domain for the organization
   (Settings > Pages > Verified domains) so nobody else can claim it.

`404.html` uses root-relative links, so it renders correctly on `vigildex.ch` but not on the
`bitsandbricks-ch.github.io/vigildex-site/` preview address.

Brand colours and the logo come from the Vigildex web UI (`web/src/theme/theme.ts` in the core repo).
