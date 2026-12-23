-- oink.industries
-- lua source: addons/scp_radio/lua/weapons/weapon_scpradio_config.lua
AddCSLuaFile()

SWEP.PrintName = "Configurateur radio"
SWEP.Category  = "SCP - Radio"
SWEP.Instructions = "Clic gauche : configurer les canaux radio et les jobs autorisés"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.Primary   = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }
SWEP.Secondary = { ClipSize = -1, DefaultClip = -1, Automatic = false, Ammo = "none" }

SWEP.Slot         = 5
SWEP.DrawAmmo     = false
SWEP.ViewModel    = "models/weapons/c_toolgun.mdl"
SWEP.WorldModel   = "models/weapons/w_toolgun.mdl"
SWEP.UseHands     = true
SWEP.ViewModelFOV = 54

function SWEP:Initialize()
	self:SetHoldType("pistol")
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.5)
	if CLIENT then return end
	local ply = self:GetOwner()
	if IsValid(ply) and SCPR.Config.IsAdmin(ply) then SCPR.OpenEditor(ply) end
end

function SWEP:SecondaryAttack() end
function SWEP:Reload() end

