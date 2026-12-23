-- oink.industries
-- lua source: addons/kvn_pompiers/lua/weapons/kvn_pompiers_lance.lua





AddCSLuaFile()

local C = KvnPompiers and KvnPompiers.Config
local O = C and C.Outils and C.Outils.lance or {}

SWEP.PrintName = "Lance à incendie"
SWEP.Author = "KAVEN"
SWEP.Category = "KAVEN - Pompiers"
SWEP.Instructions = "Clic gauche : ouvrir la lance. Clic droit : jet droit ou diffusé."
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 5
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.ViewModelFOV = O.fov or 62
SWEP.ViewModel = O.vue or "models/weapons/c_physcannon.mdl"
SWEP.WorldModel = O.monde or "models/weapons/w_physics.mdl"
SWEP.UseHands = true
SWEP.HoldType = O.tenue or "shotgun"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = true, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.KvnPompLance = true
SWEP.KvnPompOutil = true

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "Jet")
	self:NetworkVar("Bool", 1, "Diffuse")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
	self:SetJet(false)
	self.KvnPompEtatAnim = nil
	local O = KvnPompiers.Config.Outils.lance
	self.KvnPompAnimSuite = CurTime() + KvnPompiers.JouerVue(self, O.seq.sortie)
	self.KvnPompAnimProchaine = O.seq.repos
	self.KvnPompEtatAnim = "repos"
	return true
end

function SWEP:Holster()
	self:SetJet(false)
	if SERVER then

		local owner = self:GetOwner()
		if IsValid(owner) and not self.KvnPompRange then
			self.KvnPompRange = true


			local camion = owner:GetNW2Entity("kvnp_camion")
			timer.Simple(0, function()
				if IsValid(owner) and KvnPompiers.RangerLance and owner:GetNW2Entity("kvnp_camion") == camion then
					KvnPompiers.RangerLance(owner)
				end
			end)
		end
	end
	return true
end

function SWEP:PrimaryAttack() end

function SWEP:SecondaryAttack()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	self:SetNextSecondaryFire(CurTime() + 0.35)
	local g = SERVER and KvnPompiers.GradeDe(owner) or (KvnPompiers.Moi and KvnPompiers.Moi.grade) or 1
	if not KvnPompiers.ADebloque(g, "diffuse") then
		if SERVER then KvnPompiers.Indice(owner, "Le jet diffusé s'ouvre au grade de Caporal-chef") end
		return
	end
	self:SetDiffuse(not self:GetDiffuse())
	if IsFirstTimePredicted() then self:EmitSound("buttons/lever7.wav", 55, self:GetDiffuse() and 120 or 95, 0.5) end
end

function SWEP:Reload() end



function SWEP:Think()
	local owner = self:GetOwner()
	if not IsValid(owner) then return end
	local camion = owner:GetNW2Entity("kvnp_camion")
	local eau = IsValid(camion) and camion:GetNW2Int("kvnp_eau", 0) or 0
	local veut = owner:KeyDown(IN_ATTACK) and eau > 0 and not owner:InVehicle()
	if self:GetJet() ~= veut then self:SetJet(veut) end
	KvnPompiers.AnimerJet(self, veut, KvnPompiers.Config.Outils.lance.seq)
	if SERVER then
		if veut then
			local t = CurTime()
			self.KvnPompPas = self.KvnPompPas or t
			local dt = t - self.KvnPompPas
			if dt >= KvnPompiers.Config.Lance.frequence then
				self.KvnPompPas = t
				if not KvnPompiers.PasLance(owner, self, math.min(dt, 0.3)) then
					self:SetJet(false)
					KvnPompiers.Indice(owner, "Citerne vide : caserne ou borne à incendie")
				end
			end
		else
			self.KvnPompPas = nil
			if owner:KeyDown(IN_ATTACK) and eau <= 0 then KvnPompiers.Indice(owner, "Citerne vide : caserne ou borne à incendie") end
		end
	end
end

if CLIENT then
	function SWEP:DrawWeaponSelection(x, y, w, h, a)
		if KvnPompiers.DessinerSelection then KvnPompiers.DessinerSelection("lance", x, y, w, h, a) end
	end
end

