-- oink.industries
-- lua source: @militaryrp/gamemode/modules/weapons/sh_tfa_fr.lua


ParadoxMRP = ParadoxMRP or {}
ParadoxMRP.Weapons = ParadoxMRP.Weapons or {}

local Weapons = ParadoxMRP.Weapons

Weapons.SlotMeta = {
optic = {label = "Optique", shortLabel = "Optique", icon = "crosshair", order = 1},
muzzle = {label = "Bouche / Silencieux", shortLabel = "Bouche", icon = "mute", order = 2},
barrel = {label = "Canon", shortLabel = "Canon", icon = "wrench", order = 3},
underbarrel = {label = "Sous-canon", shortLabel = "Sous-canon", icon = "sliders", order = 4},
tactical = {label = "Laser / Lampe", shortLabel = "Tactique", icon = "eye", order = 5},
magazine = {label = "Chargeur", shortLabel = "Chargeur", icon = "bag", order = 6},
ammo = {label = "Munitions", shortLabel = "Munitions", icon = "box", order = 7},
stock = {label = "Crosse", shortLabel = "Crosse", icon = "shield", order = 8},
skin = {label = "Finition", shortLabel = "Finition", icon = "palette", order = 9},
other = {label = "Accessoire", shortLabel = "Autre", icon = "settings", order = 10},
}

