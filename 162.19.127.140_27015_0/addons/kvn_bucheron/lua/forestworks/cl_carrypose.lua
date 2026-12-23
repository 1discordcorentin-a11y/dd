-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/cl_carrypose.lua







local FW = ForestWorks

FW.CarryPose = FW.CarryPose or {}
local P = FW.CarryPose

local sqrt, sin, cos, abs, min, max, pi, atan2, exp = math.sqrt, math.sin, math.cos, math.abs, math.min, math.max, math.pi, math.atan2, math.exp




local function add(a, b) return { a[1] + b[1], a[2] + b[2], a[3] + b[3] } end
local function sub(a, b) return { a[1] - b[1], a[2] - b[2], a[3] - b[3] } end
local function mul(a, s) return { a[1] * s, a[2] * s, a[3] * s } end
local function mad(a, b, s) return { a[1] + b[1] * s, a[2] + b[2] * s, a[3] + b[3] * s } end
local function dot(a, b) return a[1] * b[1] + a[2] * b[2] + a[3] * b[3] end
local function cross(a, b) return { a[2] * b[3] - a[3] * b[2], a[3] * b[1] - a[1] * b[3], a[1] * b[2] - a[2] * b[1] } end
local function len(a) return sqrt(dot(a, a)) end
local function lerp(a, b, t) return { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t } end

local function norm(a, fallback)
	local l = len(a)
	if l < 1e-6 then return fallback or { 1, 0, 0 } end

	return { a[1] / l, a[2] / l, a[3] / l }
end

local function turn(m, v)
	return { m.X[1] * v[1] + m.Y[1] * v[2] + m.Z[1] * v[3], m.X[2] * v[1] + m.Y[2] * v[2] + m.Z[2] * v[3], m.X[3] * v[1] + m.Y[3] * v[2] + m.Z[3] * v[3] }
end

local function mulM(a, b)
	return { X = turn(a, b.X), Y = turn(a, b.Y), Z = turn(a, b.Z), P = add(a.P, turn(a, b.P)) }
end

local function invM(a)
	local r = { X = { a.X[1], a.Y[1], a.Z[1] }, Y = { a.X[2], a.Y[2], a.Z[2] }, Z = { a.X[3], a.Y[3], a.Z[3] }, P = { 0, 0, 0 } }
	r.P = mul(turn(r, a.P), -1)

	return r
end

local function identity(p) return { X = { 1, 0, 0 }, Y = { 0, 1, 0 }, Z = { 0, 0, 1 }, P = p or { 0, 0, 0 } } end

local function spinV(v, axis, angle)
	local c, s = cos(angle), sin(angle)
	local k = dot(axis, v) * (1 - c)
	local x = cross(axis, v)

	return { v[1] * c + x[1] * s + axis[1] * k, v[2] * c + x[2] * s + axis[2] * k, v[3] * c + x[3] * s + axis[3] * k }
end


local function spin(m, axis, angle)
	return { X = spinV(m.X, axis, angle), Y = spinV(m.Y, axis, angle), Z = spinV(m.Z, axis, angle), P = m.P }
end

local function fromQuat(q, p)
	local x, y, z, w = q[1], q[2], q[3], q[4]

	return {
		X = { 1 - 2 * (y * y + z * z), 2 * (x * y + z * w), 2 * (x * z - y * w) },
		Y = { 2 * (x * y - z * w), 1 - 2 * (x * x + z * z), 2 * (y * z + x * w) },
		Z = { 2 * (x * z + y * w), 2 * (y * z - x * w), 1 - 2 * (x * x + y * y) },
		P = p or { 0, 0, 0 },
	}
end

