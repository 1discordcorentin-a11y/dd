-- oink.industries
-- lua source: lua/entities/mediaplayer_projector/cl_lamp.lua
function ENT:UpdateFOV( _, _, new )
    if ( IsValid( self.lamp ) ) then
        self.lamp:SetFOV(new)
        self.lamp:Update()

        self.VolumetricMeshNeedsUpdate = true
    end
end

function ENT:UpdateBrightness( _, _, new )
    if ( IsValid( self.lamp ) ) then
        self.lamp:SetBrightness(new ^ 2)
        self.lamp:Update()
    end
end

function ENT:UpdateZFar( _, _, new )
    if ( IsValid( self.lamp ) ) then
        self.lamp:SetFarZ(new)
        self.lamp:Update()

        self.VolumetricMeshNeedsUpdate = true
    end
end

function ENT:UpdateEnableShadows( _, _, new )
    if ( IsValid( self.lamp ) ) then
        local cvs = DMKMediaplayerProjector.CVars.mediaplayer_projector_shadows:GetBool()

        self.lamp:SetEnableShadows(new and cvs)
        self.lamp:Update()
    end
end

function ENT:UpdateLampPos()
    if ( IsValid( self.lamp ) ) then
        local cfg = self:CreatedByMap() and self.ProjectorConfigMap or self.ProjectorConfig

        self.lamp:SetPos( self:LocalToWorld(cfg.offset) )
        self.lamp:SetAngles( self:LocalToWorldAngles(cfg.angle) )
        self.lamp:Update()
    end
end

function ENT:UpdateCorrectionAngle( name, old, new )
    if !self.CorrectionAngle then return end
    self.CorrectionAngle[name:lower()] = new
end

function ENT:UpdateColorMul( _, _, new )
    self.ColorMulCol = new:ToColor()

    if ( IsValid( self.lamp ) ) then
        self.lamp:SetColor(self.ColorMulCol)
        self.lamp:Update()
    end
end

//

function ENT:CreateProjectedTexture()
    local lamp = ProjectedTexture() -- Create a projected texture

    -- Set it all up
    lamp:SetTexture( "vgui/black" )
    lamp:SetNearZ(4)
    lamp:SetFarZ( self:GetZFar() ) -- How far the light should shine

    lamp:SetPos( self:GetPos() ) -- Initial position and angles
    lamp:SetAngles( self:GetAngles() )

    lamp:SetFOV(self:GetFOV())
    lamp:SetBrightness(self:GetBrightness() ^ 2)

    local cvs = DMKMediaplayerProjector.CVars.mediaplayer_projector_shadows:GetBool()

    lamp:SetEnableShadows(self:GetShadows() and cvs)

    self.ColorMulCol = self:GetColorMul():ToColor()

    lamp:SetColor(self.ColorMulCol)

    lamp:SetLinearAttenuation(0)
    lamp:SetConstantAttenuation(0)
    lamp:SetQuadraticAttenuation(100)

    lamp:SetTexture(self.ProjectorRT)
    lamp:Update()

    return lamp
end
