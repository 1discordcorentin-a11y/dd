-- oink.industries
-- lua source: addons/cbobbing_reupped_fixed_2840019616/lua/autorun/client/tfa_viewbob_revamp.lua
local ENTITY = FindMetaTable("Entity")
local PLAYER = FindMetaTable("Player")
-- local WEAPON = FindMetaTable("Weapon")
local pGetEyeTraceNoCursor = PLAYER.GetEyeTraceNoCursor
local eGetMoveType = ENTITY.GetMoveType
local compensation = CreateClientConVar("cl_cbob_compensation", 1, true, false, "Intensity of cBobbing angular compensation.", 0, 5)
local timeScale = GetConVar("host_timescale")

local cv_comp = compensation:GetFloat()
local cv_ts = timeScale and timeScale:GetFloat() or 1
cvars.AddChangeCallback("cl_cbob_compensation", function(n, o, new) cv_comp = tonumber(new) or 1 end, "cbob_opti")
cvars.AddChangeCallback("host_timescale", function(n, o, new) cv_ts = tonumber(new) or 1 end, "cbob_opti")

local m_min = math.min
local m_max = math.max
local m_sin = math.sin
local m_pow = math.pow
local m_abs = math.abs
local m_Approach = math.Approach
local m_Clamp = math.Clamp
local m_AngleDifference = math.AngleDifference
local m_pi = math.pi
local m_sqrt = math.sqrt
local SysTime = SysTime
local FrameTime = FrameTime
local LocalPlayer = LocalPlayer
local util_TraceLine = util.TraceLine
local vector_origin = vector_origin

local viewBobTime = 0
local viewBobIntensity = 1
local originalPos = Vector()
local originalAng = Angle()
local bobEyeFocus, minFocus = 512, 128
local lastCalcViewBob = 0
local trData = { filter = {} }

local function DoViewbob(ply, pos, ang, time, intensity, moveType, frameTime)
	local tr = pGetEyeTraceNoCursor(ply)

	if !tr or !tr.HitPos then
        return
    end

    originalAng:Set(ang)

    local sysTime = SysTime()
    local delta = m_min(sysTime - lastCalcViewBob, frameTime or FrameTime(), 1 / 30)
    delta = (delta * cv_ts) * game.GetTimeScale()

    moveType = moveType or eGetMoveType(ply)

    local right = vector_origin

    -- COMMENT
    if moveType != MOVETYPE_LADDER then
        right = originalAng:Right()
    end

    originalPos:Set(pos)

    local up = originalAng:Up()
	local focusDist = tr.HitPos:Distance(pos)

	if focusDist <= 0 then
		local focusEnt = tr.Entity

		if !(IsValid(focusEnt) and !focusEnt:IsWorld()) then
			focusEnt = nil
		end

        trData.start = pos
        trData.endpos = originalAng:Forward() * 1048575
        trData.filter[1] = ply
        trData.filter[2] = focusEnt

        local nextTr = util_TraceLine(trData)

		focusDist = nextTr.HitPos:Distance(pos)
	end

	focusDist = m_max(focusDist, minFocus)
	bobEyeFocus = m_Approach(bobEyeFocus, focusDist, (focusDist - bobEyeFocus) * delta * 5)

    pos:Add(up * m_sin((time + 0.5) * (4 * m_pi)) * 0.3 * intensity * -7)
    pos:Add(right * m_sin((time + 0.5) * (2 * m_pi)) * 0.3 * intensity * -7)

    local fw = originalAng:Forward()

    fw:Mul(bobEyeFocus)
    originalPos:Add(fw)
    originalPos:Sub(pos)

    local newAng = originalPos:GetNormalized():Angle()
    originalAng:Normalize()
    newAng:Normalize()

    local bobFac = m_Clamp(1 - m_pow(m_abs(originalAng.p) / 90, 3), 0, 1) * cv_comp
    ang.y = ang.y - m_Clamp(m_AngleDifference(originalAng.y, newAng.y), -2, 2) * bobFac
    ang.p = ang.p - m_Clamp(m_AngleDifference(originalAng.p, newAng.p), -2, 2) * bobFac

    lastCalcViewBob = sysTime
