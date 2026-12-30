-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/entities/jutsu_fuma_shuriken/shared.lua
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
ENT.Base      = "base_gmodentity"
ENT.PrintName = "Shuriken Fuma"

-- 09/12 (FPS) : 1 = un seul modele client garde par shuriken pour son dessin ; 0 = ancien chemin exact (render.Model
-- cree puis supprime un modele client a chaque image). Replique : se regle depuis la console du serveur.
CreateConVar("ark_fuma_shuriken_modele_garde", "1", FCVAR_REPLICATED,
    "1 = shuriken de Fuma dessine avec un modele client garde ; 0 = ancien chemin (un modele cree a chaque image)", 0, 1)

ENT.VisualModel      = "models/slayn/arkaia/arkaia_arme_shuriken_normal_2/arkaia_arme_shuriken_normal_2.mdl"
ENT.VisualModelScale = 1.0

ENT.HitboxScale     = 18
ENT.MaxDistance     = 6000
ENT.Lifetime        = 4
ENT.Damage          = 50
ENT.ProjectileSpeed = 1500

