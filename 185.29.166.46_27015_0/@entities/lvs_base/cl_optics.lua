-- oink.industries
-- lua source: @entities/lvs_base/cl_optics.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")

ENT.OpticsFov = 30
ENT.OpticsEnable = false
ENT.OpticsZoomOnly = true
ENT.OpticsFirstPerson = true
ENT.OpticsThirdPerson = true
ENT.OpticsPodIndex = {
[1] = true,
}

ENT.OpticsCrosshairMaterial = Material( "vgui/circle" )
ENT.OpticsCrosshairColor = Color(0,0,0,255)
ENT.OpticsCrosshairSize = 5


local CrosshairDefault = Color( 255, 255, 255, 255 )
local CrosshairShadow = Color( 0, 0, 0, 0 )
local CrosshairAA = Color( 0, 0, 0, 0 )

local function GetCrosshairShadow( Alpha )
CrosshairShadow.a = math.min( 80 * Alpha, 255 )

return CrosshairShadow
end

function ENT:PaintOpticsCrosshair( Pos2D )
if not Pos2D.visible then return end

local size = self.OpticsCrosshairSize

surface.SetMaterial( MarnalPackChemins.Material(self.OpticsCrosshairMaterial) )
surface.SetDrawColor( self.OpticsCrosshairColor )
surface.DrawTexturedRect( Pos2D.x - size * 0.5, Pos2D.y - size * 0.5, size, size )
end

function ENT:CalcOpticsCrosshairDot( Pos2D )
self:PaintOpticsCrosshair( Pos2D )
end

function ENT:GetOpticsEnabled()
local EntTable = self:GetTable()

if not EntTable.OpticsEnable then return false end

local ply = LocalPlayer()

if not IsValid( ply ) then return false end

local pod = ply:GetVehicle()
local PodIndex = pod:lvsGetPodIndex()
if pod == self:GetDriverSeat() then
PodIndex = 1
end

if EntTable.OpticsPodIndex[ PodIndex ] then
if pod:GetThirdPersonMode() then
return EntTable.OpticsThirdPerson
else
return EntTable.OpticsFirstPerson
end
end

return false
end

function ENT:UseOptics()
if self.OpticsZoomOnly and self:GetZoom() ~= 1 then return false end

return self:GetOpticsEnabled()
end

function ENT:PaintCrosshairCenter( Pos2D, Col )
if self:UseOptics() then
if self.OpticsScreenCentered then
self:CalcOpticsCrosshairDot( Pos2D )

local ScreenCenter2D = {
x = ScrW() * 0.5,
y = ScrH() * 0.5,
visible = true,
}

self:PaintOptics( ScreenCenter2D, Col, LocalPlayer():GetVehicle():GetNWInt( "pPodIndex", -1 ), 1 )
else
self:PaintOptics( Pos2D, Col, LocalPlayer():GetVehicle():GetNWInt( "pPodIndex", -1 ), 1 )
end

return
end

if not Col then
Col = CrosshairDefault
end

local Alpha = Col.a / 255
local Shadow = GetCrosshairShadow( Alpha )

surface.DrawCircle( Pos2D.x, Pos2D.y, 4, Shadow )
surface.DrawCircle( Pos2D.x, Pos2D.y, 5, Col )
surface.DrawCircle( Pos2D.x, Pos2D.y, 6, Shadow )
end

function ENT:PaintCrosshairOuter( Pos2D, Col )
if self:UseOptics() then
if self.OpticsScreenCentered then
self:CalcOpticsCrosshairDot( Pos2D )

local ScreenCenter2D = {
x = ScrW() * 0.5,
y = ScrH() * 0.5,
visible = true,
}

self:PaintOptics( ScreenCenter2D, Col, LocalPlayer():GetVehicle():GetNWInt( "pPodIndex", -1 ), 2 )
else
self:PaintOptics( Pos2D, Col, LocalPlayer():GetVehicle():GetNWInt( "pPodIndex", -1 ), 2 )
end

return
end

if not Col then
Col = CrosshairDefault
end

local Alpha = Col.a / 255
local Shadow = GetCrosshairShadow( Alpha )

surface.DrawCircle( Pos2D.x,Pos2D.y, 17, Shadow )
surface.DrawCircle( Pos2D.x, Pos2D.y, 18, Col )

