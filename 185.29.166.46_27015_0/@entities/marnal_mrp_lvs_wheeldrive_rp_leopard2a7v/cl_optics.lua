-- oink.industries
-- lua source: @entities/marnal_mrp_lvs_wheeldrive_rp_leopard2a7v/cl_optics.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
include("marnal_common/cl_tank_optics.lua")

ENT.OpticsFov = 20
ENT.OpticsEnable = true
ENT.OpticsZoomOnly = true
ENT.OpticsFirstPerson = true
ENT.OpticsThirdPerson = false
ENT.OpticsPodIndex = {
[2] = true,
}

ENT.OpticsCrosshairMaterial = Material( "lvs/circle_filled.png" )
ENT.OpticsCrosshairColor = Color(0,0,0,150)
ENT.OpticsCrosshairSize = 4

local circle = Material( "lvs/circle_hollow.png" )
local tri1 = Material( "marnal_mrp/vehicles/lvs/bradley_cross.png" )
local tri2 = Material( "marnal_mrp/vehicles/lvs/bradley_cross.png" )
local axis = Material( "marnal_mrp/vehicles/lvs/bradley_cross.png" )
local scope = Material( "lvs/scope_viewblocked.png" )
local aim = Material( "marnal_mrp/vehicles/lvs/bebrams_cross.png" )

function ENT:PaintOpticsCrosshair( Pos2D )

local Width = ScrW()
local Height = ScrH()

local ScopeSize = Height

surface.SetMaterial( MarnalPackChemins.Material(aim) )
surface.SetDrawColor( 0, 0, 0, 255 )
surface.DrawTexturedRect( Pos2D.x - ScopeSize * 0.25, Pos2D.y - ScopeSize * 0.125, ScopeSize/2, ScopeSize/4 )
end

function ENT:PaintOptics( Pos2D, Col, PodIndex, Type )

local size = self.OpticsCrosshairSize

surface.SetMaterial( MarnalPackChemins.Material(self.OpticsCrosshairMaterial) )
surface.SetDrawColor( self.OpticsCrosshairColor )
surface.DrawTexturedRect( Pos2D.x - size * 0.5, Pos2D.y - size * 0.5, size, size )

local H05 = ScrH() * 0.5

local ScrW = ScrW()
local ScrH = ScrH()

local diameter = ScrH + 64
local radius = diameter * 0.5

surface.SetMaterial( MarnalPackChemins.Material(scope) )
surface.SetDrawColor( 0, 0, 0, 255 )
surface.DrawTexturedRect( Pos2D.x - radius, Pos2D.y - radius, diameter, diameter )


surface.DrawRect( 0, 0, Pos2D.x - radius, ScrH )
surface.DrawRect( Pos2D.x + radius, 0, Pos2D.x - radius, ScrH )
end