local function toQuat(m)
	local a, b, c = m.X[1], m.Y[2], m.Z[3]
	local t = a + b + c

	if t > 0 then
		local s = sqrt(t + 1) * 2

		return { (m.Y[3] - m.Z[2]) / s, (m.Z[1] - m.X[3]) / s, (m.X[2] - m.Y[1]) / s, s / 4 }
	elseif a > b and a > c then
		local s = sqrt(1 + a - b - c) * 2

		return { s / 4, (m.Y[1] + m.X[2]) / s, (m.Z[1] + m.X[3]) / s, (m.Y[3] - m.Z[2]) / s }
	elseif b > c then
		local s = sqrt(1 + b - a - c) * 2

		return { (m.Y[1] + m.X[2]) / s, s / 4, (m.Z[2] + m.Y[3]) / s, (m.Z[1] - m.X[3]) / s }
	end

	local s = sqrt(1 + c - a - b) * 2

	return { (m.Z[1] + m.X[3]) / s, (m.Z[2] + m.Y[3]) / s, s / 4, (m.X[2] - m.Y[1]) / s }
end


local function blend(a, b, t)
	if t <= 0 then return a elseif t >= 1 then return b end

	local p, q = toQuat(a), toQuat(b)
	local d = p[1] * q[1] + p[2] * q[2] + p[3] * q[3] + p[4] * q[4]
	local s = d < 0 and -1 or 1
	local r, l = {}, 0

	for i = 1, 4 do
		r[i] = p[i] * (1 - t) + q[i] * s * t
		l = l + r[i] * r[i]
	end

	l = sqrt(l)
	for i = 1, 4 do r[i] = r[i] / l end

	return fromQuat(r, lerp(a.P, b.P, t))
end

local function clamp(x, a, b) return x < a and a or x > b and b or x end

local function ease(x)
	x = clamp(x, 0, 1)

	return x * x * x * (x * (x * 6 - 15) + 10)
end


local function span(t, a, b) return ease((t - a) / (b - a)) end

P.add, P.sub, P.mul, P.mad, P.dot, P.cross, P.len, P.norm, P.lerp = add, sub, mul, mad, dot, cross, len, norm, lerp
P.mulM, P.invM, P.identity, P.spin, P.blend, P.ease, P.span, P.turn, P.clamp = mulM, invM, identity, spin, blend, ease, span, turn, clamp





local REST = {
	Finger0 = { -0.6045, -0.0439, -0.4732, 0.6394 }, Finger01 = { 0, 0, 0.114, 0.9935 }, Finger02 = { 0, 0, 0.1804, 0.9836 },
	Finger1 = { 0.1645, -0.0666, -0.2549, 0.9505 }, Finger11 = { 0, 0.002, -0.1805, 0.9836 }, Finger12 = { 0, 0, -0.1219, 0.9925 },
	Finger2 = { 0.0443, -0.002, -0.2899, 0.956 }, Finger21 = { 0, 0.0027, -0.1822, 0.9833 }, Finger22 = { 0, 0, -0.108, 0.9942 },
	Finger3 = { -0.0552, 0.0634, -0.3905, 0.9167 }, Finger31 = { 0, 0, -0.1236, 0.9923 }, Finger32 = { 0, 0, -0.2137, 0.9769 },
	Finger4 = { -0.1779, 0.1651, -0.3973, 0.885 }, Finger41 = { 0, 0, -0.2181, 0.9759 }, Finger42 = { 0, 0, -0.1218, 0.9925 },
}

P.Offsets = {
	Finger0 = { 0.81, -0.35, 1.32 }, Finger01 = { 1.79, 0, 0 }, Finger02 = { 1.21, 0, 0 },
	Finger1 = { 3.86, -0.14, 1.33 }, Finger11 = { 1.72, 0, 0 }, Finger12 = { 1.10, 0, 0 },
	Finger2 = { 3.88, -0.05, 0.43 }, Finger21 = { 1.72, 0, 0 }, Finger22 = { 1.21, 0, 0 },
	Finger3 = { 3.94, 0.05, -0.43 }, Finger31 = { 1.54, 0, 0 }, Finger32 = { 1.20, 0, 0 },
	Finger4 = { 3.86, -0.14, -1.19 }, Finger41 = { 1.31, 0, 0 }, Finger42 = { 0.73, 0, 0 },
}
local CHAINS = {
	{ "Finger0", "Finger01", "Finger02" }, { "Finger1", "Finger11", "Finger12" }, { "Finger2", "Finger21", "Finger22" },
	{ "Finger3", "Finger31", "Finger32" }, { "Finger4", "Finger41", "Finger42" },
}