local LANGUAGE_PHRASES = {

["tfa.inspect.creator"] = "Créateur : %s",
["tfa.inspect.manufacturer"] = "Fabricant : %s",
["tfa.inspect.capacity"] = "Capacité : %s coups",
["tfa.inspect.ammotype"] = "Munitions : %s",
["tfa.inspect.purpose"] = "Rôle : %s",
["tfa.inspect.condition"] = "État : %s %%",

["tfa.inspect.stat.accuracy"] = "Précision visée : %s",
["tfa.inspect.stat.accuracy.hip"] = "Précision au jugé : %s",
["tfa.inspect.stat.rpm"] = "Cadence de tir : %s coups/min",
["tfa.inspect.stat.mobility"] = "Mobilité : %s %%",
["tfa.inspect.stat.damage"] = "Dégâts : %s",
["tfa.inspect.stat.range"] = "Portée : %s km",
["tfa.inspect.stat.stability"] = "Stabilité : %s %%",
["tfa.inspect.stat.bashdamage"] = "Dégâts de crosse : %s",
["tfa.inspect.damagedrop"] = "Dégâts selon la distance",

["tfa.inspect.val.degrees"] = "%.2f°",
["tfa.inspect.val.moa"] = "%d MOA",


["tfa.hud.ammo.clip1"] = "CHARGEUR : %s",
["tfa.hud.ammo.reserve1"] = "RÉSERVE : %s",
["tfa.hud.ammo.clip2"] = "CHARG. ALT : %s",
["tfa.hud.ammo.reserve2"] = "RÉSERVE ALT : %s",
["tfa.hud.ammo1"] = "MUNITIONS : %s",
["tfa.hud.ammo2"] = "MUN. ALT : %s",
["tfa.hud.jammed"] = "Arme enrayée !",

["tfa.msg.weaponjammed"] = "Votre arme s'est enrayée. Rechargez pour la désenrayer.",
["tfa.msg.firemode"] = "Mode de tir : %s",


["tfa.settings.client"] = "Client",
["tfa.settings.server"] = "Serveur",
["tfa.settingswindow.title"] = "Paramètres TFA Base",

["tfa.svsettings.dryfire"] = "Exiger un rechargement manuel",
["tfa.svsettings.dynaccuracy"] = "Précision dynamique",
["tfa.svsettings.stripempty"] = "Retirer les armes vides",
["tfa.svsettings.ironsight"] = "Activer la visée",
["tfa.svsettings.sprint"] = "Activer le sprint moderne",
["tfa.svsettings.attachments"] = "Activer les accessoires",
["tfa.svsettings.randomizenpcatts"] = "Accessoires aléatoires pour les PNJ",
["tfa.svsettings.cmenu"] = "Activer le menu contextuel TFA",
["tfa.svsettings.penetration"] = "Activer la pénétration des balles",
["tfa.svsettings.ricochet"] = "Activer les ricochets",
["tfa.svsettings.doorbust"] = "Destruction des portes par balle",
["tfa.svsettings.doorbash"] = "Défonçage des portes au corps à corps",
["tfa.svsettings.reloads"] = "Activer le rechargement",
["tfa.svsettings.jamming"] = "Activer l'enrayement",
["tfa.svsettings.nearlyempty"] = "Sons de chargeur presque vide",
["tfa.svsettings.legacyreloads"] = "Rechargement classique",
["tfa.svsettings.fixedcrosshair"] = "Fixer le réticule au centre de l'écran",
["tfa.svsettings.crosshairshowplayer"] = "Le réticule signale les joueurs",
["tfa.svsettings.crosshairshowplayerteam"] = "Le réticule indique l'équipe",
["tfa.svsettings.damagemult"] = "Multiplicateur de dégâts",
["tfa.svsettings.damagemultnpc"] = "Multiplicateur de dégâts (PNJ)",
["tfa.svsettings.damagemultrand_min"] = "Multiplicateur aléatoire minimal",
["tfa.svsettings.damagemultrand_max"] = "Multiplicateur aléatoire maximal",
["tfa.svsettings.damagemultrand_tip"] = "Multiplicateur aléatoire appliqué aux dégâts. "
.. "Mettez 1 et 1 pour désactiver.",
["tfa.svsettings.doorrespawntime"] = "Temps de réapparition des portes",
["tfa.svsettings.jamchance"] = "Multiplicateur de risque d'enrayement",
["tfa.svsettings.jamfactormult"] = "Multiplicateur d'encrassement",
["tfa.svsettings.jamfactorinc"] = "Vitesse d'encrassement par tir",
["tfa.svsettings.forcemult"] = "Multiplicateur de force d'impact",
["tfa.svsettings.penpowermul"] = "Multiplicateur de pénétration",
["tfa.svsettings.spreadmult"] = "Multiplicateur de dispersion",
["tfa.svsettings.penetrationlimit"] = "Limite de pénétrations successives",
["tfa.svsettings.defaultclip"] = "Chargeurs par défaut (-1 = défaut)",
["tfa.svsettings.rangemod"] = "Atténuation maximale des dégâts à distance",
["tfa.svsettings.randomseed"] = "Graine aléatoire supplémentaire côté serveur",
["tfa.svsettings.randomseed_tip"] = "Peut désynchroniser les impacts client et serveur. "
.. "À activer en connaissance de cause.",
["tfa.svsettings.fov.sprintmod"] = "Modifier le champ de vision en sprint",
["tfa.svsettings.recoilmult"] = "Multiplicateur de recul",
["tfa.svsettings.knockbackmult"] = "Multiplicateur de projection",
["tfa.svsettings.firstdrawanim"] = "Animation de première prise en main",


["tfa.sightsettings.3dscopes"] = "Activer les lunettes 3D",
["tfa.sightsettings.3dscopeshadows"] = "Activer les ombres de lunette 3D",
["tfa.sightsettings.3dsm"] = "Mode de sensibilité lunette 3D",
["tfa.sightsettings.3dsm.nc"] = "0 - Sans compensation",
["tfa.sightsettings.3dsm.sc"] = "1 - Compensation standard",
["tfa.sightsettings.3dsm.3d"] = "2 - Compensation 3D",
["tfa.sightsettings.3dsm.rt"] = "3 - Compensation FOV rendu RT",
["tfa.sightsettings.3dsq"] = "Qualité des lunettes 3D",
["tfa.sightsettings.3dsq.at"] = "-1 - Automatique",
["tfa.sightsettings.3dsq.ul"] = "0 - Élevée (1×)",
["tfa.sightsettings.3dsq.hq"] = "1 - Moyenne (0,5×)",
["tfa.sightsettings.3dsq.mq"] = "2 - Basse (0,25×)",
["tfa.sightsettings.3dsq.lq"] = "3 - Très basse (0,125×)",
["tfa.sightsettings.3dsb"] = "Mode de flou lunette 3D",
["tfa.sightsettings.3dsb.nb"] = "0 - Aucun flou",
["tfa.sightsettings.3dsb.sb"] = "1 - Flou standard",
["tfa.sightsettings.3dsb.bb"] = "2 - Flou bokeh",
["tfa.sightsettings.rtbgblurpasses"] = "Qualité du flou de lunette",
["tfa.sightsettings.rtbgblurintensity"] = "Intensité du flou de lunette",
["tfa.sightsettings.adstoggle"] = "Basculer la visée (appui simple)",
["tfa.sightsettings.adsresight"] = "Reprendre la visée après rechargement/sprint",
["tfa.sightsettings.responsive"] = "Visée hybride (maintien / bascule)",
["tfa.sightsettings.responsive_timer"] = "Délai de maintien de visée",
["tfa.sightsettings.scopesensscale"] = "Adapter la sensibilité au champ de vision",
["tfa.sightsettings.scopesenspct"] = "Sensibilité lunette (%)",


["tfa.vmsettings.viewbobanim"] = "Balancement animé de la vue",
["tfa.vmsettings.viewbobmult"] = "Intensité du balancement de vue",
["tfa.vmsettings.gunbobcustom"] = "Balancement d'arme personnalisé",
["tfa.vmsettings.gunswayinvert"] = "Inverser l'inertie de l'arme",
["tfa.vmsettings.gunbobmult"] = "Intensité du balancement d'arme",
["tfa.vmsettings.offset.x"] = "Décalage modèle en main - X",
["tfa.vmsettings.offset.y"] = "Décalage modèle en main - Y",
["tfa.vmsettings.offset.z"] = "Décalage modèle en main - Z",
["tfa.vmsettings.offset.fov"] = "Décalage modèle en main - FOV",
["tfa.vmsettings.fovmult"] = "Multiplicateur FOV modèle en main",
["tfa.vmsettings.centered"] = "Centrer l'arme en main",
["tfa.vmsettings.flip"] = "Inverser la main porteuse",
["tfa.vmsettings.laserdottrail"] = "Traînée du pointeur laser",
["tfa.vmsettings.nearwall"] = "Recul de l'arme près des murs",


["tfa.perfsettings.gasblur"] = "Flou thermique des gaz",
["tfa.perfsettings.mzsmoke"] = "Fumée à la bouche du canon",
["tfa.perfsettings.mztrail"] = "Traînées de fumée à la bouche",
["tfa.perfsettings.mztrail.limit"] = "Limiter les traînées de fumée",
["tfa.perfsettings.ejsmoke"] = "Fumée d'éjection des douilles",
["tfa.perfsettings.impactfx"] = "Effets d'impact personnalisés",
["tfa.perfsettings.ricochetfx"] = "Effets de ricochet",
["tfa.perfsettings.oldshells"] = "Éjection classique des douilles",
["tfa.perfsettings.adsdof"] = "Profondeur de champ en visée",
["tfa.perfsettings.adsdof.hd"] = "Profondeur de champ haute qualité",
["tfa.perfsettings.ejlife"] = "Durée de vie des douilles éjectées",
["tfa.perfsettings.ricochetspark.amount"] = "Nombre d'étincelles de ricochet",
["tfa.perfsettings.ricochetspark.life"] = "Durée des étincelles de ricochet",
["tfa.perfsettings.penetrationdecal"] = "Impacts de pénétration",


["tfa.hudsettings.label"] = "ATH",
["tfa.hudsettings.enabled"] = "Activer l'ATH TFA",
["tfa.hudsettings.fadein"] = "Durée d'apparition ATH munitions",
["tfa.hudsettings.hangtime"] = "Temps d'affichage ATH après action",
["tfa.hudsettings.fallback"] = "Activer l'ATH de secours simplifié",
["tfa.hudsettings.fallback.desc"] = "Affiché quand l'ATH 3D2D est désactivé pour fournir "
.. "les informations essentielles.",
["tfa.hudsettings.crosshair.label"] = "Réticule",
["tfa.hudsettings.crosshair.enabled"] = "Activer le réticule personnalisé",
["tfa.hudsettings.crosshair.dot"] = "Afficher le point central",
["tfa.hudsettings.crosshair.triangular"] = "Utiliser un réticule triangulaire",
["tfa.hudsettings.crosshair.pump"] = "Retour visuel du réarmement",
["tfa.hudsettings.crosshair.length.usepixels"] = "Longueur du réticule en pixels",
["tfa.hudsettings.crosshair.length"] = "Longueur du réticule",
["tfa.hudsettings.crosshair.gapscale"] = "Écartement du réticule",
["tfa.hudsettings.crosshair.width"] = "Épaisseur du réticule",
["tfa.hudsettings.crosshair.color"] = "Couleur du réticule",
["tfa.hudsettings.crosshair.teamcolor"] = "Colorer le réticule selon la cible",
["tfa.hudsettings.crosshair.teamcolor.enemy"] = "Couleur sur cible ennemie",
["tfa.hudsettings.crosshair.teamcolor.friendly"] = "Couleur sur cible alliée",
["tfa.hudsettings.crosshair.outline.enabled"] = "Contour du réticule",
["tfa.hudsettings.crosshair.outline.width"] = "Épaisseur du contour",
["tfa.hudsettings.crosshair.outline.color"] = "Couleur du contour",
["tfa.hudsettings.hitmarker.label"] = "Marqueur de touche",
["tfa.hudsettings.hitmarker.enabled"] = "Activer le marqueur de touche",
["tfa.hudsettings.hitmarker.3d.all"] = "Marqueur 3D pour toutes les armes",
["tfa.hudsettings.hitmarker.3d.shotguns"] = "Marqueur 3D pour les fusils à pompe",
["tfa.hudsettings.hitmarker.solidtime"] = "Durée fixe du marqueur",
["tfa.hudsettings.hitmarker.fadetime"] = "Durée de fondu du marqueur",
["tfa.hudsettings.hitmarker.scale"] = "Taille du marqueur de touche",
["tfa.hudsettings.hitmarker.color"] = "Couleur du marqueur de touche",
["tfa.hudsettings.scalemul"] = "Échelle de l'ATH TFA",
["tfa.hudsettings.keybindhints.label"] = "Indications de touches",
["tfa.hudsettings.keybindhints.enabled"] = "Afficher les indications de touches",
["tfa.hudsettings.keybindhints.solidtime"] = "Durée d'affichage des indications",
["tfa.hudsettings.keybindhints.fadeintime"] = "Fondu d'entrée des indications",
["tfa.hudsettings.keybindhints.fadeouttime"] = "Fondu de sortie des indications",
["tfa.hudsettings.firemodenotifier.label"] = "Notification de mode de tir",
["tfa.hudsettings.firemodenotifier.off"] = "Désactivée",
["tfa.hudsettings.firemodenotifier.printmessage"] = "Message ATH",
["tfa.hudsettings.firemodenotifier.notification"] = "Notification",


["tfa.devsettings.adminonly"] = "ATTENTION : options réservées au diagnostic pouvant réduire les performances.",
["tfa.devsettings.debug.crosshair"] = "Afficher le réticule de diagnostic",
["tfa.devsettings.debug.animations"] = "Afficher l'état et le nom d'animation",
["tfa.devsettings.debug.rtshadow"] = "Afficher l'overlay RT de diagnostic",
["tfa.devsettings.debug.cache"] = "Désactiver le cache des statistiques",
["tfa.devsettings.statmigrator.label"] = "Traducteur de noms de statistiques",
["tfa.devsettings.statmigrator.help"] = "Convertit les anciens noms de stats vers la version de données actuelle.",
["tfa.devsettings.statmigrator.dataversion"] = "Version de données actuelle (%s) : %s",
["tfa.devsettings.statmigrator.old_name"] = "Ancien nom de stat",
["tfa.devsettings.statmigrator.new_name"] = "Nouveau nom de stat",
["tfa.devsettings.statmigrator.copy_btn.label"] = "Copier le nouveau nom",
["tfa.devsettings.documentation.label"] = "Documentation de référence pour les créateurs d'armes TFA.",
["tfa.devsettings.documentation.btn.github"] = "Documentation GitHub",


["tfa.colorsettings.laser"] = "Couleur du laser",
["tfa.colorsettings.reticule"] = "Couleur du réticule optique",

["tfa.ballisticsettings.enabled"] = "Activer la balistique",
["tfa.ballisticsettings.customgravity"] = "Gravité personnalisée des projectiles",
["tfa.ballisticsettings.customgravityvalue"] = "Intensité de gravité personnalisée",
["tfa.ballisticsettings.mindist"] = "Distance d'activation (-1 = toujours)",
["tfa.ballisticsettings.bullet.life"] = "Durée de vie des projectiles",
["tfa.ballisticsettings.bullet.damping.air"] = "Résistance de l'air",
["tfa.ballisticsettings.bullet.damping.water"] = "Résistance de l'eau",
["tfa.ballisticsettings.bullet.velocity"] = "Vitesse des projectiles",
["tfa.ballisticsettings.substeps"] = "Sous-étapes de simulation",
["tfa.ballisticsettings.fx.bullet"] = "Modèles de projectiles",
["tfa.ballisticsettings.fx.hq"] = "Calcul de position haute précision",
["tfa.ballisticsettings.fx.mp"] = "Balistique multijoueur",
["tfa.ballisticsettings.fx.mptracer"] = "Balles traçantes multijoueur",
["tfa.ballisticsettings.tracer"] = "Style de balle traçante",
["tfa.ballisticsettings.tracer.di"] = "0 - Désactivé",
["tfa.ballisticsettings.tracer.sm"] = "1 - Fumée",
["tfa.ballisticsettings.tracer.re"] = "2 - Rouge vif",


["tfa.about.version"] = "Version %s",
["tfa.about.author"] = "Créé par %s",
["tfa.about.maintain"] = "Maintenu par %s et %s",
["tfa.about.contributors"] = "Contributions supplémentaires : %s",
["tfa.about.font"] = "Police embarquée utilisée :",
["tfa.about.changelog.label"] = "Historique des versions :",
["tfa.about.changelog.btn.github"] = "Notes de version GitHub",
["tfa.about.changelog.btn.steam"] = "Notes de version Steam",

["tfa.inspectsettings.inspectdof.enabled"] = "Flou bokeh en inspection",
["tfa.inspectsettings.inspectdof.radius"] = "Rayon du flou bokeh",
["tfa.inspectsettings.hide"] = "Masquer l'écran d'inspection",
["tfa.inspectsettings.hidehud"] = "Masquer l'ATH pendant l'inspection",
["tfa.inspectsettings.hideinscreenshots"] = "Masquer l'inspection sur les captures",
["tfa.inspectsettings.newbars"] = "Barres de statistiques plates",
["tfa.inspectsettings.spreadinmoa"] = "Afficher la dispersion en MOA",


["tfa.attsettings.persist"] = "Mémoriser les accessoires équipés",
["tfa.attsettings.resetsaved.current.btn"] = "Réinitialiser les accessoires de l'arme actuelle",
["tfa.attsettings.resetsaved.current.title"] = "Réinitialiser les accessoires de %s",
["tfa.attsettings.resetsaved.current.text"] = "Voulez-vous vraiment réinitialiser les accessoires "
.. "de cette arme ?\nIls seront à nouveau enregistrés dès le prochain changement.",
["tfa.attsettings.resetsaved.all.btn"] = "Réinitialiser les accessoires de TOUTES les armes",
["tfa.attsettings.resetsaved.all.title"] = "Réinitialiser tous les accessoires",
["tfa.attsettings.resetsaved.all.text"] = "Voulez-vous vraiment réinitialiser les accessoires "
.. "de TOUTES les armes ?\nCette action est irréversible.",

["tfa.smsettings.viewmodel"] = "Arme en main",
["tfa.smsettings.sights"] = "Optiques / Visée",
["tfa.smsettings.perf"] = "Performances",
["tfa.smsettings.hud"] = "ATH / Réticule",
["tfa.smsettings.dev"] = "Développeur",
["tfa.smsettings.color"] = "Couleurs",
["tfa.smsettings.ballistics"] = "Balistique",
["tfa.smsettings.server"] = "Admin / Serveur",
["tfa.smsettings.keybinds"] = "Raccourcis",
["tfa.smsettings.about"] = "À propos",
["tfa.smsettings.inspect"] = "Menu d'inspection",

["tfa.menubar.npcs.weapon"] = "Remplacement d'arme PNJ (TFA)",


["tfa.hudpreset.cross"] = "Croix",
["tfa.hudpreset.crysis2"] = "Crysis 2",
["tfa.hudpreset.dot"] = "Point minimaliste",
["tfa.hudpreset.hl2"] = "Half-Life 2",
["tfa.hudpreset.hl2plus"] = "Half-Life 2 amélioré",
["tfa.hudpreset.rockstar"] = "Rockstar (GTA V / Max Payne 3)",


["tfa.keybinds.help.bind"] = "Attribuez une touche à chaque action TFA dans ce menu.",
["tfa.keybinds.help.bound"] = "Lorsqu'une touche est attribuée, la combinaison par défaut est désactivée.",
["tfa.keybinds.help.unbind"] = "Clic droit sur une touche pour réinitialiser sa valeur par défaut.",

["tfa.keybind.bash"] = "Coup de crosse / Attaque secondaire",
["tfa.keybind.customize"] = "Personnalisation / Menu d'inspection",
["tfa.keybind.inspect"] = "Inspecter l'arme",
["tfa.keybind.firemode"] = "Changer de mode de tir",
["tfa.keybind.silencer"] = "Monter / Retirer le silencieux",


["tfa.firemode.safe"] = "Sécurité",
["tfa.firemode.auto"] = "Automatique",
["tfa.firemode.single"] = "Simple action",
["tfa.firemode.revolver"] = "Double action",
["tfa.firemode.bolt"] = "Verrou",
["tfa.firemode.pump"] = "Pompe",
["tfa.firemode.semi"] = "Semi-automatique",
["tfa.firemode.burst"] = "Rafale %s coups",


["tfa.ammo.pistol"] = "Munitions de pistolet",
["tfa.ammo.smg1"] = "Munitions de pistolet-mitrailleur",
["tfa.ammo.ar2"] = "Munitions de fusil",
["tfa.ammo.buckshot"] = "Cartouches calibre 12",
["tfa.ammo.357"] = "Munitions de revolver (.357)",
["tfa.ammo.sniperpenetratedround"] = "Munitions de précision",


["tfa.weptype.generic"] = "Arme",
["tfa.weptype.pistol"] = "Pistolet",
["tfa.weptype.machpistol"] = "Pistolet automatique",
["tfa.weptype.revolver"] = "Revolver",
["tfa.weptype.smg"] = "Pistolet-mitrailleur",
["tfa.weptype.rifle"] = "Fusil d'assaut",
["tfa.weptype.carbine"] = "Carabine",
["tfa.weptype.lmg"] = "Mitrailleuse légère",
["tfa.weptype.shotgun"] = "Fusil à pompe",
["tfa.weptype.dmr"] = "Fusil de précision semi-auto",
["tfa.weptype.sniper"] = "Fusil de précision",
["tfa.weptype.grenade"] = "Grenade",
["tfa.weptype.launcher"] = "Lance-roquettes",
["tfa.weptype.pistol.dual"] = "Pistolets jumelés",
["tfa.weptype.revolver.dual"] = "Revolvers jumelés",
["tfa.weptype.smg.dual"] = "Pistolets-mitrailleurs jumelés",
["tfa.weptype.generic.dual"] = "Armes jumelées",


["tfa.keys.lmb"] = "CLIC G.",
["tfa.keys.lmb_full"] = "Bouton gauche de la souris",
["tfa.keys.rmb"] = "CLIC D.",
["tfa.keys.rmb_full"] = "Bouton droit de la souris",
["tfa.keys.mmb"] = "MOLETTE",
["tfa.keys.mmb_full"] = "Bouton central de la souris",

["tfa.hint.keys.ironsights"] = "Viser",
["tfa.hint.keys.customize"] = "Inspection et accessoires",
["tfa.hint.keys.inspect"] = "Inspecter l'arme",
["tfa.hint.keys.firemode"] = "Changer de mode de tir",
["tfa.hint.keys.safety"] = "Activer / Couper la sécurité",
["tfa.hint.keys.silencer"] = "Monter / Retirer le silencieux",
["tfa.hint.keys.meleebash"] = "Coup de crosse",
["tfa.hint.keys.altattack"] = "Attaque secondaire",
["tfa.hint.keys.flashlight"] = "Allumer / Éteindre la lampe",
["tfa.hint.keys.grenadelauncher"] = "Basculer sur le lance-grenades",
["tfa.hint.keys.showkeys"] = "Afficher les commandes",


["tfbow_arrow_ammo"] = "Flèches",
["tfbow_bolt_ammo"] = "Carreaux d'arbalète",
["SniperPenetratedRound_ammo"] = "Munitions de précision",
["AirboatGun_ammo"] = "Munitions Winchester",
["AR2_ammo"] = "Munitions de fusil",
["ar2_ammo"] = "Munitions de fusil",
["Pistol_ammo"] = "Munitions de pistolet",
["pistol_ammo"] = "Munitions de pistolet",
["SMG1_ammo"] = "Munitions de pistolet-mitrailleur",
["smg1_ammo"] = "Munitions de pistolet-mitrailleur",
["Buckshot_ammo"] = "Cartouches calibre 12",
["buckshot_ammo"] = "Cartouches calibre 12",
["357_ammo"] = "Munitions .357 Magnum",
["RPG_Round_ammo"] = "Roquettes antichar",
["rpg_round_ammo"] = "Roquettes antichar",
["SMG1_Grenade_ammo"] = "Grenades 40 mm",
["smg1_grenade_ammo"] = "Grenades 40 mm",
["PanzerFaust3 Rocket_ammo"] = "Roquette Panzerfaust 3",
["slam_ammo"] = "Roquettes antichar",
["SLAM_ammo"] = "Roquettes antichar",
["Grenade_ammo"] = "Grenades",
["XBowBolt_ammo"] = "Carreaux d'arbalète",
["AR2AltFire_ammo"] = "Charges spéciales",


["insurgency_weapon_gp25_he"] = "Lance-grenades GP-25",
["insurgency_weapon_m203_he"] = "Lance-grenades M203",
["insurgency_weapon_upgrade_2xaimpoint"] = "Viseur Aimpoint CompM2 2×",
["insurgency_weapon_upgrade_2xaimpoint_desc"] = "Viseur point rouge avec grossissement 2×.",
["insurgency_weapon_upgrade_aimpoint"] = "Viseur Aimpoint CompM2",
["insurgency_weapon_upgrade_aimpoint_desc"] = "Viseur point rouge tactique pour acquisition rapide.",
["insurgency_weapon_upgrade_elcan"] = "Lunette C79 ELCAN 3,4×",
["insurgency_weapon_upgrade_elcan_desc"] = "Lunette optique militaire à grossissement 3,4×.",
["insurgency_weapon_upgrade_flashlight"] = "Lampe tactique",
["insurgency_weapon_upgrade_flashlight_desc"] = "Éclaire les zones sombres devant l'arme.",
["insurgency_weapon_upgrade_flipsights"] = "Organes de visée rabattables",
["insurgency_weapon_upgrade_foregrip"] = "Poignée verticale",
["insurgency_weapon_upgrade_foregrip_desc"] = "Améliore la prise en main sous le garde-main.",
["insurgency_weapon_upgrade_heavybarrel"] = "Canon lourd",
["insurgency_weapon_upgrade_heavybarrel_desc"] = "Canon renforcé stabilisant le tir soutenu.",
["insurgency_weapon_upgrade_holographic"] = "Viseur holographique EOTech 552",
["insurgency_weapon_upgrade_holographic_desc"] = "Viseur holographique à champ large pour combat rapproché.",
["insurgency_weapon_upgrade_kobra"] = "Viseur réflex Kobra",
["insurgency_weapon_upgrade_kobra_desc"] = "Viseur réflex russe à réticule lumineux.",
["insurgency_weapon_upgrade_lasersight"] = "Pointeur laser",
["insurgency_weapon_upgrade_lasersight_desc"] = "Projette un faisceau laser d'aide à la visée.",
["insurgency_weapon_upgrade_magazine_drum"] = "Chargeur tambour",
["insurgency_weapon_upgrade_magazine_extended"] = "Chargeur étendu",
["insurgency_weapon_upgrade_po4x24"] = "Lunette PO 4×24P",
["insurgency_weapon_upgrade_po4x24_desc"] = "Lunette optique russe à grossissement 4×.",
["insurgency_weapon_upgrade_scope_m40a1"] = "Lunette MX4 8,7×",
["insurgency_weapon_upgrade_scope_m40a1_desc"] = "Lunette longue portée à grossissement 8,7×.",
["insurgency_weapon_upgrade_scope_mosin"] = "Lunette de précision 7×",
["insurgency_weapon_upgrade_scope_mosin_desc"] = "Lunette de tireur d'élite à grossissement 7×.",
["insurgency_weapon_upgrade_silencer"] = "Silencieux",
["insurgency_weapon_upgrade_silencer_desc"] = "Atténue la détonation et la flamme de bouche.",
["insurgency_weapon_upgrade_speedloader"] = "Chargeur rapide (Speedloader)",
["insurgency_weapon_upgrade_speedloader_desc"] = "Recharge le barillet en une seule manœuvre.",


["BOLT-ACTION"] = "Verrou",
["Bolt-Action"] = "Verrou",
["PUMP-ACTION"] = "Pompe",
["Double-Action"] = "Double action",
["One-Shot"] = "Coup unique",
["Melee"] = "Corps à corps",
["Bow"] = "Arc",
["12 Gauge B1761 Shells"] = "Calibre 12 (cartouches B1761)",
["7.62x39mm 7N23 AP"] = "7,62×39 mm 7N23 perforantes",
[".338 Lapua Magnum API526"] = ".338 Lapua Magnum perforantes",
["5.56x45mm NATO M995"] = "5,56×45 mm OTAN M995",
["7.62x54mmR 7N1 AP"] = "7,62×54 mm R 7N1 perforantes",
[".357 Magnum AP"] = ".357 Magnum perforantes",
["9x18mm Makarov 7N30"] = "9×18 mm Makarov 7N30",
["5.45x39mm 7N22 AP"] = "5,45×39 mm 7N22 perforantes",
[".408 CheyTac AP"] = ".408 CheyTac perforantes",
["9x19mm Parabellum M882"] = "9×19 mm Parabellum M882",
}

Weapons.LanguagePhrases = LANGUAGE_PHRASES

