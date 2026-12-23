-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/cl_tier.lua







local FW = ForestWorks
local V = FW.Visual

FW.Tier = FW.Tier or {}
local T = FW.Tier

local GLOW = Material("sprites/light_glow02_add")
local BEAM = Material("effects/lamp_beam")
local FAR = 1800 * 1800
local NEAR = 900 * 900

T.Colors = { Color(255, 196, 120), Color(235, 245, 255), Color(255, 244, 220), Color(110, 225, 255), Color(255, 205, 110) }
T.BurstTime = 2.2

local function world(pos, angles, x, y, z) return (LocalToWorld(Vector(x, y, z), angle_zero, pos, angles)) end


local function watch(ent, level)
	if ent.FWTierSeen and level > ent.FWTierSeen then
		ent.FWTierAt = CurTime()

		local path = FW.Sound("LevelUp")
		if path then ent:EmitSound(path, 75, 92 + level * 5) end
	end

	ent.FWTierSeen = level
end


function T.Burst(ent)
	local t = ent.FWTierAt and (CurTime() - ent.FWTierAt) / T.BurstTime

	return t and t < 1 and t or nil
end




function T.Draw(ent, pos, angles, level, working)
	watch(ent, level)

	local kit = V.Shared("SawLineTier" .. level)


	if not kit.emergency then V.Draw(kit, pos, angles) end
	if level < 5 or EyePos():DistToSqr(pos) > NEAR then return end


	local gear = V.Shared("SawLineGear")
	if gear.emergency then return end

	ent.FWGear = ((ent.FWGear or 0) + (FW.Quality() > 0 and (working and 70 or 6) or 0) * math.min(FrameTime(), 0.1)) % 360

	V.Draw(gear, world(pos, angles, 63.6, -35, 74), select(2, LocalToWorld(vector_origin, Angle(ent.FWGear, 0, 0), vector_origin, angles)))
	V.Draw(gear, world(pos, angles, 82.0, -35, 75.5), select(2, LocalToWorld(vector_origin, Angle(9 - ent.FWGear, 0, 0), vector_origin, angles)))
end




local FLOODS = { { -62, -34 }, { -30, -34 }, { -46, 38 }, { 30, -40 }, { 64, -40 }, { 30, 42 } }
local CHANDELIERS = { -118, 20, 128 }

local function dynamic(ent, key, at, color, brightness, size)
	local light = DynamicLight(ent:EntIndex() + key)

	if light then
		light.pos = at
		light.r, light.g, light.b = color.r, color.g, color.b
		light.brightness = brightness
		light.Decay = 500
		light.Size = size
		light.DieTime = CurTime() + 0.2
	end
end


local function chase(pos, angles, x0, x1, y, z, color, count, speed, size)
	local now = RealTime() * speed

	for k = 0, count - 1 do
		local u = (now + k / count) % 1
		local fade = math.sin(u * math.pi)

		render.DrawSprite(world(pos, angles, x0 + (x1 - x0) * u, y, z), size, size, ColorAlpha(color, 210 * fade))
	end
end

local lit = {}

lit[1] = function(ent, pos, angles, working, color, level)

	local noise = math.sin(RealTime() * 31) * math.sin(RealTime() * 7.3) + math.sin(RealTime() * 2.1)
	local on = noise > (working and 0.1 or -0.6) and 1 or 0.25
	local at = world(pos, angles, 6, 0, 67.4)

	render.DrawSprite(at, 22 * on, 22 * on, ColorAlpha(color, 170 * on))
	render.DrawSprite(at, 6, 6, ColorAlpha(color, 230 * on))
	if working and level == 2 and on == 1 then dynamic(ent, 20000, at, color, 0.7, 120) end
end

lit[2] = function(ent, pos, angles, working, color)
	for x = 62, 88, 13 do render.DrawSprite(world(pos, angles, x, -6, 93), 15, 8, ColorAlpha(color, working and 120 or 60)) end
end

lit[3] = function(ent, pos, angles, working, color, level)
	for _, p in ipairs(FLOODS) do
		local at = world(pos, angles, p[1], p[2], 92.4)

		render.DrawSprite(at, 20, 20, ColorAlpha(color, working and 190 or 70))
	end

	if not working then return end

	render.SetMaterial(BEAM)
	for _, p in ipairs(FLOODS) do render.DrawBeam(world(pos, angles, p[1], p[2], 92), world(pos, angles, p[1], p[2] * 0.5, 36), 34, 0, 0.98, ColorAlpha(color, 16)) end
	render.SetMaterial(GLOW)

	if level == 2 then dynamic(ent, 20000, world(pos, angles, -46, 0, 78), color, 1.2, 260) end
end

