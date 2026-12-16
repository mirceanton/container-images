# `kagent-solidcraft` Container Image

[kagent](https://github.com/kagent-dev/kagent) ADK runtime image with the
[SolidCraft](https://solidcraft.io) CLI baked in, so agents can create and edit
3D models headlessly inside their Substrate gVisor sandbox.

## Why Debian?

The upstream kagent runtime (`ghcr.io/kagent-dev/kagent/golang-adk`) is
Alpine-based, but the SolidCraft CLI is a **glibc binary** (interpreter
`/lib64/ld-linux-x86-64.so.2`, max required GLIBC symbol 2.35). It does **not**
run on Alpine — even with `gcompat`, it fails with `__res_init` missing.

This image therefore rebases from `golang-adk` onto **`debian:trixie-slim`**
(glibc 2.41 ≥ 2.35), preserving the static `/app` entrypoint, the kagent user
(65532:65532), and the same `ENTRYPOINT`/`WORKDIR`/`USER` so Substrate boots it
identically.

## Headless rendering

SolidCraft's `snapshot` command works via a CPU rasterizer (no GPU required)
and is fully functional in the sandbox. The path-tracer `render` command needs
Vulkan/Metal and will **not** work — do not try to enable it.

## Included Tools

- `/app` — kagent ADK entrypoint binary (static, copied from `golang-adk:1.0.2`)
- `solidcraft-cli` — SolidCraft CLI (`eval`, `snapshot`, `run`, etc.)
- `upload-render` — helper script to upload renders to the a2a-harness ingest endpoint
- `bash`, `git` — carried over from the upstream base
- `curl`, `jq` — baked for HTTP requests and JSON processing

## `upload-render`

```
upload-render <image-path> [caption]
```

Posts a local image to the harness render-ingest endpoint and prints the
returned presigned URL (and an optional markdown `![caption](url)` line).

Environment variables (both have sensible defaults):

| Variable               | Default                                          | Description                     |
| ---------------------- | ------------------------------------------------ | ------------------------------- |
| `HARNESS_BASE_URL`     | `https://harness.home.mirceanton.com`            | Base URL of the harness API     |
| `HARNESS_RENDER_TOKEN` | `__HARNESS_RENDER_TOKEN__`                       | Bearer token (injected at runtime by the egress gateway) |

## Usage

```bash
docker pull ghcr.io/mirceanton/kagent-solidcraft:latest
```

### Use as a kagent Harness runtime

Point the Harness at a digest-pinned reference (the kagent CRD requires
`@sha256:`):

```yaml
apiVersion: api.kagent.dev/v1alpha3
kind: Harness
metadata:
  name: solidcraft-modeler
spec:
  kagent: {}
  workload:
    image: ghcr.io/mirceanton/kagent-solidcraft:1.0.2-solidcraft-0.65.0@sha256:<digest>
  substrate:
    workerPoolRef: { name: kagent-shared }
```

The built-in `bash` tool can then run `solidcraft-cli snapshot ...`,
`solidcraft-cli eval ...`, etc.

## Versioning

| Tag                                     | Description                                  |
| --------------------------------------- | -------------------------------------------- |
| `latest`                                | Most recent build                            |
| `1.0.2-solidcraft-0.65.0`              | Pinned kagent + SolidCraft versions          |
| `sha-<commit>`                          | Specific git commit                          |
| `date-<YYYY.MM.DD>`                     | Build date                                   |

Renovate keeps both the kagent base image and SolidCraft version current.