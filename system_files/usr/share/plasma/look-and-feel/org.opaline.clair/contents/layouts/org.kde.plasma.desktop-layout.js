// Barre hybride : menu à gauche, applications au centre, zone système à droite.
const barre = new Panel;
barre.location = "bottom";
barre.height = 2 * Math.ceil(gridUnit * 2.75 / 2);
barre.floating = true;
barre.opacity = "translucent";

const menu = barre.addWidget("org.kde.plasma.kickoff");
menu.currentConfigGroup = ["General"];
menu.writeConfig("favorites", [
    "preferred://browser",
    "org.kde.dolphin.desktop",
    "org.kde.discover.desktop",
    "systemsettings.desktop"
]);

barre.addWidget("org.kde.plasma.panelspacer");

const taches = barre.addWidget("org.kde.plasma.icontasks");
taches.currentConfigGroup = ["General"];
taches.writeConfig("fill", false);
taches.writeConfig("launchers", [
    "preferred://filemanager",
    "preferred://browser",
    "applications:org.kde.discover.desktop"
]);

barre.addWidget("org.kde.plasma.panelspacer");
barre.addWidget("org.kde.plasma.systemtray");
barre.addWidget("org.kde.plasma.digitalclock");
barre.addWidget("org.kde.plasma.showdesktop");

for (const bureau of desktopsForActivity(currentActivity())) {
    bureau.wallpaperPlugin = "org.kde.image";
}
