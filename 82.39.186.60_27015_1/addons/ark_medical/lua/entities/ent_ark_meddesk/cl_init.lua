-- oink.industries
-- lua source: addons/ark_medical/lua/entities/ent_ark_meddesk/cl_init.lua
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

-- Le bureau passe par ARK_LABEL3D, comme le lit, la perche, l'analyseur, les
-- coffres et les objets au sol. Il dessinait sa propre boîte 3D2D avec sa
-- propre police et sa propre portée : un panneau de plus qui ne ressemblait à
-- aucun autre, et qui ignorait l'arbitrage du badge « E ».
--
-- Priorité 110, comme le lit : ce sont deux meubles, jamais à portée l'un de
-- l'autre dans une salle bien posée.

local PORTEE = 300

function ENT:Initialize()
end

function ENT:Draw()
    self:DrawModel()
end

local function Inscrire()
    if not ARK_LABEL3D then return end

    ARK_LABEL3D.RegisterEntityClass("ent_ark_meddesk", 110, PORTEE, function(_, tOut)
        tOut.titre  = "Direction de l'hopital"
        tOut.sous   = "Personnel, tarifs, pharmacie, registre"
        tOut.touche = "E"
        tOut.verbe  = "Ouvrir"
        return true
    end)
end

hook.Add("InitPostEntity", "ArkMedDesk_Label3D", Inscrire)
if ARK_LABEL3D then Inscrire() end

