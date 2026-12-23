-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/cl_axepose.lua







local FW = ForestWorks
local P = FW.CarryPose

local add, sub, mul, mad, dot, cross, len, norm, lerp = P.add, P.sub, P.mul, P.mad, P.dot, P.cross, P.len, P.norm, P.lerp
local mulM, spin, blend, ease, span, clamp, invM = P.mulM, P.spin, P.blend, P.ease, P.span, P.clamp, P.invM
local sin, cos, abs, min, max, pi, exp = math.sin, math.cos, math.abs, math.min, math.max, math.pi, math.exp

P.Axe = {
	Low = 4.8,
	Head = 28,

	Wind = 0.165, Hit = 0.286, Stick = 0.37, Pull = 0.47, Done = 0.72, Cycle = 0.65,
}

local A = P.Axe


local FIRST = {
	idle = { p = { 20, -0.5, -12.5 }, u = { 0.34, -0.38, 0.84 }, e = { 0.85, 0.50, -0.1 }, s = 14.5 },
	run = { p = { 17, 4.5, -11.5 }, u = { 0.42, -0.84, 0.30 }, e = { 0.45, 0.3, -0.85 }, s = 16 },
	down = { p = { 14, 1, -36 }, u = { 0.55, -0.45, 0.70 }, e = { 0.8, 0.5, -0.1 }, s = 15 },
	[1] = {
		wind = { p = { 19, -4, -3.2 }, u = { -0.22, -0.52, 0.82 }, e = { 0.88, -0.35, 0.1 }, s = 17 },
		mid = { p = { 19, -2, -2.2 }, u = { 0.40, -0.60, 0.69 }, e = { 0.78, 0.50, -0.15 }, s = 13 },
		hit = { p = { 21, 4.6, -9.2 }, u = { 0.80, -0.24, 0.40 }, e = { 0.12, 0.74, -0.60 }, s = 10 },
		out = { p = { 18, -2, -14 }, u = { 0.60, 0.70, -0.20 }, e = { -0.3, 0.45, -0.85 }, s = 10 },
	},
	[2] = {
		wind = { p = { 22, -0.5, -8 }, u = { 0.06, 0.50, 0.86 }, e = { 0.9, 0.35, -0.2 }, s = 11.5 },
		mid = { p = { 22, -1.5, -6.5 }, u = { 0.46, 0.55, 0.70 }, e = { 0.78, -0.52, -0.2 }, s = 11 },
		hit = { p = { 21, -4.6, -9 }, u = { 0.80, 0.24, 0.40 }, e = { 0.12, -0.76, -0.58 }, s = 10 },
		out = { p = { 18, 2, -14 }, u = { 0.60, -0.72, -0.16 }, e = { -0.3, -0.5, -0.8 }, s = 10 },
	},
	[3] = {
		wind = { p = { 20, -0.5, -3 }, u = { -0.36, -0.22, 0.90 }, e = { 0.90, 0, 0.36 }, s = 17 },
		mid = { p = { 20.5, 0.5, 0.4 }, u = { 0.48, -0.16, 0.86 }, e = { 0.86, 0.05, -0.46 }, s = 13 },
		hit = { p = { 21, 2.6, -9.6 }, u = { 0.84, -0.13, 0.36 }, e = { 0.36, 0.02, -0.93 }, s = 10 },
		out = { p = { 17, 1.8, -14.5 }, u = { 0.80, -0.04, -0.30 }, e = { -0.55, 0, -0.8 }, s = 10 },
	},
	[4] = {
		wind = { p = { 18.5, -2.5, -6.8 }, u = { -0.04, -0.84, 0.50 }, e = { 0.92, -0.1, 0.2 }, s = 17 },
		mid = { p = { 20, -0.5, -6.4 }, u = { 0.54, -0.76, 0.36 }, e = { 0.72, 0.62, -0.05 }, s = 13 },
		hit = { p = { 21, 5, -8.6 }, u = { 0.80, -0.26, 0.36 }, e = { 0.20, 0.95, -0.1 }, s = 10 },
		out = { p = { 18, -2, -13.5 }, u = { 0.56, 0.80, 0.12 }, e = { -0.7, 0.6, -0.2 }, s = 10 },
	},
}

