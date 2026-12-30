-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/carry/sh_carry.lua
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

local PLAYER = FindMetaTable("Player")

function PLAYER:IsCarried()
    return IsValid(self:GetNWEntity("pCarrier"))
end

function PLAYER:IsCarrying()
    return IsValid(self:GetNWEntity("pCarriedPlayer"))
end

