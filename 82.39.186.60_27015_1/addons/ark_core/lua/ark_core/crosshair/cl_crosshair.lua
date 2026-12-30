-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/crosshair/cl_crosshair.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

hook.Add("HUDPaint", "CustomCrosshair", function()
    if _G.ARK_CINEMA_ACTIVE or not _G.ARK_COMBAT_MODE_ACTIVE then return end

    local x, y = ScrW() / 2, ScrH() / 2
    local size = 3

    surface.SetDrawColor(0, 0, 0, 150)
    surface.DrawRect(x - size / 2 - 1, y - size / 2 - 1, size + 2, size + 2)

    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawRect(x - (size / 2), y - (size / 2), size, size)
end)

hook.Add("HUDShouldDraw", "HideDefaultCrosshair", function(name)
    if name == "CHudCrosshair" then return false end
end)

