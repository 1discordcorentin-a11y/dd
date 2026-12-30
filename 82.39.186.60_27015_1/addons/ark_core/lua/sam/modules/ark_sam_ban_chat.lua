-- oink.industries
-- lua source: addons/ark_core/lua/sam/modules/ark_sam_ban_chat.lua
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
-- Module desactive : le hook SAM.BannedSteamID re-fire a chaque
-- tentative de reconnexion d'un joueur deja banni -> spam dans le
-- chat de tous les joueurs. Retire pour eviter le spam.
-- Remplace le 24/10/2026 par ARK_AnnoncerSanction
-- (ark_core/commandc/sv_chat.lua) : SAM.BannedPlayer seulement.
-- ───────────────────────────────────────────────────────────────

if SAM_LOADED then return end

-- Cleanup des hooks au cas ou le module aurait deja registre avant
-- ce reload (hot lua_refresh).
hook.Remove("SAM.BannedPlayer",   "ARK_BanChat_Online")
hook.Remove("SAM.BannedSteamID",  "ARK_BanChat_Offline")
hook.Remove("SAM.UnbannedSteamID","ARK_BanChat_Unban")

