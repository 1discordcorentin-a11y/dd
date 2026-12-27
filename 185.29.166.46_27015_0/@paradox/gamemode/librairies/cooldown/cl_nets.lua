-- oink.industries
-- lua source: @paradox/gamemode/librairies/cooldown/cl_nets.lua
local CurTime = CurTime
local cooldowns = {}


function Paradox.CooldownPassed(name, ply, cd)
local playerCooldowns = cooldowns[ply]
local last = playerCooldowns and playerCooldowns[name]
return last == nil or last + cd < CurTime()
end

function Paradox.Cooldown(name, ply, cd, ignoreLimit)
if not Paradox.CooldownPassed(name, ply, cd) then return false end

local playerCooldowns = cooldowns[ply]

if not playerCooldowns then
playerCooldowns = {}
cooldowns[ply] = playerCooldowns
end

playerCooldowns[name] = CurTime()
return true
end

hook.Add("EntityRemoved", "Paradox.Cooldown", function(ent)
cooldowns[ent] = nil
end)