local OPEN = { { -14, -6, -4 }, { -22, -14, -8 }, { -24, -14, -8 }, { -28, -10, -14 }, { -30, -18, -8 } }

local FLAT = { { -4, 10, 12 }, { -15, -8, -2 }, { -16, -8, -2 }, { -21, -4, -6 }, { -23, -10, -2 } }

local FIST = { { -40, 29, 39 }, { 30, 26, 16 }, { 28, 28, 18 }, { 25, 18, 14 }, { 34, -5, -1 } }
local THUMB, OPPOSE = 28, -50
local WRAP = { { 6, 14, 18 }, { -4, 14, 16 }, { -5, 13, 18 }, { -13, 20, 6 }, { -14, 8, 18 } }


local HAND0 = {
	L = { X = { 0.9934, 0.0439, 0.1064 }, Y = { -0.1062, -0.0071, 0.9943 }, Z = { 0.0444, -0.9990, -0.0024 }, P = { 0, 0, 0 } },
	R = { X = { 0.9934, 0.0439, -0.1064 }, Y = { -0.1066, 0.0012, -0.9943 }, Z = { -0.0436, 0.9990, 0.0058 }, P = { 0, 0, 0 } },
}

local function bone(side, name) return "ValveBiped.Bip01_" .. side .. "_" .. name end
P.BoneName = bone

local function mirrorQuat(q) return { -q[1], -q[2], q[3], q[4] } end




function P.Fingers(out, side, hand, grip, offsets, flat)
	local closed = flat == "fist" and FIST or flat and FLAT or WRAP

	for index, chain in ipairs(CHAINS) do
		local parent = hand

		for joint, name in ipairs(chain) do
			local offset = offsets and offsets(bone(side, name))

			if not offset then
				offset = P.Offsets[name]
				if side == "R" then offset = { offset[1], offset[2], -offset[3] } end
			end

			local rest = REST[name]
			local m = fromQuat(side == "R" and mirrorQuat(rest) or rest, offset)
			local curl = OPEN[index][joint] + (closed[index][joint] - OPEN[index][joint]) * grip
			m = spin(m, m.Z, -curl * pi / 180)
			if flat == "fist" and name == "Finger0" then m = spin(m, m.Y, (side == "L" and 1 or -1) * THUMB * grip * pi / 180) m = spin(m, m.X, (side == "L" and 1 or -1) * OPPOSE * grip * pi / 180) end
			parent = mulM(parent, m)
			out[bone(side, name)] = parent
		end
	end
end






function P.Arm(out, side, shoulder, hand, pole, upperLength, foreLength, free)
	local to = sub(hand.P, shoulder)
	local distance = len(to)
	local reach = (upperLength + foreLength) * 0.985
	local dir = norm(to)

	if distance > reach then
		if free then
			shoulder = mad(hand.P, dir, -reach)
		else
			hand = { X = hand.X, Y = hand.Y, Z = hand.Z, P = mad(shoulder, dir, reach) }
		end

		distance = reach
	end

	distance = max(distance, abs(upperLength - foreLength) + 0.5)

	local along = (upperLength ^ 2 + distance ^ 2 - foreLength ^ 2) / (2 * distance)
	local high = sqrt(max(0, upperLength ^ 2 - along ^ 2))
	local side1 = norm(mad(pole, dir, -dot(pole, dir)), { 0, 0, -1 })
	local elbow = add(shoulder, add(mul(dir, along), mul(side1, high)))

	local ux = norm(sub(elbow, shoulder))
	local fx = norm(sub(hand.P, elbow))
	local uy = norm(sub(mul(ux, dot(fx, ux)), fx), { 0, 0, 1 })
	local z = cross(ux, uy)
	local upper = { X = ux, Y = uy, Z = z, P = shoulder }
	local fore = { X = fx, Y = cross(z, fx), Z = z, P = elbow }

	out[bone(side, "UpperArm")], out[bone(side, "Forearm")], out[bone(side, "Hand")] = upper, fore, hand


	local d = mulM(mulM(invM(fore), { X = hand.X, Y = hand.Y, Z = hand.Z, P = fore.P }), invM(HAND0[side]))
	local twist = 2 * atan2(d.Y[3] - d.Z[2], 1 + d.X[1] + d.Y[2] + d.Z[3])
	if twist > pi then twist = twist - 2 * pi elseif twist < -pi then twist = twist + 2 * pi end

	local ulna = spin(fore, fx, twist * 0.5)
	ulna.P = mad(elbow, fx, foreLength * 0.5)
	out[bone(side, "Ulna")] = ulna

	local wrist = spin(fore, fx, twist * 0.85)
	wrist.P = mad(elbow, fx, foreLength)
	out[bone(side, "Wrist")] = wrist

	return hand
