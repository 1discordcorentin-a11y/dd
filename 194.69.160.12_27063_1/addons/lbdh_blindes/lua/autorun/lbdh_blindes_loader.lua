-- oink.industries
-- lua source: addons/lbdh_blindes/lua/autorun/lbdh_blindes_loader.lua
--[[
    LBDH - Blindes : camouflages de chars gagnes a l'Intendance, et paquetages 3D.

    - Le camouflage est une couche de peinture ($detail) posee par SetSubMaterial sur les
      materiaux d'origine du char : replique a tous les joueurs, garde avec l'epave.
    - Les paquetages (branchages, sacs de sable, coupe-haies...) sont des modeles CLIENT
      accroches aux os du char : ils n'existent pas sur le serveur, les obus Gredwitch et
      les balles traversent comme s'ils n'etaient pas la.
    - !camo (conducteur ou proprietaire assis dans le char) : choisir parmi ses camouflages.
    - Possession : objets « skin:char_<vehicule>:<camouflage> » de lbdh_caisses.

    Ce chargeur passe avant lbdh_caisses (ordre alphabetique des autorun) : le catalogue
    de l'Intendance lit LBDH_Blindes.ObjetsCaisses() quand il se construit.
]]

LBDH_Blindes = LBDH_Blindes or {}

if SERVER then
    -- Au niveau du fichier, jamais dans un hook differe (deploiement a chaud).
    AddCSLuaFile("lbdh_blindes/sh_donnees.lua")
    AddCSLuaFile("lbdh_blindes/sh_donnees_legers.lua")
    AddCSLuaFile("lbdh_blindes/sh_donnees_panpito.lua")
    AddCSLuaFile("lbdh_blindes/sh_blindes.lua")
    AddCSLuaFile("lbdh_blindes/cl_blindes.lua")
    AddCSLuaFile("lbdh_blindes/cl_menu.lua")
    AddCSLuaFile("lbdh_blindes/cl_peinture.lua")
end

include("lbdh_blindes/sh_donnees.lua")
-- vehicules legers (Vehicule LBDH) : genere par vehicules-enlisted/livrer_legers.py, complete les tables
local avant = {}
for vid in pairs(LBDH_Blindes.Vehicules or {}) do avant[vid] = true end
include("lbdh_blindes/sh_donnees_legers.lua")
-- vehicules Panpito (05/11) : peintures de saison, nom peint, logo ; genere par vehicules-goh/camo_panpito.py
include("lbdh_blindes/sh_donnees_panpito.lua")
LBDH_Blindes.Legers = {}
for vid in pairs(LBDH_Blindes.Vehicules or {}) do
    if not avant[vid] then LBDH_Blindes.Legers[vid] = true end
end
include("lbdh_blindes/sh_blindes.lua")

if SERVER then
    include("lbdh_blindes/sv_blindes.lua")
else
    include("lbdh_blindes/cl_blindes.lua")
    -- atelier de peinture (!camo), refait le 10/11 avec LimuleLib v3
    include("lbdh_blindes/cl_menu.lua")
    -- apres cl_blindes : remplace le nom peint en texte net par la peinture usee (Pinceau, 25/09)
    include("lbdh_blindes/cl_peinture.lua")
end

