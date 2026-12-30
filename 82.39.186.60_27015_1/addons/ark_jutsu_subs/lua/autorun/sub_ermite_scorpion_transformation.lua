-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_ermite_scorpion_transformation.lua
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

local JUTSU_ID = "sub_ermite_scorpion_transformation"
ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

if SERVER then include("ark_sv_blocs/autorun/sub_ermite_scorpion_transformation.lua")(JUTSU_ID) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/sub_ermite_scorpion_transformation.lua, plus envoyee aux joueurs

