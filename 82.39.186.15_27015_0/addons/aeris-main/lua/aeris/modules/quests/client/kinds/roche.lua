-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/quests/client/kinds/roche.lua
local Quests = Aeris.Quests
local EVENTS, FX = Quests.EVENTS, Quests.FX
local CFG = Quests.Config.List.roche
local LENGTH_BITS, NOTE_BITS = 4, 3
local COLORS = {
	Color(255, 92, 104), Color(255, 196, 64), Color(92, 226, 132), Color(84, 176, 255), Color(196, 116, 255),
}
local FLASH_TIME = 0.55
local HEART = Vector(0, 0, 32)
local IDLE_POWER, FLASH_POWER = 0.16, 1
local WRONG_COLOR = Color(255, 60, 50)
local MIN_TINT = 0.3
local NOTE_SOUND = "aeris/quests/cristal_%d.ogg"

local notes, noteStart, played, struck = {}, 0, 0, 0
local flashes = {}
local wrongAt = 0

local function ring(iCrystal, flVolume)
	flashes[iCrystal] = CurTime()
	local vHeart = Quests:GetCrystalPos(iCrystal) + HEART
	sound.Play(string.format(NOTE_SOUND, iCrystal), vHeart, 80, 100, flVolume)
	FX.Ring(vHeart - HEART, 95, COLORS[iCrystal], 0.6)
	FX.Burst(vHeart, 14, COLORS[iCrystal], 110)
end

local function getFlash(iCrystal)
	return math.Clamp(1 - (CurTime() - (flashes[iCrystal] or 0)) / FLASH_TIME, 0, 1)
end

local function isPlaying()
	return played < #notes
end

hook.Add("Think", "aeris/quests/play-echo", function()
	if not isPlaying() or CurTime() < noteStart + played * CFG.NoteTime then return end

	played = played + 1
	ring(notes[played], 1)
end)

local function reset()
	notes, played, struck = {}, 0, 0
end

Quests.Kinds.roche = {
	Enter = reset,
	Leave = reset,

	GetHint = function()
		if CurTime() - wrongAt < CFG.RoundDelay then return "Raté ! Nouvelle mélodie…" end
		if #notes == 0 or isPlaying() then return "Écoute bien…" end

		return "À toi : note " .. math.min(struck + 1, #notes) .. " sur " .. #notes
	end,

	IsAlert = function()
		return CurTime() - wrongAt < CFG.RoundDelay
	end,

	Decor = {
		model = "models/aeris/donjon/cristal_b.mdl",
		scale = 0.36,
		sink = 4,

		GetPositions = function()
			local tPositions = {}
			for iCrystal = 1, Quests.CRYSTALS do tPositions[iCrystal] = Quests:GetCrystalPos(iCrystal) end

			return tPositions
		end,

		GetYaw = function(iCrystal)
			return iCrystal * 71
		end,

		Draw = function(iCrystal, eModel)
			local cCrystal = COLORS[iCrystal]
			local flPower = Lerp(getFlash(iCrystal), 1, 2.2)
			render.SetColorModulation(
				math.max(cCrystal.r / 255, MIN_TINT) * flPower,
				math.max(cCrystal.g / 255, MIN_TINT) * flPower,
				math.max(cCrystal.b / 255, MIN_TINT) * flPower
			)
			eModel:DrawModel()
			render.SetColorModulation(1, 1, 1)
		end,

		DrawGlow = function(iCrystal, eModel)
			local flFlash = getFlash(iCrystal)
			local vHeart = eModel:GetPos() + HEART
			local flPulse = 1 + 0.15 * math.sin(CurTime() * 1.7 + iCrystal)
			local flPower = Lerp(flFlash, IDLE_POWER, FLASH_POWER) * flPulse
			FX.DrawGlow(vHeart, 110 + 130 * flFlash, COLORS[iCrystal], flPower)
			if flFlash > 0 then FX.Light(20 + iCrystal, vHeart, COLORS[iCrystal], 340, 4 * flFlash) end
		end,
	},

	Events = {
		[EVENTS.Echo] = function(_, iPacked)
			notes = {}
			for iNote = 1, bit.band(iPacked, 15) do
				notes[iNote] = bit.band(bit.rshift(iPacked, LENGTH_BITS + (iNote - 1) * NOTE_BITS), 7)
			end
			noteStart, played, struck = CurTime(), 0, 0
		end,

		[EVENTS.Strike] = function(_, iCrystal)
			struck = struck + 1
			ring(iCrystal, 1)
		end,

		[EVENTS.Wrong] = function(vPos)
			wrongAt = CurTime()
			reset()
			FX.Burst(vPos + HEART, 30, WRONG_COLOR, 170)
			surface.PlaySound("buttons/button10.wav")
		end,

		[EVENTS.Right] = function()
			reset()
			for iCrystal = 1, Quests.CRYSTALS do
				timer.Simple(0.25 + iCrystal * 0.09, function() ring(iCrystal, 0.5) end)
			end
		end,
	},
}

