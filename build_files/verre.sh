#!/usr/bin/env bash
# Compile kwin-effects-glass. Résultat dans /out, repris par l'image finale.
set -euxo pipefail

: "${GLASS_COMMIT:?GLASS_COMMIT manquant}"

dnf5 install -y \
    git cmake gcc-c++ extra-cmake-modules gettext \
    kwin-devel kdecoration-devel libplasma-devel qt6-qtbase-devel \
    kf6-kcmutils-devel kf6-kconfigwidgets-devel kf6-kcrash-devel \
    kf6-kglobalaccel-devel kf6-kguiaddons-devel kf6-ki18n-devel \
    kf6-kio-devel kf6-knotifications-devel kf6-kwindowsystem-devel \
    libepoxy-devel libdrm-devel wayland-devel

git init -q /tmp/glass
cd /tmp/glass
git fetch -q --depth 1 https://github.com/4v3ngR/kwin-effects-glass "${GLASS_COMMIT}"
git checkout -q FETCH_HEAD

cmake -B build -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_BUILD_TYPE=Release \
    -DKDE_INSTALL_USE_QT_SYS_PATHS=ON
cmake --build build --parallel "$(nproc)"
DESTDIR=/out cmake --install build

install -Dm644 LICENSE /out/usr/share/licenses/kwin-effects-glass/LICENSE
rpm -q --qf '%{VERSION}\n' --whatprovides 'libkwin.so.6()(64bit)' > /out/kwin-version
