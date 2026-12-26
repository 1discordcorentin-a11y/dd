-- oink.industries
-- lua source: addons/lbdh_extras/lua/autorun/lbdh_extras_loader.lua
--[[
    LBDH - Extras de la boutique : chargeur
    Titre RP (tab + chat) et tenue d'apparat (uniforme de ceremonie). Les
    droits sont donnes par la boutique Tebex
    (commande lbdh_extras_grant) et conserves dans data/lbdh_extras.json.

    Charge AVANT limulelib et lbdh_medailles (ordre alphabetique) : tout ce qui
    depend d'eux se fait a l'execution, jamais au chargement.
]]

LBDH_Extras = LBDH_Extras or {}

include("lbdh_extras/sh_config.lua")
include("lbdh_extras/sh_extras.lua")

if SERVER then
    AddCSLuaFile("lbdh_extras/sh_config.lua")
    AddCSLuaFile("lbdh_extras/sh_extras.lua")
    AddCSLuaFile("lbdh_extras/cl_extras.lua")
    AddCSLuaFile("lbdh_extras/cl_menu.lua")

    include("lbdh_extras/sv_extras.lua")
else
    include("lbdh_extras/cl_extras.lua")
    include("lbdh_extras/cl_menu.lua")
end

