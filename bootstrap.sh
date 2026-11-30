#!/usr/bin/env bash

set -euo pipefail

# Projektverzeichnis unabhängig vom Arbeitsverzeichnis ermitteln.
PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

# Fehlermeldung ausgeben und Skript beenden.
die() {
    printf 'Fehler: %s\n' "$*" >&2
    exit 1
}

# Ausführung als root verhindern.
if (( EUID == 0 )); then
    die "Bitte das Skript als normaler Benutzer ausführen."
fi

# Betriebssystem überprüfen.
[[ -r /etc/os-release ]] || die "Betriebssystem nicht ermittelbar."

source /etc/os-release

[[ "${ID:-}" == "debian" ]] || die "Nur Debian wird unterstützt."
[[ "${VERSION_ID:-}" == "13" ]] || die "Debian 13 wird vorausgesetzt."

# Administrative Berechtigungen überprüfen.
command -v sudo >/dev/null 2>&1 || die "sudo ist nicht installiert."

sudo -v

# Grundlegende Abhängigkeiten installieren.
printf '\n==> Installiere Bootstrap-Abhängigkeiten\n'

sudo apt-get update

sudo apt-get install -y \
    ca-certificates \
    git \
    python3 \
    python3-apt \
    python3-venv \
    pipx

# Globales pipx-Programmverzeichnis verfügbar machen.
export PATH="/usr/local/bin:${PATH}"

# Ansible systemweit installieren.
printf '\n==> Installiere Ansible\n'

sudo pipx install --global --include-deps ansible

# Entwicklungswerkzeuge systemweit installieren.
printf '\n==> Installiere Entwicklungswerkzeuge\n'

sudo pipx install --global ansible-lint
sudo pipx install --global yamllint

# Zusätzliche Ansible-Abhängigkeiten installieren.
if [[ -s "${PROJECT_DIR}/requirements.yml" ]]; then
    printf '\n==> Installiere Ansible-Abhängigkeiten\n'

    ansible-galaxy collection install \
        -r "${PROJECT_DIR}/requirements.yml"
fi

# Installation überprüfen.
printf '\n==> Überprüfe Installation\n'

ansible --version
ansible-lint --version
yamllint --version

printf '\nBootstrap erfolgreich abgeschlossen.\n'