-- oink.industries
-- lua source: addons/lp_organisations/lua/autorun/lp_organisations_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : organisations criminelles (lp_organisations)
    Un joueur crée depuis son téléphone (appli « Réseau ») une organisation avec ses amis : grades sur mesure,
    caisse, influence et classement public, points de deal à prendre, alliances et guerres, saisons.
    Conception : claude/conception_organisations.md (29/10/2026).
    Dépend de : lp_core (base), lp_personnages (personnage actif), lp_telephone 1.6.1+ (appli), lp_hud (dessin).
    Facultatif : lp_police (écrou, menottes, effectif), lp_illegal (taxe des points, ventes), lp_inventaire
    (lots d'armes), lp_payday, lp_convoyeur, lp_bijouterie, lp_magasin, lp_gofast, lp_vol (influence).
---------------------------------------------------------------------------]]
if not LPCore then
    ErrorNoHalt("[LP:organisations] lp_core est introuvable : installe l'addon lp_core.\n")
    return
end

LPOrg = LPOrg or {}
LPOrg.Version = "1.3.4"   -- 10/12 : armes FA:S comptées pour la prise des drapeaux ; lots de saison en FA:S

local d = "lp_organisations/"
local partage = { "sh_config.lua", "sh_org.lua" }
local client = { "cl_org.lua", "cl_appli.lua" }
local serveur = { "sv_donnees.lua", "sv_org.lua", "sv_caisse.lua", "sv_influence.lua", "sv_points.lua", "sv_guerres.lua",
    "sv_saisons.lua", "sv_reseau.lua", "sv_staff.lua" }

for _, f in ipairs(partage) do AddCSLuaFile(d .. f) end
for _, f in ipairs(client) do AddCSLuaFile(d .. f) end
for _, f in ipairs(partage) do include(d .. f) end

if SERVER then
    for _, f in ipairs(serveur) do include(d .. f) end
else
    for _, f in ipairs(client) do include(d .. f) end
end

