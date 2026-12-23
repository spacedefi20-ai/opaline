# 0001 : partir de l'image Fedora Kinoite

- **Statut :** proposé, à confirmer par l'équipe à la fin de la phase 0
- **Date :** 23 décembre 2026

## Contexte

Linux seul est un noyau. Il ne contient ni bureau, ni installateur, ni magasin, ni mises à jour. Tout système « basé sur Linux » ajoute ces milliers de composants, en les assemblant soi-même ou en partant d'un assemblage existant.

## Décision

Opaline est un système à part entière, avec son nom, son bureau et ses applications. Il part de l'image Fedora Kinoite publiée par Universal Blue.

## Autres voies

| Voie | Pourquoi pas maintenant |
|---|---|
| Tout assembler soi-même (Linux From Scratch, Buildroot, Yocto) | Il faudrait suivre les failles de milliers de composants et refaire la compatibilité matérielle, avant toute nouveauté visible |
| Ubuntu LTS | Bon plan B, mais sans retour arrière du système entier |
| Debian, Arch | Voir la section 2.1 du plan |

## Conséquences

- La base tient en une ligne du `Containerfile` (`BASE_IMAGE`). Une autre image Fedora se change ainsi. Passer à Ubuntu demanderait de réécrire `build_files/`.
- Le thème, les réglages KDE et les futures applications ne dépendent pas de Fedora.
- Les logos Fedora sont retirés, la mention « basé sur Fedora » est conservée.
