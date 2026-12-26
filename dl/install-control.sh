#!/usr/bin/env bash
# AtyaDB Control installer for Linux (Docker-based).
#
#   Online install:     ./install-control.sh install
#   Offline install:    ./install-control.sh install --offline atyadb-control-bundle-0.16.4.tgz
#   Make an air-gapped bundle (run on an internet-connected machine):
#                       ./install-control.sh bundle
#
# AtyaDB Control is the automation product (scan -> analyse -> fix with approvals, provisioning,
# backups and failover). It runs as a single Docker container and reaches your databases over the
# network with an executor login. The bundle is the offline equivalent of a package repository.
set -euo pipefail

IMAGE="${VDBA_IMAGE:-atyadb-control}"
TAG="${VDBA_TAG:-0.16.4}"
PORT="${VDBA_PORT:-8090}"
NAME="${VDBA_NAME:-atyadb-control}"
VOLUME="${VDBA_VOLUME:-atyadb-control-data}"
REGISTRY="${VDBA_REGISTRY:-atyadb}"   # Docker Hub; override for a private/offline registry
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
AtyaDB Control installer (Linux)

Usage:
  ./install-control.sh install [options]        Install and start AtyaDB Control
  ./install-control.sh bundle  [out.tgz]        Build an air-gapped bundle from a local/pulled image
  ./install-control.sh uninstall                Stop and remove the container (keeps the data volume)

Options for 'install':
  --offline FILE     Load the image from an air-gapped bundle instead of pulling
  --port N           Host port to publish (default ${PORT})
  --tag  T           Image tag (default ${TAG})
  --registry R       Registry to pull from (default ${REGISTRY})
  --name  N          Container name (default ${NAME})

Environment overrides: VDBA_IMAGE, VDBA_TAG, VDBA_PORT, VDBA_NAME, VDBA_VOLUME, VDBA_REGISTRY
EOF
}

do_bundle() {
  need_docker
  local out="${1:-atyadb-control-bundle-${TAG}.tgz}"
  local img; img="$(ref)"
  if ! docker image inspect "$img" >/dev/null 2>&1; then
    say "Image $img not present locally; pulling it to put in the bundle..."
    docker pull "$img"
  fi
  local work; work="$(mktemp -d)"
  say "Saving image $img ..."
  docker save "$img" | gzip > "$work/image.tar.gz"
  echo "$img" > "$work/image.ref"
  cp "$0" "$work/install-control.sh" 2>/dev/null || true
  say "Writing bundle $out ..."
  tar --force-local -C "$work" -czf "$out" .
  rm -rf "$work"
  say "Done. Copy $out to the air-gapped server and run:  ./install-control.sh install --offline $out"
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

  say "Starting AtyaDB Control ..."
  docker run -d --name "$NAME" -p "${PORT}:8090" \
    -v "${VOLUME}:/data" --restart unless-stopped "$img" >/dev/null

  say "Waiting for AtyaDB Control to become healthy ..."
  local i h
  for i in $(seq 1 30); do
    h="$(docker inspect -f '{{if .State.Health}}{{.State.Health.Status}}{{else}}none{{end}}' "$NAME" 2>/dev/null || echo none)"
    [ "$h" = "healthy" ] && break
    if [ "$h" = "none" ] && docker exec "$NAME" python -c "import urllib.request;urllib.request.urlopen('http://127.0.0.1:8090/api/health')" >/dev/null 2>&1; then
      break
    fi
    sleep 2
  done

  # AtyaDB Control's first administrator is created with a one-time setup code (not a token file).
  local code="" j
  for j in $(seq 1 8); do
    code="$(docker exec "$NAME" python -m app.auth setup-code 2>/dev/null | sed -E 's/^.*:[[:space:]]*//' || true)"
    [ -n "$code" ] && break
    sleep 1
  done
  echo
  say "AtyaDB Control is running."
  echo "   URL:          http://localhost:${PORT}/   (put it behind a TLS reverse proxy for production)"
  if [ -n "$code" ]; then
    echo "   Setup code:   ${code}"
    echo "   Open the URL and enter this code to create the first administrator."
  else
    echo "   An administrator may already exist. For a new setup code, run: docker exec ${NAME} python -m app.auth setup-code"
  fi
  echo "   Licence:      AtyaDB Control is licensed per server. Add your key under Settings after signing in."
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
