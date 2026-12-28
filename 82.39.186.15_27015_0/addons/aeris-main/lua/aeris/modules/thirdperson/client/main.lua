-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/thirdperson/client/main.lua
local TP = Aeris.ThirdPerson
local CONFIG = TP.Config

TP.Mode     = TP.Mode     or 5
TP.Distance = TP.Distance or CONFIG.Distance.default
TP.FovOffset = TP.FovOffset or CONFIG.FovOffset.default
TP.Motion = TP.Motion or CONFIG.Motion.default

local FIRST_PERSON    = 5
local SAVE_DELAY      = 0.5
local HULL_RADIUS     = 2
local HULL_PER_FOV    = 0.1
local SWITCH_COOLDOWN = 0.3
local BALLOON_REACH   = 1000
local BALLOON_LIFT    = 20
local BALLOON_DISTANCE = 95
local CAM_LERP        = 15
local SWITCH_LERP     = 2.5
local TRAINER_FOV     = 85
local WAVE_DROP       = -20
local SURF_WAVE_DROP  = -70

local REF_RADIUS      = 36
local REF_LOOK_Z      = 64
local LOOK_Z_RATIO    = 0.55
local SIZE_DIST_MIN   = 1
local SIZE_DIST_MAX   = 4

local EYE_OFFSET_MIN  = -100
local EYE_OFFSET_MAX  = 100
local EYE_OFFSET_SCALE = 3
local EYE_OFFSET_LERP = 12
local EYE_REST_LERP   = 2

local MODE_OFFSETS = {
    [1] = { right = 0,   yaw = 0   },
    [2] = { right = 30,  yaw = 0   },
    [3] = { right = -30, yaw = 0   },
    [4] = { right = 0,   yaw = 180 },
}

local _lastSwitch  = 0
local _camOrigin   = Vector(0, 0, 0)
local _camAngles   = Angle(0, 0, 0)
local _initialized = false

local _eyeOffsetX  = 0
local _eyeOffsetY  = 0
local _eyeRestX    = 0
local _eyeRestZ    = 0
local _eyeRestReady = false
local _eyeCacheKey

local function ClampDist(n)
    return math.Clamp(tonumber(n) or CONFIG.Distance.max, CONFIG.Distance.min, CONFIG.Distance.max)
end

local function ClampFovOffset(n)
    return math.Clamp(n, CONFIG.FovOffset.min, CONFIG.FovOffset.max)
end

local function ClampMotion(n)
    return math.Clamp(n, CONFIG.Motion.min, CONFIG.Motion.max)
end

local function GetMode()
    local bPreview = TP.Mode == FIRST_PERSON
        and IsValid(TP.Menu)
        and TP.Menu.preview
        and not LocalPlayer():InVehicle()
    bPreview = bPreview or TP.Mode == FIRST_PERSON and Aeris.Portage:IsInvolved(LocalPlayer())
    bPreview = bPreview or TP.Mode == FIRST_PERSON and Aeris.Evolution.Scene:IsSwitching(LocalPlayer())

    return bPreview and 1 or TP.Mode
end

local _cache = {}

local function GetModelCacheKey(ply)
    return ply:GetModel() .. ":" .. tostring(ply:GetModelScale() or 1)
end

local function UpdateModelCache(ply)
    local sKey = GetModelCacheKey(ply)
    if sKey == _cache.key then return end

    local vMin, vMax = ply:GetRenderBounds()
    local vSize = vMax - vMin
    local radius = vSize:Length() * 0.5
    local lookZ = vMin.z + vSize.z * LOOK_Z_RATIO

    if radius <= 0 or lookZ <= 0 then
        local obbMax = ply:OBBMaxs()
        radius = math.max(obbMax.x, obbMax.y, obbMax.z, radius)
        lookZ = obbMax.z * LOOK_Z_RATIO
    end

    _cache.key    = sKey
    _cache.radius = radius
    _cache.lookZ  = lookZ
end

local function GetModelRadius(ply)
    UpdateModelCache(ply)
    return _cache.radius or REF_RADIUS
end

