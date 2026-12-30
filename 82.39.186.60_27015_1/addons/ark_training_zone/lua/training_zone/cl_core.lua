-- oink.industries
-- lua source: addons/ark_training_zone/lua/training_zone/cl_core.lua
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

local drawZones = CreateClientConVar("ark_training_debug", "0", true, false)

net.Receive("Ark_Training_ResetCooldowns", function()
    if ARK_COMBAT then
        ARK_COMBAT.Cooldowns = {}
    end
end)

hook.Add("HUDPaint", "ARK_Training_ZoneIndicator", function()
    if drawZones:GetInt() == 0 then return end

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

end)

print("[ARK] Système de Zone d'Entraînement (Client Sécurisé) chargé !")

