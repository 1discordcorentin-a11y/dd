-- oink.industries
-- lua source: addons/ark_bukijutsu/lua/autorun/sh_ark_bukijutsu_toshi.lua
-- sh_ark_bukijutsu_toshi.lua (02/12/2026) : M1 du Bukijutsu V3 = un STYLE du nouveau combat d'Arkaia (ark_toshi), ecrit dans son
-- format de donnees (Ark_Toshi.Coups / Styles / DureeSeq, K.CFG.POSTURES...). Fichier NOUVEAU, en ADDITION : il ne modifie aucun
-- fichier d'ark_toshi ni du kit Bukijutsu. Sans ark_toshi charge : il ne fait rien.
-- Charge apres ark_toshi_init.lua (ordre alphabetique des autorun : « sh_... » apres « ark_... »).
AddCSLuaFile()
AddCSLuaFile("ark_bukijutsu/toshi/sh_style_bukijutsu.lua")
AddCSLuaFile("ark_bukijutsu/toshi/cl_style_bukijutsu.lua")
include("ark_bukijutsu/toshi/sh_style_bukijutsu.lua")
if CLIENT then include("ark_bukijutsu/toshi/cl_style_bukijutsu.lua") end

