-- oink.industries
-- lua source: addons/lp_hud/lua/lp_hud/sh_retraits.lua
--[[-------------------------------------------------------------------------
    LP HUD : entités retirées de la vente (partagé, 2.3.6, 05/11/2026)
    Config.F4.EntitesRetirees = { ["Nom au F4"] = true } : l'entrée DarkRP est neutralisée des deux côtés
    (réservée à personne + vérification qui échoue) : invisible au F4 et refusée par le serveur même si un joueur
    tape la commande d'achat à la main. Ne modifie pas l'addon qui a créé l'entité.
---------------------------------------------------------------------------]]
local function retirer()
    local liste = LPHud.Config and LPHud.Config.F4 and LPHud.Config.F4.EntitesRetirees or {}
    local n = 0
    for _, e in ipairs(DarkRPEntities or {}) do
        if liste[e.name] and not e.LPRetiree then
            e.LPRetiree = true
            e.allowed = {}
            e.customCheck = function() return false end
            e.CustomCheckFailMsg = "Cet objet n'est pas en vente."
            n = n + 1
        end
    end
    if SERVER and n > 0 then print("[LP HUD] " .. n .. " entité(s) retirée(s) de la vente") end
end
-- après les addons qui créent leurs entités (Initialize + délai), et au rechargement
hook.Add("Initialize", "LPHud.Retraits", function() timer.Simple(3, retirer) end)
hook.Add("OnReloaded", "LPHud.Retraits", function() timer.Simple(3, retirer) end)