local RAW_ATT_NAMES = {
ag36_si_canted_rmr = "Trijicon RMR (Canted)",
ammo_dragonbreath_shells = "Dragon's Breath Shells",
ammo_flechette_shells = "Flechette Shells",
ddm4_si_canted_rmr = "Trijicon RMR (Canted)",
eft_fg_rk5 = "Zenit RK-5 Foregrip",
eft_si_pso = "PSO-1 1x/4x Scope",
eft_sil_rotor = "Rotor 43 7.62x54R muzzle brake-compensator",
grovez_ak12_skin1 = "Two-tone",
grovez_ak12_skin2 = "UNFORGIVEN",
grovez_ak12_stock_ak_evo = "AK-EVO Stock",
ins2_base_sight = "Mechanical Sight",
ins2_cz805_black = "Black Finish",
ins2_eft_aac = "AAC Illusion Silencer",
ins2_eft_lastac2 = "LAS/TAC 2 tactical flashlight",
ins2_eft_osprey = "SilencerCo Osprey Suppressor",
ins2_eft_rmr = "Trijicon RMR",
ins2_fg_grip = "Foregrip",
ins2_fg_m320 = "M320",
ins2_fg_m320_smoke = "M320-Smoke",
ins2_gl_base = "INS2 GL Base",
ins2_laser_anpeq15_black = "AN/PEQ-15 Laser + Flashlight",
ins2_laser_anpeq15_tan = "AN/PEQ-15 Laser + Flashlight",
ins2_laser_flashlight_x400 = "SureFire X400 Laser + Flashlight",
ins2_m9_inox = "Inox",
ins2_m9_stars = "Samurai Edge Classic",
ins2_mag_drum_81rd = "Drum Magazine",
ins2_pm_alt = "Alternative Look",
ins2_pm_honorary = "Honorary",
ins2_pm_soviet = "Classic Soviet Vintage",
ins2_scope_base = "INS2 RT Scope Base",
ins2_si_folded_alt = "Alternative Iron Sights",
ins2_si_mx4_2 = "MX4 Scope",
ins2_si_mx4_2_ayykyu7_2 = "Hunter Scope 2",
ins2_sks_partizan = "Partizan Camo",
ins2_stock_ots33 = "Metal Stock",
ins2_ub_laser_railed_ots33 = "SureFire X400 Laser + Flashlight",
ins2_ump45_desert = "Desert Camo",
ins2_ump45_pink_digital = "Pink Digital Camo",
inss2_salvo_12ga = "Salvo 12G Suppressor",
inss_asval_10_rnd = "10 Round Magazine",
inss_asval_40_rnd = "40 Round Magazine",
inss_fg_ag36 = "AG36",
inss_fg_ag36_smoke = "AG36-Smoke",
inss_fg_grip = "Foregrip",
inss_m14_bipod = "MK14 Bipod",
inss_si_slanted = "Point Shooting",
inss_speedreload = "Proficiency",
inss_vss_kit = "VSS Kit",
inss_vss_pso1_scope = "VSS PSO Scope",
leupold_mark_mk12_tfa = "Leupold Mark",
marnal_tom_m203 = "M203 - HK416 Tom",
military_grade_rounds = "Military Grade Rounds",
pkm_extmag = "150 Round Belt",
pkm_heavybarrel = "Heavy Barrel",
pks07_scope = "PKS-07",
pmii_scope_g28 = "Schmidt & Bender PM II 3-20x50 OEM",
remington_870_barrel_long = "Long Barrel",
remington_870_barrel_short = "Short Barrel",
remington_870_foregrip = "Foregrip",
remington_870_nostock = "No Stock",
rpk74m_assault_barrel = "AK-74M Barrel",
scope_acog_mlg = "ACOG",
t1_g28 = "T1",
tfa_anti_tank_rocket = "Anti-Tank Rocket",
tfa_dual_scope_thing_aimpoint = "Bundeswehr Hensoldt Dual Optic REDDOT",
tfa_dual_scope_thing_scope = "Bundeswehr Hensoldt Dual Optic Scope",
tfa_ins2_skin_akms_guerilla = "Guerilla",
tfa_ins2_skin_akms_tac = "Synthetic Tactical",
tfa_ins2_skin_akms_vintage = "Vintage",
tfa_ins2_wpn_akms_supp = "Suppressor",
tfa_ins2_wpn_akms_woodgrip = "Foregrip",
tfa_ins2_wpn_akms_woodgripblack = "Foregrip",
tfa_inss_scope_m110 = "DOS Scope",
tfa_pgo7_scope = "PGO-7",
tfa_sv98_black = "Black Skin",
tfa_tactical_point_shooting = "Tactical Point Shooting",
tfa_tom_cw_aimpoint_comp_m4 = "Aimpoint Comp M4 (Tom CW)",
tfa_tom_cw_aimpoint_comp_m5 = "Aimpoint Comp M5 (Tom CW)",
tfa_tom_cw_elcan_dfov_156 = "ELCAN DFOV 156 (Tom CW)",
tfa_tom_cw_elcan_specter_556 = "ELCAN Specter (Tom CW)",
tfa_tom_cw_elcan_specter_762 = "ELCAN Specter (Tom CW)",
tfa_tom_cw_eotech_552 = "EoTech 552 (Tom CW)",
tfa_tom_cw_sb_scope = "SB Scope (Tom CW)",
tfa_tom_cw_scrome_j10 = "SCROME J10 (Tom CW)",
tfa_tom_cw_scrome_j4 = "SCROME J4 (Tom CW)",
tfa_tom_cw_scrome_j8 = "SCROME J8 (Tom CW)",
ultimax100_drum = "Drum Magazine",
warface_cheytac_m200_gorgona_skin = "Gorgona Skin",
warface_cheytac_m200_railed = "Railed handguard",
warface_cheytac_m200_short_barrel = "Short Barrel",
warface_cheytac_m200_tactical_black_skin = "Tactical Black",
warface_m98b_flor_de_muerto_skin = "Flor De Muerto",
warface_m98b_pinky_skin = "Sweet Vengance",
warface_m98b_short_barrel = "Short Barrel",
warface_t5000_rage_skin = "Rage Skin",
base = "Base Attachment",
si_rt_base = "RT Scope Base",
ins2_br_heavy = "Heavy Barrel",
ins2_br_supp = "Suppressor",
ins2_fg_gp25 = "GP-25",
ins2_fg_m203 = "M203",
ins2_mag_ext_base = "INS2 Extended Mag Base",
ins2_mag_drum_75rd = "Drum Magazine",
ins2_mag_ext_carbine_30rd = "Extended Magazine",
ins2_mag_ext_pistol = "Extended Magazine",
ins2_mag_ext_rifle_30rd = "Extended Magazine",
ins2_mag_speedloader = "Speed Loader",
ins2_ub_flashlight = "Flashlight",
ins2_ub_laser = "Laser",
ins2_si_2xrds = "Aimpoint CompM2 2X",
ins2_si_c79 = "C79 Elcan",
ins2_si_mosin = "7X Scope",
ins2_si_mx4 = "MX4 Scope",
ins2_si_po4x = "PO 4x24P",
ins2_si_base = "INS2 Sight Base",
ins2_si_folded = "Folded Sights",
ins2_si_eotech = "EOTech 552",
ins2_si_kobra = "Kobra Reflex Sight",
ins2_si_rds = "Aimpoint CompM2",
ins2_br_deagle_comp = "Muzzle Brake",
ins2_br_deagle_ext = "Long Barrel",
ins2_deagle_black = "Black Finish",
ins2_deagle_gold = "Gold Finish",
ins2_deagle_olive = "OD Green Finish",
am_gib = "G.I.B Ammunition",
am_magnum = "Magnum Ammunition",
am_match = "Match Ammunition",
sg_frag = "Frag Ammunition",
sg_slug = "Slug Ammunition",
br_supp = "Suppressor",
si_acog = "ACOG",
si_aimpoint = "Aimpoint",
si_eotech = "EOTech",
}

local CANTED_RMR_DESC = {
{kind = "=", text = "Viseur point rouge Trijicon RMR de secours"},
{kind = "-", text = "Incompatible avec le tir pointé nocturne"},
{kind = "-", text = "+0,08 kg de poids"},
{kind = "-", text = "-1 en ergonomie"},
}

local FOREGRIP_STD_DESC = {
{kind = "+", text = "-60 % de recul vertical"},
{kind = "+", text = "-20 % de recul horizontal"},
{kind = "-", text = "-10 % de précision au jugé"},
{kind = "-", text = "-5 % de précision en visée"},
{kind = "-", text = "Légère perte de vitesse de déplacement"},
}

local GL_UNDERBARREL_DESC = {
{kind = "+", text = "E + Clic pour basculer sur le lance-grenades"},
{kind = "+", text = "-20 % de recul vertical"},
{kind = "-", text = "-10 % de précision au jugé"},
{kind = "-", text = "-5 % de précision en visée"},
{kind = "-", text = "-5 % de vitesse de déplacement"},
}

local GL_SMOKE_DESC = {
{kind = "+", text = "E + Clic pour tirer des grenades fumigènes"},
{kind = "+", text = "-20 % de recul vertical"},
{kind = "-", text = "-10 % de précision au jugé"},
{kind = "-", text = "-5 % de précision en visée"},
{kind = "-", text = "-5 % de vitesse de déplacement"},
}

local PEQ15_DESC = {
{kind = "+", text = "Modules laser et lampe tactique combinés"},
{kind = "+", text = "Portée du pointeur laser étendue"},
{kind = "+", text = "-25 % de dispersion de base"},
{kind = "-", text = "+5 % de dispersion maximale"},
{kind = "-", text = "+5 % de temps de visée"},
}

local SUPPRESSOR_STD_DESC = {
{kind = "+", text = "Réduit le bruit des tirs"},
{kind = "+", text = "-10 % de dispersion"},
{kind = "+", text = "-10 % de recul vertical"},
{kind = "-", text = "-5 % de dégâts"},
}

