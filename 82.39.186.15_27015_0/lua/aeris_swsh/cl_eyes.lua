-- oink.industries
-- lua source: lua/aeris_swsh/cl_eyes.lua
-- Expressions des yeux SwSh : le proxy « AerisSwshEye » choisit la case d'atlas ($frame du VTF des yeux)
-- d'après l'anim SwSh de la séquence courante, sinon un clignement à intervalle aléatoire.
local EYES_PATH = "aeris_swsh/eyes/"
local BLINK_DELAY_MIN = 2
local BLINK_DELAY_MAX = 6
local REST_CELL = 0

local CurTime = CurTime
local IsValid = IsValid
local mathFloor = math.floor

local eyeData = {}
local nextBlink = setmetatable({}, {__mode = "k"})

for _, fileName in ipairs(file.Find(EYES_PATH .. "*.lua", "LUA")) do
	local data = include(EYES_PATH .. fileName)
	if data then
		eyeData[data.model] = data
	end
end

-- Pistes en paires {case, durée} ; au-delà de la fin, la dernière case reste affichée.
local function getTrackCell(track, frame)
	local pos = 0

	for i = 1, #track, 2 do
		pos = pos + track[i + 1]
		if frame < pos then return track[i] end
	end

	return track[#track - 1]
end

local function getBlinkCell(ent, data)
	local now = CurTime()
	local start = nextBlink[ent]
	if not start then
		nextBlink[ent] = now + math.Rand(BLINK_DELAY_MIN, BLINK_DELAY_MAX)

		return REST_CELL
	end

	local frame = mathFloor((now - start) * data.blinkFps)
	if frame < 0 then return REST_CELL end

	if frame >= #data.blink then
		nextBlink[ent] = now + math.Rand(BLINK_DELAY_MIN, BLINK_DELAY_MAX)

		return REST_CELL
	end

	return data.blink[frame + 1]
end

local function getEyeCell(ent, eyeMat)
	local data = eyeData[ent:GetModel()]
	if not data then return REST_CELL end

	local seqName = ent:GetSequenceName(ent:GetSequence())
	local anim = data.anims[data.sequences[seqName] or seqName]
	local track = anim and anim[eyeMat]
	if not track then return getBlinkCell(ent, data) end

	local frame = mathFloor(ent:GetCycle() * (anim.frames - 1) + 0.5)

	return getTrackCell(track, frame)
end

matproxy.Add({
	name = "AerisSwshEye",
	init = function(self, mat, values)
		self.EyeMat = values.eyemat
	end,
	bind = function(self, mat, ent)
		if not IsValid(ent) then return end

		mat:SetInt("$frame", getEyeCell(ent, self.EyeMat))
	end
})

