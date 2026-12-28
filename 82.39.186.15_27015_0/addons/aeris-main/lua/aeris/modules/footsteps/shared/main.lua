-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/footsteps/shared/main.lua
Aeris.Footsteps = Aeris.Footsteps or {}

local Footsteps = Aeris.Footsteps

local SOUND_ROOT = Footsteps.SOUND_ROOT
local SIZE_FALLBACKS = Footsteps.SIZE_FALLBACKS
local SURFACE_MAP = Footsteps.SURFACE_MAP

local function SizeAvailable(sCategory, sSize)
	local tSizes = Footsteps.POKEMON_SIZES and Footsteps.POKEMON_SIZES[sCategory]
	if not tSizes then
		return false
	end

	for _, sHave in ipairs(tSizes) do
		if sHave == sSize then
			return true
		end
	end

	return false
end

local function ResolveSize(sCategory, sSize)
	if SizeAvailable(sCategory, sSize) then
		return sSize
	end

	for _, sFallback in ipairs(SIZE_FALLBACKS[sSize] or {}) do
		if SizeAvailable(sCategory, sFallback) then
			return sFallback
		end
	end

	local tSizes = Footsteps.POKEMON_SIZES and Footsteps.POKEMON_SIZES[sCategory]
	if tSizes and tSizes[1] then
		return tSizes[1]
	end

	return Footsteps.DEFAULT_POKEMON_SIZE
end

local function IsTunnelActive(pPlayer)
	if pPlayer.AerisTunnelActive then
		return true
	end

	return false
end

local function IsInBall(pPlayer)
	if not Aeris.PokemonCatch or not Aeris.PokemonCatch.IsPokemonInBall then
		return false
	end

	return Aeris.PokemonCatch:IsPokemonInBall(pPlayer) == true
end

local function NormalizeSurface(sName)
	if not sName or sName == "" then
		return Footsteps.DEFAULT_SURFACE
	end

	local sLower = string.lower(sName)
	for _, tPair in ipairs(SURFACE_MAP) do
		if string.find(sLower, tPair[1], 1, true) then
			return tPair[2]
		end
	end

	return Footsteps.DEFAULT_SURFACE
end

function Footsteps.GetGroundSurface(pPlayer, vPos)
	local vStart = vPos or pPlayer:GetPos()
	local tTrace = util.TraceLine({
		start = vStart + Vector(0, 0, 16),
		endpos = vStart - Vector(0, 0, 96),
		filter = pPlayer,
		mask = MASK_PLAYERSOLID
	})

	if tTrace.Hit then
		local tSurface = util.GetSurfaceData(tTrace.SurfaceProps or 0)
		if tSurface and tSurface.name and tSurface.name ~= "" then
			return NormalizeSurface(tSurface.name)
		end
	end

	if tTrace.HitTexture and tTrace.HitTexture ~= "**empty**" and tTrace.HitTexture ~= "**displacement**" then
		return NormalizeSurface(tTrace.HitTexture)
	end

	return Footsteps.DEFAULT_SURFACE
end

local MAX_VARIANTS = 3

local function PickVariant(sDir)
	return string.format("%s/%02d.ogg", sDir, math.random(1, MAX_VARIANTS))
end

local function ResolveSurfaceFolder(sSurface)
	local sSurf = sSurface or Footsteps.DEFAULT_SURFACE
	local tSurfaces = Footsteps.SURFACES
	if tSurfaces then
		for _, sHave in ipairs(tSurfaces) do
			if sHave == sSurf then
				return sSurf
			end
		end
	end

	return Footsteps.DEFAULT_SURFACE
end

function Footsteps.ResolvePokemonPath(sCategory, sSize, sSurface)
	local sCat = sCategory or Footsteps.DEFAULT_POKEMON_CATEGORY
	if not Footsteps.POKEMON_SIZES or not Footsteps.POKEMON_SIZES[sCat] then
		sCat = Footsteps.DEFAULT_POKEMON_CATEGORY
	end

	local sSz = ResolveSize(sCat, sSize or Footsteps.DEFAULT_POKEMON_SIZE)
	local sSurf = ResolveSurfaceFolder(sSurface)

	return PickVariant(string.format("%s/pokemon/%s/%s/%s", SOUND_ROOT, sCat, sSz, sSurf))
end

function Footsteps.ResolveFlyPath()
	return Footsteps.FLY_SOUND or (SOUND_ROOT .. "/fly/01.ogg")
end

function Footsteps.GetPokemonId(pPlayer)
	if not pPlayer.GetCharacterType or pPlayer:GetCharacterType() ~= "pokemon" then
		return nil
	end

	local tPokemon = pPlayer.GetCharacterPokemon and pPlayer:GetCharacterPokemon() or nil

	return tPokemon and tPokemon.id or (pPlayer.GetCharacterID and pPlayer:GetCharacterID()) or nil
end

function Footsteps.UsesFlyLocomotion(pPlayer)
	local sId = Footsteps.GetPokemonId(pPlayer)
	if not sId then
		return false
	end

	local tMap = Footsteps.FlyLocomotion

	return tMap and tMap[sId] == "fly"
end

