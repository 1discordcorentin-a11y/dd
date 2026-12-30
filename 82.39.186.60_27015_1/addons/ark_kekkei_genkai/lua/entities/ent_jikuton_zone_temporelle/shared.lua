-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/entities/ent_jikuton_zone_temporelle/shared.lua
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
-- base_anim OBLIGATOIRE pour une entite qui affiche un modele : base_entity ne
-- fournit pas l'infrastructure de rendu (lecon du dome de barriere).
ENT.Base      = "base_anim"
ENT.PrintName = "Jikuton — Dilatation Temporelle"
ENT.Spawnable = false

-- TRANSLUCENT et jamais BOTH : avec BOTH, la passe opaque peut consommer la
-- frame la premiere et la passe translucide ne dessine plus rien (meme lecon).
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "Caster")
    self:NetworkVar("Float",  0, "TimeFactor")   -- vitesse du temps dans la bulle (0-1)
    self:NetworkVar("Float",  1, "ZoneRadius")   -- rayon d'effet, en unites
    self:NetworkVar("Float",  2, "EndsAt")       -- CurTime de fin (horloge client)
    self:NetworkVar("Float",  3, "DomeAlpha")    -- opacite du dome (panel)
    self:NetworkVar("Float",  4, "ClockScale")   -- taille de l'horloge (panel)
end

