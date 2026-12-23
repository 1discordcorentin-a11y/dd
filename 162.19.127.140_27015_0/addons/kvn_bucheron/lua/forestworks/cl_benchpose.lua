-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/cl_benchpose.lua



















ForestWorks = ForestWorks or {}
local FW = ForestWorks
FW.BenchPose = FW.BenchPose or {}
local B = FW.BenchPose

local abs, floor, max, min, sin, cos, sqrt, pi = math.abs, math.floor, math.max, math.min, math.sin, math.cos, math.sqrt, math.pi
local atan2 = math.atan2 or function(y, x) return math.atan(y, x) end

local TOP = 37.5
local THICK, WIDTH, PLANK = 2.96, 6.16, 58.6
local BOARD_LEN = 42.2
local STACK_X = -6
local CUT_Y, OFFCUT = -36, 4
local SLIDE = 18.9
local CENTER = { 9.8, 0, TOP }

B.TOP, B.CENTER, B.BOARD_LEN = TOP, CENTER, BOARD_LEN




local function clamp(x, a, b) return x < a and a or (x > b and b or x) end
local function smooth(t) t = clamp(t, 0, 1) return t * t * (3 - 2 * t) end
local function easeOut(t) t = clamp(t, 0, 1) return 1 - (1 - t) ^ 3 end
local function easeIn(t) t = clamp(t, 0, 1) return t * t * t end
local function lerp(a, b, t) return a + (b - a) * t end
local function vlerp(a, b, t) return { lerp(a[1], b[1], t), lerp(a[2], b[2], t), lerp(a[3], b[3], t) } end
local function vadd(a, b) return { a[1] + b[1], a[2] + b[2], a[3] + b[3] } end
local function vsub(a, b) return { a[1] - b[1], a[2] - b[2], a[3] - b[3] } end
local function hash(n) local x = sin(n * 12.9898 + 4.1414) * 43758.5453 return x - floor(x) end
local function rad(d) return d * pi / 180 end


local function rz(a) a = rad(a) local c, s = cos(a), sin(a) return { { c, -s, 0 }, { s, c, 0 }, { 0, 0, 1 } } end
local function ry(a) a = rad(a) local c, s = cos(a), sin(a) return { { c, 0, s }, { 0, 1, 0 }, { -s, 0, c } } end
local function rx(a) a = rad(a) local c, s = cos(a), sin(a) return { { 1, 0, 0 }, { 0, c, -s }, { 0, s, c } } end

local function mm(a, b)
	local o = {}
	for i = 1, 3 do
		o[i] = {}
		for j = 1, 3 do o[i][j] = a[i][1] * b[1][j] + a[i][2] * b[2][j] + a[i][3] * b[3][j] end
	end
	return o
end

local function mv(m, v) return { m[1][1] * v[1] + m[1][2] * v[2] + m[1][3] * v[3], m[2][1] * v[1] + m[2][2] * v[2] + m[2][3] * v[3], m[3][1] * v[1] + m[3][2] * v[2] + m[3][3] * v[3] } end

local function rot(p, y, r) return mm(rz(y), mm(ry(p), rx(r))) end
B.Rot = rot


local function angles(m)
	local fx, fy, fz = m[1][1], m[2][1], m[3][1]
	local xy = sqrt(fx * fx + fy * fy)
	local p, y, r = atan2(-fz, xy), 0, 0

	if xy > 0.001 then
		y, r = atan2(fy, fx), atan2(m[3][2], m[3][3])
	else
		y = atan2(-m[1][2], m[2][2])
	end

	return { p * 180 / pi, y * 180 / pi, r * 180 / pi }
end
B.Angles = angles


local function quat(m)
	local t = m[1][1] + m[2][2] + m[3][3]
	local w, x, y, z

	if t > 0 then
		local s = sqrt(t + 1) * 2
		w, x, y, z = 0.25 * s, (m[3][2] - m[2][3]) / s, (m[1][3] - m[3][1]) / s, (m[2][1] - m[1][2]) / s
	elseif m[1][1] > m[2][2] and m[1][1] > m[3][3] then
		local s = sqrt(1 + m[1][1] - m[2][2] - m[3][3]) * 2
		w, x, y, z = (m[3][2] - m[2][3]) / s, 0.25 * s, (m[1][2] + m[2][1]) / s, (m[1][3] + m[3][1]) / s
	elseif m[2][2] > m[3][3] then
		local s = sqrt(1 + m[2][2] - m[1][1] - m[3][3]) * 2
		w, x, y, z = (m[1][3] - m[3][1]) / s, (m[1][2] + m[2][1]) / s, 0.25 * s, (m[2][3] + m[3][2]) / s
	else
		local s = sqrt(1 + m[3][3] - m[1][1] - m[2][2]) * 2
		w, x, y, z = (m[2][1] - m[1][2]) / s, (m[1][3] + m[3][1]) / s, (m[2][3] + m[3][2]) / s, 0.25 * s
	end

	return { w, x, y, z }
end

