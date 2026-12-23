-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/cl_meadow.lua









local FW = ForestWorks
local V = FW.Visual

FW.Meadow = FW.Meadow or {}
local M = FW.Meadow

local quality = CreateClientConVar("fw_quality", "2", true, false, "ForestWorks : 2 tout, 1 sans animation, 0 le plus léger", 0, 2)

function FW.Quality()
	return math.Clamp(quality:GetInt(), 0, 2)
end

local HALF = 240
local PIVOT = 3
local KEYS = { "PlanterSwardA", "PlanterSwardB", "PlanterSwardC", "PlanterSwardD" }
local CENTERS = { { 60, 60 }, { 180, 60 }, { 60, 180 }, { 180, 180 } }
local LAMPS = { Vector(229.1, 229.1, 29), Vector(-229.1, -229.1, 29) }
local LAMP_COLOR = Color(255, 190, 110)
local GLOW = Material("sprites/light_glow02_add")
local WING = Material("forestworks/fx/butterfly.png", "smooth mips nocull")

local shear = Matrix()




local function stateOf(ent, pos, angles)
	local s = ent.FWMeadow

	if not s or s.pos ~= pos or s.ang ~= angles then
		s = { pos = Vector(pos.x, pos.y, pos.z), ang = Angle(angles.p, angles.y, angles.r), cells = {}, people = {}, peopleAt = 0, light = 0.5, lightAt = 0, seed = ent:EntIndex() * 1.37 }

		for turn = 0, 3 do
			local a = math.rad(turn * 90)
			local c, n = math.cos(a), math.sin(a)

			for index, at in ipairs(CENTERS) do
				local _, cellAngles = LocalToWorld(vector_origin, Angle(0, turn * 90, 0), vector_origin, angles)
				local yaw = math.rad(cellAngles.y)

				s.cells[#s.cells + 1] = {
					key = KEYS[index], ang = cellAngles, cos = math.cos(yaw), sin = math.sin(yaw), x = 0, y = 0,
					center = LocalToWorld(Vector(at[1] * c - at[2] * n, at[1] * n + at[2] * c, PIVOT), angle_zero, pos, angles),
				}
			end
		end

		ent.FWMeadow = s
	end

	return s
end

local function lightOf(s, now)
	if now >= s.lightAt then
		s.lightAt = now + 1.5

		local light = render.GetLightColor(s.pos + Vector(0, 0, 40))
		s.light = (light.x + light.y + light.z) / 3
	end

	return s.light
end


