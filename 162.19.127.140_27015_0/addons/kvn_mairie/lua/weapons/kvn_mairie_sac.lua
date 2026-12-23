-- oink.industries
-- lua source: addons/kvn_mairie/lua/weapons/kvn_mairie_sac.lua





AddCSLuaFile()

SWEP.PrintName = "Sac de billets"
SWEP.Author = "Kaven RP"
SWEP.Slot = 5
SWEP.SlotPos = 9
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = "models/weapons/c_bugbait.mdl"
SWEP.WorldModel = KvnMairie and KvnMairie.Modeles and KvnMairie.Modeles.Sac or "models/props_c17/suitcase001a.mdl"
SWEP.ViewModelFOV = 54
SWEP.UseHands = true
SWEP.HoldType = "normal"

SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.5)
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 1)
	if SERVER then
		local ply = self:GetOwner()
		if IsValid(ply) and ply:IsPlayer() then KvnMairie.PoserSac(ply) end
	end
end

function SWEP:Reload() end

function SWEP:Deploy()
	return true
end

function SWEP:Holster()
	return true
end

if SERVER then
	function SWEP:Equip(proprio)
		self.KvnProprio = proprio
	end


	function SWEP:OnRemove()
		local ply = self.KvnProprio
		if IsValid(ply) and KvnMairie.SacPerdu then KvnMairie.SacPerdu(ply) end
	end

	function SWEP:OnDrop()
		local ply = self.KvnProprio
		self:Remove()
		if IsValid(ply) and KvnMairie.SacPerdu then KvnMairie.SacPerdu(ply) end
	end

	return
end




local function rendu(nom)
	local R = KvnMairie and KvnMairie.RenduSac
	return R and R[nom]
end

function SWEP:DrawWorldModel(flags)
	local f = rendu("DrawWorldModel")
	if f then return f(self, flags) end
	self:DrawModel(flags)
end

function SWEP:GetViewModelPosition(pos, ang)
	local f = rendu("GetViewModelPosition")
	if f then return f(self, pos, ang) end
	return pos, ang
end

function SWEP:PreDrawViewModel(vm, arme, ply)
	local f = rendu("PreDrawViewModel")
	if f then return f(self, vm, arme, ply) end
	return true
end

function SWEP:PostDrawViewModel(vm, arme, ply)
	local f = rendu("PostDrawViewModel")
	if f then return f(self, vm, arme, ply) end
end

function SWEP:DrawHUD()
	local f = rendu("DrawHUD")
	if f then return f(self) end
	local montant = LocalPlayer():GetNWInt("kvn_sac", 0)
	draw.SimpleTextOutlined(KvnMairie.Euros(montant) .. "   ·   Clic droit : poser le sac", "Trebuchet24",
		ScrW() / 2, ScrH() - 74, Color(244, 247, 243, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(7, 17, 21, 170))
end

