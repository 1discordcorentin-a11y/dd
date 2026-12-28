-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/pokemon_catch/client/main.lua
game.AddParticles("particles/pcf_aeris_v1.pcf")

Aeris.PokemonCatch = Aeris.PokemonCatch or {}
local tCaptureLasers = {}
local bLaserPrecached = false

local function PrecacheCaptureLaser()
    if bLaserPrecached then return end

    PrecacheParticleSystem("[10]_light_laser")
    bLaserPrecached = true
end

local function GetPokemonModelCenter(pTarget)
    if not IsValid(pTarget) then return vector_origin end

    return Aeris.Bones:GetCenterPos(pTarget)
end

local function GetLaserPoints(pTarget, eBall)
    local vecFrom = GetPokemonModelCenter(pTarget)
    local vecTo = eBall:GetVisualCenter()
    local vecMid = LerpVector(0.5, vecFrom, vecTo)
    local angLaser = (vecTo - vecFrom):Angle()

    return vecFrom, vecTo, vecMid, angLaser
end

local function StopCaptureLaser(iBallIndex)
    local fx = tCaptureLasers[iBallIndex]
    if IsValid(fx) then
        fx:StopEmission()
    end

    tCaptureLasers[iBallIndex] = nil
end

local function UpdateCaptureLaser(eBall, pTarget)
    PrecacheCaptureLaser()

    local iIdx = eBall:EntIndex()
    local vecFrom, vecTo, vecMid, angLaser = GetLaserPoints(pTarget, eBall)
    local fx = tCaptureLasers[iIdx]

    if not IsValid(fx) then
        fx = CreateParticleSystemNoEntity("[10]_light_laser", vecMid, angLaser)
        if not IsValid(fx) then return end

        fx:StartEmission()
        fx:SetShouldDraw(true)
        tCaptureLasers[iIdx] = fx
    end

    fx:SetControlPoint(0, vecFrom)
    fx:SetControlPoint(1, vecTo)
end

hook.Add("Think", "Aeris.PokemonCatch:CaptureLaser", function()
    local tActive = {}

    for _, eBall in ipairs(Aeris.GetByClass("ent_aeris_pokeball")) do
        if not IsValid(eBall) then continue end
        if eBall:GetBallState() ~= eBall.STATE_CAPTURING then continue end

        local pTarget = eBall:GetCaptureTarget()
        if not IsValid(pTarget) then continue end
        if pTarget:GetNoDraw() or pTarget:IsDormant() then continue end
        if (eBall:GetCaptureWobbleStart() or 0) > 0 then continue end

        local iIdx = eBall:EntIndex()
        tActive[iIdx] = true
        UpdateCaptureLaser(eBall, pTarget)
    end

    for iIdx in pairs(tCaptureLasers) do
        if not tActive[iIdx] then
            StopCaptureLaser(iIdx)
        end
    end
end)

local fnOldShouldDraw

function Aeris.PokemonCatch:ShouldHideHUD(pLocal)
    pLocal = pLocal or LocalPlayer()
    if not IsValid(pLocal) or pLocal ~= LocalPlayer() then return false end

    return self.tCaptureView ~= nil
end

function Aeris.PokemonCatch:ShouldHideOverhead(pPlayer)
    if not IsValid(pPlayer) then return false end
    return self:IsPokemonInBall(pPlayer) or self:IsPokemonCapturing(pPlayer)
end

hook.Add("Aeris:Loaded", "Aeris.PokemonCatch:CaptureHideHUD", function()
    if fnOldShouldDraw then return end
    if not Aeris.HUD or not Aeris.HUD.ShouldDraw then return end

    fnOldShouldDraw = Aeris.HUD.ShouldDraw

    function Aeris.HUD.ShouldDraw()
        if Aeris.PokemonCatch:ShouldHideHUD() then
            return false
        end

        return fnOldShouldDraw()
    end
end)

hook.Add("HUDShouldDraw", "Aeris.PokemonCatch:CaptureHideHUD", function()
    if not Aeris.PokemonCatch:ShouldHideHUD() then return end

    return false
end)

