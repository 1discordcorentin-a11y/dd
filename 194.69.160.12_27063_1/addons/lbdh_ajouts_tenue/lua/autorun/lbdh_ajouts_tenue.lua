-- oink.industries
-- lua source: addons/lbdh_ajouts_tenue/lua/autorun/lbdh_ajouts_tenue.lua
--[[
    LBDH - Ajouts de tenue (25/10/2026).

    Un modele d'AJOUTS par tenue (insignes : barrettes outre-mer, insignes de branche, DUI, badges de tir, grades et
    ecussons de la chemise) est colle sur le joueur par bonemerge et dessine avec lui. Ses options ne comptent pas dans
    la limite des bodygroups de la tenue (le moteur code toutes les combinaisons d'un modele dans un seul entier).
    Le joueur choisit ses ajouts dans l'armoire (closetter), un point par groupe ; le serveur les memorise par tenue.
    La piece affichee suit le vetement porte (vareuse ou chemise, calot kaki ou olive).

    Catalogue (tenue -> modele d'ajouts + groupes) : lbdh_ajouts/sh_catalogue.lua, genere depuis le chantier
    Desktop\CEREMONIE_US_v01 (_outils/generer_catalogue.py).
]]

LBDH_Ajouts = LBDH_Ajouts or {}

if SERVER then
    AddCSLuaFile("lbdh_ajouts/sh_catalogue.lua")
    AddCSLuaFile("lbdh_ajouts/sh_manuel_us_m41_co.lua")
    AddCSLuaFile("lbdh_ajouts/sh_ajouts.lua")
    AddCSLuaFile("lbdh_ajouts/cl_ajouts.lua")
    AddCSLuaFile("lbdh_ajouts/cl_armoire.lua")
    include("lbdh_ajouts/sh_catalogue.lua")
    include("lbdh_ajouts/sh_manuel_us_m41_co.lua")   -- paquetage de l'officier M41, ecrit a la main (10/11)
    include("lbdh_ajouts/sh_ajouts.lua")
    include("lbdh_ajouts/sv_ajouts.lua")
else
    include("lbdh_ajouts/sh_catalogue.lua")
    include("lbdh_ajouts/sh_manuel_us_m41_co.lua")   -- paquetage de l'officier M41, ecrit a la main (10/11)
    include("lbdh_ajouts/sh_ajouts.lua")
    include("lbdh_ajouts/cl_ajouts.lua")
    include("lbdh_ajouts/cl_armoire.lua")
end

