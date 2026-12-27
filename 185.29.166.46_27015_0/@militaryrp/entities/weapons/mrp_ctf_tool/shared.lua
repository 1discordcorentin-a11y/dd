-- oink.industries
-- lua source: @militaryrp/entities/weapons/mrp_ctf_tool/shared.lua
SWEP.PrintName = "OUTIL CTF"
SWEP.Author = "Paradox MilitaryRP"
SWEP.Category = "Paradox MilitaryRP (Admin)"
SWEP.Instructions = "Clic G : Placer / Éditer · Clic D : Sphère/Boîte ou Annuler · Molette/+/- : Rayon · R : Menu"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.Slot = 5
SWEP.SlotPos = 10
SWEP.DrawWeaponInfoBox = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.ViewModel = "models/weapons/c_toolgun.mdl"
SWEP.WorldModel = "models/weapons/w_toolgun.mdl"
SWEP.UseHands = true

SWEP.AimLength = 4096

SWEP.STAGE_IDLE = 0
SWEP.STAGE_BOX_CORNER1 = 1
SWEP.STAGE_BOX_CORNER2 = 2
SWEP.STAGE_FLAG_PLACE = 3

function SWEP:Initialize()
self:SetHoldType("pistol")
end

function SWEP:GetAimTrace(maxDist)
local owner = self:GetOwner()
if not IsValid(owner) then return nil end

local startPos = owner:EyePos()

return util.TraceLine({
start = startPos,
endpos = startPos + owner:EyeAngles():Forward() * (maxDist or self.AimLength),
filter = owner,
})
end

