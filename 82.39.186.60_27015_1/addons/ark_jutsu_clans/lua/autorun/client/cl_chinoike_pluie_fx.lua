-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/client/cl_chinoike_pluie_fx.lua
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

local FX = {}
FX.active = false
FX.endTime = 0

local overlayMat = Material("slayn/arkaia/arkaia_chinoike/blood_drops.png")

net.Receive("CHINOIKE_BOOMERANG_FX", function()
    FX.active = true
    FX.endTime = CurTime() + 0.4
end)

net.Receive("CHINOIKE_BOOMERANG_OVERLAY", function()
    FX.active = true
    FX.endTime = CurTime() + 0.9
end)

hook.Add("HUDPaint", "Chinoike_BoomerangFX", function()
    -- Un QTE ouvert doit se lire : cet effet attend sa fermeture (voir ARK_FX).
    if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end
    if not FX.active then return end
    if CurTime() > FX.endTime then FX.active = false return end

    surface.SetMaterial(overlayMat)
    surface.SetDrawColor(255,255,255,200)
    surface.DrawTexturedRect(0,0,ScrW(),ScrH())
end)

