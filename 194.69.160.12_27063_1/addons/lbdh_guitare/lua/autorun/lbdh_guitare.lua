-- oink.industries
-- lua source: addons/lbdh_guitare/lua/autorun/lbdh_guitare.lua
-- Correctif de la guitare Workshop 375416144 (voir lbdh_guitare/sh_guitare.lua).
-- Doit passer AVANT l'enregistrement des armes : les autorun sont charges avant
-- lua/weapons, le crochet PreRegisterSWEP est donc en place a temps.
--
-- Ordre : le catalogue d'abord (sh_guitare et le menu s'appuient dessus).

local SOLO = "lbdh_guitare/sh_morceaux_solo.lua"   -- copie locale seulement

AddCSLuaFile()
AddCSLuaFile("lbdh_guitare/sh_morceaux.lua")
AddCSLuaFile("lbdh_guitare/sh_morceaux_perso.lua")
AddCSLuaFile("lbdh_guitare/sh_morceaux_trompette.lua")
AddCSLuaFile("lbdh_guitare/sh_guitare.lua")
AddCSLuaFile("lbdh_guitare/cl_pose.lua")
AddCSLuaFile("lbdh_guitare/cl_menu.lua")
if file.Exists(SOLO, "LUA") then AddCSLuaFile(SOLO) end

include("lbdh_guitare/sh_morceaux.lua")
include("lbdh_guitare/sh_morceaux_perso.lua")   -- airs vendus avec la guitare (Tebex)
include("lbdh_guitare/sh_morceaux_trompette.lua")   -- airs de la trompette (lbdh_trompette)
if file.Exists(SOLO, "LUA") then include(SOLO) end
if CLIENT then include("lbdh_guitare/cl_pose.lua") end
include("lbdh_guitare/sh_guitare.lua")
if CLIENT then include("lbdh_guitare/cl_menu.lua") end

