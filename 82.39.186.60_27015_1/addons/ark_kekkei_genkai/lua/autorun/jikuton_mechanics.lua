-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/jikuton_mechanics.lua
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

JIKUTON_KG = "Jikuton"
JIKUTON_MARK_CAP = 40
JIKUTON_MARK_DECAY = 15

local JIKUTON_SLOW_PER_MARK = 0.025 / 3
local JIKUTON_SLOW_MARKS_CAP = 0.35 / 3

local JIKUTON_AIR_SLOW_MULT = 0.35

if SERVER then include("ark_sv_blocs/autorun/jikuton_mechanics.lua")(JIKUTON_SLOW_MARKS_CAP, JIKUTON_SLOW_PER_MARK, JIKUTON_AIR_SLOW_MULT) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/jikuton_mechanics.lua, plus envoyee aux joueurs

