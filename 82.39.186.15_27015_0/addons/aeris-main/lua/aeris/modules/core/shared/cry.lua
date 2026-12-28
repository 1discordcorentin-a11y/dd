-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/shared/cry.lua
Aeris.Cry = Aeris.Cry or {}

local SOUND_LEVEL = 75
local UI_SOUND_LEVEL = 0
local DEFAULT_VOLUME = 0.4
local DEFAULT_PITCH = 100

function Aeris.Cry.GetPath(sPokemonId)
	if not isstring(sPokemonId) or sPokemonId == "" then return end

	return "aeris/cries/" .. sPokemonId .. ".ogg"
end

local function clampPitch(nPitch)
	return math.Clamp(math.floor(nPitch or DEFAULT_PITCH), 0, 255)
end

function Aeris.Cry.Play(ent, sPokemonId, nVolume, nPitch)
	local sPath = Aeris.Cry.GetPath(sPokemonId)
	if not sPath then return end
	if not IsValid(ent) then return end

	nVolume = nVolume or DEFAULT_VOLUME
	nPitch = clampPitch(nPitch)
	util.PrecacheSound(sPath)
	ent:EmitSound(sPath, SOUND_LEVEL, nPitch, nVolume)
end

function Aeris.Cry.PlayLocal(sPokemonId, nVolume, nPitch)
	if SERVER then return end

	local sPath = Aeris.Cry.GetPath(sPokemonId)
	if not sPath then return end

	local pLocal = LocalPlayer()
	if not IsValid(pLocal) then return end

	nVolume = nVolume or DEFAULT_VOLUME
	nPitch = clampPitch(nPitch)
	util.PrecacheSound(sPath)
	pLocal:EmitSound(sPath, UI_SOUND_LEVEL, nPitch, nVolume)
end

