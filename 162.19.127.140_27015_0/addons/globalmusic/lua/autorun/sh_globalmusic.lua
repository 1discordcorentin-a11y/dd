-- oink.industries
-- lua source: addons/globalmusic/lua/autorun/sh_globalmusic.lua
-- =====================================================================
--  GlobalMusic - Musique globale pour serveur Garry's Mod / DarkRP
--  Chargeur principal (ne pas modifier)
-- =====================================================================

GlobalMusic = GlobalMusic or {}

if SERVER then
    AddCSLuaFile("globalmusic/sh_config.lua")
    AddCSLuaFile("globalmusic/sh_util.lua")
    AddCSLuaFile("globalmusic/cl_globalmusic.lua")

    include("globalmusic/sh_config.lua")
    include("globalmusic/sh_util.lua")
    include("globalmusic/sv_globalmusic.lua")
else
    include("globalmusic/sh_config.lua")
    include("globalmusic/sh_util.lua")
    include("globalmusic/cl_globalmusic.lua")
end

print("[GlobalMusic] Addon chargé.")

