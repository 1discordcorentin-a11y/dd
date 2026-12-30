-- oink.industries
-- lua source: addons/ark_academy/lua/entities/ent_ark_academy_desk_direction/shared.lua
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
ENT.PrintName = "Bureau du directeur (academie)"
ENT.Author    = "Arkaia"
ENT.Category  = "Arkaïa - Académie"
ENT.Spawnable = true
ENT.AdminOnly = true

-- CETTE CLASSE N'EXISTE JAMAIS EN JEU. Elle n'est qu'une ENTRÉE DE MENU : sa
-- `SpawnFunction` pose un `ent_ark_academy_desk` ordinaire, réglé en
-- « direction ». Sans elle, le menu de spawn n'offrait qu'un bureau — qui
-- sortait toujours en professeur, et personne ne trouvait comment obtenir le
-- bureau du directeur sans connaître la commande console.

