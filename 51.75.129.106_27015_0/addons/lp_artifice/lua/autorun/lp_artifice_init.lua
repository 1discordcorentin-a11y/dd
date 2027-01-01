-- oink.industries
-- lua source: addons/lp_artifice/lua/autorun/lp_artifice_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_artifice — mortier d'artifice (tube tenu à deux mains, type « chandelle romaine »)

    - Arme lp_chandelle (nom affiché « Mortier d'artifice ») : clic gauche = allumer la mèche ; après 2 s,
      15 comètes partent une à une (0,7 s) là où le joueur vise. Impossible à éteindre ou ranger une fois
      allumé ; vide, le tube est jeté. Une comète qui touche quelqu'un le brûle un peu ; son éclat sonne et
      éblouit les joueurs tout proches.
    - Un témoin peut appeler le 17 (lp_telephone, facultatif).
    - Modèle 3D dans le pack Workshop « Liberty Paris - Artifice » (repli : tube dessiné par le code) ; sons et effets du jeu de base.
    - Aucun message réseau du client vers le serveur : tout passe par le tir de l'arme, géré par le serveur.
    1.1.0 (10/11) : chandelle monocoup retirée ; tube réglé en main (3e personne : modèle de monde caché pour que
      le dessin soit appelé ; 1re personne : tube seul, sans les poings) ; nom « Mortier d'artifice ».
    1.2.0 (10/11) : modèle 3D maison models/lp_artifice/mortier.mdl (pack Workshop « Liberty Paris - Artifice ») ;
      le mortier peut être lâché (/drop) et rangé dans le sac à dos. Sans le pack, le tube dessiné par le code reste.
    1.3.0 (10/11) : mortier ajouté à la liste blanche de lp_inventaire (sac à dos, coffre) ; sens du tube corrigé
      (bout jaune côté mains) et tube mieux placé entre les mains en 3e personne.

    Dépendances : DarkRP (vente au magasin). Facultatives : lp_core (journal), lp_telephone (témoin).
---------------------------------------------------------------------------]]
LPArtifice = LPArtifice or {}
LPArtifice.Version = "1.3.2"  -- 09/12 : dégâts ramenés à 1 PV (impact et éclat)

local base = "lp_artifice/"
AddCSLuaFile(base .. "sh_config.lua")
AddCSLuaFile(base .. "sh_compat.lua")
AddCSLuaFile(base .. "cl_tube.lua")
AddCSLuaFile(base .. "cl_effets.lua")

include(base .. "sh_config.lua")
include(base .. "sh_compat.lua")

if SERVER then
    include(base .. "sv_artifice.lua")
else
    include(base .. "cl_tube.lua")
    include(base .. "cl_effets.lua")
end

