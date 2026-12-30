-- oink.industries
-- lua source: addons/arkaia_mediaboard/lua/entities/sent_mediaboard/shared.lua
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

ENT.Type            = "anim"
ENT.Base            = "base_anim"

ENT.PrintName       = "Media Board"
ENT.Author          = "Arkaia"
ENT.Purpose         = "Ecran sur lequel afficher une image Imgur, une video YouTube, un design Canva ou une page web."
ENT.Instructions    = "Spawn, vise l'ecran et appuie sur E pour ouvrir le menu."
ENT.Category        = "Arkaia"

ENT.Spawnable       = true
ENT.AdminOnly       = false
ENT.RenderGroup     = RENDERGROUP_OPAQUE

function ENT:SetupDataTables()
	self:NetworkVar("Int",    0, "MediaType")
	self:NetworkVar("Int",    1, "Res")
	self:NetworkVar("Int",    2, "MediaVolume")

	self:NetworkVar("Bool",   0, "MediaLoop")
	self:NetworkVar("Bool",   1, "DoubleSided")
	self:NetworkVar("Bool",   2, "MediaPaused")
	self:NetworkVar("Bool",   3, "PublicEdit")

	self:NetworkVar("Float",  0, "MediaStart")

	self:NetworkVar("Entity", 0, "BoardOwner")
end

