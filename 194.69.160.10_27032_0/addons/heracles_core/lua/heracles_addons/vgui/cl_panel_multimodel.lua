-- oink.industries
-- lua source: addons/heracles_core/lua/heracles_addons/vgui/cl_panel_multimodel.lua
--[[
	This file has been copyrighted by Heracles421.
	Do not distribute or copy any files.
]]--

local PANEL = {}

function PANEL:Init()
	self.Entities = {}
	self.LastPaint = 0
	self.DirectionalLight = {}
	self.FarZ = 4096

	self:SetCamPos( Vector( 50, 50, 50 ) )
	self:SetLookAt( Vector( 0, 0, 40 ) )
	self:SetFOV( 70 )

	self:SetText( "" )
	self:SetAnimSpeed( 0.5 )
	self:SetAnimated( false )

	self:SetAmbientLight( Color( 50, 50, 50 ) )

	self:SetDirectionalLight( BOX_TOP, Color( 255, 255, 255 ) )
	self:SetDirectionalLight( BOX_FRONT, Color( 255, 255, 255 ) )

	self:SetColor( color_white )
end

function PANEL:GetModels()
	if table.IsEmpty( self.Entities ) then return end
	return self.Entities
end

function PANEL:SetModels( tblModels )
	self.Entities = tblModels
end

function PANEL:SetModel( strModelName, tblProperties )
	self:ClearModels()
	self:AddModel( strModelName, tblProperties, 0 )
	self:BestGuessLayout()
end

function PANEL:ClearModels()
	for k, v in pairs(self.Entities) do
		if ( IsValid( v ) ) then
			v:Remove()
		end
	end
	self.Entities = {}
end

function PANEL:SetDirectionalLight( iDirection, color )
	self.DirectionalLight[ iDirection ] = color
end

function PANEL:AddModel( strModelName, tblProperties, intIndex )
	-- Note: Not in menu dll
	if ( !ClientsideModel ) then return end

	local csEnt = ClientsideModel( strModelName, RENDERGROUP_OTHER )
	if ( !IsValid( csEnt ) ) then return end

	if intIndex then
		self.Entities[intIndex] = csEnt
	else
		table.insert( self.Entities, csEnt )
	end
	
	csEnt:SetNoDraw( true )
	csEnt:SetIK( false )
	if (tblProperties) then
		if (tblProperties.pos) then
			csEnt:SetPos( tblProperties.pos )
		end

		if (tblProperties.ang) then
			csEnt:SetAngles( tblProperties.ang )
		end

		if (tblProperties.mat) then
			csEnt:SetMaterial( tblProperties.mat )
		end

		if (tblProperties.ignoreZ) then
			csEnt.ignoreZ = tblProperties.ignoreZ
		end
	end
end

function PANEL:UpdateModel( intIndex, tblProperties )
	-- Note: Not in menu dll
	if ( !ClientsideModel ) then return end
	if ( !self.Entities[intIndex]) then return end

	local csEnt = self.Entities[intIndex]
	if ( !IsValid( csEnt ) ) then return end

	if (tblProperties) then
		if (tblProperties.model) then
			csEnt:SetModel( tblProperties.model )
		end

		if (tblProperties.pos) then
			csEnt:SetPos( tblProperties.pos )
		end

		if (tblProperties.ang) then
			csEnt:SetAngles( tblProperties.ang )
		end

		if (tblProperties.mat) then
			csEnt:SetMaterial( tblProperties.mat )
		end

		if (tblProperties.ignoreZ) then
			csEnt.ignoreZ = tblProperties.ignoreZ
		end
	end
end

function PANEL:RemoveModel( intIndex )
	-- Note: Not in menu dll
	if ( !ClientsideModel ) then return end
	if ( !self.Entities[intIndex]) then return end

	local csEnt = self.Entities[intIndex]
	if ( !IsValid( csEnt ) ) then return end

    csEnt:Remove()
    self.Entities[intIndex] = nil
end

function PANEL:DrawModels()
	local curparent = self
	local leftx, topy = self:LocalToScreen( 0, 0 )
	local rightx, bottomy = self:LocalToScreen( self:GetWide(), self:GetTall() )
	while ( curparent:GetParent() != nil ) do
		curparent = curparent:GetParent()

		local x1, y1 = curparent:LocalToScreen( 0, 0 )
		local x2, y2 = curparent:LocalToScreen( curparent:GetWide(), curparent:GetTall() )

		leftx = math.max( leftx, x1 )
		topy = math.max( topy, y1 )
		rightx = math.min( rightx, x2 )
		bottomy = math.min( bottomy, y2 )
		previous = curparent
	end

	-- Causes issues with stencils, but only for some people?
	-- render.ClearDepth()

	render.SetScissorRect( leftx, topy, rightx, bottomy, true )

	for k, v in pairs(self.Entities) do
		local ret = self:PreDrawModel( v )
		if ( ret != false ) then
			if v.ignoreZ then
				cam.IgnoreZ(true)
			else
				cam.IgnoreZ(false)
			end
			v:DrawModel()
			self:PostDrawModel( v )
		end
	end

	render.SetScissorRect( 0, 0, 0, 0, false )
end

function PANEL:PreDrawModel( ent )
	return true
end

function PANEL:PostDrawModel( ent )

end

function PANEL:Paint( w, h )
	if ( table.IsEmpty( self.Entities ) ) then return end

	local x, y = self:LocalToScreen( 0, 0 )

	self:LayoutEntities()

	local ang = self.aLookAngle
	if ( !ang ) then
		ang = ( self.vLookatPos - self.vCamPos ):Angle()
	end
	
	cam.Start3D( self.vCamPos, ang, self.fFOV, x, y, w, h, 5, self.FarZ )
		render.SuppressEngineLighting( true )
		render.SetLightingOrigin( self.Entities[0]:GetPos() )
		render.ResetModelLighting( self.colAmbientLight.r / 255, self.colAmbientLight.g / 255, self.colAmbientLight.b / 255 )
		render.SetColorModulation( self.colColor.r / 255, self.colColor.g / 255, self.colColor.b / 255 )
		render.SetBlend( ( self:GetAlpha() / 255 ) * ( self.colColor.a / 255 ) ) -- * surface.GetAlphaMultiplier()

		for i = 0, 6 do
			local col = self.DirectionalLight[ i ]
			if ( col ) then
				render.SetModelLighting( i, col.r / 255, col.g / 255, col.b / 255 )
			end
		end

		self:DrawModels()
		render.SuppressEngineLighting( false )
	cam.End3D()

	self.LastPaint = RealTime()
end

function PANEL:RunAnimations()
	for k, v in pairs(self.Entities) do
		v:FrameAdvance( ( RealTime() - self.LastPaint ) * self.m_fAnimSpeed )
	end
end

function PANEL:LayoutEntities()
	if ( self.bAnimated ) then
		self:RunAnimations()
	end

	for k, v in pairs(self.Entities) do
		v:SetAngles( Angle( 0, RealTime() * 10 % 360, 0 ) )
	end
end

function PANEL:OnRemove()
	self:ClearModels()
end

function PANEL:BestGuessLayout()
	local ent = self.Entities[0]
	local pos = ent:GetPos()
	local ang = ent:GetAngles()

	local tab = PositionSpawnIcon( ent, pos, true )

	--ent:SetAngles( ang )
	if ( tab ) then
		self:SetCamPos( tab.origin )
		self:SetFOV( tab.fov )
		self:SetLookAng( tab.angles )
	end
end

vgui.Register("DMultiModelPanel", PANEL, "DModelPanel")
