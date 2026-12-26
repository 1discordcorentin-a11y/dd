-- oink.industries
-- lua source: addons/lbdh_caisses/lua/autorun/lbdh_caisses_loader.lua
--[[
    LBDH - Intendance : caisses de skins et d'objets, ouvertes avec des points.

    Points : achetes sur la boutique Tebex (site ou menu en jeu), credites par la
    commande serveur lbdh_caisses_points {steamid} <n> {transaction}. Seuls les
    SteamID de C.Proprietaires peuvent en donner a la main.
    Donnees : SQLite du serveur (tables lbdh_caisses_*).
    Acces : !caisses, bouton de la boutique en jeu, onglet du F4, PNJ lbdh_intendant.
    Temps de jeu (sv_temps.lua) : C.TempsDeJeu.points par heure jouee, le double en job Staff.
    Conversion (sv_change.lua, 22/11) : onglet du menu qui change l'argent DarkRP en points, par paliers
    (C.Change). Il remplace l'Officier payeur (PNJ), retire le 01/10.

    Aucune dependance au chargement : LimuleLib, lbdh_extras, ARC9 et DarkRP ne sont
    lus qu'a l'execution (ordre alphabetique des autorun, cf. limulelib-ordre-autorun).
]]

LBDH_Caisses = LBDH_Caisses or {}

if SERVER then
    -- 11/11 : sons choisis par lui pour le menu (sound/lbdh/caisses_choix/), téléchargés par les joueurs.
    -- À verser dans un pack Workshop avant la prod (voir MISE-EN-PROD-MAJ.md).
    for _, f in ipairs((file.Find("sound/lbdh/caisses_choix/*.wav", "GAME"))) do
        resource.AddSingleFile("sound/lbdh/caisses_choix/" .. f)
    end
    -- Au niveau du fichier, jamais dans un hook differe (deploiement a chaud).
    AddCSLuaFile("lbdh_caisses/sh_config.lua")
    AddCSLuaFile("lbdh_caisses/sh_catalogue.lua")
    AddCSLuaFile("lbdh_caisses/sh_gestion.lua")
    AddCSLuaFile("lbdh_caisses/cl_caisses.lua")
    AddCSLuaFile("lbdh_caisses/cl_style.lua")
    AddCSLuaFile("lbdh_caisses/cl_decor.lua")
    AddCSLuaFile("lbdh_caisses/cl_apercu.lua")
    AddCSLuaFile("lbdh_caisses/cl_caisse3d.lua")
    AddCSLuaFile("lbdh_caisses/cl_menu.lua")
    AddCSLuaFile("lbdh_caisses/cl_ecran_caisses.lua")
    AddCSLuaFile("lbdh_caisses/cl_ecran_inventaire.lua")
    AddCSLuaFile("lbdh_caisses/cl_ecran_marche.lua")
    AddCSLuaFile("lbdh_caisses/cl_ecran_echanges.lua")
    AddCSLuaFile("lbdh_caisses/cl_ecran_registre.lua")
    AddCSLuaFile("lbdh_caisses/cl_ecran_change.lua")
    AddCSLuaFile("lbdh_caisses/cl_ecran_gestion.lua")
    AddCSLuaFile("lbdh_caisses/cl_roulette.lua")
    AddCSLuaFile("lbdh_caisses/cl_visionneuse.lua")
    AddCSLuaFile("lbdh_caisses/cl_design.lua")
end

include("lbdh_caisses/sh_config.lua")
include("lbdh_caisses/sh_catalogue.lua")
include("lbdh_caisses/sh_gestion.lua")

if SERVER then
    include("lbdh_caisses/sv_stockage.lua")
    include("lbdh_caisses/sv_caisses.lua")
    include("lbdh_caisses/sv_marche.lua")
    include("lbdh_caisses/sv_echanges.lua")    -- echanges entre joueurs (23/10)
    include("lbdh_caisses/sv_registre.lua")
    include("lbdh_caisses/sv_gestion.lua")
    include("lbdh_caisses/sv_premium.lua")
    include("lbdh_caisses/sv_temps.lua")       -- points au temps de jeu (01/10)
    include("lbdh_caisses/sv_change.lua")      -- argent du serveur -> points, onglet Conversion (22/11)
else
    include("lbdh_caisses/cl_caisses.lua")
    include("lbdh_caisses/cl_style.lua")
    include("lbdh_caisses/cl_decor.lua")         -- depot anime et caisses en images (02/10)
    include("lbdh_caisses/cl_apercu.lua")
    include("lbdh_caisses/cl_caisse3d.lua")
    include("lbdh_caisses/cl_menu.lua")
    include("lbdh_caisses/cl_ecran_caisses.lua")
    include("lbdh_caisses/cl_ecran_inventaire.lua")
    include("lbdh_caisses/cl_ecran_marche.lua")
    include("lbdh_caisses/cl_ecran_echanges.lua")
    include("lbdh_caisses/cl_ecran_registre.lua")
    include("lbdh_caisses/cl_ecran_change.lua")  -- onglet Conversion : argent -> points (22/11)
    include("lbdh_caisses/cl_ecran_gestion.lua")
    include("lbdh_caisses/cl_roulette.lua")
    include("lbdh_caisses/cl_visionneuse.lua")
    include("lbdh_caisses/cl_design.lua")
end