local function GetScaledDistance(ply)
    if Aeris.Balloon.IsAboard(ply) then return math.min(TP.Distance, BALLOON_DISTANCE) end
    if ply:GetCharacterType() == "trainer" then return TP.Distance * Aeris.Montures:GetCameraScale(ply) end

    local scale = math.Clamp(GetModelRadius(ply) / REF_RADIUS, SIZE_DIST_MIN, SIZE_DIST_MAX)
    return TP.Distance * scale
end

local function GetCameraAnchor(ply)
    UpdateModelCache(ply)
    local eye = ply:EyePos()
    if Aeris.Waves then
        local lowest = Aeris.Surf:GetBoard(ply) and SURF_WAVE_DROP or WAVE_DROP
        eye.z = eye.z + math.max(Aeris.Waves.GetLift(ply), lowest)
    end
    if Aeris.Balloon.IsAboard(ply) then eye.z = eye.z + BALLOON_LIFT end
    local extraZ = math.max(0, (_cache.lookZ or REF_LOOK_Z) - REF_LOOK_Z)
    if extraZ <= 0 then return eye end
    return Vector(eye.x, eye.y, eye.z + extraZ)
end

local function ResetEyeOffset(modelKey)
    _eyeCacheKey = modelKey
    _eyeOffsetX = 0
    _eyeOffsetY = 0
    _eyeRestX = 0
    _eyeRestZ = 0
    _eyeRestReady = false
end

local function GetEyeBoneOffset(ply, angles, dt)
    local modelKey = GetModelCacheKey(ply)
    if modelKey ~= _eyeCacheKey then
        ResetEyeOffset(modelKey)
    end

    local targetX = 0
    local targetY = 0
    if Aeris.Bones and Aeris.Bones:IsPokemon(ply) then
        local focus = Aeris.Bones:GetEyesPos(ply) or Aeris.Bones:GetHeadPos(ply)
        if focus then
            local body = Aeris.Bones:GetBodyPos(ply) or ply:GetPos()
            local yawAng = Angle(0, angles.y, 0)
            local eyeX = (focus - body):Dot(yawAng:Right())
            local eyeZ = focus.z - body.z

            if not _eyeRestReady then
                _eyeRestX = eyeX
                _eyeRestZ = eyeZ
                _eyeRestReady = true
            else
                _eyeRestX = Lerp(dt * EYE_REST_LERP, _eyeRestX, eyeX)
                _eyeRestZ = Lerp(dt * EYE_REST_LERP, _eyeRestZ, eyeZ)
            end

            targetX = math.Clamp((eyeX - _eyeRestX) * EYE_OFFSET_SCALE, EYE_OFFSET_MIN, EYE_OFFSET_MAX)
            targetY = math.Clamp((eyeZ - _eyeRestZ) * EYE_OFFSET_SCALE, EYE_OFFSET_MIN, EYE_OFFSET_MAX)
        end
    end

    _eyeOffsetX = Lerp(dt * EYE_OFFSET_LERP, _eyeOffsetX, targetX)
    _eyeOffsetY = Lerp(dt * EYE_OFFSET_LERP, _eyeOffsetY, targetY)

    return _eyeOffsetX, _eyeOffsetY
end

local function SaveState()
    cookie.Set("aeris_tp_mode", tostring(TP.Mode))
    cookie.Set("aeris_tp_dist", tostring(TP.Distance))
end

local function LoadState()
    TP.Mode     = math.Clamp(cookie.GetNumber("aeris_tp_mode", TP.Mode), 1, 5)
    TP.Distance = ClampDist(cookie.GetNumber("aeris_tp_dist", TP.Distance))
    TP.FovOffset = ClampFovOffset(cookie.GetNumber("aeris_tp_fov", TP.FovOffset))
    TP.Motion = ClampMotion(cookie.GetNumber("aeris_tp_motion", TP.Motion))
end

LoadState()

local function SaveSettings()
    cookie.Set("aeris_tp_dist", tostring(TP.Distance))
    cookie.Set("aeris_tp_fov", tostring(TP.FovOffset))
    cookie.Set("aeris_tp_motion", tostring(TP.Motion))
end

function TP:SetDistance(value)
    self.Distance = ClampDist(value)
    timer.Create("aeris/thirdperson/save", SAVE_DELAY, 1, SaveSettings)
end

function TP:SetFovOffset(value)
    self.FovOffset = ClampFovOffset(value)
    timer.Create("aeris/thirdperson/save", SAVE_DELAY, 1, SaveSettings)
