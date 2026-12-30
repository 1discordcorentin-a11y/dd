-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_kotoamatsukami.lua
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

if not CLIENT then return end

local Koto = { active = false, startTime = 0, endTime = 0 }

local FADE = 0.6

net.Receive("Ark_KotoamatsukamiTarget", function()
    local dur = net.ReadFloat()
    Koto.active    = true
    Koto.startTime = CurTime()
    Koto.endTime   = CurTime() + dur
end)

hook.Add("HUDShouldDraw", "Ark_KotoamatsukamiHideHUD", function()
    if Koto.active and CurTime() < Koto.endTime then return false end
end)

hook.Add("PostDrawHUD", "Ark_KotoamatsukamiHUD", function()
    -- Un QTE ouvert doit se lire : cet effet attend sa fermeture (voir ARK_FX).
    if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end
    if not Koto.active then return end
    local now = CurTime()
    if now >= Koto.endTime then
        Koto.active = false
        return
    end

    local sinceStart = now - Koto.startTime
    local untilEnd   = Koto.endTime - now
    local alpha = 255
    if sinceStart < FADE then
        alpha = math.Clamp(sinceStart / FADE, 0, 1) * 255
    elseif untilEnd < FADE then
        alpha = math.Clamp(untilEnd / FADE, 0, 1) * 255
    end

    surface.SetDrawColor(0, 0, 0, alpha)
    surface.DrawRect(0, 0, ScrW(), ScrH())

    draw.SimpleText(
        "Le Kotoamatsukami vous a plongé dans un genjutsu",
        "ARK_BlackScreen_Text",
        ScrW() * 0.5, ScrH() * 0.5,
        Color(220, 25, 25, alpha),
        TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
    )
end)

