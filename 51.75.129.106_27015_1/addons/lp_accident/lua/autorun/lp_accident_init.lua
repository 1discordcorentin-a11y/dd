-- oink.industries
-- lua source: addons/lp_accident/lua/autorun/lp_accident_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : accidents de la route (lp_accident)
    Après un choc en véhicule Glide, les conséquences sont proportionnelles à sa violence :
    occupants sonnés, blessés, voire inconscients ; moteur calé qui ne redémarre pas tout de suite.
    Dépend de Glide. Messages par DarkRP et journal du staff par lp_moderation s'ils sont là.
    Rien ne tourne en permanence : tout part de la collision du véhicule.
---------------------------------------------------------------------------]]
LPAccident = LPAccident or {}
LPAccident.Version = "1.1.3"   -- 30/12 : 1.1.3 battements de cœur qui ne s'arrêtaient jamais (son en boucle) ; 1.1.2 seconde détection des chocs (dégâts d'écrasement de Glide) + diagnostic ; 1.1.1 moteur calé 4 à 16 s

local d = "lp_accident/"
if SERVER then
    AddCSLuaFile(d .. "sh_config.lua")
    AddCSLuaFile(d .. "cl_accident.lua")
    include(d .. "sh_config.lua")
    include(d .. "sv_accident.lua")
else
    include(d .. "sh_config.lua")
    include(d .. "cl_accident.lua")
end