end

function TP:SetMotion(value)
    self.Motion = ClampMotion(value)
    timer.Create("aeris/thirdperson/save", SAVE_DELAY, 1, SaveSettings)
end

function TP:SetMode(mode)
    self.Mode = mode
    SaveState()
end

local function CycleMode()
    local now = CurTime()
    if now - _lastSwitch < SWITCH_COOLDOWN then return end
    _lastSwitch = now
    TP:SetMode(TP.Mode % 5 + 1)
end

concommand.Add("aeris_thirdperson_cycle", CycleMode)

concommand.Add("aeris_fov", function(_, _, args)
    local newDist = ClampDist(args and args[1])
    if newDist == TP.Distance then return end
    local prevDist = TP.Distance
    TP.Distance = newDist
    SaveState()
    local duration = tonumber(args and args[2]) or 0
    if duration > 0 then
        timer.Simple(duration, function()
            TP.Distance = prevDist
            SaveState()
        end)
    end
end)

net.Receive("Aeris:Fight:FirstPerson", function()
    TP.Mode = net.ReadBool() and 5 or 1
end)

net.Receive("Aeris:PlayerEnteredVehicle", function()
    LocalPlayer().oldTPMode = TP.Mode
    TP.Mode = 5
end)

net.Receive("Aeris:PlayerLeaveVehicle", function()
    local lp = LocalPlayer()
    if lp.oldTPMode then
        TP.Mode      = lp.oldTPMode
        lp.oldTPMode = nil
    end
end)

local function TraceTo(posFrom, posTo, ply)
    local radius = HULL_RADIUS + math.max(TP.FovOffset, 0) * HULL_PER_FOV
    local tr = util.TraceHull({
        start  = posFrom,
        endpos = posTo,
        mask   = MASK_SOLID,
        filter = function(ent)
            return ent ~= ply and not ent:IsPlayer()
        end,
        mins = Vector(-radius, -radius, -radius),
        maxs = Vector(radius, radius, radius),
    })
    return tr.HitPos, tr.Hit
end

local function IsExternalCamera(ply)
    local viewEnt = GetViewEntity()
    if IsValid(viewEnt) and viewEnt ~= ply then return true end
    local wep = ply:GetActiveWeapon()
    return IsValid(wep) and (wep:GetClass() == "gmod_camera" or wep:GetClass() == "aeris_camera")
end

TP.IsExternalCamera = IsExternalCamera

local function HasLeftBalloonCamera(ply)
    return Aeris.Balloon.IsAboard(ply) and _camOrigin:DistToSqr(ply:EyePos()) > BALLOON_REACH ^ 2
end

function TP:SnapCamera(origin, angles)
    _camOrigin   = origin
    _camAngles   = Angle(angles)
    _initialized = true
end

function TP:GetView(ply, origin, angles, fov)
    local mode = GetMode()
    if mode == FIRST_PERSON then
        if not Aeris.Surf:GetBoard(ply) and not Aeris.Waves.GetDeck(ply) then return end

        return {origin = origin + Vector(0, 0, Aeris.Waves.GetLift(ply))}
    end

    if not _initialized or HasLeftBalloonCamera(ply) then
        _camOrigin   = ply:EyePos()
        _camAngles   = ply:EyeAngles()
        _initialized = true
    end

    local offsets = MODE_OFFSETS[mode]
    local eye     = GetCameraAnchor(ply)
    local forward = angles:Forward()
    local right   = angles:Right()
    local dt      = math.min(FrameTime(), 1 / CAM_LERP)
    local eyeOffsetX, eyeOffsetY = GetEyeBoneOffset(ply, angles, dt)
    local baseDir = offsets.yaw == 180 and Angle(angles.p, angles.y, 0):Forward() or -forward
    local desired = eye
        + baseDir * GetScaledDistance(ply) * Aeris.Fight:GetFlyCameraPull()
        + right * (offsets.right + eyeOffsetX)
        + Vector(0, 0, eyeOffsetY)

    local hitPos, hit = TraceTo(eye, desired, ply)
    if hit then
        hitPos = hitPos + (eye - hitPos):GetNormalized() * 4
    end

    local targetAngles = mode == 4 and (eye - hitPos):Angle() or angles
    local moveSpeed = Aeris.Evolution.Scene:IsSwitching(ply) and SWITCH_LERP or CAM_LERP
    _camOrigin = LerpVector(dt * moveSpeed, _camOrigin, hitPos)
    _camAngles = LerpAngle(dt * CAM_LERP, _camAngles, targetAngles)

    if ply:GetCharacterType() == "trainer" then fov = TRAINER_FOV end
    fov = math.min(fov + TP.FovOffset, math.max(fov, CONFIG.MaxFov))

    return {
        drawviewer = true,
        origin     = _camOrigin,
        angles     = _camAngles + Angle(0, 0, Aeris.Fight:GetFlyCameraRoll()),
        fov        = fov + Aeris.Fight:GetFlyFov(),
    }
