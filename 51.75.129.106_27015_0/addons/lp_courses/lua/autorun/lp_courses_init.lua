-- oink.industries
-- lua source: addons/lp_courses/lua/autorun/lp_courses_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_courses 1.0.1 (11/11/2026) — courses de rue clandestines
    - Parcours posés par le staff (panneau F6, page « Courses ») : départ, points de passage, arrivée ; en base (lp_core).
    - Appli « Courses » du téléphone : créer une course (parcours, mise, 2 à 6 pilotes), rejoindre, quitter, lancer,
      itinéraire vers le départ, meilleurs temps. Tous les véhicules Glide (conducteur seulement).
    - Mises prises à l'inscription et gardées par le serveur ; pot : 1er 70 %, 2e 20 %, 10 % détruits.
      Remboursées si la course est annulée ou si le pilote n'est pas prêt au départ ; reprises au chargement
      du personnage après un redémarrage (lp_courses_mises).
    - Départ : compte à rebours 5 s (faux départ = +5 s) ; points vérifiés par le serveur (trajet entre deux mesures) ;
      éliminé si hors du véhicule plus de 10 s, mort, noclip, téléporté, déconnecté.
    - Police : appel 17 « Rodéo urbain » une course sur deux (lp_telephone). Aucun minimum de policiers.
    Dépendances : DarkRP, lp_core, lp_hud, lp_telephone, Glide ; facultatives : lp_moderation (page staff), lp_economie
    (gains importants en banque), lp_organisations (hook LP_ActiviteIllegale).
    Accès ULX « lp_courses_gerer » (superadmin par défaut) : parcours et annulation des courses.
---------------------------------------------------------------------------]]
LPCourses = LPCourses or {}
LPCourses.Version = "1.0.2"

AddCSLuaFile("lp_courses/sh_config.lua")
AddCSLuaFile("lp_courses/cl_course.lua")
AddCSLuaFile("lp_courses/cl_appli.lua")
AddCSLuaFile("lp_courses/cl_staff.lua")
include("lp_courses/sh_config.lua")

if SERVER then
    include("lp_courses/sv_courses.lua")
else
    include("lp_courses/cl_course.lua")
    include("lp_courses/cl_appli.lua")
    include("lp_courses/cl_staff.lua")
end

