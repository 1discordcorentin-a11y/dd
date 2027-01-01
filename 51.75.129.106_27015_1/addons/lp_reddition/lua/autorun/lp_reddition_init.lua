-- oink.industries
-- lua source: addons/lp_reddition/lua/autorun/lp_reddition_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_reddition (mettre en joue, se rendre, attacher au sol)

    - F en visant quelqu'un avec une arme en main : il lève les mains et se met à genoux.
      Impossible s'il tient lui-même une arme. Sinon F reste la lampe torche.
    - E sur une personne qui se rend : Attacher au sol · Prendre ses armes · Laisser partir.
    - E sur une personne attachée : Retirer les liens · Prendre ses armes.
    - Ctrl + Maj + E : se rendre de soi-même.
    - État « neutralisé » (taser de lp_outils, R.Mettre(ply, R.TASE, tireur, durée)) : au sol face
      contre terre quelques secondes, aucun mouvement, menottable ; libéré à la fin ou dès qu'il est menotté.
    - À genoux : maintenir ESPACE pour se relever, possible quand plus personne d'armé
      n'est à proximité (ou après Config.DureeGenouxMax sans nouvelle mise en joue).

    Dépendances : DarkRP. Interface : lp_hud (polices, couleurs).
    Facultatives : lp_core (journal), lp_moderation (logs), lp_police (menottes, entrave),
                   lp_inventaire (armes prenables, numéros de série), lp_personnages.
    Le nom du dossier assure le chargement après lp_core, lp_hud, lp_inventaire,
    lp_moderation, lp_personnages et lp_police (ordre alphabétique des fichiers autorun).
---------------------------------------------------------------------------]]
LPReddition = LPReddition or {}
LPReddition.Version = "1.2.2"   -- 08/12 : armes FA:S reconnues (mise en joue, braquages, prendre ses armes)

local base = "lp_reddition/"
AddCSLuaFile(base .. "sh_config.lua")
AddCSLuaFile(base .. "sh_reddition.lua")
AddCSLuaFile(base .. "cl_pose.lua")
AddCSLuaFile(base .. "cl_reddition.lua")

include(base .. "sh_config.lua")
include(base .. "sh_reddition.lua")

if SERVER then
    include(base .. "sv_reddition.lua")
else
    include(base .. "cl_pose.lua")
    include(base .. "cl_reddition.lua")
end

