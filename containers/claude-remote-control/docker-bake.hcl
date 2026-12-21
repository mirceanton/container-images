DATE = formatdate("YYYY.MM.DD", timestamp())
variable "GIT_SHA" {}
variable "VERSION" {
    default = "2.1.353"
}

target "default" {
    context = "."
    dockerfile = "Dockerfile"
    platforms = ["linux/amd64", "linux/arm64"]
    args = { CLAUDE_VERSION = VERSION }
    tags = [
        "ghcr.io/mirceanton/claude-remote-control:${VERSION}",
        "ghcr.io/mirceanton/claude-remote-control:sha-${GIT_SHA}",
        "ghcr.io/mirceanton/claude-remote-control:date-${DATE}",
    ]
    labels = {
        "org.opencontainers.image.vendor" = "Mircea-Pavel Anton"
        "org.opencontainers.image.source" = "https://github.com/mirceanton/container-images"
        "org.opencontainers.image.revision" = "${GIT_SHA}"
        "org.opencontainers.image.created" = "${DATE}"
        "org.opencontainers.image.title" = "Claude Remote Control"
        "org.opencontainers.image.version" = "${VERSION}"
    }
}
