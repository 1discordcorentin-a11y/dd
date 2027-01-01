-- oink.industries
-- lua source: addons/lp_economie/lua/autorun/lp_economie_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_economie v2 — liaison avec la banque Blue's ATM (lp_blueatm)
    La banque elle-même (distributeurs, comptes, virements, comptes de groupe)
    est l'addon lp_blueatm (Blue's ATM adapté : un compte par personnage).
    lp_economie fournit :
      - l'API LPBanque utilisée par les autres addons (amendes de lp_police,
        fiche du panneau staff de lp_moderation, futur téléphone)
      - la page « Économie » du panneau staff (argent en poche et en banque)
    Dépendances : DarkRP, lp_core, lp_personnages, lp_blueatm (+ !!!cb-lib) ; interface : lp_hud.
---------------------------------------------------------------------------]]
if not LPCore then
    ErrorNoHalt("[LP:economie] lp_core est introuvable : installe l'addon lp_core.\n")
    return
end

LPBanque = LPBanque or {}
LPBanque.Version = "2.3.0"

local base = "lp_economie/"
local partages = { "sh_config.lua" }
local clients  = { "cl_ui.lua", "cl_staff.lua" }
local serveurs = { "sv_banque.lua", "sv_staff.lua", "sv_remise_zero.lua" }

for _, f in ipairs(partages) do AddCSLuaFile(base .. f) include(base .. f) end
for _, f in ipairs(clients) do AddCSLuaFile(base .. f) end
if SERVER then
    for _, f in ipairs(serveurs) do include(base .. f) end
else
    for _, f in ipairs(clients) do include(base .. f) end
end

