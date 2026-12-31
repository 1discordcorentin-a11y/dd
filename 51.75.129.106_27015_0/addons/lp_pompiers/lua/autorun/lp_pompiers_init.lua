-- oink.industries
-- lua source: addons/lp_pompiers/lua/autorun/lp_pompiers_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_pompiers — carrière, tablette et radio des sapeurs-pompiers (27/10/2026)
      - carrière : 13 grades (SAP2 → COL), TOUS attribués par promotion ; spécialité « médecin »
        (1.2.0, 06/12 : le médecin garde son grade de sapeur-pompier) ; mise à pied ; temps de service affiché ;
      - tablette (menu C « Tablette pompiers », lp_pompiers_tablette) : tableau de bord,
        interventions (appels 18 du téléphone maison), effectifs, radio ;
      - radio pompiers séparée de celle de la police (bande 200.0 → 299.9) ; mêmes touches que
        la radio police (lp_radio_parler / lp_radio_couper), puisqu'on n'a jamais les deux à la fois ;
      - pastille de grade (HUD) et annonces de carrière.
    Dépendances : DarkRP, lp_core, lp_hud. Facultatives : lp_personnages (noms), lp_telephone (appels 18),
    ULX (permission lp_pompiers_gerer).
---------------------------------------------------------------------------]]
LPPompiers = LPPompiers or {}
LPPompiers.Version = "1.2.0"

local base = "lp_pompiers/"
local partages = { "sh_config.lua", "sh_base.lua" }
local clients = { "cl_ui.lua", "cl_carriere.lua", "cl_tablette.lua", "cl_radio.lua", "cl_hud.lua" }
local serveurs = { "sv_base.lua", "sv_agents.lua", "sv_tablette.lua", "sv_radio.lua" }

for _, f in ipairs(partages) do AddCSLuaFile(base .. f) include(base .. f) end

if SERVER then
    for _, f in ipairs(clients) do AddCSLuaFile(base .. f) end
    local function charger()
        if LPPompiers.ServeurCharge then return end
        if not LPCore or not LPCore.DB then
            ErrorNoHalt("[lp_pompiers] lp_core est introuvable : carrière et tablette des pompiers désactivées.\n")
            return
        end
        LPPompiers.ServeurCharge = true
        for _, f in ipairs(serveurs) do include(base .. f) end
    end
    if LPCore and LPCore.DB then charger() else hook.Add("Initialize", "LPPompiers.Serveur", charger) end
else
    for _, f in ipairs(clients) do include(base .. f) end
end

