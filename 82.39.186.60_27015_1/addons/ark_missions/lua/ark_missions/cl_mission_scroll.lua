-- oink.industries
-- lua source: addons/ark_missions/lua/ark_missions/cl_mission_scroll.lua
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

ARK_MISSIONS = ARK_MISSIONS or {}
ARK_MISSIONS.Client = ARK_MISSIONS.Client or {}

local scrollFrame = nil

function ARK_MISSIONS.Client.ShowMissionScroll(mission_id)
    if IsValid(scrollFrame) then
        scrollFrame:Remove()
        scrollFrame = nil
    end
end

print("[ARK MISSIONS] Interface de parchemin chargée")

