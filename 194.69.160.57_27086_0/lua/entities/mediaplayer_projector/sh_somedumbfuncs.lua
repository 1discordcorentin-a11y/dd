-- oink.industries
-- lua source: lua/entities/mediaplayer_projector/sh_somedumbfuncs.lua
local color_red = Color(255, 0, 0)
local color_red_a = Color(255, 0, 0, 128)
local color_green = Color(0, 255, 0)
local color_blue = Color(0, 0, 255)

local tracecfg = {mask = MASK_OPAQUE_AND_NPCS}

function DMKMediaplayerProjector.ProjectPoint(camPos, camAng, hFOV, aspect, znear, zfar, pt)
    local offset = pt - camPos
    local forward = camAng:Forward()
    local right   = camAng:Right()
    local up      = camAng:Up()

    local x_cam = offset:Dot(right)
    local y_cam = offset:Dot(up)
    local z_cam = offset:Dot(forward)

    if z_cam <= 0 then return 0, 0, false end

    -- Горизонтальный FOV -> масштаб
    local f_horiz = 1 / math.tan(math.rad(hFOV) * 0.5)
    local m11 = f_horiz        -- масштаб по X
    local m22 = f_horiz * aspect  -- масштаб по Y ← вот ключ!

    -- Перспективная проекция
    local ndc_x = x_cam * m11 / z_cam
    local ndc_y = y_cam * m22 / z_cam

    local visible = true
    if math.abs(ndc_x) > 1 or math.abs(ndc_y) > 1 or z_cam < znear or z_cam > zfar then
        visible = false
    end

    -- Преобразуем в [0,1]
    local sx = ndc_x * 0.5 + 0.5
    local sy = 1 - (ndc_y * 0.5 + 0.5)

    return sx, sy, visible
end

function ENT:TraceScreenSurface(ResX, ResY)
    local fov = self:GetFOV()
    local farz = self:GetZFar()

    local aspectRatio = 16 / 9
    local vFov = math.deg( 2 * math.atan(math.tan(math.rad(fov) / 2) / aspectRatio) )

    //debugoverlay.Line(self:GetPos(), self:GetPos() + self:GetUp() * 64, 0, color_green)

    local cfg = self:CreatedByMap() and self.ProjectorConfigMap or self.ProjectorConfig

    local lampPos = self:LocalToWorld(cfg.offset)
    local lampAng = self:LocalToWorldAngles(cfg.angle)

    local lampForward = lampAng:Forward()

    local lampUp = lampAng:Up()
    local lampRight = lampAng:Right()

    local mindepth = math.huge
    local maxdepth = 0

    local filteredMin = math.huge
    local filteredMax = 0

    local totaldepth = 0

    local isFlat = true
    local filteredIsFlat = true

    local id = 0

    local depthTbl = {}
    local normalTbl = {}

    local allHit = true

    local filteredNormal

    for y = 0, ResY - 1 do
        for x = 0, ResX - 1 do
            id = id + 1

            local cx = (x - ResX / 2 + 0.5) / ResX
            local cy = -(y - ResY / 2 + 0.5) / ResY

            local rotatedFw = lampForward + lampRight * cx * math.tan(math.rad(fov/2))*2 + lampUp * cy * math.tan(math.rad(vFov/2))*2

            rotatedFw:Normalize()

            tracecfg.start = lampPos
            tracecfg.endpos = lampPos + rotatedFw * farz
            tracecfg.filter = self

            local tr = util.TraceLine(tracecfg)

            local dot = rotatedFw:Dot(lampForward)

            local dis = tr.StartPos:Distance(tr.HitPos) * dot
            local nrm = tr.HitNormal

            nrm.x = math.Round(nrm.x, 2)
            nrm.y = math.Round(nrm.y, 2)
            nrm.z = math.Round(nrm.z, 2)

            depthTbl[id] = dis
            normalTbl[id] = nrm

            mindepth = math.min(mindepth, dis)
            maxdepth = math.max(maxdepth, dis)
            totaldepth = totaldepth + dis

            if normal and normal ~= nrm then isFlat = false end
            normal = normal or nrm

            if allHit and !tr.Hit then allHit = false end
        end
    end

    local avgdepth = totaldepth / (ResX * ResY)

    for id = 1, ResX * ResY do
        local dis = depthTbl[id]
        local nrm = normalTbl[id]

        if math.abs(dis - avgdepth) / avgdepth < 0.1 then
            filteredMin = math.min(filteredMin, dis)
            filteredMax = math.max(filteredMax, dis)

            if filteredNormal and filteredNormal ~= nrm then
                filteredIsFlat = false
            end
            filteredNormal = filteredNormal or nrm
        end
    end

    return mindepth, maxdepth, avgdepth, isFlat, (isFlat and normal), filteredMin, filteredMax, filteredIsFlat, (filteredIsFlat and filteredNormal), allHit
