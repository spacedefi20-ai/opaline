# Sert seulement pendant la fabrication de l'ISO, jamais installé.
# Fedora 45 range ses dépôts dans /usr/share/dnf5/repos.d, mais bootc-image-builder
# ne lit que /etc/yum.repos.d.
ARG IMAGE
FROM ${IMAGE}
RUN cp -v /usr/share/dnf5/repos.d/*.repo /etc/yum.repos.d/
