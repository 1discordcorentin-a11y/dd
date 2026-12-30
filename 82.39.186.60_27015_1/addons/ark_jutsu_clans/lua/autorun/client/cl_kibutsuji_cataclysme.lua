-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/client/cl_kibutsuji_cataclysme.lua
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

net.Receive("ARK_KibutsujiCataclysme_ImpactFrame", function()
    local pos = net.ReadVector()
    local range = math.max(0, net.ReadFloat() or 0)
    if range <= 0 then return end

    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then return end

    if lp:GetPos():DistToSqr(pos) > range * range then return end

    if ArkEA_TriggerBwImpactFrame then
        local frames = tonumber(ARK_EA_TIMECODE_BW_FRAMES) or 12
        ArkEA_TriggerBwImpactFrame(frames)
    end
end)

