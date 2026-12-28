-- oink.industries
-- lua source: addons/aeris-main/lua/weapons/aeris_pokeball/shared.lua
SWEP.PrintName = "Pokeball"
SWEP.Author = "Atsuko_o"
SWEP.Instructions = "Clique gauche pour jeter"
SWEP.Category = "Aeris - Pokemon Catch"

SWEP.Spawnable = true
SWEP.AdminSpawnable = true

SWEP.UseHands = true
SWEP.ViewModel = ""
SWEP.WorldModel = "models/aeris/props/pokeball/pokeball.mdl"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.DrawAmmo = false
SWEP.HoldType = "grenade"

function SWEP:SetupDataTables()
    self:NetworkVar("Entity", 0, "ThrownBall")
    self:NetworkVar("Bool", 0, "ChargingThrow")
    self:NetworkVar("String", 0, "BallModel")
    self:NetworkVar("String", 1, "BallClassname")
    self:NetworkVar("String", 2, "BlockReason")
    self:NetworkVar("Float", 0, "CaptureRate")
end

function SWEP:GetPokeballModelPath()
    local sModel = self:GetBallModel()
    if not sModel or sModel == "" then
        sModel = self.WorldModel
    end

    return sModel
end

function SWEP:ApplyBallData(tData)
    if not tData then return end

    local sModel = tData.model or self.WorldModel
    local flRate = tonumber(tData.rate) or Aeris.PokemonCatch.Config.DefaultCaptureRate
    local sClass = tData.classname or ""

    self:SetBallModel(sModel)
    self:SetCaptureRate(flRate)
    self:SetBallClassname(sClass)
    self.WorldModel = sModel

    if SERVER then
        self:SetModel(sModel)
        self:SetModelScale(2, 0)
    end
end

local AIM_HULL = Vector(6, 6, 6)

local function FindAimedPlayer(pOwner, vecEye, vecEnd)
    local eHit = util.TraceHull({
        start = vecEye,
        endpos = vecEnd,
        mins = -AIM_HULL,
        maxs = AIM_HULL,
        filter = function(eEntity) return eEntity ~= pOwner and eEntity:IsPlayer() end,
        mask = MASK_SOLID,
        ignoreworld = true,
    }).Entity

    return IsValid(eHit) and eHit or nil
end

function SWEP:GetThrowTarget(vecStart)
    local pOwner = self:GetOwner()
    local flRange = Aeris.PokemonCatch.Config.ThrowRange
    local vecEye = pOwner:GetShootPos()

    local trAim = util.TraceLine({
        start = vecEye,
        endpos = vecEye + pOwner:GetAimVector() * flRange,
        filter = pOwner,
        mask = MASK_SOLID,
    })

    local pAimed = FindAimedPlayer(pOwner, vecEye, trAim.HitPos)
    if pAimed then return pAimed:WorldSpaceCenter(), pAimed end

    local vecTarget = trAim.HitPos
    if vecStart:Distance(vecTarget) > flRange then
        vecTarget = vecStart + (vecTarget - vecStart):GetNormalized() * flRange
    end

    if trAim.Hit and not trAim.HitSky then
        return vecTarget + trAim.HitNormal * 2, trAim.Entity
    end

    local trGround = util.TraceLine({
        start = vecTarget + Vector(0, 0, 64),
        endpos = vecTarget - Vector(0, 0, 4096),
        filter = pOwner,
        mask = MASK_SOLID,
    })

    return trGround.Hit and trGround.HitPos + trGround.HitNormal * 2 or vecTarget
end

function SWEP:TransferBallDataToEntity(eBall)
    if not IsValid(eBall) then return end

    eBall:SetBallModel(self:GetPokeballModelPath())
    eBall:SetCaptureRate(self:GetCaptureRate())
    eBall:SetBallClassname(self:GetBallClassname())
    eBall:ApplyAppearance()
end

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
    return true
end
