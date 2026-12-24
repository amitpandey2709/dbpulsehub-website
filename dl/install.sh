#!/usr/bin/env bash
# AtyaDB Sight installer for Linux (Docker-based).
#
#   Online install:     ./install.sh install
#   Offline install:    ./install.sh install --offline dbpulse-bundle-6.7.10.tgz
#   Make an air-gapped bundle (run on an internet-connected machine):
#                       ./install.sh bundle
#
# The bundle is the offline equivalent of a package repository: it is a tarball holding the hub's
# Docker image (docker save) plus the compose/install files, which you copy to an air-gapped server
# and import with "install --offline". No internet is needed on the target.
set -euo pipefail

IMAGE="${DBPULSE_IMAGE:-dbpulse-hub}"
TAG="${DBPULSE_TAG:-6.7.10}"
PORT="${DBPULSE_PORT:-8080}"
NAME="${DBPULSE_NAME:-dbpulse-hub}"
VOLUME="${DBPULSE_VOLUME:-dbpulse-data}"
REGISTRY="${DBPULSE_REGISTRY:-dbpulsehub}"   # Docker Hub; override for a private/offline registry
OFFLINE=""

say()  { printf '\033[1;36m==>\033[0m %s\n' "$*"; }
err()  { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; }
die()  { err "$*"; exit 1; }
ref()  { if [ -n "$REGISTRY" ]; then echo "$REGISTRY/$IMAGE:$TAG"; else echo "$IMAGE:$TAG"; fi; }

need_docker() {
  command -v docker >/dev/null 2>&1 || die "Docker is not installed. Install Docker Engine first: https://docs.docker.com/engine/install/"
  docker info >/dev/null 2>&1 || die "Cannot talk to the Docker daemon. Start Docker (or run with sufficient privileges)."
}

usage() {
  cat <<EOF
AtyaDB Sight installer (Linux)

Usage:
  ./install.sh install [options]        Install and start the hub
  ./install.sh bundle  [out.tgz]        Build an air-gapped bundle from a local/pulled image
  ./install.sh uninstall                Stop and remove the hub container (keeps the data volume)

Options for 'install':
  --offline FILE     Load the image from an air-gapped bundle instead of pulling
  --port N           Host port to publish (default ${PORT})
  --tag  T           Image tag (default ${TAG})
  --registry R       Registry to pull from (default ${REGISTRY})
  --name  N          Container name (default ${NAME})

Environment overrides: DBPULSE_IMAGE, DBPULSE_TAG, DBPULSE_PORT, DBPULSE_NAME, DBPULSE_VOLUME, DBPULSE_REGISTRY
EOF
}

do_bundle() {
  need_docker
  local out="${1:-dbpulse-bundle-${TAG}.tgz}"
  local img; img="$(ref)"
  if ! docker image inspect "$img" >/dev/null 2>&1; then
    say "Image $img not present locally; pulling it to put in the bundle..."
    docker pull "$img"
  fi
  local work; work="$(mktemp -d)"
  say "Saving image $img ..."
  docker save "$img" | gzip > "$work/image.tar.gz"
  echo "$img" > "$work/image.ref"
  # include the files needed to run it offline
  cp "$0" "$work/install.sh" 2>/dev/null || true
  for f in docker-compose.prod.yml; do [ -f "$f" ] && cp "$f" "$work/" || true; done
  [ -d deploy ] && cp -r deploy "$work/" || true
  say "Writing bundle $out ..."
  tar --force-local -C "$work" -czf "$out" .
  rm -rf "$work"
  say "Done. Copy $out to the air-gapped server and run:  ./install.sh install --offline $out"
}

do_install() {
  need_docker
  local img; img="$(ref)"
  if [ -n "$OFFLINE" ]; then
    [ -f "$OFFLINE" ] || die "Bundle not found: $OFFLINE"
    say "Importing image from $OFFLINE ..."
    local work; work="$(mktemp -d)"
    tar --force-local -C "$work" -xzf "$OFFLINE"
    gunzip -c "$work/image.tar.gz" | docker load
    [ -f "$work/image.ref" ] && img="$(cat "$work/image.ref")"
    rm -rf "$work"
  else
    say "Pulling $img ..."
    docker pull "$img"
  fi

  if docker ps -a --format '{{.Names}}' | grep -qx "$NAME"; then
    say "Removing existing container $NAME (the data volume $VOLUME is kept) ..."
    docker rm -f "$NAME" >/dev/null
  fi

  say "Starting the hub ..."
  docker run -d --name "$NAME" -p "${PORT}:8080" \
    -e DBPULSE_AUTH=1 -e DBPULSE_COOKIE_SECURE=auto \
    -v "${VOLUME}:/data" --restart unless-stopped "$img" >/dev/null

  say "Waiting for the hub to become healthy ..."
  local i
  for i in $(seq 1 30); do
    if docker exec "$NAME" python -c "import urllib.request;urllib.request.urlopen('http://127.0.0.1:8080/api/health')" >/dev/null 2>&1; then
      break
    fi
    sleep 2
  done

  # The setup token is written during startup; read it with a short retry to avoid a race.
  local token="" j
  for j in $(seq 1 8); do
    token="$(docker exec "$NAME" cat /data/first-admin-token.txt 2>/dev/null || true)"
    [ -n "$token" ] && break
    sleep 1
  done
  echo
  say "AtyaDB Sight is running."
  echo "   URL:          http://localhost:${PORT}/   (put it behind a TLS reverse proxy for production — see docs/DEPLOYMENT.md)"
  if [ -n "$token" ]; then
    echo "   Setup token:  ${token}"
    echo "   Open the URL and paste this token to create the first admin."
  else
    echo "   First admin may already exist. If not, run: docker exec ${NAME} cat /data/first-admin-token.txt"
  fi
  echo "   Data volume:  ${VOLUME}  (back this up — it holds the store and the encryption key)"
}

do_uninstall() {
  need_docker
  docker rm -f "$NAME" >/dev/null 2>&1 && say "Removed container $NAME. The data volume $VOLUME is kept (remove with: docker volume rm $VOLUME)." || say "No container named $NAME."
}

cmd="${1:-}"; shift || true
case "$cmd" in
  install)
    while [ $# -gt 0 ]; do case "$1" in
      --offline) OFFLINE="$2"; shift 2;;
      --port) PORT="$2"; shift 2;;
      --tag) TAG="$2"; shift 2;;
      --registry) REGISTRY="$2"; shift 2;;
      --name) NAME="$2"; shift 2;;
      -h|--help) usage; exit 0;;
      *) die "Unknown option: $1 (see --help)";;
    esac; done
    do_install;;
  bundle) do_bundle "${1:-}";;
  uninstall) do_uninstall;;
  -h|--help|"") usage;;
  *) die "Unknown command: $cmd (see --help)";;
esac
