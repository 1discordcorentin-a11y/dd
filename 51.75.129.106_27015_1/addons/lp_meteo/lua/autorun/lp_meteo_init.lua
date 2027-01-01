-- oink.industries
-- lua source: addons/lp_meteo/lua/autorun/lp_meteo_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : météo et cycle jour / nuit (v1.2.0)
    - Heure commune calculée par chaque client (aucun envoi continu) ; journée de 48 min réelles.
    - Beau temps, nuageux, brouillard, pluie, orage ; transitions douces ; météo automatique.
    - Rendu léger : lumière de la carte par paliers (lightstyle 0), ciel 3D (dôme + nuages), brouillard moteur,
      pluie limitée autour du joueur, sons fondus. Réglages de qualité par joueur.
    - Page « Météo » du panneau staff (lp_moderation), permission ULX lp_meteo_gerer (superadmin).
    1.5.0 (01/12/2026) : neige réaliste (4 sortes de flocons, vent et rafales, balancement, flocons flous près de la
      caméra, voiles au loin, ciel laiteux et brume blanche), tempête de neige (poudrerie, givre à l'écran, vent fort),
      pluie → neige en neige fondue, buée de la respiration par temps froid ; plus d'InitPostEntity seul.
    1.5.1 : givre en vrai dégradé léger (plus de rectangles), flocons blancs de jour / gris bleuté la nuit (plus
      de points sombres), tempête plus dense et un peu moins de brouillard.
    Ordre : sh_config → sh_temps ; serveur : sv_meteo ; client : cl_meteo → cl_ciel → cl_pluie → cl_panneau
---------------------------------------------------------------------------]]
LPMeteo = LPMeteo or {}
LPMeteo.Version = "1.5.1"

local d = "lp_meteo/"
if SERVER then
    for _, f in ipairs({ "sh_config.lua", "sh_temps.lua", "cl_meteo.lua", "cl_ciel.lua", "cl_pluie.lua", "cl_panneau.lua" }) do AddCSLuaFile(d .. f) end
    include(d .. "sh_config.lua")
    include(d .. "sh_temps.lua")
    include(d .. "sv_meteo.lua")
else
    include(d .. "sh_config.lua")
    include(d .. "sh_temps.lua")
    include(d .. "cl_meteo.lua")
    include(d .. "cl_ciel.lua")
    include(d .. "cl_pluie.lua")
    include(d .. "cl_panneau.lua")
end

