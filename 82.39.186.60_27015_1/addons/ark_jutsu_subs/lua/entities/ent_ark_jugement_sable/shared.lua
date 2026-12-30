-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ent_ark_jugement_sable/shared.lua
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

-- Le Jugement de Sable : une entite sans corps posee au sol, sous le lanceur. Elle ne porte que les heures et les tailles ;
-- le serveur y fait passer la logique (J.Passage), le client y accroche le rendu (cl_jugement_sable.lua).
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Jugement de Sable"
ENT.Spawnable = false
ENT.AdminOnly = true

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "Lanceur")
    self:NetworkVar("Float", 0, "Debut")          -- les pieds quittent le sol
    self:NetworkVar("Float", 1, "Annonce")
    self:NetworkVar("Float", 2, "Compression")
    self:NetworkVar("Float", 3, "Rayon")
    self:NetworkVar("Float", 4, "RayonExplosion")
    self:NetworkVar("Float", 5, "Coupe")          -- heure d'arret avant la fin (0 : va au bout)
    self:NetworkVar("Float", 6, "Hauteur")        -- hauteur du vol : le ciel libre au-dessus du depart, bornee
    self:NetworkVar("Vector", 0, "Arrivee")       -- place ou le lanceur se repose
end

