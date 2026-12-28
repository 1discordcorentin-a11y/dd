-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fight/shared/animation.lua
local meta = FindMetaTable("Player")

if SERVER then
    util.AddNetworkString("Kojin:Animation")
    util.AddNetworkString("Kojin:ResetAnimation")
end

function meta:Animation(sequence, animTable, cb)
    animTable = animTable or {}

    local seqId, duration = self:LookupSequence(sequence)

    if not seqId or seqId < 0 then return end

    if self.currentTimerId and timer.Exists(self.currentTimerId) then
        timer.Remove(self.currentTimerId)
    end

    self.animCallbacks = self.animCallbacks or {}
	if not self.bCalledAnimCallback and self.seqOverride and self.animCallbacks[self.seqOverride] then
		self.bCalledAnimCallback = true
		self.animCallbacks[self.seqOverride](2, 100)
		self.bCalledAnimCallback = false
	end

    self.animCallbacks[seqId] = cb
    self.seqRate = animTable.rateFloat or 1
    self.seqStart = animTable.startFloat or 0
    self.seqEnd = animTable.endFloat or 1
    self.seqOverride = seqId
    self.seqLoop = animTable.isLooped
	self.seqCurTime = CurTime()

    duration = (duration - (1 - (self.seqEnd - self.seqStart)) * duration) / self.seqRate - FrameTime() * 10

    self:SetCycle(self.seqStart)

    self.currentTimerId = "Anim:Kojin:" .. self:EntIndex()
    if self.seqLoop then
		if self.seqStart == 0 and self.seqEnd == 1 then
            timer.Remove(self.currentTimerId)
		else
            timer.Remove(self.currentTimerId)
			timer.Create(self.currentTimerId, duration, 0, function()
				if not IsValid(self) then return end

				self:SetCycle(self.seqStart or 0)
			end)
		end
    else
        timer.Create(self.currentTimerId, duration-0.3, 1, function()
			if not IsValid(self) then return end
			local actual = self.seqOverride
            self.seqRate = nil
            self.seqStart = nil
            self.seqOverride = nil

			if not self.bCalledAnimCallback and actual and self.animCallbacks[actual] then
				self.bCalledAnimCallback = true
				self.animCallbacks[actual](2, 100)
				self.bCalledAnimCallback = false
			end
        end)
    end

    if SERVER then
        net.Start("Kojin:Animation")
            net.WriteEntity(self)
            net.WriteString(sequence)
            net.WriteFloat(self.seqRate)
            net.WriteFloat(self.seqStart)
            net.WriteFloat(self.seqEnd)
            net.WriteBool(self.seqLoop)
        net.SendPVS(self:GetPos())
    end

    return duration
end

function meta:GetAnimName()
    return self.seqOverride and self:GetSequenceName(self.seqOverride) or nil
end

function meta:ResetAnimation()
    if self.seqOverride != nil then
        local nActual = self.seqOverride
        self.seqRate = nil
        self.seqStart = nil

        self.animCallbacks = self.animCallbacks or {}
        if not self.bCalledAnimCallback and nActual and self.animCallbacks[nActual] then
            self.bCalledAnimCallback = true
            self.animCallbacks[nActual](2, 100)
            self.bCalledAnimCallback = false
        end

        timer.Remove("Anim:Kojin:" .. self:EntIndex())
		self.seqOverride = nil
    end

    if SERVER then
        net.Start("Kojin:ResetAnimation")
        net.WriteEntity(self)
        net.SendPVS(self:GetPos())
    end
end

if CLIENT then
    net.Receive("Kojin:Animation", function()
        local pPlayer = net.ReadEntity()
        local sSequence = net.ReadString()
        local flRate = net.ReadFloat()
        local flStart = net.ReadFloat()
        local flEnd = net.ReadFloat()
        local bLoop = net.ReadBool()

        if not IsValid(pPlayer) then return end

        pPlayer:Animation(sSequence, {
            rateFloat = flRate,
            startFloat = flStart,
            endFloat = flEnd,
            isLooped = bLoop,
        })
    end)

    net.Receive("Kojin:ResetAnimation", function()
        local pPlayer = net.ReadEntity()
        if not IsValid(pPlayer) then return end
        pPlayer:ResetAnimation()
    end)

    hook.Add("NotifyShouldTransmit", "Kojin:NotifyShouldTransmit:ResetAnimation", function(ply, shouldtransmit)
        if not ply:IsPlayer() or not shouldtransmit then return end
        if not ply:Alive() then
        else
            ply:ResetAnimation()
        end
    end)
end

local animRates = {}
function meta:SetAnimationSpeed(animSpeed)
	animRates[self] = animSpeed or 1