end






function P.Grip(log, side, radius, gap, angle, yaw, lift)
	local s = side == "L" and 1 or -1
	local a = angle * pi / 180
	local front = mul(log.Y, -1)
	local radial = add(mul(front, cos(a)), mul(log.Z, sin(a)))
	local finger = add(mul(front, -sin(a)), mul(log.Z, cos(a)))
	local contact = add(log.P, add(mul(log.X, s * gap), mul(radial, radius + (lift or 0))))
	local hand = { X = finger, Y = radial, Z = cross(finger, radial), P = contact }

	hand = spin(hand, radial, s * (yaw or 0) * pi / 180)
	hand.P = add(contact, add(mul(hand.X, -2.4), mul(hand.Y, 1.4)))

	return hand
end





P.Items = {
	log = {
		half = 8.1,
		First = { Center = { 35, 0, -8.4 }, Mul = { 0.66, 0.50, 0.50 }, Gap = 9.6 },
		Body = { Mul = { 0.85, 0.8, 0.8 }, Forward = 13.5, Up = -1.5, Gap = 9.0 },
	},
	bundle = {
		half = 6.2, box = { 6.2, 9.9 },
		First = { Center = { 36, 0, -7.4 }, Mul = { 0.66, 0.60, 0.58 }, Gap = 9.4 },
		Body = { Mul = { 0.82, 0.8, 0.8 }, Forward = 15, Up = -3, Gap = 9.5 },
	},
}


function P.GripItem(item, m, side, size, gap, far, angle, spread)
	if not item.box then return P.Grip(m, side, 8.0 * size[2], gap + far * 1.6, angle - far * 10, spread + far * 10, far * 1.4) end


	local s = side == "L" and 1 or -1
	local high, deep = item.box[1] * size[3], item.box[2] * size[2]
	local front, down = mul(m.Y, -1), mul(m.Z, -1)
	local contact = add(m.P, add(mul(m.X, s * (gap + far * 1.6)), add(mul(m.Y, max(0, deep - 2.2) + far), mul(down, high + far * 1.6))))
	local finger = spinV(front, m.X, 0)
	local hand = { X = finger, Y = down, Z = cross(finger, down), P = contact }

	hand = spin(hand, down, s * (spread + 6 + far * 8) * pi / 180)
	hand.P = add(contact, add(mul(hand.X, -2.6), mul(hand.Y, 1.45)))

	return hand
end




P.First = {
	Yaw = 4, Roll = -1.5,
	Angle = -114, Spread = 2,
	Shoulder = { 18, 12, -24 }, Pole = { -0.5, 0.7, -0.35 },
	Upper = 11.69, Fore = 11.48,
	Near = 40,
}


function P.CarryFrame(c, item)
	local at = item.First.Center
	local m = { X = { 0, 1, 0 }, Y = { -1, 0, 0 }, Z = { 0, 0, 1 }, P = { at[1], at[2], at[3] } }
	m = spin(m, { 0, 0, 1 }, c.Yaw * pi / 180)

	return spin(m, { 1, 0, 0 }, c.Roll * pi / 180)
end


P.Times = { Reach = 0.30, Grab = 0.40, Lift = 0.92, Settle = 1.45 }


function P.Lean(t, depth)
	local T = P.Times

	return clamp(depth - P.First.Near, 0, 60) * span(t, 0, T.Reach + 0.02) * (1 - span(t, T.Grab + 0.06, T.Lift + 0.06))
end





P.Place = { Move = 0.44, Open = 0.60, Away = 0.54, Done = 0.84 }

function P.PlaceLean(r, depth)
	local T = P.Place

	return clamp(depth - P.First.Near, 0, 60) * span(r, 0, T.Move - 0.05) * (1 - span(r, T.Move + 0.10, T.Done))
