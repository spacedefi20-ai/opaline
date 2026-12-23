#!/usr/bin/env bash
# Point d'entrée : exécute les étapes dans l'ordre.
set -euxo pipefail

cp -af /ctx/system_files/. /

for etape in 10-paquets 20-bureau 30-services 40-identite; do
    echo "::group::${etape}"
    bash "/ctx/${etape}.sh"
    echo "::endgroup::"
done
