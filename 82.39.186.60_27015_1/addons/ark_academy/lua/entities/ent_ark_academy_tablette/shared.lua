-- oink.industries
-- lua source: addons/ark_academy/lua/entities/ent_ark_academy_tablette/shared.lua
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
ENT.PrintName = "Tablette d'eleve (academie)"
ENT.Author    = "Arkaia"
ENT.Category  = "Arkaïa - Académie"
ENT.Spawnable = true
ENT.AdminOnly = true    -- et, en plus, filtre par ARK_ACADEMY.PeutPoser cote serveur

--- LA TABLETTE — ce sur quoi l'eleve repond, pose devant sa place.
---
--- Contrairement au reste du mobilier de l'academie, celle-ci est VISIBLE : un
--- eleve doit voir qu'il y a quelque chose devant lui, sinon il ne cherchera
--- jamais a appuyer dessus. C'est aussi ce qui permet de la poser sur un
--- pupitre nu, sans dependre du decor.
ENT.MODELE = "models/props_lab/clipboard.mdl"

--- Etat REPLIQUE : de quoi dessiner l'etiquette et l'icone au-dessus sans
--- interroger le serveur. Le CONTENU des questions, lui, ne circule que vers
--- ceux qui y ont droit — il n'a rien a faire dans une variable repliquee que
--- tout le monde peut lire.
function ENT:SetupDataTables()
    -- 0 = rien en cours, 1 = une activite est ouverte, 2 = examen en cours
    self:NetworkVar("Int", 0, "Mode")
    -- Le joueur assis a cette place, pour savoir a qui elle appartient.
    self:NetworkVar("Entity", 0, "Eleve")
end

function ENT:EstActive() return self:GetMode() > 0 end
function ENT:EstExamen() return self:GetMode() == 2 end

