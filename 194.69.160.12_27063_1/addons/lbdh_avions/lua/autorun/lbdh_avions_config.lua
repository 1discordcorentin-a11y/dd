-- oink.industries
-- lua source: addons/lbdh_avions/lua/autorun/lbdh_avions_config.lua
AddCSLuaFile()

--[[ LBDH Avions — chargeur.
     Cet addon regroupe :
       - la base LFS (couche "Luna's Flight School" au-dessus de LVS, vendorée
         dans lua/entities/lunasflightschool_basescript*) ;
       - le lua de tous les avions du serveur (packs BF-109, P-51H,
         Luftwaffe WWII, B-25, C-47, Ju-52), éditable dans le repo et
         prioritaire sur les versions Workshop ;
       - les réglages in-game (menu "Réglages LBDH" → "Avions (LFS)") et les
         limites de spawn (lua/lbdh_avions/). ]]

AddCSLuaFile("lbdh_avions/sh_config.lua")
AddCSLuaFile("lbdh_avions/cl_hud.lua")
AddCSLuaFile("lbdh_avions/cl_pilote.lua")
include("lbdh_avions/sh_config.lua")

if SERVER then
    include("lbdh_avions/sv_core.lua")
    include("lbdh_avions/sv_collisions.lua")
    include("lbdh_avions/sv_equipage.lua")
else
    include("lbdh_avions/cl_hud.lua")    -- cadre Escadrille, et A.UIv3 pour les deux fichiers
    include("lbdh_avions/cl_pilote.lua") -- textes du pilote, appelés par la base des avions
end

