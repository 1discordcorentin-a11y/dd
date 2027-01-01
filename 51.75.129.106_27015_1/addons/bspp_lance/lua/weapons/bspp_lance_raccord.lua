-- oink.industries
-- lua source: addons/bspp_lance/lua/weapons/bspp_lance_raccord.lua
AddCSLuaFile()

SWEP.Base = "bspp_lance_lance"
SWEP.PrintName = "Tuyau d'alimentation"
SWEP.Instructions = "E sur une borne : brancher | R : poser"
SWEP.Spawnable = false
SWEP.ObjetBsppLance = "alimentation"

function SWEP:EtatJetBspp()
	return 0, 0, false
end

function SWEP:SecondaryAttack() end

function SWEP:Think()
	if SERVER and not IsValid(self:GetTuyau()) then self:GetOwner():StripWeapon(self:GetClass()) end
end

