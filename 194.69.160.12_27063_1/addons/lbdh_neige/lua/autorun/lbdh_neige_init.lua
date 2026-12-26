-- oink.industries
-- lua source: addons/lbdh_neige/lua/autorun/lbdh_neige_init.lua
-- LBDH Neige : neige légère pour Cavigny, sans rien à télécharger
-- Staff : !neige [off | sol | neige | tempete]  ·  Console serveur : lbdh_neige 0-3
-- Joueurs : lbdh_neige_flocons 0-3 (quantité de flocons affichés chez soi)

if SERVER then
	AddCSLuaFile("lbdh_neige/sh_config.lua")
	AddCSLuaFile("lbdh_neige/cl_textures.lua")
	AddCSLuaFile("lbdh_neige/cl_neige.lua")

	include("lbdh_neige/sh_config.lua")
	include("lbdh_neige/sv_neige.lua")
else
	include("lbdh_neige/sh_config.lua")
	include("lbdh_neige/cl_textures.lua")
	include("lbdh_neige/cl_neige.lua")
end

