---
name: ai-dba-top-deploy
description: Use when publishing, updating, verifying, or recovering static pages, Vite/React tools, or portfolio entries on ai-dba.top, the Tencent Lighthouse server at 150.158.17.180, or its Docker/nginx host named index-portal-https.
---

# AI DBA Top Deploy

## Overview

Use this skill to safely publish local tools to `ai-dba.top` with the same deployment pattern that previously worked: build locally or inside Docker, copy artifacts into the server web root, keep timestamped backups, validate nginx, and verify public HTTPS routes.

Core principle: treat every publish as a reversible production change. Discover the live path first, back up before replacing, then verify from both the server and the public URL.

## First Moves

1. Read `references/ai-dba-top-runbook.md` before touching the server.
2. Confirm the user has provided an SSH route for `root@150.158.17.180` or an SSH alias. Do not invent private-key paths.
3. Identify the app type:
   - Single static file: publish as `index.html` under the desired route directory, or replace the site root homepage.
   - Static directory: publish the directory contents to the route directory.
   - Vite/React app: build with the correct base path, then publish `dist/`.
4. Confirm the public route, for example `/business_radar/`, `/SuveyTool4MBA/`, or `/listener/`.
5. Create a backup on the server before replacing anything.

## Deployment Pattern

For Vite/React apps under a subpath, use the route as the base path:

```bash
npm ci
npm run build -- --base=/ROUTE/
```

For server-side reproducibility, adapt `scripts/deploy-static-site.sh`. It supports:

- publishing a prebuilt directory or single HTML file
- building a Node/Vite project inside `node:20-alpine`
- timestamped backup of the previous deployment directory
- optional nginx validation inside `index-portal-https`

Keep secrets outside the skill. The remote Codex should ask for or use the user's configured SSH agent, SSH alias, or provided key path at execution time.

## Verification Contract

Do not call the publish complete until these checks pass:

1. `docker exec index-portal-https nginx -t` succeeds if that container is present.
2. The target files exist under the expected remote route directory.
3. Public HTTPS responds successfully, for example `curl -I https://ai-dba.top/ROUTE/`.
4. The page is visually checked in a browser or screenshot when the change is UI-facing.
5. Chinese text remains UTF-8 and is not mojibake.

## Common Mistakes

| Mistake | Fix |
|---|---|
| Building Vite without `--base=/route/` | Rebuild with the public route base before publishing. |
| Replacing live files without backup | Move the old directory or file to `.bak-YYYYMMDDHHMMSS` first. |
| Trusting a downloaded remote HTML file that shows mojibake | Use the local UTF-8 source or inspect server bytes/headers before overwriting. |
| Editing nginx before knowing the container config | Inspect `/etc/nginx/conf.d/default.conf` inside `index-portal-https` first. |
| Stopping after file copy | Run nginx, HTTP, and visual checks before reporting success. |

## Resources

- `references/ai-dba-top-runbook.md`: concrete server facts, command templates, known routes, backup and rollback steps.
- `scripts/deploy-static-site.sh`: parameterized server-side deployment helper for static files and Node/Vite builds.
