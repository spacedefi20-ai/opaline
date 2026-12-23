#!/usr/bin/env bash
# Réglages qui complètent les fichiers de system_files/.
set -euxo pipefail

# Ctrl+Maj+Échap ouvre le moniteur système, en plus du raccourci KDE (Meta+Échap)
moniteur=/usr/share/applications/org.kde.plasma-systemmonitor.desktop
sed -i 's/^X-KDE-Shortcuts=.*/X-KDE-Shortcuts=Meta+Esc,Ctrl+Shift+Esc/' "${moniteur}"
grep -q '^X-KDE-Shortcuts=Meta+Esc,Ctrl+Shift+Esc$' "${moniteur}"

chmod 755 /usr/share/kio/servicemenus/opaline-*.desktop
fc-cache --system-only --force
