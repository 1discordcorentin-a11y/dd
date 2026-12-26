-- oink.industries
-- lua source: addons/lbdh_canons/lua/autorun/lbdh_canons_fx.lua
-- LBDH Canons : effets et sons de tir personnalisés des pièces Gredwitch (PROTOTYPE des ébauches).
-- Surcharge par crochets (PreRegisterSENT + scripted_ents.GetStored + instances) : aucun
-- fichier du pack Gredwitch n'est modifié. Pas de dépendance à LimuleLib, rien dans
-- Initialize / InitPostEntity qui serait perdu lors d'un déploiement à chaud.
--
-- Réglages du joueur : lbdh_canons_fx 0/1/2, lbdh_canons_sons 0/1/2, lbdh_canons_intensite A/B/C (C par défaut).
-- Au tir : effets de bouche, recul de la pièce, tremblement de la vue (cl_recul.lua).
-- Peintures des pièces allemandes, choisies dans le menu « Modifier » de l'outil (sh_peintures.lua).
-- Serveur : lbdh_canons_sv_actif 0/1. Diagnostic client : lbdh_canons_diag (voir cl_diag.lua).

AddCSLuaFile()
AddCSLuaFile("lbdh_canons/sh_profils.lua")
AddCSLuaFile("lbdh_canons/sh_peintures.lua")
AddCSLuaFile("lbdh_canons/sh_patch.lua")
AddCSLuaFile("lbdh_canons/sh_antichars.lua")
AddCSLuaFile("lbdh_canons/cl_tir.lua")
AddCSLuaFile("lbdh_canons/cl_recul.lua")
AddCSLuaFile("lbdh_canons/cl_trainee.lua")
AddCSLuaFile("lbdh_canons/cl_impacts.lua")
AddCSLuaFile("lbdh_canons/cl_diag.lua")

LBDH_CANONS = LBDH_CANONS or {}

include("lbdh_canons/sh_profils.lua")
include("lbdh_canons/sh_peintures.lua")   -- peintures (gris, vert, sable) des pièces allemandes
if SERVER then
	include("lbdh_canons/sv_recharge.lua")
	include("lbdh_canons/sv_impacts.lua")   -- sons d'explosion des obus explosifs et sifflement d'arrivée des mortiers
	include("lbdh_canons/sv_pose.lua")      -- mortiers enfoncés dans la terre à la pose
	include("lbdh_canons/sv_proprio.lua")   -- morceaux des pièces au nom du propriétaire (destructeur, C + supprimer)
else
	include("lbdh_canons/cl_tir.lua")
	include("lbdh_canons/cl_recul.lua")
	include("lbdh_canons/cl_trainee.lua")   -- fumée qui suit l'obus au départ
	include("lbdh_canons/cl_impacts.lua")   -- explosions jouées au niveau 0, sifflement d'arrivée des obus de canon
	include("lbdh_canons/cl_diag.lua")
end
include("lbdh_canons/sh_antichars.lua")   -- antichars : tir direct seulement, obus d'époque
include("lbdh_canons/sh_patch.lua")   -- en dernier : les fonctions qu'il pose existent déjà

