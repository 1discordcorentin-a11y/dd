-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/cl_plantpose.lua








local FW = ForestWorks
local P = FW.CarryPose

local add, sub, mul, mad, dot, cross, len, norm, lerp = P.add, P.sub, P.mul, P.mad, P.dot, P.cross, P.len, P.norm, P.lerp
local mulM, spin, blend, span, clamp = P.mulM, P.spin, P.blend, P.span, P.clamp
local sin, pi, min, max = math.sin, math.pi, math.min, math.max

P.Plant = {
	Kneel = 0.62, DigA = 0.84, PullA = 1.10, DigB = 1.34, PullB = 1.62,
	Fetch = 1.92, Hold = 2.30, Drop = 2.52, Cover = 3.02, PatA = 3.30, PatB = 3.56, Rise = 3.66, Done = 4.20,
}

local T = P.Plant


local function hand(tip, finger, palm, grip)
	local x = norm(finger)
	local y = mul(palm, -1)

	y = norm(mad(y, x, -dot(y, x)))

	return { X = x, Y = y, Z = cross(x, y), P = mad(tip, x, -6.9), grip = grip or 0.2 }
end





local DOWN, FORE = { 0.78, -0.10, -0.60 }, { 0.92, -0.28, -0.28 }
local LEFT = {
	{ 0.10, { -30, 13, -2 }, { 0.9, -0.1, -0.4 }, { 0, -0.2, -1 }, 0.15 },
	{ T.Kneel, { 1, 5.4, 4.0 }, { 0.80, -0.16, -0.56 }, { -0.56, -0.10, -0.82 }, 0.10 },
	{ T.DigA, { 3.6, 4.2, -0.7 }, DOWN, { -0.60, -0.10, -0.78 }, 0.22 },
	{ T.PullA, { -5.6, 6.6, 1.2 }, { 0.66, -0.30, -0.68 }, { -0.60, -0.40, -0.70 }, 0.34 },
	{ T.PullA + 0.10, { -4.4, 6.0, 3.8 }, { 0.62, -0.20, -0.75 }, { -0.75, -0.2, -0.6 }, 0.15 },
	{ T.DigB, { 4.4, 3.4, -1.0 }, DOWN, { -0.60, -0.05, -0.78 }, 0.22 },
	{ T.PullB, { -5.8, 6.2, 1.4 }, { 0.66, -0.25, -0.70 }, { -0.60, -0.38, -0.70 }, 0.36 },
	{ T.Fetch, { -5.2, 7.6, 1.2 }, { 0.80, -0.34, -0.48 }, { -0.2, -0.45, -0.85 }, 0.12 },
	{ T.Drop, { -4.6, 7.2, 1.2 }, { 0.80, -0.36, -0.46 }, { -0.1, -0.6, -0.8 }, 0.12 },
	{ T.Drop + 0.16, { -7.6, 7.8, 1.4 }, { 0.66, -0.46, -0.58 }, { 0.55, -0.70, -0.40 }, 0.06 },
	{ T.Cover - 0.12, { 0.8, 3.0, 1.6 }, { 0.78, -0.46, -0.42 }, { 0.40, -0.72, -0.55 }, 0.10 },
	{ T.Cover + 0.08, { 2.0, 3.6, 4.8 }, FORE, { 0.05, -0.1, -1 }, 0.02 },
	{ T.PatA - 0.06, { 2.4, 3.3, 2.2 }, FORE, { 0.10, -0.05, -1 }, 0.0 },
	{ T.PatA + 0.10, { 2.4, 3.5, 4.8 }, FORE, { 0.05, -0.1, -1 }, 0.02 },
	{ T.PatB - 0.06, { 2.2, 3.3, 2.1 }, FORE, { 0.10, -0.05, -1 }, 0.0 },
	{ T.Rise + 0.04, { -2, 5.4, 6 }, { 0.8, -0.2, -0.5 }, { -0.1, -0.3, -1 }, 0.12 },
	{ T.Done - 0.10, { -30, 14, -2 }, { 0.9, -0.1, -0.4 }, { 0, -0.2, -1 }, 0.15 },
}


