-- oink.industries
-- lua source: addons/sunseteasy_event/lua/autorun/sunseteasy_event.lua
-- sunseteasy_event : l'accès « event » (AdvDupe2 + 300 props). Voir lua/sunseteasy_event/sh_event.lua.
if SERVER then AddCSLuaFile("sunseteasy_event/sh_event.lua") end
include("sunseteasy_event/sh_event.lua")
if SERVER then include("sunseteasy_event/sv_event.lua") end

