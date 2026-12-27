-- oink.industries
-- lua source: @entities/lvs_base/cl_seatswitcher.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")

ENT.IconVehicleLocked = Material( "lvs/locked.png" )

local SwitcherBoxColor = Color( 0, 0, 0, 255 )
local SwitcherTextColor = Color( 255, 255, 255, 255 )

LVS:AddHudEditor( "SeatSwitcher", ScrW() - 360, 10,  350, 60, 350, 60, "SEAT SWITCHER",
function( self, vehicle, X, Y, W, H, ScrX, ScrY, ply )
if not vehicle.LVSHudPaintSeatSwitcher then return end

vehicle:LVSHudPaintSeatSwitcher( X, Y, W, 30, ScrX, ScrY, ply )
end
)

function ENT:LVSHudPaintSeatSwitcher( X, Y, w, h, ScrX, ScrY, ply )
local pSeats = table.Copy( self:GetPassengerSeats() )
local SeatCount = table.Count( pSeats )

if SeatCount <= 0 then return end

pSeats[0] = self:GetDriverSeat()

draw.NoTexture()

local HasAI = self:GetAI()
local HasAIGunners = self:GetAIGunners()

local MySeat = ply:GetVehicle():lvsGetPodIndex()

local Passengers = {}
for _, player in player.Iterator() do
if player:lvsGetVehicle() == self then
local Pod = player:GetVehicle()
Passengers[ Pod:lvsGetPodIndex() ] = player:GetName()
end
end

if HasAI then
Passengers[1] = "[AI] "..self.PrintName
end

if HasAIGunners then
for _, Pod in pairs( self:GetPassengerSeats() ) do
if IsValid( Pod:GetDriver() ) then continue end

local weapon = Pod:lvsGetWeapon()

if not IsValid( weapon ) then continue end

Passengers[ weapon:GetPodIndex() ] = "[AI] Gunner"
end
end

ply.SwitcherTime = ply.SwitcherTime or 0
ply._lvsoldPassengers = ply._lvsoldPassengers or {}

local Time = CurTime()
for k, v in pairs( Passengers ) do
if ply._lvsoldPassengers[k] ~= v then
ply._lvsoldPassengers[k] = v
ply.SwitcherTime = Time + 2
end
end
for k, v in pairs( ply._lvsoldPassengers ) do
if not Passengers[k] then
ply._lvsoldPassengers[k] = nil
ply.SwitcherTime = Time + 2
end
end
for _, v in pairs( LVS.pSwitchKeysInv ) do
if input.IsKeyDown(v) then
ply.SwitcherTime = Time + 2
end
end

local Hide = ply.SwitcherTime > Time

ply.smHider = ply.smHider and (ply.smHider + ((Hide and 1 or 0) - ply.smHider) * RealFrameTime() * 15) or 0

local Alpha1 = 135 + 110 * ply.smHider
local HiderOffset = 270 * ply.smHider
local xPos = w - 35
local yPos = Y - (SeatCount + 1) * 30 + h + 5

local SwapY = false
local SwapX = false

local xHider = HiderOffset


SwitcherTextColor.a = math.min( Alpha1, 255 )
SwitcherBoxColor.a = math.min( 100 + 50 * ply.smHider, 255 )

if X < (ScrX * 0.5 - w * 0.5) then
SwapX = true
xPos = 0
xHider = 0
end

if Y < (ScrY * 0.5 - h * 0.5) then
SwapY = true
yPos = Y - h
end

for _, Pod in pairs( pSeats ) do
if not IsValid( Pod ) then continue end

local I = Pod:lvsGetPodIndex()

if I <= 0 then continue end

if not Hide and I > 10 then continue end

if I == MySeat then
SwitcherBoxColor.r = LVS.ThemeColor.r
SwitcherBoxColor.g = LVS.ThemeColor.g
SwitcherBoxColor.b = LVS.ThemeColor.b
else
SwitcherBoxColor.r = 0
SwitcherBoxColor.g = 0
SwitcherBoxColor.b = 0
end

draw.RoundedBox(5, X + xPos - xHider, yPos + I * 30, 35 + HiderOffset, 25, SwitcherBoxColor )

if Hide then
if Passengers[I] then
draw.DrawText( Passengers[I], "LVS_FONT_SWITCHER", X + 40 + xPos - xHider, yPos + I * 30 + 2.5, SwitcherTextColor, TEXT_ALIGN_LEFT )
else
draw.DrawText( "-", "LVS_FONT_SWITCHER", X + 40 + xPos - xHider, yPos + I * 30 + 2.5, SwitcherTextColor, TEXT_ALIGN_LEFT )
end

draw.DrawText( "["..I.."]", "LVS_FONT_SWITCHER", X + 17 + xPos - xHider, yPos + I * 30 + 2.5, SwitcherTextColor, TEXT_ALIGN_CENTER )
else
if Passengers[I] then
draw.DrawText( "[^"..I.."]", "LVS_FONT_SWITCHER", X + 17 + xPos - xHider, yPos + I * 30 + 2.5, SwitcherTextColor, TEXT_ALIGN_CENTER )
else
draw.DrawText( "["..I.."]", "LVS_FONT_SWITCHER", X + 17 + xPos - xHider, yPos + I * 30 + 2.5, SwitcherTextColor, TEXT_ALIGN_CENTER )
end
end

if not self:GetlvsLockedStatus() then continue end

local xLocker = SwapX and 35 + HiderOffset or -25 - HiderOffset

if SwapY then
if I == 1 then
surface.SetDrawColor( 255, 255, 255, 255 )
surface.SetMaterial( MarnalPackChemins.Material(self.IconVehicleLocked)  )
surface.DrawTexturedRect( X + xPos + xLocker, yPos + I * 30, 25, 25 )
end
else
if I == SeatCount then
surface.SetDrawColor( 255, 255, 255, 255 )
surface.SetMaterial( MarnalPackChemins.Material(self.IconVehicleLocked)  )
surface.DrawTexturedRect( X + xPos + xLocker, yPos + I * 30, 25, 25 )
end
end
end
end

