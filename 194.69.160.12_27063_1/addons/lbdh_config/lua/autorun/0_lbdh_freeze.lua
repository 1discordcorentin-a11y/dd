-- oink.industries
-- lua source: addons/lbdh_config/lua/autorun/0_lbdh_freeze.lua
-- Enregistreur de freezes LBDH : chargeur. Le detail est dans lbdh_freeze/sh_core.lua.
--
-- Pourquoi "0_" : GMod execute les autorun par ordre alphabetique de NOM DE
-- FICHIER, tous addons confondus. Passer parmi les premiers permet d'emballer
-- les timers crees par les addons qui suivent (et par le gamemode, charge apres
-- tous les autorun). Les rares timers crees avant restent simplement invisibles.
--
-- Pourquoi dans lbdh_config : cet addon est deja monte sur le serveur, un `map`
-- suffit donc a charger l'outil apres un push (un nouveau dossier d'addon
-- demanderait un redemarrage complet).

if SERVER then
	AddCSLuaFile()
	AddCSLuaFile("lbdh_freeze/sh_core.lua")
	AddCSLuaFile("lbdh_freeze/cl_freeze.lua")

	include("lbdh_freeze/sh_core.lua")
	include("lbdh_freeze/sv_freeze.lua")
	include("lbdh_freeze/sv_connexion.lua")
	include("lbdh_freeze/sv_precache.lua")
	include("lbdh_freeze/sv_sonde.lua")
	include("lbdh_freeze/sv_reseau.lua")
	include("lbdh_freeze/sv_erreurs.lua")
else
	include("lbdh_freeze/sh_core.lua")
	include("lbdh_freeze/cl_freeze.lua")
end

