-- oink.industries
-- lua source: addons/kvn_police/lua/weapons/kvn_menotte.lua







AddCSLuaFile()

SWEP.PrintName = "Menotté"
SWEP.Author = "Kaven RP"
SWEP.Instructions = ""
SWEP.Category = "Kaven RP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 0
SWEP.SlotPos = 9
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = false
SWEP.HoldType = "normal"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.m_bPlayPickupSound = false

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:PrimaryAttack() self:SetNextPrimaryFire(CurTime() + 1) end
function SWEP:SecondaryAttack() self:SetNextSecondaryFire(CurTime() + 1) end
function SWEP:Reload() end

if CLIENT then
	function SWEP:PreDrawViewModel() return true end
	function SWEP:DrawWorldModel() end

	function SWEP:DrawHUD()
		local KM = KvnPolice and KvnPolice.Menottes
		if KM and isfunction(KM.DessinMenotte) then KM.DessinMenotte() end
	end
end

