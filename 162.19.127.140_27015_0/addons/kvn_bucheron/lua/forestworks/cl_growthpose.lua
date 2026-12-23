-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/cl_growthpose.lua










local FW = ForestWorks

FW.GrowthPose = FW.GrowthPose or {}
local G = FW.GrowthPose

local sin, cos, min, max, sqrt, floor = math.sin, math.cos, math.min, math.max, math.sqrt, math.floor

G.Sprout = 0.11
G.Young = 0.07

local function clamp(x, a, b) return x < a and a or x > b and b or x end
local function lerp(a, b, t) return a + (b - a) * t end

local function ease(x)
	x = clamp(x, 0, 1)

	return x * x * (3 - 2 * x)
end

local function span(t, a, b) return ease((t - a) / (b - a)) end

G.Span, G.Ease = span, ease

local function hash(a, b)
	local v = sin(a * 127.1 + b * 311.7) * 43758.5453

	return v - floor(v)
end


function G.TreePart(progress)
	return clamp((progress - G.Young) / (1 - G.Young), 0, 1)
end





function G.Trunk(u)
	local h = lerp(0.020, 1, ease(u ^ 0.92) * 0.62 + u * 0.38)
	local g = lerp(0.012, 1, u ^ 1.35)

	return h, g
end


function G.Born(u)
	return clamp((u - 0.02) / 0.60, 0, 1)
end


function G.Branch(u, f, index, pine)
	local born = clamp(0.02 + 0.60 * f + (hash(index, 3) - 0.5) * 0.03, 0.012, 0.64)
	local a = clamp((u - born) / (1 - born), 0, 1)
	if a <= 0 then return 0, 0, 0 end

	local h = G.Trunk(u)

	local bud = ease(a / 0.16)
	local long = pine and lerp(0.34, 1, a ^ 0.8) or lerp(0.20, 1, a ^ 0.9)
	local s = min(long, h * lerp(pine and 2.6 or 2.1, 1, u ^ 0.6)) * bud

	return s, ease(a ^ 1.15), a
end





function G.Where(u, f, adult, lowAdult, highAdult)
	local top = max(0.04, G.Born(u))
	local young = lerp(lerp(0.16, lowAdult, u), lerp(0.90, highAdult, u), clamp(f / max(top, f), 0, 1))

	return lerp(young, adult, span(u, 0.45, 1))
end


local function turned(ax, ay, az, angle, s)
	local c, n = cos(angle), sin(angle)
	local k = 1 - c

	return {
		X = { (c + ax * ax * k) * s, (ay * ax * k + az * n) * s, (az * ax * k - ay * n) * s },
		Y = { (ax * ay * k - az * n) * s, (c + ay * ay * k) * s, (az * ay * k + ax * n) * s },
		Z = { (ax * az * k + ay * n) * s, (ay * az * k - ax * n) * s, (c + az * az * k) * s },
	}
end





function G.Pose(rig, u, time, wind, seed)
	local h, g = G.Trunk(u)
	local calm = 1 - span(u, 0.94, 1)
	local supple = lerp(1, 0.22, ease(u)) * calm * (wind or 0)

	time = time + (seed or 0) * 1.7

	local sx = (sin(time * 1.15) * 0.030 + sin(time * 2.7 + 1) * 0.011) * supple
	local sy = (sin(time * 0.93 + 2) * 0.024 + sin(time * 2.2) * 0.009) * supple
	local out = { fwg_trunk = { X = { g, 0, 0 }, Y = { 0, g, 0 }, Z = { sx * h, sy * h, h }, P = { 0, 0, 0 } } }

	local first, crown = rig[1], rig[#rig]
	local trunkTop = rig.Pine and 460 or crown[4] / 0.93
	local lowAdult, highAdult = first[4] / trunkTop, rig[#rig - 1][4] / trunkTop

	for index, b in ipairs(rig) do
		local x, y, z = b[2], b[3], b[4]
		local dx, dy, dz, f = b[5], b[6], b[7], b[8]
		local where = z

		if b[1] == "fwg_top" then
			if rig.Pine then where = z * lerp(0.90, 1, u) end
		else where = G.Where(u, f, z / trunkTop, lowAdult, highAdult) * trunkTop
		end

		local k = where / max(1, z)
		local px, py, pz = x * g * k + where * sx * h, y * g * k + where * sy * h, where * h
		local m

		if b[1] == "fwg_top" then

			local s = min(lerp(0.10, 1, u ^ 0.9), h * lerp(rig.Pine and 1.25 or 2.0, 1, u))
			local roll = sin(time * 1.6 + 0.7) * 0.06 * supple

			m = turned(1, 0, 0, roll, s)
		else
			local s, open, a = G.Branch(u, f, index, rig.Pine)

			if s <= 0 then
				m = { X = { 0.001, 0, 0 }, Y = { 0, 0.001, 0 }, Z = { 0, 0, 0.001 } }
			else
				local flat = sqrt(dx * dx + dy * dy)

				if flat < 0.05 then

					local tight = lerp(0.55, 1, open)
					local tw = sin(time * 1.3 + index) * 0.02 * supple

					m = turned(0, 0, 1, (1 - open) * 0.5 + tw, s)
					for i = 1, 3 do m.X[i], m.Y[i] = m.X[i] * tight, m.Y[i] * tight end

					m.lift = (1 - open) * 0.45
				else

					local up = math.atan2(dz, flat)
					local close = (1.36 - up) * (1 - open) * 0.94
					local sway = sin(time * 1.9 + index * 1.3) * 0.05 * supple * (0.5 + 0.5 * open)


					local ax, ay = dy / flat, -dx / flat

					m = turned(ax, ay, 0, close + sway, s)
				end
			end
		end


		m.P = {
			px - (m.X[1] * x + m.Y[1] * y + m.Z[1] * z),
			py - (m.X[2] * x + m.Y[2] * y + m.Z[2] * z),
			pz - (m.X[3] * x + m.Y[3] * y + m.Z[3] * z),
		}

		out[b[1]] = m
	end

	return out
end






function G.Germ(progress)
	local v = clamp(progress / G.Sprout, 0, 1)

	return {
		soil = span(v, 0.02, 0.22) * (1 - span(v, 0.45, 0.95) * 0.7),
		crack = span(v, 0.16, 0.34),
		stem = span(v, 0.24, 0.80),
		hook = 1 - span(v, 0.42, 0.74),
		leaves = span(v, 0.58, 0.92),
		second = span(v, 0.74, 1),
		fade = 1 - span(progress, G.Sprout * 1.05, G.Sprout * 1.75),
		over = progress > G.Sprout * 1.75,
	}
end

