#!/usr/bin/env bash
# =============================================================================
# ReadyStack Kubernetes Node: offline reproducible rebuild of the HOST TARBALL.
#
# Rebuilds kubernetesnode-v1.36.6-linux-amd64.tar.gz (the tree install-node.sh installs, the same tree as the image's
# filesystem) from THIS ARCHIVE ALONE, with no network, exactly as ./BUILD_OFFLINE.sh rebuilds the image: the pinned
# BuildKit loaded from toolchain/, every FROM remapped to its vendored OCI layout (BASES.tsv), --network=none,
# --no-cache, SOURCE_DATE_EPOCH from SOURCE_DATE_EPOCH.txt; then the Dockerfile's `tarball` target.
#
#   ./BUILD_TARBALL.sh            writes ./tarball/kubernetesnode-v1.36.6-linux-amd64.tar.gz and its .sha256
#   ./BUILD_TARBALL.sh SHA256     the same, and fails unless the tarball's sha256 is SHA256 (the published one)
#
# Requirements: linux/amd64 Docker host, docker buildx >= 0.30, jq. No git, no registry access.
# =============================================================================
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
KIT="$PWD"
WANT="${1:-}"
fail(){ echo "ERROR: $*" >&2; exit 1; }
command -v docker >/dev/null || fail "docker not found"
command -v jq >/dev/null || fail "jq not found"
[ "$(docker version -f '{{.Server.Arch}}' 2>/dev/null)" = amd64 ] || fail "this bundle is linux/amd64 only"
[ -f SOURCE_DATE_EPOCH.txt ] || fail "SOURCE_DATE_EPOCH.txt missing: not a reproducible archive"
SDE=$(tr -dc '0-9' < SOURCE_DATE_EPOCH.txt)
DOCKERFILE=$(cat DOCKERFILE_NAME.txt 2>/dev/null || echo Dockerfile.offline.pinned)
[ -f "$DOCKERFILE" ] || fail "$DOCKERFILE missing"

BK_TAG=$(cat toolchain/BUILDKIT_TAG.txt)
docker load -i toolchain/buildkit.tar >/dev/null
BK_LOCAL="readystack.invalid/buildkit:pinned"
docker tag "$BK_TAG" "$BK_LOCAL"
BUILDER="readystack-tarball-$$"
docker buildx create --name "$BUILDER" --driver docker-container --driver-opt "image=$BK_LOCAL" --bootstrap >/dev/null
trap 'docker buildx rm "$BUILDER" >/dev/null 2>&1 || true' EXIT

CTX=()
while IFS=$'\t' read -r ref path; do
  [ -z "${ref:-}" ] && continue
  [ -d "$path" ] || fail "vendored base layout missing: $path"
  d=$(jq -r '.manifests[0].digest' "$path/index.json")
  CTX+=(--build-context "$ref=oci-layout://$KIT/$path@$d")
done < BASES.tsv

rm -rf tarball
echo "==> building the host tarball (--network=none, SOURCE_DATE_EPOCH=$SDE, target tarball)"
docker buildx build --builder "$BUILDER" --no-cache --network=none \
  --provenance=false --sbom=false --platform=linux/amd64 \
  --build-arg "SOURCE_DATE_EPOCH=$SDE" "${CTX[@]}" \
  -f "$DOCKERFILE" --target tarball -o "type=local,dest=$KIT/tarball" .
T=$(ls tarball/*.tar.gz)
GOT=$(sha256sum "$T" | cut -c1-64)
( cd tarball && sha256sum -c "$(basename "$T").sha256" >/dev/null ) || fail "the tarball does not match the .sha256 the build wrote"
echo "TARBALL=$T"
echo "TARBALL_SHA256=$GOT"
if [ -n "$WANT" ]; then
  [ "$GOT" = "$WANT" ] || fail "TARBALL MISMATCH: rebuilt $GOT, published $WANT"
  echo "==> TARBALL MATCH: this archive reproduces the published host tarball bit for bit."
fi
