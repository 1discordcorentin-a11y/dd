-- oink.industries
-- lua source: addons/lp_bus/lua/autorun/lp_bus_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : chauffeur de bus (lp_bus) — 29/10/2026
    Le chauffeur sort le bus au garage de service « bus » (lp_garage 1.7.5), puis fait sa tournée : les arrêts posés par le
    staff s'enchaînent dans l'ordre ; à chaque arrêt marqué (bus à l'arrêt quelques secondes dans la zone), il est payé,
    plus un bonus par passager à bord et un bonus de fin de tournée.
    Conception : claude/conception_bus.md. Dépend de : lp_core (base), lp_hud (affichage), Glide (bus).
    1.0.1 : « lp_bus » se charge AVANT « lp_core » et « lp_hud » (ordre alphabétique) → serveur et client chargés une fois
    ces addons présents (PostGamemodeLoaded / Initialize), comme lp_armurier.
---------------------------------------------------------------------------]]
LPBus = LPBus or {}
LPBus.Version = "1.0.3"

local d = "lp_bus/"
AddCSLuaFile(d .. "sh_config.lua")
AddCSLuaFile(d .. "cl_bus.lua")
include(d .. "sh_config.lua")

if SERVER then
    -- lp_core se connecte à la base à PostGamemodeLoaded (connexion asynchrone) : nos migrations sont déclarées avant.
    local function chargerServeur()
        if LPBus.ServeurCharge then return end
        if not LPCore or not LPCore.DB then
            ErrorNoHalt("[LP:bus] lp_core est introuvable : le métier de chauffeur de bus est désactivé.\n")
            return
        end
        LPBus.ServeurCharge = true
        include(d .. "sv_bus.lua")
    end
    if LPCore and LPCore.DB then chargerServeur()
    else
        hook.Add("PostGamemodeLoaded", "LPBus.Serveur", chargerServeur)
        hook.Add("Initialize", "LPBus.Serveur", chargerServeur)
    end
else
    local function chargerClient()
        if LPBus.ClientCharge then return end
        LPBus.ClientCharge = true
        include(d .. "cl_bus.lua")
    end
    if LPHud then chargerClient() else hook.Add("Initialize", "LPBus.Client", chargerClient) end
end

