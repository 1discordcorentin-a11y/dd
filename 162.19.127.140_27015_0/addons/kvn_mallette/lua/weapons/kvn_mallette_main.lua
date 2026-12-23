-- oink.industries
-- lua source: addons/kvn_mallette/lua/weapons/kvn_mallette_main.lua










AddCSLuaFile()

SWEP.PrintName = "Mallette"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "Clic gauche : poser la mallette"
SWEP.Category = "Kaven RP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 4
SWEP.SlotPos = 9
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = "models/weapons/c_bugbait.mdl"
SWEP.ViewModelFOV = 54
SWEP.UseHands = false
SWEP.WorldModel = "models/weapons/w_bugbait.mdl"
SWEP.HoldType = "normal"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.m_bPlayPickupSound = false
SWEP.KvnMalletteMain = true

local M = KvnMallette

function SWEP:SetupDataTables()
	self:NetworkVar("String", 0, "Classe")
	self:NetworkVar("String", 1, "Nom")
	self:NetworkVar("String", 2, "Format")
	self:NetworkVar("String", 3, "Famille")
end

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:Deploy()
	self:SetHoldType(self.HoldType)
	return true
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.6)
	self:SetNextSecondaryFire(CurTime() + 0.6)
	if SERVER then M.Poser(self:GetOwner(), self, false) end
end

function SWEP:SecondaryAttack()
	self:PrimaryAttack()
end

function SWEP:Reload() end

if SERVER then

	function SWEP:Charger(d)
		self.KvnDonnees = table.Copy(d)
		self:SetClasse(d.classe or "")
		self:SetNom(d.nom or "")
		self:SetFamille(d.famille or "")
		self:SetFormat(d.format or "longue")
	end


	function SWEP:Holster(vers)
		if self.KvnDonnees and IsValid(vers) and vers ~= self then
			local ply = self:GetOwner()
			timer.Simple(0, function()
				if IsValid(self) and IsValid(ply) and self.KvnDonnees then M.Poser(ply, self, true) end
			end)
		end
		return true
	end

	function SWEP:Think()
		local ply = self:GetOwner()
		if IsValid(ply) then self.KvnDernierePos = ply:GetPos() self.KvnDernierLacet = ply:EyeAngles().y end
	end



	function SWEP:OnRemove()
		if self.KvnDonnees then M.Secours(self) end
	end

	function SWEP:OnDrop()
		if self.KvnDonnees then M.Secours(self) end
		if IsValid(self) then self:Remove() end
	end
	return
end



function SWEP:DrawWorldModel(flags)
	if M.DessinerPortee then M.DessinerPortee(self, flags) end
end

function SWEP:DrawWorldModelTranslucent() end

function SWEP:PreDrawViewModel(vm, arme, ply)
	if M.PreVue then return M.PreVue(self, vm) end
end

function SWEP:PostDrawViewModel(vm, arme, ply)
	if M.PostVue then M.PostVue(self, vm) end
end

function SWEP:GetViewModelPosition(pos, ang)
	if M.PositionVue then return M.PositionVue(self, pos, ang) end
	return pos, ang
end

function SWEP:DrawHUD()
	if M.AideHUD then M.AideHUD(self) end
end

function SWEP:Holster() if M.Rangement then M.Rangement(self) end return true end
function SWEP:OnRemove() if M.Rangement then M.Rangement(self) end end

