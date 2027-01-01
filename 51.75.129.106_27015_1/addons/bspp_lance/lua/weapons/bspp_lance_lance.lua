-- oink.industries
-- lua source: addons/bspp_lance/lua/weapons/bspp_lance_lance.lua
AddCSLuaFile()

SWEP.PrintName = "Lance à débit variable"
SWEP.Author = "BSPP"
SWEP.Instructions = "Clic gauche : ouvrir | Clic droit : type de jet | R : poser"
SWEP.Category = "Sapeurs-Pompiers de Paris"
SWEP.Spawnable = false
SWEP.EstTuyauBsppLance = true

SWEP.ViewModel = "models/weapons/c_irifle.mdl"
SWEP.WorldModel = "models/weapons/w_smg1.mdl"
SWEP.ViewModelFOV = 60
SWEP.UseHands = true
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.Slot = 1
SWEP.SlotPos = 9
SWEP.ObjetBsppLance = "lance"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

local DELAI_MODE = 0.35
local PRESSION_MIN_JET = 4
local INTERVALLE_JET = 0.1

function SWEP:SetupDataTables()
	self:NetworkVar("Entity", 0, "Tuyau")
	self:NetworkVar("Bool", 0, "Ouvert")
	self:NetworkVar("Int", 0, "Mode")

	if SERVER then self:SetMode(1) end
end

function SWEP:Initialize()
	self:SetHoldType("shotgun")
end

function SWEP:EtatJetBspp()
	local tuyau = self:GetTuyau()
	if not IsValid(tuyau) or not self:GetOuvert() then return 0, 0, false end

	local pompe = tuyau:GetPompe()
	if not IsValid(pompe) then return 0, 0, false end

	local ligne = tuyau:GetLigne()
	local debit = pompe:DebitLigne(ligne)
	local mousse = pompe:MousseActive(ligne) and pompe:GetMousse() > 0

	return BsppLance.PressionLance(debit, BsppLance.Modes[self:GetMode()].debit), debit, mousse
end

function SWEP:OuvertEtSousPression()
	return self:EtatJetBspp() > PRESSION_MIN_JET
end

function SWEP:PrimaryAttack() end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + DELAI_MODE)
	self:SetMode(self:GetMode() % #BsppLance.Modes + 1)
	if SERVER then self:GetOwner():EmitSound("bspp_lance/vanne.wav", 55, 130, 0.5) end
end

function SWEP:Reload()
	if CLIENT or not self:GetOwner():KeyPressed(IN_RELOAD) then return end

	local tuyau = self:GetTuyau()
	if IsValid(tuyau) then BsppLance.Poser(tuyau) end
end

function SWEP:Think()
	if CLIENT then return end

	local tuyau = self:GetTuyau()

	if not IsValid(tuyau) then
		self:GetOwner():StripWeapon(self:GetClass())

		return
	end

	local ouvert = self:GetOwner():KeyDown(IN_ATTACK)
	if ouvert ~= self:GetOuvert() then self:SetOuvert(ouvert) end
	if not ouvert or CurTime() < (self.prochainJet or 0) then return end

	self.prochainJet = CurTime() + INTERVALLE_JET
	BsppLance.AppliquerJet(self, INTERVALLE_JET)
	BsppLance.AppliquerRecul(self, INTERVALLE_JET)
end

function SWEP:Holster()
	if SERVER then self:SetOuvert(false) end

	return true
end

function SWEP:OnDrop()
	self:Remove()
end

if SERVER then return end

function SWEP:PreDrawViewModel()
	render.SetBlend(0)
end

function SWEP:ViewModelDrawn(vm)
	render.SetBlend(1)
	BsppLance.DessinerEnMain(vm, self.ObjetBsppLance)
end

function SWEP:DrawWorldModel()
	local porteur = self:GetOwner()
	if not IsValid(porteur) then return end

	local pos, ang = BsppLance.PoseEnMain(porteur)
	BsppLance.DessinerObjet(self.ObjetBsppLance, pos, ang)
end

