DATE = formatdate("YYYY.MM.DD", timestamp())
variable "GIT_SHA" {}

variable "KAGENT_VERSION" {
    # renovate: datasource=docker depName=ghcr.io/kagent-dev/kagent/golang-adk
    default = "1.0.2"
}

variable "UV_VERSION" {
    # renovate: datasource=github-releases depName=astral-sh/uv
    default = "0.13.15"
}

target "default" {
    context    = "."
    dockerfile = "Dockerfile"
    no-cache   = true
    platforms  = ["linux/amd64", "linux/arm64"]
    args = {
        KAGENT_VERSION = KAGENT_VERSION
        UV_VERSION     = UV_VERSION
    }

    tags = [
        "ghcr.io/mirceanton/kagent-python:latest",
        "ghcr.io/mirceanton/kagent-python:sha-${GIT_SHA}",
        "ghcr.io/mirceanton/kagent-python:date-${DATE}",
        "ghcr.io/mirceanton/kagent-python:${KAGENT_VERSION}",
        "ghcr.io/mirceanton/kagent-python:${KAGENT_VERSION}-uv-${UV_VERSION}",
    ]
}
