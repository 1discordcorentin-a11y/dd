-- oink.industries
-- lua source: addons/kvn_police/lua/weapons/kvn_carnet.lua







AddCSLuaFile()

SWEP.PrintName = "Carnet d'amendes"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "Clic gauche sur un joueur ou un véhicule : le verbaliser"
SWEP.Category = "Kaven RP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 3
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = "models/props_lab/clipboard.mdl"
SWEP.UseHands = false
SWEP.HoldType = "slam"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.m_bPlayPickupSound = false

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 1)
	if CLIENT then return end
	local KM = KvnPolice and KvnPolice.Menottes
	if not (KM and isfunction(KM.Carnet)) then return end
	local ok, err = pcall(KM.Carnet, self)
	if not ok then ErrorNoHalt("[Kaven Gendarmerie] carnet : " .. tostring(err) .. "\n") end
end

function SWEP:SecondaryAttack() end

if CLIENT then
	function SWEP:PreDrawViewModel() return true end
end

