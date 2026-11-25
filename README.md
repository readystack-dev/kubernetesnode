# Kubernetes Node: ReadyStack build kit

The offline build kit for the Docker image `readystack/kubernetesnode:v1.36.6-CE-scratch-r3`. It holds what the image is built from (upstream source, base images, toolchain, pinned dependencies) and the documents, so the image can be rebuilt with no network access (`docker build --network=none`).

- Release: [v1.36.6-CE-scratch-r3](https://github.com/readystack-dev/kubernetesnode/releases/tag/v1.36.6-CE-scratch-r3)
- Image: [`docker.io/readystack/kubernetesnode:v1.36.6-CE-scratch-r3`](https://hub.docker.com/r/readystack/kubernetesnode/tags), manifest digest `sha256:065e7cccc0f87c9a7b957151a66c185ab45e10dcd639fb864496b71b01db49ad`
- Product page: https://readystack.dev/products/kubernetesnode
- Source and build recipe: https://readystack.dev/products/kubernetesnode/recipe
- Build trail: https://readystack.dev/products/kubernetesnode/trail/v1.36.6-CE-scratch-r3
- Defects: this repository's Issues (defects recorded from 25 November 2026 on) and https://readystack.dev/defects.html?product=kubernetesnode

## The image

Not a service: the files of a kubeadm node's host. The image's filesystem is the tree the Kubernetes VM Stack's install-node.sh installs (binaries in /usr/local/bin and /opt/cni/bin, systemd units in /etc/systemd/system, containerd and crictl configuration templates under /etc); the same tree is built as a tarball by BUILD_TARBALL.sh in the build kit. On the host, containerd and kubelet run under systemd as root; kubeadm init/join then starts the control plane and the node's Pods from images in the local registry.

## Who uses Kubernetes Node and why

Cluster administrators who add their own Linux servers to a Kubernetes cluster, for example with kubeadm.

A Kubernetes node runs the kubelet, a container runtime and network plugins. The kubelet registers the machine with the control plane and makes sure the pods assigned to it are running.

A typical use: A team adds new servers to an on-premises cluster. Each server gets the kubelet, a container runtime and the network plugins; kubeadm join registers it with the control plane, and from then on the scheduler can place pods there and the kubelet keeps them running.

From the upstream project's own description: https://kubernetes.io/docs/concepts/architecture/nodes/, https://kubernetes.io/docs/reference/command-line-tools-reference/kubelet/, https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/create-cluster-kubeadm/.

## This release

- Docker Scout policy grade at release: **A** (94%), graded 2026-11-17 with `docker scout policy` (CLI 1.26.0, docker-default configuration).
  - Docker Scout counts 2 packages with copyleft licences (LGPL), 1 of them operating-system packages (it counts only packages whose licence it can read; the SBOM lists every component).
- Signed with ReadyStack's release key (fingerprint `04daa92344a52dbc`): https://readystack.dev/keys/cosign.pub.
- Runs as a non-root user (`65534:65534`).
- Attestations on the image: an SPDX SBOM and SLSA provenance v1.
- Rebuilt from this kit with network egress blocked on 2026-11-17; the rebuilt image digest is the published one.
- Base: scratch.

The current grade, measured again every day, is on https://readystack.dev/products/kubernetesnode.

Kubernetes Node is distributed under its upstream licence (Apache-2.0 AND LGPL-2.1-only AND LGPL-2.1-or-later); the kit contains upstream's source under that licence, and each vendored component under its own.

## Download

From the [v1.36.6-CE-scratch-r3 release](https://github.com/readystack-dev/kubernetesnode/releases/tag/v1.36.6-CE-scratch-r3): `ReadyStack-kubernetesnode-v1.36.6-CE-scratch-r3.tar.gz` (494.0 MB), SHA-256 `e7f84bcd783f2809566639c44a46fbc1b0fe134b38c048f3d516bb9ce5ed5035`.

```sh
sha256sum --check --ignore-missing SHA256SUMS
```

## Verify and rebuild

The rebuild statement is signed with the ReadyStack release key. Check the signature before you rely on it:

```sh
cosign verify-blob --key https://readystack.dev/keys/cosign.pub \
  --bundle ReadyStack-kubernetesnode-v1.36.6-CE-scratch-r3.rebuild.json.sigstore ReadyStack-kubernetesnode-v1.36.6-CE-scratch-r3.rebuild.json
```

Unpack with `-p` so file modes are kept, then follow the kit's own README.md and docs/REBUILD.md:

```sh
tar -xpzf ReadyStack-kubernetesnode-v1.36.6-CE-scratch-r3.tar.gz
cd v1.36.6-CE-scratch-r3
less README.md docs/REBUILD.md
```

The build trail (`ReadyStack-kubernetesnode-v1.36.6-CE-scratch-r3.trail.json`, signed the same way, and its Markdown copy) records how this release was built and checked.

## This repository

`recipe/` holds the kit's recipe files (Dockerfiles, build scripts, pins) as published at https://readystack.dev/products/kubernetesnode/recipe. The complete kit is the release download. Each release is a tag here.

— ReadyStack · https://readystack.dev