if LVS.AntiAliasingEnabled then
CrosshairAA.r = math.min( Col.r, 255 )
CrosshairAA.g = math.min( Col.g, 255 )
CrosshairAA.b = math.min( Col.b, 255 )
CrosshairAA.a = math.min( 150 * Alpha, 255 )

surface.DrawCircle( Pos2D.x, Pos2D.y, 19, CrosshairAA )
surface.DrawCircle( Pos2D.x, Pos2D.y, 20, Shadow )
else
surface.DrawCircle( Pos2D.x, Pos2D.y, 19, Shadow )
end
end

function ENT:PaintCrosshairSquare( Pos2D, Col )
if self:UseOptics() then
if self.OpticsScreenCentered then
self:CalcOpticsCrosshairDot( Pos2D )

local ScreenCenter2D = {
x = ScrW() * 0.5,
y = ScrH() * 0.5,
visible = true,
}

self:PaintOptics( ScreenCenter2D, Col, LocalPlayer():GetVehicle():GetNWInt( "pPodIndex", -1 ), 3 )
else
self:PaintOptics( Pos2D, Col, LocalPlayer():GetVehicle():GetNWInt( "pPodIndex", -1 ), 3 )
end

return
end

if not Col then
Col = CrosshairDefault
end

local X = Pos2D.x + 1
local Y = Pos2D.y + 1

local Size = 20

surface.SetDrawColor( 0, 0, 0, 80 )
surface.DrawLine( X - Size, Y + Size, X - Size * 0.5, Y + Size )
surface.DrawLine( X + Size, Y + Size, X + Size * 0.5, Y + Size )
surface.DrawLine( X - Size, Y + Size, X - Size, Y + Size * 0.5 )
surface.DrawLine( X - Size, Y - Size, X - Size, Y - Size * 0.5 )
surface.DrawLine( X + Size, Y + Size, X + Size, Y + Size * 0.5 )
surface.DrawLine( X + Size, Y - Size, X + Size, Y - Size * 0.5 )
surface.DrawLine( X - Size, Y - Size, X - Size * 0.5, Y - Size )
surface.DrawLine( X + Size, Y - Size, X + Size * 0.5, Y - Size )

if Col then
surface.SetDrawColor( Col.r, Col.g, Col.b, Col.a )
else
surface.SetDrawColor( 255, 255, 255, 255 )
end

X = Pos2D.x
Y = Pos2D.y

surface.DrawLine( X - Size, Y + Size, X - Size * 0.5, Y + Size )
surface.DrawLine( X + Size, Y + Size, X + Size * 0.5, Y + Size )
surface.DrawLine( X - Size, Y + Size, X - Size, Y + Size * 0.5 )
surface.DrawLine( X - Size, Y - Size, X - Size, Y - Size * 0.5 )
surface.DrawLine( X + Size, Y + Size, X + Size, Y + Size * 0.5 )
surface.DrawLine( X + Size, Y - Size, X + Size, Y - Size * 0.5 )
surface.DrawLine( X - Size, Y - Size, X - Size * 0.5, Y - Size )
surface.DrawLine( X + Size, Y - Size, X + Size * 0.5, Y - Size )
end


local RotatedTextMatrix = Matrix()
local RotatedTextVector = Vector( 0, 0, 0 )
local RotatedTextAngle = Angle( 0, 0, 0 )

function ENT:DrawRotatedText( text, x, y, font, color, ang)
render.PushFilterMag( TEXFILTER.ANISOTROPIC )
render.PushFilterMin( TEXFILTER.ANISOTROPIC )

local m = RotatedTextMatrix
m:Identity()
RotatedTextVector:SetUnpacked( x, y, 0 )
m:Translate( RotatedTextVector )
RotatedTextAngle:SetUnpacked( 0, ang, 0 )
m:Rotate( RotatedTextAngle )

surface.SetFont( font )
local w, h = surface.GetTextSize( text )

RotatedTextVector:SetUnpacked( -(w / 2), -(h / 2), -0 )
m:Translate( RotatedTextVector )

cam.PushModelMatrix( m )
draw.DrawText( text, font, 0, 0, color )
cam.PopModelMatrix()

render.PopFilterMag()
render.PopFilterMin()
end

function ENT:PaintOptics( Pos2D, Col, PodIndex, Type )
end