end

--

function ENT:GetRandomPointInFrustum(pow)
    local fov = self:GetFOV()
    local farz = self:GetZFar()

    local aspectRatio = 16 / 9
    local vFov = math.deg( 2 * math.atan(math.tan(math.rad(fov) / 2) / aspectRatio) )

    local cfg = self:CreatedByMap() and self.ProjectorConfigMap or self.ProjectorConfig

    local lampPos = self:LocalToWorld(cfg.offset)
    local lampAng = self:LocalToWorldAngles(cfg.angle)

    local lampForward = lampAng:Forward()

    local lampUp = lampAng:Up()
    local lampRight = lampAng:Right()

    local cx = math.Rand(-1, 1)
    local cy = math.Rand(-1, 1)
    
    local rotatedFw = lampForward + lampRight * cx * math.tan(math.rad(fov/2)) + lampUp * cy * math.tan(math.rad(vFov/2))

    rotatedFw:Normalize()

    tracecfg.start = lampPos
    tracecfg.endpos = lampPos + rotatedFw * farz
    tracecfg.filter = self

    local tr = util.TraceLine(tracecfg)

    return LerpVector(math.random() ^ (pow or 1), tr.StartPos, tr.HitPos)
end

--

function debugoverlay.Frustum(pos, angles, fov, znear, zfar, aspect, duration, color, ignoreZ)
    color = color or color_white

    local tanFov = math.tan(math.rad(fov / 2)) / 2

    -- Вычисляем размеры ближней и дальней плоскости
    local nh = znear * tanFov
    local nw = nh * aspect
    local fh = zfar * tanFov
    local fw = fh * aspect

    -- Получаем оси направления
    local forward = angles:Forward()
    local right = angles:Right()
    local up = angles:Up()

    -- Центры ближней и дальней плоскостей
    local nc = pos + forward * znear
    local fc = pos + forward * zfar

    -- Углы ближней плоскости
    local ntl = nc + up * nh - right * nw
    local ntr = nc + up * nh + right * nw
    local nbl = nc - up * nh - right * nw
    local nbr = nc - up * nh + right * nw

    -- Углы дальней плоскости
    local ftl = fc + up * fh - right * fw
    local ftr = fc + up * fh + right * fw
    local fbl = fc - up * fh - right * fw
    local fbr = fc - up * fh + right * fw

    -- Рисуем линии между углами
    local points = {
        {ntl, ntr}, {ntr, nbr}, {nbr, nbl}, {nbl, ntl}, -- Near plane
        {ftl, ftr}, {ftr, fbr}, {fbr, fbl}, {fbl, ftl}, -- Far plane
        {ntl, ftl}, {ntr, ftr}, {nbl, fbl}, {nbr, fbr}, -- Sides
    }

    for _, pair in ipairs(points) do
        debugoverlay.Line(pair[1], pair[2], duration, color, ignoreZ)
    end
end
