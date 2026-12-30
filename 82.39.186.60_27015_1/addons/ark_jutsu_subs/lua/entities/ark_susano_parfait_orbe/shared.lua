-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ark_susano_parfait_orbe/shared.lua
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
ENT.PrintName = "Orbe du Susanoo Parfait"

-- Modèle invisible : l'orbe EST la particule. Le cube sert seulement de
-- support physique et de repère de position, il n'est jamais dessiné.
ENT.Model = "models/hunter/blocks/cube025x025x025.mdl"

ENT.PFX_ORB    = "arkaia_rasenmika_susanoo_green_blue"
ENT.PFX_IMPACT = "arkaia_blue_groundburn"

if SERVER then
    util.PrecacheModel(ENT.Model)
end

