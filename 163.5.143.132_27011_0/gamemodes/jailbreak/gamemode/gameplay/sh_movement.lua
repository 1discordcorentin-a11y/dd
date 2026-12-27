-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/gameplay/sh_movement.lua
-- DarkRP player movement (user request 2026-12-22). Every value below is the DarkRP default, read in its sources:
-- gamemode/config/config.lua, modules/base/sh_playerclass.lua, sv_util.lua and sv_gamemode_functions.lua.
-- Left out on purpose (user 2026-12-22): the sandbox jump boost, which adds speed when jumping with Z or S held.
--
-- No player class on purpose: this gamemode sets none, and "player_default" would replace the team model,
-- the hands and the start values on every spawn. The values are applied directly instead.
JailBreak.Movement = {
    walk = 160,
    run = 240,
    runGuard = 255,       -- DarkRP "runspeedcp": the police runs a bit faster
    crouch = 0.3,         -- multiplies the speed while crouching
    duck = 0.3,           -- seconds to crouch / stand up
    jump = 200,
    fallDamper = 15,      -- fall damage = fall speed / this (DarkRP "realisticfalldamage"). nil = always 10 damage
}
local M = JailBreak.Movement

-- Jump boost hooks of the previous version: a Lua refresh would otherwise keep them until the next restart
hook.Remove("SetupMove", "JailBreak:Movement_JumpStart")
hook.Remove("FinishMove", "JailBreak:Movement_JumpBoost")

if CLIENT then return end

-- The crate slowdown (warehouse/sh_warehouse.lua, x0.75) multiplies these speeds, it does not replace them.
local function Apply(ply, teamid)
    ply:SetWalkSpeed(M.walk)
    ply:SetRunSpeed((teamid == TEAM_GUARD and M.runGuard or M.run) * (JailBreak.ClassRunMul and JailBreak:ClassRunMul(ply, teamid) or 1)) -- response team class
    ply:SetCrouchedWalkSpeed(M.crouch)
    ply:SetDuckSpeed(M.duck)
    ply:SetUnDuckSpeed(M.duck)
    ply:SetJumpPower(M.jump)
end

function JailBreak:ApplyMovement(ply) Apply(ply, ply:Team()) end -- the class or its level changed (classes/sv_classes.lua)
JailBreak.AddHook("PlayerSpawn", function(self, ply) Apply(ply, ply:Team()) end, "Movement_Spawn")
-- A team can change without a respawn (escape, admin menu)
JailBreak.AddHook("PlayerChangedTeam", function(self, ply, old, new) Apply(ply, new) end, "Movement_Team")

function GM:GetFallDamage(ply, speed)
    return M.fallDamper and speed / M.fallDamper or 10
end

-- Server settings DarkRP forces at map start (air control, slopes, prop speed limits)
local function ApplyWorld()
    game.ConsoleCommand("sv_sticktoground 0\n")
    game.ConsoleCommand("sv_airaccelerate 1000\n")
    local phys = physenv.GetPerformanceSettings()
    phys.MaxVelocity = 2000
    phys.MaxAngularVelocity = 3636
    physenv.SetPerformanceSettings(phys)
end
JailBreak.AddHook("InitPostEntity", ApplyWorld, "Movement_World")

-- Lua refresh on a running server: InitPostEntity and the spawns are already over
if #player.GetAll() > 0 then
    ApplyWorld()
    for _, ply in ipairs(player.GetAll()) do Apply(ply, ply:Team()) end
end

