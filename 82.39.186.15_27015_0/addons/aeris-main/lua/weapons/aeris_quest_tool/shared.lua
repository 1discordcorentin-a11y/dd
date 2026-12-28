-- oink.industries
-- lua source: addons/aeris-main/lua/weapons/aeris_quest_tool/shared.lua
local CFG = Aeris.Quests.Config

SWEP.PrintName = "Matériel de quête"
SWEP.Author = "Aeris"
SWEP.Instructions = "Prêté le temps de la quête"
SWEP.Category = "Aeris - Quêtes"

SWEP.Spawnable = false
SWEP.AdminSpawnable = false

SWEP.UseHands = false
SWEP.ViewModel = "models/weapons/c_grenade.mdl"
SWEP.WorldModel = "models/weapons/w_crowbar.mdl"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

local SWING_SOUND = "Weapon_Crowbar.Single"
local SWING_VOLUME = 55
local SECONDARY_DELAY = 1.1

function SWEP:SetupDataTables()
	self:NetworkVar("String", 0, "Kind")
	self:NetworkVar("Float", 0, "Level")
	self:NetworkVar("Float", 1, "SwingAt")
end

function SWEP:Initialize()
	local tQuest = CFG.List[self:GetKind()]
	self:SetHoldType(tQuest and tQuest.hold or "normal")
	self:DrawShadow(false)
end

function SWEP:Deploy()
	return true
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + CFG.StrikeDelay)
	self:SetSwingAt(CurTime())
	self:EmitSound(SWING_SOUND, SWING_VOLUME)

	local pOwner = self:GetOwner()
	pOwner:SetAnimation(PLAYER_ATTACK1)
	if SERVER then Aeris.Quests:UseTool(pOwner, self) end
end

function SWEP:SecondaryAttack()
	self:SetNextSecondaryFire(CurTime() + SECONDARY_DELAY)
	if SERVER then Aeris.Quests:UseToolSecondary(self:GetOwner()) end
end

function SWEP:Reload()
end

