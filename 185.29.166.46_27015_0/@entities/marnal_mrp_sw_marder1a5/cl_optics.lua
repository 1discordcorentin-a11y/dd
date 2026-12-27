-- oink.industries
-- lua source: @entities/marnal_mrp_sw_marder1a5/cl_optics.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
local trtab = {}
ENT.OpticsFov = 20
ENT.OpticsEnable = true
ENT.OpticsZoomOnly = true
ENT.OpticsFirstPerson = true
ENT.OpticsThirdPerson = false
ENT.OpticsPodIndex = {
[2] = true,
}

local OldTargetOffset = 0
local RotationOffset = 0

function ENT:PaintOptics( Pos2D, Col, PodIndex, Type )
local ID = self:LookupAttachment( "muzzle" )
local Attachment = self:GetAttachment( ID )
if not Attachment then return end

local zoom_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_sight_rws" )
local X = ScrW() * 0.5
local Y = ScrH() * 0.5
local broken_mat = MarnalWS.Material( "marnal/vehicules/new/dbbc1101/m_brokensight_overlay" )
if self:GetTurretDestroyed() then
surface.SetDrawColor( 55, 55, 55, 255 )
surface.SetMaterial( MarnalPackChemins.Material(broken_mat) )
surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )
end
surface.SetDrawColor( 255, 255, 255, 255 )
surface.SetMaterial( MarnalPackChemins.Material(zoom_mat) )
surface.DrawTexturedRectRotated( X, Y, ScrW(), ScrH()*1.75, 0 )

trtab.start = Attachment.Pos
trtab.endpos = (Attachment.Pos + Attachment.Ang:Forward() * 900000)
trtab.filter = self
local tr = util.TraceLine(trtab)
local range = (math.ceil(100*(tr.StartPos:Distance(tr.HitPos)*0.024))/100)
if tr.HitSky then
range = "-"
else
range = range.."m"
end
surface.SetTextColor( 255, 0, 0, 255 )
surface.SetTextPos( (ScrW()*0.340), (ScrH()/1.68) )
surface.SetFont("sw_digital")
surface.DrawText( "DISTANCE: "..range )
end

