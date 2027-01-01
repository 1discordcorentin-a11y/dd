-- oink.industries
-- lua source: addons/bspp_lance/lua/weapons/bspp_extincteur.lua
AddCSLuaFile()

SWEP.PrintName = "Extincteur"
SWEP.Author = "BSPP"
SWEP.Instructions = "Clic gauche : utiliser | R : poser"
SWEP.Category = "Sapeurs-Pompiers de Paris"
SWEP.Spawnable = false
SWEP.EstExtincteurBsppLance = true
SWEP.FinesseJet = 0.4

SWEP.ViewModel = "models/weapons/c_irifle.mdl"
SWEP.WorldModel = "models/weapons/w_smg1.mdl"
SWEP.ViewModelFOV = 60
SWEP.UseHands = true
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.Slot = 1
SWEP.SlotPos = 10

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

local CONFIG = BsppLance.Config
local INTERVALLE_JET = 0.1
local VITESSE_PAR_PORTEE = 1.5
local COEF_VITESSE = 110

function SWEP:SetupDataTables()
	self:NetworkVar("Int", 0, "Genre")
	self:NetworkVar("Float", 0, "Charge")
	self:NetworkVar("Bool", 0, "Ouvert")

	if SERVER then
		self:SetGenre(1)
		self:SetCharge(1)
	end
end

function SWEP:Initialize()
	self:SetHoldType("normal")
	if CLIENT then return end

	timer.Simple(0, function()
		if not IsValid(self) or self.ncDonne then return end

		self.transfere = true
		self:Remove()
	end)
end

function SWEP:Infos()
	return CONFIG.Extincteurs[self:GetGenre()] or CONFIG.Extincteurs[1]
end

function SWEP:EnMarche()
	return self:GetOuvert() and self:GetCharge() > 0
end

function SWEP:EtatJetBspp()
	local infos = self:Infos()
	if infos.id ~= "eau" or not self:EnMarche() then return 0, 0, false end

	return (infos.portee * VITESSE_PAR_PORTEE / COEF_VITESSE) ^ 2, 0, false
end

function SWEP:GetMode()
	return 1
end

function SWEP:PrimaryAttack() end

function SWEP:SecondaryAttack() end

function SWEP:Reload()
	if CLIENT or not self:GetOwner():KeyPressed(IN_RELOAD) then return end

	BsppLance.PoserExtincteur(self:GetOwner(), self)
end

function SWEP:Think()
	if CLIENT then return end

	local charge = self:GetCharge()
	local ouvert = self:GetOwner():KeyDown(IN_ATTACK) and charge > 0
	if ouvert ~= self:GetOuvert() then self:SetOuvert(ouvert) end
	if not ouvert or CurTime() < (self.prochainJet or 0) then return end

	self.prochainJet = CurTime() + INTERVALLE_JET
	BsppLance.AppliquerExtincteur(self, INTERVALLE_JET)
	self:SetCharge(math.max(0, charge - INTERVALLE_JET / self:Infos().duree))

	if self:GetCharge() <= 0 then
		BsppLance.Notifier(self:GetOwner(), "Extincteur vide : range-le dans un camion pour le recharger.", true)
	end
end

function SWEP:Holster()
	if SERVER then self:SetOuvert(false) end

	return true
end

if SERVER then
	function SWEP:OnDrop()
		self:Remove()
	end

	function SWEP:OnRemove()
		BsppLance.RendreExtincteur(self)
	end

	return
end

function SWEP:PreDrawViewModel()
	render.SetBlend(0)
end

function SWEP:ViewModelDrawn(vm)
	render.SetBlend(1)
	BsppLance.DessinerExtincteurVue(vm, self)
end

function SWEP:DrawWorldModel()
	local porteur = self:GetOwner()
	if IsValid(porteur) then BsppLance.DessinerExtincteurPorte(self, porteur) end
end

