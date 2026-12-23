#!/usr/bin/env bash
# Mises à jour en arrière-plan et applications de départ.
set -euxo pipefail

# Le catalogue Fedora ferait doublon avec Flathub
if [[ -f /usr/lib/systemd/system/flatpak-add-fedora-repos.service ]]; then
    systemctl disable flatpak-add-fedora-repos.service
    systemctl mask flatpak-add-fedora-repos.service
fi
install -d /etc/flatpak/remotes.d
curl --fail --location --retry 3 \
    --output /etc/flatpak/remotes.d/flathub.flatpakrepo \
    https://dl.flathub.org/repo/flathub.flatpakrepo

# Le système se télécharge seul et s'applique au prochain redémarrage, jamais de force
if grep -q '^#\?AutomaticUpdatePolicy=' /etc/rpm-ostreed.conf; then
    sed -i 's/^#\?AutomaticUpdatePolicy=.*/AutomaticUpdatePolicy=stage/' /etc/rpm-ostreed.conf
else
    printf '\n[Daemon]\nAutomaticUpdatePolicy=stage\n' >> /etc/rpm-ostreed.conf
fi

systemctl enable rpm-ostreed-automatic.timer
systemctl enable opaline-applications.service
systemctl enable opaline-maj-applications.timer
