# Kubernetes Node v1.36.6 — ReadyStack release `v1.36.6-CE-scratch-r4`

Generated 2026-11-29 from this release's build records and strategy. Statements that come from a single record name it in brackets; the others come from this release's strategy and build log.

## Release

- **Image:** `readystack/kubernetesnode:v1.36.6-CE-scratch-r4` (linux/amd64). Index digest `sha256:869a56d48d682fdcb7c3d561aad5c0996cd69a2903991da5ef46129dea7016fd` [`docs/provenance/LOCKED_DIGEST.txt`].
- **Image manifest digest:** `sha256:0f5fb0340d9f4e44ffa77d3eff59e18c13940e3f41cb047f887e39f4debf2f7a` [`TARGET_DIGEST.txt`].
- **Upstream:** Kubernetes Node v1.36.6 built from source at `v1.36.6` of https://github.com/kubernetes/kubernetes — upstream notes: https://github.com/kubernetes/kubernetes/releases/tag/v1.36.6 [`docs/provenance/BUILD_RECIPE.json`].
- **Build:** `source-rebuild-go`, compiled offline with `--network=none`.
- **Supersedes:** ReadyStack release `v1.36.6-CE-scratch-r3`.

## What changed in this release

- Upstream version unchanged (v1.36.6); ReadyStack rebuild.
- Minimum dependency versions ReadyStack enforces on top of upstream (raised only where upstream's own version was lower); shipped versions from the SBOM [`docs/sbom/SBOM.json`]:
  - `golang.org/x/net` raised from upstream's `v0.56.0` to at least `v0.62.0` (shipped: `v0.62.0`)
  - `golang.org/x/crypto` raised from upstream's `v0.53.0` to at least `v0.56.0` (shipped: `v0.58.0`)
  - `golang.org/x/text` raised from upstream's `v0.39.0` to at least `v0.41.0` (shipped: `v0.43.0`)
  - `golang.org/x/mod` raised from upstream's `v0.37.0` to at least `v0.40.0` (shipped: `v0.41.0`)
  - `google.golang.org/grpc` raised from upstream's `v1.79.3` to at least `v1.83.2` (shipped: `v1.83.2`)
  - `github.com/klauspost/compress` at least `v1.20.2` (shipped: `v1.20.2`)
  - `go.etcd.io/etcd/api/v3` raised from upstream's `v3.6.8` to at least `v3.6.16` (shipped: `v3.6.16`)
  - `go.etcd.io/etcd/client/pkg/v3` raised from upstream's `v3.6.8` to at least `v3.6.16` (shipped: `v3.6.16`)
  - `go.etcd.io/etcd/client/v3` raised from upstream's `v3.6.8` to at least `v3.6.16` (shipped: `v3.6.16`)
  - `github.com/go-jose/go-jose/v4` at least `v4.1.6` (shipped: `v4.1.6`)
  - `github.com/moby/sys/user` at least `v0.4.1` (shipped: `v0.4.1`)
  - `go.opentelemetry.io/otel/sdk` raised from upstream's `v1.40.0` to at least `v1.47.0` (shipped: `v1.47.0`)
  - `go.opentelemetry.io/otel` raised from upstream's `v1.41.0` to at least `v1.47.0` (shipped: `v1.47.0`)
  - `go.opentelemetry.io/otel/trace` raised from upstream's `v1.41.0` to at least `v1.47.0` (shipped: `v1.47.0`)
  - `go.opentelemetry.io/otel/metric` raised from upstream's `v1.41.0` to at least `v1.47.0` (shipped: `v1.47.0`)
  - `go.opentelemetry.io/otel/exporters/otlp/otlptrace` raised from upstream's `v1.40.0` to at least `v1.47.0` (shipped: `v1.42.0`)
  - `go.opentelemetry.io/otel/exporters/otlp/otlptrace/otlptracegrpc` raised from upstream's `v1.40.0` to at least `v1.47.0` (shipped: `v1.42.0`)
- Kubernetes Node v1.36.6 is unchanged from the release this supersedes (v1.36.6-CE-scratch-r3); this release rebuilds it. Changes: github.com/insomniacslk/dhcp moves from v0.0.0-20240829085014-a3a4c1f04475 to 0.0.0-20260719225207-c76316d4aa82 (GHSA-jp3c-6v3g-mpxv); go.opentelemetry.io/otel moves from v1.44.0 to v1.47.0 (GO-2026-6975); go.opentelemetry.io/otel/trace and go.opentelemetry.io/otel/sdk move from v1.44.0 to v1.47.0 (GHSA-q7gw-24fr-5p69). Settings and ports are those of v1.36.6-CE-scratch-r3.

## Security status at release (measured 2026-11-28)

- **Docker Scout:** 0 fixable critical/high vulnerabilities; runs as `65534:65534` (non-root); SBOM + provenance attestations present (SPDX SBOM + SLSA v1) [`docs/provenance/SCOUT_VERDICT.json`].
- **OSV cross-check:** no fixable critical/high vulnerability beyond Docker Scout's findings.
- **Signature:** cosign signature verified by ReadyStack's release gate before publishing; check it yourself with `cosign verify --key https://readystack.dev/keys/cosign.pub readystack/kubernetesnode:v1.36.6-CE-scratch-r4` (signatures are recorded in the public Sigstore transparency log).
- **ReadyStack release check at release:** passed (ReadyStack's own test, not a Docker Scout grade). Vulnerabilities are disclosed every day and the image never changes, so it is re-checked daily, beside Docker Scout's own dated grade, at https://readystack.dev/queue.
- **Before exposing this service:** /etc/containerd/config.toml holds the local registry's credential (base64 of user:password, not encrypted): it is written root-only (0600). Use a pull-only account.
- **Before exposing this service:** containerd and kubelet run as root on the host, like every Kubernetes node's; the image's own default user (65534) applies only to running the binaries in the image.
- **Before exposing this service:** runc is linked statically (static-pie): GNU libc and libgcc from the builder's Debian 12 packages (libc6-dev, libgcc-12-dev) and libseccomp 2.6.1 from its release tarball are inside it. No scanner can see code inside a binary, so the image declares all three, at their exact versions, in /usr/local/share/readystack/sbom/runc.spdx.json. Docker Scout and the OSV cross-check match the Debian packages from there; libseccomp, an upstream tarball, is matched by its CPE in ReadyStack's own scan (grype, NVD data) only, because Docker Scout and OSV hold no data for it.

## Reproducibility

Rebuilds offline from this archive to the identical image digest `sha256:0f5fb0340d9f4e44ffa77d3eff59e18c13940e3f41cb047f887e39f4debf2f7a`: run `./BUILD_OFFLINE.sh`, then `./VERIFY_OFFLINE.sh` (add `--online` to confirm the Docker Hub tag holds the same digest). Before publishing, ReadyStack rebuilt the kit with `./BUILD_OFFLINE.sh` and compared the result with the published digest [`docs/provenance/REPRO_VERIFICATION.json`], then ran `./BUILD_OFFLINE.sh` and `./VERIFY_OFFLINE.sh` from this archive (without `--online`).

## Validation

- 12 of 12 runbook checks passed (12 authored) on the stack's 3-node integration cluster, recorded 2026-10-29T02:34:55Z [`docs/validation/test-results.json`, from the run's record `docs/stack/RUNBOOK_EVIDENCE.json`]. They are the checks of the stack's operator runbook that name this component; no container of this image was started on its own for them. The record does not show this release's image (`sha256:0f5fb0340d9f4e44ffa77d3eff59e18c13940e3f41cb047f887e39f4debf2f7a`) in that run: it lists the component's images as they were then, an earlier build or a tag, so the checks describe the component, not this digest.
- Failed cases are listed in `docs/validation/FAILED_TESTS.md`.

## Known issues

- **low** (ReadyStack package): Admin handbook: Docs never say how to obtain kubernetesnode-v1.36.6-linux-amd64.tar.gz (used at lines 385 and 646). [`RSD-kubernetesnode-06009545f6`]
- Open review finding about the release notes of `v1.36.6-CE-scratch-r1`, carried to this release because nothing shows it no longer applies: Round 2's finding is not corrected: the image is not a service (no ports, NOT_TRUE in doc_facts, `docker run` just prints v1.36.6 and exits 0), yet three notes (lines 35, 36, 37) are prefixed… [`RSD-kubernetesnode-bdccae9d35`]
- Open review finding about the release notes of `v1.36.6-CE-scratch-r2`, carried to this release because nothing shows it no longer applies: Image is not a service (no ports, NOT_TRUE 'no service, no ports'; docker run prints v1.36.6 and exits 0), yet the renderer prefixes every security note (lines 35-37; also SECURITY_REPORT.md:19-21)… [`RSD-kubernetesnode-852d60e1ff`]
- Open review finding about these release notes (they are rendered from the defects ledger, and the next review checks them again): docs/sbom/SBOM.json: otlptrace v1.47.0 (kubelet), v1.43.0 (containerd), v1.42.0 (crictl); same for otlptracegrpc. [`RSD-kubernetesnode-68a8a5b7e6`]

## Verify this archive

```
sha256sum -c CHECKSUMS.sha256
./BUILD_OFFLINE.sh && ./VERIFY_OFFLINE.sh --online
cosign verify --key https://readystack.dev/keys/cosign.pub readystack/kubernetesnode:v1.36.6-CE-scratch-r4
```

ReadyStack records every signature in the public Sigstore transparency log (Rekor), so the command needs no extra flags.

