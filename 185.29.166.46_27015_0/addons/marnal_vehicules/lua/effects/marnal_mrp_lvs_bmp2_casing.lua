-- oink.industries
-- lua source: addons/marnal_vehicules/lua/effects/marnal_mrp_lvs_bmp2_casing.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
local MODEL = "models/props_debris/shellcasing_08.mdl"
local SCALE = Matrix()
SCALE:Scale( Vector( 0.2, 0.2, 0.2 ) )
local GRAVITY = Vector( 0, 0, -600 )
local MAX_ACTIVE = 48

local Active = {}

local NextSound = 0

local function Clink( pos, speed )
	local T = RealTime()

	if T < NextSound then return end

	NextSound = T + 0.06

	sound.Play( "lvs_bmp2/weapons/casing"..math.random( 1, 4 )..".wav", pos, 62, math.random( 92, 110 ), math.Clamp( speed / 300, 0.15, 0.6 ) )
end

function EFFECT:Init( data )
	local T = CurTime()

	for i = #Active, 1, -1 do
		local e = Active[ i ]

		if not IsValid( e ) or e.DieTime < T then table.remove( Active, i ) end
	end

	while #Active >= MAX_ACTIVE do
		local Old = table.remove( Active, 1 )

		Old.DieTime = math.min( Old.DieTime, T + 0.25 )
		Old.FadeLen = 0.25
	end

	local Veh = data:GetEntity()

	self.Filter = function( e )
		if not IsValid( Veh ) then return true end

		return e ~= Veh and not (e.GetBase and e:GetBase() == Veh)
	end

	self.Pos = data:GetOrigin()
	self.Vel = data:GetStart()
	self.Ang = data:GetAngles()
	self.AngVel = Angle( math.Rand( -700, 700 ), math.Rand( -200, 200 ), math.Rand( 600, 1400 ) * (math.random() < 0.5 and -1 or 1) )
	self.DieTime = T + math.Rand( 6, 8 )

	Active[ #Active + 1 ] = self
	self.Bounces = 0

	self:SetModel( MarnalPackChemins.Model(MODEL) )
	self:EnableMatrix( "RenderMultiply", SCALE )
	self:SetPos( self.Pos )
	self:SetAngles( self.Ang )
	self:SetRenderBounds( Vector( -6, -6, -6 ), Vector( 6, 6, 6 ) )
end

function EFFECT:Think()
	if self.Dead then return false end

	if CurTime() > self.DieTime then return false end

	if self.Rest then return true end

	local dt = math.min( FrameTime(), 0.05 )

	if dt <= 0 then return true end

	self.Vel = self.Vel + GRAVITY * dt

	local NewPos = self.Pos + self.Vel * dt

	local tr = util.TraceLine( {
		start = self.Pos,
		endpos = NewPos,
		mask = MASK_SOLID,
		filter = self.Filter,
	} )

	if tr.Hit and not tr.StartSolid then
		local n = tr.HitNormal
		local speed = self.Vel:Length()

		self.Vel = (self.Vel - n * 1.55 * self.Vel:Dot( n )) * 0.42
		self.AngVel = self.AngVel * 0.55
		self.Pos = tr.HitPos + n * 0.6
		self.Bounces = self.Bounces + 1

		if speed > 40 then
			Clink( tr.HitPos, speed )
		end

		if tr.HitWorld and n.z > 0.7 and (self.Vel:Length() < 25 or self.Bounces > 6) then
			self.Rest = true
			self.Ang = Angle( 0, self.Ang.y, 0 )
		end
	else
		self.Pos = NewPos
	end

	self.Ang = self.Ang + self.AngVel * dt

	return true
end

function EFFECT:Render()
	if self.Dead then return end

	local Left = self.DieTime - CurTime()

	self:SetPos( self.Pos )
	self:SetAngles( self.Ang )
	self:SetupBones()

	if Left < 1.5 then
		render.SetBlend( math.Clamp( Left / math.min( 1.5, self.FadeLen or 1.5 ), 0, 1 ) )
		self:DrawModel()
		render.SetBlend( 1 )
	else
		self:DrawModel()
	end
end

