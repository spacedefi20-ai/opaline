#!/usr/bin/env bash
# Nom du système. Les logos Fedora sont une marque : ils sont remplacés.
set -euxo pipefail

if rpm -q fedora-logos; then
    dnf5 swap -y fedora-logos generic-logos
fi

# ID garde la valeur de la base (fedora-remix) : des outils (dépôts, génération d'ISO) s'appuient dessus.
fichier=/usr/lib/os-release
regler() {
    if grep -q "^$1=" "${fichier}"; then
        sed -i "s|^$1=.*|$1=\"$2\"|" "${fichier}"
    else
        echo "$1=\"$2\"" >> "${fichier}"
    fi
}
version=$(rpm -E %fedora)
regler NAME "Opaline"
regler PRETTY_NAME "Opaline ${version} (prototype)"
regler VARIANT "Opaline"
regler VARIANT_ID "opaline"
regler DEFAULT_HOSTNAME "opaline"
