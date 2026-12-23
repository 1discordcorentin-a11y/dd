-- oink.industries
-- lua source: addons/kvn_entreprises/lua/weapons/kvn_ent_tablette.lua












AddCSLuaFile()


KAVEN = KAVEN or {}
KAVEN.ColumnsWeapons = KAVEN.ColumnsWeapons or {}
KAVEN.ColumnsWeapons.kvn_ent_tablette = { "Tablette", "TAB", "util" }

SWEP.PrintName = "Tablette d'entreprise"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "Clic gauche : gérer ton entreprise · Échap : fermer"
SWEP.Category = "Kaven RP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 6
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.ViewModelFOV = 62
SWEP.UseHands = false
SWEP.WorldModel = "models/weapons/w_bugbait.mdl"
SWEP.HoldType = "normal"
SWEP.BobScale = 0
SWEP.SwayScale = 0.6
SWEP.m_bPlayPickupSound = false
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

local function CL() return KvnEntreprises and KvnEntreprises.TabletteCl end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	if CLIENT then

		self:SetRenderBounds(Vector(-40, -40, -10), Vector(40, 40, 80))
		local t = CL()
		if t and t.Preparer then t.Preparer() end
	end
end

function SWEP:Deploy()
	self:SetHoldType(self.HoldType)
	if CLIENT and IsFirstTimePredicted() and self:GetOwner() == LocalPlayer() then
		local t = CL()
		if t and t.Deploiement then t.Deploiement(self) end
	end
	return true
end

function SWEP:Holster()

	if CLIENT and IsValid(self:GetOwner()) and self:GetOwner() == LocalPlayer() then
		local t = CL()
		if t and t.Fermer then t.Fermer() end
		if t and t.Rangement then t.Rangement(self) end
	end
	return true
end

function SWEP:OnRemove()
	if CLIENT and IsValid(self:GetOwner()) and self:GetOwner() == LocalPlayer() then
		local t = CL()
		if t and t.Fermer then t.Fermer() end
		if t and t.Rangement then t.Rangement(self) end
	end
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.6)
	self:SetNextSecondaryFire(CurTime() + 0.6)
	if not SERVER then return end
	local T = KvnEntreprises and KvnEntreprises.Tablette
	local ply = self:GetOwner()
	if T and T.Ouvrir and IsValid(ply) and ply:IsPlayer() then T.Ouvrir(ply) end
end

function SWEP:SecondaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.6)
	self:SetNextSecondaryFire(CurTime() + 0.6)
end

function SWEP:Reload() end

if SERVER then return end



function SWEP:DrawWorldModel()
	local t = CL()
	if t and t.DessinerMonde then t.DessinerMonde(self) end
end

function SWEP:DrawWorldModelTranslucent() end

function SWEP:PreDrawViewModel(vm)
	local t = CL()
	if t and t.PreVue then return t.PreVue(self, vm) end
	return true
end

function SWEP:PostDrawViewModel(vm)
	local t = CL()
	if t and t.PostVue then t.PostVue(self, vm) end
end

function SWEP:GetViewModelPosition(pos, ang)
	local t = CL()
	if t and t.PositionVue then return t.PositionVue(self, pos, ang) end
	return pos, ang
end

function SWEP:DrawHUD()
	local t = CL()
	if t and t.AideHUD then t.AideHUD(self) end
end

