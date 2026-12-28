-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/helpers.lua
local meta = FindMetaTable("Player")

function meta:getKojinWep()
    local eWep = self:GetWeapon("aeris_fight_base")
    if IsValid(eWep) then return eWep end
    return nil
end

function meta:GetFightWeapon()
    return self:getKojinWep()
end

if SERVER then
    util.AddNetworkString("Kojin:Fight:DrawWorldModel")
    util.AddNetworkString("Aeris.Fight:SimulateMovement")
    util.AddNetworkString("Aeris.Fight:StopSimulateMovement")
    util.AddNetworkString("Aeris.Fight:AddTimer")
    util.AddNetworkString("Aeris.Fight:RemoveTimer")

    function meta:AddDefense(nAmount, nDuration, fnCallback)
        nAmount = nAmount or 0
        nDuration = nDuration or 0
        fnCallback = fnCallback or function() end

        self:SetNW2Int("Aeris:Shield", self:GetNW2Int("Aeris:Shield", 0) + nAmount)

        timer.Simple(nDuration, function()
            if not IsValid(self) then return end

            local nShield = self:GetNW2Int("Aeris:Shield", 0)
            if nShield > 0 then
                if nShield < nAmount then
                    self:SetNW2Int("Aeris:Shield", 0)
                else
                    self:SetNW2Int("Aeris:Shield", nShield - nAmount)
                end
            end

            fnCallback(self)
        end)
    end

    function meta:AddTimer(sName, nTimeEnd, nTimeStart, tArgs)
        tArgs = tArgs or {}
        self.AerisFightTimers = self.AerisFightTimers or {}

        local iID = #self.AerisFightTimers + 1
        self.AerisFightTimers[iID] = {
            name = sName,
            timeEnd = nTimeEnd,
            timeStart = nTimeStart,
        }

        for sKey, xValue in pairs(tArgs) do
            self.AerisFightTimers[iID][sKey] = xValue
        end

        net.Start("Aeris.Fight:AddTimer")
            net.WriteUInt(iID, 16)
            net.WriteString(sName)
            net.WriteFloat(nTimeEnd)
            net.WriteFloat(nTimeStart)
        net.Send(self)

        if nTimeEnd and nTimeEnd > 0 and nTimeStart then
            timer.Create("Aeris.Fight:Timer:" .. iID .. ":" .. self:SteamID64(), math.max(0, nTimeEnd - nTimeStart), 1, function()
                if IsValid(self) then
                    self:RemoveTimer(iID)
                end
            end)
        end

        return iID
    end

    function meta:RemoveTimer(iID)
        self.AerisFightTimers = self.AerisFightTimers or {}
        if not self.AerisFightTimers[iID] then return end

        self.AerisFightTimers[iID] = nil
        timer.Remove("Aeris.Fight:Timer:" .. iID .. ":" .. self:SteamID64())

        net.Start("Aeris.Fight:RemoveTimer")
            net.WriteUInt(iID, 16)
        net.Send(self)
    end

end

function meta:SimulateMovement(vDirection, nSpeed, nTime)
    self.SimulateMovementTable = {
        direction = vDirection,
        speed = nSpeed,
        time = nTime,
        endTime = CurTime() + (nTime or 0),
    }

    if nTime and nTime > 0 then
        timer.Create("Aeris.Fight:SimulateMovement:" .. self:SteamID64(), nTime, 1, function()
            if IsValid(self) then
                self.SimulateMovementTable = nil
            end
        end)
    end

    if SERVER then
        net.Start("Aeris.Fight:SimulateMovement")
            net.WriteVector(vDirection)
            net.WriteFloat(nSpeed)
            net.WriteFloat(nTime or 0)
        net.Send(self)
    end
end

function meta:StopSimulateMovement()
    self.SimulateMovementTable = nil
    timer.Remove("Aeris.Fight:SimulateMovement:" .. self:SteamID64())

    if SERVER then
        net.Start("Aeris.Fight:StopSimulateMovement")
        net.Send(self)
    end
