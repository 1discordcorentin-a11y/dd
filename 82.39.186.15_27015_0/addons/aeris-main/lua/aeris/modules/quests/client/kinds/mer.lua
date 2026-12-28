-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/quests/client/kinds/mer.lua
local Quests = Aeris.Quests
local EVENTS, FX = Quests.EVENTS, Quests.FX
local FISH_CLASS = "ent_aeris_quest_fish"
local GOLD = Color(255, 200, 70)
local MARKER_LIFT = Vector(0, 0, 70)
local MOODS = {[0] = "Approche-toi de Magicarpe", [1] = "Il file ! Ne le lâche pas", [2] = "Il est essoufflé : vas-y !"}

local eFish

local function getFish()
	if IsValid(eFish) and eFish:IsMine() then return eFish end

	for _, eFound in ipairs(ents.FindByClass(FISH_CLASS)) do
		if eFound.IsMine and eFound:IsMine() then
			eFish = eFound

			return eFish
		end
	end
end

Quests.Kinds.mer = {
	GetMarker = function()
		local eFound = getFish()
		if not eFound then return end

		eFound:UpdatePose()

		return eFound.vDrawn + MARKER_LIFT
	end,

	GetHint = function()
		if not Aeris.Surf:GetBoard(LocalPlayer()) then return "Nage en surface, puis clic droit : planche" end

		local eFound = getFish()

		return eFound and MOODS[eFound:GetMood()]
	end,

	Events = {
		[EVENTS.Miss] = function(vPos)
			vPos.z = Aeris.Surf:GetSeaLevel()
			FX.Splash(vPos, 10, 120)
			sound.Play("ambient/water/water_splash3.wav", vPos, 65, 120, 0.4)
		end,

		[EVENTS.Touch] = function(vPos)
			FX.Splash(vPos, 30, 230)
			FX.Burst(vPos + Vector(0, 0, 20), 24, GOLD, 190)
			FX.Ring(vPos, 190, GOLD, 0.7)
			surface.PlaySound("buttons/button9.wav")
		end,

		[EVENTS.Caught] = function(vPos)
			FX.Splash(vPos, 45, 280)
			FX.Burst(vPos + Vector(0, 0, 20), 60, GOLD, 260)
			FX.Ring(vPos, 320, GOLD, 1)
			surface.PlaySound("buttons/bell1.wav")
		end,
	},
}

