-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/shiny/shared/main.lua
local SHINY_FOLDER = "shiny"
local DATE_PATTERN = "^(%d+)-(%d+)-(%d+)$"

local function toTime(sDate, iHour, iMinute)
	local sYear, sMonth, sDay = string.match(sDate, DATE_PATTERN)

	return os.time({
		year = tonumber(sYear),
		month = tonumber(sMonth),
		day = tonumber(sDay),
		hour = iHour,
		min = iMinute
	})
end

function Aeris.Shiny:GetEventPhase(tEvent)
	if tEvent.starts and os.time() < toTime(tEvent.starts, 0, 0) then return "soon" end
	if tEvent.ends and os.time() > toTime(tEvent.ends, 23, 59) then return "over" end

	return "open"
end

function Aeris.Shiny:GetSkinIndex(sToken)
	local tEvent = self.Config.EventSkins[sToken]
	if tEvent then return tEvent.skin or 0 end

	return sToken == SHINY_FOLDER and 1 or 0
end

function Aeris.Shiny:GetFolder(sToken)
	local tEvent = self.Config.EventSkins[sToken]
	if tEvent then return tEvent.folder or "" end

	return sToken
end

function Aeris.Shiny:GetBodygroups(sToken)
	local tEvent = self.Config.EventSkins[sToken]

	return tEvent and tEvent.bodygroups or {}
end

function Aeris.Shiny:GetModel(sPokemonId, sToken)
	local tEvent = self.Config.EventSkins[sToken]
	if tEvent and tEvent.model and tEvent.pokemon == sPokemonId then return tEvent.model end

	return Aeris.Config.Pokemons[sPokemonId].model
end

function Aeris.Shiny:GetSkins(tData, sPokemonId)
	local tSkins = {
		{id = "normal", category = "normal", name = "Normal", token = "", owned = true},
		{
			id = "shiny",
			category = "shiny",
			name = "Shiny",
			token = SHINY_FOLDER,
			owned = tData.shiny[sPokemonId] ~= nil
		}
	}

	if tData.customs[sPokemonId] then
		tSkins[#tSkins + 1] = {
			id = "custom",
			category = "custom",
			name = "Skin perso",
			token = tData.customs[sPokemonId],
			owned = true
		}
	end

	for sSkinId, tEvent in SortedPairsByMemberValue(self.Config.EventSkins, "name") do
		if tEvent.pokemon ~= sPokemonId then continue end

		local bOwned = tData.events[sSkinId] == true
		tSkins[#tSkins + 1] = {
			id = sSkinId,
			category = "event",
			name = tEvent.name,
			token = sSkinId,
			owned = bOwned,
			event = tEvent,
			claimable = bOwned == false and tEvent.free == true and self:GetEventPhase(tEvent) == "open"
		}
	end

	return tSkins
end

function Aeris.Shiny:FindSkin(tData, sPokemonId, sSkinId)
	for _, tSkin in ipairs(self:GetSkins(tData, sPokemonId)) do
		if tSkin.id == sSkinId then return tSkin end
	end
end

function Aeris.Shiny:GetEquipped(tData, sPokemonId)
	local tChosen = self:FindSkin(tData, sPokemonId, tData.choices[sPokemonId])
	if tChosen and tChosen.owned then return tChosen end

	local sDefault = "normal"
	if tData.customs[sPokemonId] then
		sDefault = "custom"
	elseif tData.shiny[sPokemonId] == true then
		sDefault = "shiny"
	end

	return self:FindSkin(tData, sPokemonId, sDefault)
end