Weapons.Attachments = {

ag36_si_canted_rmr = {
name = "Trijicon RMR incliné",
short = "RMR",
slot = "optic",
desc = CANTED_RMR_DESC,
},
ddm4_si_canted_rmr = {
name = "Trijicon RMR incliné",
short = "RMR",
slot = "optic",
desc = CANTED_RMR_DESC,
},
eft_si_pso = {
name = "Lunette PSO-1 1×/4×",
short = "PSO-1",
slot = "optic",
desc = {
{kind = "+", text = "Grossissement 4×"},
{kind = "-", text = "+30 % de temps de visée"},
{kind = "-", text = "-5 % de vitesse en visée"},
},
},
ins2_base_sight = {
name = "Organes de visée mécaniques",
short = "MÉCA.",
slot = "optic",
desc = {
{kind = "=", text = "+5 % de grossissement"},
{kind = "+", text = "-5 % de temps de visée"},
},
},
ins2_eft_rmr = {
name = "Viseur Trijicon RMR",
short = "RMR",
slot = "optic",
desc = {
{kind = "+", text = "+5 % de grossissement"},
{kind = "-", text = "+7,5 % de temps de visée"},
},
},
ins2_scope_base = {
name = "Base de lunette optique",
short = "BASE",
slot = "optic",
desc = {
{kind = "=", text = "Base technique pour lunettes optiques"},
},
},
ins2_si_2xrds = {
name = "Viseur Aimpoint CompM2 2×",
short = "2× RDS",
slot = "optic",
desc = {
{kind = "=", text = "Grossissement 2×"},
{kind = "-", text = "+10 % de temps de visée"},
{kind = "-", text = "-5 % de vitesse en visée"},
},
},
ins2_si_base = {
name = "Base de viseur",
short = "BASE",
slot = "optic",
desc = {},
},
ins2_si_c79 = {
name = "Lunette C79 ELCAN 3,4×",
short = "C79",
slot = "optic",
desc = {
{kind = "=", text = "Grossissement 3,4×"},
{kind = "-", text = "+20 % de temps de visée"},
{kind = "-", text = "-5 % de vitesse en visée"},
},
},
ins2_si_eotech = {
name = "Viseur holographique EOTech 552",
short = "EOTECH",
slot = "optic",
desc = {
{kind = "=", text = "+5 % de grossissement"},
{kind = "-", text = "+5 % de temps de visée"},
},
},
ins2_si_folded = {
name = "Organes de visée rabattables",
short = "RABAT.",
slot = "optic",
desc = {
{kind = "+", text = "Visée mécanique plus dégagée"},
{kind = "-", text = "+5 % de temps de visée"},
},
},
ins2_si_folded_alt = {
name = "Organes de visée rabattables",
short = "RABAT.",
slot = "optic",
desc = {
{kind = "=", text = "Organes mécaniques profilés à dégagement rapide"},
{kind = "-", text = "+5 % de temps de visée"},
},
},
ins2_si_kobra = {
name = "Viseur réflex Kobra",
short = "KOBRA",
slot = "optic",
desc = {
{kind = "=", text = "+5 % de grossissement"},
{kind = "-", text = "+5 % de temps de visée"},
},
},
ins2_si_mosin = {
name = "Lunette de précision 7×",
short = "LUN. 7×",
slot = "optic",
desc = {
{kind = "=", text = "Grossissement 7×"},
{kind = "-", text = "+30 % de temps de visée"},
{kind = "-", text = "-10 % de vitesse en visée"},
},
},
ins2_si_mx4 = {
name = "Lunette MX4 8,7×",
short = "MX4",
slot = "optic",
desc = {
{kind = "=", text = "Grossissement 8,7×"},
{kind = "-", text = "+40 % de temps de visée"},
{kind = "-", text = "-10 % de vitesse en visée"},
},
},
ins2_si_mx4_2 = {
name = "Lunette MX4 8,7×",
short = "MX4",
slot = "optic",
desc = {
{kind = "=", text = "Grossissement 8,7×"},
{kind = "-", text = "+40 % de temps de visée"},
{kind = "-", text = "-10 % de vitesse en visée"},
},
},
ins2_si_mx4_2_ayykyu7_2 = {
name = "Lunette Hunter 8,7×",
short = "MX4",
slot = "optic",
desc = {
{kind = "=", text = "Grossissement 8,7×"},
{kind = "-", text = "+40 % de temps de visée"},
{kind = "-", text = "-10 % de vitesse en visée"},
},
},
ins2_si_po4x = {
name = "Lunette PO 4×24P",
short = "PO 4×",
slot = "optic",
desc = {
{kind = "=", text = "Grossissement 4×"},
{kind = "-", text = "+25 % de temps de visée"},
{kind = "-", text = "-5 % de vitesse en visée"},
},
},
ins2_si_rds = {
name = "Viseur Aimpoint CompM2",
short = "RDS",
slot = "optic",
desc = {
{kind = "=", text = "+10 % de grossissement"},
{kind = "-", text = "+7,5 % de temps de visée"},
},
},
inss_si_slanted = {
name = "Visée inclinée (45°)",
short = "INCLINÉ",
slot = "optic",
desc = {
{kind = "+", text = "Incline l'arme sur le côté pour le tir rapproché"},
},
},
inss_vss_pso1_scope = {
name = "Lunette PSO-1 VSS 7×",
short = "PSO-1",
slot = "optic",
desc = {
{kind = "+", text = "Grossissement 7×"},
{kind = "-", text = "-10 % de vitesse en visée"},
},
},
leupold_mark_mk12_tfa = {
name = "Lunette Leupold Mark 4 7×",
short = "LEUPOLD",
slot = "optic",
desc = {
{kind = "=", text = "Grossissement 7×"},
{kind = "-", text = "+10 % de temps de visée"},
{kind = "-", text = "-5 % de vitesse en visée"},
},
},
pks07_scope = {
name = "Lunette PKS-07 7×",
short = "PKS-07",
slot = "optic",
desc = {
{kind = "=", text = "Grossissement 7×"},
{kind = "-", text = "+10 % de temps de visée"},
{kind = "-", text = "-5 % de vitesse en visée"},
},
},
pmii_scope_g28 = {
name = "Lunette Schmidt & Bender PM II",
short = "PM II",
slot = "optic",
desc = {
{kind = "=", text = "Grossissement 7× (optique 3–20×50)"},
{kind = "-", text = "+30 % de temps de visée"},
{kind = "-", text = "-10 % de vitesse en visée"},
},
},
scope_acog_mlg = {
name = "Lunette ACOG 4×",
short = "ACOG",
slot = "optic",
desc = {
{kind = "=", text = "Grossissement 4×"},
{kind = "-", text = "+10 % de temps de visée"},
{kind = "-", text = "-5 % de vitesse en visée"},
},
},
si_acog = {
name = "Lunette ACOG 4×",
short = "ACOG",
slot = "optic",
desc = {
{kind = "=", text = "Grossissement 4×"},
{kind = "-", text = "+20 % de temps de visée"},
{kind = "-", text = "-10 % de vitesse en visée"},
},
},
si_aimpoint = {
name = "Viseur Aimpoint",
short = "AIMPT",
slot = "optic",
desc = {
{kind = "=", text = "+10 % de grossissement"},
{kind = "-", text = "+10 % de temps de visée"},
},
},
si_eotech = {
name = "Viseur holographique EOTech",
short = "EOTECH",
slot = "optic",
desc = {
{kind = "=", text = "+10 % de grossissement"},
{kind = "-", text = "+10 % de temps de visée"},
},
},
si_rt_base = {
name = "Base de lunette 3D",
short = "BASE",
slot = "optic",
desc = {},
},
t1_g28 = {
name = "Viseur Aimpoint Micro T-1",
short = "T-1",
slot = "optic",
desc = {
{kind = "=", text = "Grossissement 1,5×"},
{kind = "-", text = "+30 % de temps de visée"},
{kind = "-", text = "-10 % de vitesse en visée"},
},
},
tfa_dual_scope_thing_aimpoint = {
name = "Optique double Hensoldt (Point rouge)",
short = "HENSOLDT",
slot = "optic",
desc = {
{kind = "=", text = "Viseur point rouge supérieur 1×"},
{kind = "-", text = "+10 % de temps de visée"},
{kind = "-", text = "-5 % de vitesse en visée"},
},
},
tfa_dual_scope_thing_scope = {
name = "Optique double Hensoldt 3×",
short = "HENS. 3×",
slot = "optic",
desc = {
{kind = "=", text = "Lunette intégrée 3×"},
{kind = "-", text = "+10 % de temps de visée"},
{kind = "-", text = "-5 % de vitesse en visée"},
},
},
tfa_inss_scope_m110 = {
name = "Lunette tactique M110 6×",
short = "M110 6×",
slot = "optic",
desc = {
{kind = "=", text = "Grossissement 6×"},
{kind = "-", text = "+25 % de temps de visée"},
{kind = "-", text = "-5 % de vitesse en visée"},
},
},
tfa_pgo7_scope = {
name = "Lunette PGO-7 2×",
short = "PGO-7",
slot = "optic",
desc = {
{kind = "=", text = "Grossissement 2× avec réticule stadimétrique"},
{kind = "-", text = "+10 % de temps de visée"},
{kind = "-", text = "-5 % de vitesse en visée"},
},
},
tfa_tactical_point_shooting = {
name = "Visée tactique inclinée",
short = "VIS. TACT.",
slot = "optic",
desc = {
{kind = "+", text = "Meilleure visibilité en combat rapproché"},
{kind = "+", text = "Temps de visée réduit"},
{kind = "+", text = "Mobilité en visée améliorée"},
{kind = "-", text = "Peu adaptée au tir de précision"},
{kind = "=", text = "Recommandée avec un pointeur laser"},
},
},
tfa_tom_cw_aimpoint_comp_m4 = {
name = "Viseur Aimpoint CompM4",
short = "COMPM4",
slot = "optic",
desc = {
{kind = "=", text = "Viseur point rouge réglementaire Aimpoint CompM4"},
{kind = "+", text = "Acquisition de cible rapide à courte portée"},
},
},
tfa_tom_cw_aimpoint_comp_m5 = {
name = "Viseur Aimpoint CompM5",
short = "COMPM5",
slot = "optic",
desc = {
{kind = "=", text = "Viseur point rouge compact Aimpoint CompM5"},
{kind = "+", text = "Acquisition de cible rapide à courte portée"},
},
},
tfa_tom_cw_elcan_dfov_156 = {
name = "Lunette ELCAN SpecterDR 1,5–6×",
short = "ELCAN 6×",
slot = "optic",
desc = {
{kind = "=", text = "Lunette tactique grossissement 6×"},
{kind = "+", text = "Adaptée aux engagements moyenne et longue portée"},
},
},
tfa_tom_cw_elcan_specter_556 = {
name = "Lunette ELCAN SpecterDR 5,56",
short = "ELCAN 4×",
slot = "optic",
desc = {
{kind = "=", text = "Lunette tactique grossissement 4× (calibre 5,56 mm)"},
},
},
tfa_tom_cw_elcan_specter_762 = {
name = "Lunette ELCAN SpecterDR 7,62",
short = "ELCAN 4×",
slot = "optic",
desc = {
{kind = "=", text = "Lunette tactique grossissement 4× (calibre 7,62 mm)"},
},
},
tfa_tom_cw_eotech_552 = {
name = "Viseur holographique EOTech 552",
short = "EOTECH",
slot = "optic",
desc = {
{kind = "=", text = "Viseur holographique réglementaire à champ large"},
{kind = "+", text = "Acquisition de cible rapide en combat rapproché"},
},
},
tfa_tom_cw_sb_scope = {
name = "Lunette Schmidt & Bender 8×",
short = "S&B 8×",
slot = "optic",
desc = {
{kind = "=", text = "Lunette de tireur d'élite grossissement 8×"},
},
},
tfa_tom_cw_scrome_j10 = {
name = "Lunette SCROME J10 8×",
short = "J10",
slot = "optic",
desc = {
{kind = "=", text = "Lunette réglementaire française SCROME J10 (8×)"},
},
},
tfa_tom_cw_scrome_j4 = {
name = "Lunette SCROME J4 6×",
short = "J4",
slot = "optic",
desc = {
{kind = "=", text = "Lunette réglementaire française SCROME J4 (6×)"},
},
},
tfa_tom_cw_scrome_j8 = {
name = "Lunette SCROME J8 8×",
short = "J8",
slot = "optic",
desc = {
{kind = "=", text = "Lunette réglementaire française SCROME J8 (8×)"},
},
},


br_supp = {
name = "Silencieux",
short = "SIL.",
slot = "muzzle",
desc = SUPPRESSOR_STD_DESC,
},
eft_sil_rotor = {
name = "Frein de bouche Rotor 43",
short = "ROTOR",
slot = "muzzle",
desc = {
{kind = "+", text = "Réduit le bruit des tirs"},
{kind = "+", text = "-4 % de recul vertical"},
{kind = "-", text = "-12 % de vitesse de projectile"},
{kind = "-", text = "+10 % de temps de visée"},
},
},
ins2_br_deagle_comp = {
name = "Frein de bouche",
short = "FREIN",
slot = "muzzle",
desc = {
{kind = "+", text = "-10 % de recul global"},
{kind = "+", text = "-5 % de dispersion"},
},
},
ins2_br_supp = {
name = "Silencieux",
short = "SIL.",
slot = "muzzle",
desc = SUPPRESSOR_STD_DESC,
},
ins2_eft_aac = {
name = "Silencieux AAC Illusion",
short = "AAC",
slot = "muzzle",
desc = {
{kind = "+", text = "Réduit le bruit des tirs"},
{kind = "+", text = "-15 % de dispersion"},
{kind = "+", text = "-15 % de recul vertical"},
{kind = "-", text = "-8 % de dégâts"},
},
},
ins2_eft_osprey = {
name = "Silencieux SilencerCo Osprey",
short = "OSPREY",
slot = "muzzle",
desc = {
{kind = "+", text = "Réduit le bruit des tirs"},
{kind = "+", text = "-20 % de recul vertical"},
{kind = "+", text = "-10 % de dispersion"},
{kind = "-", text = "+10 % de temps de visée"},
{kind = "-", text = "-5 % de mobilité"},
},
},
inss2_salvo_12ga = {
name = "Silencieux Salvo 12G",
short = "SALVO 12",
slot = "muzzle",
desc = {
{kind = "+", text = "Réduit le bruit des tirs"},
{kind = "+", text = "-25 % de recul vertical"},
{kind = "+", text = "-10 % de dispersion"},
{kind = "-", text = "+10 % de temps de visée"},
{kind = "-", text = "-10 % de mobilité"},
},
},
tfa_ins2_wpn_akms_supp = {
name = "Silencieux PBS-1",
short = "SIL.",
slot = "muzzle",
desc = SUPPRESSOR_STD_DESC,
},


ins2_br_deagle_ext = {
name = "Canon long",
short = "C. LONG",
slot = "barrel",
desc = {
{kind = "+", text = "-5 % de recul vertical"},
{kind = "+", text = "-20 % de recul horizontal"},
{kind = "+", text = "-25 % de dispersion"},
{kind = "+", text = "+25 % de portée efficace"},
},
},
ins2_br_heavy = {
name = "Canon lourd",
short = "C. LOURD",
slot = "barrel",
desc = {
{kind = "=", text = "Canon renforcé stabilisant le tir soutenu"},
{kind = "+", text = "-10 % de recul vertical"},
{kind = "-", text = "-5 % de mobilité"},
},
},
pkm_heavybarrel = {
name = "Canon lourd PKM",
short = "C. LOURD",
slot = "barrel",
desc = {
{kind = "+", text = "+20 % de portée efficace"},
{kind = "-", text = "+8 % de temps de visée"},
},
},
remington_870_barrel_long = {
name = "Canon long",
short = "C. LONG",
slot = "barrel",
desc = {
{kind = "+", text = "+10 % de dégâts et de portée"},
{kind = "+", text = "-5 % de dispersion au jugé et en visée"},
{kind = "+", text = "+2 cartouches en magasin"},
{kind = "+", text = "Réduit le recul"},
{kind = "-", text = "-15 % de cadence de tir"},
{kind = "-", text = "-5 % de mobilité et temps de visée accru"},
},
},
remington_870_barrel_short = {
name = "Canon court",
short = "C. COURT",
slot = "barrel",
desc = {
{kind = "+", text = "+10 % de cadence de tir"},
{kind = "+", text = "+5 % de mobilité au jugé et en visée"},
{kind = "+", text = "Visée plus rapide et meilleure récupération"},
{kind = "-", text = "-10 % de dégâts et de portée"},
{kind = "-", text = "+10 % de dispersion (+5 % en visée)"},
{kind = "-", text = "-3 cartouches en magasin et recul accru"},
},
},
rpk74m_assault_barrel = {
name = "Canon court AK-74M",
short = "C. AK74M",
slot = "barrel",
desc = {
{kind = "+", text = "+10 % de cadence de tir"},
{kind = "+", text = "+5 % de vitesse de déplacement"},
{kind = "+", text = "Récupération de dispersion améliorée"},
{kind = "-", text = "-10 % de précision, dégâts et portée"},
{kind = "-", text = "Augmente le recul"},
},
},
warface_cheytac_m200_short_barrel = {
name = "Canon court",
short = "C. COURT",
slot = "barrel",
desc = {
{kind = "+", text = "+10 % de mobilité au jugé et en visée"},
{kind = "+", text = "Cadence et vitesse de visée accrues"},
{kind = "+", text = "Récupération de dispersion améliorée"},
{kind = "-", text = "-20 % de dégâts et de portée"},
{kind = "-", text = "+5 % de dispersion au jugé et en visée"},
},
},
warface_m98b_short_barrel = {
name = "Canon court",
short = "C. COURT",
slot = "barrel",
desc = {
{kind = "+", text = "Cadence et vitesse de visée accrues"},
{kind = "+", text = "+5 % de mobilité au jugé et en visée"},
{kind = "+", text = "Récupération de dispersion améliorée"},
{kind = "-", text = "Augmente le recul et réduit les dégâts"},
{kind = "-", text = "Portée réduite et +15 % de dispersion"},
},
},


eft_fg_rk5 = {
name = "Poignée avant Zenit RK-5",
short = "RK-5",
slot = "underbarrel",
desc = {
{kind = "+", text = "-25 % de recul vertical"},
{kind = "+", text = "-25 % de recul horizontal"},
{kind = "+", text = "-19 % de temps de visée"},
},
},
ins2_fg_gp25 = {
name = "Lance-grenades GP-25",
short = "GP-25",
slot = "underbarrel",
desc = GL_UNDERBARREL_DESC,
},
ins2_fg_grip = {
name = "Poignée verticale",
short = "POIGNÉE",
slot = "underbarrel",
desc = FOREGRIP_STD_DESC,
},
ins2_fg_m203 = {
name = "Lance-grenades M203",
short = "M203",
slot = "underbarrel",
desc = GL_UNDERBARREL_DESC,
},
ins2_fg_m320 = {
name = "Lance-grenades M320",
short = "M320",
slot = "underbarrel",
desc = GL_UNDERBARREL_DESC,
},
ins2_fg_m320_smoke = {
name = "Lance-grenades M320 fumigène",
short = "M320 FUM.",
slot = "underbarrel",
desc = GL_SMOKE_DESC,
},
ins2_gl_base = {
name = "Lance-grenades sous-canon",
short = "LG",
slot = "underbarrel",
desc = GL_UNDERBARREL_DESC,
},
inss_fg_ag36 = {
name = "Lance-grenades AG36",
short = "AG36",
slot = "underbarrel",
desc = GL_UNDERBARREL_DESC,
},
inss_fg_ag36_smoke = {
name = "Lance-grenades AG36 fumigène",
short = "AG36 FUM.",
slot = "underbarrel",
desc = GL_SMOKE_DESC,
},
inss_fg_grip = {
name = "Poignée verticale",
short = "POIGNÉE",
slot = "underbarrel",
desc = FOREGRIP_STD_DESC,
},
inss_m14_bipod = {
name = "Bipied MK14",
short = "BIPIED",
slot = "underbarrel",
desc = {
{kind = "=", text = "Bipied tactique monté sous le garde-main (cosmétique)"},
},
},
marnal_tom_m203 = {
name = "Lance-grenades M203",
short = "M203",
slot = "underbarrel",
desc = GL_UNDERBARREL_DESC,
},
remington_870_foregrip = {
name = "Poignée verticale",
short = "POIGNÉE",
slot = "underbarrel",
desc = {
{kind = "+", text = "-60 % de recul vertical"},
{kind = "+", text = "-25 % de recul horizontal"},
{kind = "-", text = "-12 % de précision au jugé"},
{kind = "-", text = "-5 % de précision en visée"},
{kind = "-", text = "Légère perte de vitesse de déplacement"},
},
},
tfa_ins2_wpn_akms_woodgrip = {
name = "Poignée avant bois",
short = "POIG. BOIS",
slot = "underbarrel",
desc = FOREGRIP_STD_DESC,
},
tfa_ins2_wpn_akms_woodgripblack = {
name = "Poignée avant noire",
short = "POIG. NOIR",
slot = "underbarrel",
desc = FOREGRIP_STD_DESC,
},
warface_cheytac_m200_railed = {
name = "Garde-main à rails Picatinny",
short = "RAILS",
slot = "underbarrel",
desc = {
{kind = "+", text = "Permet le montage d'accessoires laser"},
{kind = "+", text = "+5 % de mobilité (poids réduit)"},
{kind = "+", text = "-5 % de dispersion"},
},
},


ins2_eft_lastac2 = {
name = "Lampe tactique LAS/TAC 2",
short = "LAS/TAC",
slot = "tactical",
desc = {
{kind = "+", text = "Module d'éclairage tactique amélioré"},
},
},
ins2_laser_anpeq15_black = {
name = "Laser et lampe AN/PEQ-15 (Noir)",
short = "PEQ-15",
slot = "tactical",
desc = PEQ15_DESC,
},
ins2_laser_anpeq15_tan = {
name = "Laser et lampe AN/PEQ-15 (Sable)",
short = "PEQ-15",
slot = "tactical",
desc = PEQ15_DESC,
},
ins2_laser_flashlight_x400 = {
name = "Laser et lampe SureFire X400",
short = "X400",
slot = "tactical",
desc = {
{kind = "+", text = "Modules laser et lampe tactique combinés"},
{kind = "+", text = "Portée du pointeur laser étendue"},
{kind = "+", text = "-20 % de dispersion de base"},
{kind = "-", text = "+5 % de dispersion maximale"},
{kind = "-", text = "+5 % de temps de visée"},
},
},
ins2_ub_flashlight = {
name = "Lampe tactique",
short = "LAMPE",
slot = "tactical",
desc = {
{kind = "+", text = "Éclaire les zones sombres devant l'arme"},
},
},
ins2_ub_laser = {
name = "Pointeur laser",
short = "LASER",
slot = "tactical",
desc = {
{kind = "=", text = "Projette un faisceau laser d'aide à la visée"},
{kind = "+", text = "-20 % de dispersion de base"},
{kind = "-", text = "+10 % de dispersion maximale"},
},
},
ins2_ub_laser_railed_ots33 = {
name = "Rail tactique SureFire X400",
short = "X400",
slot = "tactical",
desc = PEQ15_DESC,
},


ins2_mag_drum_75rd = {
name = "Chargeur tambour 75 coups",
short = "TAMB. 75",
slot = "magazine",
desc = {
{kind = "+", text = "Porte la capacité du chargeur à 75 coups"},
},
},
ins2_mag_drum_81rd = {
name = "Chargeur tambour 81 coups",
short = "TAMB. 81",
slot = "magazine",
desc = {
{kind = "+", text = "Porte la capacité du chargeur à 81 coups"},
},
},
ins2_mag_ext_base = {
name = "Base chargeur grande capacité",
short = "BASE",
slot = "magazine",
desc = {},
},
ins2_mag_ext_carbine_30rd = {
name = "Chargeur étendu 30 coups",
short = "CHARG.+",
slot = "magazine",
desc = {
{kind = "+", text = "Porte la capacité du chargeur à 30 coups"},
},
},
ins2_mag_ext_pistol = {
name = "Chargeur étendu 15 coups",
short = "CHARG.+",
slot = "magazine",
desc = {
{kind = "+", text = "Porte la capacité du chargeur à 15 coups"},
},
},
ins2_mag_ext_rifle_30rd = {
name = "Chargeur étendu 30 coups",
short = "CHARG.+",
slot = "magazine",
desc = {
{kind = "+", text = "Porte la capacité du chargeur à 30 coups"},
},
},
ins2_mag_speedloader = {
name = "Chargeur rapide (Speedloader)",
short = "RAPIDE",
slot = "magazine",
desc = {
{kind = "+", text = "Recharge le barillet en une seule manœuvre"},
},
},
inss_asval_10_rnd = {
name = "Chargeur 10 coups",
short = "10 CPS",
slot = "magazine",
desc = {
{kind = "+", text = "Mobilité accrue"},
{kind = "-", text = "Capacité du chargeur réduite"},
},
},
inss_asval_40_rnd = {
name = "Chargeur 40 coups",
short = "40 CPS",
slot = "magazine",
desc = {
{kind = "+", text = "Capacité du chargeur augmentée"},
{kind = "-", text = "Mobilité réduite"},
},
},
inss_speedreload = {
name = "Rechargement rapide",
short = "RECH.+",
slot = "magazine",
desc = {
{kind = "+", text = "Débloque le rechargement tactique accéléré"},
},
},
pkm_extmag = {
name = "Bande de 150 cartouches",
short = "150 CPS",
slot = "magazine",
desc = {
{kind = "+", text = "Porte la capacité d'alimentation à 150 coups"},
},
},
ultimax100_drum = {
name = "Chargeur tambour 100 coups",
short = "TAMB. 100",
slot = "magazine",
desc = {
{kind = "+", text = "Porte la capacité du chargeur à 100 coups"},
},
},


am_gib = {
name = "Munitions perforantes lourdes",
short = "PERF.",
slot = "ammo",
desc = {
{kind = "+", text = "Impact létal à haute énergie"},
{kind = "+", text = "+10 % de dégâts"},
{kind = "-", text = "+20 % de recul"},
{kind = "-", text = "+10 % de dispersion"},
},
},
am_magnum = {
name = "Munitions Magnum",
short = "MAGNUM",
slot = "ammo",
desc = {
{kind = "+", text = "+10 % de dégâts"},
{kind = "-", text = "+15 % de recul"},
{kind = "-", text = "+10 % de dispersion"},
},
},
am_match = {
name = "Munitions Match",
short = "MATCH",
slot = "ammo",
desc = {
{kind = "+", text = "-20 % d'augmentation de dispersion"},
{kind = "+", text = "-10 % de recul"},
{kind = "-", text = "-20 % de récupération de dispersion"},
},
},
ammo_dragonbreath_shells = {
name = "Munitions incendiaires (Souffle du dragon)",
short = "INCEND.",
slot = "ammo",
desc = {
{kind = "+", text = "Enflamme les cibles et les objets"},
{kind = "+", text = "Désoriente les ennemis par le feu"},
{kind = "+", text = "+8 plombs par tir"},
{kind = "-", text = "+100 % de dispersion"},
{kind = "-", text = "-50 % de dégâts"},
},
},
ammo_flechette_shells = {
name = "Munitions fléchettes",
short = "FLÉCH.",
slot = "ammo",
desc = {
{kind = "=", text = "Projectiles fléchettes perforants"},
{kind = "+", text = "Améliore la précision et la pénétration"},
{kind = "+", text = "+8 projectiles par tir"},
{kind = "-", text = "-50 % de dégâts"},
},
},
military_grade_rounds = {
name = "Munitions incendiaires militaires",
short = "INCEND.",
slot = "ammo",
desc = {
{kind = "+", text = "Ajoute des dégâts incendiaires aux projectiles"},
},
},
sg_frag = {
name = "Cartouches explosives (FRAG-12)",
short = "FRAG",
slot = "ammo",
desc = {
{kind = "+", text = "Dégâts explosifs à l'impact"},
{kind = "+", text = "Dégâts ×2"},
{kind = "-", text = "Nombre de projectiles divisé par 2"},
},
},
sg_slug = {
name = "Cartouches à balle (Slug)",
short = "SLUG",
slot = "ammo",
desc = {
{kind = "+", text = "Dispersion fortement réduite"},
{kind = "+", text = "+100 m de portée efficace"},
{kind = "-", text = "-30 % de dégâts"},
{kind = "-", text = "Projectile unique"},
},
},
tfa_anti_tank_rocket = {
name = "Roquette antichar",
short = "ANTICHAR",
slot = "ammo",
desc = {
{kind = "+", text = "Explosion à charge creuse plus puissante"},
{kind = "-", text = "Rayon d'explosion réduit"},
},
},


grovez_ak12_stock_ak_evo = {
name = "Crosse AK-EVO",
short = "AK-EVO",
slot = "stock",
desc = {
{kind = "=", text = "Crosse télescopique ergonomique AK-EVO"},
},
},
ins2_stock_ots33 = {
name = "Crosse métallique rabattable",
short = "CROSSE",
slot = "stock",
desc = {
{kind = "+", text = "-20 % de recul"},
{kind = "+", text = "-20 % de dispersion en visée"},
{kind = "+", text = "-20 % de dispersion maximale"},
{kind = "-", text = "+10 % de temps de visée"},
{kind = "-", text = "+5 % de poids"},
},
},
inss_vss_kit = {
name = "Kit de conversion VSS Vintorez",
short = "KIT VSS",
slot = "stock",
desc = {
{kind = "+", text = "Convertit l'arme en configuration VSS Vintorez"},
{kind = "+", text = "-18 % de recul"},
{kind = "+", text = "-25 % de dispersion"},
{kind = "-", text = "-12 % de mobilité"},
{kind = "-", text = "-12 % de vitesse en visée"},
},
},
remington_870_nostock = {
name = "Sans crosse",
short = "S. CROSSE",
slot = "stock",
desc = {
{kind = "+", text = "+10 % de mobilité au jugé et en visée"},
{kind = "+", text = "Visée et rechargement accélérés"},
{kind = "-", text = "+25 % de recul"},
{kind = "-", text = "+25 % de dispersion au jugé et en visée"},
},
},


grovez_ak12_skin1 = {
name = "Finition bicolore sable",
short = "SABLE",
slot = "skin",
desc = {
{kind = "=", text = "Revêtement bicolore sable et noir"},
},
},
grovez_ak12_skin2 = {
name = "Finition tactique sombre",
short = "SOMBRE",
slot = "skin",
desc = {
{kind = "=", text = "Revêtement tactique noir personnalisé"},
},
},
ins2_cz805_black = {
name = "Finition noire mate",
short = "NOIR",
slot = "skin",
desc = {
{kind = "=", text = "Revêtement noir mat tactique"},
},
},
ins2_deagle_black = {
name = "Finition noire mate",
short = "NOIR",
slot = "skin",
desc = {
{kind = "=", text = "Revêtement noir mat tactique"},
},
},
ins2_deagle_gold = {
name = "Finition dorée gravée",
short = "OR",
slot = "skin",
desc = {
{kind = "=", text = "Finition métallique dorée avec gravures décoratives"},
},
},
ins2_deagle_olive = {
name = "Finition vert olive (OD)",
short = "OLIVE",
slot = "skin",
desc = {
{kind = "=", text = "Revêtement militaire vert olive"},
},
},
ins2_m9_inox = {
name = "Finition acier inoxydable",
short = "INOX",
slot = "skin",
desc = {
{kind = "=", text = "Finition métallique brossée inox"},
},
},
ins2_m9_stars = {
name = "Finition gravée de collection",
short = "GRAVÉ",
slot = "skin",
desc = {
{kind = "=", text = "Plaquettes bois et culasse gravée"},
},
},
ins2_pm_alt = {
name = "Finition alternative",
short = "ALT.",
slot = "skin",
desc = {
{kind = "=", text = "Habillage alternatif de carcasse et poignée"},
},
},
ins2_pm_honorary = {
name = "Finition d'honneur gravée",
short = "HONNEUR",
slot = "skin",
desc = {
{kind = "=", text = "Arme honorifique gravée pour mérite en service"},
},
},
ins2_pm_soviet = {
name = "Finition soviétique classique",
short = "CLASS.",
slot = "skin",
desc = {
{kind = "=", text = "Finition réglementaire d'époque à plaquettes bakélite"},
},
},
ins2_sks_partizan = {
name = "Camouflage Partizan",
short = "PARTIZAN",
slot = "skin",
desc = {
{kind = "=", text = "Camouflage de terrain Partizan"},
},
},
ins2_ump45_desert = {
name = "Camouflage désert",
short = "DÉSERT",
slot = "skin",
desc = {
{kind = "=", text = "Revêtement camouflage zones arides"},
},
},
ins2_ump45_pink_digital = {
name = "Camouflage numérique rose",
short = "NUM. ROSE",
slot = "skin",
desc = {
{kind = "=", text = "Camouflage numérique rose"},
{kind = "+", text = "Organes de visée nocturnes"},
},
},
tfa_ins2_skin_akms_guerilla = {
name = "Finition guérilla",
short = "GUÉRILLA",
slot = "skin",
desc = {
{kind = "=", text = "Finition patinée de terrain"},
},
},
tfa_ins2_skin_akms_tac = {
name = "Finition tactique polymère",
short = "POLYMÈRE",
slot = "skin",
desc = {
{kind = "=", text = "Garniture synthétique noire moderne"},
},
},
tfa_ins2_skin_akms_vintage = {
name = "Finition bois classique",
short = "BOIS",
slot = "skin",
desc = {
{kind = "=", text = "Finition traditionnelle bois et acier bleui"},
},
},
tfa_sv98_black = {
name = "Finition noire mate",
short = "NOIR",
slot = "skin",
desc = {
{kind = "=", text = "Crosse finition noire mate"},
},
},
warface_cheytac_m200_gorgona_skin = {
name = "Finition Gorgone",
short = "GORGONE",
slot = "skin",
desc = {
{kind = "=", text = "Revêtement spécial édition Gorgone"},
},
},
warface_cheytac_m200_tactical_black_skin = {
name = "Finition noire tactique",
short = "NOIR",
slot = "skin",
desc = {
{kind = "=", text = "Revêtement noir mat tactique"},
},
},
warface_m98b_flor_de_muerto_skin = {
name = "Finition Flor de Muerto",
short = "OR/BLEU",
slot = "skin",
desc = {
{kind = "=", text = "Finition décorative bleu nuit et or"},
},
},
warface_m98b_pinky_skin = {
name = "Finition rose personnalisée",
short = "ROSE",
slot = "skin",
desc = {
{kind = "=", text = "Revêtement rose personnalisé"},
},
},
warface_t5000_rage_skin = {
name = "Finition Rage sombre",
short = "RAGE",
slot = "skin",
desc = {
{kind = "=", text = "Revêtement noir mat édition Rage"},
},
},


base = {
name = "Accessoire de base",
short = "BASE",
slot = "other",
desc = {},
},
}