end

function meta:HandleOverrideAnimation()
	return -1, self.seqOverride
end

local CROUCH_FALLBACKS = {
	[ACT_MP_CROUCH_IDLE] = {crouch = ACT_HL2MP_IDLE_CROUCH, stand = ACT_MP_STAND_IDLE},
	[ACT_MP_CROUCHWALK] = {crouch = ACT_HL2MP_WALK_CROUCH, stand = ACT_MP_WALK}
}

local SLEEP_SEQUENCE = "kw21_sleepA01"
local DROWSE_SEQUENCE = "kw20_drowseB01"
local DROWSE_MODELS = {
	["models/aeris/swsh/chenipan.mdl"] = true,
	["models/aeris/swsh/cremy.mdl"] = true,
	["models/aeris/swsh/dracaufeu.mdl"] = true,
	["models/aeris/swsh/fantyrm.mdl"] = true,
	["models/aeris/swsh/galvagla.mdl"] = true,
	["models/aeris/swsh/krakos.mdl"] = true,
	["models/aeris/swsh/larvadar.mdl"] = true,
	["models/aeris/swsh/limonde.mdl"] = true,
	["models/aeris/swsh/loupio.mdl"] = true,
	["models/aeris/swsh/okeoke.mdl"] = true,
	["models/aeris/swsh/palarticho.mdl"] = true,
	["models/aeris/swsh/pm0050_61.mdl"] = true,
	["models/aeris/swsh/pm0078_00_31.mdl"] = true,
	["models/aeris/swsh/pm0562_00_31.mdl"] = true,
	["models/aeris/swsh/pm0802_00.mdl"] = true,
	["models/aeris/swsh/pm0968_00_00.mdl"] = true,
	["models/aeris/swsh/reptincel.mdl"] = true,
	["models/aeris/swsh/roublenard.mdl"] = true,
	["models/aeris/swsh/tic.mdl"] = true,
	["models/aeris/swsh/tritosor.mdl"] = true,
	["models/aeris/swsh/tutafeh.mdl"] = true,
	["models/aeris/swsh/tutankafer.mdl"] = true,
	["models/aeris/swsh/voltoutou.mdl"] = true
}

local function getRestSequence(ply)
	local sleepSequence = ply:LookupSequence(SLEEP_SEQUENCE)
	if sleepSequence >= 0 then return sleepSequence end
	if not DROWSE_MODELS[ply:GetModel()] then return -1 end

	return ply:LookupSequence(DROWSE_SEQUENCE)
end

local function getSupportedActivity(ply, activity)
	local fallback = CROUCH_FALLBACKS[activity]
	if not fallback or ply:SelectWeightedSequence(fallback.crouch) >= 0 then return activity end

	return fallback.stand
end