end

local aGetViewEntity = GetViewEntity
local pIsAlive = PLAYER.Alive
local pInVehicle = PLAYER.InVehicle
local eGetVelocity = ENTITY.GetVelocity
local eGetMoveType = ENTITY.GetMoveType
local pGetRunSpeed = PLAYER.GetRunSpeed
local eIsFlagSet = ENTITY.IsFlagSet
local pIsSprinting = PLAYER.IsSprinting
local pGetActiveWeapon = PLAYER.GetActiveWeapon
local eIsValid = ENTITY.IsValid
local eGetNW2Bool = ENTITY.GetNW2Bool
local pGetSliding = false
local enabled = CreateClientConVar("cl_cbob", 1, true, false, "", 0, 1)
local intensity = CreateClientConVar("cl_cbob_intensity", 1.0, true, false, "Intensity of cBobbing viewbob.", 0.1, 10)
local rateMul = CreateClientConVar("cl_cbob_rate", 1.0, true, false, "Multiplies the rate viewbob occurs at.", 0.1, 5)

local cv_enabled = enabled:GetBool()
local cv_intensity = intensity:GetFloat()
local cv_rate = rateMul:GetFloat()
cvars.AddChangeCallback("cl_cbob", function(n, o, new) cv_enabled = tobool(new) end, "cbob_opti")
cvars.AddChangeCallback("cl_cbob_intensity", function(n, o, new) cv_intensity = tonumber(new) or 1 end, "cbob_opti")
cvars.AddChangeCallback("cl_cbob_rate", function(n, o, new) cv_rate = tonumber(new) or 1 end, "cbob_opti")

local moveRW = false
local ISCALC = false

hook.Add("CalcView", "cBobbing", function(ply, origin, angles, fov, zNear, zFar)
    if !cv_enabled or pInVehicle(ply) or !pIsAlive(ply) or ply != aGetViewEntity() then
        return
    end

    if pGetSliding == false then
        pGetSliding = PLAYER.IsSliding or nil
    end

    local moveType = eGetMoveType(ply)

    if moveType == MOVETYPE_NOCLIP or (pGetSliding and pGetSliding(ply)) then
        return
    end

    local airWalkScale = eIsFlagSet(ply, FL_ONGROUND) and 1 or 0.2

    if moveRW == false then
        moveRW = GetConVar("sv_kait_enabled") or GetConVar("kait_movement_enabled")
    end

    local runSpeed = pGetRunSpeed(ply)
    local moveRWEnabled = moveRW and moveRW:GetBool()

    -- WORKAROUND: Movement reworked mults run speed by 1.5 for some reason.
    if moveRWEnabled then
        runSpeed = runSpeed / 1.5
    end

    local velocity = eGetVelocity(ply)
    local velocityFrac = m_max(velocity:Length2D() * airWalkScale - velocity.z * 0.5, 0)
    local rate = m_Clamp(m_sqrt(velocityFrac / runSpeed) * 1.75, 0.15, 2)
    local frameTime = FrameTime()

    viewBobTime = viewBobTime + frameTime * (rate * cv_rate)
    viewBobIntensity = 0.15 + velocityFrac / runSpeed

    DoViewbob(ply, origin, angles, viewBobTime, viewBobIntensity * cv_intensity, moveType, frameTime)
    ISCALC = true
end)

local eGetOwner = ENTITY.GetOwner
local pShouldDrawLocalPlayer = PLAYER.ShouldDrawLocalPlayer
-- local wCalcVMView = WEAPON.CalcViewModelView
-- local shouldBlacklist = CreateClientConVar("cl_cbob_blacklist", 1, true, false, "Whether to use the weapon base blacklist or not.", 0, 5)
local blacklistedBases = {
    cw_base = true,
    mg_base = true
}

