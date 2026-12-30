-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/entities/ent_ark_zone_papillon/shared.lua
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

-- Le jardin de la Zone Papillon : une entite sans corps, posee au centre. Elle ne porte que les heures et la taille ;
-- le serveur y fait passer la logique (Z.Passage), le client y accroche le rendu (cl_zone_papillon.lua).
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Zone Papillon"
ENT.Spawnable = false
ENT.AdminOnly = true

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "Lanceur")
    self:NetworkVar("Float", 0, "Debut")
    self:NetworkVar("Float", 1, "Fin")       -- les effets de jeu s'arretent, le jardin rentre
    self:NetworkVar("Float", 2, "Rayon")
    self:NetworkVar("Bool", 0, "Brule")      -- un Katon l'a touche
end

