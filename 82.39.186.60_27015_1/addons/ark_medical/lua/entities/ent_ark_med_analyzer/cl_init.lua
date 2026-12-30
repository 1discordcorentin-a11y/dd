-- oink.industries
-- lua source: addons/ark_medical/lua/entities/ent_ark_med_analyzer/cl_init.lua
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

include("shared.lua")

-- Étiquette par ARK_LABEL3D : le même rendu que les coffres et les objets au
-- sol (badge E, verbe, titre). Priorité 120 : devant les objets au sol (200),
-- derrière les coffres (100).

local PORTEE = 320

function ENT:Initialize()
end

function ENT:Draw()
    self:DrawModel()
end

local function Inscrire()
    if not ARK_LABEL3D then return end

    ARK_LABEL3D.RegisterEntityClass("ent_ark_med_analyzer", 120, PORTEE, function(_, tOut)
        tOut.titre  = "Analyseur sanguin"
        tOut.sous   = "Laboratoire de l'hopital"
        tOut.touche = "E"
        tOut.verbe  = "Analyser"
        return true
    end)
end

-- Au demarrage la bibliotheque n'existe pas encore : on attend InitPostEntity.
-- En rechargement a chaud, InitPostEntity ne refirera jamais : on inscrit tout
-- de suite (RegisterEntityClass REMPLACE la couche, pas de doublon).
hook.Add("InitPostEntity", "ArkMedAnalyzer_Label3D", Inscrire)
if ARK_LABEL3D then Inscrire() end

