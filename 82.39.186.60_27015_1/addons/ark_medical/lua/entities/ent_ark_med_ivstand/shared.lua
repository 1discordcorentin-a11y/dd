-- oink.industries
-- lua source: addons/ark_medical/lua/entities/ent_ark_med_ivstand/shared.lua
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

ENT.Type      = "anim"
ENT.Base      = "base_anim"
ENT.PrintName = "Perche a perfusion (hopital)"
ENT.Author    = "Arkaia"
ENT.Category  = "Arkaia Medecin"
ENT.Spawnable = true
ENT.AdminOnly = true

--- La poche accrochée : le client la DESSINE et la voit se vider. Tout est
--- répliqué — début et fin de l'écoulement — pour que chacun lise le même
--- niveau sans un seul message réseau de plus.
function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "Groupe")
    self:NetworkVar("String", 1, "Donneur")
    self:NetworkVar("Float",  0, "Debut")
    self:NetworkVar("Float",  1, "Fin")
    self:NetworkVar("Bool",   0, "Rejet")   -- le corps refuse : la poche stoppe
    -- la poche sert plusieurs operations : son niveau, et la pause quand le
    -- patient est plein (ou absent du lit)
    self:NetworkVar("Float",  2, "Niveau")
    self:NetworkVar("Bool",   1, "Pause")
end

--- Part de poche restante, 0..1. Lue par le rendu ET par le serveur.
function ENT:Restant()
    return math.Clamp(self:GetNiveau(), 0, 1)
end

-- Portée de rattachement. Les lits d'une salle sont souvent côte à côte : au
-- delà, la perche irait servir le voisin.
local PORTEE_LIT = 150

--- Le LIT que borde cette perche : le plus proche, occupé ou non.
---
--- Chercher le lit le plus proche QUI A UN PATIENT était le piège : avec deux
--- lits collés, une perche plantée devant un lit vide allait transfuser le
--- blessé d'à côté, sans que personne ne comprenne pourquoi. Une perche sert LE
--- lit qu'elle touche ; si celui-ci est vide, elle ne sert personne.
---
--- PARTAGÉE : le serveur s'en sert pour designer le patient, le client pour
--- afficher a quel lit la perche est rattachee.
function ENT:Lit()
    local best, bestD
    for _, e in ipairs(ents.FindInSphere(self:GetPos(), PORTEE_LIT)) do
        if e:GetClass() == "ent_ark_medbed" then
            local d = self:GetPos():DistToSqr(e:GetPos())
            if not bestD or d < bestD then best, bestD = e, d end
        end
    end
    return best
end

