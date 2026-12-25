-- oink.industries
-- lua source: lua/entities/mediaplayer_projector/cl_util.lua
local color_red = Color(255, 0, 0)
local color_green = Color(0, 255, 0)
local color_blue = Color(0, 0, 255)

function ENT:IsPlayerPointingOnScreen(ply)
    local fov = self:GetFOV()
    local farz = self:GetZFar()

    local aspectRatio = 16 / 9
    local vFov = math.deg(2 * math.atan(math.tan(math.rad(fov) / 2) / aspectRatio))

    local tr = ply:GetEyeTrace()
    local hp = tr.HitPos

    local cfg = self:CreatedByMap() and self.ProjectorConfigMap or self.ProjectorConfig

    local lampPos = self:LocalToWorld(cfg.offset)
    local lampAng = self:LocalToWorldAngles(cfg.angle)

    local lampForward = lampAng:Forward()
    local lampRight = lampAng:Right()
    local lampUp = lampAng:Up()

    local dir = (hp - lampPos):GetNormalized()

    -- Углы между направлением и плоскостями
    local horiz = math.deg(math.atan2(dir:Dot(lampRight), dir:Dot(lampForward)))
    local vert  = math.deg(math.atan2(dir:Dot(lampUp),    dir:Dot(lampForward)))

    -- Проверка выхода за пределы поля зрения
    if math.abs(horiz) > fov / 2 or math.abs(vert) > vFov / 2 then
        return false
    end

    -- Проверка, не загораживает ли что-то проектор
    local tr1 = util.QuickTrace(hp, -dir * farz, player.GetAll())
    if tr1.Entity ~= self then return false end

    -- ⬇⬇⬇ ПРАВИЛЬНОЕ ПРЕОБРАЗОВАНИЕ УГЛОВ В КООРДИНАТЫ ⬇⬇⬇
    local tanHFOV = math.tan(math.rad(fov / 2))
    local tanVFOV = math.tan(math.rad(vFov / 2))

    -- Преобразуем углы обратно в тангенсы
    local x = math.tan(math.rad(horiz)) / tanHFOV
    local y = math.tan(math.rad(vert))  / tanVFOV

    -- Преобразуем [-1, 1] → [0, 1]
    local u = 0.5 + x / 2
    local v = 0.5 - y / 2

    if u < 0 or u > 1 or v < 0 or v > 1 then
        return false
    end

    return u, v
end


if CLIENT then
    hook.Add("GetMediaPlayer", "DMKMediaplayerProjector.GetMediaPlayer", function()
        local LP = LocalPlayer()
        for k, mp in pairs(MediaPlayer.List) do
            if (!mp.IsProjector) then continue end
            if mp.Entity:IsPlayerPointingOnScreen(LP) then return mp end
        end
    end)
end

// Screen Click Support

local MAX_SCREEN_DISTANCE = 1000

local function getProjectorScreenPos( ent )
    local x, y = ent:IsPlayerPointingOnScreen(LocalPlayer())
    return x, y
end

//Needs to steal this part of code to add projector screen support.

local function getScreenPos( ent, aimVector )
	local w, h, pos, ang = ent:GetMediaPlayerPosition()
	local eyePos = LocalPlayer():EyePos()

	if pos:Distance( eyePos ) > MAX_SCREEN_DISTANCE then
		return
	end

	local screenNormal = ang:Up()

	if screenNormal:Dot( aimVector ) > 0 then
		return -- prevent clicks from behind the screen
	end

	local hitPos = util.IntersectRayWithPlane(
		eyePos,
		aimVector,
		pos,
		screenNormal
	)

	if not hitPos then
		return
	end

	if MediaPlayer.DEBUG then
		debugoverlay.Cross( hitPos, 1, 60 )
	end

	local localPos = WorldToLocal( pos, ang, hitPos, ang )
	local x, y = -localPos.x, localPos.y

	if ( x < 0 or x > w ) or ( y < 0 or y > h ) then
		return -- out of screen bounds
	end

	return x / w, y / h
end

function MediaPlayer.DispatchScreenTrace( func, aimVector )
	if type(func) ~= "function" then return end
	if not aimVector then
		aimVector = LocalPlayer():GetAimVector()
	end

	for name, mp in pairs( MediaPlayer.List ) do
		local ent = mp.Entity
		if IsValid( mp ) and not ent:IsDormant() then

			local x, y = getScreenPos( ent, aimVector )

			if x and y then
				func(mp, x, y)
            elseif mp.IsProjector then
                x, y = getProjectorScreenPos( ent )
                if x and y then func(mp, x, y) end
			end
		end
	end
end

//Update Min And Max Depth
timer.Create("DMKMediaplayerProjector.UpdateMaxDepth", 0.25, 0, function()

    local cvar_ambient = DMKMediaplayerProjector.CVars.mediaplayer_projector_ambient:GetBool()
    local cvar_volumetric = DMKMediaplayerProjector.CVars.mediaplayer_projector_volumetric:GetBool()

    if !(cvar_ambient or cvar_volumetric) then return end

    for k, mp in pairs(MediaPlayer.List) do
        local ent = mp.Entity

        if !( mp.IsProjector and ent and IsValid(ent) ) then return end

        local surfdat = ent.ProjectorSurfaceData

        surfdat.MinDepth, surfdat.MaxDepth, surfdat.AvgDepth, surfdat.IsFlat, surfdat.Normal, surfdat.FilteredMin, surfdat.FilteredMax, surfdat.FilteredIsFlat, surfdat.FilteredNormal, surfdat.AllHit = ent:TraceScreenSurface(8, 4)

        local m_ambient = ent:GetEnableAmbient()
        local m_volumetric = ent:GetEnableVolumetric()
        
        if cvar_volumetric and m_volumetric then
            if math.abs( surfdat.MaxDepth - (ent.VolumetricZFar or 0) ) > 16 then
                ent.VolumetricZFar = surfdat.MaxDepth
                ent:UpdateVolumetricMesh()
            end
        end
    end
end)
