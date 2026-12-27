-- oink.industries
-- lua source: @paradox/gamemode/librairies/level/sh_init.lua
local PLAYER = FindMetaTable("Player")
local MAX_LEVEL = 99
Paradox.MAX_PLAYER_LEVEL = MAX_LEVEL

local xpTable = {}
for level = 0, MAX_LEVEL do
local nextLevel = 10 + ((level + 1) * (level + 2) * 90)
xpTable[level] = math.ceil((xpTable[level - 1] or 0) + nextLevel)
end
for level = 96, MAX_LEVEL do xpTable[level] = 999999999 end

function Paradox:XPForLevel(level)
if level == 1 then return 0 end
if level >= 2 and level <= MAX_LEVEL then return xpTable[level - 1] end
end

function Paradox:XPToLevel(xp)
if xp < xpTable[1] then return 1, xp / xpTable[1], xp end
for level = 2, MAX_LEVEL do
local startXP, nextXP = xpTable[level - 1], xpTable[level]
if xp < nextXP then
local leftover = xp - startXP
return level, leftover / (nextXP - startXP), leftover
end
end
return MAX_LEVEL, 0, 0
end

function PLAYER:HasLevel(level)
return self:GetLevel() >= level
end

function PLAYER:GetLevelProgress()
local level = math.max(1, self:GetLevel())
if level >= MAX_LEVEL then return 0, 0, 1 end
local startXP = Paradox:XPForLevel(level)
local nextXP = Paradox:XPForLevel(level + 1)
if startXP == nextXP then startXP = 0 end
local needed = nextXP - startXP
local xp = math.min(needed, math.max(0, self:GetXP() - startXP))
return xp, needed, xp / needed
end

