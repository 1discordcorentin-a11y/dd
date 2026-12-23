-- oink.industries
-- lua source: addons/kvn_serflex/lua/weapons/kvn_serflex.lua






AddCSLuaFile()

SWEP.PrintName = "Serflex"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "Clic gauche tenu : ligoter · E sur lui : le menu · R sur lui : inspecter"
SWEP.Category = "Kaven RP"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 3
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = "models/kaven/serflex/serflex_sol.mdl"
SWEP.ViewModelFOV = 85
SWEP.UseHands = false
SWEP.HoldType = "slam"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = true, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.m_bPlayPickupSound = false

function SWEP:SetupDataTables()
	self:NetworkVar("Entity", 0, "Cible")
	self:NetworkVar("Float", 0, "Debut")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
	if SERVER then
		self:SetCible(NULL)
		self:SetDebut(0)
	end
end

local function serveur(f, arme)
	if CLIENT or not isfunction(f) then return end
	local ok, err = pcall(f, arme)
	if not ok then ErrorNoHalt("[Kaven Serflex] arme : " .. tostring(err) .. "\n") end
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.1)
	if SERVER and not IsValid(self:GetCible()) then serveur(KvnSerflex.Commencer, self) end
end

function SWEP:SecondaryAttack() self:SetNextSecondaryFire(CurTime() + 0.5) end
function SWEP:Reload() end

function SWEP:Think()
	if SERVER and IsValid(self:GetCible()) then serveur(KvnSerflex.Continuer, self) end
end

function SWEP:Holster()
	if SERVER and IsValid(self:GetCible()) then serveur(KvnSerflex.Arreter, self) end
	return true
end

if CLIENT then
	function SWEP:OnRemove() if IsValid(self.KvnTenu) then self.KvnTenu:Remove() end end
	function SWEP:PreDrawViewModel() return true end

	function SWEP:DoDrawCrosshair() if KvnSerflex.Moi and (KvnSerflex.Moi.cadre or 0) > 0.25 then return true end end
	function SWEP:DrawWorldModel()
		if isfunction(KvnSerflex.DessinMonde) then KvnSerflex.DessinMonde(self) else self:DrawModel() end
	end
end