end

hook.Add("CalcView", "Aeris.ThirdPerson:CalcView", function(ply, origin, angles, fov)
    if not IsValid(ply) or ply ~= LocalPlayer() then return end
    if ply:GetNWBool("AerisInPokeball", false) then return end
    if ply:GetNW2Bool("Aeris:Carried") and not Aeris.Portage:GetTrainer(ply) then return end
    if IsExternalCamera(ply) then return end
    if Aeris.NPC and Aeris.NPC.bDialogCamera then return end
    if Aeris.Evolution.Scene.HasCamera then return end
    if Aeris.Casino:GetOpened() then return end

    local ballView = Aeris.PokemonCatch.aBallView
    local view = TP:GetView(ply, origin, ballView or angles, fov)

    return view or ballView and {origin = origin, angles = ballView, fov = fov}
end)

hook.Add("ShouldDrawLocalPlayer", "Aeris.ThirdPerson:DrawLocalPlayer", function(ply)
    if ply ~= LocalPlayer() then return end
    if ply:GetNWBool("AerisInPokeball", false) then return false end
    if IsExternalCamera(ply) then return end
    if Aeris.NPC and Aeris.NPC.bDialogCamera then return true end
    return GetMode() ~= FIRST_PERSON
end)

local PUNCH_DAMPING = 9
local PUNCH_SPRING  = 65

local punchAngle    = Angle()
local punchVelocity = Angle()
local punchLast     = Angle()

hook.Add("Think", "Aeris.ThirdPerson:ViewPunchThink", function()
    if punchAngle:IsZero() and punchVelocity:IsZero() then return end

    punchAngle    = punchAngle + punchVelocity * FrameTime()
    punchVelocity = punchVelocity * math.max(0, 1 - PUNCH_DAMPING * FrameTime())
    punchVelocity = punchVelocity - punchAngle * math.Clamp(PUNCH_SPRING * FrameTime(), 0, 0.2 / FrameTime())

    punchAngle.x = math.Clamp(punchAngle.x, -89, 89)
    punchAngle.y = math.Clamp(punchAngle.y, -179, 179)
    punchAngle.z = math.Clamp(punchAngle.z, -89, 89)

    local lp = LocalPlayer()
    lp:SetEyeAngles(lp:EyeAngles() + punchAngle - punchLast)
    punchLast = Angle(punchAngle.p, punchAngle.y, punchAngle.r)
end)

function SetViewPunchAngles(angle)
    if not angle or LocalPlayer():InVehicle() then return end
    punchAngle = angle
end

function SetViewPunchVelocity(angle)
    if not angle or LocalPlayer():InVehicle() then return end
    punchVelocity = angle * 20
end

function Viewpunch(angle)
    if not angle or LocalPlayer():InVehicle() then return end
    punchVelocity = punchVelocity + angle * 20
end

ViewPunch = Viewpunch

function GetViewPunchAngles()   return punchAngle    end
function GetViewPunchVelocity() return punchVelocity end

function TP:ViewPunch(randomAngle, duration)
    local interval = 1 / 30
    timer.Create("Aeris.ThirdPerson:ViewPunch", interval, math.ceil(duration / interval), function()
        if not IsValid(LocalPlayer()) then return end
        Viewpunch(Angle(
            math.random(-randomAngle, randomAngle),
            math.random(-randomAngle, randomAngle),
            math.random(-randomAngle, randomAngle)
        ))
    end)
end

net.Receive("Aeris:Fight:ViewPunch", function()
    TP:ViewPunch(net.ReadFloat(), net.ReadFloat())
end)

