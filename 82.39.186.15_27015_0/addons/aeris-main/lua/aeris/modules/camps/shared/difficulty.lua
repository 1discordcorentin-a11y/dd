-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/camps/shared/difficulty.lua
function Aeris.Camps:GetDifficulty(iMaxLevel)
	local tDifficulties = self.Config.Difficulties
	for _, tDifficulty in ipairs(tDifficulties) do
		if iMaxLevel <= tDifficulty.maxLevel then return tDifficulty end
	end

	return tDifficulties[#tDifficulties]
end