local BODY = {
	idle = { p = { 8.5, 4.5, -13.5 }, u = { 0.42, -0.50, 0.76 }, e = { 0.8, 0.55, -0.1 }, s = 16 },
	run = { p = { 9, 5.5, -14 }, u = { 0.35, -0.75, 0.55 }, e = { 0.8, 0.5, -0.1 }, s = 17 },
	down = { p = { 8, 4, -18 }, u = { 0.6, -0.5, 0.4 }, e = { 0.8, 0.5, -0.1 }, s = 16 },
	[1] = {
		wind = { p = { 12.5, -4, 0.5 }, u = { -0.50, -0.50, 0.70 }, e = { 0.8, -0.3, 0.45 }, s = 17.5 },
		mid = { p = { 16, -1, 4 }, u = { 0.40, -0.50, 0.76 }, e = { 0.8, 0.4, -0.3 }, s = 13 },
		hit = { p = { 15, 2.5, -9 }, u = { 0.90, -0.10, 0.12 }, e = { 0.1, 0.6, -0.75 }, s = 10 },
		out = { p = { 13, 5, -12 }, u = { 0.55, 0.70, -0.45 }, e = { -0.3, 0.4, -0.85 }, s = 10 },
	},
	[2] = {
		wind = { p = { 16, 1.5, -5 }, u = { 0.05, 0.50, 0.86 }, e = { 0.9, 0.4, -0.2 }, s = 11.5 },
		mid = { p = { 16.5, 1, -2 }, u = { 0.45, 0.50, 0.74 }, e = { 0.8, -0.5, -0.2 }, s = 11 },
		hit = { p = { 15, -1, -9 }, u = { 0.90, 0.10, 0.12 }, e = { 0.1, -0.65, -0.7 }, s = 10 },
		out = { p = { 13, -4, -11 }, u = { 0.55, -0.70, -0.40 }, e = { -0.3, -0.5, -0.8 }, s = 10 },
	},
	[3] = {
		wind = { p = { 11, 0.5, 8 }, u = { -0.60, -0.10, 0.78 }, e = { 0.8, 0, 0.6 }, s = 17 },
		mid = { p = { 16, 0.5, 7 }, u = { 0.45, -0.05, 0.88 }, e = { 0.9, 0, -0.4 }, s = 13 },
		hit = { p = { 15, 1, -11 }, u = { 0.80, -0.05, -0.35 }, e = { -0.3, 0, -0.9 }, s = 10 },
		out = { p = { 12, 1, -15 }, u = { 0.65, 0, -0.75 }, e = { -0.7, 0, -0.65 }, s = 10 },
	},
	[4] = {
		wind = { p = { 12, -4.5, -3 }, u = { -0.30, -0.82, 0.48 }, e = { 0.9, -0.1, 0.3 }, s = 17 },
		mid = { p = { 15.5, -1, -4 }, u = { 0.50, -0.75, 0.40 }, e = { 0.75, 0.6, -0.1 }, s = 13 },
		hit = { p = { 15, 3, -9 }, u = { 0.92, -0.10, 0.08 }, e = { 0.1, 0.95, -0.15 }, s = 10 },
		out = { p = { 13, 5, -10 }, u = { 0.55, 0.82, -0.05 }, e = { -0.7, 0.6, -0.3 }, s = 10 },
	},
}

local function key(k)
	local z = norm(k.u)
	local x = norm(mad(k.e, z, -dot(k.e, z)))

	return { m = { X = x, Y = cross(z, x), Z = z, P = { k.p[1], k.p[2], k.p[3] } }, s = k.s }
end

local function prepare(set)
	local out = {}

	for name, k in pairs(set) do
		if k.p then
			out[name] = key(k)
		else
			out[name] = {}
			for stage, kk in pairs(k) do out[name][stage] = key(kk) end
		end
	end

	return out
end

local SETS = { first = prepare(FIRST), body = prepare(BODY) }
P.AxeSets = SETS

local function mix(a, b, t)
	if t <= 0 then return a elseif t >= 1 then return b end

	return { m = blend(a.m, b.m, t), s = a.s + (b.s - a.s) * t }
end

P.AxeMix = mix


local function strike(t)
	local x = clamp((t - A.Wind) / (A.Hit - A.Wind), 0, 1)

	return x * x * (0.55 + 0.45 * x)
end


function P.AxeWeights(t, hit)
	local k = strike(t)
	local back = hit and span(t, A.Stick, A.Done) or span(t, A.Hit + 0.10, A.Done)

	return span(t, 0, A.Wind) * (1 - k), k * (1 - back)
end


function P.AxeBusy(t) return t < A.Done end





