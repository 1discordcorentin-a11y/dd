-- oink.industries
-- lua source: addons/kvn_police/lua/weapons/kvn_menottes.lua











AddCSLuaFile()

SWEP.PrintName = "Menottes"
SWEP.Author = "Kaven RP"
SWEP.Instructions = "Clic gauche : menotter ou libérer · Clic droit : escorter, mettre en voiture · R : fouiller"
SWEP.Category = "Kaven RP"
SWEP.Spawnable = false
SWEP.AdminOnly = true
SWEP.Slot = 1
SWEP.SlotPos = 2
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true
SWEP.ViewModel = "models/sterling/c_enchanced_handcuffs.mdl"
SWEP.WorldModel = "models/sterling/w_enhanced_handcuffs.mdl"
SWEP.ViewModelFOV = 85
SWEP.UseHands = true
SWEP.HoldType = "pistol"
SWEP.Primary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.m_bPlayPickupSound = false

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)
end

local function serveur(nom, arme)
	if CLIENT then return end
	local KM = KvnPolice and KvnPolice.Menottes
	local f = KM and KM[nom]
	if not isfunction(f) then return end
	local ok, err = pcall(f, arme)
	if not ok then ErrorNoHalt("[Kaven Gendarmerie] menottes, " .. nom .. " : " .. tostring(err) .. "\n") end
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.5)
	serveur("Primaire", self)
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + 0.5)
	serveur("Secondaire", self)
end

function SWEP:Reload()
	serveur("Recharger", self)
end

