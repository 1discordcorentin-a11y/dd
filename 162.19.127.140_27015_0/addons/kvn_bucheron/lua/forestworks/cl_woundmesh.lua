-- oink.industries
-- lua source: addons/kvn_bucheron/lua/forestworks/cl_woundmesh.lua









local FW = ForestWorks

FW.WoundMesh = FW.WoundMesh or {}
local W = FW.WoundMesh

local floor, sqrt, abs, max, min, cos, sin, acos, pi = math.floor, math.sqrt, math.abs, math.max, math.min, math.cos, math.sin, math.acos, math.pi


W.Bark = {
	pine = { 140, 101, 78 }, birch = { 222, 214, 202 }, oak = { 115, 102, 85 }, walnut = { 98, 86, 77 },
	poplar = { 171, 174, 155 }, ebony = { 58, 50, 45 }, maple = { 141, 131, 119 }, cherry = { 117, 70, 60 },
}

W.NX, W.NY, W.STEPS = 12, 18, 22
W.Skin = 1.06

local FRESH = { 236, 214, 172 }

local function clamp(v, a, b) return v < a and a or (v > b and b or v) end

local function smooth(t)
	t = clamp(t, 0, 1)

	return t * t * (3 - 2 * t)
end


local function hash(a, b, c)
	local v = sin(a * 127.1 + b * 311.7 + c * 74.7) * 43758.5453

	return v - floor(v)
end

W.Hash = hash

function W.Shape(R, p, even)
	local depth = max(1, p * R * 1.22)
	local top, bottom = 1.6 + p * R * 0.82, 1.1 + p * R * 0.48

	if even then top, bottom = 1.4 + p * R * 0.62, 1.4 + p * R * 0.62 end

	return depth, R - depth, top, bottom
end





local function facet(R, x, y, seed)
	local rowSize = max(1.5, R * 0.23)
	local e = (R - x) / rowSize + 0.35 * sin(y / R * 2.3 + seed)
	local row = floor(e)
	local colSize = R * (0.62 + 0.24 * hash(seed, row, 3))
	local c = y / colSize + hash(seed, row, 5)
	local col = floor(c)
	local u, v = (e - row) * 2 - 1, (c - col) * 2 - 1
	local deep = 0.45 + 0.55 * hash(seed + col, row, 9)

	return deep * (1 - u * u) * (1 - v * v * 0.8), hash(seed + col * 3, row, 11)
end





