#!/usr/bin/env bash
# Paquets du système. Les applications de l'utilisateur viennent de Flathub.
set -euxo pipefail

dnf5 install -y \
    dolphin ark kio-admin 7zip \
    plasma-discover plasma-discover-flatpak plasma-systemmonitor \
    kdeconnectd distrobox \
    rsms-inter-fonts jetbrains-mono-fonts

# Discover ne doit proposer ni paquet système ni terme technique
if rpm -q plasma-discover-rpm-ostree; then
    dnf5 remove -y plasma-discover-rpm-ostree
fi
