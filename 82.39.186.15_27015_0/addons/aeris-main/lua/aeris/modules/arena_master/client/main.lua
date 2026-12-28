-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/arena_master/client/main.lua
local CHECK_INTERVAL = 0.5

local tEffects = {}

local function GetArenaParticle(pPlayer)
	if pPlayer:GetCharacterType() ~= "trainer" then return end

	local iSlot = pPlayer:GetCharacterSlot()
	if not iSlot then return end

	local sArena = Aeris.ArenaMaster.Config.Masters[pPlayer:SteamID64() .. ":" .. iSlot]

	return sArena and Aeris.ArenaMaster.Config.Arenas[sArena]
end

local function StopEffect(pPlayer)
	local tEffect = tEffects[pPlayer]
	if not tEffect then return end

	if tEffect.effect:IsValid() then
		tEffect.effect:StopEmission()
	end

	tEffects[pPlayer] = nil
end

local function UpdatePlayer(pPlayer)
	local sParticle = pPlayer:InPVP() and pPlayer:Alive() and not pPlayer:IsDormant() and GetArenaParticle(pPlayer)
	local tEffect = tEffects[pPlayer]

	if not sParticle then
		StopEffect(pPlayer)

		return
	end

	if tEffect and tEffect.particle == sParticle and tEffect.effect:IsValid() then return end

	StopEffect(pPlayer)

	local eEffect = CreateParticleSystem(pPlayer, sParticle, PATTACH_ABSORIGIN_FOLLOW)
	if not eEffect then return end

	tEffects[pPlayer] = {
		particle = sParticle,
		effect = eEffect
	}
end

timer.Create("aeris/arena-master/update-particles", CHECK_INTERVAL, 0, function()
	for pPlayer in pairs(tEffects) do
		if not IsValid(pPlayer) then
			StopEffect(pPlayer)
		end
	end

	for _, pPlayer in player.Iterator() do
		UpdatePlayer(pPlayer)
	end
end)

