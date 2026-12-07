#!/usr/bin/env bash
# Read the complete block before running it when piped from curl.
{
    set -euo pipefail
    umask 077

    archive_url=${HOPP_ARCHIVE_URL:-}
    unset HOPP_ARCHIVE_URL
    if [[ $archive_url != https://* || $archive_url == *[[:space:]]* ]]; then
        printf 'Передайте временную HTTPS-ссылку на архив в HOPP_ARCHIVE_URL.\n' >&2
        exit 1
    fi
    if [[ $(uname -sm) != 'Linux x86_64' ]]; then
        printf 'Этот пакет HOPP собран для Linux x86_64.\n' >&2
        exit 1
    fi
    if ! { : </dev/tty; } 2>/dev/null; then
        printf 'Запустите установку в интерактивном терминале VPS.\n' >&2
        exit 1
    fi

    work=$(mktemp -d)
    trap 'rm -rf -- "$work"' EXIT
    cd -- "$work"
    printf 'Скачиваю пакет HOPP b55296c…\n'
    curl --proto '=https' -fL --progress-bar -o release.tar.gz -- "$archive_url"
    printf '%s  release.tar.gz\n' '573db849f0c55e067319e7887f5778fba4c8205e34f9c5fcd01acaff7933da0f' | sha256sum --check --strict

    mkdir release
    tar -xzf release.tar.gz -C release
    cd release
    bash ./install.sh </dev/tty
}