local function loadFunctions()
	if not GAMEMODE then return end

	function GAMEMODE:CalcMainActivity(ply, vel)
		local plyTable = ply:GetTable()
		plyTable.CalcIdeal = ACT_MP_STAND_IDLE
		plyTable.CalcSeqOverride = -1

		self:HandlePlayerLanding(ply, vel, plyTable.m_bWasOnGround)

		if (not ply.seqOverride) and !(self:HandlePlayerNoClipping(ply, vel, plyTable) ||
			self:HandlePlayerDriving(ply, plyTable) ||
            self:HandlePlayerSwimming(ply, vel, plyTable) ||
			self:HandlePlayerVaulting(ply, vel, plyTable) ||
			self:HandlePlayerJumping(ply, vel, plyTable) ||
			self:HandlePlayerDucking(ply, vel, plyTable)) then

			local nLen2D = vel:Length2DSqr()
			if (nLen2D > 22500) then plyTable.CalcIdeal = ACT_MP_RUN elseif (nLen2D > 0.25) then plyTable.CalcIdeal = ACT_MP_WALK end
		end

		local idealActivity = plyTable.CalcIdeal
		plyTable.CalcIdeal = getSupportedActivity(ply, idealActivity)
		local isRestingCrouch = idealActivity == ACT_MP_CROUCH_IDLE and plyTable.CalcIdeal ~= idealActivity
		plyTable.m_bWasOnGround = ply:IsOnGround()
		plyTable.m_bWasNoclipping = (ply:GetMoveType() == MOVETYPE_NOCLIP && !ply:InVehicle())

		local trainerSequence = not ply.seqOverride and Aeris.Fight.GetTrainerSequence(ply, vel)
		if trainerSequence then return ACT_MP_STAND_IDLE, trainerSequence end

        if plyTable.CalcIdeal == ACT_MP_JUMP_FLOAT then
            local nSeq = ply:LookupSequence("m_fall_vertical_loop")
            if nSeq < 0 then nSeq = ply:LookupSequence("jump_passive") end
            if nSeq >= 0 then return -1, nSeq end
        end
		
		if ply.seqOverride then
			return ply:HandleOverrideAnimation()
		end

		if isRestingCrouch then
			local restSequence = getRestSequence(ply)
			if restSequence >= 0 then return -1, restSequence end
		end
		
		local activity, seqId = plyTable.CalcIdeal, plyTable.CalcSeqOverride
		local eWeapon = ply:GetActiveWeapon()
		if IsValid(eWeapon) then
			local sType = eWeapon:GetHoldType()
			if wOS.AnimExtension.TranslateHoldType[ sType ] then
				local holdtypeData
				if activity == ACT_MP_RUN and ply:KeyDown(IN_SPEED) then
					holdtypeData = wOS.AnimExtension.TranslateHoldType[sType]:GetActData(ACT_MP_SPRINT) or wOS.AnimExtension.TranslateHoldType[sType]:GetActData(activity)
				else
					holdtypeData = wOS.AnimExtension.TranslateHoldType[sType]:GetActData(activity)
				end
				if holdtypeData then
					seqId = ply:LookupSequence(holdtypeData.Sequence)
					animRates[ply] = holdtypeData.Speed
				end
			end
		end

		return activity, seqId
	end

	function GAMEMODE:UpdateAnimation(ply, vel, maxseqgroundspeed)
		if Aeris.Fight.UpdateTrainerAnimation(ply, vel) then return end

		ply:SetPlaybackRate(ply.seqRate or animRates[ply] or 1)
	end

	function GAMEMODE:DoAnimationEvent(ply, nEvent, data)
		if ply.seqOverride then return end

		if (nEvent == PLAYERANIMEVENT_ATTACK_PRIMARY) then
			if ply:IsFlagSet(FL_ANIMDUCKING) then
				ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_MP_ATTACK_CROUCH_PRIMARYFIRE, true)
			else
				ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_MP_ATTACK_STAND_PRIMARYFIRE, true)
			end

			return ACT_VM_PRIMARYATTACK
		elseif (nEvent == PLAYERANIMEVENT_ATTACK_SECONDARY) then
			return ACT_VM_SECONDARYATTACK
		elseif (nEvent == PLAYERANIMEVENT_RELOAD) then
			if ply:IsFlagSet(FL_ANIMDUCKING) then
				ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_MP_RELOAD_CROUCH, true)
			else
				ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_MP_RELOAD_STAND, true)
			end
			
			return ACT_INVALID
		elseif (nEvent == PLAYERANIMEVENT_JUMP) then
			ply.m_bJumping = true
			ply.m_bFirstJumpFrame = true
			ply.m_flJumpStartTime = CurTime()

			ply:AnimRestartMainSequence()

			return ACT_INVALID
		elseif (nEvent == PLAYERANIMEVENT_CANCEL_RELOAD) then
			ply:AnimResetGestureSlot(GESTURE_SLOT_ATTACK_AND_RELOAD)
			return ACT_INVALID
		end
	end

    function GAMEMODE:HandlePlayerVaulting( ply, velocity, plyTable )
        if ( !plyTable ) then plyTable = ply:GetTable() end
    
        if ( velocity:LengthSqr() < 2000 ) then return end
        if ( ply:IsOnGround() ) then return end
    
        plyTable.CalcIdeal = ACT_MP_JUMP_FLOAT
    
        return true
    end

	function GAMEMODE:HandlePlayerDriving( ply, plyTable )
		if ply:InVehicle() then
			local eVehicle = ply:GetVehicle():GetParent()
			if IsValid(eVehicle) and eVehicle.IsAerisVelo then return true end

			plyTable.CalcIdeal = ACT_DRIVE_AIRBOAT
			plyTable.CalcSeqOverride = ply:LookupSequence("as_c000_fff_emo_sitknee retarget")

			return true
		end
		return false
	end

    function GAMEMODE:HandlePlayerSwimming( ply, velocity, plyTable )

        if ( !plyTable ) then plyTable = ply:GetTable() end
    
        if ( ply:WaterLevel() < 1 || ply:IsOnGround() ) then
            plyTable.m_bInSwim = false
            return false
        end
    
        plyTable.CalcIdeal = ACT_MP_SWIM
        plyTable.m_bInSwim = true
    
        return true
    end
end

hook.Add("PostGamemodeLoaded", "Kojin:PostGamemodeLoaded:Animation", function()
	timer.Simple(2, function()
    	loadFunctions()
	end)
end)

loadFunctions()
