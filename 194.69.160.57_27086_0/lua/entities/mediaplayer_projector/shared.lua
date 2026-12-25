-- oink.industries
-- lua source: lua/entities/mediaplayer_projector/shared.lua
AddCSLuaFile()
AddCSLuaFile("cl_render.lua")
AddCSLuaFile("cl_lamp.lua")
AddCSLuaFile("sh_somedumbfuncs.lua")
AddCSLuaFile("cl_util.lua")
//AddCSLuaFile("cl_ambient.lua")
AddCSLuaFile("cl_ambient2.lua")
AddCSLuaFile("cvars_callbacks.lua")
AddCSLuaFile("cl_volumetric.lua")
AddCSLuaFile("cl_dust.lua")
AddCSLuaFile("sh_cvars.lua")

DEFINE_BASECLASS( "mediaplayer_base" )

ENT.PrintName 		= "Mediaplayer Projector"
ENT.Author 			= "dmitrykorolev"
ENT.Instructions 	= "Right click on the projector to see available Media Player options. Alternatively, press E on the projector to turn it on. Right click on this entity via the context menu (hold C by default) and select 'Edit Properties' to edit projector settings."
ENT.Category 		= "Media Player - Projector"

ENT.Type = "anim"
ENT.Base = "mediaplayer_base"

ENT.Spawnable = true
ENT.Editable = true

ENT.Model = Model( "models/props/cs_office/projector.mdl" )

DMKMediaplayerProjector = {}

include("sh_cvars.lua")

if CLIENT then
    include("cl_util.lua")
    include("cl_render.lua")
    include("cl_lamp.lua")
    //include("cl_ambient.lua")
    include("cl_ambient2.lua")
    include("cl_volumetric.lua")
    include("cl_dust.lua")
end

include("sh_somedumbfuncs.lua")
include("cvars_callbacks.lua")

//

list.Set( "MediaPlayerModelConfigs", ENT.Model, {
	angle = Angle(0, 90, 0),
	offset = Vector(-4, 6, 8),
	width = 16,
	height = 9
} )

ENT.ProjectorConfig = {
    angle = Angle(-5, -90, 0),
    offset = Vector(1, -11, 5),

    minBrightness = 0,
    maxBrightness = 100,

    minFOV = 5,
    maxFOV = 170,

    minZFar = 64,
    maxZFar = 8192*2,
}

ENT.LampMatrix = Matrix()
ENT.LampMatrix:SetTranslation(ENT.ProjectorConfig.offset)
ENT.LampMatrix:SetAngles(ENT.ProjectorConfig.angle)

ENT.ProjectorConfigMap = {
    angle = Angle(),
    offset = Vector(),

    minBrightness = 0,
    maxBrightness = 1000,

    minFOV = 5,
    maxFOV = 170,

    minZFar = 64,
    maxZFar = 8192*2,
}


ENT.LampMatrixMap = Matrix()
//

function ENT:SetupDataTables()

	BaseClass.SetupDataTables( self )

    local cfg = self:CreatedByMap() and self.ProjectorConfigMap or self.ProjectorConfig

	self:NetworkVar( "String", 1, "MediaThumbnail" )
    
    self:NetworkVar( "Float", 1, "FOV", { KeyName = "fov", Edit = { type = "Float", min = cfg.minFOV, max = cfg.maxFOV, order = 1, category = "Projector" } } )
    self:NetworkVar( "Float", 2, "Brightness", { KeyName = "brightness", Edit = { type = "Float", min = cfg.minBrightness, max = cfg.maxBrightness, order = 2, category = "Projector" } } )
    self:NetworkVar( "Float", 3, "ZFar", { KeyName = "zfar", Edit = { type = "Float", min = cfg.minZFar, max = cfg.maxZFar, order = 3, category = "Projector" } } )
    self:NetworkVar( "Bool", 1, "Shadows", { KeyName = "shadows", Edit = { type = "Bool", order = 4, category = "Projector" } } )

    self:NetworkVar( "Bool", 2, "EnableCorrection", { KeyName = "correction", Edit = { type = "Bool", order = 5, category = "3D Image Correction" } } )
    self:NetworkVar( "Float", 4, "ImageSize", { KeyName = "imagesize", Edit = { type = "Float", min = 0.5, max = 1.5, order = 6, category = "3D Image Correction" } } )
    self:NetworkVar( "Float", 5, "Pitch", { KeyName = "pitch", Edit = { type = "Float", min = -60, max = 60, order = 7, category = "3D Image Correction" } } )
    self:NetworkVar( "Float", 6, "Yaw", { KeyName = "yaw", Edit = { type = "Float", min = -60, max = 60, order = 8, category = "3D Image Correction" } } )
    self:NetworkVar( "Float", 7, "Roll", { KeyName = "roll", Edit = { type = "Float", min = -60, max = 60, order = 9, category = "3D Image Correction" } } )

    self:NetworkVar( "Vector", 1, "ColorMul", { KeyName = "colormul", Edit = { type = "VectorColor", order = 10, category = "Color Correction" } } )

    self:NetworkVar( "Bool", 3, "EnableAmbient", { KeyName = "enableambient", Edit = { type = "Bool", order = 11, category = "Ambient Light" } } )
    self:NetworkVar( "Float", 8, "AmbientBrightness", { KeyName = "ambientbrightness", Edit = { type = "Float", min = cfg.minBrightness, max = cfg.maxBrightness, order = 12, category = "Ambient Light" } } )

    self:NetworkVar( "Bool", 4, "EnableVolumetric", { KeyName = "enablevolumetric", Edit = { type = "Bool", order = 13, category = "Volumetric" } } )
    self:NetworkVar( "Float", 9, "VolumetricIntensity", { KeyName = "volumetricintensity", Edit = { type = "Float", min = 0, max = 2, order = 14, category = "Volumetric" } } )

    self:NetworkVar( "Bool", 5, "EnableDust", { KeyName = "enabledust", Edit = { type = "Bool", order = 15, category = "Dust" } } )
    self:NetworkVar( "Int", 1, "ParticlesPerSecond", { KeyName = "particlespersecond", Edit = { type = "Int", min = 10, max = 200, order = 16, category = "Dust" } } )
    self:NetworkVar( "Float", 10, "ParticleDieTime", { KeyName = "particledietime", Edit = { type = "Float", min = 0, max = 5, order = 17, category = "Dust" } } )
    self:NetworkVar( "Float", 11, "ParticleSize", { KeyName = "particlesize", Edit = { type = "Float", min = 0, max = 1, order = 18, category = "Dust" } } )
    self:NetworkVar( "Float", 12, "ParticleAlpha", { KeyName = "particlealpha", Edit = { type = "Float", min = 0, max = 1, order = 19, category = "Dust" } } )

    if SERVER then
        self:SetFOV(70)
        self:SetZFar(1024)
        self:SetBrightness(8)
        self:SetShadows(true)
        self:SetEnableCorrection(false)
        self:SetImageSize(1)

        self:SetColorMul(Vector(1, 1, 1))

        self:SetEnableAmbient(false)
        self:SetAmbientBrightness(50)

        self:SetEnableVolumetric(false)
        self:SetVolumetricIntensity(1)

        self:SetEnableDust(false)
        self:SetParticlesPerSecond(100)
        self:SetParticleDieTime(3)
        self:SetParticleSize(0.25)
        self:SetParticleAlpha(1)
    end

    if CLIENT then
        self:NetworkVarNotify("FOV", self.UpdateFOV)
        self:NetworkVarNotify("Brightness", self.UpdateBrightness)
        self:NetworkVarNotify("ZFar", self.UpdateZFar)
        self:NetworkVarNotify("Shadows", self.UpdateEnableShadows)

        self:NetworkVarNotify("Pitch", self.UpdateCorrectionAngle)
        self:NetworkVarNotify("Yaw", self.UpdateCorrectionAngle)
        self:NetworkVarNotify("Roll", self.UpdateCorrectionAngle)

        self:NetworkVarNotify("ColorMul", self.UpdateColorMul)

        self:NetworkVarNotify("EnableAmbient", self.UpdateEnableAmbient)
        self:NetworkVarNotify("VolumetricIntensity", self.UpdateVolumetricMaterial)

        self:NetworkVarNotify("EnableDust", self.UpdateEnableDust)
    end
