-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/sokuton_kage_aruki.lua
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

AddCSLuaFile()

local JUTSU_ID = "sokuton_2"
local KG_NAME  = "Sokuton"

local BUFF_DURATION = 20

if SERVER then include("ark_sv_blocs/autorun/sokuton_kage_aruki.lua")(JUTSU_ID, BUFF_DURATION, KG_NAME) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/sokuton_kage_aruki.lua, plus envoyee aux joueurs

