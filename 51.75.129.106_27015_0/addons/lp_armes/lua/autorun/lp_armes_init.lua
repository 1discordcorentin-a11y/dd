-- oink.industries
-- lua source: addons/lp_armes/lua/autorun/lp_armes_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_armes (équilibrage des armes)
    Remplace les dégâts des armes (FA:S 2.0 pour les armes à feu depuis la 1.1.0, TFA pour le reste) par nos valeurs
    (lua/lp_armes/sh_config.lua), sans modifier les packs. Retirer l'addon = valeurs d'origine.
    Compatibilité des addons d'armes tiers : lua/lp_armes/sv_compat.lua (serveur).
    Correctif du Molotov TFA (risque de plantage) : lua/lp_armes/sv_molotov.lua (serveur).
    Commandes de contrôle : lp_armes_verifier, lp_armes_fichiers (console serveur ou superadmin).
---------------------------------------------------------------------------]]
LPArmes = LPArmes or {}
LPArmes.Version = "1.2.1"  -- 19/12 : 1.2.1 rechargement des fusils à pompe FA:S (RestartGesture côté client) ; mêlée TFA baissée, coup plafonné (plus de coup chargé mortel), portes forcées à la chance par arme au lieu d'arrachées en un coup (sv_melee.lua) ; 1.1.15, 11/12 : armes FA:S aux dégâts d'origine du pack (LPArmes.DegatsOrigineFAS) ; 1.1.14, 10/12 : touche V pour les accessoires (au lieu du menu C) ; 1.1.13, 09/12 : touches 1 à 6 en personnalisation FA:S (le sélecteur de lp_hud les prenait) ; 1.1.12, 09/12 : erreur FA:S cl_umsgs.lua:54 (accessoire appliqué à la mauvaise arme côté client) ; 1.1.11 (09/12) : P226 tenu à l'endroit (1.1.5 le retournait) ; 1.1.10 (09/12) : dégâts des armes à feu +15 % ; 1.1.9 (09/12) : accessoires FA:S tous montés d'office, réglables (menu C → Accessoires de l'arme) ; 1.1.8 (08/12) : éclair au canon FA:S remplacé dès son enregistrement (1.1.7 trop tôt) ; 1.1.7 : erreur ParticleEffect de l'éclair au canon FA:S (3e personne) ; 1.1.6 : lunette du Barrett M82 (textures manquantes du pack) ; 1.1.5 : P226 bien placé dans la main + commande lp_armes_main ; 1.1.4 : erreur TFA/FA:S DrawHUD visée au sol (PAYDAY) ; 1.1.3 : dégâts des armes à feu +20 % ; 1.1.2 : hitmarker discret (sv/cl_hitmarker.lua) ; 1.1.0 : armes à feu FA:S 2.0 (sh_fas.lua, sv_fas.lua, lua/weapons/lp_fas_*) ; 1.0.6 : dégâts aussi à Initialize + 5 s

AddCSLuaFile("lp_armes/sh_config.lua")
AddCSLuaFile("lp_armes/sh_armes.lua")
AddCSLuaFile("lp_armes/sh_fas.lua")
AddCSLuaFile("lp_armes/cl_hitmarker.lua")
AddCSLuaFile("lp_armes/cl_compat.lua")
include("lp_armes/sh_config.lua")
include("lp_armes/sh_fas.lua")      -- 1.1.0 : migration TFA → FA:S (correspondances, munitions, accessoires)
include("lp_armes/sh_armes.lua")
if SERVER then
    include("lp_armes/sv_fas.lua")  -- 1.1.0 : Give d'une ancienne classe, accessoires, ramassage
    include("lp_armes/sv_compat.lua")
    include("lp_armes/sv_molotov.lua")   -- 1.0.5 : choc du Molotov TFA hors du rappel physique
    include("lp_armes/sv_hitmarker.lua") -- 1.1.1 : hitmarker
    include("lp_armes/sv_melee.lua")     -- 1.2.0 : plafond des coups de mêlée, portes forcées à la chance
    -- 1.1.6 : le modèle monde du Barrett M82 (FA:S, w_m82.mdl) cherche 2 matériaux absents des packs (lunette en
    -- damier rose / noir). Ces 2 petits .vmt les recréent avec les textures déjà présentes dans le pack de base FA:S.
    resource.AddSingleFile("materials/models/weapons/w_models/scopering.vmt")
    resource.AddSingleFile("materials/models/weapons/w_models/leupold_mkiv_lens.vmt")
else
    include("lp_armes/cl_hitmarker.lua")
    include("lp_armes/cl_compat.lua")    -- 1.1.4 : DrawHUD des armes au sol (PAYDAY)
end

