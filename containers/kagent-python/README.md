# `kagent-python` Container Image

[kagent](https://github.com/kagent-dev/kagent) ADK runtime image with Python 3,
[uv](https://github.com/astral-sh/uv) and a curated GitOps toolset baked in, so
agents can interpret Python code and validate manifests inside their Substrate
gVisor sandbox. The base image's entrypoint, user and tooling (bash, git) are
unchanged — this only adds tooling.

Tools are baked and Renovate-pinned rather than fetched at runtime (e.g. via
mise): agent sandboxes have tight egress, the bash tool caps calls at
60s/600s, and every new conversation starts cold. Need another tool? Add it
here.

## Usage

```bash
docker pull ghcr.io/mirceanton/kagent-python:latest
```

### Use as a kagent Harness runtime

Point the Harness at a digest-pinned reference (the kagent CRD requires
`@sha256:`):

```yaml
apiVersion: api.kagent.dev/v1alpha3
kind: Harness
metadata:
  name: kagent-repo-engineer
spec:
  kagent: {}
  workload:
    image: ghcr.io/mirceanton/kagent-python:1.0.2@sha256:<digest>
  substrate:
    workerPoolRef: { name: kagent-shared }
```

The built-in `bash` tool then runs `python3 script.py`, `uv run script.py`, etc.
Mind the bash tool limits: 60s default / 600s max per call, 64 KiB output cap.

## Included Tools

- `python3` / `python` — Alpine's Python 3
- `uv` / `uvx` — static binaries from the official `ghcr.io/astral-sh/uv` image
- `jq`, `curl` — Alpine packages
- `yq` — from the official `mikefarah/yq` image
- `kustomize` — from `registry.k8s.io/kustomize/kustomize`
- `kubeconform` — pinned GitHub release (its ghcr publishing stopped at v0.4.x)
- Everything in `ghcr.io/kagent-dev/kagent/golang-adk` (bash, git, the ADK binary)

With `kustomize` and `kubeconform` available, repo-engineer-style agents can
validate drafted manifests locally (`kustomize build`, `kubeconform -strict`)
instead of relying on `flux_diff_kubernetes_manifest` alone.

## uv configuration

The image sets:

| Env                    | Value              | Why                                                                    |
| ---------------------- | ------------------ | ---------------------------------------------------------------------- |
| `UV_PYTHON_DOWNLOADS`  | `never`            | Agents have tight egress; uv must use the baked-in interpreter         |
| `UV_PYTHON`            | `/usr/bin/python3` | Deterministic interpreter selection                                    |
| `UV_LINK_MODE`         | `copy`             | Hardlinks can fail on overlay/gVisor filesystems                       |

Packages are **not** baked in. With no PyPI egress, use the standard library;
if an agent's `EgressPolicy` allows `https://pypi.org`, it can create a venv in
its workspace (`uv venv && uv pip install <pkg>`) or use `uv run --with <pkg>`.
The runtime user is non-root (`kagent`, uid 65532), so `uv pip install --system`
does not work — use a venv.

## Versioning

Tags track the kagent release (`1.0.2`) and the uv version
(`1.0.2-uv-0.13.15`), plus `latest`, `sha-<commit>` and `date-<YYYY.MM.DD>`.
Renovate keeps the base image, uv, yq, kustomize and kubeconform current; bump
the base tag when upgrading kagent so the runtime matches the controller's
release.
