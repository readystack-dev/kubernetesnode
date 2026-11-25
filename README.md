# Kubernetes Node: ReadyStack build kit

The offline build kit for the Docker image `readystack/kubernetesnode:v1.36.6-CE-scratch-r3`. It holds what the image is built from (upstream source, base images, toolchain, pinned dependencies) and the documents, so the image can be rebuilt with no network access (`docker build --network=none`).

- Release: [v1.36.6-CE-scratch-r3](https://github.com/readystack-dev/kubernetesnode/releases/tag/v1.36.6-CE-scratch-r3)
- Image: [`docker.io/readystack/kubernetesnode:v1.36.6-CE-scratch-r3`](https://hub.docker.com/r/readystack/kubernetesnode/tags), manifest digest `sha256:065e7cccc0f87c9a7b957151a66c185ab45e10dcd639fb864496b71b01db49ad`
- Product page: https://readystack.dev/products/kubernetesnode
- Defects: this repository's Issues (defects recorded from 25 November 2026 on) and https://readystack.dev/defects.html?product=kubernetesnode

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
