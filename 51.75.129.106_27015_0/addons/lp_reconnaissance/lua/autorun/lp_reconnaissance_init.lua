-- oink.industries
-- lua source: addons/lp_reconnaissance/lua/autorun/lp_reconnaissance_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_reconnaissance (présentation et connaissance)

    Par défaut, les autres joueurs voient « Inconnu #1042 » au lieu de ton nom
    (chat, voix, au-dessus de la tête, TAB, notifications). Pour qu'un joueur
    connaisse ton nom : vise-le, maintiens G → « Me présenter », ou montre-lui ta
    carte d'identité. La connaissance est gardée en base, par personnage.

    Dépendances : lp_core (base), lp_personnages (personnages), lp_hud (style,
    menu G). Optionnel : lp_roleplay (carte d'identité).
    Le nom du fichier est choisi pour se charger après lp_core, lp_hud et
    lp_personnages (ordre alphabétique des fichiers autorun).
---------------------------------------------------------------------------]]
LPConn = LPConn or {}
LPConn.Version = "1.0.3"

local base = "lp_reconnaissance/"
AddCSLuaFile(base .. "sh_config.lua")
AddCSLuaFile(base .. "cl_reconnaissance.lua")
include(base .. "sh_config.lua")

if SERVER then
    include(base .. "sv_reconnaissance.lua")
else
    include(base .. "cl_reconnaissance.lua")
end