function P.AxeFrame(set, kind, t, hit, from)
	local S = SETS[set]
	local K = S[kind] or S[1]
	local idle = S.idle

	if t >= A.Done then return idle end

	if t < A.Wind then
		local x = t / A.Wind
		local k = mix(from or idle, K.wind, 1 - (1 - x) ^ 2.2)


		return k
	end

	if t < A.Hit then
		local k = strike(t)

		if k < 0.5 then return mix(K.wind, K.mid, k * 2) end

		return mix(K.mid, K.hit, k * 2 - 1)
	end

	if not hit then

		local k = 1 - (1 - clamp((t - A.Hit) / 0.13, 0, 1)) ^ 2

		return mix(mix(K.hit, K.out, k), idle, span(t, A.Hit + 0.13, A.Done))
	end


	local since = t - A.Hit
	local pose = K.hit

	if since < 0.2 then
		local ring = sin(since * 95) * exp(-since * 21)
		local m = spin(pose.m, pose.m.Y, ring * 0.075)

		m = spin(m, m.X, ring * 0.03)
		m.P = mad(m.P, pose.m.X, (1 - exp(-since * 60)) * 0.5)
		pose = { m = m, s = pose.s }
	end

	if t > A.Stick then
		local pull = span(t, A.Stick, A.Pull)
		local m = spin(pose.m, pose.m.Y, sin(pull * pi) * -0.10)

		m.P = add(m.P, { -3.2 * pull, 0, 0.9 * sin(pull * pi) })
		pose = { m = m, s = pose.s + 1.5 * pull }
		pose = mix(pose, idle, span(t, A.Stick + 0.06, A.Done))
	end

	return pose
end


function P.AxeOrigin(m)
	return { X = m.X, Y = m.Y, Z = m.Z, P = mad(m.P, m.Z, -A.Low) }
end


local BEND = { { 0, -1.2 }, { 3, -0.45 }, { 8, 0.25 }, { 13, 0.55 }, { 19, 0.35 }, { 25, 0 } }

function P.AxeBend(z)
	for i = 2, #BEND do
		local a, b = BEND[i - 1], BEND[i]
		if z <= b[1] then return a[2] + (b[2] - a[2]) * clamp((z - a[1]) / (b[1] - a[1]), 0, 1) end
	end

	return 0
end





function P.AxeGrip(m, side, z, toward)
	local s = side == "L" and 1 or -1
	local axis = m.Z
	local center = mad(mad(m.P, axis, z - A.Low), m.X, P.AxeBend(z))
	local finger = norm(mad(toward, axis, -dot(toward, axis)), m.X)
	local zed = mul(axis, s)
	local back = cross(zed, finger)
	local hand = { X = finger, Y = back, Z = zed, P = center }


	hand = spin(hand, back, s * -0.12)
	hand.P = add(center, add(mul(hand.X, -3.2), mul(hand.Y, 2.05)))

	return hand
end

local function bothHands(out, pose, shoulders, poles, upper, fore, free, offsets)
	for _, side in ipairs({ "L", "R" }) do
		local z = side == "L" and A.Low or pose.s
		local shoulder = shoulders[side]
		local at = mad(pose.m.P, pose.m.Z, z - A.Low)

		local elbow = add(shoulder, mul(poles[side], upper[side] * 0.75))
		local hand = P.AxeGrip(pose.m, side, z, sub(at, elbow))
		local reached = P.Arm(out, side, shoulder, hand, poles[side], upper[side], fore[side], free)

		P.Fingers(out, side, reached, 1, offsets, "fist")
	end
end




P.AxeFirst = { Shoulder = { 3, 9, -15 }, Pole = { -0.2, 0.55, -0.8 }, Upper = 11.69, Fore = 11.48 }

function P.SolveAxe(pose, offsets)
	local c = P.AxeFirst
	local out = {}
	local shoulders, poles = {}, {}

	for _, side in ipairs({ "L", "R" }) do
		local s = side == "L" and 1 or -1

		shoulders[side] = { c.Shoulder[1], s * c.Shoulder[2], c.Shoulder[3] }
		poles[side] = norm({ c.Pole[1], s * c.Pole[2], c.Pole[3] })
	end

	bothHands(out, pose, shoulders, poles, { L = c.Upper, R = c.Upper }, { L = c.Fore, R = c.Fore }, true, offsets)

	for _, side in ipairs({ "L", "R" }) do
		local s = side == "L" and 1 or -1
		local upper = out[P.BoneName(side, "UpperArm")]
		local x = { 0, s, 0 }

		out[P.BoneName(side, "Clavicle")] = { X = x, Y = { 0, 0, 1 }, Z = cross(x, { 0, 0, 1 }), P = mad(upper.P, x, -6.03) }
	end

	out["ValveBiped.Bip01_Spine4"] = { X = { 0, 0, 1 }, Y = { -1, 0, 0 }, Z = { 0, -1, 0 }, P = { -2, 0, -16 } }

	return out
end


function P.AxeView(kind, t, hit)
	if t >= A.Done + 0.2 then return 0, 0, 0, 0 end

	local wind, push = P.AxeWeights(t, hit)
	local s = kind == 2 and -1 or kind == 3 and 0 or 1
	local p, y, r = -1.0 * wind + 1.1 * push, (-0.9 * wind + 0.7 * push) * s, (1.3 * wind - 1.0 * push) * s
	local forward = -1.2 * wind + 4.2 * push

	return p, y, r, forward
