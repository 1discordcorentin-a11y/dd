-- oink.industries
-- lua source: @militaryrp/entities/weapons/mrp_hands/shared.lua
SWEP.PrintName = "Mains"
SWEP.Author = "Paradox MilitaryRP"
SWEP.Category = "Paradox MilitaryRP"
SWEP.Instructions = "Mains vides (maintenir R : postures militaires)"
SWEP.Spawnable = false
SWEP.AdminOnly = false

SWEP.ViewModel = ""
SWEP.WorldModel = ""
SWEP.UseHands = false
SWEP.DrawAmmo = false
SWEP.DrawCrosshair = false

SWEP.Slot = 3
SWEP.SlotPos = 0
SWEP.Weight = 1
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

local function notifyClient(self, method)
if SERVER then
if game.SinglePlayer() then
self:CallOnClient(method)
end

return
end

if self:GetOwner() ~= LocalPlayer() then return end

if not game.SinglePlayer() and not IsFirstTimePredicted() then return end

self[method](self)
end

if CLIENT then
function SWEP:OnGestureDeploy()
if self:GetOwner() ~= LocalPlayer() then return end

local gestures = ParadoxMRP and ParadoxMRP.Gestures

if gestures and gestures.OnHandsDeploy then
gestures.OnHandsDeploy()
end
end

function SWEP:OnGestureHolster()
if self:GetOwner() ~= LocalPlayer() then return end

local gestures = ParadoxMRP and ParadoxMRP.Gestures

if gestures and gestures.OnHandsHolster then
gestures.OnHandsHolster()
end
end

function SWEP:OnGestureReload()
if self:GetOwner() ~= LocalPlayer() then return end

local gestures = ParadoxMRP and ParadoxMRP.Gestures

if gestures and gestures.OpenWheel then
gestures.OpenWheel()
end
end
end

function SWEP:Initialize()
self:SetHoldType("normal")
end

function SWEP:Deploy()
self:SetHoldType("normal")
notifyClient(self, "OnGestureDeploy")

return true
end

function SWEP:Holster()
if SERVER then
local gestures = ParadoxMRP and ParadoxMRP.Gestures

if gestures and gestures.Clear then
local owner = self:GetOwner()

if IsValid(owner) then
gestures.Clear(owner)
end
end
end

notifyClient(self, "OnGestureHolster")

return true
end

function SWEP:PrimaryAttack()
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
if SERVER then
if not game.SinglePlayer() then return end

local owner = self:GetOwner()
local now = CurTime()

if (IsValid(owner) and owner:KeyPressed(IN_RELOAD)) or now >= (self._nextSpReload or 0) then
self._nextSpReload = now + 0.1
self:CallOnClient("OnGestureReload")
end

return
end

notifyClient(self, "OnGestureReload")
end

function SWEP:ShouldDropOnDie()
return false
end

