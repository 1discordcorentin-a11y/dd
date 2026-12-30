-- oink.industries
-- lua source: addons/ark_chat/lua/scb/sh_chatbox.lua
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

if SCB_LOADED then return end

local scb = scb

local PLAYER = FindMetaTable("Player")
function PLAYER:IsTyping()
	return self:GetNWBool("SCB.IsTyping", false)
end

function PLAYER:SCB_GetTag()
	local tags = scb.tags
	return tags[self:SteamID()] or tags[self:SteamID64()] or tags[self:GetUserGroup()] or false
end

local permissions = scb.config.permissions

-- SANS JOUEUR, SEULS LES DROITS OUVERTS A TOUS.
--
-- Un joueur absent valait tous les droits. Or le chat RP arrive par
-- chat.AddText, en lignes qui n'ont pas de joueur : n'importe qui y ecrivait
-- en clignotant (reserve aux superadmins), en couleur ou en arc-en-ciel
-- (staff et VIP), jusque dans les annonces a tout le serveur, de quoi imiter
-- un message du staff. Les textes de confiance (tags, console, exemples du
-- menu) le disent desormais eux-memes, ligne par ligne (scb_chat_line.lua).
function scb.has_permission(ply, permission)
	permission = permissions[permission]
	if not permission then return false end
	if permission[1] then return true end
	if not IsValid(ply) then return false end

	return permission[ply:GetUserGroup()] or permission[ply:SteamID()] or permission[ply:SteamID64()] or false
end