end


function P.PlacePath(r, carry, target)
	local T = P.Place
	local k = span(r, 0.02, T.Move)
	local m = blend(carry, target, span(r, 0, T.Move * 0.82))
	local lift = clamp(len(sub(target.P, carry.P)) * 0.10, 1.2, 5)

	m = { X = m.X, Y = m.Y, Z = m.Z, P = mad(lerp(carry.P, target.P, k), carry.Z, sin(min(1, k * 1.06) * pi) * lift) }


	m = spin(m, norm(m.Y), sin(k * pi) * -0.07)

	return m, k
end


function P.Slow(weight) return 1 + 0.30 * clamp(((weight or 30) - 20) / 45, 0, 1) end




function P.LogPath(t, start, carry)
	local T = P.Times
	local k = span(t, T.Grab - 0.03, T.Lift)
	local grip = span(t, T.Reach, T.Grab)

	if not start then

		local m = { X = carry.X, Y = carry.Y, Z = carry.Z, P = mad(carry.P, carry.Z, -26 * (1 - span(t, 0, T.Grab + 0.2))) }

		return m, 1, 1
	end


	local m = blend(start, carry, span(t, T.Grab - 0.08, T.Grab + 0.24))
	m = { X = m.X, Y = m.Y, Z = m.Z, P = lerp(start.P, carry.P, k) }


	local arc = sin(k * pi)
	m.P = mad(m.P, carry.Z, arc * 2.2)

	if arc > 0.001 then
		m = spin(m, norm(carry.Y), arc * 0.13)
		m = spin(m, m.X, -arc * 0.25)
	end


	local tug = max(0, 1 - abs(t - T.Grab) / 0.07)
	m.P = mad(m.P, carry.Z, tug * 0.5)

	local tau = t - T.Lift + 0.10

	if tau > 0 then
		local amount = exp(-tau * 6.5) * sin(tau * 13)
		m.P = mad(m.P, carry.Z, -amount * 1.9)
		m = spin(m, norm(carry.Y), amount * 0.045)
	end

	return m, k, grip
end


local function restHand(side)
	local s = side == "L" and 1 or -1

	return { X = norm({ 0.9, -s * 0.1, -0.35 }), Y = norm({ 0.15, s * 0.55, 0.8 }), Z = { 0, 0, 0 }, P = { 24, s * 11, -24 } }
end

local function squared(m)
	m.Y = norm(mad(m.Y, m.X, -dot(m.Y, m.X)))
	m.Z = cross(m.X, m.Y)

	return m
end







function P.SolveFirst(t, weight, start, sway, release, offsets, startSize, item)
	local c = P.First
	item = item or P.Items.log
	t = t / P.Slow(weight)

	local carry = P.CarryFrame(c, item)
	if sway then carry = mulM(sway, carry) end

	local log, size, grip = P.LogPath(t, start, carry)
	local z = startSize or 0.6
	local mulNow = lerp({ z, z, z }, item.First.Mul, size)
	local gap = item.First.Gap + (1 - size) * 1.5
	local out = {}
	local away, held = 0, true

	if release then
		local r, T = release.t, P.Place

		grip = 1 - span(r, T.Move, T.Open)
		away = span(r, T.Away, T.Done)
		held = r < T.Move

		if release.target then

			local k
			log, k = P.PlacePath(r, carry, release.target)
			mulNow = lerp(item.First.Mul, release.size, k)
			gap = item.First.Gap + (release.size[1] / item.First.Mul[1] - 1) * 2 * k
		else
			local follow = span(r, 0, T.Move)
			log = { X = carry.X, Y = carry.Y, Z = carry.Z, P = add(carry.P, { (release.push and 7 or 3) * follow, 0, (release.push and 0.5 or -9) * follow }) }
		end
	end

	for _, side in ipairs({ "L", "R" }) do
		local s = side == "L" and 1 or -1

		local target = P.GripItem(item, log, side, mulNow, gap, 1 - grip, c.Angle, c.Spread)
		local rest = squared(restHand(side))

		if not release then
			local near = span(t, 0.0, P.Times.Reach)
			if near < 1 then target = blend(rest, target, near) end
		elseif away > 0 then
			target = blend(target, rest, away)
		end

		local shoulder = { c.Shoulder[1], s * c.Shoulder[2], c.Shoulder[3] }
		local pole = norm({ c.Pole[1], s * c.Pole[2], c.Pole[3] })
		local hand = P.Arm(out, side, shoulder, target, pole, c.Upper, c.Fore, true)

		P.Fingers(out, side, hand, grip, offsets, item.box ~= nil)


		local upper = out[bone(side, "UpperArm")]
		local x = { 0, s, 0 }
		out[bone(side, "Clavicle")] = { X = x, Y = { 0, 0, 1 }, Z = cross(x, { 0, 0, 1 }), P = mad(upper.P, x, -6.03) }
	end

	out["ValveBiped.Bip01_Spine4"] = { X = { 0, 0, 1 }, Y = { -1, 0, 0 }, Z = { 0, -1, 0 }, P = { -2, 0, -16 } }

	return out, log, mulNow, held
