-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/missions/shared/sh_main.lua
local CFG = Aeris.Missions.Config

function Aeris.Missions:GetGoal(tSlot)
	return CFG.List[tSlot.id].goals[tSlot.rarity]
end

function Aeris.Missions:GetText(tSlot)
	return string.format(CFG.List[tSlot.id].text, self:GetGoal(tSlot))
end

function Aeris.Missions:GetReward(ply, tSlot)
	local tRarity = CFG.Rarities[tSlot.rarity]

	return Aeris.Leveling:GetActivityReward(ply, tRarity, tRarity)
end