Weapons.TypeMap = {
["ar"] = "Fusil d'assaut",
["rifle"] = "Fusil d'assaut",
["assault rifle"] = "Fusil d'assaut",
["bullpup assault rifle"] = "Fusil d'assaut",
["energy assault rifle"] = "Fusil d'assaut",
["belgian 5.56x45mm automatic assault rifle"] = "Fusil d'assaut",
["long barrel ar15 for better looking and devastation"] = "Fusil d'assaut",
["the epic rifle as same as hk416"] = "Carabine",
["carbine"] = "Carabine",
["battle rifle"] = "Fusil de combat",
["why not go full auto with 7.62 nato?"] = "Fusil de combat",
["semi automatic rifle"] = "Fusil de précision semi-auto",
["semi-automatic rifle"] = "Fusil de précision semi-auto",
["automatic sniper rifle"] = "Fusil de précision semi-auto",
["designated marksman rifle"] = "Fusil de précision semi-auto",
["dmr"] = "Fusil de précision semi-auto",
["sniper rifle"] = "Fusil de précision",
["bolt-action rifle"] = "Fusil de précision",
["bolt-action sniper rifle"] = "Fusil de précision",
["bolt action rifle"] = "Fusil de précision",
["bolt action sniper rifle"] = "Fusil de précision",
["light machine gun"] = "Mitrailleuse légère",
["light-machine-gun"] = "Mitrailleuse légère",
["machine gun"] = "Mitrailleuse légère",
["squad machinegun"] = "Mitrailleuse légère",
["lmg"] = "Mitrailleuse légère",
["sub-machine gun"] = "Pistolet-mitrailleur",
["submachine gun"] = "Pistolet-mitrailleur",
["smg"] = "Pistolet-mitrailleur",
["pistol"] = "Pistolet",
["austrian 9x19mm parabellum semi automatic pistol"] = "Pistolet",
["machine pistol"] = "Pistolet automatique",
["revolver"] = "Revolver",
["double-action revolver"] = "Revolver",
["shotgun"] = "Fusil à pompe",
["pump-action shotgun"] = "Fusil à pompe",
["anti-tank rocket launcher"] = "Lance-roquettes antichar",
["rocket launcher"] = "Lance-roquettes antichar",
["launcher"] = "Lance-roquettes antichar",
["grenade launcher"] = "Lance-grenades",
["grenade"] = "Grenade",
["melee"] = "Corps à corps",
["bow"] = "Arc",
["weapon"] = "Arme",
["dual pistols"] = "Pistolets jumelés",
["dual revolvers"] = "Revolvers jumelés",
["dual sub-machine guns"] = "Pistolets-mitrailleurs jumelés",
["dual guns"] = "Armes jumelées",
["fusil d'assaut"] = "Fusil d'assaut",
["fusil de combat"] = "Fusil de combat",
["carabine"] = "Carabine",
["pistolet-mitrailleur"] = "Pistolet-mitrailleur",
["pistolet"] = "Pistolet",
["pistolet automatique"] = "Pistolet automatique",
["fusil de précision"] = "Fusil de précision",
["fusil de précision semi-auto"] = "Fusil de précision semi-auto",
["mitrailleuse légère"] = "Mitrailleuse légère",
["fusil à pompe"] = "Fusil à pompe",
["lance-roquettes antichar"] = "Lance-roquettes antichar",
["lance-roquettes"] = "Lance-roquettes",
["lance-grenades"] = "Lance-grenades",
}

