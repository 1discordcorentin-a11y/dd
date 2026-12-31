-- oink.industries
-- lua source: addons/lp_roleplay/lua/weapons/lp_mains/shared.lua
--[[-------------------------------------------------------------------------
    Liberty Paris : mains vides (rien en main, pas d'action)
---------------------------------------------------------------------------]]
AddCSLuaFile()

SWEP.PrintName = "Mains"
SWEP.Author = "Liberty Paris"
SWEP.Instructions = "Rien en main."
SWEP.Category = "Liberty Paris"
SWEP.Spawnable = false
SWEP.AdminOnly = true

SWEP.Slot = 0
SWEP.SlotPos = 1
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.ViewModel = ""
SWEP.WorldModel = ""
SWEP.UseHands = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ""
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

function SWEP:Initialize()
    self:SetHoldType("normal")
end

function SWEP:Deploy()
    if SERVER and IsValid(self:GetOwner()) then self:GetOwner():DrawWorldModel(false) end
    return true
end

function SWEP:PrimaryAttack() end
function SWEP:SecondaryAttack() end
function SWEP:ShouldDrawViewModel() return false end

