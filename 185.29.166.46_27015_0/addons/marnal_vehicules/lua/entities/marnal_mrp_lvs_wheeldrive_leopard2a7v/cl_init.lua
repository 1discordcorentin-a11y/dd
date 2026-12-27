-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_mrp_lvs_wheeldrive_leopard2a7v/cl_init.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
include("shared.lua")
include("sh_tracks.lua")
include("sh_turret.lua")
include("cl_optics.lua")
include("cl_tankview.lua")

function ENT:OnSpawn()
	self:CreateBonePoseParameter( "suspension_left_1", 44, nil, nil, Vector(0,10,0), Vector(0,-22,0) )
	self:CreateBonePoseParameter( "suspension_left_2", 45, nil, nil, Vector(0,10,0), Vector(0,-22,0) )
	self:CreateBonePoseParameter( "suspension_left_3", 46, nil, nil, Vector(0,10,0), Vector(0,-22,0) )
	self:CreateBonePoseParameter( "suspension_left_4", 47, nil, nil, Vector(0,10,0), Vector(0,-22,0) )
	self:CreateBonePoseParameter( "suspension_left_5", 48, nil, nil, Vector(0,10,0), Vector(0,-22,0) )
	self:CreateBonePoseParameter( "suspension_left_6", 49, nil, nil, Vector(0,10,0), Vector(0,-22,0) )
	self:CreateBonePoseParameter( "suspension_left_7", 50, nil, nil, Vector(0,10,0), Vector(0,-22,0) )

	self:CreateBonePoseParameter( "suspension_right_1", 51, nil, nil, Vector(0,10,0), Vector(0,-22,0) )
	self:CreateBonePoseParameter( "suspension_right_2", 52, nil, nil, Vector(0,10,0), Vector(0,-22,0) )
	self:CreateBonePoseParameter( "suspension_right_3", 53, nil, nil, Vector(0,10,0), Vector(0,-22,0) )
	self:CreateBonePoseParameter( "suspension_right_4", 54, nil, nil, Vector(0,10,0), Vector(0,-22,0) )
	self:CreateBonePoseParameter( "suspension_right_5", 55, nil, nil, Vector(0,10,0), Vector(0,-22,0) )
	self:CreateBonePoseParameter( "suspension_right_6", 56, nil, nil, Vector(0,10,0), Vector(0,-22,0) )
	self:CreateBonePoseParameter( "suspension_right_7", 57, nil, nil, Vector(0,10,0), Vector(0,-22,0) )
end

local switch = Material("lvs/weapons/change_ammo.png")
local AP = Material("lvs/weapons/bullet_ap.png")
local HE = Material("lvs/weapons/tank_cannon.png")
function ENT:DrawWeaponIcon( PodID, ID, x, y, width, height, IsSelected, IconColor )
	local Icon = self:GetUseHighExplosive() and HE or AP

	surface.SetMaterial( MarnalPackChemins.Material(Icon) )
	surface.DrawTexturedRect( x, y, width, height )

	local ply = LocalPlayer()

	if not IsValid( ply ) or not IsSelected then return end

	surface.SetMaterial( MarnalPackChemins.Material(switch) )
	surface.DrawTexturedRect( x + width + 5, y + 7, 24, 24 )

	local buttonCode = ply:lvsGetControls()[ "CAR_SWAP_AMMO" ]

	if not buttonCode then return end

	local KeyName = input.GetKeyName( buttonCode )

	if not KeyName then return end

	draw.DrawText( KeyName, "DermaDefault", x + width + 17, y + height * 0.5 + 7, Color(0,0,0,IconColor.a), TEXT_ALIGN_CENTER )
end

function ENT:OnEngineActiveChanged( Active )
	if Active then
		self:EmitSound( "lvs/vehicles/type10/type10_engine_start_exterior.wav", 75, 100,  LVS.EngineVolume )
	else
		self:EmitSound( "lvs/vehicles/type10/type10_engine_stop_exterior.wav", 75, 100,  LVS.EngineVolume )
	end
end

-- Shared accurate ground contact for all three tanks.
ENT.CalcTracks = include("marnal_mrp/tank_balance/cl_track_contact.lua")

