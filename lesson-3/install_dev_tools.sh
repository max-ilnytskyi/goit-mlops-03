#!/usr/bin/env bash

set -e

LOG_FILE="install.log"
MIN_PYTHON_VERSION="3.9"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

command_exists() {
    command -v "$1" >/dev/null 2>&1
}

check_python_version() {
    if ! command_exists python3; then
        return 1
    fi

    python3 - <<PY
import sys
required = tuple(map(int, "$MIN_PYTHON_VERSION".split(".")))
current = sys.version_info[:2]
raise SystemExit(0 if current >= required else 1)
PY
}

install_base_packages() {
    log "Checking base system packages"

    apt-get update

    for package in ca-certificates curl gnupg python3 python3-pip; do
        if dpkg -s "$package" >/dev/null 2>&1; then
            log "$package is already installed"
        else
            log "Installing $package"
            apt-get install -y "$package"
        fi
    done
}

install_docker() {
    if command_exists docker; then
        log "Docker is already installed: $(docker --version)"
        return
    fi

    log "Installing Docker"

    apt-get update
    apt-get install -y docker.io

    if command_exists systemctl; then
        systemctl enable docker || true
        systemctl start docker || true
    else
        log "systemctl is not available, skipping Docker service start"
    fi
}

install_docker_compose() {
    if docker compose version >/dev/null 2>&1; then
        log "Docker Compose plugin is already installed: $(docker compose version)"
        return
    fi

    if command_exists docker-compose; then
        log "Docker Compose is already installed: $(docker-compose --version)"
        return
    fi

    log "Installing Docker Compose"

    apt-get update

    if apt-cache show docker-compose-plugin >/dev/null 2>&1; then
        apt-get install -y docker-compose-plugin
    elif apt-cache show docker-compose >/dev/null 2>&1; then
        apt-get install -y docker-compose
    else
        log "Docker Compose package was not found in apt repositories"
        return 1
    fi
}

install_python_dependencies() {
    log "Installing Python dependencies"

    python3 -m pip install --upgrade pip --root-user-action=ignore

    python3 -m pip install --root-user-action=ignore \
        Django \
        torch \
        torchvision \
        pillow
}

check_python_dependencies() {
    log "Checking Python dependencies"

    python3 - <<'PY'
import importlib

packages = {
    "django": "Django",
    "torch": "torch",
    "torchvision": "torchvision",
    "PIL": "pillow",
}

for module_name, package_name in packages.items():
    module = importlib.import_module(module_name)
    version = getattr(module, "__version__", "unknown")
    print(f"{package_name}: {version}")
PY
}

print_versions() {
    log "Checking installed versions"

    if command_exists docker; then
        docker --version | tee -a "$LOG_FILE"
    else
        log "Docker is not available"
    fi

    if docker compose version >/dev/null 2>&1; then
        docker compose version | tee -a "$LOG_FILE"
    elif command_exists docker-compose; then
        docker-compose --version | tee -a "$LOG_FILE"
    else
        log "Docker Compose is not available"
    fi

    python3 --version | tee -a "$LOG_FILE"
    python3 -m pip --version | tee -a "$LOG_FILE"

    check_python_dependencies | tee -a "$LOG_FILE"
}

main() {
    : > "$LOG_FILE"

    log "Starting installation"

    if [[ "$(uname -s)" != "Linux" ]]; then
        log "This script is intended for Linux. Use Docker to test it on macOS."
        exit 1
    fi

    if ! command_exists apt-get; then
        log "This script supports Ubuntu/Debian-based systems only."
        exit 1
    fi

    install_base_packages

    if check_python_version; then
        log "Python version is compatible: $(python3 --version)"
    else
        log "Python >= $MIN_PYTHON_VERSION is required"
        exit 1
    fi

    install_docker
    install_docker_compose
    install_python_dependencies
    print_versions

    log "Installation completed successfully"
}

main