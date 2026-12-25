-- oink.industries
-- lua source: lua/entities/mediaplayer_projector/cl_volumetric.lua
local vector_forward = Vector(1, 0, 0)
local vector_right = Vector(0, 1, 0)
local vector_up = Vector(0, 0, 1)

DMKMediaplayerProjector.Volumetric = {
    AdditiveMat = CreateMaterial("DMKMediaplayerProjector.VolumetricAdditive"..FrameNumber(), "UnlitGeneric", {
        ["$additive"] = 1,
        ["$basetexture"] = "vgui/black"
    }),

    CreateRT = function(_, _, scale)
        local rescvar = DMKMediaplayerProjector.CVars.mediaplayer_projector_volumetric_quality
        local r = tonumber(scale or rescvar:GetInt())

        local multiplier = 0.5 / math.pow(2, 4 - math.Round(math.Clamp(r, 1, 4)))

        DMKMediaplayerProjector.Volumetric.RenderTarget = GetRenderTargetEx("DMKMediaplayerProjectorVolumetric_" .. r, ScrW() * multiplier, ScrH() * multiplier, 0, 1, bit.bor(4, 8, 16, 256), 0, 0)
        
        DMKMediaplayerProjector.Volumetric.AdditiveMat:SetTexture("$basetexture", DMKMediaplayerProjector.Volumetric.RenderTarget)
    end
}

local function buildVolumetricMesh(dist, fov, subdivisions, mat)
    M = Mesh(mat)

    local pos = Vector()

    local quadEasy = mesh.QuadEasy

    local aspectRatio = 16 / 9
    local vFov = math.deg( 2 * math.atan(math.tan(math.rad(fov) / 2) / aspectRatio) )

    local clr = Color(255, 255, 255)

    mesh.Begin(M, MATERIAL_QUADS, subdivisions)
        for i = 1, subdivisions do
            pos.x = (i-0.5) / subdivisions * dist
            
            SizeX = pos.x * math.tan(math.rad(fov/2))*2
            SizeY = pos.x * math.tan(math.rad(vFov/2))*2

            quadEasy( pos, -vector_forward + vector_right * math.Rand(-1, 1) + vector_up * math.Rand(-1, 1), SizeX, SizeY, clr )
        end
    mesh.End()

    return M
end

function ENT:UpdateVolumetricMesh()
    local gtbl = DMKMediaplayerProjector.Volumetric

    self.VolumetricMeshNeedsUpdate = false

    local subdivisionscvar = DMKMediaplayerProjector.CVars.mediaplayer_projector_volumetric_subdivisions
    local sub = 2 ^ (subdivisionscvar:GetInt() + 5)
    
    local dist = self.VolumetricZFar or self:GetZFar()

    self:UpdateVolumetricMaterial()

    self.VolumetricMesh = buildVolumetricMesh( dist, self:GetFOV(), sub, self.VolumetricMaterial )
end

function ENT:UpdateVolumetricMaterial(_, _, new)
    local gtbl = DMKMediaplayerProjector.Volumetric

    local subdivisionscvar = DMKMediaplayerProjector.CVars.mediaplayer_projector_volumetric_subdivisions
    local sub = 2 ^ (subdivisionscvar:GetInt() + 5)

    local dist = self.VolumetricZFar or self:GetZFar()

    local dest = (dist ^ 0.5) / ( (subdivisionscvar:GetInt() ^ 0.5) ) 

    self.VolumetricMaterial = self.VolumetricMaterial or CreateMaterial("DMKMediaplayerProjector.Volumetric"..self:EntIndex(), "VertexLitGeneric", {
        ["$color2"] = "[.1 .1 .1]",
        ["$vertexcolor"] = 1,
        ["$vertexalpha"] = 1,
        ["$nocull"] = 1,
    })

    local vi = (new or self:GetVolumetricIntensity())

    local col = dest * vi * 0.005

    self.VolumetricMaterial:SetVector("$color2", Vector(col, col, col))
end

hook.Add("PreDrawEffects", "DMKMediaplayerProjector.Volumetric", function( bDepth, bSkybox )
    local gtbl = DMKMediaplayerProjector.Volumetric
    if !gtbl.NeedToRender then return end
    if gtbl.InRenderView then return end
    if bDepth or bSkybox then return end

    if !gtbl.RenderTarget then DMKMediaplayerProjector.Volumetric.CreateRT() end

    local blurcvar = DMKMediaplayerProjector.CVars.mediaplayer_projector_volumetric_blur
    
    render.PushRenderTarget(gtbl.RenderTarget)
        cam.Start3D()
        render.Clear(0, 0, 0, 0)

        render.SuppressEngineLighting(true)

        render.RenderFlashlights( function()
            for k, mp in pairs(MediaPlayer.List) do
                if !mp.IsProjector or !mp.Entity or !IsValid(mp.Entity) or !mp.Entity:GetEnableVolumetric() then continue end

                local ent = mp.Entity

                local lampmatrix = ent:CreatedByMap() and ent.LampMatrixMap or ent.LampMatrix
                local matrix = ent:GetWorldTransformMatrix() * lampmatrix
                
                cam.PushModelMatrix(matrix)
                    if !ent.VolumetricMesh or ent.VolumetricMeshNeedsUpdate then ent:UpdateVolumetricMesh() end

                    render.SetMaterial(ent.VolumetricMaterial)

                    render.SetShadowsDisabled(true)
                    ent.VolumetricMesh:Draw()
                    render.SetShadowsDisabled(false)
                cam.PopModelMatrix()
            end
        end)

        render.SuppressEngineLighting(false)


        local blur = blurcvar:GetFloat() * 2
        if blur > 0 then
            render.BlurRenderTarget(gtbl.RenderTarget, blur, blur, 3)
        end

        cam.End3D()

    render.PopRenderTarget()

    render.SetMaterial(gtbl.AdditiveMat)

    render.DrawScreenQuadEx(0, 0, ScrW(), ScrH())
end)

hook.Add("RenderScene", "DMKMediaplayerProjector.Volumetric", function(origin, angles)
    EyePos()

    local gtbl = DMKMediaplayerProjector.Volumetric

    gtbl.NeedToRender = false

    local enbalecvar = DMKMediaplayerProjector.CVars.mediaplayer_projector_volumetric

    if enbalecvar:GetInt() == 0 then return end

    for k, mp in pairs(MediaPlayer.List) do
        if mp.IsProjector and mp.Entity and IsValid(mp.Entity) and mp.Entity:GetEnableVolumetric() then
            gtbl.NeedToRender = true
            break
        end
    end

    if (!gtbl.NeedToRender) then return end

    gtbl.InRenderView = true
    render.PushRenderTarget(gtbl.RenderTarget)
    render.RenderView()
    render.PopRenderTarget()
    gtbl.InRenderView = false
end)
