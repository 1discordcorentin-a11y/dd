-- oink.industries
-- lua source: addons/ark_academy/lua/entities/ent_ark_academy_registry/shared.lua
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
ENT.PrintName = "Tableau d'inscription (academie)"
ENT.Author    = "Arkaia"
ENT.Category  = "Arkaïa - Académie"
ENT.Spawnable = true
ENT.AdminOnly = true    -- et, en plus, filtre par ARK_ACADEMY.PeutPoser cote serveur

--- L'affiche se dessine ENTIEREMENT depuis l'etat replique : intitule, matiere,
--- instructeur, effectif. Un eleve qui arrive en cours de route lit la meme
--- chose que les autres, sans qu'on lui envoie quoi que ce soit.
function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "Salle")        -- nom de la salle, affiche en entete
    self:NetworkVar("String", 1, "Matiere")      -- id de la matiere en cours ("" = salle libre)
    self:NetworkVar("String", 2, "Titre")        -- intitule affiche
    self:NetworkVar("String", 3, "Village")      -- academie proprietaire ("" = ouverte a tous)
    -- Le NOM de l'instructeur, pas son entite. Une session survit a une
    -- reconnexion (elle est indexee par personnage) ; une reference d'entite,
    -- non. Repliquer l'entite faisait retomber l'affiche sur « aucun cours » des
    -- que le joueur n'etait pas resolvable a l'instant du rafraichissement.
    self:NetworkVar("String", 4, "Instructeur")
    self:NetworkVar("Int",    0, "Effectif")     -- inscrits
    self:NetworkVar("Float",  0, "Largeur")
    self:NetworkVar("Float",  1, "Hauteur")
end

--- Le panneau d'affichage de l'academie.
---
--- MESURE SUR LE FICHIER : le modele fait 1,4 d'epaisseur sur X, 48 de large sur
--- Y et 32 de haut sur Z, et son origine est EN BAS. L'affiche se peint donc sur
--- sa face avant, centree a mi-hauteur — pas sur l'origine de l'entite, qui est
--- au ras du sol du panneau.
ENT.MODELE   = "models/slayn/arkaia/arkaia_messageboard/arkaia_messageboard.mdl"
ENT.FACE_X   = 1.6    -- l'epaisseur du panneau, plus un cheveu
ENT.FACE_Z   = 16     -- la mi-hauteur du modele
ENT.FACE_W   = 44     -- la surface utile, un peu en retrait du cadre
ENT.FACE_H   = 27

--- Dimensions utiles, bornees. Une affiche a zero de cote ne se voit pas et ne
--- se corrige plus : on garde un minimum.
function ENT:Dimensions()
    return math.Clamp(self:GetLargeur(), 16, 260),
           math.Clamp(self:GetHauteur(), 16, 260)
end

--- Un cours tourne-t-il dans cette salle ?
---
--- La matiere fait foi, et elle seule : elle n'est posee qu'a l'ouverture et
--- effacee a la cloture. Y ajouter une condition sur l'instructeur, c'etait
--- faire disparaitre le cours de l'affiche a chaque fois qu'on ne savait pas
--- resoudre son entite.
function ENT:EnCours()
    return self:GetMatiere() ~= ""
end

