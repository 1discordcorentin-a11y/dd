-- oink.industries
-- lua source: lua/entities/mediaplayer_projector/cvars_callbacks.lua
if CLIENT then
    cvars.AddChangeCallback("mediaplayer_projector_shadows", function(convar_name, value_old, value_new)
        for k, mp in pairs(MediaPlayer.List) do
            if (!mp.IsProjector or !mp.Entity or !IsValid(mp.ProjectorLamp)) then continue end

            mp.ProjectorLamp:SetEnableShadows(mp.Entity:GetShadows() and tonumber(value_new) != 0)
        end
    end, "toggle")

    cvars.AddChangeCallback("mediaplayer_projector_ambient", function(convar_name, value_old, value_new)
        for k, mp in pairs(MediaPlayer.List) do
            if (!mp.IsProjector or !mp.Entity or !IsValid(mp.Entity)) then continue end
            mp.Entity:UpdateEnableAmbient(nil, nil, tonumber(value_new) != 0)
        end
    end, "toggle")

    cvars.AddChangeCallback("mediaplayer_projector_ambient_quality", function(convar_name, value_old, value_new)
        DMKMediaplayerProjector.AmbientLight.CurQuality = tonumber(value_new)
        local ResX, ResY = DMKMediaplayerProjector.AmbientLight.GetQuality()

        for k, mp in pairs(MediaPlayer.List) do
            if (!mp.IsProjector or !mp.Entity or !IsValid(mp.Entity)) then continue end
            mp.Entity:CreateAmbientLights(ResX, ResY)
        end
    end, "quality")

    cvars.AddChangeCallback("mediaplayer_projector_volumetric_quality", DMKMediaplayerProjector.Volumetric.CreateRT)
    cvars.AddChangeCallback("mediaplayer_projector_volumetric_subdivisions", function()
         for k, mp in pairs(MediaPlayer.List) do
            if (!mp.IsProjector or !mp.Entity or !IsValid(mp.Entity)) then continue end
            mp.Entity.VolumetricMeshNeedsUpdate = true
        end
    end)
end
