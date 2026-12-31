-- oink.industries
-- lua source: addons/lp_telephone/lua/autorun/lp_telephone_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : téléphone (lp_telephone) — lot A
    Les données vivent DANS le téléphone (numéro, contacts, messages, réglages),
    pas dans le personnage qui le porte.
    Dépend de : lp_core (base de données), lp_personnages (personnage actif),
    lp_hud (polices, couleurs, notifications). Facultatif : lp_police (menottes, cellule).
    Contenu : pack Workshop « Liberty Paris - Téléphone » (modèle, textures, sons).
---------------------------------------------------------------------------]]
if not LPCore then
    ErrorNoHalt("[LP:telephone] lp_core est introuvable : installe l'addon lp_core.\n")
    return
end

LPTel = LPTel or {}
LPTel.Version = "1.7.3"   -- 29/12 : appels 17 reçus par TN750, sinon par le plus haut gradé en service (lp_police 1.22.0)

local d = "lp_telephone/"
local partage = { "sh_config.lua", "sh_base.lua" }
local client = { "cl_base.lua", "cl_ui.lua", "cl_ecrans.lua", "cl_appels.lua", "cl_urgences.lua", "cl_ville.lua", "cl_main.lua", "cl_photos.lua", "cl_sonneries.lua" }
local serveur = { "sv_donnees.lua", "sv_telephones.lua", "sv_messages.lua", "sv_reseau.lua", "sv_appels.lua", "sv_urgences.lua", "sv_annonces.lua", "sv_gps.lua", "sv_photos.lua" }

for _, f in ipairs(partage) do AddCSLuaFile(d .. f) end
for _, f in ipairs(client) do AddCSLuaFile(d .. f) end
for _, f in ipairs(partage) do include(d .. f) end

if SERVER then
    for _, sonnerie in ipairs(LPTel.Config.Sonneries) do
        if sonnerie.incluse then resource.AddFile("sound/" .. sonnerie.son) end
    end
    for _, f in ipairs(serveur) do include(d .. f) end
else
    for _, f in ipairs(client) do include(d .. f) end
end