end

function meta:IsCharging()
    return self.SimulateMovementTable and true or false
end

hook.Add("StartCommand", "Aeris.Fight:SimulateMovementStartCommand", function(pPlayer, tCmd)
    if pPlayer.SimulateMovementTable then
        tCmd:SetForwardMove(0)
    end
end)

function Aeris.Fight.SimpleTrace(pPlayer, nDistance, nSize)
	if not IsValid(pPlayer) then return end

	local vOrigin = pPlayer:EyePos()
	local vDir = pPlayer:GetAimVector()

	if nSize then
		return util.TraceHull({
			start = vOrigin,
			endpos = vOrigin + vDir * nDistance,
			filter = pPlayer,
			mins = Vector(-nSize, -nSize, -nSize),
			maxs = Vector(nSize, nSize, nSize),
			ignoreworld = true
		})
	end

	return util.TraceLine({
		start = vOrigin,
		endpos = vOrigin + vDir * nDistance,
		filter = pPlayer,
	})
end

function Aeris.Fight.IsBehindWall(pPlayer, pTarget)
	local vEye = pPlayer:EyePos()
	local tTrace = {
		start = vEye,
		endpos = pTarget:WorldSpaceCenter(),
		mask = MASK_SOLID_BRUSHONLY,
		filter = {pPlayer, pTarget},
	}
	if not util.TraceLine(tTrace).Hit then return false end

	tTrace.endpos = pTarget:EyePos()

	return util.TraceLine(tTrace).Hit
end

function Aeris.Fight.GetAimedPlayer(pPlayer, nDistance, nSize)
	if not IsValid(pPlayer) then return end

	local pTarget = Aeris.Fight.GetLockedTarget(pPlayer)
	if pTarget then
		if not Aeris.Fight.IsWithinReach(pPlayer, pTarget, nDistance) then return end
	else
		pTarget = Aeris.Fight.SimpleTrace(pPlayer, nDistance, nSize).Entity
	end
	if not Aeris.Fight.IsTarget(pTarget) or not pTarget:Alive() or Aeris.Fight.IsFriendly(pPlayer, pTarget) then
		return
	end
	if Aeris.Fight.IsBehindWall(pPlayer, pTarget) then return end

	return pTarget
end

Aeris.Fight.TargetAimAttacks = Aeris.Fight.TargetAimAttacks or {}

