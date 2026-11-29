# =====================================================================
# Kubernetes Node v1.36.6 L-009 HERMETIC OFFLINE BUILD: the canonical, attestation-producing build. build_kit runs
#   docker buildx build --builder readystack-builder-max --network=none
#     --attest type=provenance,mode=max,version=v1 --attest type=sbom --push <directory context>
# Pinned-public-base + vendored model: golang 1.26.10 pinned BY DIGEST (BASE_IMAGE_DIGESTS.lock) is the only base;
# vendored/*-src are fully vendored Go trees (vendored/kubernetesnode-src is kubernetes v1.36.6; GOPROXY=off, vendor/);
# vendored/libseccomp is the libseccomp release tarball runc links statically (and Debian's gperf .deb its configure needs), vendored/k8s-release-templates the systemd units of the official packages.
# Dockerfile and Dockerfile.offline are byte copies of this file (the repo-wide convention).
#
# SHAPE: a HOST BUNDLE. The image is FROM scratch and holds only the files a kubeadm node's host needs, at the paths
# they are installed to: /usr/local/bin (kubelet, kubeadm, kubectl, containerd, containerd-shim-runc-v2, ctr, runc,
# crictl), /opt/cni/bin (the CNI plugins), /etc/systemd/system (kubelet.service + kubeadm's 10-kubeadm.conf drop-in,
# containerd.service), /etc/containerd (config and registry hosts.toml templates), /etc/crictl.yaml, /etc/default/kubelet,
# /etc/modules-load.d and /etc/sysctl.d, and /usr/local/share/kubernetesnode (VERSIONS, SHA256SUMS, licences). Every
# binary is static, so each one runs in this image with no OS underneath. The image runs no service: its default user is
# 65534:65534 (nobody) and its default command prints kubeadm's version. The same tree is also packed as a
# deterministic tarball (target `tarball`) that install-node.sh unpacks on an Ubuntu 24.04 host.
# =====================================================================

# --- kubernetes v1.36.6: kubelet, kubeadm, kubectl ----------------------------------------------------------------------
FROM golang:1.26.11-bookworm@sha256:dc40a13b61304647ed7e5d581d246b86413dfc29d63c6d018310feb93cd98fc0 AS kubernetes-build
WORKDIR /k8s
COPY vendored/kubernetesnode-src/ .
ENV CGO_ENABLED=0 GOTOOLCHAIN=local GOFLAGS=-buildvcs=false GOPROXY=off
# upstream hack/lib/golang.sh + version.sh: tags selinux,notest,grpcnotrace; -trimpath -s -w; gitVersion/gitCommit/
# gitTreeState/gitMajor/gitMinor/buildDate stamped into both version packages; buildDate is the tag commit's committer
# date (SOURCE_DATE_EPOCH). All three are static (CGO_ENABLED=0). go.work + the workspace vendor/ (no network).
RUN V=v1.36.6 C=1b2171b110bb2a2542e1322035c6583ec86eb976 D=2026-10-27T12:02:52Z L="-s -w" && \
    for p in k8s.io/client-go/pkg/version k8s.io/component-base/version; do \
      L="$L -X $p.gitVersion=$V -X $p.gitCommit=$C -X $p.gitTreeState=clean -X $p.gitMajor=1 -X $p.gitMinor=36 -X $p.buildDate=$D"; \
    done && mkdir -p /out && \
    go build -trimpath -tags selinux,notest,grpcnotrace -ldflags "$L" -o /out/ ./cmd/kubelet ./cmd/kubeadm ./cmd/kubectl && \
    /out/kubelet --version | grep -qx 'Kubernetes v1.36.6' && \
    /out/kubeadm version -o short | grep -qx 'v1.36.6' && /out/kubectl version --client | grep -q 'Client Version: v1.36.6'

# --- containerd v2.3.7 (Makefile: version.Version/Revision/Package; the shim with no_grpc as upstream; CGO off, so no
#     btrfs snapshotter) ---------------------------------------------------------------------------------------------
FROM golang:1.26.11-bookworm@sha256:dc40a13b61304647ed7e5d581d246b86413dfc29d63c6d018310feb93cd98fc0 AS containerd-build
WORKDIR /containerd
COPY vendored/containerd-src/ .
ENV CGO_ENABLED=0 GOTOOLCHAIN=local GOWORK=off GOFLAGS="-mod=vendor -buildvcs=false" GOPROXY=off
RUN P=github.com/containerd/containerd/v2 && \
    L="-s -w -X $P/version.Version=v2.3.7 -X $P/version.Revision=6f589cf13dc01a5b493911355427e05b2ff005d7 -X $P/version.Package=$P" && \
    mkdir -p /out && \
    go build -trimpath -tags "no_btrfs urfave_cli_no_docs" -ldflags "$L" -o /out/ ./cmd/containerd ./cmd/ctr && \
    go build -trimpath -tags "no_btrfs urfave_cli_no_docs no_grpc" -ldflags "$L" -o /out/ ./cmd/containerd-shim-runc-v2 && \
    /out/containerd --version | grep -q ' v2.3.7 6f589cf13dc01a5b493911355427e05b2ff005d7$' && \
    /out/ctr --version | grep -q ' v2.3.7$'

