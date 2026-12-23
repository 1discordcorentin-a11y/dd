-- oink.industries
-- lua source: addons/kvn_carte/lua/weapons/kvn_carte.lua











AddCSLuaFile()

SWEP.PrintName = "Carte d'identité"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "Clic gauche : montrer · Clic droit : lire · R : retourner"
SWEP.Category = "Kaven RP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 1
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = "models/weapons/c_bugbait.mdl"
SWEP.ViewModelFOV = 54
SWEP.UseHands = false
SWEP.WorldModel = "models/weapons/w_bugbait.mdl"
SWEP.HoldType = "slam"
SWEP.SwayScale = 0
SWEP.BobScale = 0
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.m_bPlayPickupSound = false

SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = true
SWEP.Weight = 1

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
	self:SetHoldType(self.HoldType)


	self:SendWeaponAnim(ACT_VM_IDLE)
	if CLIENT and KvnCarte.Sortie and self:GetOwner() == LocalPlayer() then KvnCarte.Sortie(self) end
	return true
end

function SWEP:Holster()
	return true
end



function SWEP:TranslateActivity(act)
	local ht = self:GetNW2Float("kvn_montre", 0) > CurTime() and "pistol" or self.HoldType
	if self.KvnTenue ~= ht then
		self.KvnTenue = ht
		self:SetHoldType(ht)
	end
	if self.ActivityTranslate and self.ActivityTranslate[act] ~= nil then return self.ActivityTranslate[act] end
	return -1
end

function SWEP:PrimaryAttack()
	local delai = (KvnCarte.Config and KvnCarte.Config.DelaiMontrer) or 2.5
	self:SetNextPrimaryFire(CurTime() + delai)
	self:SetNextSecondaryFire(CurTime() + 1.4)
	if SERVER then
		KvnCarte.Montrer(self:GetOwner(), self:GetClass())
	elseif IsFirstTimePredicted() and KvnCarte.MontrerAnim then
		KvnCarte.MontrerAnim()
	end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.35)
	if CLIENT and IsFirstTimePredicted() and KvnCarte.Lire then KvnCarte.Lire() end
end

function SWEP:Reload()
	local ply = self:GetOwner()
	if not IsValid(ply) or not ply:KeyPressed(IN_RELOAD) then return end
	if (self.KvnRetourne or 0) > CurTime() then return end
	self.KvnRetourne = CurTime() + 0.5
	if CLIENT and IsFirstTimePredicted() and KvnCarte.Retourner then KvnCarte.Retourner() end
end

if SERVER then return end





function SWEP:DrawWorldModel()
	if KvnCarte.Porteur then KvnCarte.Porteur(self:GetOwner()) end
end

function SWEP:DrawWorldModelTranslucent() end

function SWEP:GetViewModelPosition(pos, ang)
	if KvnCarte.PositionVue then return KvnCarte.PositionVue(self, pos, ang) end
	return pos, ang
end

function SWEP:PreDrawViewModel(vm)
	if KvnCarte.AvantVue then return KvnCarte.AvantVue(self, vm) end
end

function SWEP:PostDrawViewModel(vm)
	if KvnCarte.ApresVue then KvnCarte.ApresVue(self, vm) end
end

function SWEP:DrawHUD()
	if KvnCarte.AideHUD then KvnCarte.AideHUD(self) end
end

