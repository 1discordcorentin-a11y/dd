-- oink.industries
-- lua source: addons/ark_frontier/lua/ark_frontier/sh_frontier_config.lua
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

ARK_MAP = ARK_MAP or ((game.GetMap() == "rp_arkaia_v2") and "rp_arkaia_v2" or "arkaia_v1_1")

ARK_FRONTIER = ARK_FRONTIER or {}
ARK_FRONTIER.Config = {}

ARK_FRONTIER.Config.Servers = {
    [ARK_MAP] = "95.156.225.25:27015",
}

ARK_FRONTIER.Config.TransferDelay = 3
ARK_FRONTIER.Config.CheckInterval = 0.5
ARK_FRONTIER.Config.FadeDuration = 1.5

ARK_FRONTIER.Config.Zones = (ARK_COORDS and ARK_COORDS.FrontierZones) or {}

function ARK_FRONTIER.GetCurrentZones()
    return ARK_FRONTIER.Config.Zones[game.GetMap()] or {}
end

function ARK_FRONTIER.GetTargetServer(target_map)
    return ARK_FRONTIER.Config.Servers[target_map]
end

function ARK_FRONTIER.IsInBox(pos, box)
    if not box or not box.min or not box.max then return false end
    local min = Vector(
        math.min(box.min.x, box.max.x),
        math.min(box.min.y, box.max.y),
        math.min(box.min.z, box.max.z)
    )
    local max = Vector(
        math.max(box.min.x, box.max.x),
        math.max(box.min.y, box.max.y),
        math.max(box.min.z, box.max.z)
    )
    return pos:WithinAABox(min, max)
end

function ARK_FRONTIER.IsInAnySafeZone(pos)
    for _, zone in ipairs(ARK_FRONTIER.GetCurrentZones()) do
        if ARK_FRONTIER.IsInBox(pos, zone.safe_zone) then
            return true, zone
        end
    end
    return false
end

function ARK_FRONTIER.IsInAnyTransferZone(pos)
    for _, zone in ipairs(ARK_FRONTIER.GetCurrentZones()) do
        if zone.transfer_zone and zone.target_map then
            if ARK_FRONTIER.IsInBox(pos, zone.transfer_zone) then
                return true, zone
            end
        end
    end
    return false
end