# --- runc v1.5.2, STATIC like upstream's release binary (script/release_build.sh: libseccomp built from its release
#     tarball, `make static`: -buildmode=pie, -linkmode external -extldflags -static-pie, tags seccomp urfave_cli_no_docs
#     netgo osusergo, -w -s -buildid=). The C compiler is the pinned golang image's gcc. libpathrs (an optional Rust
#     library in upstream's default tags) is not built: runc then uses its pure-Go path-safety code (pathrs-lite). ------
FROM golang:1.26.11-bookworm@sha256:dc40a13b61304647ed7e5d581d246b86413dfc29d63c6d018310feb93cd98fc0 AS runc-build
ARG SOURCE_DATE_EPOCH=1795557589
COPY static-sbom.py /usr/local/bin/static-sbom.py
WORKDIR /seccomp
COPY vendored/libseccomp/ /seccomp/dist/
RUN dpkg -i /seccomp/dist/build-debs/gperf_*.deb >/dev/null && command -v gperf >/dev/null && \
    cd /seccomp/dist && sha256sum --strict -c SHA256SUMS && cd /seccomp && \
    tar -xzf dist/libseccomp-2.6.1.tar.gz && cd libseccomp-2.6.1 && \
    ./configure --prefix=/opt/seccomp --libdir=/opt/seccomp/lib --enable-static --disable-shared >/dev/null && \
    make -j"$(nproc)" >/dev/null && make install >/dev/null && \
    test -f /opt/seccomp/lib/libseccomp.a && ! ls /opt/seccomp/lib/libseccomp.so* >/dev/null 2>&1
WORKDIR /runc
COPY vendored/runc-src/ .
ENV CGO_ENABLED=1 GOTOOLCHAIN=local GOWORK=off GOFLAGS="-mod=vendor -buildvcs=false" GOPROXY=off \
    PKG_CONFIG_PATH=/opt/seccomp/lib/pkgconfig
RUN mkdir -p /out && go build -trimpath -buildmode=pie -tags "seccomp urfave_cli_no_docs netgo osusergo" \
      -ldflags "-X main.gitCommit=v1.5.2-0-g29dd3dc2 -linkmode external -extldflags -static-pie -w -s -buildid=" \
      -o /out/runc . && \
    /out/runc --version | grep -q '^runc version 1.5.2$' && /out/runc --version | grep -qx 'libseccomp: 2.6.1' && \
    ! readelf -l /out/runc | grep -q 'INTERP' && cp /seccomp/libseccomp-2.6.1/LICENSE /out/libseccomp.LICENSE && \
    python3 /usr/local/bin/static-sbom.py /out/sbom/runc.spdx.json runc-1.5.2-static-links /usr/local/bin/runc \
      deb:libc6-dev deb:libgcc-12-dev \
      "src:libseccomp|2.6.1|pkg:github/seccomp/libseccomp@v2.6.1|cpe:2.3:a:libseccomp_project:libseccomp:2.6.1:*:*:*:*:*:*:*|https://github.com/seccomp/libseccomp/releases/download/v2.6.1/libseccomp-2.6.1.tar.gz|LGPL-2.1-only"
# runc is static-pie: glibc (libc6-dev's libc.a), libgcc and libseccomp 2.6.1 are copied into it, which no scanner can
# see in a binary. static-sbom.py declares them at their exact versions (the builder's packages, the vendored tarball)
# in an SPDX document the image ships under /usr/local/share/readystack/sbom/ (owner rule 2026-10-28).

