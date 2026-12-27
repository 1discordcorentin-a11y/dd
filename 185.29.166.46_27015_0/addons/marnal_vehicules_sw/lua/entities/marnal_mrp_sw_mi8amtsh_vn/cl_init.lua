-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_mi8amtsh_vn/cl_init.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
include("shared.lua")

function ENT:OnSpawn()
	self:CreateBonePoseParameter( "door_c", 9, Angle(0,0,0), Angle(0,0,70), Vector(0,0,0), Vector(0,0,0) )
	self:CreateBonePoseParameter( "door_r", 10, Angle(0,0,0), Angle(0,0,0), Vector(0,0,0), Vector(0,-40,-1) )
	self:CreateBonePoseParameter( "door_l", 11, Angle(0,0,0), Angle(0,0,0), Vector(0,0,0), Vector(0,-28,-1) )
end

function ENT:CalcViewOverride( ply, pos, angles, fov, pod )
	if self:GetDriver() == ply and not pod:GetThirdPersonMode() then
		local newpos = pos + LerpVector(self._lvsSmoothFreeLook, Vector(0, 0, 0), self:GetRight() * self.ViewOffset.y + self:GetUp() * self.ViewOffset.z)

		return newpos, angles, fov
	else
		return pos, angles, fov
	end
end

LVS:AddHudEditor( "Fuel", ScrW() - 680, ScrH() - 85,  220, 75, 220, 75, "Fuel", 
	function( self, vehicle, X, Y, W, H, ScrX, ScrY, ply )
		if not vehicle.LVSHudPaintFuelText then return end

		vehicle:LVSHudPaintFuelText( X, Y, W, H, ScrX, ScrY, ply )
	end
)
function ENT:LVSHudPaintFuelText( X, Y, W, H, ScrX, ScrY, ply )
	local Fuel = self:GetFuelTank():GetFuel()
	local Col = Fuel <= 1 and color_white or Color(0,0,0,255)
	local hX = X + W - H * 0.5
	local hY = Y + H * 0.25 + H * 0.25

	surface.SetMaterial( MarnalPackChemins.Material(MarnalWS.Material( "marnal_mrp/vehicles/icons/fuel.png" )) )
	surface.SetDrawColor( 0, 0, 0, 200 )
	surface.DrawTexturedRectRotated( hX + 4, hY + 1, H * 0.4, H * 0.4, 0 )
	surface.SetDrawColor( color_white )
	surface.DrawTexturedRectRotated( hX + 2, hY - 1, H * 0.4, H * 0.4, 0 )

	self:LVSDrawCircle( hX, hY, H * 0.35, Fuel )
	draw.DrawText( math.Round(self:GetFuelTank():GetFuel() * 100,1).."%", "LVS_FONT_HUD_LARGE", X + 57, Y + 20, color_white, TEXT_ALIGN_LEFT )
end

function ENT:LVSHudPaint( X, Y, ply )
	if not self:LVSPreHudPaint( X, Y, ply ) then return end

	if ply ~= self:GetDriver() then return end

	local HitPlane = self:GetEyeTrace( true ).HitPos:ToScreen()
	local HitPilot = self:GetEyeTrace().HitPos:ToScreen()

	local pod = ply:GetVehicle()

	if self.Hud then
		if not pod:GetThirdPersonMode() then
			self:PaintHeliFlightInfo( X, Y, ply, HitPilot )
		end
	end

	if self.HudThirdPerson then
		if pod:GetThirdPersonMode() then
			self:PaintHeliFlightInfo( X, Y, ply, HitPilot )
		end
	end

	self:PaintCrosshairCenter( HitPlane )
	self:PaintCrosshairOuter( HitPilot )

	if ply:lvsMouseAim() and not ply:lvsKeyDown( "FREELOOK" ) then
		self:LVSHudPaintMouseAim( HitPlane, HitPilot )
	end

	self:LVSPaintHitMarker( HitPilot )
end

