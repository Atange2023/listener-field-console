# ai-dba.top Deployment Runbook

## Known Successful Environment

- Public domain: `https://ai-dba.top`
- Server IP observed in prior deployment: `150.158.17.180`
- SSH user used previously: `root`
- HTTPS/nginx Docker container observed previously: `index-portal-https`
- Nginx config path inside container: `/etc/nginx/conf.d/default.conf`
- Host web root used by a successful deploy script: `/root/20260319121031_20260422234515`
- Successful route example: `/SuveyTool4MBA/` deployed to `/root/20260319121031_20260422234515/SuveyTool4MBA`

These are discovered facts, not credentials. A remote Codex must get SSH access details from the user or the remote machine's existing SSH config.

## Discovery Commands

Use these before changing anything:

```bash
ssh root@150.158.17.180 'pwd; ls -la /root; docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Ports}}"'
ssh root@150.158.17.180 'docker exec index-portal-https nginx -t'
ssh root@150.158.17.180 'docker exec index-portal-https sh -lc "sed -n '\''1,220p'\'' /etc/nginx/conf.d/default.conf"'
ssh root@150.158.17.180 'find /root/20260319121031_20260422234515 -maxdepth 2 -type f | sort | head -200'
```

If `index-portal-https` is not present, locate the active nginx container:

```bash
ssh root@150.158.17.180 'docker ps --format "{{.Names}}" | grep -Ei "nginx|portal|https"'
```

## Route Inventory From Prior Home Page

The ai-dba.top home page previously linked these routes:

```text
/business_radar/
/aigc_marketing/
/data_decision/
/ai-equity
/listener/
/novel-tool
/html-studio
/markdown-tool
/style-guide
/openclaw-media-workflow/
/SuveyTool4MBA/
/TAF3/
```

Use trailing slash consistently for Vite apps and directory-style static sites.

## Static Single-Page Publish

Use for a single HTML tool such as `listener-app.html`.

1. Choose the public route, for example `/listener/`.
2. Create a local staging directory with `index.html`.
3. Upload a tarball to `/root`.
4. On the server, back up the current target and extract into the route directory.

Server-side command pattern:

```bash
STAMP="$(date +%Y%m%d%H%M%S)"
ROOT="/root/20260319121031_20260422234515"
ROUTE="listener"
TARGET="$ROOT/$ROUTE"
UPLOAD="/root/listener-release.tar"

mkdir -p "$TARGET"
if [ -e "$TARGET" ]; then mv "$TARGET" "$TARGET.bak-$STAMP"; fi
mkdir -p "$TARGET"
tar -xf "$UPLOAD" -C "$TARGET"
find "$TARGET" -maxdepth 2 -type f | sort
docker exec index-portal-https nginx -t
```

## Vite/React Publish

Prior successful script for `SuveyTool4MBA` used:

```bash
docker run --rm \
  -v "$BUILD:/app" \
  -w /app \
  node:20-alpine \
  sh -lc 'npm ci && npm run build -- --base=/SuveyTool4MBA/'
```

Then it backed up `/root/20260319121031_20260422234515/SuveyTool4MBA` and copied `dist/.` into that directory.

For any new Vite route, replace `SuveyTool4MBA` with the exact public route:

```bash
npm run build -- --base=/new-route/
```

If assets 404 after deployment, the base path is the first suspect.

## Reusable Server Helper

The bundled `scripts/deploy-static-site.sh` is meant to run on the server after a release tarball is uploaded:

```bash
APP_PATH="SuveyTool4MBA" \
SOURCE_TAR="/root/SuveyTool4MBA.tar" \
BUILD_MODE="node-vite" \
BASE_PATH="/SuveyTool4MBA/" \
REMOTE_ROOT="/root/20260319121031_20260422234515" \
sh deploy-static-site.sh
```

For prebuilt static files:

```bash
APP_PATH="listener" \
SOURCE_TAR="/root/listener-release.tar" \
BUILD_MODE="static" \
REMOTE_ROOT="/root/20260319121031_20260422234515" \
sh deploy-static-site.sh
```

## Verification

Run server checks:

```bash
ssh root@150.158.17.180 'docker exec index-portal-https nginx -t'
ssh root@150.158.17.180 'find /root/20260319121031_20260422234515/ROUTE -maxdepth 2 -type f | sort | head -80'
```

Run public checks:

```bash
curl -I https://ai-dba.top/ROUTE/
curl -L https://ai-dba.top/ROUTE/ | head
```

For UI changes, open the page or take a screenshot. Check desktop and mobile width if layout changed.

## Encoding Guardrail

Keep local source files as UTF-8. A previous local `index-ai-dba-home.remote.before-update.html` was readable UTF-8, while later files captured from the public site appeared as mojibake in local tools. Do not use a mojibake capture as the source of truth. If Chinese text looks broken, stop and verify:

```bash
file -bi index.html
python - <<'PY'
from pathlib import Path
p = Path("index.html")
p.read_text(encoding="utf-8")
print("utf-8 ok")
PY
```

If a Windows shell is involved, prefer archive upload plus server-side extraction over pasting HTML through a terminal.

## Rollback

List backups:

```bash
ssh root@150.158.17.180 'ls -ld /root/20260319121031_20260422234515/ROUTE*'
```

Rollback pattern:

```bash
STAMP="$(date +%Y%m%d%H%M%S)"
ROOT="/root/20260319121031_20260422234515"
ROUTE="ROUTE"
mv "$ROOT/$ROUTE" "$ROOT/$ROUTE.bad-$STAMP"
mv "$ROOT/$ROUTE.bak-YYYYMMDDHHMMSS" "$ROOT/$ROUTE"
docker exec index-portal-https nginx -t
```

Then repeat public HTTPS and visual checks.
