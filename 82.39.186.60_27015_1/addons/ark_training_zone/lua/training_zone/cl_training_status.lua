-- oink.industries
-- lua source: addons/ark_training_zone/lua/training_zone/cl_training_status.lua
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

_G.ARK_ClientTrainingClosed = false

-- Etat PAR TERRAIN : [nom] = true si ferme. Alimente le bureau des Kages, qui
-- doit afficher chaque terrain separement et pouvoir en fermer un sur deux.
-- Le booleen global ci-dessus reste, d'autres affichages s'en servent.
_G.ARK_ClientTrainingZones = _G.ARK_ClientTrainingZones or {}

net.Receive("ARK_SendTrainingStatus", function()
    _G.ARK_ClientTrainingClosed = net.ReadBool()

    -- Detail par zone, ajoute apres le booleen : un serveur qui ne l'enverrait
    -- pas (version plus ancienne) laisse simplement la table vide.
    local zones = {}
    local count = net.ReadUInt(8)
    if count then
        for _ = 1, count do
            local name   = net.ReadString()
            local closed = net.ReadBool()
            if name and name ~= "" then zones[name] = closed end
        end
    end
    _G.ARK_ClientTrainingZones = zones

    hook.Run("ARK_TrainingStatusUpdated")
end)

hook.Add("InitPostEntity", "ARK_RequestTrainingStatus_Init", function()
    net.Start("ARK_RequestTrainingStatus")
    net.SendToServer()
end)

