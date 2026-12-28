-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_pokeball/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName = "Pokeball"
ENT.Author = "Atsuko_o"
ENT.Spawnable = false
ENT.AdminOnly = false
ENT.Category = "Aeris - Pokemon Catch"
ENT.RenderGroup = RENDERGROUP_OPAQUE

ENT.Model = "models/aeris/props/pokeball/pokeball.mdl"

ENT.STATE_FLYING = 0
ENT.STATE_BOUNCING = 1
ENT.STATE_LANDED = 2
ENT.STATE_CAPTURING = 3

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "Thrower")
    self:NetworkVar("Entity", 1, "CaptureTarget")
    self:NetworkVar("Vector", 0, "ThrowStart")
    self:NetworkVar("Vector", 1, "ThrowEnd")
    self:NetworkVar("Float", 0, "ThrowTime")
    self:NetworkVar("Float", 1, "ThrowDuration")
    self:NetworkVar("Float", 2, "ArcHeight")
    self:NetworkVar("Int", 0, "BallState")
    self:NetworkVar("Int", 1, "WobbleCount")
    self:NetworkVar("Int", 2, "CaptureResult")
    self:NetworkVar("Bool", 0, "CaptureAccepted")
    self:NetworkVar("Vector", 2, "CaptureAnchor")
    self:NetworkVar("Float", 3, "CaptureYaw")
    self:NetworkVar("Float", 4, "CaptureWobbleStart")
    self:NetworkVar("Float", 5, "CaptureRate")
    self:NetworkVar("String", 0, "BallModel")
    self:NetworkVar("String", 1, "BallClassname")
end

function ENT:GetPokeballModelPath()
    local sModel = self:GetBallModel()
    if not sModel or sModel == "" then
        return self.Model
    end

    return sModel
end

function ENT:ApplyAppearance()
    self:SetModel(self:GetPokeballModelPath())
    self:SetModelScale(2)
end

function ENT:CalcCaptureWobbleRoll(flNow)
    local tCfg = self:GetConfig()
    local flWobbleStart = self:GetCaptureWobbleStart()

    if not flWobbleStart or flWobbleStart <= 0 then return 0 end

    local iCount = self:GetWobbleCount()
    local flDuration = tCfg.CaptureWobbleDuration or 0.45
    local flPause = tCfg.CaptureWobblePause
    local flAngle = tCfg.CaptureWobbleAngle or 18
    local flCycle = flDuration + flPause
    local flElapsed = flNow - flWobbleStart
    local iIndex = math.floor(flElapsed / flCycle)

    if iIndex >= iCount then return 0 end

    local flInCycle = flElapsed - iIndex * flCycle
    if flInCycle > flDuration then return 0 end

    local flT = flInCycle / math.max(flDuration, 0.01)

    return math.sin(flT * math.pi * 2) * flAngle
end

function ENT:GetCaptureWobbleIndex(flNow)
    local tCfg = self:GetConfig()
    local flWobbleStart = self:GetCaptureWobbleStart()

    if not flWobbleStart or flWobbleStart <= 0 then return -1 end

    local iCount = self:GetWobbleCount()
    local flDuration = tCfg.CaptureWobbleDuration or 0.45
    local flPause = tCfg.CaptureWobblePause
    local flCycle = flDuration + flPause
    local flElapsed = flNow - flWobbleStart
    local iIndex = math.floor(flElapsed / flCycle)

    if iIndex >= iCount then return iCount end

    local flInCycle = flElapsed - iIndex * flCycle
    if flInCycle > flDuration then return -1 end

    return iIndex
end

function ENT:GetConfig()
    return Aeris.PokemonCatch and Aeris.PokemonCatch.Config or {}
end

function ENT:GetVisualCenter()
    local vecMins, vecMaxs = self:GetModelBounds()
    if vecMins and vecMaxs then
        return self:LocalToWorld((vecMins + vecMaxs) * 0.5)
    end

    return self:GetPos() + Vector(0, 0, 4)
end

function ENT:CalcArcPosition(flT)
    local vecStart = self:GetThrowStart()
    local vecEnd = self:GetThrowEnd()
    local flHeight = self:GetArcHeight()

    local vecPos = LerpVector(flT, vecStart, vecEnd)
    vecPos.z = vecPos.z + (4 * flT * (1 - flT) * flHeight)

    return vecPos
end

function ENT:CalcArcAngles(flT, flSpin)
    local flPrev = math.Clamp(flT - 0.02, 0, 1)
    local flNext = math.Clamp(flT + 0.02, 0, 1)
    local vecPrev = self:CalcArcPosition(flPrev)
    local vecNext = self:CalcArcPosition(flNext)
    local vecDir = vecNext - vecPrev

    if vecDir:LengthSqr() < 1 then
        vecDir = (self:GetThrowEnd() - self:GetThrowStart())
    end

    if vecDir:LengthSqr() < 1 then
        return Angle(0, 0, flSpin)
    end

    local angRot = vecDir:GetNormalized():Angle()
    angRot:RotateAroundAxis(angRot:Forward(), flSpin)

    return angRot
end

function ENT:UpdateMotion()
    local iState = self:GetBallState()
    local tCfg = self:GetConfig()
    local flNow = CurTime()
    local flElapsed = flNow - self:GetThrowTime()
    local flSpin = flElapsed * (tCfg.SpinSpeed or 540)

    if iState == self.STATE_CAPTURING then
        self:SetPos(self:GetCaptureAnchor())
        self:SetAngles(Angle(0, self:GetCaptureYaw(), self:CalcCaptureWobbleRoll(flNow)))

        return
    end

    if iState == self.STATE_FLYING then
        local flDuration = math.max(self:GetThrowDuration(), 0.01)
        local flT = flElapsed / flDuration

        if flT >= 1 then
            self:SetBallState(self.STATE_BOUNCING)
            self:SetThrowTime(flNow)
            self:SetThrowStart(self:GetThrowEnd())
            self:SetThrowDuration(tCfg.BounceDuration or 0.2)
            self:SetArcHeight(tCfg.BounceHeight or 16)
            if SERVER then
                self:OnLanded()
            end
            return self:UpdateMotion()
        end

        local vecPos = self:CalcArcPosition(flT)
        local angRot = self:CalcArcAngles(flT, flSpin)

        self:SetPos(vecPos)
        self:SetAngles(angRot)

        return
    end

    if iState == self.STATE_BOUNCING then
        local flDuration = math.max(self:GetThrowDuration(), 0.01)
        local flT = flElapsed / flDuration
        local vecLand = self:GetThrowEnd()

        if flT >= 1 then
            self:SetBallState(self.STATE_LANDED)
            self:SetPos(vecLand)
            self:SetAngles(Angle(0, self:GetAngles().y, 0))
            return
        end

        local flBounce = 4 * flT * (1 - flT) * self:GetArcHeight()
        self:SetPos(vecLand + Vector(0, 0, flBounce))
        self:SetAngles(self:CalcArcAngles(1, flSpin))

        return
    end

    if iState == self.STATE_LANDED then
        local angRot = self:GetAngles()
        angRot.p = math.sin(flNow * 10) * 2.5
        self:SetAngles(angRot)
    end
end

