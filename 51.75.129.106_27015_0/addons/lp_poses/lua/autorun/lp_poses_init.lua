-- oink.industries
-- lua source: addons/lp_poses/lua/autorun/lp_poses_init.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : lp_poses 1.1.3 (05/12/2026) — postures fixes RP
    Garde-à-vous, bras croisés, mains sur les hanches, mains dans les poches, assis.
    Bras placés par un petit solveur (cl_bras.lua), corps sur l'attente debout du jeu de base : rien à télécharger.
    Menu : touche K (réglable : lp_poses_touche), !poses, ou console « lp_poses ». Bouger arrête la posture.
    Le serveur décide (posture en NW2) : chacun voit la même chose. 1.1.3 : gestes animés retirés (demande).
---------------------------------------------------------------------------]]
LPPoses = LPPoses or {}
LPPoses.Version = "1.1.3"

local base = "lp_poses/"
for _, f in ipairs({ "sh_config.lua", "sh_poses.lua", "cl_bras.lua", "cl_poses.lua" }) do AddCSLuaFile(base .. f) end
include(base .. "sh_config.lua")
include(base .. "sh_poses.lua")
if SERVER then include(base .. "sv_poses.lua") else include(base .. "cl_bras.lua") include(base .. "cl_poses.lua") end

