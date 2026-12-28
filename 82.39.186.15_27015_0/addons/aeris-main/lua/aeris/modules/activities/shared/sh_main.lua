-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/activities/shared/sh_main.lua
local Activities = Aeris.Activities
local CFG = Activities.Config

Activities.MAX_XP = CFG.XPStep * CFG.MaxLevel * (CFG.MaxLevel - 1) / 2

function Activities:GetLevel(xp)
	for level = 1, CFG.MaxLevel - 1 do
		local needed = CFG.XPStep * level
		if xp < needed then return level, xp, needed end

		xp = xp - needed
	end

	return CFG.MaxLevel, 1, 1
end

function Activities:GetLevelBonus(id, level)
	return CFG.List[id].bonusPerLevel * (level - 1)
end

function Activities:FormatBonus(id, level)
	return string.format(CFG.List[id].bonusText, math.Round(self:GetLevelBonus(id, level) * 100))
end

