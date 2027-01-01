-- oink.industries
-- lua source: addons/lp_personnages/lua/autorun/lp_personnages_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : personnages (2 par compte, 4 pour les VIP)
    Dépend de lp_core (base de données). Ordre de chargement :
      partagé : sh_config → sh_validation
      serveur : sv_personnages → sv_darkrp → sv_net
      client  : cl_intro → cl_menu
---------------------------------------------------------------------------]]
if not LPCore then
    -- lp_core se charge avant (ordre alphabétique des fichiers autorun)
    ErrorNoHalt("[LP:personnages] lp_core est introuvable : installe l'addon lp_core.\n")
    return
end

LPPerso = LPPerso or {}
local dossier = "lp_personnages/"

for _, f in ipairs({ "sh_config.lua", "sh_validation.lua", "cl_intro.lua", "cl_menu.lua" }) do
    AddCSLuaFile(dossier .. f)
end

include(dossier .. "sh_config.lua")
include(dossier .. "sh_validation.lua")

if SERVER then
    include(dossier .. "sv_personnages.lua")
    include(dossier .. "sv_darkrp.lua")
    include(dossier .. "sv_net.lua")
else
    include(dossier .. "cl_intro.lua")
    include(dossier .. "cl_menu.lua")
end

