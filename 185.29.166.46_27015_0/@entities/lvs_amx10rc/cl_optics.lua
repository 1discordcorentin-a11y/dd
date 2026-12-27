-- oink.industries
-- lua source: @entities/lvs_amx10rc/cl_optics.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")

ENT.OpticsFov = 15
ENT.OpticsEnable = true
ENT.OpticsZoomOnly = true
ENT.OpticsFirstPerson = true
ENT.OpticsThirdPerson = false
ENT.OpticsPodIndex = {
[1] = true,
}

local sight = Material( "sights/amx10rccrosshair2.png" )
local scope = Material( "sights/tankscope.png" )
local SIGHT_BLACK, SIGHT_RED, SIGHT_WHITE = Color(0,0,0,255), Color(255,0,0,255), Color(255,255,255,255)

function ENT:PaintOptics( Pos2D, Col, PodIndex, Type )
local SIGHT_COLOR = SIGHT_BLACK

local pos_x = 50
local pos_y = 20

if self:GetNWBool("FLIR", true) then
SIGHT_COLOR = SIGHT_RED
end


if self:GetSelectedWeapon() == 2 then
self:DrawRotatedText( "AA NF1 (paired)", Pos2D.x + pos_x, Pos2D.y + pos_y, "LVS_FONT_PANEL", SIGHT_COLOR, 0)
elseif self:GetSelectedWeapon() == 3 then
if not self:GetUseHighExplosive() then
self:DrawRotatedText( "OE 105 F3", Pos2D.x + pos_x, Pos2D.y + pos_y, "LVS_FONT_PANEL", SIGHT_COLOR, 0)
else
self:DrawRotatedText( "OFL 105 F3", Pos2D.x + pos_x, Pos2D.y + pos_y, "LVS_FONT_PANEL", SIGHT_COLOR, 0)
end
elseif self:GetSelectedWeapon() == 4 then
self:DrawRotatedText( "AA NF1 (top)", Pos2D.x + pos_x, Pos2D.y + pos_y, "LVS_FONT_PANEL", SIGHT_COLOR, 0)
elseif self:GetSelectedWeapon() == 5 then
self:DrawRotatedText( "Smoke", Pos2D.x + pos_x, Pos2D.y + pos_y, "LVS_FONT_PANEL", SIGHT_COLOR, 0)
elseif self:GetSelectedWeapon() == 6 then
self:DrawRotatedText( "FLIR", Pos2D.x + pos_x, Pos2D.y + pos_y, "LVS_FONT_PANEL", SIGHT_COLOR, 0)
end

surface.SetMaterial( MarnalPackChemins.Material(sight) )
surface.SetDrawColor(SIGHT_WHITE )
surface.DrawTexturedRect( Pos2D.x - ScrW()/7 + 9, Pos2D.y - ScrH()/20 + 2 , ScrW()/3.6, ScrH()/2.5 )

local diameter = ScrH()
local radius = diameter * 0.5

surface.SetMaterial( MarnalPackChemins.Material(scope) )
surface.SetDrawColor( 0, 0, 0, 255 )
surface.DrawTexturedRect( Pos2D.x - ScrW()/2, Pos2D.y - radius, ScrW()*1.278, diameter*1.72 )
end