end









function P.PoseAxeBody(body, worlds, front, state, offsets)
	local index = body.index
	local left, up = { -front[2], front[1], 0 }, { 0, 0, 1 }
	local set = {}
	local wind, push = 0, 0

	if state.busy then wind, push = P.AxeWeights(state.t, state.hit) end

	local kind = state.kind
	local side = kind == 2 and 1 or kind == 3 and 0 or -1
	local twist = (wind * 0.62 - push * 0.46) * side
	local bend = kind == 3 and (-0.16 * wind + 0.62 * push) or (-0.05 * wind + 0.30 * push)


	local chestAt = index["ValveBiped.Bip01_Spine2"] or index["ValveBiped.Bip01_Spine4"]
	if not chestAt or not worlds[chestAt] then return end

	if state.aim then bend = bend + push * 0.35 * clamp((worlds[chestAt].P[3] - state.aim[3] - 14) / 30, 0, 1) end

	local function turnBone(name, share)
		local i = index["ValveBiped.Bip01_" .. name]
		if i then set[i] = function(m) return spin(spin(m, up, twist * share), left, bend * share) end end
	end

	local active = abs(twist) + abs(bend) > 0.002

	if active then
		turnBone("Spine", 0.34)
		turnBone("Spine1", 0.33)
		turnBone("Spine2", 0.33)


		local head = index["ValveBiped.Bip01_Head1"]
		if head then set[head] = function(m) return spin(spin(m, up, -twist * 0.85), left, -bend * 0.7) end end

		local pelvis = index["ValveBiped.Bip01_Pelvis"]
		local squat = 3.2 * push + 1.2 * wind + (kind == 3 and 3.5 * push or 0)

		if pelvis then
			set[pelvis] = function(m) return { X = m.X, Y = m.Y, Z = m.Z, P = add(m.P, add(mul(up, -squat), mul(front, 4.5 * push - 2 * wind))) } end
		end
	end

	local changed = P.Propagate(body.count, body.parents, worlds, set)

	if active then
		for _, s in ipairs({ "L", "R" }) do P.Leg(set, index, changed, worlds, s, front) end
	end

	local function now(name)
		local i = index[name]

		return i and (changed[i] or worlds[i])
	end

	local chest = changed[chestAt] or worlds[chestAt]

	local f = norm(add(mul(front, cos(twist * 0.5)), mul(left, sin(twist * 0.5))))
	local l = { -f[2], f[1], 0 }
	local base = { X = f, Y = l, Z = up, P = chest.P }
	local m = mulM(base, state.pose.m)


	if state.aim and push > 0 then
		local to = norm(sub(state.aim, m.P))
		local d = dot(to, m.Z)

		if d > 0.2 then
			local axis = cross(m.Z, to)
			local l2 = len(axis)

			if l2 > 1e-4 then m = spin(m, mul(axis, 1 / l2), math.atan2(l2, d) * 0.8 * push) end
		end
	end

	local out = {}
	local shoulders, poles, upperLength, foreLength = {}, {}, {}, {}

	for _, s in ipairs({ "L", "R" }) do
		local u, fo, h = now(P.BoneName(s, "UpperArm")), now(P.BoneName(s, "Forearm")), now(P.BoneName(s, "Hand"))
		if not u or not fo or not h then return end

		local k = s == "L" and 1 or -1

		shoulders[s] = u.P
		poles[s] = norm(add(mul(f, -0.25), add(mul(l, k * 0.55), mul(up, -0.75))))
		upperLength[s], foreLength[s] = len(sub(fo.P, u.P)), len(sub(h.P, fo.P))
	end


	for _ = 1, 3 do
		for _, s in ipairs({ "L", "R" }) do
			local z = s == "L" and A.Low or state.pose.s
			local hand = P.AxeGrip(m, s, z, sub(mad(m.P, m.Z, z - A.Low), add(shoulders[s], mul(poles[s], upperLength[s] * 0.75))))
			local to = sub(hand.P, shoulders[s])
			local over = len(to) - (upperLength[s] + foreLength[s]) * 0.975

			if over > 0 then m = { X = m.X, Y = m.Y, Z = m.Z, P = mad(m.P, norm(to), -over) } end
		end
	end

	bothHands(out, { m = m, s = state.pose.s }, shoulders, poles, upperLength, foreLength, false, offsets)

	for name, b in pairs(out) do
		local i = index[name]
		if i then set[i] = b end
	end

	return P.Propagate(body.count, body.parents, worlds, set), P.AxeOrigin(m)
end

