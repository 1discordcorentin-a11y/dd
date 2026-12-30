-- oink.industries
-- lua source: addons/ark_forge/lua/entities/ark_forge/shared.lua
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
ENT.PrintName = "Forge"
ENT.Author = "Arkaïa"
--  MISE DE COTE : elle n'est plus posable depuis le menu Q.
--
--  Le moteur charge cette fiche tout seul — `lua/entities/` est balaye avant
--  tout chargeur — donc couper l'alimentation dans `ark_forge_load.lua` ne
--  suffisait pas : l'ancienne forge serait restee dans le menu, prete a etre
--  posee, et son ecran n'aurait plus repondu.
--
--  La classe existe donc toujours (une entite deja posee ne devient pas un
--  fantome), mais plus personne n'en pose de nouvelle.
ENT.Spawnable = false
ENT.Category = "Arkaïa - Forge"

function ENT:SetupDataTables()
end