local function NormalizeTargetList(xTargets)
	if not xTargets then return {} end
	if IsValid(xTargets) then return {xTargets} end

	local tTargets = {}
	for _, pTarget in ipairs(xTargets) do
		if Aeris.Fight.IsTarget(pTarget) and pTarget:Alive() then
			tTargets[#tTargets + 1] = pTarget
		end
	end

	return tTargets
end

function Aeris.Fight.GetTargetAimSelection(pPlayer, sAttackID)
	local tData = Aeris.Fight.TargetAimAttacks[sAttackID]
	if not tData or not IsValid(pPlayer) then return {} end

	local tTargets = NormalizeTargetList(tData.getTargets(pPlayer))
	local nMax = tData.maxSelected or 1

	if nMax == 1 then
		if #tTargets == 0 then return {} end

		return {tTargets[1]}
	end

	if nMax > 0 and #tTargets > nMax then
		local tLimited = {}
		for i = 1, nMax do
			tLimited[i] = tTargets[i]
		end

		return tLimited
	end

	return tTargets
end

function Aeris.Fight.HasTargetAimSelection(pPlayer, sAttackID)
	return #Aeris.Fight.GetTargetAimSelection(pPlayer, sAttackID) > 0
end

function Aeris.Fight.RegisterTargetAimPreview(sId, sAttackID, sType, nMaxSelected, fnGetTargets)
	Aeris.Fight.TargetAimAttacks[sAttackID] = {
		id = sId,
		type = sType,
		maxSelected = nMaxSelected or 1,
		getTargets = fnGetTargets
	}

	if not CLIENT then return end

	local bSingleTarget = (nMaxSelected or 1) == 1
	local HALO_BLUR = 5
	local HALO_PASSES = 2
	local tType = Aeris.Config and Aeris.Config.PokemonTypes and Aeris.Config.PokemonTypes[sType]
	local cBase = tType and tType.color1
	local cHaloColor = cBase and Color(cBase.r, cBase.g, cBase.b) or Color(255, 255, 255)

	local function GetAimPreviewHaloColor()
		cHaloColor.a = 255 * (0.9 + 0.1 * math.sin(CurTime() * 5))

		return cHaloColor
	end

	local function ShouldDrawAimPreview(pLocal)
		if not IsValid(pLocal) or not pLocal:Alive() then return false end
		if pLocal:GetFightSelectedAttack() ~= sAttackID then return false end

		local eWeapon = pLocal:GetActiveWeapon()
		if not IsValid(eWeapon) or eWeapon:GetClass() ~= "aeris_fight_base" then return false end

		return true
	end

	hook.Add("PreDrawHalos", "Aeris.Fight:" .. sId .. "Target", function()
		local pLocal = LocalPlayer()
		if not ShouldDrawAimPreview(pLocal) then return end

		local tTargets = Aeris.Fight.GetTargetAimSelection(pLocal, sAttackID)
		if #tTargets == 0 then return end

		halo.Add(tTargets, GetAimPreviewHaloColor(), HALO_BLUR, HALO_BLUR, HALO_PASSES, true, true)
	end)

	hook.Add("HUDPaint", "Aeris.Fight:" .. sId .. "TargetSelect", function()
		if Aeris.HUD and Aeris.HUD.ShouldDraw and not Aeris.HUD.ShouldDraw() then return end

		local pLocal = LocalPlayer()
		if not ShouldDrawAimPreview(pLocal) then return end

		local tTargets = Aeris.Fight.GetTargetAimSelection(pLocal, sAttackID)
		local nMax = nMaxSelected or 1
		if not bSingleTarget and (not nMaxSelected or nMaxSelected <= 0) then
			nMax = math.max(#tTargets, 1)
		end

		draw.SimpleText(
			"Sélectionné " .. math.min(#tTargets, nMax) .. "/" .. nMax,
			Aeris:Font(18, "Medium"),
			ScrW() / 2 + RY(20),
			ScrH() * 0.55,
			color_white,
			TEXT_ALIGN_LEFT,
			TEXT_ALIGN_CENTER
		)
	end)
end

hook.Add("StartCommand", "Aeris.Fight:ForcedViewAngle", function(pPlayer, tCmd)
	if not pPlayer.forcedViewAngle then return end

	if pPlayer.forceViewAngleTime and CurTime() > pPlayer.forceViewAngleTime then
		pPlayer.forcedViewAngle = nil
		pPlayer.forceViewAngleTime = nil

		return
	end

	tCmd:SetViewAngles(pPlayer.forcedViewAngle)
end)

hook.Add("Move", "Aeris.Fight:SimulateMovementMove", function(pPlayer, tMove)
    if not pPlayer.SimulateMovementTable then return end

    local nSpeed = pPlayer.SimulateMovementTable.speed
    local vDirection = pPlayer.SimulateMovementTable.direction

    if vDirection:Length2DSqr() == 0 then
        local aDir = Angle(pPlayer:EyeAngles().p)
        aDir.p = math.Clamp(aDir.p, 10, 90)
        vDirection = aDir:Forward()
        vDirection:Normalize()
    end

    local aYaw = Angle(0, Aeris.Fight.GetLungeYaw(pPlayer, tMove), 0)
    local vForward = LocalToWorld(Vector(5000000, 0, 0), angle_zero, pPlayer:GetPos(), aYaw):GetNormalized()
    local vRight = LocalToWorld(Vector(0, 5000000, 0), angle_zero, pPlayer:GetPos(), aYaw):GetNormalized()
    local vUp = LocalToWorld(Vector(0, 0, 5000000), angle_zero, pPlayer:GetPos(), aYaw):GetNormalized()

    local vGravity = vector_origin
    if pPlayer.SimulateMovementTable.direction:Length2DSqr() ~= 0 and not pPlayer:OnGround() then
        nSpeed = nSpeed / 1.8
        vGravity = Vector(0, 0, math.min(0, tMove:GetVelocity().z)) + Vector(0, 0, -9.8) * FrameTime()
    end

    if vDirection.x > 0 then
        nSpeed = Aeris.Fight.GetLungeSpeed(pPlayer, tMove, nSpeed)
    end

    tMove:SetVelocity(
        vForward * vDirection.x * nSpeed
        + vRight * vDirection.y * nSpeed
        + vUp * vDirection.z * nSpeed
        + vGravity
    )
    tMove:SetMaxSpeed(nSpeed)
    tMove:SetMaxClientSpeed(nSpeed)
end)

if CLIENT then
    net.Receive("Aeris.Fight:SimulateMovement", function()
        local vDirection = net.ReadVector()
        local nSpeed = net.ReadFloat()
        local nTime = net.ReadFloat()
        LocalPlayer():SimulateMovement(vDirection, nSpeed, nTime)
    end)

    net.Receive("Aeris.Fight:StopSimulateMovement", function()
        LocalPlayer():StopSimulateMovement()
    end)

    net.Receive("Aeris.Fight:AddTimer", function()
        local iID = net.ReadUInt(16)
        local sName = net.ReadString()
        local nTimeEnd = net.ReadFloat()
        local nTimeStart = net.ReadFloat()

        LocalPlayer().AerisFightTimers = LocalPlayer().AerisFightTimers or {}
        LocalPlayer().AerisFightTimers[iID] = {
            name = sName,
            timeEnd = nTimeEnd,
            timeStart = nTimeStart,
        }
    end)

    net.Receive("Aeris.Fight:RemoveTimer", function()
        local iID = net.ReadUInt(16)
        if LocalPlayer().AerisFightTimers then
            LocalPlayer().AerisFightTimers[iID] = nil
        end
    end)
end

if SERVER then
	util.AddNetworkString("Aeris.Fight:TravelParticle")
end

function Aeris.Fight.SendTravelParticle(sParticle, vStart, eTarget, nTravel)
	net.Start("Aeris.Fight:TravelParticle")
	net.WriteString(sParticle)
	net.WriteVector(vStart)
	net.WriteEntity(eTarget)
	net.WriteFloat(nTravel)
	net.Broadcast()
end

if CLIENT then
	local nOrbId = 0

	net.Receive("Aeris.Fight:TravelParticle", function()
		local sParticle = net.ReadString()
		local vStart = net.ReadVector()
		local eTarget = net.ReadEntity()
		local nTravel = math.max(net.ReadFloat(), 0.05)

		local fxOrb = CreateParticleSystemNoEntity(sParticle, vStart)
		if not IsValid(fxOrb) then return end

		nOrbId = nOrbId + 1
		local sHook = "Aeris.Fight:TravelParticle:" .. nOrbId
		local nStart = CurTime()
		local vEnd = vStart

		hook.Add("Think", sHook, function()
			local nFrac = (CurTime() - nStart) / nTravel

			if nFrac >= 1 or not IsValid(fxOrb) then
				if IsValid(fxOrb) then fxOrb:StopEmission() end
				hook.Remove("Think", sHook)

				return
			end

			if IsValid(eTarget) then
				vEnd = eTarget:WorldSpaceCenter()
			end

			fxOrb:SetControlPoint(0, LerpVector(nFrac, vStart, vEnd))
		end)
	end)
end