local KIND_TYPE_LABELS = {
assault = "Fusil d'assaut",
lmg = "Mitrailleuse légère",
dmr = "Fusil de précision semi-auto",
sniper = "Fusil de précision",
pistol = "Pistolet",
smg = "Pistolet-mitrailleur",
shotgun = "Fusil à pompe",
launcher = "Lance-roquettes antichar",
grenade_launcher = "Lance-grenades",
}

local CLASS_TYPE_OVERRIDES = {
["423gl3"] = "Lance-grenades",
tfa_eft_svd = "Fusil de précision semi-auto",
tfa_ins2_mr96 = "Revolver",
tfa_ins2_ots_33_pernach = "Pistolet automatique",
tfa_ins2_sks = "Carabine",
tfa_ins2_thanez_cobra = "Revolver",
tfa_inss_g36k = "Carabine",
tfa_inss_mk14ebr = "Fusil de combat",
tfa_inss_wpn_m110sass = "Fusil de précision semi-auto",
tfa_inss_wpn_mk17 = "Fusil de combat",
}

Weapons.CategoryMap = {
["fr"] = "Armes françaises",
["ru"] = "Armes russes",
["de"] = "Armes allemandes",
["shop"] = "Armes boutique",
["unassigned"] = "Dotation générale",
["armes france"] = "Armes françaises",
["armes françaises"] = "Armes françaises",
["armes francaises"] = "Armes françaises",
["armes russes"] = "Armes russes",
["armes allemandes"] = "Armes allemandes",
["armes boutique"] = "Armes boutique",
["autres origines"] = "Dotation générale",
["dotation générale"] = "Dotation générale",
["tfa insurgency"] = "Dotation générale",
["tfa customs"] = "Dotation générale",
["danger armory"] = "Armes russes",
["tfa escape from tarkov"] = "Armes russes",
["tfa mw2019"] = "Dotation générale",
["tfa tom - armee francaise"] = "Armes françaises",
}

Weapons.AmmoMap = {
["ar2"] = "Munitions de fusil",
["pistol"] = "Munitions de pistolet",
["smg1"] = "Munitions de pistolet-mitrailleur",
["buckshot"] = "Calibre 12",
["357"] = ".357 Magnum",
["sniperpenetratedround"] = "Munitions de précision",
["rpg_round"] = "Roquette antichar",
["marnal_igla"] = "Missile antiaérien",
["smg1_grenade"] = "Grenade 40 mm",
["panzerfaust3 rocket"] = "Roquette antichar 110 mm",
["slam"] = "Roquette antichar",
["airboatgun"] = "Munitions Winchester",
["grenade"] = "Grenade",
["xbowbolt"] = "Carreau d'arbalète",
["tfbow_arrow"] = "Flèche",
["tfbow_bolt"] = "Carreau d'arbalète",
["12 gauge b1761 shells"] = "Calibre 12",
["7.62x39mm 7n23 ap"] = "7,62×39 mm",
[".338 lapua magnum api526"] = ".338 Lapua Magnum",
["5.56x45mm nato m995"] = "5,56×45 mm OTAN",
["7.62x54mmr 7n1 ap"] = "7,62×54 mm R",
[".357 magnum ap"] = ".357 Magnum",
["9x18mm makarov 7n30"] = "9×18 mm Makarov",
["5.45x39mm 7n22 ap"] = "5,45×39 mm",
[".408 cheytac ap"] = ".408 CheyTac",
["9x19mm parabellum m882"] = "9×19 mm Parabellum",
}

Weapons.FireModeMap = {
["auto"] = "Automatique",
["automatic"] = "Automatique",
["full-auto"] = "Automatique",
["full auto"] = "Automatique",
["automatique"] = "Automatique",
["semi"] = "Semi-automatique",
["semi-auto"] = "Semi-automatique",
["semi-automatic"] = "Semi-automatique",
["semi auto"] = "Semi-automatique",
["semi-automatique"] = "Semi-automatique",
["single"] = "Semi-automatique",
["single-action"] = "Simple action",
["single action"] = "Simple action",
["simple action"] = "Simple action",
["double-action"] = "Double action",
["double action"] = "Double action",
["revolver"] = "Double action",
["bolt"] = "Verrou",
["bolt-action"] = "Verrou",
["bolt action"] = "Verrou",
["verrou"] = "Verrou",
["pump"] = "Pompe",
["pump-action"] = "Pompe",
["pump action"] = "Pompe",
["pompe"] = "Pompe",
["safe"] = "Sécurité",
["safety"] = "Sécurité",
["holster"] = "Sécurité",
["sécurité"] = "Sécurité",
["securite"] = "Sécurité",
["one-shot"] = "Coup unique",
["one shot"] = "Coup unique",
["coup unique"] = "Coup unique",
["2burst"] = "Rafale 2 coups",
["3burst"] = "Rafale 3 coups",
["2-burst"] = "Rafale 2 coups",
["3-burst"] = "Rafale 3 coups",
["burst"] = "Rafale",
["rafale"] = "Rafale",
}

local CLASS_CALIBERS = {
["423gl3"] = "Grenade 40×46 mm",
tfa_akm_advnd = "7,62×39 mm",
tfa_custom_aug = "5,56×45 mm OTAN",
tfa_eft_svd = "7,62×54 mm R",
tfa_ins2_ak103 = "7,62×39 mm",
tfa_ins2_ak12 = "5,45×39 mm",
tfa_ins2_akalfa = "7,62×39 mm",
tfa_ins2_akz = "7,62×39 mm",
tfa_ins2_barrett_m98_bravo = ".338 Lapua Magnum",
tfa_ins2_cz805 = "5,56×45 mm OTAN",
tfa_ins2_ddm4v5 = "5,56×45 mm OTAN",
tfa_ins2_deagle = ".50 AE",
tfa_ins2_g28 = "7,62×51 mm OTAN",
tfa_ins2_g36a1 = "5,56×45 mm OTAN",
tfa_ins2_glock17 = "9×19 mm Parabellum",
tfa_ins2_hecateii = ".50 BMG (12,7×99 mm)",
tfa_ins2_hk416d = "5,56×45 mm OTAN",
tfa_ins2_hk_mg36 = "5,56×45 mm OTAN",
tfa_ins2_m9 = "9×19 mm Parabellum",
tfa_ins2_mk12 = "5,56×45 mm OTAN",
tfa_ins2_moe_akm = "7,62×39 mm",
tfa_ins2_mosin_nagant = "7,62×54 mm R",
tfa_ins2_mr96 = ".357 Magnum",
tfa_ins2_norinco_qbz97 = "5,56×45 mm OTAN",
tfa_ins2_ots_33_pernach = "9×18 mm Makarov",
tfa_ins2_p320 = "9×19 mm Parabellum",
tfa_ins2_panzerfaust3 = "Roquette antichar 110 mm",
tfa_ins2_pm = "9×18 mm Makarov",
tfa_ins2_remington_m870 = "Calibre 12",
tfa_ins2_rpg7_scoped = "Roquette antichar PG-7",
tfa_ins2_rpk_74m = "5,45×39 mm",
tfa_ins2_scarl = "5,56×45 mm OTAN",
tfa_ins2_sks = "7,62×39 mm",
tfa_ins2_sr25_eft = "7,62×51 mm OTAN",
tfa_ins2_sv98 = "7,62×54 mm R",
tfa_ins2_thanez_cobra = ".357 Magnum",
tfa_ins2_ultimax100 = "5,56×45 mm OTAN",
tfa_ins2_ump45 = "9×19 mm Parabellum",
tfa_ins2_volk = "7,62×39 mm",
tfa_ins2_warface_cheytac_m200 = ".408 CheyTac",
tfa_ins2_warface_orsis_t5000 = ".338 Lapua Magnum",
tfa_ins2_wpn_akms = "7,62×39 mm",
tfa_inss2_hk_mp5a5 = "9×19 mm Parabellum",
tfa_inss_asval = "9×39 mm subsonique",
tfa_inss_g36k = "5,56×45 mm OTAN",
tfa_inss_mk14ebr = "7,62×51 mm OTAN",
tfa_inss_wpn_m110sass = "7,62×51 mm OTAN",
tfa_inss_wpn_mk17 = "7,62×51 mm OTAN",
tfa_mw_pkm = "7,62×54 mm R",
tfa_tom_fn_maximi_mk1 = "7,62×51 mm OTAN",
tfa_tom_fn_minimi_mk1 = "5,56×45 mm OTAN",
tfa_tom_fn_minimi_mk3 = "5,56×45 mm OTAN",
tfa_tom_fn_scarh_pr = "7,62×51 mm OTAN",
tfa_tom_giat_famas_f1 = "5,56×45 mm OTAN",
tfa_tom_giat_famas_felin = "5,56×45 mm OTAN",
tfa_tom_giat_famas_inf = "5,56×45 mm OTAN",
tfa_tom_giat_famas_valorise = "5,56×45 mm OTAN",
tfa_tom_giat_frf2 = "7,62×51 mm OTAN",
tfa_tom_giat_pamas_g1 = "9×19 mm Parabellum",
tfa_tom_glock17_gen5 = "9×19 mm Parabellum",
tfa_tom_hk416_fc = "5,56×45 mm OTAN",
tfa_tom_hk416_fs = "5,56×45 mm OTAN",
tfa_tom_hk417_dmr = "7,62×51 mm OTAN",
tfa_tom_pgm_hecate_2 = ".50 BMG (12,7×99 mm)",
}

local NAME_OVERRIDES = {
tfa_akm_advnd = "AKM Modèle avancé",
tfa_custom_aug = "Steyr AUG",
tfa_ins2_ak103 = "AK-103",
tfa_ins2_hecateii = "PGM Hécate II",
tfa_ins2_hk_mg36 = "HK MG36",
tfa_ins2_mosin_nagant = "Mosin-Nagant",
tfa_ins2_mr96 = "Manurhin MR96",
tfa_ins2_norinco_qbz97 = "Norinco QBZ-97",
tfa_ins2_ots_33_pernach = "OTs-33 Pernach",
tfa_ins2_panzerfaust3 = "Panzerfaust 3",
tfa_ins2_rpk_74m = "RPK-74M",
tfa_ins2_warface_cheytac_m200 = "CheyTac M200",
tfa_tom_giat_famas_felin = "GIAT FAMAS Félin",
tfa_tom_giat_famas_valorise = "GIAT FAMAS Valorisé",
tfa_tom_hk417_dmr = "H&K HK-417 DMR",
tfa_tom_pgm_hecate_2 = "PGM Hécate II",
}

local MANUFACTURER_OVERRIDES = {
["423gl3"] = "Milkor",
tfa_akm_advnd = "Kalashnikov (Izhmash)",
tfa_custom_aug = "Steyr Arms",
tfa_eft_svd = "Kalashnikov Concern",
tfa_ins2_ak103 = "Kalashnikov (Izhmash)",
tfa_ins2_ak12 = "Kalashnikov Concern",
tfa_ins2_akalfa = "Kalashnikov / CAA",
tfa_ins2_akz = "Kalashnikov / Zenitco",
tfa_ins2_barrett_m98_bravo = "Barrett Firearms",
tfa_ins2_cz805 = "Česká zbrojovka",
tfa_ins2_ddm4v5 = "Daniel Defense",
tfa_ins2_deagle = "IMI (Israel Military Industries)",
tfa_ins2_g28 = "Heckler & Koch",
tfa_ins2_g36a1 = "Heckler & Koch",
tfa_ins2_glock17 = "Glock Ges.m.b.H.",
tfa_ins2_hecateii = "PGM Précision",
tfa_ins2_hk416d = "Heckler & Koch",
tfa_ins2_hk_mg36 = "Heckler & Koch",
tfa_ins2_m9 = "Beretta / GIAT",
tfa_ins2_mk12 = "NSWC Crane Division",
tfa_ins2_moe_akm = "Kalashnikov / Magpul",
tfa_ins2_mosin_nagant = "Usine d'armement de Toula",
tfa_ins2_mr96 = "Manurhin",
tfa_ins2_norinco_qbz97 = "Norinco",
tfa_ins2_ots_33_pernach = "Bureau d'études KBP",
tfa_ins2_p320 = "SIG Sauer",
tfa_ins2_panzerfaust3 = "Dynamit Nobel Defence",
tfa_ins2_pm = "Kalashnikov (Izhmash)",
tfa_ins2_remington_m870 = "Remington Arms",
tfa_ins2_rpg7_scoped = "Bazalt",
tfa_ins2_rpk_74m = "Kalashnikov (Izhmash)",
tfa_ins2_scarl = "FN Herstal",
tfa_ins2_sks = "Usine d'armement de Toula",
tfa_ins2_sr25_eft = "Knight's Armament Company",
tfa_ins2_sv98 = "Kalashnikov (Izhmash)",
tfa_ins2_thanez_cobra = "Colt",
tfa_ins2_ultimax100 = "ST Kinetics",
tfa_ins2_ump45 = "Heckler & Koch",
tfa_ins2_volk = "Arsenal tactique",
tfa_ins2_warface_cheytac_m200 = "CheyTac USA",
tfa_ins2_warface_orsis_t5000 = "ORSIS",
tfa_ins2_wpn_akms = "Kalashnikov (Izhmash)",
tfa_inss2_hk_mp5a5 = "Heckler & Koch",
tfa_inss_asval = "TsNIITochMash",
tfa_inss_g36k = "Heckler & Koch",
tfa_inss_mk14ebr = "NSWC Crane Division",
tfa_inss_wpn_m110sass = "Knight's Armament Company",
tfa_inss_wpn_mk17 = "FN Herstal",
tfa_mw_pkm = "Usine Degtiarev (ZID)",
tfa_tom_fn_maximi_mk1 = "FN Herstal",
tfa_tom_fn_minimi_mk1 = "FN Herstal",
tfa_tom_fn_minimi_mk3 = "FN Herstal",
tfa_tom_fn_scarh_pr = "FN Herstal",
tfa_tom_giat_famas_f1 = "GIAT Industries (MAS)",
tfa_tom_giat_famas_felin = "Nexter / GIAT",
tfa_tom_giat_famas_inf = "GIAT Industries (MAS)",
tfa_tom_giat_famas_valorise = "Nexter / GIAT",
tfa_tom_giat_frf2 = "GIAT Industries (MAS)",
tfa_tom_giat_pamas_g1 = "GIAT Industries (MAS)",
tfa_tom_glock17_gen5 = "Glock Ges.m.b.H.",
tfa_tom_hk416_fc = "Heckler & Koch",
tfa_tom_hk416_fs = "Heckler & Koch",
tfa_tom_hk417_dmr = "Heckler & Koch",
tfa_tom_pgm_hecate_2 = "PGM Précision",
}

local DESCRIPTION_OVERRIDES = {
tfa_ins2_ddm4v5 = "",
tfa_inss_g36k = "",
tfa_inss_mk14ebr = "",
}

