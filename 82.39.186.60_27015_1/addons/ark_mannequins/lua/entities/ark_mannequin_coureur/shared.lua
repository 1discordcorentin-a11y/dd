-- oink.industries
-- lua source: addons/ark_mannequins/lua/entities/ark_mannequin_coureur/shared.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- Mannequin d'entrainement coureur : le fixe, plus une course en aller-retour
-- sur une ligne droite. Tout le reste (compteur de degats, reactions, contrat de
-- cible) vient de ark_mannequin_fixe.
-- Fichier d'entite : un redemarrage du serveur est necessaire a chaque
-- modification.

-- Un PNJ comme le fixe (voir son shared.lua) : le type est repete ici parce
-- que le moteur le lit sur la classe elle-meme.
ENT.Type           = "ai"
ENT.Base           = "ark_mannequin_fixe"
ENT.PrintName      = "Mannequin coureur"
ENT.Author         = "Arkaia"
ENT.Spawnable      = true
ENT.Category       = "Arkaïa - Entraînement"
ENT.AdminOnly      = false   -- la regle du serveur (staff) et la permission entity_spawner decident

