-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/jutsu_raiton_arrow/shared.lua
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

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "Fleche Raiton"

ENT.VisualModel      = "models/slayn/arkaia/arkaia_arme_kidomaru_fleche/arkaia_arme_kidomaru_fleche.mdl"
ENT.VisualModelScale = 1

ENT.HitboxScale     = 40
ENT.MaxDistance     = 8000
ENT.Lifetime        = 5
ENT.Damage          = 80
ENT.StunRadius      = 160     -- petite zone de stun
ENT.StunDuration    = 1.2
ENT.ProjectileSpeed = 1800

