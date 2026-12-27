-- oink.industries
-- lua source: gamemodes/jailbreak/entities/weapons/weapon_jb_cuffed.lua
-- Given to a cuffed player: hands tied, nothing to do. Removed when uncuffed.
AddCSLuaFile()

SWEP.PrintName = "Menotté"
SWEP.Category = "Jailbreak"
SWEP.Spawnable = false
SWEP.Slot = 0
SWEP.SlotPos = 1
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize() self:SetHoldType("passive") end
function SWEP:PrimaryAttack() end
function SWEP:SecondaryAttack() end
function SWEP:Reload() end
function SWEP:PreDrawViewModel() return true end -- nothing in first person
function SWEP:OnDrop() self:Remove() end

