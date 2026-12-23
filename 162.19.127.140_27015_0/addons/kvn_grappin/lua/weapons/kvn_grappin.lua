-- oink.industries
-- lua source: addons/kvn_grappin/lua/weapons/kvn_grappin.lua






AddCSLuaFile()

SWEP.PrintName = "Grappin"
SWEP.Author = "KAVEN, d'après AlicornLunaa"
SWEP.Instructions = "Clic gauche : lancer, puis tenir pour remonter\nClic droit : donner du mou\nR : décrocher"
SWEP.Category = "KAVEN"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Slot = 4
SWEP.SlotPos = 2
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.ViewModel = "models/weapons/v_pistol.mdl"
SWEP.WorldModel = "models/weapons/w_pistol.mdl"
SWEP.UseHands = true
SWEP.HoldType = "pistol"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

local G = KvnGrappin

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:SetupDataTables()
	self:NetworkVar("Entity", 0, "Crochet")
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.5)
	if IsValid(self:GetCrochet()) then return end
	local ply = self:GetOwner()
	if not IsValid(ply) then return end
	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
	self:EmitSound("kvn_grappin.tir")
	if CLIENT then return end

	local c = ents.Create("kvn_grappin_crochet")
	if not IsValid(c) then return end
	local dir = ply:GetAimVector()

	local tr = util.TraceLine({ start = ply:GetShootPos(), endpos = ply:GetShootPos() + dir * 24, filter = ply, mask = MASK_SOLID_BRUSHONLY })
	c:SetPos(tr.HitPos - dir * 4)
	c:SetAngles(dir:Angle() + Angle(90, 0, 0))
	c:Spawn()
	c:Activate()
	c:SetTireur(ply)
	c:SetArme(self)
	local phys = c:GetPhysicsObject()
	if IsValid(phys) then phys:ApplyForceCenter(dir * G.Force) end
	self:SetCrochet(c)
	self.Relache = false
end

function SWEP:SecondaryAttack()

end


function SWEP:Decrocher()
	local c = self:GetCrochet()
	if not IsValid(c) then return end
	if SERVER then
		c:EmitSound("kvn_grappin.lache")
		c:Remove()
		self:SetCrochet(NULL)
	end
end

function SWEP:Reload()
	if not IsValid(self:GetCrochet()) then return end
	if (self.ProchainR or 0) > CurTime() then return end
	self.ProchainR = CurTime() + 0.5
	self:Decrocher()
end

function SWEP:Think()
	if CLIENT then return end
	local c = self:GetCrochet()
	if not IsValid(c) then return end
	local ply = self:GetOwner()
	if not IsValid(ply) then return end

	if not self.Relache then
		if not ply:KeyDown(IN_ATTACK) then
			self.Relache = true
			c:Relacher()
		end
		return
	end
	local sens = 0
	if ply:KeyDown(IN_ATTACK) then sens = 1 elseif ply:KeyDown(IN_ATTACK2) then sens = -1 end
	c:Treuil(sens)
end

function SWEP:Holster()
	self:Decrocher()
	return true
end

function SWEP:OnRemove()
	self:Decrocher()
end

if CLIENT then

	local function modele(self)
		if IsValid(self.CrochetModele) then return self.CrochetModele end
		local m = ClientsideModel("models/props_junk/meathook001a.mdl", RENDERGROUP_OPAQUE)
		if not IsValid(m) then return end
		local mat = Matrix()
		mat:Scale(Vector(0.3, 0.3, 0.3))
		m:EnableMatrix("RenderMultiply", mat)
		m:SetNoDraw(true)
		self.CrochetModele = m
		return m
	end

	local function dessinerAuBout(self, a)
		if not a or IsValid(self:GetCrochet()) then return end
		local m = modele(self)
		if not m then return end
		local pos, ang = LocalToWorld(Vector(2, 0, 0), Angle(90, 0, 0), a.Pos, a.Ang)
		m:SetRenderOrigin(pos)
		m:SetRenderAngles(ang)
		m:SetupBones()
		m:DrawModel()
	end

	function SWEP:ViewModelDrawn(vm)
		if IsValid(vm) then dessinerAuBout(self, vm:GetAttachment(1)) end
	end

	function SWEP:DrawWorldModel(flags)
		self:DrawModel(flags)
		dessinerAuBout(self, self:GetAttachment(1))
	end

	local onRemove = SWEP.OnRemove
	function SWEP:OnRemove()
		if IsValid(self.CrochetModele) then self.CrochetModele:Remove() end
		onRemove(self)
	end
end

