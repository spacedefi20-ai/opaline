#!/usr/bin/env python3
"""Contrôle les fichiers du dépôt sans construire l'image. Fonctionne sous Windows et Linux."""
import json
import re
import sys
import tomllib
from pathlib import Path

RACINE = Path(__file__).resolve().parent.parent
FICHIERS = RACINE / "system_files"
XDG = FICHIERS / "usr/share/kde-settings/kde-profile/default/xdg"
THEMES = FICHIERS / "usr/share/plasma/look-and-feel"
erreurs = []


def verifier(condition, message):
    if not condition:
        erreurs.append(message)


def lire_ini(chemin):
    """Lit un fichier KConfig, .desktop ou systemd et signale les doublons."""
    groupes, groupe = {}, None
    for n, ligne in enumerate(chemin.read_text(encoding="utf-8").splitlines(), 1):
        ligne = ligne.strip()
        if not ligne or ligne.startswith("#"):
            continue
        if ligne.startswith("["):
            verifier(ligne.endswith("]"), f"{chemin.name}:{n} groupe mal fermé")
            verifier(ligne not in groupes, f"{chemin.name}:{n} groupe en double {ligne}")
            groupe = groupes.setdefault(ligne, {})
            continue
        cle, egal, valeur = ligne.partition("=")
        if not egal or groupe is None:
            erreurs.append(f"{chemin.name}:{n} ligne invalide")
            continue
        verifier(cle not in groupe, f"{chemin.name}:{n} clé en double {cle}")
        groupe[cle] = valeur
    return groupes


textes = [p for p in RACINE.rglob("*") if p.is_file() and not {".git", ".pytest_cache", "__pycache__"} & set(p.parts)]
for p in textes:
    verifier(b"\r\n" not in p.read_bytes(), f"{p.relative_to(RACINE)} : fins de ligne Windows")
verifier(not (RACINE / "cosign.key").exists(), "cosign.key ne doit pas être dans le dépôt")

# Réglages KDE
glob, kwin = lire_ini(XDG / "kdeglobals"), lire_ini(XDG / "kwinrc")
for p in XDG.iterdir():
    lire_ini(p)
themes = {d.name for d in THEMES.iterdir()}
for cle in ("LookAndFeelPackage", "DefaultLightLookAndFeel", "DefaultDarkLookAndFeel"):
    verifier(glob["[KDE]"].get(cle) in themes, f"kdeglobals : {cle} désigne un thème absent")
verifier("Ctrl+Y" in glob["[Shortcuts]"]["Redo"], "Ctrl+Y ne rétablit pas")
verifier(glob["[KDE]"]["SingleClick"] == "false", "le double-clic n'est pas actif")
verifier({kwin["[Plugins]"][c] for c in ("blurEnabled", "glassEnabled")} == {"true", "false"},
         "un seul effet de flou doit être actif")

# Thèmes
dispositions = set()
for d in THEMES.iterdir():
    meta = json.loads((d / "metadata.json").read_text(encoding="utf-8"))
    verifier(meta["KPlugin"]["Id"] == d.name, f"{d.name} : identifiant différent du dossier")
    lire_ini(d / "contents/defaults")
    dispositions.add((d / "contents/layouts/org.kde.plasma.desktop-layout.js").read_bytes())
verifier(len(dispositions) == 1, "les deux thèmes doivent partager la même disposition")

# Menus du clic droit
for p in (FICHIERS / "usr/share/kio/servicemenus").glob("*.desktop"):
    g = lire_ini(p)
    for action in filter(None, g["[Desktop Entry]"]["Actions"].split(";")):
        bloc = g.get(f"[Desktop Action {action}]", {})
        verifier({"Name", "Name[fr]", "Icon", "Exec"} <= bloc.keys(), f"{p.name} : action {action} incomplète")

# Services et étapes de construction
for p in (FICHIERS / "usr/lib/systemd/system").iterdir():
    lire_ini(p)
lire_ini(FICHIERS / "usr/share/flatpak/preinstall.d/opaline.preinstall")
etapes = re.search(r"for etape in (.+?); do", (RACINE / "build_files/build.sh").read_text(encoding="utf-8"))[1].split()
presentes = sorted(p.stem for p in (RACINE / "build_files").glob("[0-9]*.sh"))
verifier(etapes == presentes, f"build.sh exécute {etapes}, dossier : {presentes}")
for p in (RACINE / "disk_config").glob("*.toml"):
    tomllib.loads(p.read_text(encoding="utf-8"))
disque = tomllib.loads((FICHIERS / "usr/lib/bootc/install/50-opaline.toml").read_text(encoding="utf-8"))
verifier(disque["install"]["filesystem"]["root"]["type"] == "btrfs", "système de fichiers du disque non défini")

for e in erreurs:
    print("ERREUR", e)
print(f"{len(textes)} fichiers contrôlés, {len(erreurs)} erreur(s)")
sys.exit(bool(erreurs))
