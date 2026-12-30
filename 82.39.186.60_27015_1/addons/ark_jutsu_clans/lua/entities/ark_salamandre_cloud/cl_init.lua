-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/ark_salamandre_cloud/cl_init.lua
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

-- Le message reseau Ark_SalamandreCloud_Toggle et l'amorce differee ont ete
-- RETIRES : ils faisaient double emploi avec la NetworkVar IsActive, deja
-- repliquee. Les deux se declenchaient a 50 ms d'intervalle et chacun detruisait
-- puis recreait le systeme de particules — un cycle create/destroy/create inutile
-- par nuage et par client. Le sondage de shared.lua est desormais seul maitre,
-- et il ajoute le cull distance qui manquait.

function ENT:OnRemove()
    if IsValid(self.Particle) then
        self.Particle:StopEmissionAndDestroyImmediately()
        self.Particle = nil
    end
end

function ENT:Draw()
end