end




P.Body = {
	Angle = -112, Spread = 2,
	Bend = 62, Head = -36, Squat = 17,
}


function P.BendAmount(t, hasStart)
	local T = P.Times

	return span(t, 0, T.Reach) * (1 - span(t, T.Grab + 0.02, T.Lift)) * (hasStart and 1 or 0.35)
end


P.ReleaseTime = P.Place.Done

function P.ReleaseBend(r, low)
	local T = P.Place

	return span(r, 0, T.Move - 0.06) * (1 - span(r, T.Move + 0.06, T.Done)) * low
end






function P.Propagate(count, parents, worlds, set)
	local changed = {}

	for i = 1, count do
		local own, parent, world = set[i], parents[i], worlds[i]

		if world then
			local base = world
			local moved = parent and changed[parent] and worlds[parent]

			if moved then base = mulM(changed[parent], mulM(invM(worlds[parent]), world)) end

			if type(own) == "function" then
				changed[i] = own(base)
			elseif own then
				changed[i] = own
			elseif moved then
				changed[i] = base
			end
		end
	end

	return changed
end


local function leg(set, index, changed, worlds, side, front)
	local thigh, calf, foot = index[bone(side, "Thigh")], index[bone(side, "Calf")], index[bone(side, "Foot")]
	if not thigh or not calf or not foot or not worlds[thigh] or not worlds[calf] or not worlds[foot] then return end

	local hip = (changed[thigh] or worlds[thigh]).P
	local l1, l2 = len(sub(worlds[calf].P, worlds[thigh].P)), len(sub(worlds[foot].P, worlds[calf].P))
	local to = sub(worlds[foot].P, hip)
	local distance = clamp(len(to), abs(l1 - l2) + 0.5, (l1 + l2) * 0.998)
	local dir = norm(to)
	local along = (l1 * l1 + distance * distance - l2 * l2) / (2 * distance)
	local high = sqrt(max(0, l1 * l1 - along * along))
	local pole = norm(mad(front, dir, -dot(front, dir)))
	local knee = add(hip, add(mul(dir, along), mul(pole, high)))
	local ux, fx = norm(sub(knee, hip)), norm(sub(worlds[foot].P, knee))
	local uy = sub(fx, mul(ux, dot(fx, ux)))

	uy = len(uy) > 0.02 and norm(uy) or norm(mad(mul(front, -1), ux, dot(front, ux)))

	local z = cross(ux, uy)

	set[thigh] = { X = ux, Y = uy, Z = z, P = hip }
	set[calf] = { X = fx, Y = cross(z, fx), Z = z, P = knee }
	set[foot] = worlds[foot]
end

P.Leg = leg






