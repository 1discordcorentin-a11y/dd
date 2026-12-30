-- oink.industries
-- lua source: addons/ark_classes/lua/ark_classes/jutsus/cl_eclaireur_detection.lua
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

if SERVER then return end

local detectionEndTime = 0

net.Receive("ARK_Class_DetectionActivate", function()
    local duration = net.ReadFloat()
    detectionEndTime = CurTime() + duration

    surface.PlaySound("buttons/button17.wav")

end)

hook.Add("HUDPaint", "ARK_Eclaireur_DetectionESP", function()
    if CurTime() > detectionEndTime then return end
    local remain = math.max(0, math.ceil(detectionEndTime - CurTime()))
    draw.SimpleTextOutlined(
        "Points Faibles: " .. remain .. "s",
        "DermaDefaultBold",
        ScrW() * 0.5,
        ScrH() * 0.82,
        Color(255, 180, 80, 230),
        TEXT_ALIGN_CENTER,
        TEXT_ALIGN_CENTER,
        1,
        Color(0, 0, 0, 200)
    )
end)

