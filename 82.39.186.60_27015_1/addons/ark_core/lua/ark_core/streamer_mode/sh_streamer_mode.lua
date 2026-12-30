-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/streamer_mode/sh_streamer_mode.lua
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

-- Hébergé par arkaia-community.com
-- ───────────────────────────────────────────────────────────────
-- Mode Streamer : filtre tout le bruit non-RP pour les joueurs qui
-- streament (XP, salaire, pub Discord, notifs staff, tickets, HRP).
-- Active depuis le Q menu si le joueur a un niveau streamer set par
-- le staff via /setstreamer (cf. sam/modules/ark_sam_streamer.lua).
-- ───────────────────────────────────────────────────────────────

ARK_STREAMER = ARK_STREAMER or {}

ARK_STREAMER.NW_MODE  = "Ark_StreamerMode"
ARK_STREAMER.NW_LEVEL = "Ark_StreamerLevel"

function ARK_STREAMER.HasAccess(ply)
    if not IsValid(ply) then return false end
    return (ply:GetNWInt(ARK_STREAMER.NW_LEVEL, 0) or 0) >= 1
end

function ARK_STREAMER.IsActive(ply)
    if not IsValid(ply) then return false end
    return ply:GetNWBool(ARK_STREAMER.NW_MODE, false)
end

