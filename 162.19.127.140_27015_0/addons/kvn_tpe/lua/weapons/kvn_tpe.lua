-- oink.industries
-- lua source: addons/kvn_tpe/lua/weapons/kvn_tpe.lua











AddCSLuaFile()

SWEP.PrintName = "Terminal de paiement"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "Clic gauche : tendre au client · Clic droit : montant · R : historique"
SWEP.Category = "Kaven RP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 6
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

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "Tendu")
	self:NetworkVar("Int", 0, "Montant")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
	self:SetHoldType(self.HoldType)
	self:SendWeaponAnim(ACT_VM_IDLE)
	return true
end


function SWEP:Holster()
	if SERVER and KvnTPE and KvnTPE.Range then KvnTPE.Range(self:GetOwner()) end
	return true
end

function SWEP:OnRemove()
	if SERVER and KvnTPE and KvnTPE.Range and IsValid(self:GetOwner()) then KvnTPE.Range(self:GetOwner()) end
end


function SWEP:TranslateActivity(act)
	local ht = self:GetTendu() and "pistol" or self.HoldType
	if self.KvnTenue ~= ht then
		self.KvnTenue = ht
		self:SetHoldType(ht)
	end
	if self.ActivityTranslate and self.ActivityTranslate[act] ~= nil then return self.ActivityTranslate[act] end
	return -1
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.5)
	if CLIENT and IsFirstTimePredicted() and KvnTPE.Tendre then KvnTPE.Tendre() end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.4)
	if CLIENT and IsFirstTimePredicted() and KvnTPE.ClicDroit then KvnTPE.ClicDroit() end
end

function SWEP:Reload()
	local ply = self:GetOwner()
	if not IsValid(ply) or not ply:KeyPressed(IN_RELOAD) then return end
	if CLIENT and IsFirstTimePredicted() and KvnTPE.OuvrirHisto then KvnTPE.OuvrirHisto() end
end

if SERVER then return end




function SWEP:PreDrawViewModel()
	render.SetBlend(0)
end

function SWEP:PostDrawViewModel()
	render.SetBlend(1)
	if KvnTPE.DessinerVue then KvnTPE.DessinerVue(self) end
end

function SWEP:DrawWorldModel()
	if KvnTPE.DessinerMonde then KvnTPE.DessinerMonde(self) end
end

function SWEP:DrawWorldModelTranslucent() end

function SWEP:DrawHUD()
	if KvnTPE.DessinerHUD then KvnTPE.DessinerHUD(self) end
end