# --- CNI plugins v1.9.1: the full Linux set build_linux.sh builds (plugins/{meta,main,ipam}/* except windows) ---------
FROM golang:1.26.11-bookworm@sha256:dc40a13b61304647ed7e5d581d246b86413dfc29d63c6d018310feb93cd98fc0 AS cni-build
WORKDIR /cni
COPY vendored/cni-src/ .
ENV CGO_ENABLED=0 GOTOOLCHAIN=local GOWORK=off GOFLAGS="-mod=vendor -buildvcs=false" GOPROXY=off
RUN mkdir -p /out && set -- && for d in plugins/meta/* plugins/main/* plugins/ipam/*; do \
      [ -d "$d" ] && [ "$(basename "$d")" != windows ] && set -- "$@" "./$d"; done && \
    go build -trimpath \
      -ldflags "-s -w -X github.com/containernetworking/plugins/pkg/utils/buildversion.BuildVersion=v1.9.1" -o /out/ "$@" && \
    test "$(ls /out | wc -l)" = 18 && /out/bridge 2>&1 | grep -q '^CNI bridge plugin v1.9.1$'

# --- crictl v1.36.0 (hack/release.sh: CGO off, Version = the tag) -------------------------------------------------------
FROM golang:1.26.11-bookworm@sha256:dc40a13b61304647ed7e5d581d246b86413dfc29d63c6d018310feb93cd98fc0 AS critools-build
WORKDIR /critools
COPY vendored/critools-src/ .
ENV CGO_ENABLED=0 GOTOOLCHAIN=local GOWORK=off GOFLAGS="-mod=vendor -buildvcs=false" GOPROXY=off
RUN mkdir -p /out && go build -trimpath -ldflags "-s -w -X sigs.k8s.io/cri-tools/pkg/version.Version=v1.36.0" \
      -o /out/crictl ./cmd/crictl && /out/crictl --version | grep -qx 'crictl version v1.36.0'

# --- the systemd units: kubelet.service and 10-kubeadm.conf exactly as the official debs install them (krel's debbuild
#     step rewrites /etc/sysconfig/kubelet to /etc/default/kubelet), with the binary path moved from /usr/bin to
#     /usr/local/bin (kubernetes.io's "without a package manager" install does the same sed); containerd.service is
#     containerd v2.3.7's own, unchanged (it already runs /usr/local/bin/containerd) ---------------------------------
FROM golang:1.26.11-bookworm@sha256:dc40a13b61304647ed7e5d581d246b86413dfc29d63c6d018310feb93cd98fc0 AS units
COPY vendored/k8s-release-templates/ /tpl/
COPY vendored/containerd-src/containerd.service /tpl/containerd.service
RUN cd /tpl && sha256sum --strict -c SHA256SUMS && \
    mkdir -p /out/etc/systemd/system/kubelet.service.d /out/etc/default && \
    sed 's:/usr/bin/kubelet:/usr/local/bin/kubelet:g' kubelet.service > /out/etc/systemd/system/kubelet.service && \
    sed -e 's:/usr/bin/kubelet:/usr/local/bin/kubelet:g' -e 's;/etc/sysconfig/kubelet;/etc/default/kubelet;g' 10-kubeadm.conf \
      > /out/etc/systemd/system/kubelet.service.d/10-kubeadm.conf && \
    cp kubelet.env /out/etc/default/kubelet && cp containerd.service /out/etc/systemd/system/containerd.service && \
    grep -qx 'ExecStart=/usr/local/bin/kubelet' /out/etc/systemd/system/kubelet.service && \
    grep -qx 'ExecStart=/usr/local/bin/kubelet $KUBELET_KUBECONFIG_ARGS $KUBELET_CONFIG_ARGS $KUBELET_KUBEADM_ARGS $KUBELET_EXTRA_ARGS' \
      /out/etc/systemd/system/kubelet.service.d/10-kubeadm.conf && \
    grep -qx 'EnvironmentFile=-/etc/default/kubelet' /out/etc/systemd/system/kubelet.service.d/10-kubeadm.conf && \
    grep -qx 'ExecStart=/usr/local/bin/containerd' /out/etc/systemd/system/containerd.service && \
    ! grep -rq '/usr/bin/kubelet\|/etc/sysconfig' /out

# --- the tree: every file at its host path, root-owned, fixed modes ----------------------------------------------------
FROM golang:1.26.11-bookworm@sha256:dc40a13b61304647ed7e5d581d246b86413dfc29d63c6d018310feb93cd98fc0 AS rootfs
COPY --from=kubernetes-build /out/kubelet /out/kubeadm /out/kubectl /rootfs/usr/local/bin/
COPY --from=containerd-build /out/containerd /out/containerd-shim-runc-v2 /out/ctr /rootfs/usr/local/bin/
COPY --from=runc-build /out/runc /rootfs/usr/local/bin/runc
COPY --from=runc-build /out/sbom/ /rootfs/usr/local/share/readystack/sbom/
COPY --from=critools-build /out/crictl /rootfs/usr/local/bin/crictl
COPY --from=cni-build /out/ /rootfs/opt/cni/bin/
COPY --from=units /out/ /rootfs/
COPY containerd-config.toml.tmpl containerd-registry-auth.toml.tmpl /rootfs/etc/containerd/
COPY hosts.toml.tmpl /rootfs/etc/containerd/certs.d/docker.io/hosts.toml.tmpl
COPY hosts.toml.tmpl /rootfs/etc/containerd/certs.d/registry.k8s.io/hosts.toml.tmpl
COPY hosts.toml.tmpl /rootfs/etc/containerd/certs.d/quay.io/hosts.toml.tmpl
COPY hosts.toml.tmpl /rootfs/etc/containerd/certs.d/_local-registry/hosts.toml.tmpl
COPY crictl.yaml /rootfs/etc/crictl.yaml
COPY modules-load.conf /rootfs/etc/modules-load.d/kubernetes.conf
COPY sysctl.conf /rootfs/etc/sysctl.d/99-kubernetes.conf
COPY --from=runc-build /out/libseccomp.LICENSE /rootfs/usr/local/share/kubernetesnode/licenses/libseccomp-2.6.1.LICENSE
COPY --from=runc-build /usr/share/doc/libc6-dev/copyright /rootfs/usr/local/share/kubernetesnode/licenses/glibc-2.36.copyright
COPY vendored/kubernetesnode-src/LICENSE /rootfs/usr/local/share/kubernetesnode/licenses/kubernetes.LICENSE
COPY vendored/containerd-src/LICENSE /rootfs/usr/local/share/kubernetesnode/licenses/containerd.LICENSE
COPY vendored/containerd-src/NOTICE /rootfs/usr/local/share/kubernetesnode/licenses/containerd.NOTICE
COPY vendored/runc-src/LICENSE /rootfs/usr/local/share/kubernetesnode/licenses/runc.LICENSE
COPY vendored/runc-src/NOTICE /rootfs/usr/local/share/kubernetesnode/licenses/runc.NOTICE
COPY vendored/cni-src/LICENSE /rootfs/usr/local/share/kubernetesnode/licenses/cni-plugins.LICENSE
COPY vendored/critools-src/LICENSE /rootfs/usr/local/share/kubernetesnode/licenses/cri-tools.LICENSE
COPY vendored/k8s-release-templates/LICENSE /rootfs/usr/local/share/kubernetesnode/licenses/kubernetes-release.LICENSE
COPY vendored/k8s-release-templates/SOURCE /rootfs/usr/local/share/kubernetesnode/licenses/kubernetes-release.SOURCE
RUN chown -R 0:0 /rootfs && find /rootfs -type d -exec chmod 0755 {} + && find /rootfs -type f -exec chmod 0644 {} + && \
    chmod 0755 /rootfs/usr/local/bin/* /rootfs/opt/cni/bin/* && \
    for b in /rootfs/usr/local/bin/* /rootfs/opt/cni/bin/*; do \
      ! readelf -l "$b" | grep -q INTERP || { echo "$b is dynamically linked: it cannot run on a host-independent tree" >&2; exit 1; }; \
      v=$(go version "$b" | awk '{print $2}'); \
      [ "$(printf '%s\n%s\n' go1.26.11 "$v" | sort -V | head -n1)" = go1.26.11 ] || \
        { echo "$b was built with '$v', older than the go1.26.11 floor" >&2; exit 1; }; done && \
    test "$(ls /rootfs/usr/local/bin | wc -l)" = 8 && test "$(ls /rootfs/opt/cni/bin | wc -l)" = 18 && \
    test ! -e /rootfs/var/cache/ldconfig/aux-cache && test ! -e /rootfs/var/log

# --- every binary runs from the tree as the non-root user (65534), the image's own default user ------------------------
FROM golang:1.26.11-bookworm@sha256:dc40a13b61304647ed7e5d581d246b86413dfc29d63c6d018310feb93cd98fc0 AS verify
COPY --from=rootfs /rootfs/ /tree/
USER 65534:65534
ENV HOME=/tmp
RUN set -e; B=/tree/usr/local/bin; C=/tree/opt/cni/bin; O=/tmp/VERSIONS; \
    { echo "# Kubernetes Node v1.36.6: every binary's own version report, run as uid $(id -u) at build time"; \
      echo "## kubelet --version"; $B/kubelet --version; \
      echo "## kubeadm version -o short"; $B/kubeadm version -o short; \
      echo "## kubectl version --client"; $B/kubectl version --client; \
      echo "## containerd --version"; $B/containerd --version; \
      echo "## containerd-shim-runc-v2 -v"; $B/containerd-shim-runc-v2 -v; \
      echo "## ctr --version"; $B/ctr --version; \
      echo "## runc --version"; $B/runc --version; \
      echo "## crictl --version"; $B/crictl --version; \
      for p in $(ls $C); do echo "## $p (CNI plugin, no CNI_COMMAND)"; $C/$p 2>&1 | head -1 || true; done; \
      echo "## go version (toolchain recorded in each binary)"; \
      for b in $B/* $C/*; do printf '%s %s\n' "${b#/tree}" "$(go version "$b" | awk '{print $2}')"; done; } > $O && \
    grep -qx 'Kubernetes v1.36.6' $O && grep -qx 'runc version 1.5.2' $O && grep -qx 'libseccomp: 2.6.1' $O && \
    grep -qx 'crictl version v1.36.0' $O && test "$(grep -c '^CNI .* plugin v1.9.1$' $O)" = 18 && \
    ! grep -v '^#' $O | grep -E '^/(usr|opt)/' | grep -v " $(go env GOVERSION)\$" && cat $O

# --- the bundle: the tree + its own checksums, and the deterministic tarball of exactly that tree ----------------------
FROM rootfs AS bundle
ARG SOURCE_DATE_EPOCH=1795557589
COPY --from=verify --chown=0:0 --chmod=0644 /tmp/VERSIONS /rootfs/usr/local/share/kubernetesnode/VERSIONS
# Tarball: names sorted, every mtime = SOURCE_DATE_EPOCH, owner 0:0 numeric, GNU format (no pax atime/ctime), gzip -n
# (no name or time in the gzip header); GNU tar and gzip are the pinned golang image's. SHA256SUMS lists every file of the
# tree (install-node.sh checks it before it installs anything).
RUN : "${SOURCE_DATE_EPOCH:?SOURCE_DATE_EPOCH must be set for a reproducible build}" && \
    cd /rootfs && find . -type f ! -path ./usr/local/share/kubernetesnode/SHA256SUMS -printf '%P\0' | LC_ALL=C sort -z \
      | xargs -0 sha256sum > usr/local/share/kubernetesnode/SHA256SUMS && \
    chmod 0644 usr/local/share/kubernetesnode/SHA256SUMS && mkdir -p /out && \
    LC_ALL=C tar --sort=name --format=gnu --numeric-owner --owner=0 --group=0 --mtime="@${SOURCE_DATE_EPOCH}" \
      -C /rootfs -cf - etc opt usr | gzip -9 -n > /out/kubernetesnode-v1.36.6-linux-amd64.tar.gz && \
    (cd /out && sha256sum kubernetesnode-v1.36.6-linux-amd64.tar.gz > kubernetesnode-v1.36.6-linux-amd64.tar.gz.sha256) && \
    cat /out/*.sha256

# `docker buildx build --target tarball -o type=local,dest=<dir>` writes the tarball and its .sha256
FROM scratch AS tarball
COPY --from=bundle /out/ /

FROM scratch
ARG SOURCE_DATE_EPOCH=1795557589
COPY --from=bundle /rootfs/ /
ENV PATH=/usr/local/bin:/opt/cni/bin
USER 65534:65534
CMD ["/usr/local/bin/kubeadm", "version", "-o", "short"]
# >>> readystack OCI labels: strategies/kubernetesnode.json image_labels plus the standard OCI labels,
# the set a generated kit carries (gen_dockerfile.label_lines). Written by scripts/kit_migrations.py;
# scripts/retarget.py re-renders it with every retarget. Never edit it by hand.
LABEL org.opencontainers.image.title="Kubernetes Node"
LABEL org.opencontainers.image.version="v1.36.6-CE-scratch-r4"
LABEL org.opencontainers.image.licenses="Apache-2.0 AND LGPL-2.1-only AND LGPL-2.1-or-later"
LABEL org.opencontainers.image.source="https://github.com/kubernetes/kubernetes"
LABEL org.opencontainers.image.vendor="ReadyStack.dev"
LABEL org.opencontainers.image.revision="1b2171b110bb2a2542e1322035c6583ec86eb976"
LABEL org.opencontainers.image.description="The host side of a kubeadm node, built from source and reproducible bit for bit: kubelet, kubeadm and kubectl v1.36.6, containerd v2.3.7, a static runc v1.5.2, the CNI plugins v1.9.1 and crictl v1.36.0, with their systemd units and containerd configuration, as one image and a tarball the build kit rebuilds."
# <<< readystack OCI labels
