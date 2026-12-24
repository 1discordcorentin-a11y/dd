-- oink.industries
-- lua source: addons/scp_radio/lua/weapons/weapon_scpradio.lua
AddCSLuaFile()

SWEP.Base           = "weapon_base"
SWEP.PrintName      = "Radio"
SWEP.Author         = "LockDown"
SWEP.Category       = "SCP - Radio"
SWEP.Instructions   = "Doit être dans l'inventaire pour utiliser la radio.\nClic gauche pour manipuler la radio\nClic droit pour choisir une fréquence\nJ : canal · M : écoute · P : micro"
SWEP.Spawnable      = true
SWEP.AdminSpawnable = true
SWEP.AdminOnly      = false

SWEP.Primary   = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

SWEP.Slot           = 5
SWEP.SlotPos        = 0
SWEP.DrawAmmo       = false
SWEP.DrawCrosshair  = false
SWEP.AutoSwitchTo   = false
SWEP.AutoSwitchFrom = false

SWEP.ViewModelFOV = 70
SWEP.ViewModel    = "models/realistic_police/radio/c_radio.mdl"
SWEP.WorldModel   = "models/realistic_police/radio/w_radio.mdl"
SWEP.UseHands     = true
SWEP.HoldType     = "pistol"

-- Applique la posture utilisée pour tenir le modèle en troisième personne.
function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

-- Joue la sortie de la radio et réinitialise la pose de manipulation.
function SWEP:Deploy()
	self:SetHoldType(self.HoldType)
	self.RadioRaised = false
	self.RadioTransitioning = true
	self:SendWeaponAnim(ACT_VM_DRAW)
	self:SetNextPrimaryFire(CurTime() + self:SequenceDuration())
	return true
end

-- Alterne les deux poses de la radio en première personne.
function SWEP:PrimaryAttack()
	if CLIENT then return end

	self.RadioRaised = not self.RadioRaised
	self.RadioTransitioning = true
	self:SendWeaponAnim(self.RadioRaised and ACT_VM_PRIMARYATTACK or ACT_VM_IDLE_LOWERED)
	self:SetNextPrimaryFire(CurTime() + math.max(self:SequenceDuration(), 0.3))
end

-- Enchaîne sur la boucle de la pose courante à la fin de la transition.
function SWEP:Think()
	if CLIENT or not self.RadioTransitioning or CurTime() < self:GetNextPrimaryFire() then return end

	self.RadioTransitioning = false
	self:SendWeaponAnim(self.RadioRaised and ACT_VM_DRAW_DEPLOYED or ACT_VM_IDLE)
end

-- Ouvre le réglage de la fréquence au clic droit avec la radio en main.
function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.3)
	if SERVER and game.SinglePlayer() then
		self:CallOnClient("SecondaryAttack")
	elseif CLIENT and IsFirstTimePredicted() and SCPR and SCPR.OpenFrequency then
		SCPR.OpenFrequency()
	end
end

function SWEP:Reload() end

function SWEP:ShouldDropOnDie()
	return false
end

