-- oink.industries
-- lua source: addons/realistic_cardealer_v1.7.6/lua/autorun/rcd_loader.lua
/*
    Addon id: 2b813340-177c-4a18-81fa-1b511607ebec
    Version: v1.7.6 (stable)
*/

local files, directories = file.Find("realistic_cardealer/languages/*", "LUA")
for k,v in ipairs(files) do
    include("realistic_cardealer/languages/"..v)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 604b044c7f69daab27a82bc45be0a3d494288bfb313b3bae852ea58f220fa7bb
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f95448f8bee99fcc23909488f9de56707db81a4ba34f2264b961e3f332bf19ca
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199064426337

-- LBDH (11/11) : métier de concessionnaire, revendeur, assurance, personnalisation payante, essai, imports d'autres
-- concessionnaires, compteur de vitesse, ceinture, moteur, néons, nitro et fenêtres d'origine (vgui/*) retirés du code
-- (décision n° 14 du 11/11, lots 6, 7 et 13 du plan de migration vers LimuleLib v3).
include("realistic_cardealer/sh_config.lua")
include("realistic_cardealer/shared/sh_functions.lua")
include("realistic_cardealer/sh_advanced_config.lua")

if SERVER then
    AddCSLuaFile("realistic_cardealer/sh_config.lua")
    AddCSLuaFile("realistic_cardealer/shared/sh_functions.lua")
    AddCSLuaFile("realistic_cardealer/sh_advanced_config.lua")
    
    for k,v in ipairs(files) do
        AddCSLuaFile("realistic_cardealer/languages/"..v)
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7f4ccde67a94aa1a4a3d7e5ece96f86f23e250252bfef9fed5a9a3056fc8aecc
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- f95448f8bee99fcc23909488f9de56707db81a4ba34f2264b961e3f332bf19ca
    
    include("realistic_cardealer/server/sv_core.lua")
    include("realistic_cardealer/server/sv_admin.lua")
    include("realistic_cardealer/server/sv_dealer.lua")
    include("realistic_cardealer/server/sv_hooks.lua")
    include("realistic_cardealer/server/sv_nets.lua")

    AddCSLuaFile("realistic_cardealer/client/cl_dealer.lua")
    AddCSLuaFile("realistic_cardealer/client/cl_admin.lua")
    AddCSLuaFile("realistic_cardealer/client/cl_notify.lua")

else
    include("realistic_cardealer/client/cl_dealer.lua")
    include("realistic_cardealer/client/cl_admin.lua")
    include("realistic_cardealer/client/cl_notify.lua")
    
end

--[[ LBDH (11/11, lot 1 du plan de migration vers LimuleLib v3) : la couche LBDH (parc du joueur, gestion du staff,
     pièces au choix) est un addon de la lib, « lbdh_parc », logé dans ce même dossier : lua/lbdh_parc/shared, puis
     server ou client (tri par nom). La lib fait elle-même les AddCSLuaFile et les include de ces fichiers, après le
     cœur RCD chargé ci-dessus (limule3_loader.lua passe avant rcd_loader.lua). Racine distincte obligatoire : avec
     « realistic_cardealer », la lib rechargerait le cœur dans le désordre.
     Sans la lib (ordre des autorun), le filet met la déclaration en attente ; si elle manque, la console le dit. ]]
Limule = Limule or {}
if not Limule.Addon then
    Limule.Pending = Limule.Pending or {}
    function Limule.Addon(def) Limule.Pending[#Limule.Pending + 1] = def end
    hook.Add("Initialize", "lbdh_parc_lib_absente", function()
        if not Limule.Version then
            ErrorNoHalt("[lbdh_parc] LimuleLib v3 (addon limule) manquante : parc automobile désactivé.\n")
        end
    end)
end

Limule.Addon({
    id = "lbdh_parc",
    root = "lbdh_parc",
    name = "lbdh_parc.nom",
    desc = "lbdh_parc.desc",
    version = "3.0.0",
    requires = "3.0.2",
    author = "LBDH",
    icon = "garage",
})

