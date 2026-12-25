-- oink.industries
-- lua source: lua/entities/mediaplayer_projector/cl_render.lua
local draw = draw
local render = render
local surface = surface
local Start3D2D = cam.Start3D2D
local End3D2D = cam.End3D2D
local DrawHTMLMaterial = DrawHTMLMaterial

local TEXT_ALIGN_CENTER = TEXT_ALIGN_CENTER
local color_white = color_white

local StaticMaterial = Material( "theater/STATIC" )
local TextScale = 700

local HTMLMAT_STYLE_ARTWORK_BLUR = 'htmlmat.style.artwork_blur'
AddHTMLMaterialStyle( HTMLMAT_STYLE_ARTWORK_BLUR, {
    width = 720,
    height = 480
}, HTMLMAT_STYLE_BLUR )

local DrawThumbnailsCvar = MediaPlayer.Cvars.DrawThumbnails

--

local angle_zero = Angle()
local vector_forward = Vector(1, 0, 0)
local vector_origin = Vector(0, 0, 0)
local correctedtan1fov = math.deg( math.atan( 4/3 ) )
local s3d2dangle = Angle(0, -90, 90)

--

function ENT:CreateRenderTarget(mp)
    local resolution = MediaPlayer.Resolution()
    local w = resolution * 16/9
    local h = resolution

    self.ProjectorMatrix = Matrix()
    mp.ProjectorMatrix = self.ProjectorMatrix

    self.ProjectorMatrix:SetTranslation(Vector(-w/2, -h/2, 0))

    self.ProjectorMatrix2D = Matrix()
    mp.ProjectorMatrix2D = self.ProjectorMatrix2D

    self.ProjectorMatrix2D:SetTranslation(Vector(0, w/2 - h/2, 0))

    self.ProjectorRT = GetRenderTargetEx("DMKMediaplayerProjector_"..mp:GetId().."_"..w,
        w, w,
        RT_SIZE_NO_CHANGE,
        MATERIAL_RT_DEPTH_NONE,
        bit.bor(16, 256, 512, 4, 8, 536870912),
        0,
        IMAGE_FORMAT_BGRA8888
    )

    mp.ProjectorRT = self.ProjectorRT

    self.ProjectorMat = CreateMaterial( "DMKMediaplayerProjector_"..mp:GetId(), "UnlitGeneric", {
        ["$basetexture"] = self.ProjectorRT:GetName(),
        ["$vertexalpha"] = 1,
        ["$vertexcolor"] = 1
        } )

    self.ProjectorMat:SetTexture("$basetexture", self.ProjectorRT)

    mp.ProjectorMat = self.ProjectorMat
end

--

function ENT:DrawMediaPlayerOff()
    local w, h, pos, ang = self:GetMediaPlayerPosition()
    local thumbnail = self:GetMediaThumbnail()

    Start3D2D( pos, ang, 1 )
        if DrawThumbnailsCvar:GetBool() and thumbnail != "" then
            DrawHTMLMaterial( thumbnail, HTMLMAT_STYLE_ARTWORK_BLUR, w, h )
        else
            surface.SetDrawColor( color_white )
            surface.SetMaterial( StaticMaterial )
            surface.DrawTexturedRect( 0, 0, w, h )
        end
    End3D2D()


    local scale = w / TextScale
    Start3D2D( pos, ang, scale )
        local tw, th = w / scale, h / scale
        draw.SimpleText( "Press E to begin watching", "MediaTitle",
            tw/2, th/2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    End3D2D()
end

--

local function drawMedia(mp, w, h)
    local media = mp:CurrentMedia()

    if IsValid(media) then

        -- Custom media draw function
        if media.Draw then
            media:Draw( w, h )
        end
        -- TODO: else draw 'not yet implemented' screen?

        -- Draw media info
        local succ, err = pcall( mp.DrawMediaInfo, mp, media, w, h )
        if not succ then
            print( err )
        end

    else

        local browser = MediaPlayer.GetIdlescreen()

        if ValidPanel(browser) then
            mp:DrawHTML( browser, w, h )
        end

    end
end

local function renderProjectorRT(mp, TrapezoidCorrection)
    local w, h = mp.ProjectorRT:Width(), mp.ProjectorRT:Height()
    h = w * (9/16)

    render.PushRenderTarget(mp.ProjectorRT)
        render.Clear(0, 0, 0, 255)

        render.SetWriteDepthToDestAlpha(false)
        render.SuppressEngineLighting(true)

        if not TrapezoidCorrection then
            cam.Start2D()
                cam.PushModelMatrix(mp.ProjectorMatrix2D)
                drawMedia(mp, w, h)
                cam.PopModelMatrix()
            cam.End2D()
        else
            local imgs = mp.Entity:GetImageSize()

            local cdis = w-1

            cam.Start3D(mp.CorrectionAngle:Forward() * -cdis / imgs, mp.CorrectionAngle, correctedtan1fov, 0, w/2 - h/2, w, h, 0.1, w*5) --Render in 3D for trapezoid correction.
                
                Start3D2D(vector_origin, s3d2dangle, 1)

                    cam.PushModelMatrix(mp.ProjectorMatrix, true)

                    drawMedia(mp, w, h)

                    cam.PopModelMatrix()
                End3D2D()

            cam.End3D()
        end

        render.SuppressEngineLighting(false)

    render.PopRenderTarget()
end

local LastAmbientUpdateTime = 0

hook.Add("PreRender", "DMKMediaplayerProjector.PreRender", function()
    local ambientmaxfps = DMKMediaplayerProjector.CVars.mediaplayer_projector_ambient_maxfps:GetInt()

    local NeedUpdateAmbientLight = false

    if SysTime() > LastAmbientUpdateTime + 1/ambientmaxfps then
        LastAmbientUpdateTime = SysTime()
        NeedUpdateAmbientLight = true
        AmbientResX, AmbientResY = DMKMediaplayerProjector.AmbientLight.GetQuality()
    end

    for k, mp in pairs(MediaPlayer.List) do
        if mp.IsProjector and mp.Entity and IsValid(mp.Entity) then
            renderProjectorRT(mp, mp.Entity:GetEnableCorrection())
            if NeedUpdateAmbientLight then mp.Entity:UpdateAmbientLights(AmbientResX, AmbientResY) end
        end
    end
end)

//hook.Remove("Think", "DMKMediaplayerProjector.Think")

--[[
hook.Add("HUDPaint", "DMKMediaplayerProjector.Render.TestHud", function()
    for k, mp in pairs(MediaPlayer.List) do
        if !mp.IsProjector then continue end

        local w, h = mp.ProjectorRT:Width(), mp.ProjectorRT:Height()
        h = w * (9/16)
        render.DrawTextureToScreenRect(mp.ProjectorRT, 0, 0, 320, 320)
    end
end)]]
