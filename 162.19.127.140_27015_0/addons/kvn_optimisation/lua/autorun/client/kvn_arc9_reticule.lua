-- oink.industries
-- lua source: addons/kvn_optimisation/lua/autorun/client/kvn_arc9_reticule.lua











if SERVER then
	AddCSLuaFile()
	return
end

KAVEN_CORRECTIFS = KAVEN_CORRECTIFS or {}
local K = KAVEN_CORRECTIFS
K.client = K.client or {}

local function note(nom, ok, detail)
	K.client[nom] = { ok = ok, detail = detail }
end

local function empreinte(fn, fichier, debut, fin)
	if not isfunction(fn) then return false end
	local i = debug.getinfo(fn, "S")
	return i ~= nil and string.EndsWith(i.short_src or "", fichier) and i.linedefined == debut and i.lastlinedefined == fin
end

local sin, cos, rad = math.sin, math.cos, math.rad

local function axes(a, F, R, U)
	local p, y, r = a:Unpack()
	p, y = rad(p), rad(y)
	local sp, cp, sy, cy = sin(p), cos(p), sin(y), cos(y)
	if F then F:SetUnpacked(cp * cy, cp * sy, -sp) end
	if R or U then
		r = rad(r)
		local sr, cr = sin(r), cos(r)
		if R then R:SetUnpacked(-sr * sp * cy + cr * sy, -sr * sp * sy - cr * cy, -sr * cp) end
		if U then U:SetUnpacked(cr * sp * cy + sr * sy, cr * sp * sy - sr * cy, cr * cp) end
	end
end
local csF, csU, csFin, csLool = Vector(), Vector(), Vector(), Vector()

if not ARC9 then return end


local arc9_crosshair_force = GetConVar("arc9_crosshair_force")
local arc9_cross_enable = GetConVar("arc9_cross_enable")
local arc9_crosshair_static = GetConVar("arc9_crosshair_static")
local arc9_cross_size_mult = GetConVar("arc9_cross_size_mult")
local arc9_cross_size_dot = GetConVar("arc9_cross_size_dot")
local arc9_cross_size_prong = GetConVar("arc9_cross_size_prong")
local arc9_cross_r = GetConVar("arc9_cross_r")
local arc9_cross_g = GetConVar("arc9_cross_g")
local arc9_cross_b = GetConVar("arc9_cross_b")
local arc9_cross_a = GetConVar("arc9_cross_a")
local arc9_dev_crosshair = GetConVar("arc9_dev_crosshair")
local arc9_crosshair_peek = GetConVar("arc9_crosshair_peek")
local arc9_crosshair_sgstyle = GetConVar("arc9_cross_sgstyle")
local function drawshadowrect(x, y, w, h, col)
    surface.SetDrawColor(col)
    surface.DrawRect(x, y, w, h)
    surface.SetDrawColor(0, 0, 0, col.a * 100 / 150)
    surface.DrawOutlinedRect(x - 1, y - 1, w + 2, h + 2)
end

local lastgap = 0
local lasthelperalpha = 0

local lerp = Lerp

local ARC9ScreenScale = ARC9.ScreenScale
local arc9_crosshair_target = GetConVar("arc9_crosshair_target")
local sgcircle = Material("arc9/circlehollow.png", "mips smooth")
local sgcirclethick = Material("arc9/circlehollowsmall.png", "mips smooth")
local sgcirclethin = Material("arc9/circlehollowbig.png", "mips smooth")
local sgcircleprong = Material("arc9/circleprong.png", "mips smooth")
local sharemat = Material("arc9/ui/share.png", "mips smooth")


