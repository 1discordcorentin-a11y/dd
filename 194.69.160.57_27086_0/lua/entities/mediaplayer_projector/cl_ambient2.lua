-- oink.industries
-- lua source: lua/entities/mediaplayer_projector/cl_ambient2.lua
local Dist = 100

local color_red = Color(255, 0, 0)
local color_red_a = Color(255, 0, 0, 128)
local color_green = Color(0, 255, 0)
local color_blue = Color(0, 0, 255)

local vignetteMat = Material("dmk/projector_tint")

DMKMediaplayerProjector.AmbientLight = {
    CurQuality = DMKMediaplayerProjector.CVars.mediaplayer_projector_ambient_quality:GetInt(),

    GetQuality = function()
        local al = DMKMediaplayerProjector.AmbientLight
        local qa = al.CurQuality

        local res = 2 ^ (qa+3)

        return res, res
    end
}

function ENT:CreateAmbientLights( ResX, ResY )
    self:ClearAmbientLights()

    local mp = self:GetMediaPlayer()
    if not mp then return end
    self.AmbientRT = GetRenderTargetEx("DMKMediaplayerProjector_Ambient_"..ResX.."_"..ResY.."_"..mp:GetId(),
        ResX, ResY,
        RT_SIZE_NO_CHANGE,
        MATERIAL_RT_DEPTH_NONE,
        bit.bor(2, 256, 512, 4, 8, 536870912),
        0,
        IMAGE_FORMAT_BGR888
    )

    self.AmbientLight = ProjectedTexture()
    local lamp = self.AmbientLight
    
    lamp:SetTexture( self.AmbientRT:GetName() )
    lamp:SetNearZ(4)
    lamp:SetFarZ( self:GetZFar() )

    lamp:SetFOV(100)

    lamp:SetBrightness(0.05)

    lamp:SetLinearAttenuation(0)
    lamp:SetConstantAttenuation(0)
    lamp:SetQuadraticAttenuation(100)

    lamp:SetEnableShadows(false)

    lamp:Update()

    mp.AmbientRT = self.AmbientRT
end

function ENT:ClearAmbientLights()
    if self.AmbientLight and IsValid(self.AmbientLight) then
        self.AmbientLight:Remove()
    end

    self.AmbientLight = nil
end

function ENT:UpdateEnableAmbient( _, _, new )
    local cvs = DMKMediaplayerProjector.CVars.mediaplayer_projector_ambient:GetBool()
    if cvs and new then
        self:CreateAmbientLights( DMKMediaplayerProjector.AmbientLight.GetQuality() )
    else
        self:ClearAmbientLights()
    end
end

function ENT:UpdateAmbientLightsRT( ResX, ResY )
    local aspect = (16/9)
    local tbl = DMKMediaplayerProjector.AmbientLight

    render.PushRenderTarget(self.AmbientRT)
        cam.Start2D()

            render.Clear(0, 0, 0, 255)

            local ResX = ResX - 1
            local ResY = ResY - 1

            local ra = math.ceil(ResY / aspect / 2)

            render.PushFilterMin(3)

            surface.SetMaterial(self.ProjectorMat)
            surface.SetDrawColor(255, 255, 255, 255)
            surface.DrawTexturedRectUV(0, 0, ResX, ResY, 1, 0, 0, 1)

            surface.SetMaterial(vignetteMat)
            surface.DrawTexturedRect(0, ResY / 2 - ra, ResX, ra*2)

            render.PopFilterMin()
            
        cam.End2D()

        render.BlurRenderTarget(self.AmbientRT, 32, 32, 3)
    render.PopRenderTarget()
end

function ENT:UpdateAmbientLights(ResX, ResY)

    //
    local lamp = self.AmbientLight

    if not lamp then return end

    local surfdat = self.ProjectorSurfaceData

    if !surfdat.AllHit or !surfdat.FilteredNormal or surfdat.MaxDepth / surfdat.AvgDepth > 1.25 then 
        lamp:SetBrightness(0)
        lamp:Update()
        return
    end
    //

    self:UpdateAmbientLightsRT(ResX, ResY)

    local fov = self:GetFOV()
    local farz = self:GetZFar()

    local aspectRatio = 16 / 9
    local vFov = math.deg( 2 * math.atan(math.tan(math.rad(fov) / 2) / aspectRatio) )

    local cfg = self:CreatedByMap() and self.ProjectorConfigMap or self.ProjectorConfig

    local lampPos = self:LocalToWorld(cfg.offset)
    local lampAng = self:LocalToWorldAngles(cfg.angle)

    local lampForward = lampAng:Forward()

    local id = 0

    local entId = self:EntIndex()

    local Brightness = self:GetBrightness() ^ 2
    local AmbientBrightness = self:GetAmbientBrightness() ^ 2

    //

    local ambientLampFov = lamp:GetHorizontalFOV()

    local dis = surfdat.FilteredMin

    local size = dis * math.tan( math.rad( fov/2 ))  * 2

    local lampdis = size / ( math.tan( math.rad( ambientLampFov/2 ) ) * 2 )

    local ambientLampPos = lampPos + lampForward * dis - surfdat.FilteredNormal * lampdis
    local ambientLampAng = (surfdat.FilteredNormal):Angle()

    //debugoverlay.Cross(ambientLampPos, 32, 0.05, color_red_a, true)

    local l = Brightness / ( (dis / size * Dist) ^ 2 ) * AmbientBrightness

    local m = math.tan( math.rad(ambientLampFov/2) )

    lamp:SetPos(ambientLampPos)
    lamp:SetAngles(ambientLampAng)
    lamp:SetNearZ( lampdis )

    lamp:SetFarZ( dis + lampdis )
    lamp:SetBrightness(l)

    lamp:SetColor(self.ColorMulCol)

    lamp:Update()

    //debugoverlay.Frustum(ambientLampPos, ambientLampAng, ambientLampFov, lampdis, dis + lampdis, 16/9, 0.1, color_red_a, true)
end

--[[
hook.Add("HUDPaint", "DMKMediaplayerProjector.Ambient.TestHud", function()
    local ResX, ResY = DMKMediaplayerProjector.AmbientLight.GetQuality()
    
    for k, mp in pairs(MediaPlayer.List) do
        if !mp.IsProjector or !mp.AmbientRT then continue end

        render.DrawTextureToScreenRect(mp.AmbientRT, 0, 0, 256, 256)
    end
end)]]