function ENT:DamageFX()
	self.nextDFX = self.nextDFX or 0

	if self.nextDFX < CurTime() then
		self.nextDFX = CurTime() + 0.05

		local HP = self:GetHP()
		local MaxHP = self:GetMaxHP()

		if HP > MaxHP * 0.25 then return end

		local effectdata = EffectData()
			effectdata:SetOrigin( self:LocalToWorld( Vector(-5,-42,133) ) )
			effectdata:SetNormal( self:GetUp() )
			effectdata:SetMagnitude( math.Rand(0.5,1.5) )
			effectdata:SetEntity( self )
		util.Effect( "lvs_exhaust_fire", effectdata )
		
		local effectdata = EffectData()
			effectdata:SetOrigin( self:LocalToWorld( Vector(-5,42,133) ) )
			effectdata:SetNormal( self:GetUp() )
			effectdata:SetMagnitude( math.Rand(0.5,1.5) )
			effectdata:SetEntity( self )
		util.Effect( "lvs_exhaust_fire", effectdata )
	end
end

function ENT:RemoveWeapon( PodID )
	if not PodID or PodID <= 1 then
		PodID = 1
	end
	
	if not self.WEAPONS[ PodID ] then
		self.WEAPONS[ PodID ] = {}
	end

	self.WEAPONS[ PodID ] = {}
end

function ENT:OnFrame()
	local loadout = self:GetNWInt("Loadout")
	if loadout >= 1 then
		if not (self.OldLoadout == loadout) then
			self:SetNWInt("Loadout",loadout)
			self:RemoveWeapon(1)
			self:RemoveWeapon(2)
			self:InitWeapons()
		end
	end
	self.OldLoadout = loadout
	local FT = RealFrameTime()

	self:AnimRotor(FT)
	self:DamageFX(FT)
end

function ENT:AnimRotor(frametime)
	local RPM = self:GetThrottle() * 2500
	self.RPM = self.RPM and (self.RPM + RPM * frametime * 0.5) or 0

	self:ManipulateBoneAngles( 7, Angle(0,self.RPM,0) )
	self:ManipulateBoneAngles( 8, Angle(0,0,self.RPM) )
	self:InvalidateBoneCache()
end

function ENT:OnRemoved()
	if IsValid( self.projector ) then
		self.projector:Remove()
		self.projector = nil
	end
end

function ENT:HandleLamp()
	if not self:GetLamp() then 
		if IsValid( self.projector ) then
			self.projector:Remove()
			self.projector = nil
		end
		return
	end

	if not IsValid( self.projector ) then
		local thelamp = ProjectedTexture()
		thelamp:SetBrightness( 25 ) 
		thelamp:SetTexture( "effects/flashlight/soft" )
		thelamp:SetColor( Color(255,255,255) ) 
		thelamp:SetEnableShadows( false ) 
		thelamp:SetFarZ( 2500 ) 
		thelamp:SetNearZ( 0 ) 
		thelamp:SetFOV( 60 )
		self.projector = thelamp
		return
	end

	local ID = self:LookupAttachment( "lamp" )
	local Attachment = self:GetAttachment( ID )

	render.SetMaterial( MarnalPackChemins.Material(MarnalWS.Material( "effects/lvs/spotlight_projectorbeam" )) )
	render.DrawBeam( Attachment.Pos, (Attachment.Pos+Attachment.Ang:Forward()*1500), 450,0,1, Color( 255, 255, 255, 10) ) 

	render.SetMaterial( MarnalPackChemins.Material(MarnalWS.Material( "sprites/light_glow02_add" )) )
	render.DrawSprite( Attachment.Pos, 100, 100, Color( 255, 255, 255, 255) )

	self.projector:SetPos( Attachment.Pos )
	self.projector:SetAngles( Attachment.Ang )
	self.projector:Update()
end
function ENT:PostDrawTranslucent()
	self:HandleLamp()
end

MarnalHeliHUD.Install(ENT)

