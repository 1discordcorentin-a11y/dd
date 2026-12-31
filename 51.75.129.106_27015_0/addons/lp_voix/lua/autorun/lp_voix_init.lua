-- oink.industries
-- lua source: addons/lp_voix/lua/autorun/lp_voix_init.lua
--[[-------------------------------------------------------------------------
    LP Voix (Liberty Paris) : portée de la voix de proximité
    Trois modes choisis par le joueur avec une touche (M par défaut) : Chuchotement, Normal, Crier.
    Petit indicateur à droite de la capsule du HUD (lp_hud), libellé « Micro ouvert · <mode> » quand on parle.
    Radio police / pompiers, téléphone, bâillon, gag ULX : leurs hooks passent toujours avant (inchangés).
---------------------------------------------------------------------------]]
LPVoix = LPVoix or {}
LPVoix.Version = "1.0.0"

local base = "lp_voix/"
if SERVER then
    AddCSLuaFile(base .. "sh_config.lua")
    AddCSLuaFile(base .. "cl_voix.lua")
    include(base .. "sh_config.lua")
    include(base .. "sv_voix.lua")
else
    include(base .. "sh_config.lua")
    include(base .. "cl_voix.lua")
end

