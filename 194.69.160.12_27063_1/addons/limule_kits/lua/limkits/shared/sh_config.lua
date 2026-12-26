-- oink.industries
-- lua source: addons/limule_kits/lua/limkits/shared/sh_config.lua
LimKits = LimKits or {}
LimKits.Config = LimKits.Config or {}

-- Activer la restriction d'équipement par niveau (basé sur le niveau du joueur)
LimKits.Config.EnableLevelRestriction = true

-- Coût par défaut d'une arme non tarifée + distance² max d'une armurerie.
LimKits.Config.DefaultKitCost = 50
LimKits.Config.ArmoryMaxDistSq = 22500 -- 150²

-- Definitions des slots
LimKits.Config.Slots = {
    { id = "primary", name = "Principale", icon = "icon16/gun.png" },
    { id = "secondary", name = "Secondaire", icon = "icon16/pistol.png" },
    { id = "equip1", name = "Équipement 1", icon = "icon16/briefcase.png" },
    { id = "equip2", name = "Équipement 2", icon = "icon16/briefcase.png" }
}

-- Base de donnees des armes (Catégorie, Skins, Niveau requis, etc.)
-- Si une arme n'est pas ici, elle sera considérée comme "Equipment" par defaut ou ignorée selon la logique.
LimKits.Config.WeaponDatabase = LimKits.Config.WeaponDatabase or {}

-- Permet d'enregistrer une arme et ses caractéristiques (poids, coût, infos UI)
function LimKits.RegisterWeapon(class, data)
    if not class or not data then return end

    LimKits.Config.WeaponDatabase = LimKits.Config.WeaponDatabase or {}
    LimKits.Config.WeaponDatabase[class] = {
        category = data.category or "equipment",
        name = data.name or class,
        description = data.description or data.desc or "",
        weight = data.weight or 0,
        cost = data.cost or 0}

    -- Le poids est stocké dans WeaponDatabase ; LimKits.Speed le lit directement.
end