function Footsteps.ShouldUseWingSound(pPlayer)
	if Footsteps.UsesFlyLocomotion(pPlayer) then
		return true
	end

	return pPlayer.GetIsFlying and pPlayer:GetIsFlying() == true
end

function Footsteps.ResolveTrainerPath(sSurface)
	local sSurf = ResolveSurfaceFolder(sSurface)

	return PickVariant(string.format("%s/trainer/%s", SOUND_ROOT, sSurf))
end

function Footsteps.GetPokemonProfile(pPlayer)
	local tPokemon = pPlayer.GetCharacterPokemon and pPlayer:GetCharacterPokemon() or nil
	local sId = tPokemon and tPokemon.id or (pPlayer.GetCharacterID and pPlayer:GetCharacterID()) or nil
	local tOverride = sId and Footsteps.Overrides and Footsteps.Overrides[sId] or nil

	local sCategory = (tOverride and tOverride.category) or Footsteps.DEFAULT_POKEMON_CATEGORY
	local sSize = tOverride and tOverride.size or nil

	if not sSize and tPokemon and tPokemon.tall then
		local nTall = tonumber(tPokemon.tall) or 1
		if nTall < 0.3 then
			sSize = "xss"
		elseif nTall < 0.5 then
			sSize = "xs"
		elseif nTall < 0.8 then
			sSize = "s"
		elseif nTall < 1.4 then
			sSize = "m"
		elseif nTall < 2.5 then
			sSize = "l"
		else
			sSize = "xl"
		end
	end

	sSize = sSize or Footsteps.DEFAULT_POKEMON_SIZE

	return sCategory, sSize
end

function Footsteps.ResolvePath(pPlayer, vPos)
	local sType = pPlayer.GetCharacterType and pPlayer:GetCharacterType() or nil

	if sType == "pokemon" and Footsteps.ShouldUseWingSound(pPlayer) then
		return Footsteps.ResolveFlyPath()
	end

	local sSurface = Footsteps.GetGroundSurface(pPlayer, vPos)

	if sType == "pokemon" then
		local sCategory, sSize = Footsteps.GetPokemonProfile(pPlayer)

		return Footsteps.ResolvePokemonPath(sCategory, sSize, sSurface)
	end

	return Footsteps.ResolveTrainerPath(sSurface)
end

local tFlyNextPlay = {}

local function FlyCooldownKey(pPlayer)
	return pPlayer:SteamID64() or pPlayer:EntIndex()
end

function Footsteps.Play(pPlayer, vPos)
	local bWing = Footsteps.ShouldUseWingSound(pPlayer)
	if bWing then
		local nNow = CurTime()
		local nKey = FlyCooldownKey(pPlayer)
		local nNext = tFlyNextPlay[nKey] or 0
		if nNow < nNext then
			return true
		end

		tFlyNextPlay[nKey] = nNow + (Footsteps.FLY_INTERVAL or 2)
	end

	local sPath = Footsteps.ResolvePath(pPlayer, vPos)
	if not sPath then
		return false
	end

	local nPitchMin = bWing and Footsteps.FLY_PITCH_MIN or Footsteps.PITCH_MIN
	local nPitchMax = bWing and Footsteps.FLY_PITCH_MAX or Footsteps.PITCH_MAX
	local nVolMin = bWing and Footsteps.FLY_VOLUME_MIN or Footsteps.VOLUME
	local nVolMax = bWing and Footsteps.FLY_VOLUME_MAX or Footsteps.VOLUME
	local nPitch = math.random(nPitchMin, nPitchMax)
	local nVolume = nVolMin + (nVolMax - nVolMin) * math.Rand(0, 1)

	pPlayer:EmitSound(sPath, Footsteps.LEVEL, nPitch, nVolume)

	return true
end

hook.Add("PlayerDisconnected", "aeris/footsteps/clear-fly-cooldown", function(pPlayer)
	if not IsValid(pPlayer) then
		return
	end

	tFlyNextPlay[FlyCooldownKey(pPlayer)] = nil
end)

if SERVER then
	timer.Create("aeris/footsteps/fly-mode-wing", 0.1, 0, function()
		for _, pPlayer in player.Iterator() do
			if pPlayer:Alive() and pPlayer:GetIsFlying() then
				Footsteps.Play(pPlayer)
			end
		end
	end)
end

hook.Add("PlayerFootstep", "aeris/footsteps/replace-default", function(pPlayer, vPos, iFoot)
	if not IsValid(pPlayer) then
		return
	end

	if IsTunnelActive(pPlayer) then
		return true
	end

	if IsInBall(pPlayer) then
		return true
	end

	if Aeris.Rollers and Aeris.Rollers.IsActive and Aeris.Rollers:IsActive(pPlayer) and not pPlayer:KeyDown(IN_WALK) then
		return true
	end

	local nMoveType = pPlayer:GetMoveType()
	if nMoveType == MOVETYPE_NONE then
		return true
	end

	if nMoveType == MOVETYPE_NOCLIP then
		return
	end

	if pPlayer.GetIsFlying and pPlayer:GetIsFlying() then
		return true
	end

	if SERVER then
		Footsteps.Play(pPlayer, vPos)
	else
		hook.Run("Aeris:Footsteps:Step", pPlayer, iFoot)
	end

	return true
end)

