-- oink.industries
-- lua source: addons/lbdh_clerge/lua/autorun/lbdh_clerge_shared.lua
--[[---------------------------------------------------------------------------
    LBDH Clergé — chargeur
    ---------------------------------------------------------------------------
    Faction civile du clergé : bible (texte Crampon 1923), bénédiction,
    extrême-onction, encensoir, messe tridentine avec son assemblée, cloche,
    cierges, tombes gravées, registre paroissial.

    Aucune dépendance obligatoire : DarkRP, lbdh_blessures et le modèle
    Workshop de la bible sont utilisés s'ils sont là. Les fenêtres et les
    notifications passent par LimuleLib v3 (Limule.UI, Limule.Notify) ; sans
    elle, les fenêtres ne s'ouvrent pas (message dans le chat), les affichages
    en jeu et les notifications se replient sur le texte du jeu et le chat.

    Les entités (lua/entities), armes (lua/weapons) et effets (lua/effects) sont
    chargés par le moteur ; ce fichier ne charge que les modules.
-----------------------------------------------------------------------------]]

LBDH_Clerge = LBDH_Clerge or {}

local DOSSIER = "lbdh_clerge/"

local PARTAGES = {
    "sh_config.lua",
    "sh_core.lua",
    "sh_bible_index.lua",
    "sh_textes.lua",
    "sh_proprietes.lua",
    "sh_poses.lua",
    "sh_voix.lua",
    "sh_voix_index.lua",
}

local SERVEUR = {
    "sv_core.lua",
    "sv_persist.lua",
    "sv_registre.lua",
    "sv_bible.lua",
    "sv_sacrements.lua",
    "sv_messe.lua",
}

local CLIENT_SEUL = {
    "cl_theme.lua",
    "cl_sons.lua",
    "cl_hud.lua",
    "cl_registre.lua",
    "cl_bible.lua",
    "cl_messe.lua",
    "cl_tombe.lua",
    "cl_cloche.lua",
    "cl_poses.lua",
}

if SERVER then
    -- Au chargement du fichier, jamais dans un hook différé : sinon le client
    -- ne reçoit pas ces fichiers.
    for _, f in ipairs(PARTAGES) do AddCSLuaFile(DOSSIER .. f) end
    for _, f in ipairs(CLIENT_SEUL) do AddCSLuaFile(DOSSIER .. f) end
end

for _, f in ipairs(PARTAGES) do include(DOSSIER .. f) end

if SERVER then
    for _, f in ipairs(SERVEUR) do include(DOSSIER .. f) end
else
    for _, f in ipairs(CLIENT_SEUL) do include(DOSSIER .. f) end
end

