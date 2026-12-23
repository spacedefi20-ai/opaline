# Opaline (prototype)

Un système Linux simple, avec les habitudes de Windows et un bureau en verre. Basé sur Fedora Kinoite et KDE Plasma, sans affiliation avec ces projets.

> **État :** squelette de la semaine 1. L'image n'a encore jamais été construite. Machine virtuelle uniquement.

## Ce que contient ce squelette

| Élément | Fichier |
|---|---|
| Base du système, en une ligne | [Containerfile](Containerfile) |
| Effet verre, compilé pour la version exacte de KWin | [verre.sh](build_files/verre.sh) |
| Barre, menu, thèmes clair et sombre | `system_files/usr/share/plasma/look-and-feel/` |
| Double-clic, polices, `Ctrl+Y`, réglages du verre et de Dolphin | `system_files/usr/share/kde-settings/` |
| `Ctrl+Maj+Échap` | [20-bureau.sh](build_files/20-bureau.sh) |
| « Extraire tout... » et « Compresser en 7z » | `system_files/usr/share/kio/servicemenus/` |
| Flathub, mises à jour en arrière-plan | [30-services.sh](build_files/30-services.sh) |
| Firefox, LibreOffice, VLC et trois outils KDE | `system_files/usr/share/flatpak/preinstall.d/` |

Les autres raccourcis Windows (`F2`, `F5`, `Suppr`, `Maj+Suppr`, `Alt+Entrée`, `Ctrl+Maj+N`, `Super+E/D/I/V`) sont déjà ceux de KDE.

## Première construction

Aucun outil Linux n'est nécessaire sur le PC : GitHub construit l'image.

1. Créer un dépôt **public** nommé `opaline` sur GitHub et y envoyer ce dossier, sur la branche `main`.
2. Ouvrir l'onglet *Actions*. La construction démarre seule.
3. Si elle réussit, ouvrir la page du paquet `opaline` et le rendre public.
4. Lancer *Construire l'ISO de test*, puis télécharger le résultat `anaconda-iso`.
5. Démarrer l'ISO dans une machine virtuelle (Hyper-V ou VirtualBox, UEFI, 8 Go de RAM, disque de 60 Go).

**Ne pas démarrer cette ISO sur un vrai PC :** l'installateur de prototype peut effacer un disque.

## Vérifier avant d'envoyer

```
python tests/verifier_depot.py
```

## Signature

Sans clé, l'image est publiée non signée, avec un avertissement. Avant tout partage public : générer une paire avec `cosign generate-key-pair`, mettre `cosign.key` dans le secret `SIGNING_SECRET` et ne versionner que `cosign.pub`.

## Avant toute diffusion publique

- Vérifier le nom « Opaline » et les droits sur les codecs fournis par la base.
- Terminer le remplacement des visuels Fedora.
- Activer la vérification des signatures côté PC.

## Licences

Dépôt sous Apache-2.0, construit à partir de [ublue-os/image-template](https://github.com/ublue-os/image-template). Certains réglages KDE viennent de [get-aurora-dev/common](https://github.com/get-aurora-dev/common). L'image embarque [kwin-effects-glass](https://github.com/4v3ngR/kwin-effects-glass), sous GPL-3.0.
