-- oink.industries
-- lua source: @militaryrp/gamemode/modules/progression/sh_progression.lua
ParadoxMRP.Progression = ParadoxMRP.Progression or {}

local Progression = ParadoxMRP.Progression

Progression.Config = {
maxLevel = 100,
firstLevelXP = 500,
stepXP = 100,
maxAward = 100000,
activeInterval = 300,
activeXP = 100,
afkTimeout = 60,
killRepeatDelay = 60,
missions = {
daily = {
{ id = "service", label = "Service actif (30 min)", target = 1800, reward = 300 },
{ id = "kills", label = "Neutralisations ennemies (10)", target = 10, reward = 500 },
{ id = "captures", label = "Captures de zone (3)", target = 3, reward = 600 },
},
weekly = {
{ id = "service", label = "Service actif (3 h)", target = 10800, reward = 1500 },
{ id = "kills", label = "Neutralisations ennemies (50)", target = 50, reward = 2000 },
{ id = "captures", label = "Captures de zone (10)", target = 10, reward = 2500 },
},
},
}


function Progression.XPForLevel(level)
local cfg = Progression.Config
local lvl = math.Clamp(math.floor(tonumber(level) or 1), 1, cfg.maxLevel)
if lvl <= 1 then return 0 end
local steps = lvl - 1
return steps * cfg.firstLevelXP + (steps * (steps - 1) / 2) * cfg.stepXP
end

function Progression.LevelFromXP(xp)
local cfg = Progression.Config
local total = math.max(0, math.floor(tonumber(xp) or 0))
local low, high = 1, cfg.maxLevel
while low < high do
local mid = math.floor((low + high + 1) / 2)
if Progression.XPForLevel(mid) <= total then
low = mid
else
high = mid - 1
end
end
return low
end

function Progression.ProgressInLevel(xp)
local cfg = Progression.Config
local total = math.max(0, math.floor(tonumber(xp) or 0))
local level = Progression.LevelFromXP(total)
if level >= cfg.maxLevel then
return level, 0, 0, 1
end
local floorXP = Progression.XPForLevel(level)
local nextXP = Progression.XPForLevel(level + 1)
local span = math.max(1, nextXP - floorXP)
local current = total - floorXP
return level, current, span, math.Clamp(current / span, 0, 1)
end

