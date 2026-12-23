-- oink.industries
-- lua source: addons/kvn_police/lua/weapons/kvn_drone_tablette.lua














AddCSLuaFile()

SWEP.PrintName = "Tablette du drone"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "Clic gauche : drone · Clic droit : mode / image · R : verrou"
SWEP.Category = "Kaven RP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 4
SWEP.SlotPos = 10
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.ViewModelFOV = 54
SWEP.UseHands = false
SWEP.WorldModel = ""
SWEP.HoldType = "slam"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.m_bPlayPickupSound = false

function SWEP:SetupDataTables()
	self:NetworkVar("Bool", 0, "Pilote")
	self:NetworkVar("Entity", 0, "Drone")
	self:NetworkVar("Entity", 1, "Flux")
end

function SWEP:Initialize()
	self:SetHoldType("slam")
end

function SWEP:Deploy()
	self:SetHoldType("slam")
	return true
end

function SWEP:Holster()
	if SERVER then
		self:SetPilote(false)
		self:SetFlux(NULL)
	end
	return true
end

function SWEP:OnRemove()
	if SERVER and IsValid(self) then
		self:SetPilote(false)
		self:SetFlux(NULL)
	end
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.4)
	if SERVER and KvnPolice.DroneAction then KvnPolice.DroneAction(self:GetOwner(), self, "gauche") end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.3)
	if SERVER and KvnPolice.DroneAction then KvnPolice.DroneAction(self:GetOwner(), self, "droit") end
end

function SWEP:Reload()

	if (self.prochainR or 0) > CurTime() then return end
	self.prochainR = CurTime() + 0.5
	if SERVER and KvnPolice.DroneAction then KvnPolice.DroneAction(self:GetOwner(), self, "r") end
end


function SWEP:VeutMolette()
	return self:GetPilote()
end

if SERVER then return end

function SWEP:PreDrawViewModel()
	return true
end

function SWEP:AdjustMouseSensitivity()
	if self:GetPilote() and KvnPolice.DroneZoom then return KvnPolice.DroneZoom() / 75 end
end

function SWEP:DrawHUD()
	if KvnPolice.DroneHUDTablette then KvnPolice.DroneHUDTablette(self) end
end


local TAILLE = Vector(1, 9.5, 6.5)
local DECALAGE, TOURNE = Vector(4, -1.5, -3.5), Angle(0, -10, 180)
function SWEP:DrawWorldModel()
	local p = self:GetOwner()
	if not IsValid(p) then return end
	local os = p:LookupBone("ValveBiped.Bip01_R_Hand")
	if not os then return end
	local m = p:GetBoneMatrix(os)
	if not m then return end
	if not IsValid(self.boitier) then
		self.boitier = ClientsideModel("models/hunter/blocks/cube025x025x025.mdl", RENDERGROUP_OPAQUE)
		if not IsValid(self.boitier) then return end
		self.boitier:SetNoDraw(true)
		self.boitier:SetMaterial("models/debug/debugwhite")
		local mn, mx = self.boitier:GetModelBounds()
		local t = mx - mn
		local ech = Matrix()
		ech:Scale(Vector(TAILLE.x / t.x, TAILLE.y / t.y, TAILLE.z / t.z))
		self.boitier:EnableMatrix("RenderMultiply", ech)
	end
	local pos, ang = LocalToWorld(DECALAGE, TOURNE, m:GetTranslation(), m:GetAngles())
	self.boitier:SetRenderOrigin(pos)
	self.boitier:SetRenderAngles(ang)
	render.SetColorModulation(0.07, 0.07, 0.08)
	self.boitier:DrawModel()
	render.SetColorModulation(1, 1, 1)
end

function SWEP:OnRemove()
	if IsValid(self.boitier) then self.boitier:Remove() end
end

