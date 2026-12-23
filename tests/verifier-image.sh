#!/usr/bin/env bash
# Exécuté pendant la construction. Une erreur ici bloque la publication.
set -uo pipefail
erreurs=0
verifier() {
    local texte=$1; shift
    if "$@" >/dev/null 2>&1; then echo "OK      ${texte}"
    else echo "ÉCHEC   ${texte}"; erreurs=$((erreurs + 1)); fi
}

greffon=/usr/lib64/qt6/plugins/kwin/effects/plugins/glass.so
liens_complets() { ! ldd "$1" | grep -q 'not found'; }
meme_kwin() {
    local base; base=$(rpm -q --qf '%{VERSION}\n' --whatprovides 'libkwin.so.6()(64bit)')
    [[ "${base}" == "$(cat /usr/share/opaline/kwin-version)" ]]
}

verifier "effet verre présent" test -f "${greffon}"
verifier "effet verre : bibliothèques trouvées" liens_complets "${greffon}"
# En cas d'échec : la base est en retard sur les dépôts Fedora, relancer le lendemain
verifier "effet verre compilé pour le KWin de l'image" meme_kwin

for programme in dolphin ark plasma-discover plasma-systemmonitor flatpak distrobox rpm-ostree bootc; do
    verifier "programme ${programme}" command -v "${programme}"
done
for theme in clair sombre; do
    verifier "thème ${theme}" test -f "/usr/share/plasma/look-and-feel/org.opaline.${theme}/contents/defaults"
done
verifier "raccourci Ctrl+Maj+Échap" grep -q 'Ctrl+Shift+Esc' /usr/share/applications/org.kde.plasma-systemmonitor.desktop
verifier "catalogue Flathub" grep -q '^GPGKey=' /etc/flatpak/remotes.d/flathub.flatpakrepo
for unite in rpm-ostreed-automatic.timer opaline-applications.service opaline-maj-applications.timer; do
    verifier "service ${unite}" systemctl is-enabled "${unite}"
done
verifier "système de fichiers du disque" bash -c "bootc install print-configuration | grep -q '\"btrfs\"'"
verifier "nom du système" grep -q '^NAME="Opaline"$' /usr/lib/os-release
verifier "logos Fedora absents" bash -c '! rpm -q fedora-logos'

echo "${erreurs} erreur(s)"
[[ ${erreurs} -eq 0 ]]