local function reticule(self, x, y)
    if !arc9_cross_enable:GetBool() then return end

    if self:GetInspecting() then lasthelperalpha = 0 return true end

    local scrw, scrh = ScrW(), ScrH()
    local owner = self:GetOwner()

    local staticcs = arc9_crosshair_static:GetBool()

    if staticcs then
        x = scrw / 2
        y = scrh / 2
    else
        local sp, sa = self:GetShootPos()

        axes(sa, csF, nil, nil)
        local spx, spy, spz = sp:Unpack()
        local fx, fy, fz = csF:Unpack()
        csFin:SetUnpacked(spx + fx * 9000, spy + fy * 9000, spz + fz * 9000)
        local endpos = csFin
        local toscreen = endpos:ToScreen()

        if ARC9.ShouldThirdPerson() then
            local tr = util.TraceLine({
                start = sp,
                endpos = endpos,
                mask = MASK_SHOT,
                filter = owner
            })

            toscreen = tr.HitPos:ToScreen()
        end

        x, y = toscreen.x, toscreen.y
    end

    local m = arc9_cross_size_mult:GetFloat()
    local sizeprong = arc9_cross_size_prong:GetFloat()

    local dotsize = ARC9ScreenScale(1) * m * arc9_cross_size_dot:GetFloat()
    local prong = ARC9ScreenScale(4) * m * sizeprong
    local minigap = ARC9ScreenScale(2) * m
    local miniprong_1 = ARC9ScreenScale(4) * m * sizeprong
    local miniprong_2 = ARC9ScreenScale(2) * m * sizeprong
    local gap = 0
    local staticgap = ARC9ScreenScale(4)
    local hidedot = self:GetProcessedValue("CrosshairHideDot", true)







    if owner.ARC9_AATarget != nil and arc9_crosshair_target:GetBool() then
        col = Color(255,0,0,255)
    else
        col = Color(255, 255, 255, 255)
        col.r = arc9_cross_r:GetFloat()
        col.g = arc9_cross_g:GetFloat()
        col.b = arc9_cross_b:GetFloat()
        col.a =  arc9_cross_a:GetFloat()
    end


    local d = self:GetSightDelta()

    prong = lerp(d, prong, ARC9ScreenScale(6))
    gap = lerp(d, gap, 0)
    minigap = lerp(d, minigap, ARC9ScreenScale(1))
    miniprong_1 = lerp(d, miniprong_1, ARC9ScreenScale(3))
    miniprong_2 = lerp(d, miniprong_2, ARC9ScreenScale(1))

    local helpertarget = 0

    col.a = lasthelperalpha * col.a

    if owner:IsAdmin() and arc9_dev_crosshair:GetBool() then
        self:DevStuffCrosshair()
        return true
    end

    if !self:ShouldDrawCrosshair() then






        lasthelperalpha = math.Approach(lasthelperalpha, helpertarget, FrameTime() / 0.1)

        if !hidedot then drawshadowrect(x - (dotsize / 2), y - (dotsize / 2), dotsize, dotsize, col) end

        return true
    else
        helpertarget = 1

        lasthelperalpha = math.Approach(lasthelperalpha, helpertarget, FrameTime() / 0.1)
    end

    local mode = self:GetCurrentFiremode()
    local shoottimegap = 0

    if !self:GetProcessedValue("NoCrosshairShootTimeGap") then
        math.Clamp((self:GetNextPrimaryFire() - CurTime()) / (60 / (self:GetProcessedValue("RPM", true) * 0.1)), 0, 1)
        shoottimegap = math.ease.OutCirc(shoottimegap)
    end


    if staticcs then shoottimegap = 0 end

    local spread = self:GetProcessedValue("Spread")
    if self:GetProcessedValue("UseDispersion") then
        spread = spread + self:GetProcessedValue("DispersionSpread")
    end

    cam.Start3D()
        local ea = EyeAngles()
        axes(ea, csF, nil, csU)
        local ex, ey, ez = EyePos():Unpack()
        local fx, fy, fz = csF:Unpack()
        local ux, uy, uz = csU:Unpack()
        csLool:SetUnpacked(ex + fx + spread * ux, ey + fy + spread * uy, ez + fz + spread * uz)
        local lool = csLool:ToScreen()
    cam.End3D()

    local gau = 0
    gau = ( (scrh / 2) - lool.y )

    gap = gap + gau

    gap = math.max(ARC9ScreenScale(4), gap)
    gap = gap + (shoottimegap * ARC9ScreenScale(8))

    lastgap = lerp(0.5, gap, lastgap)

    gap = lastgap

    if !hidedot then drawshadowrect(x - (dotsize / 2), y - (dotsize / 2), dotsize, dotsize, col) end

    if self:GetSprintAmount() > 0 then return true end
    if self:GetReloading() then return true end

    local forcestd = self:GetProcessedValue("ForceStandardCrosshair", true)

    if self:GetProcessedValue("CustomCrosshair", true) then
        surface.SetDrawColor(col)

        surface.SetMaterial( self:GetProcessedValue("CustomCrosshairMaterial", true) or sharemat )

        local size = self:GetProcessedValue("CustomCrosshairSize", true) or 100

        if self:GetProcessedValue("CustomCrosshairSingle", true) then
            surface.DrawTexturedRectRotated(x, y, (dotsize + gap) + size, (dotsize + gap) + size, 0)
        else
            surface.DrawTexturedRectRotated(x - (dotsize / 2) - gap - ARC9.ScreenScale(11), y - (dotsize / 2), size, size, 0)
            surface.DrawTexturedRectRotated(x - (dotsize / 2) + gap + ARC9.ScreenScale(11), y - (dotsize / 2), size, size, 180)

            surface.DrawTexturedRectRotated(x - (dotsize / 2), y - (dotsize / 2) - gap - prong - ARC9.ScreenScale(7), size, size, -90)
            surface.DrawTexturedRectRotated(x - (dotsize / 2), y + (dotsize / 2) + gap + ARC9.ScreenScale(10), size, size, 90)
        end
    elseif self:GetProcessedValue("MissileCrosshair", true) then














        drawshadowrect(x - gap * 2.75 - (dotsize / 2), y - gap * 2.75 - (dotsize / 2), dotsize, dotsize, col)
        drawshadowrect(x + gap * 2.75 - (dotsize / 2), y - gap * 2.75 - (dotsize / 2), dotsize, dotsize, col)
        drawshadowrect(x - gap * 2.75 - (dotsize / 2), y + gap * 2.75 - (dotsize / 2), dotsize, dotsize, col)
        drawshadowrect(x + gap * 2.75 - (dotsize / 2), y + gap * 2.75 - (dotsize / 2), dotsize, dotsize, col)

        drawshadowrect(x - gap * 2.75 - (dotsize / 2), y - gap * 2 - (dotsize / 2), dotsize, gap * 1, col)
        drawshadowrect(x + gap * 2.75 - (dotsize / 2), y - gap * 2 - (dotsize / 2), dotsize, gap * 1, col)

        drawshadowrect(x - gap * 2.75 - (dotsize / 2), y - gap * -1 - (dotsize / 2), dotsize, gap * 1, col)
        drawshadowrect(x + gap * 2.75 - (dotsize / 2), y - gap * -1 - (dotsize / 2), dotsize, gap * 1, col)

        drawshadowrect(x - gap * 2 - (dotsize / 2), y - gap * 2.75 - (dotsize / 2), gap * 1, dotsize, col)
        drawshadowrect(x - gap * 2 - (dotsize / 2), y + gap * 2.75 - (dotsize / 2), gap * 1, dotsize, col)

        drawshadowrect(x - gap * -1 - (dotsize / 2), y - gap * 2.75 - (dotsize / 2), gap * 1, dotsize, col)
        drawshadowrect(x - gap * -1 - (dotsize / 2), y + gap * 2.75 - (dotsize / 2), gap * 1, dotsize, col)
    elseif (self:GetProcessedValue("ShootEnt", true) or self:GetProcessedValue("LauncherCrosshair", true)) and !forcestd then
        if mode > 1 then
            drawshadowrect(x - (dotsize / 2) - gap - miniprong_2, y - (dotsize / 2), miniprong_2, dotsize, col)
            drawshadowrect(x - (dotsize / 2) - gap - miniprong_2 - minigap - miniprong_1, y - (dotsize / 2), miniprong_1, dotsize, col)

            drawshadowrect(x - (dotsize / 2) + gap, y - (dotsize / 2), miniprong_2, dotsize, col)
            drawshadowrect(x - (dotsize / 2) + gap + miniprong_2 + minigap, y - (dotsize / 2), miniprong_1, dotsize, col)

            if mode > 2 then
                drawshadowrect(x - (dotsize / 2), y - (dotsize / 2) - gap - miniprong_2, dotsize, miniprong_2, col)
                drawshadowrect(x - (dotsize / 2), y - (dotsize / 2) - gap - miniprong_2 - minigap - miniprong_1, dotsize, miniprong_1, col)
            end
        elseif mode < 0 then

            drawshadowrect(x - (dotsize / 2), y - (dotsize / 2) - gap - prong, dotsize, prong, col)
        else
            drawshadowrect(x - (dotsize / 2) - gap - prong, y - (dotsize / 2), prong, dotsize, col)
            drawshadowrect(x - (dotsize / 2) + gap, y - (dotsize / 2), prong, dotsize, col)
        end




        drawshadowrect(x - (dotsize / 2) - (minigap * 5), y - (dotsize / 2) + gap + (staticgap * 1), dotsize, dotsize, col)
        drawshadowrect(x - (dotsize / 2) + (minigap * 5), y - (dotsize / 2) + gap + (staticgap * 1), dotsize, dotsize, col)

        drawshadowrect(x - (dotsize / 2) - (minigap * 4), y - (dotsize / 2) + gap + (staticgap * 2.5), dotsize, dotsize, col)
        drawshadowrect(x - (dotsize / 2) + (minigap * 4), y - (dotsize / 2) + gap + (staticgap * 2.5), dotsize, dotsize, col)

        drawshadowrect(x - (dotsize / 2) - (minigap * 3), y - (dotsize / 2) + gap + (staticgap * 4), dotsize, dotsize, col)
        drawshadowrect(x - (dotsize / 2) + (minigap * 3), y - (dotsize / 2) + gap + (staticgap * 4), dotsize, dotsize, col)

        drawshadowrect(x - (dotsize / 2) - (minigap * 2), y - (dotsize / 2) + gap + (staticgap * 5.5), dotsize, dotsize, col)
        drawshadowrect(x - (dotsize / 2) + (minigap * 2), y - (dotsize / 2) + gap + (staticgap * 5.5), dotsize, dotsize, col)
    elseif self:GetProcessedValue("Num", true) > 1 and !forcestd then
        local style = arc9_crosshair_sgstyle:GetInt()

        if style == 4 or style == 5 then
            local dotcount = style == 5 and self:GetProcessedValue("Num", true) or 10

            for i = 1, dotcount do
                local rad = i * math.pi * 2 / dotcount
                rad = rad - (math.pi / 2) + math.pi / 2
                local cx = math.cos(rad)
                local cy = math.sin(rad)

                cx = cx * gap
                cy = cy * gap

                drawshadowrect(x + cx - (dotsize / 2), y + cy - (dotsize / 2), dotsize, dotsize, col)
            end
        elseif style == 3 or style == 2 then
            local size = gap - gap * 0.5 + 15

            surface.SetDrawColor(col)
            surface.SetMaterial(sgcircleprong)

            surface.DrawTexturedRectRotated(x - (dotsize / 2) - gap, y - (dotsize / 2) + 1, size, size, 0)
            surface.DrawTexturedRectRotated(x - (dotsize / 2) + 2 + gap, y - (dotsize / 2) + 1, size, size, 180)
            if style == 2 then
                surface.DrawTexturedRectRotated(x - (dotsize / 2) + 1, y - (dotsize / 2) - gap - 1 , size, size, -90)
                surface.DrawTexturedRectRotated(x - (dotsize / 2) + 1, y + (dotsize / 2) + gap , size, size, 90)
            end
        else
            surface.SetDrawColor(col)
            surface.SetMaterial((gap > 75 and sgcirclethin) or (gap < 30 and sgcirclethick) or sgcircle)
            surface.DrawTexturedRectRotated(x, y, (dotsize + gap) * 2, (dotsize + gap) * 2, 0)
        end




    else
        if mode > 1 then

            drawshadowrect(x - (dotsize / 2) - gap - miniprong_2, y - (dotsize / 2), miniprong_2, dotsize, col)
            drawshadowrect(x - (dotsize / 2) - gap - miniprong_2 - minigap - miniprong_1, y - (dotsize / 2), miniprong_1, dotsize, col)

            drawshadowrect(x + (dotsize / 2) + gap, y - (dotsize / 2), miniprong_2, dotsize, col)
            drawshadowrect(x + (dotsize / 2) + gap + miniprong_2 + minigap, y - (dotsize / 2), miniprong_1, dotsize, col)

            drawshadowrect(x - (dotsize / 2), y + (dotsize / 2) + gap, dotsize, miniprong_2, col)
            drawshadowrect(x - (dotsize / 2), y + (dotsize / 2) + gap + miniprong_2 + minigap, dotsize, miniprong_1, col)

            if mode > 2 then
                drawshadowrect(x - (dotsize / 2), y - (dotsize / 2) - gap - miniprong_2, dotsize, miniprong_2, col)
                drawshadowrect(x - (dotsize / 2), y - (dotsize / 2) - gap - miniprong_2 - minigap - miniprong_1, dotsize, miniprong_1, col)
            end
        elseif mode != 0 then
            drawshadowrect(x - (dotsize / 2) - gap - prong, y - (dotsize / 2), prong, dotsize, col)
            drawshadowrect(x + (dotsize / 2) + gap, y - (dotsize / 2), prong, dotsize, col)
            drawshadowrect(x - (dotsize / 2), y + (dotsize / 2) + gap, dotsize, prong, col)

            if mode < 0 then

                drawshadowrect(x - (dotsize / 2), y - (dotsize / 2) - gap - prong, dotsize, prong, col)
            end
        end
    end

    return true
