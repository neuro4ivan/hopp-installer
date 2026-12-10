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
    printf 'Скачиваю пакет HOPP…\n'
    curl --proto '=https' -fL --progress-bar -o release.tar.gz -- "$archive_url"

    printf '%s\n' 'Пакет загружен. Распаковываю архив…'
    mkdir release
    tar --no-same-owner --no-same-permissions -xzf release.tar.gz -C release
    cd release
    printf '%s\n' 'Запускаю установщик HOPP…'
    bash ./install.sh </dev/tty
}
