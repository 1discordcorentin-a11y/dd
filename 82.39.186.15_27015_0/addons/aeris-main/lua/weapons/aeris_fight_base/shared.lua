-- oink.industries
-- lua source: addons/aeris-main/lua/weapons/aeris_fight_base/shared.lua
SWEP.Base = "weapon_base"
SWEP.ViewModel = ""
SWEP.WorldModel = ""
SWEP.Category = "Aeris - Fight"
SWEP.PrintName = "Fight SWEP"
SWEP.Spawnable = true
SWEP.UseHands = true
SWEP.DrawAmmo = false

SWEP.Primary = {}
SWEP.Primary.Ammo = "None"
SWEP.Primary.ClipSize = 0
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false

SWEP.Secondary = {}
SWEP.Secondary.Ammo = "None"
SWEP.Secondary.ClipSize = 0
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false

SWEP.AerisWep = true

function SWEP:SetupDataTables()
    self:NetworkVar("String", 0, "AttackSelected")
    self:SetAttackSelected("")
end

function SWEP:GetSelectedAttackID()
    local pOwner = self:GetOwner()
    if not IsValid(pOwner) then return "" end

    local sAttackID = self:GetAttackSelected()
    if sAttackID == "" then
        sAttackID = pOwner:GetFightSelectedAttack()
    end

    return sAttackID
end

function SWEP:CanPrimaryAttack()
    local pOwner = self:GetOwner()
    if not IsValid(pOwner) then return false end

    local sAttackID = self:GetSelectedAttackID()
    if sAttackID == "" then return false end
    if not Aeris.Fight or not Aeris.Fight.GetAttack(sAttackID) then return false end

    local tAttack = Aeris.Fight:GetAttack(sAttackID)
    local bWaiting = tAttack and tAttack.WaitingAttack and pOwner.AerisWaitingAttack == sAttackID
    if not bWaiting and Aeris.Fight:IsAttackOnCooldown(pOwner, sAttackID) then return false end

    return true
end