local function unquat(q)
	local w, x, y, z = q[1], q[2], q[3], q[4]
	return {
		{ 1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w) },
		{ 2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w) },
		{ 2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y) },
	}
end

local function slerp(a, b, t)
	local qa, qb = quat(a), quat(b)
	local d = qa[1] * qb[1] + qa[2] * qb[2] + qa[3] * qb[3] + qa[4] * qb[4]

	if d < 0 then qb, d = { -qb[1], -qb[2], -qb[3], -qb[4] }, -d end

	local q

	if d > 0.9995 then
		q = { lerp(qa[1], qb[1], t), lerp(qa[2], qb[2], t), lerp(qa[3], qb[3], t), lerp(qa[4], qb[4], t) }
	else
		local th = math.acos(d)
		local sa, sb = sin((1 - t) * th) / sin(th), sin(t * th) / sin(th)
		q = { qa[1] * sa + qb[1] * sb, qa[2] * sa + qb[2] * sb, qa[3] * sa + qb[3] * sb, qa[4] * sa + qb[4] * sb }
	end

	local n = sqrt(q[1] ^ 2 + q[2] ^ 2 + q[3] ^ 2 + q[4] ^ 2)

	return unquat({ q[1] / n, q[2] / n, q[3] / n, q[4] / n })
end


local function pose(pos, m) return { pos = pos, m = m } end

local function arc(a, b, t, lift)
	local e = smooth(t)
	local p = vlerp(a.pos, b.pos, e)
	p[3] = p[3] + sin(e * pi) * (lift or 8)

	return pose(p, slerp(a.m, b.m, e))
end




local REST = {

	Hammer = pose({ 17, 27.5, TOP + 1.4 }, { { 0, 0, -1 }, { 1, 0, 0 }, { 0, -1, 0 } }),

	BenchPlane = pose({ 9, 31.2, TOP }, rot(0, 180, 0)),

	BenchSaw = pose({ -11, -8, TOP + 0.75 }, { { 0, 0, -1 }, { 1, 0, 0 }, { 0, -1, 0 } }),

	BenchSquare = pose({ 20, -26.5, TOP }, rot(0, 0, 0)),
	BenchPencil = pose({ 15, -31, TOP + 0.28 }, rot(0, 0, 0)),
	BenchRag = pose({ 6, -28.5, TOP }, rot(0, 20, 0)),
	BenchOil = pose({ -14, -28, TOP }, rot(0, 35, 0)),
}
B.Rest = REST
B.PLANK, B.WIDTH, B.THICK = PLANK, WIDTH, THICK
local ORDER = { "Hammer", "BenchPlane", "BenchSaw", "BenchSquare", "BenchPencil", "BenchRag", "BenchOil" }




local function cross(a, b) return { a[2] * b[3] - a[3] * b[2], a[3] * b[1] - a[1] * b[3], a[1] * b[2] - a[2] * b[1] } end
local function vscale(a, k) return { a[1] * k, a[2] * k, a[3] * k } end
local function norm(a) local l = sqrt(a[1] ^ 2 + a[2] ^ 2 + a[3] ^ 2) return { a[1] / l, a[2] / l, a[3] / l } end
local function columns(x, y, z) return { { x[1], y[1], z[1] }, { x[2], y[2], z[2] }, { x[3], y[3], z[3] } } end


local function around(axis, degrees)
	local a = rad(degrees)
	local c, s, k = cos(a), sin(a), 1 - cos(a)
	local x, y, z = axis[1], axis[2], axis[3]

	return {
		{ c + x * x * k, x * y * k - z * s, x * z * k + y * s },
		{ y * x * k + z * s, c + y * y * k, y * z * k - x * s },
		{ z * x * k - y * s, z * y * k + x * s, c + z * z * k },
	}
end


local HAMMER_FACE = { 5.8, 0, 22.6 }
local NAIL_LEN, NAIL_IN = 2.72, 2.55


local function strikeAxes(spot, d)
	local toward

	if abs(d[3]) > 0.7 then
		toward = { 1, 0, 0 }
	elseif abs(d[2]) > 0.7 then
		toward = { 1, 0, 0.22 }
	else
		toward = { 0, spot[2] >= 0 and 1 or -1, 0.45 }
	end


	local dot = toward[1] * d[1] + toward[2] * d[2] + toward[3] * d[3]
	local h = norm({ toward[1] - d[1] * dot, toward[2] - d[2] * dot, toward[3] - d[3] * dot })
	local z = vscale(h, -1)

	return { m = columns(d, cross(z, d), z), axis = norm(cross(h, d)) }
end


local function hammerAt(nail, sunk, raise)
	local face = vsub(nail.spot, vscale(nail.d, (NAIL_LEN - NAIL_IN * sunk) * nail.size))
	local grip = vsub(face, mv(nail.axes.m, HAMMER_FACE))

	return pose(grip, mm(around(nail.axes.axis, raise), nail.axes.m))
end

