-- oink.industries
-- lua source: addons/ld_misc/lua/weapons/ld_paintball_base.lua
if SERVER then AddCSLuaFile() end

SWEP.Base = "weapon_base"
SWEP.PrintName = "Lanceur de paintball"
SWEP.Author = "LockDown ; ressources : blackops7799 / Redenz"
SWEP.Category = "LockDown - Paintball"
SWEP.Spawnable = false
SWEP.UseHands = false
SWEP.ViewModel = "models/weapons/v_blazer.mdl"
SWEP.WorldModel = "models/weapons/w_blazer.mdl"
SWEP.HoldType = "ar2"
SWEP.Slot = 3
SWEP.DrawAmmo = true
SWEP.DrawCrosshair = true
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.Instructions = "Tir : marquer les joueurs. R : recharger."
SWEP.Primary = {ClipSize = 40, DefaultClip = 40, Automatic = true, Ammo = "none", Delay = 0.15}
SWEP.Secondary = {ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none"}
SWEP.PaintIndex = 1

-- Initialise la prise en main du lanceur ; retour nil.
function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
    if SERVER then
        local entry = LD_Paintball.Colors[self.PaintIndex]
        if entry then self:SetColor(entry[3]) end
    end
end

-- Tire une trace lag-compensee ; seule l'autorite serveur applique la peinture.
function SWEP:PrimaryAttack()
    local owner = self:GetOwner()
    if not IsValid(owner) or not owner:IsPlayer() then return end
    if owner:GetNW2Float("LD_PaintballProtectedUntil", 0) > CurTime() then return end
    if self:GetNW2Float("LD_PaintballReload", 0) > CurTime() then return end
    self:SetNextPrimaryFire(CurTime() + self.Primary.Delay)
    if self:Clip1() <= 0 then
        self:Reload()
        return
    end
    self:TakePrimaryAmmo(1)
    self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
    owner:SetAnimation(PLAYER_ATTACK1)
    if IsFirstTimePredicted() then self:EmitSound("marker/pbfire.wav", 70, 100, 0.8) end
    if CLIENT then return end
    owner:LagCompensation(true)
    local start = owner:GetShootPos()
    local trace = util.TraceLine({start = start, endpos = start + owner:GetAimVector() * 8192,
        filter = owner, mask = MASK_SHOT})
    owner:LagCompensation(false)
    LD_Paintball.Impact(trace, self.PaintIndex, owner, self)
end

-- Lance un rechargement de 2 secondes avec reserve illimitee ; retour nil.
function SWEP:Reload()
    if CLIENT or self:Clip1() >= self.Primary.ClipSize then return end
    if self:GetNW2Float("LD_PaintballReload", 0) > 0 then return end
    local finish = CurTime() + 2
    self:SetNW2Float("LD_PaintballReload", finish)
    self:SetNextPrimaryFire(finish)
    self:SendWeaponAnim(ACT_VM_RELOAD)
    local owner = self:GetOwner()
    if IsValid(owner) then owner:SetAnimation(PLAYER_RELOAD) end
end

-- Termine le rechargement sans timer lie a un ancien proprietaire ; retour nil.
function SWEP:Think()
    if CLIENT then return end
    local finish = self:GetNW2Float("LD_PaintballReload", 0)
    if finish > 0 and CurTime() >= finish then
        self:SetClip1(self.Primary.ClipSize)
        self:SetNW2Float("LD_PaintballReload", 0)
        self:SendWeaponAnim(ACT_VM_IDLE)
    end
end

-- Annule un rechargement lors du rangement ou du depot ; retour nil.
function SWEP:CancelReload()
    if SERVER then self:SetNW2Float("LD_PaintballReload", 0) end
end

-- Autorise le changement d'arme ; retour boolean.
function SWEP:Holster()
    self:CancelReload()
    return true
end

-- Nettoie l'etat quand l'arme est deposee ; retour nil.
function SWEP:OnDrop()
    self:CancelReload()
    if SERVER and self.LDPaintballMatch then self:Remove() end
end

-- Aucun tir secondaire ; retour nil.
function SWEP:SecondaryAttack() end

