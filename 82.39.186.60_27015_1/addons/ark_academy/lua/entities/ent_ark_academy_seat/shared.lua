-- oink.industries
-- lua source: addons/ark_academy/lua/entities/ent_ark_academy_seat/shared.lua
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
ENT.PrintName = "Place assise (academie)"
ENT.Author    = "Arkaia"
ENT.Category  = "Arkaïa - Académie"
ENT.Spawnable = true
ENT.AdminOnly = true    -- et, en plus, filtre par ARK_ACADEMY.PeutPoser cote serveur

--- L'occupant est REPLIQUE : l'etiquette dit qui est assis, et le rendu de
--- reperage (mode pose) colore la place en consequence, sans un message de plus.
function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "Occupant")
end

