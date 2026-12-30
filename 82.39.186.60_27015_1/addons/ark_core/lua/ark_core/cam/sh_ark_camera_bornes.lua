-- oink.industries
-- lua source: addons/ark_core/lua/ark_core/cam/sh_ark_camera_bornes.lua
-- BORNES DES REGLAGES DE CAMERA (menu Echap > Camera), les memes pour tous les joueurs.
--
-- Le joueur regle sa distance (1 = la distance d'origine) et son champ de vision (degres) dans des convars a lui ;
-- la camera (cl_ark_camera.lua) ramene toujours ces valeurs dans les bornes ci-dessous AU MOMENT DE LES LIRE : une
-- valeur tapee a la console ne va pas plus loin que le menu. Non archivees : la valeur ecrite ici fait foi au
-- demarrage, un changement en console tient jusqu'au redemarrage.
CreateConVar("ark_cam_distance_min", "0.6", FCVAR_REPLICATED, "Camera : distance la plus proche (1 = origine)")
CreateConVar("ark_cam_distance_max", "1.8", FCVAR_REPLICATED, "Camera : distance la plus lointaine (1 = origine)")
CreateConVar("ark_cam_fov_min", "70", FCVAR_REPLICATED, "Camera : champ de vision le plus etroit (degres)")
CreateConVar("ark_cam_fov_max", "110", FCVAR_REPLICATED, "Camera : champ de vision le plus large (degres)")

