# Image système Opaline.
# Base remplaçable en une ligne, voir docs/decisions/0001-base-fedora.md
ARG BASE_IMAGE=ghcr.io/ublue-os/kinoite-main:45

# Scripts et réglages, jamais copiés tels quels dans l'image finale
FROM scratch AS ctx
COPY build_files /
COPY system_files /system_files
COPY tests /tests

# Étape 1 : compiler l'effet verre contre la version exacte de KWin de la base
FROM ${BASE_IMAGE} AS verre
# Version 20261016-6.8.0-support de kwin-effects-glass (GPL-3.0)
ARG GLASS_COMMIT=2ef07fa1a2a062da12289ad8de1393e01f5c1d8e
RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=tmpfs,dst=/tmp \
    GLASS_COMMIT=${GLASS_COMMIT} bash /ctx/verre.sh

# Étape 2 : l'image livrée
FROM ${BASE_IMAGE}
COPY --from=verre /out/usr /usr
COPY --from=verre /out/kwin-version /usr/share/opaline/kwin-version

RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    bash /ctx/build.sh

# Garde-fou : une image incomplète n'est jamais publiée
RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    bash /ctx/tests/verifier-image.sh

RUN bootc container lint
