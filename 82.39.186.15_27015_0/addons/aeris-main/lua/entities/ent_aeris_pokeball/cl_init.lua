-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_pokeball/cl_init.lua
include("shared.lua")

local SPARK_MATERIAL = "sprites/light_glow02_add"
local SPARK_COUNT = 28
local SPARK_GRAVITY = Vector(0, 0, -160)
local COLOR_CAUGHT = Color(150, 150, 150)
local BURST_PARTICLE = Aeris.PokemonCatch.Deploy.BurstParticle

function ENT:EmitSparks()
    local vecPos = self:GetVisualCenter()
    local eEmitter = ParticleEmitter(vecPos)
    if not eEmitter then return end

    for _ = 1, SPARK_COUNT do
        local tSpark = eEmitter:Add(SPARK_MATERIAL, vecPos)
        if not tSpark then continue end

        local vecDir = VectorRand()
        vecDir.z = math.abs(vecDir.z) + 0.4
        tSpark:SetVelocity(vecDir * math.Rand(50, 110))
        tSpark:SetGravity(SPARK_GRAVITY)
        tSpark:SetDieTime(math.Rand(0.6, 1.1))
        tSpark:SetStartAlpha(255)
        tSpark:SetEndAlpha(0)
        tSpark:SetStartSize(math.Rand(5, 9))
        tSpark:SetEndSize(0)
        tSpark:SetColor(255, math.random(190, 235), 90)
    end

    eEmitter:Finish()
end

function ENT:ShowCaptureResult(iResult)
    if iResult == Aeris.PokemonCatch.CaptureResult.Caught then
        self:SetColor(COLOR_CAUGHT)
        self:EmitSparks()
        return
    end

    ParticleEffect(BURST_PARTICLE, self:GetVisualCenter(), angle_zero)
end

function ENT:Think()
    self:UpdateMotion()

    local iResult = self:GetCaptureResult()
    if iResult ~= 0 and not self.bResultShown then
        self.bResultShown = true
        self:ShowCaptureResult(iResult)
    end

    self:SetNextClientThink(CurTime())

    return true
end

function ENT:Draw()
    if self:GetCaptureResult() == Aeris.PokemonCatch.CaptureResult.Failed then return end

    self:DrawModel()
end

