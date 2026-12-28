-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/zafx/client/effects.lua
local EVENTS = Aeris.ZaFx.Events
local RESULTS = Aeris.ZaFx.Results
local UNITS_PER_M = 100 / 2.54
local AIM_DISTANCE = 1000
local SHOT_LIFE = 10
local BIG_HEIGHT = 2.5
local HUGE_HEIGHT = 4
local READY_EFFECT = "cmn_ready_foot"
local LAUNCH_MARGIN = 0.02

local tShots = {}
local tShortEffects = {}

Aeris.ZaFx.Names = {}

local function PreloadAttacks()
	local tList = {}
	for _, tAttack in pairs(Aeris.Fight.Attacks) do
		if tAttack.ZaParticle and not Aeris.ZaFx.Names[tAttack.ZaParticle] then
			Aeris.ZaFx.Names[tAttack.ZaParticle] = tAttack.Name
			tList[#tList + 1] = tAttack.ZaParticle
		end
	end

	ZaPcf.Preload(tList)
end

hook.Add("Aeris:Loaded", "Aeris.ZaFx:Preload", PreloadAttacks)

hook.Add("Aeris.Skilltree:LoadoutSynced", "Aeris.ZaFx:PreloadLoadout", function(tLoadout)
	local tFirst = {}
	for _, sId in ipairs(tLoadout) do
		local tAttack = Aeris.Fight.Attacks[sId]
		if tAttack and tAttack.ZaParticle then
			tFirst[tAttack.ZaParticle] = true
		end
	end

	ZaPcf.Prioritize(tFirst)
end)

local function MakeUpdate(pPlayer, tCaster, tTarget)
	return function()
		if not IsValid(pPlayer) or pPlayer:IsDormant() then return end

		tCaster.pos = pPlayer:GetPos()
		tCaster.ang = Angle(0, pPlayer:EyeAngles().y, 0)
		local vAim = pPlayer:IsPlayer() and pPlayer:GetAimVector() or pPlayer:EyeAngles():Forward()
		tTarget.pos = pPlayer:EyePos() + vAim * AIM_DISTANCE
	end
end

local function GetSizeCategory(nHeight)
	return nHeight >= HUGE_HEIGHT and 3 or nHeight >= BIG_HEIGHT and 2 or 1
end

local function FindAttack(sKey)
	for _, tAttack in pairs(Aeris.Fight.Attacks) do
		if tAttack.ZaParticle == sKey then return tAttack end
	end
end

local function ShortenEffects(tEffects, nFull, nCharge)
	local tResult = {}
	for _, tEffect in ipairs(tEffects) do
		if string.find(tEffect.ptcl, READY_EFFECT, 1, true) then continue end

		local bLaunch = tEffect.start_s >= nFull - LAUNCH_MARGIN
		tResult[#tResult + 1] = setmetatable({
			start_s = bLaunch and tEffect.start_s - nFull + nCharge or 0,
			stop_s = tEffect.stop_s and math.max(nCharge, tEffect.stop_s - nFull + nCharge)
		}, {__index = tEffect})
	end

	return tResult
end

local function GetEffects(sKey, eCaster)
	local tAttack = FindAttack(sKey)
	local nCharge = Aeris.ZaFx.GetChargeTime(eCaster, tAttack)
	if nCharge >= tAttack.ChargeTime then return end

	tShortEffects[sKey] = tShortEffects[sKey]
		or ShortenEffects(ZaPcf.Data[sKey].seq.effects, tAttack.ChargeTime, nCharge)

	return tShortEffects[sKey]
end

local function StartShot(iId)
	local sKey = net.ReadString()
	local pPlayer = net.ReadEntity()
	if not IsValid(pPlayer) then return end
	if not ZaPcf.Data[sKey] then return ZaPcf.Prioritize({[sKey] = true}) end

	local vMuzzle = Aeris.ZaFx.GetMuzzleOffset(pPlayer)
	local tCaster = {
		height = Aeris.ZaFx.GetHeight(pPlayer) / UNITS_PER_M,
		nodes = setmetatable({origin = Vector(0, 0, 0), [""] = Vector(0, 0, 0)}, {__index = function() return vMuzzle end})
	}
	local tTarget = {ang = Angle(0, 0, 0)}
	local fnUpdate = MakeUpdate(pPlayer, tCaster, tTarget)
	tCaster.pos, tCaster.ang, tTarget.pos = pPlayer:GetPos(), Angle(0, 0, 0), pPlayer:GetPos()
	fnUpdate()

	tShots[iId] = ZaPcf.PlayAttack(sKey, tCaster, tTarget, {
		clock = CurTime,
		remote = true,
		effects = GetEffects(sKey, pPlayer),
		casterSizeCategory = GetSizeCategory(tCaster.height),
		impactPoint = "bullet",
		update = fnUpdate
	})
	tShots[iId].eCaster = pPlayer
	timer.Create("Aeris.ZaFx:Forget:" .. iId, SHOT_LIFE, 1, function()
		tShots[iId] = nil
	end)
end

local ZONE_SHOTS = {
	target = true,
	front = true
}

local function MakeHome(tShot, eTarget)
	local tAttack = FindAttack(tShot.key)
	local bZone = ZONE_SHOTS[tAttack.Shot] == true
	local eCaster = tShot.eCaster

	return {
		isZone = bZone,
		point = function()
			if not IsValid(eTarget) or eTarget:IsDormant() then return end
			if not bZone then return eTarget:WorldSpaceCenter() end
			if IsValid(eCaster) and Aeris.Fight.IsBehindWall(eCaster, eTarget) then return end

			return Aeris.ZaFx.GetZonePoint(eTarget, tAttack)
		end
	}
end

local HANDLERS = {
	[EVENTS.Start] = StartShot,
	[EVENTS.Launch] = function(iId)
		local vStart, vDir = net.ReadVector(), net.ReadNormal()
		local nSpeed, nRange = net.ReadUInt(13), net.ReadUInt(13)
		local eTarget, tShot = net.ReadEntity(), tShots[iId]
		if tShot then
			ZaPcf.Launch(tShot, vStart, vDir, nSpeed, nRange, IsValid(eTarget) and MakeHome(tShot, eTarget) or nil)
		end
	end,
	[EVENTS.Impact] = function(iId)
		local vPos, iResult = net.ReadVector(), net.ReadUInt(2)
		local tShot = tShots[iId]
		if not tShot then return end
		if iResult == RESULTS.Touch then return ZaPcf.Touch(tShot, vPos) end

		local tHits = iResult == RESULTS.Hit and {"normal"} or {}
		ZaPcf.Impact(tShot, vPos, iResult ~= RESULTS.Fade, tHits, iResult == RESULTS.Wall)
	end,
	[EVENTS.Cancel] = function(iId)
		if tShots[iId] then
			ZaPcf.Cancel(tShots[iId])
		end
	end,
	[EVENTS.Untrack] = function(iId)
		if tShots[iId] then
			ZaPcf.Untrack(tShots[iId])
		end
	end
}

net.Receive(Aeris.ZaFx.NetEvent, function()
	local iEvent, iId = net.ReadUInt(3), net.ReadUInt(16)
	HANDLERS[iEvent](iId)
end)