local SEED = {
	{ T.PullB + 0.14, { -16, -10, 2 }, { 0.7, 0.1, -0.7 }, { -0.1, 0.4, -0.9 }, 0.40 },
	{ T.Fetch, { -27, -13, -4 }, { 0.6, 0.2, -0.75 }, { 0.1, 0.6, -0.8 }, 0.62 },
	{ T.Hold, { -0.6, -0.8, 7.0 }, { 0.80, 0.34, -0.50 }, { -0.45, 0.10, -0.88 }, 0.62 },
	{ T.Drop, { 1.0, 0, 1.6 }, { 0.74, 0.28, -0.60 }, { -0.55, 0.10, -0.82 }, 0.62 },
	{ T.Drop + 0.10, { 0.2, -1.6, 3.4 }, { 0.76, 0.22, -0.60 }, { -0.50, 0.10, -0.85 }, 0.08 },
}

local function build(list, flip)
	local out = {}

	for _, k in ipairs(list) do
		local f = flip and -1 or 1
		local function m(v) return { v[1], v[2] * f, v[3] } end

		out[#out + 1] = { k[1], hand(m(k[2]), m(k[3]), m(k[4]), k[5]) }
	end

	return out
end

local function mix(a, b, t)
	local m = blend(a, b, t)

	return { X = m.X, Y = m.Y, Z = m.Z, P = m.P, grip = a.grip + (b.grip - a.grip) * t }
end

local function at(list, t)
	if t <= list[1][1] then return list[1][2] end

	for i = 1, #list - 1 do
		local a, b = list[i], list[i + 1]

		if t < b[1] then return mix(a[2], b[2], span(t, a[1], b[1])) end
	end

	return list[#list][2]
end

local KL, KR = build(LEFT, false), build(LEFT, true)
local KS = build(SEED, false)


function P.PlantHand(side, t)
	if side == "L" then return at(KL, t) end

	local base = at(KR, t)
	local first, last = SEED[1][1] - 0.14, SEED[#SEED][1]

	if t > first and t < last + 0.16 then
		local w = span(t, first, SEED[1][1]) * (1 - span(t, last, last + 0.16))

		return mix(base, at(KS, t), w)
	end

	return base
end


function P.PlantKneel(t)
	return span(t, 0, T.Kneel) * (1 - span(t, T.Rise, T.Done))
end


function P.PlantSeed(t)
	if t < T.Fetch + 0.06 or t > T.Cover - 0.14 then return end

	if t < T.Drop then
		local h = P.PlantHand("R", t)

		return add(add(h.P, mul(h.X, 6.6)), mul(h.Y, -1.5)), true
	end

	local from = P.PlantHand("R", T.Drop)
	local start = add(add(from.P, mul(from.X, 6.6)), mul(from.Y, -1.5))
	local k = clamp((t - T.Drop) / 0.14, 0, 1)

	return { start[1] * (1 - k) , start[2] * (1 - k), start[3] + (0.15 - start[3]) * k * k }, false
end


function P.PlantSoil(t)
	local pit = span(t, T.DigA, T.PullA) * 0.6 + span(t, T.DigB, T.PullB) * 0.4
	local pile = span(t, T.PullA - 0.12, T.PullA) * 0.55 + span(t, T.PullB - 0.12, T.PullB) * 0.45
	local back = span(t, T.Drop + 0.18, T.Cover)

	local press = 1 - 0.14 * span(t, T.PatA - 0.10, T.PatA - 0.04) - 0.16 * span(t, T.PatB - 0.10, T.PatB - 0.04)

	return { pit = pit * (1 - span(t, T.Drop + 0.24, T.Cover - 0.06)), pile = pile * (1 - back), mound = span(t, T.Drop + 0.26, T.Cover + 0.02) * 1.22 * press, back = back }
end





P.PlantEye = { -23, 0, 24 }

function P.PlantLook(t)
	local w = span(t, 0.02, T.Kneel + 0.02) * (1 - span(t, T.Rise, T.Done))

	local aside = span(t, T.PullB + 0.1, T.Fetch) * (1 - span(t, T.Fetch + 0.08, T.Hold))
	local dig = sin(clamp((t - T.Kneel) / 1.0, 0, 1) * 2 * pi * 2) * (t < T.PullB and 1 or 0)
	local pat = 0

	for _, p in ipairs({ T.PatA, T.PatB }) do pat = pat + max(0, 1 - math.abs(t - p + 0.05) / 0.09) end

	return w, aside, dig * 0.35 + pat * 0.9
end




function P.SolvePlant(t, hole, k, offsets)
	local out = {}

	for _, side in ipairs({ "L", "R" }) do
		local s = side == "L" and 1 or -1
		local h = P.PlantHand(side, t)

		local m = mulM({ X = hole.X, Y = hole.Y, Z = hole.Z, P = { hole.P[1], hole.P[2] * k, hole.P[3] * k } }, { X = h.X, Y = h.Y, Z = h.Z, P = mul(h.P, 0.5 + 0.5 * k) })

		m.P[1] = max(5, m.P[1])

		local shoulder = { -3, s * 9.5, -15 }
		local got = P.Arm(out, side, shoulder, m, norm({ -0.15, s * 0.95, -0.35 }), 11.69, 11.48, true)

		P.Fingers(out, side, got, h.grip, offsets)

		local upper = out[P.BoneName(side, "UpperArm")]
		local x = { 0, s, 0 }
		out[P.BoneName(side, "Clavicle")] = { X = x, Y = { 0, 0, 1 }, Z = cross(x, { 0, 0, 1 }), P = mad(upper.P, x, -6.03) }
	end

	out["ValveBiped.Bip01_Spine4"] = { X = { 0, 0, 1 }, Y = { -1, 0, 0 }, Z = { 0, -1, 0 }, P = { -6, 0, -12 } }

	return out
end








function P.PosePlantBody(body, worlds, hole, t, offsets)
	local index = body.index
	local front, left, up = hole.X, hole.Y, { 0, 0, 1 }
	local amount = P.PlantKneel(t)
	local set = {}
	local pelvis = index["ValveBiped.Bip01_Pelvis"]
	local chest = index["ValveBiped.Bip01_Spine2"] or index["ValveBiped.Bip01_Spine4"]

	if not pelvis or not worlds[pelvis] or not chest or not worlds[chest] then return end

	local away = dot(sub(hole.P, worlds[pelvis].P), front)
	local forward = clamp(away - 25, -6, 17)
	local _, _, beat = P.PlantLook(t)
	local bend = 0.92 + 0.05 * beat

	if amount > 0.001 then
		local function turnBone(name, angle)
			local i = index["ValveBiped.Bip01_" .. name]
			if i then set[i] = function(m) return spin(m, left, angle * amount) end end
		end

		turnBone("Spine", bend * 0.34)
		turnBone("Spine1", bend * 0.33)
		turnBone("Spine2", bend * 0.33)
		turnBone("Head1", -0.20)

		set[pelvis] = function(m) return { X = m.X, Y = m.Y, Z = m.Z, P = add(m.P, add(mul(up, -22 * amount), mul(front, forward * amount))) } end
	end

	local changed = P.Propagate(body.count, body.parents, worlds, set)

	if amount > 0.001 then
		for _, side in ipairs({ "L", "R" }) do P.Leg(set, index, changed, worlds, side, norm(add(front, mul(left, side == "L" and 0.28 or -0.28)))) end
	end

	local function now(name)
		local i = index[name]

		return i and (changed[i] or worlds[i])
	end

	local out = {}
	local arms = span(t, 0.10, T.Kneel) * (1 - span(t, T.Rise + 0.06, T.Done))

	for _, side in ipairs({ "L", "R" }) do
		local s = side == "L" and 1 or -1
		local u, f, h = now(P.BoneName(side, "UpperArm")), now(P.BoneName(side, "Forearm")), now(P.BoneName(side, "Hand"))
		if not u or not f or not h then return end

		local pose = P.PlantHand(side, t)
		local target = mulM(hole, pose)

		if arms < 1 then target = blend(h, target, arms) end

		local reached = P.Arm(out, side, u.P, target, norm(add(mul(front, -0.5), add(mul(left, s * 0.65), mul(up, -0.3)))), len(sub(f.P, u.P)), len(sub(h.P, f.P)), false)

		P.Fingers(out, side, reached, pose.grip * arms, offsets)
	end

	for name, m in pairs(out) do
		local i = index[name]
		if i then set[i] = m end
	end

	return P.Propagate(body.count, body.parents, worlds, set)
end

