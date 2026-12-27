-- oink.industries
-- lua source: @militaryrp/entities/weapons/mrp_spawn_tool/shared.lua
AddCSLuaFile()

SWEP.PrintName = "OUTIL SPAWNS"
SWEP.Author = "Paradox MilitaryRP"
SWEP.Instructions = "Clic G : Placer · Clic D : Configurer · R : Supprimer visé · Shift+Molette / +/- : ±15°"
SWEP.Category = "Paradox MilitaryRP"
SWEP.Spawnable = true
SWEP.AdminOnly = true

SWEP.ViewModel = "models/weapons/c_toolgun.mdl"
SWEP.WorldModel = "models/weapons/w_toolgun.mdl"
SWEP.UseHands = true
SWEP.ViewModelFOV = 54
SWEP.HoldType = "revolver"

SWEP.Slot = 5
SWEP.SlotPos = 12
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
self:SetHoldType(self.HoldType)
end

function SWEP:GetAimTrace(maxDist)
local owner = self:GetOwner()
if not IsValid(owner) then return nil end

local spawns = ParadoxMRP and ParadoxMRP.Spawns
local dist = maxDist or (spawns and spawns.MAX_PLACE_DIST) or 900
local startPos = owner:EyePos()
local endPos = startPos + owner:EyeAngles():Forward() * dist

return util.TraceLine({
start = startPos,
endpos = endPos,
filter = owner,
})
end

