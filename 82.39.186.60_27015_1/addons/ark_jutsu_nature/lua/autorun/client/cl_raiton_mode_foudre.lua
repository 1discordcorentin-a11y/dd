-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/autorun/client/cl_raiton_mode_foudre.lua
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

net.Receive("ARK_RaitonModeFoudre_ActivateFx", function()
    local origin = net.ReadVector()
    local maxDist = net.ReadFloat()
    if maxDist < 1 then maxDist = 1200 end

    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    if lp:GetPos():DistToSqr(origin) > maxDist * maxDist then return end

    local frames = tonumber(ARK_EA_TIMECODE_BW_FRAMES) or 12
    if ArkEA_TriggerBwImpactFrame then
        ArkEA_TriggerBwImpactFrame(frames)
    end
end)