Weapons.PurposeOverrides = {
["423gl3"] = "Lance-grenades rotatif à 6 coups de 40 mm pour l'appui d'infanterie.",
tfa_akm_advnd = "Fusil d'assaut russe modernisé chambré en 7,62×39 mm.",
tfa_custom_aug = "Fusil d'assaut autrichien bullpup à optique intégrée en 5,56×45 mm OTAN.",
tfa_eft_svd = "Fusil de tireur d'élite semi-automatique russe à crosse pliante en 7,62×54 mm R.",
tfa_ins2_ak103 = "Fusil d'assaut russe moderne chambré en 7,62×39 mm.",
tfa_ins2_ak12 = "Fusil d'assaut russe de nouvelle génération en 5,45×39 mm.",
tfa_ins2_akalfa = "Fusil d'assaut dérivé de la plateforme AK à ergonomie modernisée.",
tfa_ins2_akz = "Fusil d'assaut AKM équipé d'un ensemble tactique Zenitco.",
tfa_ins2_barrett_m98_bravo = "Fusil de précision à verrou longue portée en .338 Lapua Magnum.",
tfa_ins2_cz805 = "Fusil d'assaut modulaire tchèque chambré en 5,56×45 mm OTAN.",
tfa_ins2_ddm4v5 = "Carabine tactique AR-15 à canon long conçue pour le combat moderne.",
tfa_ins2_deagle = "Pistolet semi-automatique de gros calibre à forte puissance d'arrêt.",
tfa_ins2_g28 = "Fusil de précision semi-automatique allemand en 7,62×51 mm OTAN pour engagements longue distance.",
tfa_ins2_g36a1 = "Fusil d'assaut réglementaire allemand à carcasse polymère en 5,56×45 mm OTAN.",
tfa_ins2_glock17 = "Pistolet de service semi-automatique autrichien en 9×19 mm Parabellum.",
tfa_ins2_gun_base = "Base technique pour armes TFA.",
tfa_ins2_hecateii = "Fusil de précision lourd antimatériel français à verrou en calibre 12,7×99 mm.",
tfa_ins2_hk416d = "Fusil d'assaut allemand à piston court chambré en 5,56×45 mm OTAN.",
tfa_ins2_hk_mg36 = "Mitrailleuse légère allemande d'appui dérivée du G36 en 5,56×45 mm OTAN.",
tfa_ins2_m9 = "Pistolet de service semi-automatique en 9×19 mm Parabellum.",
tfa_ins2_mk12 = "Fusil de tireur d'élite spécialisé en 5,56×45 mm OTAN.",
tfa_ins2_moe_akm = "Fusil d'assaut AKM doté de garnitures tactiques Magpul MOE.",
tfa_ins2_mosin_nagant = "Fusil à verrou soviétique éprouvé chambré en 7,62×54 mm R.",
tfa_ins2_mr96 = "Revolver de précision français double action en calibre .357 Magnum.",
tfa_ins2_norinco_qbz97 = "Fusil d'assaut bullpup chambré en 5,56×45 mm OTAN.",
tfa_ins2_ots_33_pernach = "Pistolet automatique russe de défense rapprochée en 9×18 mm Makarov.",
tfa_ins2_p320 = "Pistolet de service modulaire à percuteur lancé en 9×19 mm Parabellum.",
tfa_ins2_panzerfaust3 = "Lance-roquettes antichar portable allemand à charge creuse de 110 mm.",
tfa_ins2_pm = "Pistolet semi-automatique réglementaire russe en 9×18 mm Makarov.",
tfa_ins2_remington_m870 = "Fusil à pompe tactique calibre 12 conçu pour le combat rapproché.",
tfa_ins2_rpg7_scoped = "Lance-roquettes antichar portable russe équipé d'une optique PGO-7.",
tfa_ins2_rpk_74m = "Fusil-mitrailleur léger russe modernisé chambré en 5,45×39 mm.",
tfa_ins2_scarl = "Fusil d'assaut modulaire belge conçu pour les opérations spéciales.",
tfa_ins2_sks = "Carabine semi-automatique soviétique robuste en 7,62×39 mm.",
tfa_ins2_sr25_eft = "Fusil de précision semi-automatique en 7,62×51 mm OTAN.",
tfa_ins2_sv98 = "Fusil de précision à verrou russe chambré en 7,62×54 mm R.",
tfa_ins2_thanez_cobra = "Revolver double action en calibre .357 Magnum à forte puissance d'arrêt.",
tfa_ins2_ultimax100 = "Mitrailleuse légère à recul constant chambrée en 5,56×45 mm OTAN.",
tfa_ins2_ump45 = "Pistolet-mitrailleur compact allemand en 9×19 mm pour le combat urbain.",
tfa_ins2_volk = "Fusil d'assaut tactique modernisé dérivé de la plateforme AK.",
tfa_ins2_warface_cheytac_m200 = "Fusil de précision lourd à verrou très longue portée en .408 CheyTac.",
tfa_ins2_warface_orsis_t5000 = "Fusil de précision russe haute exactitude à verrou en .338 Lapua Magnum.",
tfa_ins2_wpn_akms = "Fusil d'assaut russe classique chambré en 7,62×39 mm.",
tfa_inss2_hk_mp5a5 = "Pistolet-mitrailleur allemand de référence en 9×19 mm Parabellum.",
tfa_inss_asval = "Fusil d'assaut russe à silencieux intégré chambré en 9×39 mm subsonique.",
tfa_inss_g36k = "Carabine d'assaut allemande compacte adaptée aux engagements à moyenne portée.",
tfa_inss_mk14ebr = "Fusil de combat et de précision en 7,62×51 mm OTAN pour les opérations spéciales.",
tfa_inss_wpn_m110sass = "Système d'arme semi-automatique de tireur d'élite en 7,62×51 mm OTAN.",
tfa_inss_wpn_mk17 = "Fusil de combat modulaire en 7,62×51 mm OTAN.",
tfa_mw_pkm = "Mitrailleuse polyvalente alimentée par bande en 7,62×54 mm R.",
tfa_tom_fn_maximi_mk1 = "Mitrailleuse d'appui de dotation française chambrée en 7,62×51 mm OTAN.",
tfa_tom_fn_minimi_mk1 = "Mitrailleuse légère d'infanterie en 5,56×45 mm OTAN.",
tfa_tom_fn_minimi_mk3 = "Mitrailleuse légère modernisée à ergonomie améliorée en 5,56×45 mm OTAN.",
tfa_tom_fn_scarh_pr = "Fusil de précision semi-automatique réglementaire de l'Armée de terre en 7,62×51 mm OTAN.",
tfa_tom_giat_famas_f1 = "Fusil d'assaut bullpup emblématique de l'armée française en 5,56×45 mm OTAN.",
tfa_tom_giat_famas_felin = "Version modernisée du FAMAS intégrée au système d'équipement FÉLIN.",
tfa_tom_giat_famas_inf = "Fusil d'assaut FAMAS configuré pour le combat d'infanterie avec rail supérieur.",
tfa_tom_giat_famas_valorise = "Version valorisée du FAMAS dotée de rails Picatinny et d'un garde-main raccourci.",
tfa_tom_giat_frf2 = "Fusil de précision à verrou réglementaire français en 7,62×51 mm OTAN.",
tfa_tom_giat_pamas_g1 = "Pistolet semi-automatique de dotation française en 9×19 mm Parabellum.",
tfa_tom_glock17_gen5 = "Pistolet semi-automatique nouvelle génération adopté par les armées françaises.",
tfa_tom_hk416_fc = "Version courte du fusil d'assaut réglementaire français HK416 F en 5,56×45 mm OTAN.",
tfa_tom_hk416_fs = "Version standard du fusil d'assaut réglementaire français HK416 F en 5,56×45 mm OTAN.",
tfa_tom_hk417_dmr = "Fusil de précision semi-automatique de dotation en 7,62×51 mm OTAN.",
tfa_tom_pgm_hecate_2 = "Fusil de précision lourd antimatériel français en calibre 12,7×99 mm (.50 BMG).",
}

local CANTED_OPTIC_IDS = {
ag36_si_canted_rmr = true,
ddm4_si_canted_rmr = true,
}

local POINT_SHOOTING_IDS = {
tfa_tactical_point_shooting = true,
}

local HEADER_KEYWORDS = {
{slot = "optic", patterns = {"optiq", "optic", "sight", "scope", "visee", "visée", "lunett"}},
{slot = "muzzle", patterns = {"bouch", "muzzle", "silenc", "supp", "frein"}},
{slot = "underbarrel", patterns = {"sous", "underbarrel", "poign", "grip", "bipod", "bipied", "garde", "grenad"}},
{slot = "barrel", patterns = {"canon", "barrel"}},
{slot = "tactical", patterns = {"tact", "laser", "lamp", "light", "flash", "rail"}},
{slot = "magazine", patterns = {"charg", "mag", "drum", "tambour", "bande", "belt"}},
{slot = "ammo", patterns = {"munit", "ammo", "shell", "round", "cartouch", "roquet"}},
{slot = "stock", patterns = {"cross", "stock"}},
{slot = "skin", patterns = {"finit", "skin", "camo", "peint", "finish"}},
}

local function trimText(text)
if not isstring(text) then return "" end

return string.match(text, "^%s*(.-)%s*$") or ""
end

local function resolvePhrase(text)
if not isstring(text) or text == "" then return "" end

if string.sub(text, 1, 1) == "#" then
local key = string.sub(text, 2)
local mapped = LANGUAGE_PHRASES[key]

if mapped then return mapped end

if CLIENT and language and isfunction(language.GetPhrase) then
local phrase = language.GetPhrase(key)

if isstring(phrase) and phrase ~= "" and phrase ~= key then return phrase end
end
end

return text
end

local function inferSlotFromID(attID)
if not isstring(attID) or attID == "" then return "other" end

local id = string.lower(attID)

if string.find(id, "_si_", 1, true) or string.sub(id, 1, 3) == "si_" or string.find(id, "scope", 1, true)
or string.find(id, "sight", 1, true) or string.find(id, "optic", 1, true)
or string.find(id, "point_shooting", 1, true) then
return "optic"
end

if string.find(id, "supp", 1, true) or string.find(id, "sil_", 1, true) or string.find(id, "salvo", 1, true)
or string.find(id, "comp", 1, true) or string.find(id, "osprey", 1, true)
or string.find(id, "aac", 1, true) then
return "muzzle"
end

if string.find(id, "barrel", 1, true) or string.find(id, "_br_", 1, true) then return "barrel" end

if string.find(id, "_fg_", 1, true) or string.find(id, "grip", 1, true) or string.find(id, "bipod", 1, true)
or string.find(id, "m203", 1, true) or string.find(id, "m320", 1, true) or string.find(id, "gp25", 1, true)
or string.find(id, "ag36", 1, true) or string.find(id, "railed", 1, true) then
return "underbarrel"
end

if string.find(id, "laser", 1, true) or string.find(id, "flash", 1, true) or string.find(id, "light", 1, true)
or string.find(id, "anpeq", 1, true) or string.find(id, "lastac", 1, true) then
return "tactical"
end

if string.find(id, "_mag_", 1, true) or string.find(id, "drum", 1, true) or string.find(id, "extmag", 1, true)
or string.find(id, "_rnd", 1, true) or string.find(id, "speedreload", 1, true) then
return "magazine"
end

if string.sub(id, 1, 3) == "am_" or string.sub(id, 1, 3) == "sg_" or string.find(id, "ammo", 1, true)
or string.find(id, "rounds", 1, true) or string.find(id, "rocket", 1, true) then
return "ammo"
end

if string.find(id, "stock", 1, true) or string.find(id, "_kit", 1, true) then return "stock" end

if string.find(id, "skin", 1, true) or string.find(id, "camo", 1, true) or string.find(id, "black", 1, true)
or string.find(id, "gold", 1, true) or string.find(id, "olive", 1, true)
or string.find(id, "desert", 1, true) or string.find(id, "pink", 1, true) then
return "skin"
end

return "other"
end

local function inferSlotFromHeader(headerText)
if not isstring(headerText) or headerText == "" then return nil end

local lower = string.lower(headerText)

for i = 1, #HEADER_KEYWORDS do
local rule = HEADER_KEYWORDS[i]

for j = 1, #rule.patterns do
if string.find(lower, rule.patterns[j], 1, true) then return rule.slot end
end
end

return nil
end

local function copyDescList(list)
local out = {}

if not istable(list) then return out end

for i = 1, #list do
local item = list[i]

