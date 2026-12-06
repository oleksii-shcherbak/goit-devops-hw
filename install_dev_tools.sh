#!/bin/bash
set -euo pipefail

fail() {
    printf 'Error: %s\n' "$*" >&2
    exit 1
}

[[ "$(uname -s)" == Linux && -r /etc/os-release ]] ||
    fail 'Run this script on Ubuntu or Debian.'

# shellcheck source=/dev/null
source /etc/os-release
case "${ID:-}" in
    ubuntu|debian) ;;
    *) fail 'Run this script on Ubuntu or Debian.' ;;
esac

apt_updated=false

as_root() {
    if (( EUID == 0 )); then
        "$@"
    else
        command -v sudo >/dev/null || fail 'Package installation requires sudo or root.'
        sudo "$@"
    fi
}

update_apt() {
    if ! "$apt_updated"; then
        as_root apt-get update -o APT::Update::Error-Mode=any
        apt_updated=true
    fi
}

install_packages() {
    update_apt
    as_root env DEBIAN_FRONTEND=noninteractive apt-get install -y "$@"
}

docker_installed() {
    docker --version >/dev/null 2>&1 &&
        { command -v dockerd >/dev/null || docker info >/dev/null 2>&1; }
}

compose_version() {
    docker compose version 2>/dev/null || docker-compose version
}

install_compose() {
    local package candidate
    update_apt

    # Ubuntu and Debian use different names for their Compose packages.
    for package in docker-compose-plugin docker-compose-v2 docker-compose; do
        candidate=$(LC_ALL=C apt-cache policy "$package" | awk '/Candidate:/ {print $2}')
        if [[ -n "$candidate" && "$candidate" != '(none)' ]]; then
            install_packages "$package"
            return
        fi
    done
    fail 'No Docker Compose package was found in the configured APT repositories.'
}

python_supported() {
    "$1" -c 'import sys; sys.exit(not ((3, 9) <= sys.version_info[:2] < (4, 0)))' 2>/dev/null
}

if docker_installed; then
    printf 'Docker is already installed.\n'
else
    # Keep an existing Docker CE CLI on the same package source.
    if dpkg-query -W -f='${Status}\n' docker-ce-cli 2>/dev/null | grep -qx 'install ok installed'; then
        install_packages docker-ce
    else
        install_packages docker.io
    fi
fi
docker --version

if compose_version 2>/dev/null; then
    printf 'Docker Compose is already installed.\n'
else
    install_compose
    compose_version
fi

python=python3
if python_supported "$python"; then
    printf 'Python is already installed.\n'
else
    # Prefer the distro interpreter if an older Python shadows it on PATH.
    python=/usr/bin/python3
    if ! python_supported "$python"; then
        install_packages python3
        python_supported "$python" || fail 'The configured repositories must provide Python 3.9 or newer.'
    fi
fi
"$python" --version

if "$python" -m django --version 2>/dev/null; then
    printf 'Django is already installed for this Python interpreter.\n'
    exit 0
fi

# Install with pip in a virtual environment to keep system Python intact.
venv="${XDG_DATA_HOME:-$HOME/.local/share}/dev-tools/venv"
venv_python="$venv/bin/python"
if "$venv_python" -m django --version 2>/dev/null; then
    printf 'Django is already installed in %s.\n' "$venv"
else
    if ! "$venv_python" -m pip --version >/dev/null 2>&1; then
        if ! "$python" -m ensurepip --version >/dev/null 2>&1 &&
            [[ "$(readlink -f "$(command -v "$python")")" == "$(readlink -f /usr/bin/python3)" ]]; then
            install_packages python3-venv
        fi
        "$python" -m venv "$venv"
    fi
    "$venv_python" -m pip install Django
    "$venv_python" -m django --version
fi

printf 'To use Django, run: source %q\n' "$venv/bin/activate"