local function peopleIn(s, now)
	if now >= s.peopleAt then
		s.peopleAt = now + 0.1
		s.people = {}

		for _, ply in ipairs(player.GetAll()) do
			local at = ply:GetPos()

			if ply:Alive() and math.abs(at.z - s.pos.z) < 60 and at:DistToSqr(s.pos) < 430 * 430 then s.people[#s.people + 1] = ply end
		end
	end

	return s.people
end




function M.Draw(ent, pos, angles)
	local cfg = FW.Config.Planter
	local eye = EyePos()
	local distance = eye:DistToSqr(pos)

	if cfg.Border ~= false then
		local border = V.Shared("PlanterBorder")
		if not border.emergency then V.Draw(border, pos, angles) end
	end

	local level = FW.Quality()
	local near = cfg.GrassNear or 900

	if level == 0 or distance > near * near then
		local far = V.Shared("PlanterFar")
		if not far.emergency and distance < (cfg.GrassFar or 3200) ^ 2 then V.Draw(far, pos, angles) end

		return
	end

	local s = stateOf(ent, pos, angles)
	local now = CurTime()
	local forward = EyeAngles():Forward()
	local animated = level == 2
	local people = animated and peopleIn(s, now)
	local ease = math.min(1, FrameTime() * 5)

	render.SetColorModulation(1, 1, 1)

	for _, cell in ipairs(s.cells) do
		local center = cell.center


		if (center - eye):Dot(forward) > -95 then
			local piece = V.Shared(cell.key).pieces[1]
			local cs = piece and piece.cs

			if IsValid(cs) then
				local kx, ky = 0, 0

				if animated then

					local wave = now * 1.35 - (center.x * 0.8 + center.y * 0.45) * 0.011
					local gust = 0.55 + 0.45 * math.sin(now * 0.31 + center.x * 0.004)
					local sway = (math.sin(wave) * 0.11 + math.sin(wave * 2.3 + 1.1) * 0.045) * gust + 0.05 * gust
					local tx, ty = sway, sway * 0.55 + math.sin(wave * 1.7) * 0.03


					for _, ply in ipairs(people) do
						if IsValid(ply) then
							local at = ply:GetPos()
							local dx, dy = center.x - at.x, center.y - at.y
							local far = math.sqrt(dx * dx + dy * dy)

							if far < 110 and far > 1 then
								local push = (1 - far / 110) * (0.10 + math.min(0.22, ply:GetVelocity():Length2D() / 900))

								tx, ty = tx + dx / far * push, ty + dy / far * push
							end
						end
					end

					cell.x, cell.y = Lerp(ease, cell.x, tx), Lerp(ease, cell.y, ty)

					kx = cell.x * cell.cos + cell.y * cell.sin
					ky = -cell.x * cell.sin + cell.y * cell.cos
				end

				shear:SetField(1, 3, kx)
				shear:SetField(1, 4, -kx * PIVOT)
				shear:SetField(2, 3, ky)
				shear:SetField(2, 4, -ky * PIVOT)
				cs:EnableMatrix("RenderMultiply", shear)
				piece.applied, piece.drawnAt = nil, nil

				cs:SetPos(pos)
				cs:SetAngles(cell.ang)
				cs:SetRenderOrigin(pos)
				cs:SetRenderAngles(cell.ang)
				cs:SetupBones()
				cs:DrawModel()
			end
		end
	end
end




local WINGS = { Color(255, 168, 60), Color(120, 176, 255), Color(255, 236, 120) }


local function butterflyAt(t)
	local cycle = t % 19
	local fly = math.floor(t / 19) * 15 + math.min(cycle, 15)
	local rest = cycle > 14 and math.min(1, (cycle - 14), (19 - cycle) / 0.6) or 0
	local x = math.sin(fly * 0.23) * 130 + math.sin(fly * 0.71 + 1) * 45
	local y = math.cos(fly * 0.19 + 2) * 130 + math.sin(fly * 0.83) * 45
	local z = 19 + math.sin(fly * 0.9) * 7 + math.sin(fly * 5.1) * 1.6

	return x, y, Lerp(rest, z, 9.5), rest
end

local function drawButterfly(s, index, now)
	local t = now + s.seed * 3 + index * 37
	local x, y, z, rest = butterflyAt(t)
	local x2, y2 = butterflyAt(t + 0.12)
	local at, frame = LocalToWorld(Vector(x, y, z), Angle(-18, math.deg(math.atan2(y2 - y, x2 - x)), 0), s.pos, s.ang)

	if rest > 0.5 then
		frame = s.restAng and s.restAng[index] or frame
		s.restAng = s.restAng or {}
		s.restAng[index] = frame
	elseif s.restAng then
		s.restAng[index] = nil
	end


	local flap = rest > 0.5 and 0.75 + 0.55 * math.sin(t * 2.2) or 0.15 + 1.05 * math.abs(math.sin(t * 12))
	local f, r, u = frame:Forward(), frame:Right(), frame:Up()
	local size = 2.7
	local light = math.Clamp(s.light * 1.6 + 0.3, 0.3, 1)
	local base = WINGS[(index + math.floor(s.seed)) % #WINGS + 1]
	local color = Color(base.r * light, base.g * light, base.b * light)

	for side = -1, 1, 2 do
		local out = (r * side * math.cos(flap) + u * math.sin(flap)) * size

		render.DrawQuad(at + f * size * 0.5, at + f * size * 0.5 + out, at - f * size * 0.5 + out, at - f * size * 0.5, color)
	end
end

function M.DrawAlive(ent)
	if not ent.Grass then return end

	local pos, angles = ent:GetPos(), ent:GetAngles()
	local distance = EyePos():DistToSqr(pos)
	if distance > 1400 * 1400 or FW.Quality() == 0 then return end

	local s = stateOf(ent, pos, angles)
	local now = CurTime()
	local light = lightOf(s, now)
	local night = math.Clamp((0.22 - light) / 0.14, 0, 1)
	local cfg = FW.Config.Planter

	if cfg.Border ~= false and night > 0 then
		render.SetMaterial(GLOW)

		for index, spot in ipairs(LAMPS) do
			local at = LocalToWorld(spot, angle_zero, pos, angles)
			local flicker = night * (0.9 + 0.1 * math.sin(now * 11 + index * 2) * math.sin(now * 5.3 + index))

			render.DrawSprite(at, 30 * flicker, 30 * flicker, Color(255, 180, 95, 120 * flicker))
			render.DrawSprite(at, 9, 9, Color(255, 226, 170, 220 * flicker))

			if FW.Quality() == 2 and EyePos():DistToSqr(at) < 650 * 650 then
				local glow = DynamicLight(ent:EntIndex() + 16384 * index)

				if glow then
					glow.pos = at
					glow.r, glow.g, glow.b = LAMP_COLOR.r, LAMP_COLOR.g, LAMP_COLOR.b
					glow.brightness = 1.3 * flicker
					glow.Decay = 400
					glow.Size = 190
					glow.DieTime = now + 0.25
				end
			end
		end
	end

	if cfg.Wildlife == false or FW.Quality() < 2 or distance > 800 * 800 then return end

	if night < 0.35 then
		render.SetMaterial(WING)

		for index = 1, 2 do drawButterfly(s, index, now) end
	else
		render.SetMaterial(GLOW)

		for index = 1, 6 do
			local t = now * 0.35 + index * 11.3 + s.seed
			local blink = math.max(0, math.sin(now * 1.3 + index * 2.1))

			if blink > 0.05 then
				local at = LocalToWorld(Vector(math.sin(t * 0.9) * 170 + math.sin(t * 2.3) * 30, math.cos(t * 0.7 + index) * 170, 14 + math.sin(t * 1.9) * 8), angle_zero, pos, angles)

				render.DrawSprite(at, 5 * blink + 1, 5 * blink + 1, Color(190, 255, 90, 190 * blink * night))
			end
		end
	end
end






M.Seen = M.Seen or setmetatable({}, { __mode = "k" })

function M.Tick(ent)
	M.Seen[ent] = CurTime()

	if FW.Quality() == 0 or EyePos():DistToSqr(ent:GetPos()) > 1000 * 1000 then return end

	ent.FWGrown = ent.FWGrown or {}

	for slot = 1, ent:SlotCount() do
		local state = ent:SlotState(slot)
		local species = ent["GetSpecies" .. slot](ent)
		local def = FW.SpeciesData(species)

		if def then
			local hole = ent:LocalToWorld(ent:SlotOffset(slot))

			if state == "tree" then

				if ent.FWGrown[slot] == "growing" then
					V.Leaves(hole + Vector(0, 0, (def.Height or 420) * 0.5), species, 26, 70)
				elseif FW.Quality() == 2 and math.random() < 0.28 then
					V.Leaves(hole + Vector(0, 0, (def.Height or 420) * 0.55), species, 1, 75)
				end
			end
		end

		ent.FWGrown[slot] = state
	end
end



local function plotUnder(pos)
	local now = CurTime()

	for ent, seen in pairs(M.Seen) do
		if not IsValid(ent) or now - seen > 2 then
			M.Seen[ent] = nil
		elseif ent.Grass then
			local at = ent:WorldToLocal(pos)

			if math.abs(at.x) < HALF and math.abs(at.y) < HALF and math.abs(at.z) < 40 then return ent end
		end
	end
end

M.PlotUnder = plotUnder

hook.Add("PlayerFootstep", "ForestWorks.Meadow", function(ply, pos)
	if FW.Quality() == 0 or EyePos():DistToSqr(pos) > 700 * 700 or not plotUnder(pos) then return end


	ply:EmitSound("player/footsteps/grass" .. math.random(1, 4) .. ".wav", 55, math.random(96, 110), 0.35)
	if FW.Quality() == 2 then V.Leaves(pos + Vector(0, 0, 5), "poplar", 2, 4) end
end)

