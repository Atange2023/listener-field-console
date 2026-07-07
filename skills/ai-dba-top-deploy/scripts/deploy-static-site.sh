#!/bin/sh
set -eu

: "${APP_PATH:?Set APP_PATH, for example SuveyTool4MBA or listener}"
: "${SOURCE_TAR:?Set SOURCE_TAR to a tar archive already present on this server}"

REMOTE_ROOT="${REMOTE_ROOT:-/root/20260319121031_20260422234515}"
BUILD_MODE="${BUILD_MODE:-static}"
BASE_PATH="${BASE_PATH:-/$APP_PATH/}"
NGINX_CONTAINER="${NGINX_CONTAINER:-index-portal-https}"

STAMP="$(date +%Y%m%d%H%M%S)"
BUILD="/root/${APP_PATH}-build-${STAMP}"
TARGET="${REMOTE_ROOT}/${APP_PATH}"

mkdir -p "$BUILD"
tar -xf "$SOURCE_TAR" -C "$BUILD"

case "$BUILD_MODE" in
  static)
    SOURCE_DIR="$BUILD"
    ;;
  node-vite)
    docker run --rm \
      -v "$BUILD:/app" \
      -w /app \
      node:20-alpine \
      sh -lc "npm ci && npm run build -- --base=${BASE_PATH}"
    SOURCE_DIR="$BUILD/dist"
    ;;
  *)
    echo "Unsupported BUILD_MODE: $BUILD_MODE" >&2
    echo "Use BUILD_MODE=static or BUILD_MODE=node-vite" >&2
    exit 2
    ;;
esac

if [ ! -d "$SOURCE_DIR" ]; then
  echo "Build output not found: $SOURCE_DIR" >&2
  exit 3
fi

if [ -e "$TARGET" ]; then
  mv "$TARGET" "${TARGET}.bak-${STAMP}"
fi

mkdir -p "$TARGET"
cp -a "$SOURCE_DIR/." "$TARGET/"

find "$TARGET" -maxdepth 2 -type f | sort

if docker ps --format '{{.Names}}' | grep -qx "$NGINX_CONTAINER"; then
  docker exec "$NGINX_CONTAINER" nginx -t
else
  echo "Nginx container not found: $NGINX_CONTAINER" >&2
fi
