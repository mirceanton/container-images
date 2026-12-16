DATE = formatdate("YYYY.MM.DD", timestamp())
variable "GIT_SHA" {}

variable "KAGENT_VERSION" {
    # renovate: datasource=docker depName=ghcr.io/kagent-dev/kagent/golang-adk
    default = "1.0.2"
}

variable "UV_VERSION" {
    # renovate: datasource=github-releases depName=astral-sh/uv
    default = "0.13.16"
}

variable "YQ_VERSION" {
    # renovate: datasource=docker depName=mikefarah/yq
    default = "4.55.1"
}

variable "KUSTOMIZE_VERSION" {
    # renovate: datasource=docker depName=registry.k8s.io/kustomize/kustomize
    default = "5.8.3"
}

variable "KUBECONFORM_VERSION" {
    # renovate: datasource=github-releases depName=yannh/kubeconform
    default = "0.8.0"
}

target "default" {
    context    = "."
    dockerfile = "Dockerfile"
    no-cache   = true
    platforms  = ["linux/amd64", "linux/arm64"]
    args = {
        KAGENT_VERSION      = KAGENT_VERSION
        UV_VERSION          = UV_VERSION
        YQ_VERSION          = YQ_VERSION
        KUSTOMIZE_VERSION   = KUSTOMIZE_VERSION
        KUBECONFORM_VERSION = KUBECONFORM_VERSION
    }

    tags = [
        "ghcr.io/mirceanton/kagent-python:latest",
        "ghcr.io/mirceanton/kagent-python:sha-${GIT_SHA}",
        "ghcr.io/mirceanton/kagent-python:date-${DATE}",
        "ghcr.io/mirceanton/kagent-python:${KAGENT_VERSION}",
        "ghcr.io/mirceanton/kagent-python:${KAGENT_VERSION}-uv-${UV_VERSION}",
    ]
}
