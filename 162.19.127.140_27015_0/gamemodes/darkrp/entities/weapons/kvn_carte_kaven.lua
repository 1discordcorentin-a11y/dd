-- oink.industries
-- lua source: gamemodes/darkrp/entities/weapons/kvn_carte_kaven.lua















AddCSLuaFile()

SWEP.PrintName = "Carte KAVEN"
SWEP.Author = "KAVEN"
SWEP.Instructions = "Clic gauche : montrer · Clic droit : lire · R : retourner"
SWEP.Category = "KAVEN"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 2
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

local CK = KAVEN and KAVEN.CarteKaven

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
	self:SetHoldType(self.HoldType)
	self:SendWeaponAnim(ACT_VM_IDLE)
	CK = CK or (KAVEN and KAVEN.CarteKaven)
	if CLIENT and CK and CK.Sortie and self:GetOwner() == LocalPlayer() then CK.Sortie(self) end
	return true
end

function SWEP:Holster()
	return true
end



function SWEP:TranslateActivity(act)
	local ht = self:GetNW2Float("kvn_ck_montre", 0) > CurTime() and "pistol" or self.HoldType
	if self.KvnTenue ~= ht then
		self.KvnTenue = ht
		self:SetHoldType(ht)
	end
	if self.ActivityTranslate and self.ActivityTranslate[act] ~= nil then return self.ActivityTranslate[act] end
	return -1
end

function SWEP:PrimaryAttack()
	CK = CK or (KAVEN and KAVEN.CarteKaven)
	self:SetNextPrimaryFire(CurTime() + ((CK and CK.DelaiMontrer) or 2.5))
	self:SetNextSecondaryFire(CurTime() + 1.4)
	if SERVER then
		if CK and CK.Montrer then CK.Montrer(self:GetOwner()) end
	elseif IsFirstTimePredicted() and CK and CK.MontrerAnim then
		CK.MontrerAnim()
	end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.35)
	CK = CK or (KAVEN and KAVEN.CarteKaven)
	if CLIENT and IsFirstTimePredicted() and CK and CK.Lire then CK.Lire() end
end

function SWEP:Reload()
	local ply = self:GetOwner()
	if not IsValid(ply) or not ply:KeyPressed(IN_RELOAD) then return end
	if (self.KvnRetourne or 0) > CurTime() then return end
	self.KvnRetourne = CurTime() + 0.5
	CK = CK or (KAVEN and KAVEN.CarteKaven)
	if CLIENT and IsFirstTimePredicted() and CK and CK.Retourner then CK.Retourner() end
end



function SWEP:OnDrop()
	if SERVER then self:Remove() end
end

if SERVER then return end





function SWEP:DrawWorldModel()
	CK = CK or (KAVEN and KAVEN.CarteKaven)
	if CK and CK.Porteur then CK.Porteur(self:GetOwner(), self) end
end

function SWEP:DrawWorldModelTranslucent() end

function SWEP:GetViewModelPosition(pos, ang)
	CK = CK or (KAVEN and KAVEN.CarteKaven)
	if CK and CK.PositionVue then return CK.PositionVue(self, pos, ang) end
	return pos, ang
end

function SWEP:PreDrawViewModel(vm)
	if CK and CK.AvantVue then return CK.AvantVue(self, vm) end
end

function SWEP:PostDrawViewModel(vm)
	if CK and CK.ApresVue then CK.ApresVue(self, vm) end
end

function SWEP:DrawHUD()
	if CK and CK.AideHUD then CK.AideHUD(self) end
end

