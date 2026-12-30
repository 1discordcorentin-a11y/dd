-- oink.industries
-- lua source: addons/ark_police/lua/entities/ark_police_cell_konoha/shared.lua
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

ENT.Type           = "anim"
ENT.Base           = "base_anim"
ENT.PrintName      = "Cellule Keisatsu — Konoha"
ENT.Author         = "Arkaïa"
ENT.Category       = "Arkaïa - Village"
ENT.Spawnable      = true
ENT.AdminSpawnable = true

ENT.PoliceFaction  = "Konoha"

function ENT:GetPoliceFaction()
    return self.PoliceFaction
end

