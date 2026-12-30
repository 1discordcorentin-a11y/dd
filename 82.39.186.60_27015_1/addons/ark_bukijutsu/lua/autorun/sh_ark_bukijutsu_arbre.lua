-- oink.industries
-- lua source: addons/ark_bukijutsu/lua/autorun/sh_ark_bukijutsu_arbre.lua
-- sh_ark_bukijutsu_arbre.lua : le Bukijutsu comme art de combat (arbre de competences + lanceurs de la barre).
-- Charge apres sh_ark_bukijutsu.lua (ordre des noms : « . » avant « _ »), qui cree ARK_BUKIJUTSU.
AddCSLuaFile()
AddCSLuaFile("ark_bukijutsu/sh_arbre.lua")
include("ark_bukijutsu/sh_arbre.lua")
if SERVER then include("ark_bukijutsu/sv_techniques.lua") end