end



local function appliquer()
	local base = weapons.GetStored("arc9_base")
	if not base then return note("p6_arc9_reticule", false, "ARC9 absent") end
	K.arc9VraiReticule = K.arc9VraiReticule or base.DoDrawCrosshair
	local vrai = K.arc9VraiReticule
	if not empreinte(vrai, "arc9_base/cl_hud.lua", 52, 336) then
		return note("p6_arc9_reticule", false, "DoDrawCrosshair different de la version lue")
	end
	for i = 1, 60 do
		local n, v = debug.getupvalue(vrai, i)
		if not n then break end
		if n == "lastgap" and isnumber(v) then lastgap = v end
		if n == "lasthelperalpha" and isnumber(v) then lasthelperalpha = v end
	end
	base.DoDrawCrosshair = reticule
	for _, e in ipairs(ents.GetAll()) do
		local t = e.ARC9 and e.IsWeapon and e:IsWeapon() and e:GetTable()
		if t then
			local f = rawget(t, "DoDrawCrosshair")
			if f == vrai then
				t.DoDrawCrosshair = reticule
			elseif f and rawget(t, "kvnGFReticule") then



				local tient = false
				for i = 1, 20 do
					local n, v = debug.getupvalue(f, i)
					if not n then break end
					if n == "origine" and v == vrai then tient = true end
				end
				if tient then
					t.DoDrawCrosshair = reticule
					t.kvnGFReticule = nil
				end
			end
		end
	end
	K.arc9Reticule = reticule
	note("p6_arc9_reticule", true, "reticule sans objets jetes (point vise et dispersion)")
end

if not KVN_RETICULE_SANS_POSE then
	hook.Add("InitPostEntity", "kvn_arc9_reticule", function() timer.Simple(1, appliquer) end)
	if IsValid(LocalPlayer()) then timer.Simple(0, appliquer) end
end

