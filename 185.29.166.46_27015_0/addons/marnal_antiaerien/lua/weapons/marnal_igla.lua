-- oink.industries
-- lua source: addons/marnal_antiaerien/lua/weapons/marnal_igla.lua
if SERVER then
	AddCSLuaFile()
	AddCSLuaFile("marnal_aa/cl_igla.lua")
	AddCSLuaFile("marnal_aa/cl_epaule.lua")
end

SWEP.Base = "tfa_gun_base"
SWEP.Gun = "marnal_igla"
SWEP.PrintName = "Igla • antiaérien"
SWEP.Category = "Military RP"
SWEP.Instructions = "Maintenir la visée sur un aéronef adverse, attendre le verrouillage, puis tirer."
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.Slot = 4
SWEP.HoldType = "rpg"
SWEP.UseHands = true
SWEP.DrawCrosshair = false
SWEP.MuzzleFlashEnabled = false
SWEP.DisableChambering = true
SWEP.Primary.ClipSize = 1
SWEP.Primary.DefaultClip = 2
SWEP.Primary.Automatic = false
SWEP.Primary.RPM = 40
-- Munition propre à l'Igla (tfa/external/marnal_igla.lua) : jamais partagée avec les roquettes, ni redonnée par les caisses.
SWEP.Primary.Ammo = "marnal_igla"
SWEP.MarnalNoResupply = true
SWEP.Primary.AmmoConsumption = 1
SWEP.Primary.Damage = 0
SWEP.Primary.Sound = MarnalIgla and MarnalIgla.Sounds and "MarnalIgla.Tir" or "weapons/rpg/rocketfire1.wav"
SWEP.Primary.FiresUnderwater = false
SWEP.Secondary.IronFOV = 60
SWEP.Secondary.IronSightsEnabled = true
-- Modèles de la page Workshop si présents, sinon repli sur le contenu de base GMod.
local model = "models/krazy/weapons/igla_"
local original = file.Exists(model .. "v.mdl", "GAME") and file.Exists(model .. "w.mdl", "GAME")
SWEP.ViewModel = original and model .. "v.mdl" or "models/weapons/c_rpg.mdl"
SWEP.WorldModel = original and model .. "w.mdl" or "models/weapons/w_rocket_launcher.mdl"
SWEP.ViewModelFOV = original and 50 or 58
SWEP.IronSightsPos = original and Vector(-3.593, -0.612, 0.955) or Vector(-2, -3, -1.5)
SWEP.IronSightsAng = original and Vector(-1.278, -0.885, 0.589) or angle_zero
SWEP.ProceduralReloadTime = 1.5
local stored

local function base()
	stored = stored or weapons.GetStored("tfa_gun_base")

	return stored
end

function SWEP:Think2(...)
	base().Think2(self, ...)
	if SERVER and IsValid(self) and MarnalAA then MarnalAA.Update(self) end
end

function SWEP:CanPrimaryAttack()
	if not base().CanPrimaryAttack(self) then return false end
	if CLIENT then return self:GetNWBool("mrpAALock") end
	return MarnalAA ~= nil and MarnalAA.CanShoot(self)
end

-- TriggerAttack de TFA prélève déjà une munition et joue le son et l'animation.
-- Pas de balle hitscan, ni de second projectile côté client.
function SWEP:ShootBulletInformation()
	if CLIENT then return end
	local missile = MarnalAA and MarnalAA.FromGun(self)
	if not IsValid(missile) then
		self:SetClip1(1)
		return
	end

	if MarnalIgla and MarnalIgla.Dress then MarnalIgla.Dress(missile) end
end

function SWEP:Holster(...)
	if SERVER and MarnalAA then MarnalAA.Reset(self) end
	return base().Holster(self, ...)
end

function SWEP:OnDrop(...)
	if SERVER and MarnalAA then MarnalAA.Reset(self) end
	if base().OnDrop then return base().OnDrop(self, ...) end
end

if CLIENT then
	include("marnal_aa/cl_igla.lua")
	include("marnal_aa/cl_epaule.lua")
end

