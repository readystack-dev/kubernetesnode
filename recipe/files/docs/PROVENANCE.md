# Provenance — Kubernetes Node (`v1.36.6-CE-scratch-r4`)

Every item below is copied from a record in this archive; the record is named in brackets.

## Source

- Upstream repository: https://github.com/kubernetes/kubernetes
- Revision built: `v1.36.6` (commit `1b2171b110bb2a2542e1322035c6583ec86eb976`)
- Source tree: `803692e6a7661d2d72c4cdf0a2a2459bdf6646e2b6c955ed7362f279ee4fa004` over 29206 files [`docs/provenance/SOURCE_TREE_HASH.json`]
- Community Edition only: enterprise code is removed or refused before the build (CE audit at acquire).

## Build

- Method: `source-rebuild-go`; base image `scratch`
- Compiled with `--network=none` from vendored source, dependencies and base images; BuildKit pinned to `moby/buildkit:v0.31.2` (shipped in `toolchain/`).
- SOURCE_DATE_EPOCH: `1795557589` [`SOURCE_DATE_EPOCH.txt`]
- Frozen inputs: [`docs/provenance/FREEZE_MANIFEST.json`], build recipe: [`docs/provenance/BUILD_RECIPE.json`].

## Output

- Published image: `readystack/kubernetesnode:v1.36.6-CE-scratch-r4` — index digest `sha256:869a56d48d682fdcb7c3d561aad5c0996cd69a2903991da5ef46129dea7016fd` [`docs/provenance/LOCKED_DIGEST.txt`]
- linux/amd64 image digest `sha256:0f5fb0340d9f4e44ffa77d3eff59e18c13940e3f41cb047f887e39f4debf2f7a` — reproduced from this archive before publishing [`docs/provenance/REPRO_VERIFICATION.json`].

## Attestations and signature

- SBOM + SLSA provenance attached to the image: attached: an SPDX SBOM and SLSA v1 provenance [`docs/provenance/SCOUT_VERDICT.json`]
- cosign signature by the ReadyStack release key: verified before publishing. Check it: `cosign verify --key https://readystack.dev/keys/cosign.pub readystack/kubernetesnode:v1.36.6-CE-scratch-r4`

## Pinned inputs, and why

- 54 pinned inputs, each with where it came from, why this one, how it was checked and when it was decided: `docs/PINS.md` [`docs/provenance/PINS.json`] (upstream source 2, base and build images 3, image digests 2, dependency versions readystack sets 17, components from other repositories 8, pins in the kit's dockerfiles 19, readystack's build engine 1, dependencies upstream chose 2).

## Build trail

- How this release passed through the ReadyStack harness, record by record (every chain, drive, stage, review round, defect and check, each naming the record it is copied from): `ReadyStack-kubernetesnode-v1.36.6-CE-scratch-r4.trail.json`, published beside this archive and signed with the release key (`ReadyStack-kubernetesnode-v1.36.6-CE-scratch-r4.trail.json.sigstore`), and readable at https://readystack.dev/products/kubernetesnode/trail/v1.36.6-CE-scratch-r4.

