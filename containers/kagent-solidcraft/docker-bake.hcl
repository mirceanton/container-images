DATE = formatdate("YYYY.MM.DD", timestamp())
variable "GIT_SHA" {}

variable "KAGENT_VERSION" {
    # renovate: datasource=docker depName=ghcr.io/kagent-dev/kagent/golang-adk
    default = "1.1.0"
}

variable "SOLIDCRAFT_VERSION" {
    # renovate: datasource=github-releases depName=tangency-labs/solidcraft
    default = "0.69.1"
}

target "default" {
    context    = "."
    dockerfile = "Dockerfile"
    no-cache   = true
    platforms  = ["linux/amd64", "linux/arm64"]
    args = {
        KAGENT_VERSION     = KAGENT_VERSION
        SOLIDCRAFT_VERSION = SOLIDCRAFT_VERSION
    }

    tags = [
        "ghcr.io/mirceanton/kagent-solidcraft:latest",
        "ghcr.io/mirceanton/kagent-solidcraft:sha-${GIT_SHA}",
        "ghcr.io/mirceanton/kagent-solidcraft:date-${DATE}",
        "ghcr.io/mirceanton/kagent-solidcraft:${KAGENT_VERSION}-solidcraft-${SOLIDCRAFT_VERSION}",
    ]

    annotations = [
        "index:org.opencontainers.image.visibility=public",
        "index:org.opencontainers.image.source=https://github.com/mirceanton/container-images",
        "index:org.opencontainers.image.description=kagent ADK runtime with SolidCraft CLI for headless 3D modeling. Rebased from Alpine onto debian:trixie-slim for glibc compatibility. SolidCraft: v${SOLIDCRAFT_VERSION}.",
        "index:org.opencontainers.image.version=${KAGENT_VERSION}-solidcraft-${SOLIDCRAFT_VERSION}",
        "index:org.opencontainers.image.licenses=MIT",
        "index:org.opencontainers.image.url=https://solidcraft.io",
        "index:org.opencontainers.image.documentation=https://docs.solidcraft.io",
        "index:org.opencontainers.image.title=kagent-solidcraft",
    ]

    labels = {
        "org.opencontainers.image.vendor"      = "Mircea-Pavel Anton"
        "org.opencontainers.image.source"      = "https://github.com/mirceanton/container-images"
        "org.opencontainers.image.created"     = "${DATE}"
        "org.opencontainers.image.revision"    = "${GIT_SHA}"
        "org.opencontainers.image.licenses"    = "MIT"
        "org.opencontainers.image.title"       = "kagent-solidcraft"
        "org.opencontainers.image.description" = "kagent ADK runtime with SolidCraft CLI for headless 3D modeling"
        "org.opencontainers.image.version"     = "${KAGENT_VERSION}-solidcraft-${SOLIDCRAFT_VERSION}"
    }
}