local function nailPose(nail, sunk, back)
	local z = vscale(nail.d, -1)
	local x = abs(z[3]) > 0.7 and { 1, 0, 0 } or { 0, 0, 1 }
	local y = norm(cross(z, x))
	x = cross(y, z)

	local m = mm(columns(x, y, z), rot(nail.tilt[1] * (1 - sunk), 0, nail.tilt[2] * (1 - sunk)))

	return pose(vadd(nail.spot, vscale(nail.d, NAIL_IN * nail.size * sunk - back)), m)
end


local SAW_TOOTH, SAW_PITCH = { 9, 0, 0.6 }, 34
local SAW_M = rot(SAW_PITCH, 180, 0)

local function sawAt(contact, stroke)
	return pose(vsub(contact, mv(SAW_M, vadd(SAW_TOOTH, { stroke, 0, 0 }))), SAW_M)
end




local GENERIC = {
	scale = 0.5, size = { 18, 24, 12 }, finish = "oil",
	top = { x0 = -9, x1 = 9, y0 = -12, y1 = 12, z = 12 },
	parts = { { c = { 0, 0, 6 }, s = { 18, 24, 12 }, from = { 0, 0, 1 } } },
	steps = { { parts = { 1 }, box = { 0, 0, 0 }, nails = { { { 6, 9, 12 }, { 0, 0, -1 } }, { { -6, -9, 12 }, { 0, 0, -1 } } } } },
}


local SAW_TIME, PART_TIME, NAIL_TIME, SPLIT_TIME, REACH_TIME = 1.45, 0.3, 0.45, 0.25, 0.4

