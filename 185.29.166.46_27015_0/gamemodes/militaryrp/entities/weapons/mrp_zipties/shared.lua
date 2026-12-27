-- oink.industries
-- lua source: gamemodes/militaryrp/entities/weapons/mrp_zipties/shared.lua
SWEP.PrintName = "Serflex & Assommage"
SWEP.Author = "Paradox MilitaryRP"
SWEP.Category = "Paradox MilitaryRP"
SWEP.Instructions = "Clic gauche : attacher au serflex · Clic droit : assommer par derrière / menu captif"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = true

function SWEP:Initialize()
    self:SetHoldType("normal")
end

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 1.0)
    if CLIENT then return end

    local owner = self:GetOwner()
    if not IsValid(owner) or not owner:IsPlayer() then return end
    local tr = owner:GetEyeTrace()
    local target = tr and tr.Entity
    if not IsValid(target) or not target:IsPlayer() or target == owner then return end
    if owner:GetPos():DistToSqr(target:GetPos()) > (130 * 130) then return end

    local det = ParadoxMRP.Detention
    if det.IsCuffed(target) then
        det.Release(target, owner)
    else
        local ok, err = det.Restrain(owner, target, "zipties")
        if not ok then owner:ChatPrint("[Détention] " .. tostring(err)) end
    end
end

function SWEP:SecondaryAttack()
    self:SetNextSecondaryFire(CurTime() + 0.8)
    local owner = self:GetOwner()
    if not IsValid(owner) or not owner:IsPlayer() then return end
    local tr = owner:GetEyeTrace()
    local target = tr and tr.Entity
    if not IsValid(target) or not target:IsPlayer() or target == owner then return end
    if owner:GetPos():DistToSqr(target:GetPos()) > (130 * 130) then return end

    local det = ParadoxMRP.Detention
    if CLIENT then
        if det.IsCuffed(target) then
            det.OpenInteractMenu(target)
        end
        return
    end

    if not det.IsCuffed(target) then
        local ok, err = det.Knockout(owner, target)
        if not ok then owner:ChatPrint("[Détention] " .. tostring(err)) end
    end
end

