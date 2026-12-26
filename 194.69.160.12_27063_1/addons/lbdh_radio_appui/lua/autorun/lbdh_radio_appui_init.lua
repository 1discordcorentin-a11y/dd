-- oink.industries
-- lua source: addons/lbdh_radio_appui/lua/autorun/lbdh_radio_appui_init.lua
--[[---------------------------------------------------------------------------
    LBDH - Appui radio (MAJ escouades, 22/10)

    Le radio d'escouade (Funker / Radioman) reçoit des jumelles d'appui :

        [R]            désigne un point à l'artillerie de son camp : le repère
                       apparaît chez les artilleurs, en jeu et entouré sur la
                       carte du calculateur (le servant pointe lui-même), pendant
                       5 minutes ;
        [E] maintenu   demande une frappe de fumigène sur le point visé, avec
                       3 minutes de délai entre deux frappes d'un même radio.

        sh_config.lua   Réglages (jobs, portée, délais, salve de fumée)
        sv_appui.lua    Validation, cibles par camp, salves de fumée
        cl_appui.lua    Réception, repères en jeu, aide dans les jumelles,
                        greffe sur le calculateur d'artillerie

    Les jumelles (lua/weapons/weapon_lbdh_radio_jumelles) dérivent des jumelles
    d'époque de military_stuff : aucun nouveau contenu à télécharger.
-----------------------------------------------------------------------------]]

LBDH_RadioAppui = LBDH_RadioAppui or {}

local BASE = "lbdh_radio_appui/"

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile(BASE .. "sh_config.lua")
    AddCSLuaFile(BASE .. "cl_appui.lua")

    include(BASE .. "sh_config.lua")
    include(BASE .. "sv_appui.lua")
else
    include(BASE .. "sh_config.lua")
    include(BASE .. "cl_appui.lua")
end