local function demand(data, cuts, cap)
	local total = cuts * SAW_TIME

	for _, step in ipairs(data.steps) do
		local nails = min(cap, #step.nails)

		total = total + SPLIT_TIME + #step.parts * PART_TIME + (nails > 0 and nails * NAIL_TIME + REACH_TIME or 0)
	end

	return total
end


local function sideBySide(nails, n)
	local out, used = {}, {}

	for i = 1, n do
		if not used[i] then
			local a = nails[i][2]

			for j = i, n do
				local b = nails[j][2]

				if not used[j] and a[1] * b[1] + a[2] * b[2] + a[3] * b[3] > 0.7 then
					used[j] = true
					out[#out + 1] = nails[j]
				end
			end
		end
	end

	return out
end





function B.Plan(duration, data)
	duration = max(3, tonumber(duration) or 10)
	data = data or GENERIC

	local plan = { duration = duration, events = {}, data = data, cycles = {}, nails = {}, flights = {}, curls = {}, blank = data.blank, stack = #data.steps }
	local events = plan.events
	local function event(time, kind, pos, strength) events[#events + 1] = { t = time, kind = kind, pos = pos, s = strength or 1 } end
	local function onBench(p) return vadd(CENTER, p) end

	local tail = min(0.5, duration * 0.05)
	local mark = clamp(duration * 0.07, 0.5, 1.7)
	local planeTime = data.top and data.finish == "oil" and clamp(duration * (data.blank and 0.3 or 0.15), 0.8, 4.8) or 0
	local oil = data.top and data.finish ~= "none" and clamp(duration * 0.11, 0.6, 3.6) or 0
	local extraTime = data.extras and clamp(duration * 0.07, 0.4, 2.2) or 0
	local work = duration - tail - mark - planeTime - oil - extraTime

	if work < 1.8 then
		local k = max(0.3, (duration - 1.8) / (duration - work))
		tail, mark, planeTime, oil, extraTime = tail * k, mark * k, planeTime * k, oil * k, extraTime * k
		work = duration - tail - mark - planeTime - oil - extraTime
	end


	local cuts, cap = #data.steps, 8

	while cap > 2 and demand(data, cuts, cap) > work do cap = cap - 1 end
	while cuts > 1 and demand(data, cuts, cap) > work do cuts = cuts - 1 end
	while cap > 1 and demand(data, cuts, cap) > work do cap = cap - 1 end

	local k = work / demand(data, cuts, cap)


	local count = #data.parts
	local shown = {}

	for i = 1, count do shown[i] = "1" end

	plan.none = table.concat(shown)
	plan.only, plan.landed = {}, {}

	for i = 1, count do
		local only = {}
		for j = 1, count do only[j] = j == i and "0" or "1" end
		plan.only[i] = table.concat(only)
	end

	local t = 0

	local function fly(index, t0, flight, zbase)
		local part = data.parts[index]
		local f = { index = index, part = part, t0 = t0, t1 = t0 + flight, zbase = zbase, lift = 4 + part.c[3] * 0.35 }

		f.goal = onBench(part.c)
		f.pre = vadd(f.goal, vscale(part.from, 5.5))
		f.lie = part.at and rot(part.lie[1], part.lie[2], part.lie[3]) or nil
		f.start = part.at and { STACK_X + part.at[1], part.at[2], zbase + part.at[3] } or { STACK_X, 0, zbase + THICK / 2 }

		plan.flights[#plan.flights + 1] = f
		shown[index] = "0"
		plan.landed[#plan.landed + 1] = { t = f.t1, mask = table.concat(shown) }
		event(t0 + flight * 0.94, "part", f.goal, clamp((part.s[1] * part.s[2] * part.s[3]) ^ (1 / 3) / 8, 0.35, 1))

		return f
	end

	for i, step in ipairs(data.steps) do

		local c = { index = i, t0 = t, step = step, sawn = i <= cuts, boardTop = TOP + THICK * (plan.stack - i + 1) }

		if c.sawn then
			local span = SAW_TIME * k
			local slide = min(0.34, span * 0.18)

			c.slide = { t, t + slide }
			t = t + slide

			if i == 1 then
				c.mark = { t, t + mark }
				t = t + mark
			end

			local approach = min(0.3, span * 0.18)
			c.sawIn = { t, t + approach }
			t = t + approach

			local strokes = span - slide - approach
			local n = max(2, floor(strokes / 0.4 + 0.5))
			c.strokes = { t0 = t, t1 = t + strokes, n = n }

			for q = 1, n do
				local s0 = t + strokes * (q - 1) / n
				event(s0, "saw", { STACK_X, CUT_Y, c.boardTop }, q / n)
				event(s0 + strokes / n * 0.5, "sawdust", { STACK_X, CUT_Y - 0.5, c.boardTop - THICK * q / n }, 1)
			end

			t = t + strokes
			c.cut = t
			c.sawOut = { t, t + 0.4 }
			event(t + 0.42, "offcut", { STACK_X, CUT_Y - 5, 0 }, 1)
		else
			c.cut, c.slide = t, { t, t }
		end


		c.split = { t, t + SPLIT_TIME * k }
		t = c.split[2]
		event(c.split[1] + (c.split[2] - c.split[1]) * 0.5, "split", { STACK_X, 0, c.boardTop - THICK }, 1)


		local parts = #step.parts
		local span = parts * PART_TIME * k
		local flight = min(span, clamp(PART_TIME * k * 1.8, 0.34, 1.1))
		local gap = parts > 1 and (span - flight) / (parts - 1) or 0

		c.flights = {}
		for q, index in ipairs(step.parts) do c.flights[q] = fly(index, t + gap * (q - 1), flight, c.boardTop - THICK) end

		c.gone = t
		t = t + span


		local nails = min(cap, #step.nails)

		if nails > 0 then
			local total = (nails * NAIL_TIME + REACH_TIME) * k
			local travel = min(0.34, total * 0.14)
			local per = (total - 2 * travel) / nails
			local order = sideBySide(step.nails, nails)

			c.hammerIn = { t, t + travel }
			t = t + travel
			c.nails = {}

			for q = 1, nails do
				local spot, d = onBench(order[q][1]), order[q][2]
				local move = min(0.42, per * 0.42)
				local hits = clamp(floor((per - move) / 0.24), 1, 3)
				local period = (per - move) / hits
				local nail = {
					spot = spot, d = d, t0 = t, move = move, period = period, count = hits, hits = {},
					size = clamp(data.scale * 1.1, 0.34, 0.62), axes = strikeAxes(spot, d),
					tilt = { (hash(i * 7 + q) - 0.5) * 8, (hash(i * 11 + q) - 0.5) * 8 },
				}

				nail.appear = q == 1 and c.hammerIn[1] + travel * 0.5 or t + move * 0.25

				for h = 1, hits do
					nail.hits[h] = t + move + period * (h - 0.25)
					event(nail.hits[h], "hit", vsub(spot, vscale(d, (NAIL_LEN - NAIL_IN * h / hits) * nail.size)), h / hits)
				end

				c.nails[q] = nail
				plan.nails[#plan.nails + 1] = nail
				t = t + per
			end

			c.hammerOut = { t, t + travel }
			t = t + travel
		end

		c.t1 = t
		plan.cycles[i] = c
	end


	local top = data.top

	if top then
		local lx, ly = top.x1 - top.x0, top.y1 - top.y0
		local alongY = ly >= lx
		local half = (alongY and ly or lx) / 2

		plan.surface = {
			mid = onBench({ (top.x0 + top.x1) / 2, (top.y0 + top.y1) / 2, top.z }),
			alongY = alongY, half = half, side = (alongY and lx or ly) / 2,
			reach = max(1.5, half - (half > 12 and 8.3 or 4)),
		}
	end

	if planeTime > 0 then
		local s = plan.surface
		local passIn = min(0.36, planeTime * 0.16)
		local passes = max(1, floor((planeTime - 2 * passIn) / 1.0))
		local passTime = (planeTime - 2 * passIn) / passes

		plan.plane = { t0 = t, t1 = t + planeTime, inT = passIn, passes = passes, lanes = {} }

		for q = 1, passes do
			local p0 = t + passIn + passTime * (q - 1)
			local lane = passes > 1 and not data.blank and ((q - 1) / (passes - 1) * 2 - 1) * max(0, s.side - 2.7) or 0

			plan.plane.lanes[q] = -lane
			event(p0, "plane", s.mid, 1)


			local land = { CENTER[1] - data.size[1] / 2 - 3 - hash(q * 9.3) * 5, (hash(q * 5.1) - 0.5) * min(34, data.size[2] + 8), TOP }

			plan.curls[q] = { release = p0 + passTime * 0.6, land = land, yaw = hash(q * 2.3) * 360, size = 0.85 + hash(q * 4.4) * 0.3, lane = -lane }
			event(p0 + passTime * 0.6 + 0.4, "curl", land, 0.6)
		end

		t = t + planeTime
	end

	if oil > 0 then
		plan.oil = { t0 = t, t1 = t + oil, inT = min(0.36, oil * 0.22), tint = data.finish == "oil" }
		for q = 0, 2 do event(t + plan.oil.inT + (oil - 2 * plan.oil.inT) * q / 3, "rag", plan.surface.mid, 1) end
		t = t + oil
	end


	if data.extras then
		local n = #data.extras
		local flight = min(extraTime, max(0.35, extraTime / n * 1.6))
		local gap = n > 1 and (extraTime - flight) / (n - 1) or 0

		for q, index in ipairs(data.extras) do
			local f = fly(index, t + gap * (q - 1), flight, TOP)
			f.extra, f.lie, f.start = true, nil, { 15, -12, 27 }
		end

		t = t + extraTime
	end

	plan.done = t

	table.sort(plan.landed, function(a, b) return a.t < b.t end)
	table.sort(events, function(a, b) return a.t < b.t end)

	return plan
end




local function item(list, key, p, extra)
	local o = extra or {}

	o.key, o.pos, o.ang = key, p.pos, angles(p.m)
	list[#list + 1] = o
end

local function within(span, t) return span and t >= span[1] and t < span[2] end
local function frac(span, t) return clamp((t - span[1]) / max(0.001, span[2] - span[1]), 0, 1) end


local BOARD_M = rot(0, 90, 0)
local IDENTITY = rot(0, 0, 0)


local FRAME_TINT = { 0.60, 0.48, 0.41 }

local function board(list, center, length, width, height, m, wood)
	item(list, "PlankBoard", pose(center, m or BOARD_M), { species = not wood, tint = wood and FRAME_TINT or nil, mul = { length / PLANK, (width or WIDTH) / WIDTH, (height or THICK) / THICK } })
end

local function sawStroke(c, t)
	local s = c.strokes
	local x = clamp((t - s.t0) / (s.t1 - s.t0), 0, 1) * s.n
	local k = min(s.n - 1, floor(x))
	local f = x - k


	local function reach(i) return i < 2 and 2.6 or 5 end
	local amp, nextAmp = reach(k), reach(k + 1)
	local at = f < 0.58 and -amp + 2 * amp * smooth(f / 0.58) or lerp(amp, -nextAmp, smooth((f - 0.58) / 0.42))


	return at, THICK * clamp((k + smooth(f / 0.58)) / s.n, 0, 1)
end


local function offcut(list, i, c, t)
	local f = clamp((t - c.cut) / 0.42, 0, 1)
	local land = { STACK_X + (hash(i) - 0.5) * 6, CUT_Y - 4 - hash(i + 3) * 5, 0 }
	local start = { STACK_X, CUT_Y - OFFCUT / 2, c.boardTop - THICK }
	local bounce = f >= 1 and sin(clamp((t - c.cut - 0.42) / 0.2, 0, 1) * pi) * 0.9 or 0
	local tip = sin(f * pi * 0.5) * 100 * (1 - f)

	board(list, { lerp(start[1], land[1], f), lerp(start[2], land[2], f), lerp(start[3], land[3], easeIn(f)) + bounce }, OFFCUT, nil, nil, mm(rz(90 + hash(i + 9) * 70 * f), ry(tip)), c.step.frame)
end


local function strike(u, first, last)
	if u < 0.42 then return lerp(first and 30 or 12, 56, smooth(u / 0.42)) end
	if u < 0.5 then return 56 end
	if u < 0.75 then return 56 * (1 - easeIn((u - 0.5) / 0.25)) end

	return lerp(0, last and 8 or 12, easeOut((u - 0.75) / 0.25))
end

local function hammerTool(c, t, over, height)
	local nails = c.nails
	if not nails or t < c.hammerIn[1] or t >= c.hammerOut[2] then return end

	if t < c.hammerIn[2] then return arc(REST.Hammer, hammerAt(nails[1], 0, 30), frac(c.hammerIn, t), over) end
	if t >= c.hammerOut[1] then return arc(hammerAt(nails[#nails], 1, 8), REST.Hammer, frac(c.hammerOut, t), over) end

	local q = 1
	while nails[q + 1] and t >= nails[q + 1].t0 do q = q + 1 end

	local nail = nails[q]
	local since = t - nail.t0 - nail.move

	if since < 0 then
		local last = nails[q - 1]
		if not last then return hammerAt(nail, 0, 30) end


		local same = last.d[1] * nail.d[1] + last.d[2] * nail.d[2] + last.d[3] * nail.d[3] > 0.7
		local lift = same and 5 or 8 + max(0, height - (min(last.spot[3], nail.spot[3]) - TOP))

		return arc(hammerAt(last, 1, 8), hammerAt(nail, 0, 30), (t - nail.t0) / nail.move, lift)
	end

	local h = clamp(floor(since / nail.period) + 1, 1, nail.count)
	local u = clamp(since / nail.period - (h - 1), 0, 1)

	return hammerAt(nail, (u < 0.75 and h - 1 or h) / nail.count, strike(u, h == 1, h == nail.count))
end

function B.Frame(plan, t)
	local items = {}
	local data = plan.data
	local product = { moving = {}, mask = plan.none, landed = 0 }
	local out = { items = items, product = product }
	local cycles = plan.cycles


	for _, c in ipairs(cycles) do
		if t < (c.sawn and c.slide[1] or c.split[1]) then board(items, { STACK_X, 0, c.boardTop - THICK }, c.sawn and BOARD_LEN or BOARD_LEN - OFFCUT, nil, nil, nil, c.step.frame) end
	end


	local sawn, cuts = 0, 0

	for i, c in ipairs(cycles) do
		if c.sawn then
			cuts = cuts + 1
			if t >= c.strokes.t0 then sawn = sawn + clamp((t - c.strokes.t0) / (c.strokes.t1 - c.strokes.t0), 0, 1) end
			if t >= c.cut then offcut(items, i, c, t) end
		end
	end

	if sawn > 0 then
		local g = sawn / cuts
		items[#items + 1] = { key = "SawDust", pos = { STACK_X, CUT_Y - 1.5, 0 }, ang = { 0, 0, 0 }, mul = { 0.1 + 0.3 * g, 0.1 + 0.3 * g, 0.08 + 0.26 * g } }
	end


	for _, c in ipairs(cycles) do
		local bottom = c.boardTop - THICK

		if c.sawn and t >= c.slide[1] and t < c.cut then
			local f = frac(c.slide, t)

			board(items, { STACK_X, -SLIDE * smooth(f), bottom + sin(f * pi) * 0.5 }, BOARD_LEN, nil, nil, nil, c.step.frame)


			local x0, x1 = STACK_X + WIDTH / 2 - 0.3, STACK_X - WIDTH / 2 + 0.3

			if c.mark then
				local g = smooth((frac(c.mark, t) - 0.35) / 0.4)
				if g > 0 then out.line = { x0 = x0, x1 = lerp(x0, x1, g), y = CUT_Y, z = c.boardTop } end
			elseif t >= c.slide[2] then
				out.line = { x0 = x0, x1 = x1, y = CUT_Y, z = c.boardTop }
			end

			if t >= c.strokes.t0 then
				local _, depth = sawStroke(c, t)
				out.kerf = { x = STACK_X, y = CUT_Y, z = c.boardTop, depth = depth, width = WIDTH }
			end
		elseif t >= c.cut and t < c.gone then

			local g = frac(c.split, t)
			local rest = BOARD_LEN - OFFCUT
			local back = c.sawn and (-SLIDE + OFFCUT / 2) * (1 - smooth(g / 0.6)) or 0
			local open = smooth((g - 0.45) / 0.55)
			local box = c.step.box

			if plan.blank then
				board(items, { STACK_X, back, bottom }, lerp(rest, plan.blank[2], open), lerp(WIDTH, plan.blank[1], open), lerp(THICK, plan.blank[3], open))
			elseif box[1] <= 0 then
				board(items, { STACK_X, back, bottom }, rest, nil, nil, nil, c.step.frame)
			else
				board(items, { STACK_X, back, bottom }, lerp(rest, max(6, box[2]), open), lerp(WIDTH, min(WIDTH, box[1]), open), THICK * max(0.03, 1 - open), nil, c.step.frame)
			end
		end
	end


	for _, l in ipairs(plan.landed) do
		if t >= l.t then product.mask, product.landed = l.mask, product.landed + 1 end
	end

	product.visible = product.landed > 0

	local function move(index, center, m, size)
		product.moving[#product.moving + 1] = {
			index = index, body = plan.only[index], ang = angles(m), mul = size,
			pos = vsub(center, mv(m, vscale(data.parts[index].c, size))),
		}
	end

	for _, c in ipairs(cycles) do
		if t >= c.split[1] and t < c.t1 and not plan.blank then
			local g = t < c.gone and smooth((frac(c.split, t) - 0.45) / 0.55) or 1
			local whole

			for _, f in ipairs(c.flights) do
				if t < f.t0 then
					if not f.lie then
						whole = f
					elseif g > 0 then
						local s = 0.35 + 0.65 * g
						local base = { STACK_X, 0, f.zbase }

						move(f.index, vadd(base, vscale(vsub(f.start, base), s)), f.lie, s)
					end
				end
			end


			if whole and t >= c.gone then board(items, { STACK_X, 0, whole.zbase }, BOARD_LEN - OFFCUT, nil, nil, nil, c.step.frame) end
		end
	end

	for _, f in ipairs(plan.flights) do
		if t >= f.t0 and t < f.t1 then
			local g = (t - f.t0) / (f.t1 - f.t0)
			local e = smooth(g / 0.64)

			if plan.blank and not f.extra then

				local p = vlerp({ STACK_X, 0, f.zbase }, { CENTER[1], 0, TOP }, smooth(g))
				p[3] = p[3] + sin(smooth(g) * pi) * 5
				board(items, p, plan.blank[2], plan.blank[1], plan.blank[3])
			else
				local size = f.lie and 1 or 0.15 + 0.85 * smooth(g / 0.5)
				local center

				if f.extra then

					local c1 = { 36, f.goal[2] * 0.5, f.pre[3] + 8 }
					center = vlerp(vlerp(f.start, c1, e), vlerp(c1, f.pre, e), e)
				else
					center = vlerp(f.start, f.pre, e)
					center[3] = center[3] + sin(e * pi) * f.lift
				end

				if g > 0.6 then center = vlerp(center, f.goal, easeIn((g - 0.6) / 0.34)) end

				move(f.index, center, f.lie and slerp(f.lie, IDENTITY, smooth(g / 0.6)) or IDENTITY, size)
			end
		end
	end


	if data.lift and t >= cycles[1].split[1] then
		local g = smooth((t - cycles[1].split[1]) / max(0.1, cycles[1].split[2] - cycles[1].split[1]))

		for s = -1, 1, 2 do
			local p = vlerp({ STACK_X, s * 8, cycles[1].boardTop }, { CENTER[1], s * data.size[2] * 0.3, TOP }, g)
			p[3] = p[3] + sin(g * pi) * 5
			board(items, p, (data.size[1] - 2) * (0.2 + 0.8 * g), 1.8, data.lift, IDENTITY)
		end
	end


	for _, nail in ipairs(plan.nails) do
		if t >= nail.appear then
			local sunk = 0

			for h, impact in ipairs(nail.hits) do
				if t >= impact then sunk = h / nail.count end
			end

			local s = nail.size

			item(items, "BenchNail", nailPose(nail, sunk, (1 - clamp((t - nail.appear) / 0.12, 0, 1)) * 1.2), { mul = { s, s, s }, nail = true, sunk = sunk >= 1 })
		end
	end




	local tools = {}
	for key, p in pairs(REST) do tools[key] = p end

	local over = 7 + data.size[3] * 0.4

	for _, c in ipairs(cycles) do

		if within(c.mark, t) then
			local f = frac(c.mark, t)
			local sq = pose({ STACK_X + WIDTH / 2, CUT_Y, c.boardTop }, IDENTITY)

			if f < 0.25 then tools.BenchSquare = arc(REST.BenchSquare, sq, f / 0.25, 5)
			elseif f < 0.82 then tools.BenchSquare = sq
			else tools.BenchSquare = arc(sq, REST.BenchSquare, (f - 0.82) / 0.18, 5) end

			local lean = rot(-55, 180, 0)
			local x0, x1 = STACK_X + WIDTH / 2 - 0.3, STACK_X - WIDTH / 2 + 0.3
			local function trace(x) return pose({ x, CUT_Y - 0.15, c.boardTop + 0.05 }, lean) end

			if f < 0.15 then tools.BenchPencil = REST.BenchPencil
			elseif f < 0.35 then tools.BenchPencil = arc(REST.BenchPencil, trace(x0), (f - 0.15) / 0.2, 6)
			elseif f < 0.75 then tools.BenchPencil = trace(lerp(x0, x1, smooth((f - 0.35) / 0.4)))
			else tools.BenchPencil = arc(trace(x1), REST.BenchPencil, (f - 0.75) / 0.25, 6) end
		end


		if c.sawn then
			local contact = { STACK_X, CUT_Y, c.boardTop }

			if within(c.sawIn, t) then
				tools.BenchSaw = arc(REST.BenchSaw, sawAt(contact, -2.6), frac(c.sawIn, t), 12)
			elseif t >= c.strokes.t0 and t < c.strokes.t1 then
				local stroke, depth = sawStroke(c, t)
				tools.BenchSaw = sawAt({ contact[1], contact[2], contact[3] - depth }, stroke)
			elseif within(c.sawOut, t) then
				tools.BenchSaw = arc(sawAt({ contact[1], contact[2], contact[3] - THICK }, c.strokes.n > 2 and -5 or -2.6), REST.BenchSaw, frac(c.sawOut, t), 12)
			end
		end

		tools.Hammer = hammerTool(c, t, over, data.size[3]) or tools.Hammer
	end


	local s, P = plan.surface, plan.plane

	local function along(d, lane, lift)
		local m = s.alongY and rot(0, 90, 0) or rot(0, 180, 0)
		local p = s.alongY and { s.mid[1] + lane, s.mid[2] + d, s.mid[3] + lift } or { s.mid[1] - d, s.mid[2] + lane, s.mid[3] + lift }

		return pose(p, m)
	end

	if P then
		local ride = plan.blank and plan.blank[3] - (s.mid[3] - TOP) or 0
		local passTime = (P.t1 - P.t0 - 2 * P.inT) / P.passes
		local x = (t - P.t0 - P.inT) / passTime
		local k = clamp(floor(x), 0, P.passes - 1)
		local f = clamp(x - k, 0, 1)
		local level = ride * (1 - (k + 1) / P.passes)
		local g = smooth(f / 0.6)

		if t >= P.t0 and t < P.t0 + P.inT then
			tools.BenchPlane = arc(REST.BenchPlane, along(-s.reach, P.lanes[1], ride + 0.4), (t - P.t0) / P.inT, over)
		elseif t >= P.t1 - P.inT and t < P.t1 then
			tools.BenchPlane = arc(along(-s.reach, P.lanes[P.passes], 0.4), REST.BenchPlane, (t - (P.t1 - P.inT)) / P.inT, over)
		elseif t >= P.t0 and t < P.t1 then
			local lane, nextLane = P.lanes[k + 1], P.lanes[k + 2] or P.lanes[k + 1]

			if f < 0.6 then

				local p = along(lerp(-s.reach, s.reach, g), lane, level)
				local size = (0.2 + 0.8 * g) * plan.curls[k + 1].size

				tools.BenchPlane = p
				item(items, "BenchCurl", pose(vadd(p.pos, mv(p.m, { 2.2, 0, 3.4 })), p.m), { mul = { size, 0.6 + 0.4 * g, size }, species = true })
			else

				local r = smooth((f - 0.6) / 0.4)
				tools.BenchPlane = along(lerp(s.reach, -s.reach, r), lerp(lane, nextLane, r), level + sin(r * pi) * 1.8 + 0.4 * r)
			end
		end


		if plan.blank and product.visible then
			local last = k == P.passes - 1 and t >= P.t0 + P.inT

			if t < P.t0 + P.inT or not (last and f >= 0.6) and t < P.t1 - P.inT then
				local thin = t < P.t0 + P.inT and 0 or (k + (last and 0 or g)) / P.passes

				product.blank = { pos = { CENTER[1], 0, TOP }, size = { lerp(plan.blank[1], data.size[1] + 0.2, thin), plan.blank[2], plan.blank[3] - ride * thin } }
				product.reveal = last and lerp(-s.half - 2, s.half + 2, g) or -99
			end
		end
	end


	for q, curl in ipairs(plan.curls) do
		if t >= curl.release then
			local f = clamp((t - curl.release) / 0.4, 0, 1)
			local from = along(s.reach, curl.lane, 0)
			local mouth = vadd(from.pos, mv(from.m, { 2.2, 0, 3.4 }))
			local p = vlerp(mouth, curl.land, smooth(f))
			p[3] = lerp(mouth[3], curl.land[3], easeIn(f)) + sin(f * pi) * 3
			local m = mm(rz((s.alongY and 90 or 180) * (1 - f) + curl.yaw * f), rx(sin(f * pi) * 60 * (q % 2 == 0 and 1 or -1)))

			item(items, "BenchCurl", pose(p, m), { mul = { curl.size, 1, curl.size }, species = true })
		end
	end


	local O = plan.oil

	if O then
		product.tint, product.oilAlongY = O.tint, s.alongY

		if t >= O.t1 then
			product.oil = 1
		elseif t >= O.t0 then
			local span, wide = max(0, s.half - 2.5), max(0, s.side - 2.5) * 0.8

			local function wipe(d, w, a)
				local m = mm(rz(a), s.alongY and rot(0, 90, 0) or IDENTITY)
				return pose(s.alongY and { s.mid[1] + w, s.mid[2] + d, s.mid[3] } or { s.mid[1] + d, s.mid[2] + w, s.mid[3] }, m)
			end

			if t < O.t0 + O.inT then
				tools.BenchRag = arc(REST.BenchRag, wipe(-span, 0, 0), (t - O.t0) / O.inT, over)
				product.oil = 0
			elseif t >= O.t1 - O.inT then
				tools.BenchRag = arc(wipe(-span * 0.2, 0, 0), REST.BenchRag, (t - (O.t1 - O.inT)) / O.inT, over)
				product.oil = 1
			else
				local f = (t - O.t0 - O.inT) / (O.t1 - O.t0 - 2 * O.inT)

				if f < 0.7 then
					local g = f / 0.7
					tools.BenchRag = wipe(lerp(-span, span, smooth(g)), sin(g * pi * 4) * wide, sin(g * pi * 8) * 10)
					product.oil = smooth(g)
				else
					local g = (f - 0.7) / 0.3
					tools.BenchRag = wipe(lerp(span, -span * 0.2, smooth(g)), 0, sin(g * pi * 4) * 6)
					product.oil = 1
				end
			end
		end
	end

	for _, key in ipairs(ORDER) do item(items, key, tools[key]) end

	return out
end


function B.Events(plan, t0, t1)
	local list = {}

	for _, e in ipairs(plan.events) do
		if e.t > t1 then break end
		if e.t > t0 then list[#list + 1] = e end
	end

	return list
end


function B.RestItems()
	local items = {}

	for _, key in ipairs(ORDER) do item(items, key, REST[key]) end

	return items
end

