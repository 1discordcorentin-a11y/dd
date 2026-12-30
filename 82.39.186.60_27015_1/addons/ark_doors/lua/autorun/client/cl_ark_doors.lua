-- oink.industries
-- lua source: addons/ark_doors/lua/autorun/client/cl_ark_doors.lua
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

-- ───────────────────────────────────────────────────────────────

-- ───────────────────────────────────────────────────────────────

local SND = ARK_DOORS and ARK_DOORS.Config and ARK_DOORS.Config.Sound or "ark_door_open_close.wav"

local iFadeUntil = 0
local iFadeAlpha = 0
local sText = ""

surface.CreateFont("ARK_DoorText", {
    font = "Chinese Rocks Rg", size = 38, weight = 500, antialias = true, extended = true,
})

net.Receive("ARK_Doors_UseDoor", function()
    sText = net.ReadString()
    iFadeUntil = CurTime() + (ARK_DOORS.Config.FadeTime + 1.0)
    surface.PlaySound(SND)
end)

hook.Add("HUDPaint", "ARK_Doors_FadeOverlay", function()
    local iLeft = iFadeUntil - CurTime()
    -- Monte a fond tant qu'il reste > 1s, redescend a la fin.
    local target = (iLeft > 1) and 255 or 0
    iFadeAlpha = Lerp(FrameTime() * 5, iFadeAlpha, target)

    if iFadeAlpha < 1 then return end

    surface.SetDrawColor(0, 0, 0, iFadeAlpha)
    surface.DrawRect(0, 0, ScrW(), ScrH())

    if sText ~= "" then
        draw.SimpleText(sText, "ARK_DoorText", ScrW() / 2, ScrH() / 2,
            Color(255, 255, 255, iFadeAlpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end)