end

//

if SERVER then

    resource.AddFile( "models/props/cs_office/projector.mdl" )
	resource.AddFile( "materials/models/props/cs_office/projector.vmt" )
    resource.AddFile( "materials/dmk/projector_tint.vmt" )
	resource.AddSingleFile( "materials/entities/mediaplayer_tv.png" )

	function ENT:SetupMediaPlayer( mp )
		mp:on("mediaChanged", function(media) self:OnMediaChanged(media) end)
        mp.IsProjector = true
	end

	function ENT:OnMediaChanged( media )
		self:SetMediaThumbnail( media and media:Thumbnail() or "" )
	end

    function ENT:KeyValue( key, value )
        BaseClass.KeyValue( self, key, value )

		if ( self:SetNetworkKeyValue( key, value ) ) then
			return
		end
	end

	function ENT:AcceptInput( name, activator, caller, data )
        BaseClass.AcceptInput( self, name, activator, caller, data )

		if ( self:SetNetworkVarsFromMapInput( name, data ) ) then
			return true -- Accept the input so the there are no warnings in console with developer 2
		end
	end

else -- CLIENT

	function ENT:Draw()
        if self:CreatedByMap() then return end

        self:DrawModel()

		local mp = self:GetMediaPlayer()

		if not mp then
			self:DrawMediaPlayerOff()
		end
	end

    --Projector Code

    function ENT:SetupMediaPlayer( mp )
        mp.IsProjector = true

        self.VolumetricMeshNeedsUpdate = true

        mp.oldremove = mp.Remove
        function mp:Remove()
            self:oldremove()

            self.Entity:OnMPRemove()
        end

        self:CreateRenderTarget(mp)

        if ( IsValid( self.lamp ) ) then self.lamp:Remove() end
        
        local lamp = self:CreateProjectedTexture() -- Create a projected texture

        self.lamp = lamp -- Assign it to the entity table so it may be accessed later
        mp.ProjectorLamp = lamp 

        self.CorrectionAngle = Angle(self:GetPitch(), self:GetYaw(), self:GetRoll())
        mp.CorrectionAngle = self.CorrectionAngle

        self.ProjectorSurfaceData = {}
        mp.ProjectorSurfaceData = self.ProjectorSurfaceData

        local cvs = DMKMediaplayerProjector.CVars.mediaplayer_projector_ambient:GetBool()

        if self:GetEnableAmbient() and cvs then
            self:CreateAmbientLights(DMKMediaplayerProjector.AmbientLight.GetQuality())
        end

        self:UpdateEnableDust(nil, nil, self:GetEnableDust())
    end

    --

    function ENT:OnMPRemove()
        self:ClearAmbientLights()
        self:UpdateEnableDust(nil, nil, false)

        if ( IsValid( self.lamp ) ) then
            self.lamp:Remove()
        end
    end

    function ENT:OnRemove()
        self:OnMPRemove()
        self.BaseClass.OnRemove(self)
    end

    function ENT:Think()
        self.BaseClass.Think(self)
        self:UpdateLampPos()
        self:DustThink()
    end
end