hook.Add("CalcViewModelView", "cBobbing", function(wep, vm, oPos, oAng, pos, ang)
    -- COMMENT
    if !ISCALC or !cv_enabled or cv_intensity == 0 or blacklistedBases[wep.Base] then
        return
    end

    -- if wep.CalcViewModelView then
    --     oPos, oAng = wep:CalcViewModelView(vm, oPos, oAng, pos, ang)
    -- end

    local owner = eGetOwner(vm)

    if pGetSliding == false then
        pGetSliding = PLAYER.IsSliding or nil
    end

    local moveType = eGetMoveType(owner)

    if owner != LocalPlayer() or moveType == MOVETYPE_NOCLIP or pShouldDrawLocalPlayer(owner) or (pGetSliding and pGetSliding(owner)) then
        return
    end
    local frameTime = FrameTime()

    DoViewbob(owner, pos, ang, viewBobTime, viewBobIntensity * cv_intensity)
    ISCALC = false
end)

-- here begins the jankening
hook.Add("InitPostEntity", "cBobbingFixes", function()
	local cs16 = weapons.GetStored("weapon_cs_base")
	local hl1s = weapons.GetStored("weapon_hl1_base")
    if !cs16 and !hl1s then return end
    if hl1s then
        local cvar_hl2bob = GetConVar("hl1_cl_hl2bob")
        local cvar_viewbob = GetConVar("hl1_cl_viewbob")
        local cvar_bob_won = GetConVar("hl1_cl_bob_won")
        local cvar_vmfov = GetConVar("hl1_cl_viewmodelfov")
        function hl1s:CalcViewModelView(vm, oldPos, oldAng, pos, ang)	
            if cvar_hl2bob:GetBool() then 
                self.BobScale = 1
                self.SwayScale = 1
                if self.HideWhenEmpty and self:rgAmmo() <= 0 then
                    pos = self:ViewModelHide(pos, ang, vm)
                end
                return pos, ang
            end
            self.BobScale = 0
            self.SwayScale = 0
            
            local bob = self:CalcBob()
            --[[if cvar_bob_won:GetBool() then
                bob = self:CalcBobWON()
            else
                bob = self:CalcBob()
            end]]
            
            if self.ViewModelOffset then
                pos = pos + ang:Forward() * self.ViewModelOffset.PosForward + ang:Right() * self.ViewModelOffset.PosRight + ang:Up() * self.ViewModelOffset.PosUp
                ang:RotateAroundAxis(ang:Forward(), self.ViewModelOffset.AngForward)
                ang:RotateAroundAxis(ang:Right(), self.ViewModelOffset.AngRight)
                ang:RotateAroundAxis(ang:Up(), self.ViewModelOffset.AngUp)
            end
            
            pos = pos + oldAng:Forward() * bob * .4 - Vector(0, 0, 1)
            if cvar_viewbob:GetBool() then
                pos[3] = pos[3] + bob
            end
        
            if cvar_bob_won:GetBool() then
                ang.y = ang.y - bob * 0.5
                ang.r = ang.r - bob * 1
                ang.p = ang.p + bob * 0.3
            end
            
            if self.HideWhenEmpty and self:rgAmmo() <= 0 then -- hide when no ammo left
                pos = self:ViewModelHide(pos, ang, vm)
            end
            
            self:SetViewModelFOV(cvar_vmfov:GetInt())
            
            return pos, ang
        end
    end
    if cs16 then
        function cs16:CalcViewModelView(vm, oldPos, oldAng, pos, ang)
            local classic_bob = cvars.Number("cs16_cl_bob", 1)
    
            self.ViewModelFOV = cvars.Number("cs16_cl_viewmodelfov") or 75
    
            if classic_bob == 1 then
                self.BobScale = 0
                self.SwayScale = 0
                local bob_int = self:CalcBob()
    
                pos = pos + ((ang:Forward() - ang:Right() * 0.05 + ang:Up() * 0.1) * bob_int * 0.4) - Vector(0, 0, 1 - bob_int)
    
                return pos, ang
            else
                self.BobScale = 1
                self.SwayScale = 1
                return nil
            end
        end
    end
    weapons.OnLoaded()
end)