-- =====================================================================
-- CATALOGUE ARC9 - La Bataille des Haies (remplace l'ancien pack TFA)
-- =====================================================================

-- US - Armes Principales
LimKits.RegisterWeapon("arc9_doi_garand", { name = "M1 Garand", desc = "Fusil semi-automatique americain standard. Puissant et precis.", category = "primary", weight = 35, cost = 80 })
LimKits.RegisterWeapon("arc9_doi_garand_scoped", { name = "M1 Garand Lunette", desc = "Version tireur d'elite du M1 Garand.", category = "primary", weight = 35, cost = 100 })
LimKits.RegisterWeapon("arc9_doi_garand_gl", { name = "M1 Garand (Grenade)", desc = "M1 Garand equipe d'un lance-grenades.", category = "primary", weight = 40, cost = 130 })
LimKits.RegisterWeapon("arc9_doi_m1a1", { name = "M1 Carbine", desc = "Carabine legere americaine. Maniable et rapide.", category = "primary", weight = 25, cost = 60 })
LimKits.RegisterWeapon("arc9_doi_m1a1para", { name = "M1A1 Carbine", desc = "Carabine pliante pour parachutistes americains.", category = "primary", weight = 25, cost = 60 })
LimKits.RegisterWeapon("arc9_doi_springfield", { name = "Springfield M1903", desc = "Fusil a verrou americain.", category = "primary", weight = 35, cost = 0 })
LimKits.RegisterWeapon("arc9_doi_springfield_scoped", { name = "Springfield Lunette", desc = "Version tireur d'elite du Springfield M1903.", category = "primary", weight = 35, cost = 100 })
LimKits.RegisterWeapon("arc9_doi_springfield_gl", { name = "Springfield (Grenade)", desc = "Springfield M1903 equipe d'un lance-grenades.", category = "primary", weight = 40, cost = 130 })
LimKits.RegisterWeapon("arc9_doi_thompson", { name = "Thompson M1A1", desc = "Pistolet mitrailleur americain emblematique.", category = "primary", weight = 25, cost = 90 })
LimKits.RegisterWeapon("arc9_doi_tommy", { name = "Thompson M1928", desc = "Version anterieure de la Thompson.", category = "primary", weight = 25, cost = 90 })
LimKits.RegisterWeapon("arc9_doi_tommy_maxed", { name = "Thompson M1928 (Tambour 50)", desc = "Thompson equipee d'un chargeur tambour de 50 coups.", category = "primary", weight = 30, cost = 100 })
LimKits.RegisterWeapon("arc9_doi_m3", { name = "M3 Grease Gun", desc = "Pistolet mitrailleur compact, surnomme la pompe a graisse.", category = "primary", weight = 25, cost = 70 })
LimKits.RegisterWeapon("arc9_doi_bar", { name = "M1918 BAR", desc = "Fusil de combat automatique americain pour les incursions.", category = "primary", weight = 40, cost = 150 })
LimKits.RegisterWeapon("arc9_doi_ithaca", { name = "Ithaca 37", desc = "Fusil a pompe americain redoutable au corps a corps.", category = "primary", weight = 35, cost = 80 })
LimKits.RegisterWeapon("arc9_doi_m1919", { name = "M1919 Browning", desc = "Mitrailleuse lourde americaine.", category = "primary", weight = 45, cost = 200 })
LimKits.RegisterWeapon("arc9_waw_m1919", { name = "Browning M1919 A4", desc = "Mitrailleuse lourde americaine sur trepied.", category = "primary", weight = 45, cost = 200 })

-- US - Armes Secondaires
LimKits.RegisterWeapon("arc9_doi_m1911", { name = "Colt M1911", desc = "Le pistolet de service standard americain. Calibre .45 ACP.", category = "secondary", weight = 10, cost = 30 })
LimKits.RegisterWeapon("arc9_doi_browninghp", { name = "Browning Hi-Power", desc = "Pistolet semi-automatique a grande capacite.", category = "secondary", weight = 10, cost = 30 })
LimKits.RegisterWeapon("arc9_doi_sw1917", { name = "S&W M1917", desc = "Revolver de service americain en .45 ACP.", category = "secondary", weight = 10, cost = 30 })

-- US - Equipements / Anti-char
LimKits.RegisterWeapon("arc9_doi_mk2", { name = "Grenade Mk 2", desc = "Grenade a fragmentation americaine.", category = "equipment", weight = 0, cost = 40 })
LimKits.RegisterWeapon("arc9_doi_m18", { name = "Fumigene M18", desc = "Grenade fumigene.", category = "equipment", weight = 0, cost = 20 })
LimKits.RegisterWeapon("arc9_doi_bazooka", { name = "M1 Bazooka", desc = "Lance-roquettes anti-char americain.", category = "equipment", weight = 50, cost = 120 })
LimKits.RegisterWeapon("arc9_waw_bazooka", { name = "M9A1 Bazooka", desc = "Version amelioree du lance-roquettes americain.", category = "equipment", weight = 50, cost = 120 })
LimKits.RegisterWeapon("arc9_doi_bazooka_gred", { name = "M1 Bazooka (Vehicules)", desc = "Bazooka compatible degats vehicules (Gredwitch).", category = "equipment", weight = 50, cost = 120 })
LimKits.RegisterWeapon("arc9_waw_bazooka_gred", { name = "M9A1 Bazooka (Vehicules)", desc = "M9A1 Bazooka compatible degats vehicules (Gredwitch).", category = "equipment", weight = 50, cost = 120 })

-- Wehrmacht - Armes Principales
LimKits.RegisterWeapon("arc9_doi_k98", { name = "Kar98k", desc = "Fusil a verrou standard de la Wehrmacht. Excellente precision.", category = "primary", weight = 35, cost = 80 })
LimKits.RegisterWeapon("arc9_doi_k98_scoped", { name = "Kar98k Lunette", desc = "Version precision du Kar98k pour tireurs d'elite.", category = "primary", weight = 35, cost = 100 })
LimKits.RegisterWeapon("arc9_doi_k98_gl", { name = "Kar98k (Grenade)", desc = "Kar98k equipe d'un lance-grenades a fusil.", category = "primary", weight = 40, cost = 130 })
LimKits.RegisterWeapon("arc9_doi_g43", { name = "Gewehr 43", desc = "Fusil semi-automatique allemand. Inspire du SVT-40 sovietique.", category = "primary", weight = 35, cost = 90 })
LimKits.RegisterWeapon("arc9_doi_g41", { name = "Gewehr 41", desc = "Premier fusil semi-automatique allemand.", category = "primary", weight = 35, cost = 90 })
LimKits.RegisterWeapon("arc9_doi_stg44", { name = "StG 44", desc = "Sturmgewehr 44. Le premier veritable fusil d'assaut moderne.", category = "primary", weight = 40, cost = 120 })
LimKits.RegisterWeapon("arc9_doi_mkb42w", { name = "MKb-42(W)", desc = "Carabine d'assaut experimentale de la Wehrmacht.", category = "primary", weight = 40, cost = 120 })
LimKits.RegisterWeapon("arc9_doi_fg42", { name = "FG42", desc = "Fusil de parachutiste allemand a tir selectif.", category = "primary", weight = 40, cost = 150 })
LimKits.RegisterWeapon("arc9_doi_mp40", { name = "MP40", desc = "Pistolet mitrailleur allemand emblematique.", category = "primary", weight = 25, cost = 80 })
LimKits.RegisterWeapon("arc9_doi_mp34", { name = "MP-34", desc = "Pistolet mitrailleur allemand de grande qualite.", category = "primary", weight = 25, cost = 70 })
LimKits.RegisterWeapon("arc9_doi_mg42", { name = "MG42", desc = "Mitrailleuse lourde allemande, pilier de l'infanterie allemande.", category = "primary", weight = 45, cost = 200 })
LimKits.RegisterWeapon("arc9_doi_mg34", { name = "MG34", desc = "Mitrailleuse polyvalente allemande.", category = "primary", weight = 45, cost = 180 })

-- Wehrmacht - Armes Secondaires
LimKits.RegisterWeapon("arc9_doi_luger", { name = "Luger P08", desc = "Pistolet semi-automatique allemand legendaire.", category = "secondary", weight = 10, cost = 30 })
LimKits.RegisterWeapon("arc9_doi_p38", { name = "Walther P38", desc = "Pistolet de service robuste et fiable de la Wehrmacht.", category = "secondary", weight = 10, cost = 30 })
LimKits.RegisterWeapon("arc9_doi_ppk", { name = "Walther PPK", desc = "Pistolet compact d'officier allemand.", category = "secondary", weight = 10, cost = 30 })
LimKits.RegisterWeapon("arc9_doi_ppk_upgreaded", { name = "Walther PPK (Ameliore)", desc = "Version amelioree du Walther PPK.", category = "secondary", weight = 10, cost = 40 })
LimKits.RegisterWeapon("arc9_doi_c96", { name = "Mauser C96", desc = "Pistolet semi-automatique allemand a chargeur interne.", category = "secondary", weight = 10, cost = 30 })
LimKits.RegisterWeapon("arc9_doi_c96_carbine", { name = "Mauser M712", desc = "Version a tir automatique du C96.", category = "secondary", weight = 10, cost = 60 })

-- Wehrmacht - Equipements / Anti-char
LimKits.RegisterWeapon("arc9_doi_stielhandgranate", { name = "Stielhandgranate", desc = "Grenade a manche allemande.", category = "equipment", weight = 0, cost = 40 })
LimKits.RegisterWeapon("arc9_doi_spliterringgranate", { name = "Splitterring Granate", desc = "Grenade a fragmentation allemande a anneau.", category = "equipment", weight = 0, cost = 40 })
LimKits.RegisterWeapon("arc9_doi_nebelhandgranate", { name = "Nebelhandgranate", desc = "Grenade fumigene allemande.", category = "equipment", weight = 0, cost = 20 })
LimKits.RegisterWeapon("arc9_doi_panzerschreck", { name = "Panzerschreck", desc = "Arme anti-char allemande reutilisable.", category = "equipment", weight = 50, cost = 100 })
LimKits.RegisterWeapon("arc9_doi_panzerfaust", { name = "Panzerfaust", desc = "Arme anti-char allemande a usage unique.", category = "equipment", weight = 50, cost = 80 })
LimKits.RegisterWeapon("arc9_doi_panzerschreck_gred", { name = "Panzerschreck (Vehicules)", desc = "Panzerschreck compatible degats vehicules (Gredwitch).", category = "equipment", weight = 50, cost = 100 })
LimKits.RegisterWeapon("arc9_doi_panzerfaust_gred", { name = "Panzerfaust (Vehicules)", desc = "Panzerfaust compatible degats vehicules (Gredwitch).", category = "equipment", weight = 50, cost = 80 })

-- Lance-flammes : versions TFA CoD WW2 (les portages ARC9 de l'item 3752341579
-- sont retires, voir tfa_at_call_of_duty_ww2_compressed_3401426465/lua/autorun/
-- lbdh_lance_flammes.lua). Leur contenu (modeles, sons, particules) reste livre
-- par cet item de la collection.
LimKits.RegisterWeapon("tfa_codww2_flamethrower", { name = "M2 Flamethrower", desc = "Lance-flammes americain, devastateur a courte portee (environ 12 m).", category = "primary", weight = 50, cost = 0 })
LimKits.RegisterWeapon("tfa_codww2_flammenwerfer35", { name = "Flammenwerfer 35", desc = "Lance-flammes allemand d'assaut, devastateur a courte portee (environ 12 m).", category = "primary", weight = 50, cost = 0 })

-- Équipements Communs / RP / Autres
LimKits.RegisterWeapon("weapon_ciga", { name = "Cigarette", desc = "Permet de fumer pour se détendre.", category = "equipment", weight = 0, cost = 0 })
LimKits.RegisterWeapon("weapon_mechanic_wrench", { name = "Clé du mécanicien", desc = "Permet de réparer les véhicules terrestres.", category = "equipment", weight = 0, cost = 50 })
LimKits.RegisterWeapon("nightstick", { name = "Matraque", desc = "Arme de poing non létale pour le maintien de l'ordre.", category = "equipment", weight = 0, cost = 0 })
LimKits.RegisterWeapon("weapon_cuff_police", { name = "Menottes", desc = "Permet de ligoter et d'arrêter des suspects.", category = "equipment", weight = 0, cost = 0 })
LimKits.RegisterWeapon("weapon_rpw_binoculars_vintage", { name = "Jumelles d'époque", desc = "Jumelles de reconnaissance militaire.", category = "equipment", weight = 0, cost = 0 })
LimKits.RegisterWeapon("fas2_ifak", { name = "Trousse de secours individuelle", desc = "Permet de soigner rapidement les blessures légères.", category = "equipment", weight = 0, cost = 0 })
LimKits.RegisterWeapon("gred_emp_binoculars", { name = "Jumelles d'Artillerie", desc = "Jumelles de ciblage pour l'artillerie.", category = "equipment", weight = 0, cost = 0 })
LimKits.RegisterWeapon("gred_emp_tool", { name = "Outil d'emplacement", desc = "Permet de poser et construire des emplacements d'artillerie et de tir.", category = "equipment", weight = 15, cost = 50 })
-- La pelle accompagne obligatoirement gred_emp_tool : l'outil ne fait que POSER le
-- chantier, c'est la pelle qui le fait monter a 100 % (voir WeaponWhiteList dans
-- custom_emplacementtool/lua/autorun/gred_emplacement_tool_config.lua).
LimKits.RegisterWeapon("tfa_codww2_shovel", { name = "Pelle", desc = "Outil de creusement. Frappez le chantier pose avec l'outil d'emplacement pour le construire.", category = "equipment", weight = 5, cost = 0 })
-- Echelle coulissante des pionniers (Workshop 3411066267 + lbdh_echelles_ww2 : modele WW2 par camp).
LimKits.RegisterWeapon("weapon_ladder_yl", { name = "Échelle", desc = "Échelle coulissante : clic pour la poser, E maintenu pour la reprendre.", category = "equipment", weight = 0, cost = 0 })
-- Pistolets de signalisation (lbdh_pistolet_signal) : arme de base des sous-officiers
-- et officiers, ajoutee par sh_serverconfig.lua (bloc "Pistolets de signalisation").
LimKits.RegisterWeapon("lbdh_leuchtpistole", { name = "Leuchtpistole 34", desc = "Pistolet de signalisation : fusée rouge, verte ou blanche (clic droit pour changer).", category = "equipment", weight = 0, cost = 0 })
LimKits.RegisterWeapon("lbdh_pistolet_m8", { name = "Pistolet de signalisation M8", desc = "Pistolet de signalisation : fusée rouge, verte ou blanche (clic droit pour changer).", category = "equipment", weight = 0, cost = 0 })
LimKits.RegisterWeapon("weapon-s-mine", { name = "Mine S (Bouncing Betty)", desc = "Mine antipersonnel allemande redoutable.", category = "equipment", weight = 5, cost = 50 })
LimKits.RegisterWeapon("weapon-m2a1-mine", { name = "Mine M2A1", desc = "Mine antipersonnel américaine bondissante.", category = "equipment", weight = 5, cost = 50 })