function P.PoseBody(body, worlds, front, state, offsets)
	local c, index = P.Body, body.index
	local left = { -front[2], front[1], 0 }
	local up = { 0, 0, 1 }
	local t = state.t / P.Slow(state.weight)
	local release = state.release
	local amount = P.BendAmount(t, state.start ~= nil)

	local item = state.item or P.Items.log
	local spineAt = index["ValveBiped.Bip01_Spine2"]

	if release then
		local low = release.push and 0.25 or 0.8

		if release.target and spineAt and worlds[spineAt] then low = clamp((worlds[spineAt].P[3] - release.target.P[3] - 6) / 32, 0.10, 1) end


		if release.target and spineAt and worlds[spineAt] then
			local away = sub(release.target.P, worlds[spineAt].P)

			low = max(low, 0.7 * clamp((dot(away, front) - 24) / 16, 0, 1))
		end

		amount = P.ReleaseBend(release.t, low)
	end


	local set = {}
	local bend = c.Bend * pi / 180 * amount

	local function turnBone(name, share)
		local i = index["ValveBiped.Bip01_" .. name]
		if i then set[i] = function(m) return spin(m, left, share) end end
	end

	if amount > 0.001 then
		turnBone("Spine", bend * 0.34)
		turnBone("Spine1", bend * 0.33)
		turnBone("Spine2", bend * 0.33)
		turnBone("Head1", c.Head * pi / 180 * amount)

		local pelvis = index["ValveBiped.Bip01_Pelvis"]

		if pelvis then
			set[pelvis] = function(m) return { X = m.X, Y = m.Y, Z = m.Z, P = add(m.P, add(mul(up, -c.Squat * amount), mul(front, (release and 6 or -4.5) * amount))) } end
		end
	end


	local lean = release and 0 or span(t, P.Times.Grab, P.Times.Lift) * (1 - amount)

	if lean > 0.001 then
		local i = index["ValveBiped.Bip01_Spine1"]
		local before = i and set[i]

		if i then
			set[i] = function(m)
				if before then m = before(m) end

				return spin(m, left, -0.10 * lean)
			end
		end
	end

	local changed = P.Propagate(body.count, body.parents, worlds, set)

	if amount > 0.001 then
		for _, side in ipairs({ "L", "R" }) do leg(set, index, changed, worlds, side, front) end
	end

	local function now(name)
		local i = index[name]

		return i and (changed[i] or worlds[i])
	end


	local chest = now("ValveBiped.Bip01_Spine2") or now("ValveBiped.Bip01_Spine4")
	if not chest then return end

	local carry = { X = left, Y = mul(front, -1), Z = up, P = add(chest.P, add(mul(front, item.Body.Forward), mul(up, item.Body.Up))) }
	local log, size, grip = P.LogPath(t, state.start, carry)
	local mulNow = lerp({ 1, 1, 1 }, item.Body.Mul, size)
	local held, arms = true, span(t, 0, P.Times.Reach * 0.9)

	if release then
		local r, T = release.t, P.Place

		held = r < T.Move
		grip = 1 - span(r, T.Move, T.Open)
		arms = 1 - span(r, T.Away, T.Done)

		if release.target then
			local k
			log, k = P.PlacePath(r, carry, release.target)
			mulNow = lerp(item.Body.Mul, release.size, k)
		else
			local follow = span(r, 0, T.Move)
			log = { X = carry.X, Y = carry.Y, Z = carry.Z, P = add(carry.P, add(mul(front, (release.push and 9 or 3) * follow), mul(up, (release.push and -1 or -9) * follow))) }
			mulNow = item.Body.Mul
		end
	end


	local out = {}

	for _, side in ipairs({ "L", "R" }) do
		local s = side == "L" and 1 or -1
		local upper, fore, hand = now(bone(side, "UpperArm")), now(bone(side, "Forearm")), now(bone(side, "Hand"))
		if not upper or not fore or not hand then return end

		local target = P.GripItem(item, log, side, mulNow, item.Body.Gap, 1 - grip, c.Angle, c.Spread)

		if arms < 1 then target = blend(hand, target, arms) end

		local pole = norm(add(mul(front, -0.45), add(mul(left, s * 0.5), mul(up, -0.75))))
		local reached = P.Arm(out, side, upper.P, target, pole, len(sub(fore.P, upper.P)), len(sub(hand.P, fore.P)), false)

		P.Fingers(out, side, reached, grip * arms, offsets, item.box ~= nil)
	end

	for name, m in pairs(out) do
		local i = index[name]
		if i then set[i] = m end
	end

	return P.Propagate(body.count, body.parents, worlds, set), log, mulNow, held
end

