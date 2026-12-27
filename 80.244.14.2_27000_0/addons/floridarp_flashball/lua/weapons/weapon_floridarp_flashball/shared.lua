-- oink.industries
-- lua source: addons/floridarp_flashball/lua/weapons/weapon_floridarp_flashball/shared.lua
if SERVER then AddCSLuaFile() end

SWEP.Base = "weapon_base"
SWEP.PrintName = "Flash-Ball"
SWEP.Author = "Florida RP"
SWEP.Instructions = "Tir non létal : utilise la chute du Tazer Realistic Police."
SWEP.Category = "Florida RP - Police"
SWEP.Spawnable = true
SWEP.AdminOnly = true -- menu Q : admins ; les jobs DarkRP peuvent donner la classe.
SWEP.UseHands = true
SWEP.HoldType = "shotgun"
SWEP.ViewModel = "models/weapons/c_shotgun.mdl"
SWEP.WorldModel = "models/weapons/w_shotgun.mdl"
SWEP.ViewModelFOV = 60
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.Slot = 3
SWEP.SlotPos = 1

SWEP.Primary = {ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none"}
SWEP.Secondary = {ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none"}

-- Reprend les références de modèles du M9K installé, jamais son code de tir.
local function applySource(target)
    local source = weapons.Get("m9k_1887winchester")
    if not source then return false end
    for _, key in ipairs({"ViewModel", "WorldModel", "ViewModelFOV", "ViewModelFlip", "UseHands", "HoldType"}) do
        if source[key] ~= nil then target[key] = source[key] end
    end
    if source.Primary and isstring(source.Primary.Sound) then
        target.FlashBallSound = source.Primary.Sound
    end
    return true
end

applySource(SWEP)
local function refreshModels()
    local stored = weapons.GetStored("weapon_floridarp_flashball")
    if stored then return applySource(stored) end
    return false
end

hook.Add("InitPostEntity", "FloridaRPFlashBall_Model", function() refreshModels() end)
timer.Simple(0, function()
    if refreshModels() then return end
    timer.Create("FloridaRPFlashBall_ModelRetry", 1, 15, function()
        if refreshModels() then timer.Remove("FloridaRPFlashBall_ModelRetry") end
    end)
end)

function SWEP:Initialize()
    applySource(self)
    self:SetHoldType(self.HoldType or "shotgun")
    if SERVER then self:SetModel(self.WorldModel) end
end

function SWEP:Deploy()
    applySource(self)
    self:SetHoldType(self.HoldType or "shotgun")
    local ply = self:GetOwner()
    if IsValid(ply) and ply:IsPlayer() then
        local vm = ply:GetViewModel()
        if IsValid(vm) then vm:SetWeaponModel(self.ViewModel, self) end
    end
    self:SendWeaponAnim(ACT_VM_DRAW)
    self:SetNextPrimaryFire(CurTime() + 0.4)
    return true
end

function SWEP:PrimaryAttack()
    local ply = self:GetOwner()
    local fb = FloridaRPFlashBall
    if not fb or not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return end
    if CurTime() < self:GetNextPrimaryFire() then return end
    self:SetNextPrimaryFire(CurTime() + fb.FireDelay)
    self:SetNextSecondaryFire(CurTime() + fb.FireDelay)
    if not IsFirstTimePredicted() then return end

    self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
    ply:SetAnimation(PLAYER_ATTACK1)
    self:EmitSound(self.FlashBallSound or "Weapon_Shotgun.Single", 80, 95, 1, CHAN_WEAPON)
    if CLIENT then return end

    -- Un seul rayon, aucun plomb et aucun DamageInfo : dégâts strictement nuls.
    ply:LagCompensation(true)
    local tr = util.TraceLine({
        start = ply:GetShootPos(),
        endpos = ply:GetShootPos() + ply:GetAimVector() * fb.Range,
        filter = {ply, self},
        mask = MASK_SHOT
    })
    ply:LagCompensation(false)
    local target = tr.Entity
    if IsValid(target) and target:IsPlayer() and target ~= ply then
        fb.Stun(target, ply)
    end
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