lit[4] = function(ent, pos, angles, working, color, level)
	for s = -1, 1, 2 do
		for x = -140, 140, 35 do render.DrawSprite(world(pos, angles, x, s * 46.8, 18.6), 16, 5, ColorAlpha(color, working and 90 or 40)) end
		if working and level == 2 then chase(pos, angles, -150, 146, s * 46.9, 18.6, color_white, 5, 0.35, 11) end
	end

	for y = -30, 42, 36 do render.DrawSprite(world(pos, angles, -47, y, 102.4), 40, 9, Color(235, 245, 255, working and 120 or 50)) end
	if working and level == 2 then
		dynamic(ent, 20000, world(pos, angles, -46, 0, 80), color_white, 1.1, 240)
		dynamic(ent, 24000, world(pos, angles, 30, -64, 12), color, 1.1, 200)
	end
end

lit[5] = function(ent, pos, angles, working, color, level)
	local breathe = 0.75 + 0.25 * math.sin(RealTime() * 1.6)

	for s = -1, 1, 2 do
		for x = -150, 150, 30 do render.DrawSprite(world(pos, angles, x, s * 58.8, 1), 18, 6, ColorAlpha(color, (working and 110 or 60) * breathe)) end
		for _, x in ipairs({ -156, -84, -10, 50, 100, 156 }) do render.DrawSprite(world(pos, angles, x, s * 66.8, 42), 7, 60, ColorAlpha(color, 46 * breathe)) end
		if level == 2 then chase(pos, angles, -156, 156, s * 59, 1.2, color, working and 8 or 3, working and 0.4 or 0.12, 12) end
	end

	for _, x in ipairs(CHANDELIERS) do
		local at = world(pos, angles, x, 0, 104)

		render.DrawSprite(at, 46 * breathe, 30 * breathe, ColorAlpha(color, 120))

		for k = 0, 7 do
			local a = k / 8 * math.pi * 2
			local twinkle = 0.7 + 0.3 * math.sin(RealTime() * 5 + k * 1.9 + x)

			render.DrawSprite(world(pos, angles, x + math.cos(a) * 6, math.sin(a) * 6, 103.6), 5 * twinkle, 5 * twinkle, ColorAlpha(color, 220))
		end
	end

	if level == 2 then

		for k = 1, 5 do
			local slot = math.floor(RealTime() * 0.7 + k * 0.37)
			local u = (RealTime() * 0.7 + k * 0.37) % 1
			local x = (slot * 73.1 + k * 61) % 312 - 156
			local a = (slot * 2.399 + k) % math.pi
			local size = math.sin(u * math.pi) * 9

			if size > 0.4 then render.DrawSprite(world(pos, angles, x, math.cos(a) * 65, 84 + math.sin(a) * 28), size, size, Color(255, 240, 200, 230)) end
		end

		dynamic(ent, 20000, world(pos, angles, -60, 0, 92), color, 1.1, 280)
		dynamic(ent, 24000, world(pos, angles, 80, 0, 92), color, 1.1, 280)
	end
end

function T.DrawTranslucent(ent, pos, angles, level, working)
	local distance = EyePos():DistToSqr(pos)
	if distance > FAR then return end

	local glass = level >= 4 and V.Shared("SawLineGlass" .. level)
	if glass and not glass.emergency then V.Draw(glass, pos, angles) end

	local quality = FW.Quality()
	if quality == 0 then return end

	render.SetMaterial(GLOW)
	if lit[level] then lit[level](ent, pos, angles, working, T.Colors[level], distance < NEAR and quality or 1) end


end




function T.Tick(ent, level, working)
	if FW.Quality() == 0 or EyePos():DistToSqr(ent:GetPos()) > NEAR then return end

	local now = CurTime()

	if level == 1 and working and now >= (ent.FWTierNext or 0) then

		ent.FWTierNext = now + math.Rand(0.25, 0.9)

		V.Dust(ent:LocalToWorld(Vector(56, 26, 90)), 3, 8, { 46, 42, 40 })
		if math.random() < 0.5 then V.Dust(ent:LocalToWorld(Vector(-12, 30, 60)), 2, 6, { 60, 56, 52 }) end

		if math.random() < 0.6 then
			local data = EffectData()

			data:SetOrigin(ent:LocalToWorld(Vector(math.Rand(40, 92), -28, math.Rand(38, 60))))
			data:SetNormal(-ent:GetRight() * -1)
			data:SetMagnitude(1)
			data:SetScale(1)
			data:SetRadius(1)
			util.Effect("Sparks", data)
		end

		if math.random() < 0.18 then ent:EmitSound("physics/metal/metal_box_impact_soft" .. math.random(1, 3) .. ".wav", 58, math.random(80, 110), 0.35) end
	end
end