-- Utilities / Admin/Base
LimKits.RegisterWeapon("weapon_physgun", { name = "Physgun", desc = "Pistolet physique d'administration.", category = "equipment", weight = 0, cost = 0 })
LimKits.RegisterWeapon("gmod_tool", { name = "Tool Gun", desc = "Outil de construction.", category = "equipment", weight = 0, cost = 0 })
LimKits.RegisterWeapon("weapon_physcannon", { name = "Gravity Gun", desc = "Pistolet à gravité.", category = "equipment", weight = 0, cost = 0 })

LimKits.Config.JobBaseWeapons = {
    ["Specialite ALL - Funker"] = {"weapon_rpw_binoculars_vintage", "wep_radio_usa_ww2", "weapon_ciga"},
    ["Specialite ALL - MG"] = {"weapon_ciga"},
    ["Specialite ALL - Sturmtrupp"] = {"arc9_doi_stielhandgranate", "arc9_doi_m18", "weapon_ciga"},
    ["Specialite ALL - Sturmtruppe"] = {"arc9_doi_stielhandgranate", "arc9_doi_m18", "weapon_ciga"},
    ["Specialite US - Assault"] = {"arc9_doi_mk2", "arc9_doi_m18", "weapon_ciga"},
    ["Specialite US - Grenadier"] = {"arc9_doi_mk2", "arc9_doi_m18", "weapon_ciga"},
    ["Specialite US - Machine Gunner"] = {"weapon_ciga"},
    ["Specialite US - Radioman"] = {"weapon_rpw_binoculars_vintage", "wep_radio_usa_ww2", "weapon_ciga"},
    ["✠ Anwärter (Recrue)"] = {"weapon_ciga"},
    ["✠ Artillerie"] = {"gred_emp_binoculars", "weapon_ciga", "wep_radio_usa_ww2", "gred_emp_tool", "tfa_codww2_shovel"},
    ["✠ Artillerie · Niveau 15"] = {"gred_emp_binoculars", "weapon_ciga", "wep_radio_usa_ww2", "gred_emp_tool", "tfa_codww2_shovel"},
    ["✠ Artillerie · Niveau 45"] = {"gred_emp_binoculars", "weapon_ciga", "wep_radio_usa_ww2", "gred_emp_tool", "tfa_codww2_shovel"},
    ["✠ Artillerie · Niveau 75"] = {"gred_emp_binoculars", "weapon_ciga", "wep_radio_usa_ww2", "gred_emp_tool", "tfa_codww2_shovel"},
    ["✠ Beobachter"] = {"weapon_rpw_binoculars_vintage", "wep_radio_usa_ww2", "gred_emp_binoculars", "weapon_ciga"},
    ["✠ Doktor"] = {"fas2_ifak", "weapon_ciga"},
    ["✠ Flakartillerist"] = {"gred_emp_binoculars", "weapon_ciga", "wep_radio_usa_ww2", "gred_emp_tool", "tfa_codww2_shovel"},
    ["✠ Flammenwerfer"] = {"weapon_ciga"},
    ["✠ Formateur"] = {"weapon_rpw_binoculars_vintage", "wep_radio_usa_ww2", "arc9_doi_m18", "gred_emp_binoculars", "weapon_ciga"},
    ["✠ General"] = {"weapon_rpw_binoculars_vintage", "wep_radio_usa_ww2", "arc9_doi_m18", "gred_emp_binoculars", "weapon_ciga"},
    ["✠ General · Feldgendarmerie"] = {"nightstick", "weapon_cuff_police", "weapon_ciga"},
    ["✠ General · Luftwaffe"] = {"wep_radio_usa_ww2", "weapon_ciga"},
    ["✠ General · Panzer"] = {"weapon_mechanic_wrench", "wep_radio_usa_ww2", "weapon_rpw_binoculars_vintage", "weapon_ciga"},
    ["✠ Krankenpfleger"] = {"fas2_ifak", "weapon_ciga"},
    ["✠ Krankenträger"] = {"fas2_ifak", "weapon_ciga"},
    ["✠ Mannschaft · Luftwaffe"] = {"weapon_ciga"},
    ["✠ Mannschaft · Panzer"] = {"weapon_mechanic_wrench", "wep_radio_usa_ww2", "weapon_rpw_binoculars_vintage", "weapon_ciga"},
    ["✠ Mannschaft"] = {"weapon_ciga"},
    ["✠ Mannschaft · Feldgendarmerie"] = {"nightstick", "weapon_cuff_police", "weapon_ciga"},
    ["✠ Offizier"] = {"weapon_rpw_binoculars_vintage", "wep_radio_usa_ww2", "arc9_doi_m18", "gred_emp_binoculars", "weapon_ciga"},
    ["✠ Offizier · Feldgendarmerie"] = {"nightstick", "weapon_cuff_police", "weapon_ciga"},
    ["✠ Offizier · Luftwaffe"] = {"wep_radio_usa_ww2", "weapon_ciga"},
    ["✠ Offizier · Panzer"] = {"weapon_mechanic_wrench", "wep_radio_usa_ww2", "weapon_rpw_binoculars_vintage", "weapon_ciga"},
    ["✠ Panzer Jäger"] = {"weapon_ciga"},
    ["✠ Pak-Richtschütze"] = {"gred_emp_tool", "tfa_codww2_shovel", "weapon_ciga"},
    ["✠ Pionnier"] = {"weapon-s-mine", "arc9_doi_m18", "weapon_ciga", "gred_emp_tool", "tfa_codww2_shovel", "weapon_ladder_yl"},
    ["✠ Pionnier · Niveau 15"] = {"weapon-s-mine", "weapon-tel35-mine", "weapon_ciga", "gred_emp_tool", "tfa_codww2_shovel", "weapon_ladder_yl"},
    ["✠ Pionnier · Niveau 45"] = {"weapon-s-mine", "weapon-tel35-mine", "weapon_ciga", "gred_emp_tool", "tfa_codww2_shovel", "weapon_ladder_yl"},
    ["✠ Pionnier · Niveau 75"] = {"weapon-s-mine", "weapon-tel35-mine", "weapon_ciga", "gred_emp_tool", "tfa_codww2_shovel", "weapon_ladder_yl"},
    ["✠ Scharfschütze"] = {"weapon_rpw_binoculars_vintage", "weapon_ciga"},
    ["✠ Unteroffizier mit Portepee"] = {"arc9_doi_m18", "weapon_ciga"},
    ["✠ Unteroffizier mit Portepee · Feldgendarmerie"] = {"nightstick", "weapon_cuff_police", "weapon_ciga"},
    ["✠ Unteroffizier mit Portepee · Luftwaffe"] = {"weapon_ciga"},
    ["✠ Unteroffizier mit Portepee · Panzer"] = {"weapon_mechanic_wrench", "wep_radio_usa_ww2", "weapon_rpw_binoculars_vintage", "weapon_ciga"},
    ["✠ Unteroffizier ohne Portepee"] = {"arc9_doi_m18", "weapon_ciga"},
    ["✠ Unteroffizier ohne Portepee · Feldgendarmerie"] = {"nightstick", "weapon_cuff_police", "weapon_ciga"},
    ["✠ Unteroffizier ohne Portepee · Luftwaffe"] = {"weapon_ciga"},
    ["✠ Unteroffizier ohne Portepee · Panzer"] = {"weapon_mechanic_wrench", "wep_radio_usa_ww2", "weapon_rpw_binoculars_vintage", "weapon_ciga"},
    ["✪ Anti-Air"] = {"gred_emp_binoculars", "weapon_ciga", "wep_radio_usa_ww2", "gred_emp_tool", "tfa_codww2_shovel"},
    ["✪ Anti-Tank"] = {"weapon_ciga"},
    ["✪ AT Gunner"] = {"gred_emp_tool", "tfa_codww2_shovel", "weapon_ciga"},
    ["✪ Artillery"] = {"gred_emp_binoculars", "weapon_ciga", "wep_radio_usa_ww2", "gred_emp_tool", "tfa_codww2_shovel"},
    ["✪ Artillery · Niveau 15"] = {"gred_emp_binoculars", "weapon_ciga", "wep_radio_usa_ww2", "gred_emp_tool", "tfa_codww2_shovel"},
    ["✪ Artillery · Niveau 45"] = {"gred_emp_binoculars", "weapon_ciga", "wep_radio_usa_ww2", "gred_emp_tool", "tfa_codww2_shovel"},
    ["✪ Artillery · Niveau 75"] = {"gred_emp_binoculars", "weapon_ciga", "wep_radio_usa_ww2", "gred_emp_tool", "tfa_codww2_shovel"},
    ["✪ Commissioned Officer"] = {"arc9_doi_m18", "wep_radio_usa_ww2", "gred_emp_binoculars", "weapon_ciga"},
    ["✪ Commissioned Officer · Armored"] = {"weapon_mechanic_wrench", "wep_radio_usa_ww2", "weapon_rpw_binoculars_vintage", "weapon_ciga"},
    ["✪ Commissioned Officer · Military Police"] = {"nightstick", "weapon_cuff_police", "wep_radio_usa_ww2", "weapon_ciga"},
    ["✪ Commissioned Officer · USAAF"] = {"wep_radio_usa_ww2", "weapon_ciga"},
    ["✪ Doctor"] = {"fas2_ifak", "weapon_ciga"},
    ["✪ Engineer"] = {"weapon-m2a1-mine", "weapon-m1a1-mine", "wep_radio_usa_ww2", "gred_emp_binoculars", "weapon_ciga", "gred_emp_tool", "tfa_codww2_shovel", "weapon_ladder_yl"},
    ["✪ Engineer · Niveau 15"] = {"weapon-m2a1-mine", "weapon-m1a1-mine", "arc9_doi_m18", "wep_radio_usa_ww2", "gred_emp_binoculars", "weapon_ciga", "gred_emp_tool", "tfa_codww2_shovel", "weapon_ladder_yl"},
    ["✪ Engineer · Niveau 45"] = {"weapon-m2a1-mine", "weapon-m1a1-mine", "arc9_doi_m18", "wep_radio_usa_ww2", "gred_emp_binoculars", "weapon_ciga", "gred_emp_tool", "tfa_codww2_shovel", "weapon_ladder_yl"},
    ["✪ Engineer · Niveau 75"] = {"weapon-m2a1-mine", "weapon-m1a1-mine", "arc9_doi_m18", "wep_radio_usa_ww2", "gred_emp_binoculars", "weapon_ciga", "gred_emp_tool", "tfa_codww2_shovel", "weapon_ladder_yl"},
    ["✪ Enlisted Man"] = {"weapon_ciga"},
    ["✪ Enlisted Man · Armored"] = {"weapon_mechanic_wrench", "wep_radio_usa_ww2", "weapon_rpw_binoculars_vintage", "weapon_ciga"},
    ["✪ Enlisted Man · Military Police"] = {"nightstick", "weapon_cuff_police", "wep_radio_usa_ww2", "weapon_ciga"},
    ["✪ Enlisted Man · USAAF"] = {"weapon_ciga"},
    ["✪ Field Medic"] = {"fas2_ifak", "weapon_ciga"},
    ["✪ Flamethrower"] = {"weapon_ciga"},
    ["✪ Formateur"] = {"arc9_doi_m18", "wep_radio_usa_ww2", "gred_emp_binoculars", "weapon_ciga"},
    ["✪ General Officer · Armored"] = {"weapon_mechanic_wrench", "wep_radio_usa_ww2", "weapon_rpw_binoculars_vintage", "weapon_ciga"},
    ["✪ General Officer · Military Police"] = {"nightstick", "weapon_cuff_police", "wep_radio_usa_ww2", "weapon_ciga"},
    ["✪ General Officer · USAAF"] = {"wep_radio_usa_ww2", "weapon_ciga"},
    ["✪ General officer"] = {"arc9_doi_m18", "wep_radio_usa_ww2", "gred_emp_binoculars", "weapon_ciga"},
    ["✪ Junior NCO"] = {"arc9_doi_m18", "weapon_ciga"},
    ["✪ Junior NCO · Armored"] = {"weapon_mechanic_wrench", "wep_radio_usa_ww2", "weapon_rpw_binoculars_vintage", "weapon_ciga"},
    ["✪ Junior NCO · Military Police"] = {"nightstick", "weapon_cuff_police", "wep_radio_usa_ww2", "weapon_ciga"},
    ["✪ Junior NCO · USAAF"] = {"weapon_ciga"},
    ["✪ Litter Bearer"] = {"fas2_ifak", "weapon_ciga"},
    ["✪ Marksman"] = {"weapon_rpw_binoculars_vintage", "weapon_ciga"},
    ["✪ Observer"] = {"weapon_rpw_binoculars_vintage", "wep_radio_usa_ww2", "gred_emp_binoculars", "weapon_ciga"},
    ["✪ Recruit"] = {"weapon_ciga"},
    ["✪ Senior NCO"] = {"arc9_doi_m18", "weapon_ciga"},
    ["✪ Senior NCO · Armored"] = {"weapon_mechanic_wrench", "wep_radio_usa_ww2", "weapon_rpw_binoculars_vintage", "weapon_ciga"},
    ["✪ Senior NCO · Military Police"] = {"nightstick", "weapon_cuff_police", "wep_radio_usa_ww2", "weapon_ciga"},
    ["✪ Senior NCO · USAAF"] = {"weapon_ciga"},
}