function W.Build(R, p, species, wood, seed, even, light)
	local depth, apex, top, bottom = W.Shape(R, p, even)
	local out = { top = {}, bottom = {}, veilTop = {}, veilBottom = {}, rimTop = {}, rimBottom = {}, mouth = {}, lip = {}, splinters = {} }
	local amp = min(1.7, 0.3 + R * 0.07) * smooth(p * 3.4)
	local bark = W.Bark[species] or { 110, 95, 80 }

	seed = seed % 97

	local function half(x) return sqrt(max(0, R * R - x * x)) end


	local function floorWave(y, t)
		local u = y / R

		return (0.22 * sin(u * 5.3 + seed) + 0.16 * sin(u * 11.7 + seed * 1.7) + 0.09 * sin(u * 23.1 + seed * 2.3)) * min(1.2, R * 0.075) * smooth(p * 4) * (1 - smooth(t * 1.6))
	end


	local function zOf(side, x, y)
		local t = clamp((x - apex) / depth, 0, 1)
		local hollow = facet(R, x, y, seed + (side > 0 and 0 or 41)) * amp * smooth(t * 3.2)

		return side * ((side > 0 and top or bottom) * t + hollow) + floorWave(y, t)
	end

	local fresh = {}
	for i = 1, 3 do fresh[i] = wood[i] * 0.35 + FRESH[i] * 0.65 end

	local function tint(rgb, k)
		return clamp(rgb[1] * k, 0, 255), clamp(rgb[2] * k, 0, 255), clamp(rgb[3] * k, 0, 255)
	end


	local function lit(side, dx, dy, t)
		local nx, ny, nz = -dx, -dy, 1
		if side > 0 then nx, ny, nz = dx, dy, -1 end

		local l = sqrt(nx * nx + ny * ny + nz * nz)
		local k = 0.30 + 0.88 * ((nx * 0.62 + ny * 0.46 + nz * 0.63) / l)

		return k * (0.48 + 0.52 * smooth(t * 1.15 + 0.08))
	end


	local function ring(x, y)
		local r = sqrt(x * x + y * y)

		return 1 + 0.045 * sin(r * (26 / R) + 0.8 * sin(r * 2.1 / R + seed)), smooth((r / R - 0.62) / 0.3)
	end

	local NX, NY = W.NX, W.NY

	local function face(side, list, veil)
		local grid, quads = {}, {}
		local S = NY + 1

		for i = 0, NX do
			local x = apex + depth * i / NX
			local h = half(x)

			for j = 0, NY do
				local y = (-1 + 2 * j / NY) * h
				local grain, sap = ring(x, y)

				grid[i * S + j] = { x, y, zOf(side, x, y), grain, sap }
			end
		end


		for i = 0, NX - 1 do
			local t = (i + 0.5) / NX
			local mx = apex + depth * t

			for j = 0, NY - 1 do
				local n = i * S + j
				local A, B, C, D = grid[n], grid[n + 1], grid[n + S + 1], grid[n + S]
				local wide0, wide1 = B[2] - A[2], C[2] - D[2]
				local dx = (C[3] + D[3] - A[3] - B[3]) / 2 / (depth / NX)
				local dy = (wide1 > 1e-3 and (C[3] - D[3]) / wide1 or 0) * 0.5 + (wide0 > 1e-3 and (B[3] - A[3]) / wide0 or 0) * 0.5
				local _, tone = facet(R, mx, (A[2] + B[2] + C[2] + D[2]) / 4, seed + (side > 0 and 0 or 41))

				quads[i * NY + j] = lit(side, dx, clamp(dy, -2, 2), t) * (0.84 + 0.30 * tone)
			end
		end

		local function vertex(i, j)
			local sum, count = 0, 0

			for a = max(0, i - 1), min(NX - 1, i) do
				for b = max(0, j - 1), min(NY - 1, j) do sum, count = sum + quads[a * NY + b], count + 1 end
			end

			return sum / count
		end

		for i = 0, NX do
			for j = 0, NY do grid[i * S + j][6] = vertex(i, j) end
		end

		for i = 0, NX - 1 do
			for j = 0, NY - 1 do
				local s = quads[i * NY + j]
				local n = i * S + j

				for c = 1, 4 do
					local q = grid[c == 1 and n or c == 2 and n + 1 or c == 3 and n + S + 1 or n + S]
					local x, y, z = q[1], q[2], q[3]

					local k = light * (0.55 * s + 0.45 * q[6]) * q[4]
					local u, v = 0.37 + x / (R * 2.6) + z * 0.015, 0.21 + y / (R * 2.2) + (side > 0 and 0.43 or 0)
					local g = clamp(255 * k * 1.06, 0, 255)

					list[#list + 1] = { x, y, z, u, v, g, g, g, 255 }

					local r, gg, b = tint(fresh, k)
					veil[#veil + 1] = { x, y, z, u, v, r, gg, b, 26 + 92 * q[5] }
				end
			end
		end
	end

	face(1, out.top, out.veilTop)
	face(-1, out.bottom, out.veilBottom)

	local reach = acos(clamp(apex / R, -1, 1))
	local steps = W.STEPS


	local inner = { bark[1] * 0.45 + 34, bark[2] * 0.40 + 20, bark[3] * 0.34 + 10 }
	local pale = {}
	for i = 1, 3 do pale[i] = wood[i] * 0.25 + FRESH[i] * 0.75 + 8 end

	local thickBark, thickSap = 0.22 + R * 0.05, 0.16 + R * 0.035

	local function rim(side, list)
		local function at(a, r)
			local x, y = cos(a) * r, sin(a) * r
			if x < apex then x = apex end

			return x, y, zOf(side, x, y)
		end

		for k = 0, steps - 1 do
			local a0, a1 = -reach + 2 * reach * k / steps, -reach + 2 * reach * (k + 1) / steps
			local w0, w1 = thickBark * (0.75 + 0.5 * hash(seed, k, 21)), thickBark * (0.75 + 0.5 * hash(seed, (k + 1), 21))

			local function quad(r0, r1, q0, q1, rgb, alpha0, alpha1)
				local n = #list
				local rows = { { a0, r0, alpha0 }, { a1, r1, alpha0 }, { a1, q1, alpha1 }, { a0, q0, alpha1 } }

				for i, row in ipairs(rows) do
					local x, y, z = at(row[1], row[2])
					local r, g, b = tint(rgb, light * (side > 0 and 0.62 or 0.98) * (0.62 + 0.38 * smooth((x - apex) / depth * 1.4)))

					list[n + i] = { x, y, z, 0, 0, r, g, b, row[3] }
				end
			end

			quad(R - w0, R - w1, R - w0 - thickSap, R - w1 - thickSap, pale, 210, 0)
			quad(R, R, R - w0, R - w1, inner, 255, 235)
		end
	end

	rim(1, out.rimTop)
	rim(-1, out.rimBottom)


	local skin = W.Skin

	for k = 0, steps - 1 do
		local a0, a1 = -reach + 2 * reach * k / steps, -reach + 2 * reach * (k + 1) / steps
		local x0, y0, x1, y1 = cos(a0) * R, sin(a0) * R, cos(a1) * R, sin(a1) * R
		local t0, t1, b0, b1 = zOf(1, x0, y0), zOf(1, x1, y1), zOf(-1, x0, y0), zOf(-1, x1, y1)
		local m = out.mouth

		m[#m + 1] = { x0 * skin, y0 * skin, b0 - 0.15 }
		m[#m + 1] = { x1 * skin, y1 * skin, b1 - 0.15 }
		m[#m + 1] = { x1 * skin, y1 * skin, t1 + 0.15 }
		m[#m + 1] = { x0 * skin, y0 * skin, t0 + 0.15 }

		for _, side in ipairs({ 1, -1 }) do
			local e0, e1 = side > 0 and t0 or b0, side > 0 and t1 or b1
			local w0 = (0.5 + R * 0.11 * hash(seed + side, k, 31) ^ 1.5) * (0.35 + 0.65 * smooth(abs(e0) * 0.6))
			local w1 = (0.5 + R * 0.11 * hash(seed + side, k + 1, 31) ^ 1.5) * (0.35 + 0.65 * smooth(abs(e1) * 0.6))
			local l0, l1 = light * (0.55 + 0.45 * max(0, cos(a0 - 0.4))), light * (0.55 + 0.45 * max(0, cos(a1 - 0.4)))
			local lit = side > 0 and 0.8 or 1

			local rows = { { 1.0, 0, 0.62 }, { 1.0 + 0.035 * hash(seed, k, 33), 0.35, 1.02 }, { 0.93, 1, 0.80 } }
			local rows1 = { { 1.0, 0, 0.62 }, { 1.0 + 0.035 * hash(seed, k + 1, 33), 0.35, 1.02 }, { 0.93, 1, 0.80 } }
			local list = out.lip

			for i = 1, 2 do
				for _, c in ipairs({ { 0, rows[i] }, { 1, rows1[i] }, { 1, rows1[i + 1] }, { 0, rows[i + 1] } }) do
					local second, row = c[1] == 1, c[2]
					local a, e, w, lum = second and a1 or a0, second and e1 or e0, second and w1 or w0, second and l1 or l0
					local z = e + side * w * row[2]
					local g = clamp(255 * lum * lit * row[3], 0, 255)

					list[#list + 1] = { cos(a) * R * row[1], sin(a) * R * row[1], z, a * R / 30, z / 46, g, g, g, 255 }
				end
			end
		end
	end


	local count = floor(3 + 9 * smooth(p * 1.4))

	for n = 1, count do
		local side = hash(seed, n, 51) < 0.72 and -1 or 1
		local a = (hash(seed, n, 53) * 2 - 1) * min(reach, 1.1) * 0.8
		local x, y = cos(a) * R, sin(a) * R
		local z = zOf(side, x, y)
		local long = (1.1 + 2.1 * hash(seed, n, 57)) * (0.55 + R / 24)
		local wide = 0.22 + 0.34 * hash(seed, n, 59)
		local lean = (hash(seed, n, 61) - 0.5) * 0.7
		local tx, ty = -sin(a), cos(a)

		local ox, oy = cos(a), sin(a)
		local base = 0.99
		local px = x * base + ox * long * 0.5 + tx * lean * long
		local py = y * base + oy * long * 0.5 + ty * lean * long
		local pz = z - side * long * 0.8
		local A = { x * base + tx * wide, y * base + ty * wide, z }
		local B = { x * base - tx * wide, y * base - ty * wide, z }
		local C = { x * base + ox * 0.1, y * base + oy * 0.1, z + side * wide * 1.6 }
		local P = { px, py, pz }
		local list = out.splinters

		for f, tri in ipairs({ { A, B, P, 1.0 }, { B, C, P, 0.78 }, { C, A, P, 0.88 } }) do
			local r, g, b = tint(fresh, light * tri[4] * (0.9 + 0.2 * hash(seed, n, 63)))

			for i = 1, 4 do
				local v = tri[min(i, 3)]

				list[#list + 1] = { v[1], v[2], v[3], 0, 0, r, g, b, 255 }
			end
		end
	end

	return out
end