if istable(item) and isstring(item.text) and item.text ~= "" then
out[#out + 1] = {kind = item.kind or "=", text = item.text}
end
end

return out
end

local function classifyTFAColor(colorVal)
if not istable(colorVal) or not isnumber(colorVal.r) then return "=" end

if (colorVal.g or 0) > (colorVal.r or 0) + 40 then return "+" end

if (colorVal.r or 0) > (colorVal.g or 0) + 40 then return "-" end

return "="
end

local function parseRawTFADesc(rawDesc)
local out = {}

if not istable(rawDesc) then return out end

local activeKind = "="

for i = 1, #rawDesc do
local entry = rawDesc[i]

if istable(entry) then
activeKind = classifyTFAColor(entry)
elseif isstring(entry) then
local resolved = trimText(resolvePhrase(entry))

if resolved ~= "" then
out[#out + 1] = {kind = activeKind, text = resolved}
end
end
end

return out
end

local function buildShortFallback(name)
local clean = trimText(name)

if clean == "" then return "ACC." end

if #clean <= 8 then return string.upper(clean) end

return string.upper(string.sub(clean, 1, 7)) .. "."
end

function Weapons.GetAttachmentInfo(attID, rawAtt)
local id = isstring(attID) and attID or ""
local known = Weapons.Attachments[id]

if known then
local meta = Weapons.SlotMeta[known.slot] or Weapons.SlotMeta.other

return {
id = id,
name = known.name,
short = known.short,
slot = known.slot,
slotLabel = meta.label,
desc = copyDescList(known.desc),
icon = meta.icon,
}
end

local source = istable(rawAtt) and rawAtt or (TFA and TFA.Attachments and TFA.Attachments.Atts
and TFA.Attachments.Atts[id])
local rawName = istable(source) and source.Name or id
local displayName = trimText(resolvePhrase(rawName))

if displayName == "" then displayName = id end

local shortName = istable(source) and isstring(source.ShortName) and trimText(source.ShortName) or ""

if shortName == "" then shortName = buildShortFallback(displayName) end

local slot = inferSlotFromID(id)

if slot == "other" then
slot = inferSlotFromHeader(displayName) or "other"
end

local meta = Weapons.SlotMeta[slot] or Weapons.SlotMeta.other

return {
id = id,
name = displayName,
short = shortName,
slot = slot,
slotLabel = meta.label,
desc = istable(source) and parseRawTFADesc(source.Description) or {},
icon = meta.icon,
}
end

local function collectGroupAttachmentIDs(group)
local ids = {}

if not istable(group) then return ids end

if istable(group.atts) then
for _, id in pairs(group.atts) do
if isstring(id) and id ~= "" then
ids[#ids + 1] = id
end
end
end

if #ids == 0 and istable(group.options) then
for i = 1, #group.options do
local opt = group.options[i]

if istable(opt) and isstring(opt.id) and opt.id ~= "" then
ids[#ids + 1] = opt.id
end
end
end

return ids
end

local function pickDominantSlot(ids)
local slotCounts = {}
local allCanted = #ids > 0
local allPointShooting = #ids > 0

for i = 1, #ids do
local id = ids[i]
local known = Weapons.Attachments[id]
local slot = known and known.slot or inferSlotFromID(id)
slotCounts[slot] = (slotCounts[slot] or 0) + 1

if not CANTED_OPTIC_IDS[id] then allCanted = false end

if not POINT_SHOOTING_IDS[id] then allPointShooting = false end
end

if (slotCounts.muzzle or 0) > 0 and (slotCounts.barrel or 0) > 0 then
return "muzzle", false, false
end

local bestSlot = nil
local bestCount = 0
local bestOrder = 999

for slot, count in pairs(slotCounts) do
local meta = Weapons.SlotMeta[slot] or Weapons.SlotMeta.other
local isBetter = (bestSlot == "other" and slot ~= "other")
or (slot ~= "other" and (count > bestCount or (count == bestCount and meta.order < bestOrder)))
or (bestSlot == nil)

if isBetter then
bestSlot = slot
bestCount = count
bestOrder = meta.order
end
end

return bestSlot, allCanted, allPointShooting
end

local function formatSlotOccurrenceLabel(slot, count, meta, allCanted, allPointShooting)
if allCanted then
return count <= 1 and "Optique secondaire" or ("Optique secondaire " .. count)
end

if allPointShooting then
return count <= 1 and "Visée tactique" or ("Visée tactique " .. count)
end

if count <= 1 then return meta.label end

if slot == "optic" then
return count == 2 and "Optique secondaire" or ("Optique " .. count)
end

if slot == "tactical" then
return "Rail latéral " .. count
end

return meta.label .. " " .. count
end

function Weapons.ResolveSlotInfo(group, usedCounts)
local ids = collectGroupAttachmentIDs(group)
local slot, allCanted, allPointShooting = pickDominantSlot(ids)

if not slot or slot == "other" then
local headerSlot = istable(group) and (inferSlotFromHeader(group.header)
or inferSlotFromHeader(group.name))
slot = headerSlot or slot or "other"
end

local meta = Weapons.SlotMeta[slot] or Weapons.SlotMeta.other
local counts = istable(usedCounts) and usedCounts or {}
local countKey = slot

if allCanted then
countKey = "optic_canted"
elseif allPointShooting then
countKey = "optic_tactical"
end

local occurrence = (counts[countKey] or 0) + 1
counts[countKey] = occurrence

local label = formatSlotOccurrenceLabel(slot, occurrence, meta, allCanted, allPointShooting)

return {
slot = slot,
label = label,
shortLabel = meta.shortLabel,
icon = meta.icon,
order = meta.order,
occurrence = occurrence,
}
end

local function resolveWeaponClassAndDef(wepOrClass)
if isstring(wepOrClass) then
local stored = weapons and isfunction(weapons.GetStored) and weapons.GetStored(wepOrClass) or nil

return wepOrClass, nil, stored
end

if not wepOrClass then return "", nil, nil end

if isfunction(isentity) and isentity(wepOrClass) and isfunction(IsValid) and not IsValid(wepOrClass) then
return "", nil, nil
end

local cls = ""

if isfunction(wepOrClass.GetClass) then
cls = wepOrClass:GetClass() or ""
elseif isstring(wepOrClass.ClassName) then
cls = wepOrClass.ClassName
end

local stored = cls ~= "" and weapons and isfunction(weapons.GetStored) and weapons.GetStored(cls) or nil

return cls, wepOrClass, stored
end

local function resolveRawAmmoName(wep, stored)
if wep and isfunction(wep.GetPrimaryAmmoType) and game and isfunction(game.GetAmmoName) then
local ammoID = wep:GetPrimaryAmmoType()

if isnumber(ammoID) and ammoID >= 0 then
local ammoName = game.GetAmmoName(ammoID)

if isstring(ammoName) and ammoName ~= "" then return ammoName end
end
end

local primary = wep and istable(wep.Primary) and wep.Primary
or (stored and istable(stored.Primary) and stored.Primary)

if primary and isstring(primary.Ammo) and primary.Ammo ~= "" then
return primary.Ammo
end

return ""
end

function Weapons.CaliberLabel(wepOrClass)
local cls, wep, stored = resolveWeaponClassAndDef(wepOrClass)

if cls ~= "" and CLASS_CALIBERS[cls] then return CLASS_CALIBERS[cls] end

local ammoName = resolveRawAmmoName(wep, stored)

if ammoName == "" then return "Calibre standard" end

local lowerAmmo = string.lower(ammoName)
local ammoStrings = (wep and istable(wep.AmmoTypeStrings) and wep.AmmoTypeStrings)
or (stored and istable(stored.AmmoTypeStrings) and stored.AmmoTypeStrings)
local customStr = ammoStrings and (ammoStrings[ammoName] or ammoStrings[lowerAmmo])

if isstring(customStr) and customStr ~= "" then
local mappedCustom = Weapons.AmmoMap[string.lower(customStr)]

if mappedCustom then return mappedCustom end
end

if Weapons.AmmoMap[lowerAmmo] then return Weapons.AmmoMap[lowerAmmo] end

local ammoPhrase = LANGUAGE_PHRASES[ammoName .. "_ammo"] or LANGUAGE_PHRASES[lowerAmmo .. "_ammo"]

if ammoPhrase then return ammoPhrase end

return "Calibre standard"
end

local function normalizeRawType(rawType)
if not isstring(rawType) or rawType == "" then return "" end

local clean = trimText(resolvePhrase(rawType))
local lower = string.lower(clean)
local yankyType = string.match(lower, "^type:%s*(.-)%s*%-%s*caliber:")

if yankyType and yankyType ~= "" then return trimText(yankyType) end

return lower
end

local function resolveTypeLabel(cls, wep, stored)
if cls ~= "" and CLASS_TYPE_OVERRIDES[cls] then return CLASS_TYPE_OVERRIDES[cls] end

local rawType = (wep and (wep.Type_Displayed or wep.Type))
or (stored and (stored.Type_Displayed or stored.Type))

if isstring(rawType) and rawType ~= "" then
local normalized = normalizeRawType(rawType)

if Weapons.TypeMap[normalized] then return Weapons.TypeMap[normalized] end
end

local registry = MARNAL_WEAPONS and MARNAL_WEAPONS.Registry
local record = cls ~= "" and istable(registry) and registry[cls]

if record and isstring(record.kind) and KIND_TYPE_LABELS[record.kind] then
return KIND_TYPE_LABELS[record.kind]
end

if wep and isfunction(wep.GetType) then
local detected = normalizeRawType(wep:GetType())

if Weapons.TypeMap[detected] then return Weapons.TypeMap[detected] end
end

return "Arme"
end

local function resolveOriginLabel(cls, wep, stored)
local registry = MARNAL_WEAPONS and MARNAL_WEAPONS.Registry
local config = MARNAL_WEAPONS and MARNAL_WEAPONS.Config
local record = cls ~= "" and istable(registry) and registry[cls]

if record then
local nation = (istable(config) and istable(config.Assignments) and config.Assignments[cls])
or record.nation

if isstring(nation) and Weapons.CategoryMap[string.lower(nation)] then
return Weapons.CategoryMap[string.lower(nation)]
end
end

local rawCat = (wep and isstring(wep.Category) and wep.Category)
or (stored and isstring(stored.Category) and stored.Category) or ""
local lowerCat = string.lower(trimText(rawCat))

if lowerCat ~= "" and Weapons.CategoryMap[lowerCat] then
return Weapons.CategoryMap[lowerCat]
end

return "Dotation générale"
end

local function resolveWeaponName(cls, wep, stored)
if cls ~= "" and NAME_OVERRIDES[cls] then return NAME_OVERRIDES[cls] end

local raw = nil

if wep and isfunction(wep.GetPrintName) then
raw = wep:GetPrintName()
elseif wep and isstring(wep.PrintName) then
raw = wep.PrintName
elseif stored and isstring(stored.PrintName) then
raw = stored.PrintName
end

local clean = trimText(resolvePhrase(raw))

if clean ~= "" then return clean end

return cls ~= "" and cls or "Arme"
end

local function resolveManufacturer(cls, wep, stored)
if cls ~= "" and MANUFACTURER_OVERRIDES[cls] then return MANUFACTURER_OVERRIDES[cls] end

local raw = (wep and isstring(wep.Manufacturer) and wep.Manufacturer)
or (stored and isstring(stored.Manufacturer) and stored.Manufacturer) or ""

return trimText(raw)
end

local function resolvePurpose(cls, wep, stored)
if cls ~= "" and Weapons.PurposeOverrides[cls] then return Weapons.PurposeOverrides[cls] end

local raw = (wep and isstring(wep.Purpose) and wep.Purpose)
or (stored and isstring(stored.Purpose) and stored.Purpose) or ""

return trimText(resolvePhrase(raw))
end

function Weapons.GetWeaponMeta(wepOrClass)
local cls, wep, stored = resolveWeaponClassAndDef(wepOrClass)

return {
class = cls,
name = resolveWeaponName(cls, wep, stored),
typeLabel = resolveTypeLabel(cls, wep, stored),
originLabel = resolveOriginLabel(cls, wep, stored),
manufacturer = resolveManufacturer(cls, wep, stored),
caliber = Weapons.CaliberLabel(wepOrClass),
purpose = resolvePurpose(cls, wep, stored),
}
end

function Weapons.TranslateFireMode(rawName)
if not isstring(rawName) or rawName == "" then return "" end

local clean = trimText(resolvePhrase(rawName))
local lower = string.lower(clean)

if Weapons.FireModeMap[lower] then return Weapons.FireModeMap[lower] end

local burstCount = string.match(lower, "^(%d+)%s*%-?%s*round%s+burst$")
or string.match(lower, "^(%d+)%s*%-?%s*burst$")
or string.match(lower, "^burst%s*%-?%s*(%d+)$")
or string.match(lower, "^rafale%s+(%d+)%s+coups?$")

if burstCount then return "Rafale " .. burstCount .. " coups" end

if string.find(lower, "safe", 1, true) or string.find(lower, "holster", 1, true) then
return "Sécurité"
end

if string.find(lower, "bolt", 1, true) then return "Verrou" end

if string.find(lower, "pump", 1, true) then return "Pompe" end

if string.find(lower, "burst", 1, true) then return "Rafale" end

if string.find(lower, "semi", 1, true) then return "Semi-automatique" end

if string.find(lower, "auto", 1, true) then return "Automatique" end

return clean
end

local function buildTFADescTable(descList, colors)
local out = {}

if not istable(descList) then return out end

local lastKind = nil

for i = 1, #descList do
local item = descList[i]

if istable(item) and isstring(item.text) and item.text ~= "" then
local kind = item.kind or "="

if CLIENT and istable(colors) and colors[kind] and kind ~= lastKind then
out[#out + 1] = colors[kind]
lastKind = kind
end

out[#out + 1] = item.text
end
end

return out
end

local function applyLanguagePhrases()
if not CLIENT or not language or not isfunction(language.Add) then return end

for key, value in pairs(LANGUAGE_PHRASES) do
language.Add(key, value)
end
end

local function patchTFAAttachments()
if not TFA or not istable(TFA.Attachments) or not istable(TFA.Attachments.Atts) then return end

local colors = TFA.AttachmentColors or TFA.Attachments.Colors

for attID, rawAtt in pairs(TFA.Attachments.Atts) do
local entry = Weapons.Attachments[attID]

if entry and istable(rawAtt) then
if not rawAtt._paradoxOrigName and isstring(rawAtt.Name) then
rawAtt._paradoxOrigName = rawAtt.Name
end

rawAtt.Name = entry.name
rawAtt.ShortName = entry.short
rawAtt.Description = buildTFADescTable(entry.desc, colors)
end
end
end

local function noopNotifyJam()
end

local function silenceServerNotifyJam(tbl)
if not SERVER or not istable(tbl) then return end

if tbl.NotifyJam ~= noopNotifyJam then
tbl.NotifyJam = noopNotifyJam
end
end

local function patchStoredWeapon(cls, stored)
if not istable(stored) then return end

local isManaged = stored.IsTFAWeapon or Weapons.PurposeOverrides[cls] ~= nil
or stored.Base == "tfa_gun_base" or stored.Base == "tfa_ins2_gun_base"

if not isManaged then return end

silenceServerNotifyJam(stored)

local meta = Weapons.GetWeaponMeta(cls)
stored.Type_Displayed = meta.typeLabel

if Weapons.PurposeOverrides[cls] then
stored.Purpose = Weapons.PurposeOverrides[cls]
end

if DESCRIPTION_OVERRIDES[cls] ~= nil then
stored.Description = DESCRIPTION_OVERRIDES[cls]
end

if MANUFACTURER_OVERRIDES[cls] then
stored.Manufacturer = MANUFACTURER_OVERRIDES[cls]
end

if isstring(stored.FireModeName) and stored.FireModeName ~= "" then
stored.FireModeName = Weapons.TranslateFireMode(stored.FireModeName)
end

if istable(stored.AmmoTypeStrings) then
for ammoKey, rawLabel in pairs(stored.AmmoTypeStrings) do
if isstring(rawLabel) then
stored.AmmoTypeStrings[ammoKey] = Weapons.AmmoMap[string.lower(rawLabel)] or meta.caliber
end
end
end
end

local function patchStoredWeapons()
if not weapons or not isfunction(weapons.GetStored) then return end

local seen = {}

if isfunction(weapons.GetList) then
for _, swep in ipairs(weapons.GetList()) do
local cls = istable(swep) and swep.ClassName

if isstring(cls) and cls ~= "" and not seen[cls] then
seen[cls] = true
patchStoredWeapon(cls, weapons.GetStored(cls))
end
end
end

for cls in pairs(Weapons.PurposeOverrides) do
if not seen[cls] then
seen[cls] = true
patchStoredWeapon(cls, weapons.GetStored(cls))
end
end
end

local function isUnlocalizedArmoryName(attID, currentName, origTfaName)
if not isstring(currentName) or currentName == "" or currentName == attID then return true end

if string.sub(currentName, 1, 1) == "#" then return true end

if isstring(origTfaName) and currentName == origTfaName then return true end

return RAW_ATT_NAMES[attID] == currentName
end

local function patchArmoryAttachments()
local armory = ParadoxMRP.Armory

if not istable(armory) or not istable(armory.Attachments) then return end

local tfaAtts = TFA and istable(TFA.Attachments) and TFA.Attachments.Atts

for attID, rule in pairs(armory.Attachments) do
local entry = Weapons.Attachments[attID]

if entry and istable(rule) then
local rawAtt = istable(tfaAtts) and tfaAtts[attID]
local origName = istable(rawAtt) and rawAtt._paradoxOrigName or nil

if isUnlocalizedArmoryName(attID, rule.name, origName) then
rule.name = entry.name
end
end
end
end

local function patchServerJamNotifications()
if not SERVER then return end

if weapons and isfunction(weapons.GetStored) then
silenceServerNotifyJam(weapons.GetStored("tfa_gun_base"))
silenceServerNotifyJam(weapons.GetStored("tfa_ins2_gun_base"))
end

if ents and isfunction(ents.Iterator) then
for _, ent in ents.Iterator() do
if IsValid and IsValid(ent) and ent.IsTFAWeapon then
local tbl = isfunction(ent.GetTable) and ent:GetTable() or ent
silenceServerNotifyJam(tbl)
end
end
end
end

function Weapons.ApplyTFALocalization()
applyLanguagePhrases()
patchTFAAttachments()
patchStoredWeapons()
patchServerJamNotifications()
patchArmoryAttachments()
end

if hook and isfunction(hook.Add) then
hook.Add("TFAAttachmentsInitialized", "ParadoxMRP:WeaponsTFALoc", Weapons.ApplyTFALocalization)
hook.Add("TFAAttachmentsLoaded", "ParadoxMRP:WeaponsTFALoc", Weapons.ApplyTFALocalization)
hook.Add("InitPostEntity", "ParadoxMRP:WeaponsTFALoc", Weapons.ApplyTFALocalization)
hook.Add("PostGamemodeLoaded", "ParadoxMRP:WeaponsTFALoc", Weapons.ApplyTFALocalization)

if SERVER then
hook.Add("WeaponEquip", "ParadoxMRP:SilenceServerTFAJam", function(wep)
if not IsValid or not IsValid(wep) or not wep.IsTFAWeapon then return end

local tbl = isfunction(wep.GetTable) and wep:GetTable() or wep
silenceServerNotifyJam(tbl)
end)
end
end

if CLIENT and cvars and isfunction(cvars.AddChangeCallback) then
cvars.AddChangeCallback("gmod_language", function()
applyLanguagePhrases()

if timer and isfunction(timer.Simple) then
timer.Simple(0, applyLanguagePhrases)
end
end, "ParadoxMRP:TFALanguageFR")
end

Weapons.ApplyTFALocalization()