-- Armes communes accessibles par TOUS les joueurs dans le menu (équipement, armes secondaires, etc.)
LimKits.Config.CommonAllowedWeapons = {
    -- "weapon_class_1",
    -- "weapon_class_2"
}

-- Armes spécifiques accessibles uniquement par certains métiers dans le menu
-- Format : ["classe"] = niveau_requis (0 = aucun). Le GRADE fixe la catégorie
-- d'armes (EN/NCO/Officier), le NIVEAU du joueur débloque les armes. Smoke dès NCO.
LimKits.Config.JobAllowedWeapons = {
    ["Specialite ALL - Funker"] = {["arc9_doi_g41"] = 0, ["arc9_doi_g43"] = 0, ["arc9_doi_k98"] = 0, ["arc9_doi_mp40"] = 0, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_p38"] = 0},
    ["Specialite ALL - MG"] = {["arc9_doi_fg42"] = 0, ["arc9_doi_mg34"] = 0, ["arc9_doi_mg42"] = 0, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_p38"] = 0},
    ["Specialite ALL - Sturmtrupp"] = {["arc9_doi_k98_gl"] = 0, ["arc9_doi_mkb42w"] = 0, ["arc9_doi_mp40"] = 0, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_p38"] = 0, ["arc9_doi_spliterringgranate"] = 0, ["arc9_doi_stg44"] = 0, ["arc9_doi_stielhandgranate"] = 0},
    ["Specialite ALL - Sturmtruppe"] = {["arc9_doi_k98_gl"] = 0, ["arc9_doi_mkb42w"] = 0, ["arc9_doi_mp40"] = 0, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_p38"] = 0, ["arc9_doi_spliterringgranate"] = 0, ["arc9_doi_stg44"] = 0, ["arc9_doi_stielhandgranate"] = 0},
    ["Specialite US - Assault"] = {["arc9_doi_garand_gl"] = 0, ["arc9_doi_ithaca"] = 0, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_mk2"] = 0, ["arc9_doi_thompson"] = 0, ["arc9_doi_tommy"] = 0},
    ["Specialite US - Grenadier"] = {["arc9_doi_garand_gl"] = 0, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_mk2"] = 0, ["arc9_doi_springfield_gl"] = 0},
    ["Specialite US - Machine Gunner"] = {["arc9_doi_bar"] = 0, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_m1919"] = 0, ["arc9_waw_m1919"] = 0},
    ["Specialite US - Radioman"] = {["arc9_doi_garand"] = 0, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_m1a1"] = 0, ["arc9_doi_springfield"] = 0},
    ["✠ Anwärter (Recrue)"] = {["arc9_doi_g41"] = 10, ["arc9_doi_g43"] = 20, ["arc9_doi_k98"] = 0, ["arc9_doi_stielhandgranate"] = 0},
    ["✠ Artillerie"] = {["arc9_doi_g41"] = 0, ["arc9_doi_g43"] = 0, ["arc9_doi_k98"] = 0, ["arc9_doi_nebelhandgranate"] = 0},
    ["✠ Artillerie · Niveau 15"] = {["arc9_doi_g43"] = 0, ["arc9_doi_mp34"] = 0, ["arc9_doi_mp40"] = 0, ["arc9_doi_nebelhandgranate"] = 0},
    ["✠ Artillerie · Niveau 45"] = {["arc9_doi_g43"] = 0, ["arc9_doi_mp40"] = 0, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_stg44"] = 0},
    ["✠ Artillerie · Niveau 75"] = {["arc9_doi_g43"] = 0, ["arc9_doi_luger"] = 0, ["arc9_doi_mp40"] = 0, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_stg44"] = 0},
    ["✠ Beobachter"] = {["arc9_doi_g43"] = 0, ["arc9_doi_k98"] = 0, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_p38"] = 0},
    ["✠ Doktor"] = {["arc9_doi_luger"] = 0, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_p38"] = 0, ["arc9_doi_ppk"] = 0, ["arc9_doi_ppk_upgreaded"] = 0},
    ["✠ Flakartillerist"] = {["arc9_doi_g41"] = 0, ["arc9_doi_g43"] = 0, ["arc9_doi_k98"] = 0, ["arc9_doi_nebelhandgranate"] = 0},
    ["✠ Flammenwerfer"] = {["tfa_codww2_flammenwerfer35"] = 0, ["arc9_doi_mkb42w"] = 0, ["arc9_doi_mp34"] = 0, ["arc9_doi_mp40"] = 0, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_p38"] = 0, ["arc9_doi_stg44"] = 0, ["arc9_doi_stielhandgranate"] = 0},
    ["✠ Formateur"] = {["arc9_doi_c96_carbine"] = 30, ["arc9_doi_fg42"] = 35, ["arc9_doi_g43"] = 0, ["arc9_doi_k98_scoped"] = 25, ["arc9_doi_luger"] = 0, ["arc9_doi_mkb42w"] = 20, ["arc9_doi_mp40"] = 0, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_ppk_upgreaded"] = 15, ["arc9_doi_spliterringgranate"] = 10, ["arc9_doi_stg44"] = 10, ["arc9_doi_stielhandgranate"] = 0},
    ["✠ General"] = {["arc9_doi_c96_carbine"] = 30, ["arc9_doi_fg42"] = 35, ["arc9_doi_g43"] = 0, ["arc9_doi_k98_scoped"] = 25, ["arc9_doi_luger"] = 0, ["arc9_doi_mkb42w"] = 20, ["arc9_doi_mp40"] = 0, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_ppk_upgreaded"] = 15, ["arc9_doi_spliterringgranate"] = 10, ["arc9_doi_stg44"] = 10, ["arc9_doi_stielhandgranate"] = 0},
    ["✠ General · Feldgendarmerie"] = {["arc9_doi_c96_carbine"] = 30, ["arc9_doi_fg42"] = 35, ["arc9_doi_g43"] = 0, ["arc9_doi_k98_scoped"] = 25, ["arc9_doi_luger"] = 0, ["arc9_doi_mkb42w"] = 20, ["arc9_doi_mp40"] = 0, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_ppk_upgreaded"] = 15, ["arc9_doi_spliterringgranate"] = 10, ["arc9_doi_stg44"] = 10, ["arc9_doi_stielhandgranate"] = 0},
    ["✠ General · Luftwaffe"] = {["arc9_doi_c96_carbine"] = 30, ["arc9_doi_fg42"] = 35, ["arc9_doi_g43"] = 0, ["arc9_doi_k98_scoped"] = 25, ["arc9_doi_luger"] = 0, ["arc9_doi_mkb42w"] = 20, ["arc9_doi_mp40"] = 0, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_ppk_upgreaded"] = 15, ["arc9_doi_spliterringgranate"] = 10, ["arc9_doi_stg44"] = 10, ["arc9_doi_stielhandgranate"] = 0},
    ["✠ General · Panzer"] = {["arc9_doi_c96_carbine"] = 30, ["arc9_doi_fg42"] = 35, ["arc9_doi_g43"] = 0, ["arc9_doi_k98_scoped"] = 25, ["arc9_doi_luger"] = 0, ["arc9_doi_mkb42w"] = 20, ["arc9_doi_mp40"] = 0, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_ppk_upgreaded"] = 15, ["arc9_doi_spliterringgranate"] = 10, ["arc9_doi_stg44"] = 10, ["arc9_doi_stielhandgranate"] = 0},
    ["✠ Krankenpfleger"] = {["arc9_doi_luger"] = 0, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_p38"] = 0, ["arc9_doi_ppk"] = 0, ["arc9_doi_ppk_upgreaded"] = 0},
    ["✠ Krankenträger"] = {["arc9_doi_luger"] = 0, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_p38"] = 0, ["arc9_doi_ppk"] = 0, ["arc9_doi_ppk_upgreaded"] = 0},
    ["✠ Mannschaft · Luftwaffe"] = {["arc9_doi_g41"] = 10, ["arc9_doi_g43"] = 20, ["arc9_doi_k98"] = 0, ["arc9_doi_stielhandgranate"] = 0},
    ["✠ Mannschaft · Panzer"] = {["arc9_doi_g41"] = 10, ["arc9_doi_g43"] = 20, ["arc9_doi_k98"] = 0, ["arc9_doi_stielhandgranate"] = 0},
    ["✠ Mannschaft"] = {["arc9_doi_g41"] = 10, ["arc9_doi_g43"] = 20, ["arc9_doi_k98"] = 0, ["arc9_doi_stielhandgranate"] = 0},
    ["✠ Mannschaft · Feldgendarmerie"] = {["arc9_doi_g41"] = 10, ["arc9_doi_g43"] = 20, ["arc9_doi_k98"] = 0, ["arc9_doi_stielhandgranate"] = 0},
    ["✠ Offizier"] = {["arc9_doi_c96_carbine"] = 30, ["arc9_doi_fg42"] = 35, ["arc9_doi_g43"] = 0, ["arc9_doi_k98_scoped"] = 25, ["arc9_doi_luger"] = 0, ["arc9_doi_mkb42w"] = 20, ["arc9_doi_mp40"] = 0, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_ppk_upgreaded"] = 15, ["arc9_doi_spliterringgranate"] = 10, ["arc9_doi_stg44"] = 10, ["arc9_doi_stielhandgranate"] = 0},
    ["✠ Offizier · Feldgendarmerie"] = {["arc9_doi_c96_carbine"] = 30, ["arc9_doi_fg42"] = 35, ["arc9_doi_g43"] = 0, ["arc9_doi_k98_scoped"] = 25, ["arc9_doi_luger"] = 0, ["arc9_doi_mkb42w"] = 20, ["arc9_doi_mp40"] = 0, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_ppk_upgreaded"] = 15, ["arc9_doi_spliterringgranate"] = 10, ["arc9_doi_stg44"] = 10, ["arc9_doi_stielhandgranate"] = 0},
    ["✠ Offizier · Luftwaffe"] = {["arc9_doi_c96_carbine"] = 30, ["arc9_doi_fg42"] = 35, ["arc9_doi_g43"] = 0, ["arc9_doi_k98_scoped"] = 25, ["arc9_doi_luger"] = 0, ["arc9_doi_mkb42w"] = 20, ["arc9_doi_mp40"] = 0, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_ppk_upgreaded"] = 15, ["arc9_doi_spliterringgranate"] = 10, ["arc9_doi_stg44"] = 10, ["arc9_doi_stielhandgranate"] = 0},
    ["✠ Offizier · Panzer"] = {["arc9_doi_c96_carbine"] = 30, ["arc9_doi_fg42"] = 35, ["arc9_doi_g43"] = 0, ["arc9_doi_k98_scoped"] = 25, ["arc9_doi_luger"] = 0, ["arc9_doi_mkb42w"] = 20, ["arc9_doi_mp40"] = 0, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_ppk_upgreaded"] = 15, ["arc9_doi_spliterringgranate"] = 10, ["arc9_doi_stg44"] = 10, ["arc9_doi_stielhandgranate"] = 0},
    -- Anti-char : les anciens jobs "· Niveau 15/45/75" ont disparu, leurs paliers
    -- sont repris ici en déblocages par niveau (sinon Panzerschreck et variantes
    -- Gredwitch ne seraient plus accessibles à personne).
    ["✠ Pak-Richtschütze"] = {["arc9_doi_k98"] = 0, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_p38"] = 0, ["arc9_doi_g43"] = 15},
    ["✠ Panzer Jäger"] = {["arc9_doi_g43"] = 0, ["arc9_doi_k98"] = 0, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_p38"] = 0, ["arc9_doi_panzerfaust"] = 0, ["arc9_doi_mp40"] = 15, ["arc9_doi_panzerschreck"] = 15, ["arc9_doi_stg44"] = 45, ["arc9_doi_panzerschreck_gred"] = 45, ["arc9_doi_panzerfaust_gred"] = 75, ["arc9_doi_fg42"] = 75, ["arc9_doi_luger"] = 75},
    ["✠ Pionnier"] = {["arc9_doi_g41"] = 0, ["arc9_doi_g43"] = 0, ["arc9_doi_k98"] = 0, ["arc9_doi_mp34"] = 0, ["arc9_doi_nebelhandgranate"] = 0},
    ["✠ Pionnier · Niveau 15"] = {["arc9_doi_g43"] = 0, ["arc9_doi_mp34"] = 0, ["arc9_doi_mp40"] = 0, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_stg44"] = 0},
    ["✠ Pionnier · Niveau 45"] = {["arc9_doi_g43"] = 0, ["arc9_doi_mkb42w"] = 0, ["arc9_doi_mp40"] = 0, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_stg44"] = 0},
    ["✠ Pionnier · Niveau 75"] = {["arc9_doi_fg42"] = 0, ["arc9_doi_g43"] = 0, ["arc9_doi_luger"] = 0, ["arc9_doi_mkb42w"] = 0, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_stg44"] = 0},
    ["✠ Scharfschütze"] = {["arc9_doi_fg42"] = 75, ["arc9_doi_k98_scoped"] = 0, ["arc9_doi_luger"] = 25, ["arc9_doi_mp40"] = 0, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_p38"] = 0, ["arc9_doi_stg44"] = 45},
    ["✠ Unteroffizier mit Portepee"] = {["arc9_doi_g41"] = 0, ["arc9_doi_g43"] = 10, ["arc9_doi_k98"] = 0, ["arc9_doi_mp34"] = 15, ["arc9_doi_mp40"] = 25, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_p38"] = 0, ["arc9_doi_stg44"] = 40, ["arc9_doi_stielhandgranate"] = 0},
    ["✠ Unteroffizier mit Portepee · Feldgendarmerie"] = {["arc9_doi_g41"] = 0, ["arc9_doi_g43"] = 10, ["arc9_doi_k98"] = 0, ["arc9_doi_mp34"] = 15, ["arc9_doi_mp40"] = 25, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_p38"] = 0, ["arc9_doi_stg44"] = 40, ["arc9_doi_stielhandgranate"] = 0},
    ["✠ Unteroffizier mit Portepee · Luftwaffe"] = {["arc9_doi_g41"] = 0, ["arc9_doi_g43"] = 10, ["arc9_doi_k98"] = 0, ["arc9_doi_mp34"] = 15, ["arc9_doi_mp40"] = 25, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_p38"] = 0, ["arc9_doi_stg44"] = 40, ["arc9_doi_stielhandgranate"] = 0},
    ["✠ Unteroffizier mit Portepee · Panzer"] = {["arc9_doi_g41"] = 0, ["arc9_doi_g43"] = 10, ["arc9_doi_k98"] = 0, ["arc9_doi_mp34"] = 15, ["arc9_doi_mp40"] = 25, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_p38"] = 0, ["arc9_doi_stg44"] = 40, ["arc9_doi_stielhandgranate"] = 0},
    ["✠ Unteroffizier ohne Portepee"] = {["arc9_doi_g41"] = 0, ["arc9_doi_g43"] = 10, ["arc9_doi_k98"] = 0, ["arc9_doi_mp34"] = 15, ["arc9_doi_mp40"] = 25, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_p38"] = 0, ["arc9_doi_stg44"] = 40, ["arc9_doi_stielhandgranate"] = 0},
    ["✠ Unteroffizier ohne Portepee · Feldgendarmerie"] = {["arc9_doi_g41"] = 0, ["arc9_doi_g43"] = 10, ["arc9_doi_k98"] = 0, ["arc9_doi_mp34"] = 15, ["arc9_doi_mp40"] = 25, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_p38"] = 0, ["arc9_doi_stg44"] = 40, ["arc9_doi_stielhandgranate"] = 0},
    ["✠ Unteroffizier ohne Portepee · Luftwaffe"] = {["arc9_doi_g41"] = 0, ["arc9_doi_g43"] = 10, ["arc9_doi_k98"] = 0, ["arc9_doi_mp34"] = 15, ["arc9_doi_mp40"] = 25, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_p38"] = 0, ["arc9_doi_stg44"] = 40, ["arc9_doi_stielhandgranate"] = 0},
    ["✠ Unteroffizier ohne Portepee · Panzer"] = {["arc9_doi_g41"] = 0, ["arc9_doi_g43"] = 10, ["arc9_doi_k98"] = 0, ["arc9_doi_mp34"] = 15, ["arc9_doi_mp40"] = 25, ["arc9_doi_nebelhandgranate"] = 0, ["arc9_doi_p38"] = 0, ["arc9_doi_stg44"] = 40, ["arc9_doi_stielhandgranate"] = 0},
    ["✪ Anti-Air"] = {["arc9_doi_garand"] = 0, ["arc9_doi_m18"] = 0, ["arc9_doi_m1a1"] = 0, ["arc9_doi_springfield"] = 0},
    ["✪ AT Gunner"] = {["arc9_doi_m1a1"] = 0, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_garand"] = 15},
    ["✪ Anti-Tank"] = {["arc9_doi_bazooka"] = 0, ["arc9_doi_garand"] = 0, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_springfield"] = 0, ["arc9_doi_thompson"] = 15, ["arc9_waw_bazooka"] = 15, ["arc9_waw_bazooka_gred"] = 45, ["arc9_doi_bazooka_gred"] = 75, ["arc9_doi_bar"] = 75, ["arc9_doi_browninghp"] = 75},
    ["✪ Artillery"] = {["arc9_doi_garand"] = 0, ["arc9_doi_m18"] = 0, ["arc9_doi_m1a1"] = 0, ["arc9_doi_springfield"] = 0},
    ["✪ Artillery · Niveau 15"] = {["arc9_doi_garand"] = 0, ["arc9_doi_m18"] = 0, ["arc9_doi_m1a1para"] = 0, ["arc9_doi_m3"] = 0},
    ["✪ Artillery · Niveau 45"] = {["arc9_doi_garand"] = 0, ["arc9_doi_m18"] = 0, ["arc9_doi_m3"] = 0, ["arc9_doi_thompson"] = 0},
    ["✪ Artillery · Niveau 75"] = {["arc9_doi_browninghp"] = 0, ["arc9_doi_garand"] = 0, ["arc9_doi_m18"] = 0, ["arc9_doi_thompson"] = 0, ["arc9_doi_tommy"] = 0},
    ["✪ Commissioned Officer"] = {["arc9_doi_bar"] = 25, ["arc9_doi_browninghp"] = 0, ["arc9_doi_garand"] = 0, ["arc9_doi_garand_scoped"] = 35, ["arc9_doi_ithaca"] = 20, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_m3"] = 10, ["arc9_doi_mk2"] = 0, ["arc9_doi_tommy"] = 15, ["arc9_doi_tommy_maxed"] = 30},
    ["✪ Commissioned Officer · Armored"] = {["arc9_doi_bar"] = 25, ["arc9_doi_browninghp"] = 0, ["arc9_doi_garand"] = 0, ["arc9_doi_garand_scoped"] = 35, ["arc9_doi_ithaca"] = 20, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_m3"] = 10, ["arc9_doi_mk2"] = 0, ["arc9_doi_tommy"] = 15, ["arc9_doi_tommy_maxed"] = 30},
    ["✪ Commissioned Officer · Military Police"] = {["arc9_doi_bar"] = 25, ["arc9_doi_browninghp"] = 0, ["arc9_doi_garand"] = 0, ["arc9_doi_garand_scoped"] = 35, ["arc9_doi_ithaca"] = 20, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_m3"] = 10, ["arc9_doi_mk2"] = 0, ["arc9_doi_tommy"] = 15, ["arc9_doi_tommy_maxed"] = 30},
    ["✪ Commissioned Officer · USAAF"] = {["arc9_doi_bar"] = 25, ["arc9_doi_browninghp"] = 0, ["arc9_doi_garand"] = 0, ["arc9_doi_garand_scoped"] = 35, ["arc9_doi_ithaca"] = 20, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_m3"] = 10, ["arc9_doi_mk2"] = 0, ["arc9_doi_tommy"] = 15, ["arc9_doi_tommy_maxed"] = 30},
    ["✪ Doctor"] = {["arc9_doi_browninghp"] = 0, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_m1a1"] = 0},
    ["✪ Engineer"] = {["arc9_doi_garand"] = 0, ["arc9_doi_m18"] = 0, ["arc9_doi_m1a1"] = 0, ["arc9_doi_m1a1para"] = 0, ["arc9_doi_m3"] = 0},
    ["✪ Engineer · Niveau 15"] = {["arc9_doi_ithaca"] = 0, ["arc9_doi_m18"] = 0, ["arc9_doi_m1a1para"] = 0, ["arc9_doi_m3"] = 0, ["arc9_doi_tommy"] = 0},
    ["✪ Engineer · Niveau 45"] = {["arc9_doi_bar"] = 0, ["arc9_doi_ithaca"] = 0, ["arc9_doi_m18"] = 0, ["arc9_doi_m3"] = 0, ["arc9_doi_tommy"] = 0, ["arc9_doi_tommy_maxed"] = 0},
    ["✪ Engineer · Niveau 75"] = {["arc9_doi_bar"] = 0, ["arc9_doi_browninghp"] = 0, ["arc9_doi_ithaca"] = 0, ["arc9_doi_m18"] = 0, ["arc9_doi_m3"] = 0, ["arc9_doi_tommy_maxed"] = 0},
    ["✪ Enlisted Man"] = {["arc9_doi_garand"] = 20, ["arc9_doi_m1a1"] = 10, ["arc9_doi_mk2"] = 0, ["arc9_doi_springfield"] = 0},
    ["✪ Enlisted Man · Armored"] = {["arc9_doi_garand"] = 20, ["arc9_doi_m1a1"] = 10, ["arc9_doi_mk2"] = 0, ["arc9_doi_springfield"] = 0},
    ["✪ Enlisted Man · Military Police"] = {["arc9_doi_garand"] = 20, ["arc9_doi_m1a1"] = 10, ["arc9_doi_mk2"] = 0, ["arc9_doi_springfield"] = 0},
    ["✪ Enlisted Man · USAAF"] = {["arc9_doi_garand"] = 20, ["arc9_doi_m1a1"] = 10, ["arc9_doi_mk2"] = 0, ["arc9_doi_springfield"] = 0},
    ["✪ Field Medic"] = {["arc9_doi_browninghp"] = 0, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_m1a1"] = 0},
    ["✪ Flamethrower"] = {["tfa_codww2_flamethrower"] = 0, ["arc9_doi_ithaca"] = 0, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_m3"] = 0, ["arc9_doi_mk2"] = 0, ["arc9_doi_thompson"] = 0, ["arc9_doi_tommy"] = 0},
    ["✪ Formateur"] = {["arc9_doi_bar"] = 25, ["arc9_doi_browninghp"] = 0, ["arc9_doi_garand"] = 0, ["arc9_doi_garand_scoped"] = 35, ["arc9_doi_ithaca"] = 20, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_m3"] = 10, ["arc9_doi_mk2"] = 0, ["arc9_doi_tommy"] = 15, ["arc9_doi_tommy_maxed"] = 30},
    ["✪ General Officer · Armored"] = {["arc9_doi_bar"] = 25, ["arc9_doi_browninghp"] = 0, ["arc9_doi_garand"] = 0, ["arc9_doi_garand_scoped"] = 35, ["arc9_doi_ithaca"] = 20, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_m3"] = 10, ["arc9_doi_mk2"] = 0, ["arc9_doi_tommy"] = 15, ["arc9_doi_tommy_maxed"] = 30},
    ["✪ General Officer · Military Police"] = {["arc9_doi_bar"] = 25, ["arc9_doi_browninghp"] = 0, ["arc9_doi_garand"] = 0, ["arc9_doi_garand_scoped"] = 35, ["arc9_doi_ithaca"] = 20, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_m3"] = 10, ["arc9_doi_mk2"] = 0, ["arc9_doi_tommy"] = 15, ["arc9_doi_tommy_maxed"] = 30},
    ["✪ General Officer · USAAF"] = {["arc9_doi_bar"] = 25, ["arc9_doi_browninghp"] = 0, ["arc9_doi_garand"] = 0, ["arc9_doi_garand_scoped"] = 35, ["arc9_doi_ithaca"] = 20, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_m3"] = 10, ["arc9_doi_mk2"] = 0, ["arc9_doi_tommy"] = 15, ["arc9_doi_tommy_maxed"] = 30},
    ["✪ General officer"] = {["arc9_doi_bar"] = 25, ["arc9_doi_browninghp"] = 0, ["arc9_doi_garand"] = 0, ["arc9_doi_garand_scoped"] = 35, ["arc9_doi_ithaca"] = 20, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_m3"] = 10, ["arc9_doi_mk2"] = 0, ["arc9_doi_tommy"] = 15, ["arc9_doi_tommy_maxed"] = 30},
    ["✪ Junior NCO"] = {["arc9_doi_bar"] = 40, ["arc9_doi_garand"] = 0, ["arc9_doi_ithaca"] = 25, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_m1a1para"] = 10, ["arc9_doi_m3"] = 20, ["arc9_doi_mk2"] = 0, ["arc9_doi_springfield"] = 0, ["arc9_doi_thompson"] = 15, ["arc9_doi_tommy"] = 30},
    ["✪ Junior NCO · Armored"] = {["arc9_doi_bar"] = 40, ["arc9_doi_garand"] = 0, ["arc9_doi_ithaca"] = 25, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_m1a1para"] = 10, ["arc9_doi_m3"] = 20, ["arc9_doi_mk2"] = 0, ["arc9_doi_springfield"] = 0, ["arc9_doi_thompson"] = 15, ["arc9_doi_tommy"] = 30},
    ["✪ Junior NCO · Military Police"] = {["arc9_doi_bar"] = 40, ["arc9_doi_garand"] = 0, ["arc9_doi_ithaca"] = 25, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_m1a1para"] = 10, ["arc9_doi_m3"] = 20, ["arc9_doi_mk2"] = 0, ["arc9_doi_springfield"] = 0, ["arc9_doi_thompson"] = 15, ["arc9_doi_tommy"] = 30},
    ["✪ Junior NCO · USAAF"] = {["arc9_doi_bar"] = 40, ["arc9_doi_garand"] = 0, ["arc9_doi_ithaca"] = 25, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_m1a1para"] = 10, ["arc9_doi_m3"] = 20, ["arc9_doi_mk2"] = 0, ["arc9_doi_springfield"] = 0, ["arc9_doi_thompson"] = 15, ["arc9_doi_tommy"] = 30},
    ["✪ Litter Bearer"] = {["arc9_doi_browninghp"] = 0, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_m1a1"] = 0},
    ["✪ Marksman"] = {["arc9_doi_browninghp"] = 75, ["arc9_doi_garand_scoped"] = 45, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_springfield_scoped"] = 0},
    ["✪ Observer"] = {["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_m1a1"] = 0, ["arc9_doi_springfield"] = 0},
    ["✪ Recruit"] = {["arc9_doi_garand"] = 20, ["arc9_doi_m1a1"] = 10, ["arc9_doi_mk2"] = 0, ["arc9_doi_springfield"] = 0},
    ["✪ Senior NCO"] = {["arc9_doi_bar"] = 40, ["arc9_doi_garand"] = 0, ["arc9_doi_ithaca"] = 25, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_m1a1para"] = 10, ["arc9_doi_m3"] = 20, ["arc9_doi_mk2"] = 0, ["arc9_doi_springfield"] = 0, ["arc9_doi_thompson"] = 15, ["arc9_doi_tommy"] = 30},
    ["✪ Senior NCO · Armored"] = {["arc9_doi_bar"] = 40, ["arc9_doi_garand"] = 0, ["arc9_doi_ithaca"] = 25, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_m1a1para"] = 10, ["arc9_doi_m3"] = 20, ["arc9_doi_mk2"] = 0, ["arc9_doi_springfield"] = 0, ["arc9_doi_thompson"] = 15, ["arc9_doi_tommy"] = 30},
    ["✪ Senior NCO · Military Police"] = {["arc9_doi_bar"] = 40, ["arc9_doi_garand"] = 0, ["arc9_doi_ithaca"] = 25, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_m1a1para"] = 10, ["arc9_doi_m3"] = 20, ["arc9_doi_mk2"] = 0, ["arc9_doi_springfield"] = 0, ["arc9_doi_thompson"] = 15, ["arc9_doi_tommy"] = 30},
    ["✪ Senior NCO · USAAF"] = {["arc9_doi_bar"] = 40, ["arc9_doi_garand"] = 0, ["arc9_doi_ithaca"] = 25, ["arc9_doi_m18"] = 0, ["arc9_doi_m1911"] = 0, ["arc9_doi_m1a1para"] = 10, ["arc9_doi_m3"] = 20, ["arc9_doi_mk2"] = 0, ["arc9_doi_springfield"] = 0, ["arc9_doi_thompson"] = 15, ["arc9_doi_tommy"] = 30},
}

-- Nom du job DarkRP d'un joueur, tel qu'il sert de clé dans JobBaseWeapons et
-- JobAllowedWeapons. team.GetName suffit en général ; le repli getDarkRPVar
-- couvre l'instant où l'équipe n'est pas encore répliquée au client.
function LimKits.GetJobName(ply)
    if CLIENT then ply = ply or LocalPlayer() end
    if not IsValid(ply) then return "" end

    local jobName = team.GetName(ply:Team())
    if not jobName or jobName == "" or jobName == "Unassigned" then
        if ply.getDarkRPVar then jobName = ply:getDarkRPVar("job") or "" end
    end

    return jobName or ""
end

function LimKits:GetJobBaseWeapons(ply)
    if not IsValid(ply) then return {} end

    local jobName = LimKits.GetJobName(ply)
    local baseWeps = {}
    
    if LimKits.Config.JobBaseWeapons[jobName] then
        for _, class in ipairs(LimKits.Config.JobBaseWeapons[jobName]) do
            table.insert(baseWeps, class)
        end
    end
    
    return baseWeps
end

-- Armes a NE PAS retirer lors du changement de kit (Safe Strip)
LimKits.Config.IgnoredWeapons = {
    ["weapon_physgun"] = true,
    ["gmod_tool"] = true,
    ["weapon_physcannon"] = true,
    ["gmod_camera"] = true,
    ["weapon_medkit"] = true -- Exemple si on veut garder le medkit de base
}

-- Armes refusees dans le menu (Blacklist explicite si besoin, sinon on se fie à LimuleLib factions)
LimKits.Config.Blacklist = {}

-- Récupère les armes autorisées pour un joueur
function LimKits:GetAllowedWeapons(ply)
    if not IsValid(ply) then return {} end

    local allowedWeapons = {}
    local jobName = LimKits.GetJobName(ply)

    -- 1. Armes communes à tout le monde
    if LimKits.Config.CommonAllowedWeapons then
        for _, class in ipairs(LimKits.Config.CommonAllowedWeapons) do
            allowedWeapons[class] = true
        end
    end

    -- 2. Armes spécifiques au métier (JobAllowedWeapons[job] = { classe = niveau }).
    --    Tolère aussi l'ancien format liste (job = { classe1, classe2, ... }).
    --    Un job absent de JobAllowedWeapons (ou avec une liste vide) n'a AUCUNE
    --    arme : rien n'est autorise tant que le job n'est pas configure dans le
    --    configurateur. Pas de repli sur le catalogue complet.
    local jobEntry = LimKits.Config.JobAllowedWeapons and LimKits.Config.JobAllowedWeapons[jobName]
    if istable(jobEntry) then
        for k, val in pairs(jobEntry) do
            local class = isstring(k) and k or val
            allowedWeapons[class] = true
        end
    end

    -- Retrait explicite des armes blacklistées.
    if LimKits.Config.Blacklist then
        for class, banned in pairs(LimKits.Config.Blacklist) do
            if banned then allowedWeapons[class] = nil end
        end
    end

    return allowedWeapons
end

-- Récupère le niveau requis pour une arme selon le job, depuis la config kits :
-- JobAllowedWeapons[job][classe] = niveau. 0 = aucune restriction.
function LimKits:GetWeaponRequiredLevel(jobName, wepClass)
    local jobAllowed = LimKits.Config.JobAllowedWeapons and LimKits.Config.JobAllowedWeapons[jobName]
    if istable(jobAllowed) then
        local level = jobAllowed[wepClass]
        if isnumber(level) then return level end
    end
    return 0
end

--[[ Vitesse selon le poids des armes portées : valeurs par défaut (avant dans sh_speed.lua, retiré le 11/11).
     Réglables en jeu dans limule_menu > Armurerie > Configuration, section « Vitesse » (sh_serverconfig.lua) ;
     appliquées par server/sv_speed.lua. Les poids viennent du catalogue (WeaponDatabase). ]]
LimKits.Speed = LimKits.Speed or {}
LimKits.Speed.Config = LimKits.Speed.Config or {
    BaseRun  = 300, -- vitesse de course de base (avant poids)
    BaseWalk = 150, -- vitesse de marche de base
    NoJumpPrimary = false, -- saut bloqué tant qu'une arme principale est en main (désactivé)
    WeightThresholds = {
        MinSpeed = 60, -- % de vitesse mini garanti, même surchargé
        NoJump   = 60, -- au-delà de ce poids total, saut bloqué
    },
    WeaponBodygroups = {}, -- [class] = { id = , value = }
}

