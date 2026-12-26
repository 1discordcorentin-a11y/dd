-- oink.industries
-- lua source: addons/faction_playername/lua/autorun/sh_friendlynames_config.lua
-- sh_friendlynames_config.lua
-- Configuration noms au-dessus de la tête WW2

if SERVER then AddCSLuaFile() end

FriendlyNamesConfig = FriendlyNamesConfig or {}

FriendlyNamesConfig.FactionCategories = {
    us = {
        ["506th PIR (101st Airborne)"] = true,
        ["67th Armored Regiment (2nd Armored)"] = true,
        ["41st Armored Infantry Regiment (2nd Armored)"] = true,
        ["2nd Military Police Platoon"] = true,
        ["USAAF – IX Tactical Air Command"] = true,
    },

    german = {
        ["37. Panzergrenadier-Regiment"] = true,
        ["17. Panzer-Abteilung"] = true,
        ["8. Fallschirmjäger Regiment"] = true,
        ["Feldgendarmerie-Kompanie 17"] = true,
        ["Luftwaffe – Luftflotte 3"] = true,
    },

    neutral = {
        ["Recrue"] = true,
        ["Au spawn"] = true,
        ["FFI"] = true,
        ["Job Perso"] = true,
        ["Citizens"] = true,
        ["Staff"] = true,
        ["Prestige"] = true,
        ["Animation"] = true,
    }
}

-- Distance d'affichage en unités Source
FriendlyNamesConfig.MaxDistance = 1200

-- Style proche de ton screenshot
FriendlyNamesConfig.NameColor = Color(255, 255, 255, 245)
FriendlyNamesConfig.JobColor = Color(222, 184, 25, 245)
FriendlyNamesConfig.OutlineColor = Color(0, 0, 0, 190)

-- Position/scale 3D2D
FriendlyNamesConfig.Height = 76
FriendlyNamesConfig.Scale = 0.075

-- Affiche le job sous le prénom. Pas d'étoile/icône.
FriendlyNamesConfig.ShowJob = true
FriendlyNamesConfig.ShowJobIcon = false

