-- oink.industries
-- lua source: lua/entities/mediaplayer_projector/sh_cvars.lua
DMKMediaplayerProjector.CVars = CLIENT and {
    mediaplayer_projector_shadows =  CreateClientConVar("mediaplayer_projector_shadows", "1", true, false),

    mediaplayer_projector_ambient = CreateClientConVar("mediaplayer_projector_ambient", "1", true, false),
    mediaplayer_projector_ambient_maxfps = CreateClientConVar("mediaplayer_projector_ambient_maxfps", "30", true, false, "Max ambient light update rate"),
    mediaplayer_projector_ambient_quality = CreateClientConVar("mediaplayer_projector_ambient_quality", "2", true, false, "Resolution of ambient light", 1, 3),
    
    mediaplayer_projector_volumetric = CreateClientConVar("mediaplayer_projector_volumetric", "1", true, false),
    mediaplayer_projector_volumetric_quality = CreateClientConVar("mediaplayer_projector_volumetric_quality", "2", true, false, "", 1, 4),
    mediaplayer_projector_volumetric_blur = CreateClientConVar("mediaplayer_projector_volumetric_blur", "4", true, false, "", 0, 10),
    mediaplayer_projector_volumetric_subdivisions = CreateClientConVar("mediaplayer_projector_volumetric_subdivisions", "4", true, false, "", 1, 8),
} or {}
