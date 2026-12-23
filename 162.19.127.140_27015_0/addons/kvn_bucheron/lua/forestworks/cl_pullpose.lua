-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/cl_pullpose.lua









local FW = ForestWorks
local P = FW.CarryPose

FW.PullPose = FW.PullPose or {}
local Q = FW.PullPose

local add, sub, mul, mad, dot, cross, len, norm = P.add, P.sub, P.mul, P.mad, P.dot, P.cross, P.len, P.norm
local spin, clamp = P.spin, P.clamp
local pi = math.pi

Q.Body = {
	Lean = 20,
	Rest = 5,
	Head = 0.85,
}


function Q.Bar(pos, angles)
	return P.mulM({ X = angles.X, Y = angles.Y, Z = angles.Z, P = pos }, { X = { 0, 1, 0 }, Y = { -1, 0, 0 }, Z = { 0, 0, 1 }, P = { FW.CartPull.Handle[1], 0, FW.CartPull.Handle[3] } })
end







function Q.BarHand(axis, at, side, toward, inward)
	local s = side == "L" and 1 or -1
	local finger = norm(mad(toward, axis, -dot(toward, axis)), { 0, 0, -1 })
	local zed = inward and mul(inward, s) or mul(axis, s)
	local back = cross(zed, finger)
	local hand = { X = finger, Y = back, Z = zed, P = at }

	hand = spin(hand, back, s * -0.12)
	hand.P = add(at, add(mul(hand.X, -3.2), mul(hand.Y, 2.05)))

	return hand
end


function Q.Grips(bar, left)
	local s = dot(bar.X, left) >= 0 and 1 or -1
	local grip = FW.CartPull.Grip * (bar.k or 1)

	return { L = mad(bar.P, bar.X, s * grip), R = mad(bar.P, bar.X, -s * grip) }
end






function Q.HandWeights(angle)
	local a = math.abs(angle)

	if a < 55 or a > 135 then return { L = 1, R = 1 } end

	return angle > 0 and { L = 1, R = 0 } or { L = 0, R = 1 }
end


function Q.BarAngle(bar, from, front)
	local d = sub(bar.P, from)
	local left = { -front[2], front[1], 0 }

	return math.deg(math.atan2(dot(d, left), dot(d, front)))
end






local function arms(out, bar, shoulders, upper, fore, left, up, offsets, free, weights, rest, elbows)
	local grips = Q.Grips(bar, left)
	local front = cross(left, up)
	local one = weights and (weights.L < 0.5) ~= (weights.R < 0.5)

	for _, side in ipairs({ "L", "R" }) do
		local s = side == "L" and 1 or -1
		local w = weights and weights[side] or 1

		if w > 0.001 then
			local shoulder = shoulders[side]
			local grip = grips[side]

			if one then
				local other = grips[side == "L" and "R" or "L"]
				if len(sub(other, shoulder)) < len(sub(grip, shoulder)) then grip = other end
			end

			local toward = norm(sub(grip, shoulder))
			local along = dot(sub(bar.P, grip), bar.X)
			local hand = Q.BarHand(bar.X, grip, side, toward, mul(bar.X, along >= 0 and 1 or -1))

			if w < 1 and rest and rest[side] then hand = P.blend(rest[side], hand, P.ease(w)) end



			local pole = elbows and elbows(side, toward) or norm(add(mul(front, -0.75), add(mul(left, s * 0.3), mul(up, -0.45))))
			local reached = P.Arm(out, side, shoulder, hand, pole, upper[side], fore[side], free)

			P.Fingers(out, side, reached, w, offsets, "fist")
		end
	end
end






function Q.PoseBody(body, worlds, front, state, offsets)
	local index = body.index
	local up = { 0, 0, 1 }
	local left = { -front[2], front[1], 0 }
	local c = Q.Body
	local lean = (c.Rest + (c.Lean - c.Rest) * clamp(state.speed or 0, 0, 1)) * clamp(state.away or 0, 0, 1) * pi / 180
	local set = {}

	local function turnBone(name, share)
		local i = index["ValveBiped.Bip01_" .. name]
		if i then set[i] = function(m) return spin(m, left, share) end end
	end

	if lean > 0.001 then
		turnBone("Spine", lean * 0.4)
		turnBone("Spine1", lean * 0.35)
		turnBone("Spine2", lean * 0.25)
		turnBone("Head1", -lean * c.Head)
	end

	local changed = P.Propagate(body.count, body.parents, worlds, set)

	local function now(name)
		local i = index[P.BoneName(name[1], name[2])]

		return i and (changed[i] or worlds[i])
	end

	local shoulders, upper, fore, rest = {}, {}, {}, {}

	for _, side in ipairs({ "L", "R" }) do
		local u, f, h = now({ side, "UpperArm" }), now({ side, "Forearm" }), now({ side, "Hand" })
		if not u or not f or not h then return end

		shoulders[side] = u.P
		upper[side], fore[side] = len(sub(f.P, u.P)), len(sub(h.P, f.P))
		rest[side] = h
	end

	local weights = state.hands or Q.HandWeights(Q.BarAngle(state.bar, mul(add(shoulders.L, shoulders.R), 0.5), front))
	local out = {}

	arms(out, state.bar, shoulders, upper, fore, left, up, offsets, false, weights, rest)

	for name, m in pairs(out) do
		local i = index[name]
		if i then set[i] = m end
	end

	return P.Propagate(body.count, body.parents, worlds, set)
end






function Q.SolveFirst(bar, offsets, presence)
	local c = P.First


	local e = P.ease(presence or 1)

	if e < 1 then bar = { X = bar.X, Y = bar.Y, Z = bar.Z, P = { bar.P[1] - 10 * (1 - e), bar.P[2], bar.P[3] - 26 * (1 - e) }, k = bar.k } end
	local left, up = { 0, 1, 0 }, { 0, 0, 1 }
	local shoulders, upper, fore = {}, {}, {}

	for _, side in ipairs({ "L", "R" }) do
		local s = side == "L" and 1 or -1
		shoulders[side] = { c.Shoulder[1], s * c.Shoulder[2], c.Shoulder[3] }
		upper[side], fore[side] = c.Upper, c.Fore
	end

	local out = {}

	arms(out, bar, shoulders, upper, fore, left, up, offsets, true, nil, nil, function(side)
		local s = side == "L" and 1 or -1

		return norm({ c.Pole[1], s * c.Pole[2], c.Pole[3] })
	end)

	return out, shoulders
end

