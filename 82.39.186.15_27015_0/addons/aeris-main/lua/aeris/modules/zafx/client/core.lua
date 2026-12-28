-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/zafx/client/core.lua
local bit = bit or require("bit")
local band, bor, bxor, bnot = bit.band, bit.bor, bit.bxor, bit.bnot
local lshift, rshift, arshift, tobit = bit.lshift, bit.rshift, bit.arshift, bit.tobit
local floor, ceil, abs, sqrt, sin, cos, log = math.floor, math.ceil, math.abs, math.sqrt, math.sin, math.cos, math.log
local frexp, huge, pi = math.frexp, math.huge, math.pi

local TWO32 = 4294967296
local TWO31 = 2147483648
local LN2 = log(2)
local FPS = 60
local INF_LIFE = 2.6843546e8
local U_SCALE = 2.3283064e-10
local LCG_MUL = 0x41C64E6D
local LCG_ADD = 0x3039
local FLT_EPS = 1.1920929e-07
local TAB_SIZE = 512
local STATIC_ROWS = 256

local Core = {FPS = FPS}

local function trunc(x)
	if x >= 0 then return floor(x) end

	return ceil(x)
end

local function u32(x)
	return tobit(x) % TWO32
end

local function imul(a, b)
	a, b = tobit(a), tobit(b)
	local lo = band(a, 0xFFFF)
	local hi = arshift(a, 16)

	return tobit(lo * b + tobit(hi * b) * 65536)
end

local function toint(x)
	if x ~= x then return 0 end
	if x >= TWO31 then return TWO31 - 1 end
	if x <= -TWO31 then return -TWO31 end

	return trunc(x)
end

local function touint(x)
	if x ~= x or x <= 0 then return 0 end
	if x >= TWO32 then return TWO32 - 1 end

	return trunc(x)
end

local function roundEven(v)
	local r = floor(v)
	local d = v - r
	if d > 0.5 or d == 0.5 and r % 2 == 1 then
		r = r + 1
	end

	return r
end

local function f2i(x)
	if x ~= x then return 0x7FC00000 end

	local sign = 0
	if x < 0 or x == 0 and 1 / x < 0 then
		sign = TWO31
		x = -x
	end
	if x == 0 then return tobit(sign) end
	if x == huge then return tobit(sign + 0x7F800000) end

	local m, e = frexp(x)
	local exp = e - 1
	local bits
	if exp >= -126 then
		local mant = roundEven((m * 2 - 1) * 8388608)
		if mant == 8388608 then
			mant = 0
			exp = exp + 1
		end
		if exp > 127 then
			bits = 0x7F800000
		else
			bits = (exp + 127) * 8388608 + mant
		end
	else
		bits = roundEven(x * 2 ^ 149)
	end

	return tobit(sign + bits)
end

local function i2f(i)
	local u = tobit(i) % TWO32
	local sign = 1
	if u >= TWO31 then
		sign = -1
		u = u - TWO31
	end

	local e = floor(u / 8388608)
	local mant = u % 8388608
	if e == 255 then
		if mant == 0 then return sign * huge end

		return 0 / 0
	end
	if e == 0 then return sign * mant * 2 ^ -149 end

	return sign * (1 + mant / 8388608) * 2 ^ (e - 127)
end

local function log2(x)
	if x ~= x or x < 0 then return 0 / 0 end
	if x == 0 then return -huge end
	if x == huge then return huge end

	local m, e = frexp(x)
	if m == 0.5 then return e - 1 end

	return log(x) / LN2
end

local function mn(a, b)
	if a ~= a then return b end
	if b < a then return b end

	return a
end

local function mx(a, b)
	if a ~= a then return b end
	if b > a then return b end

	return a
end

local function clamp(a, lo, hi)
	if lo > a then
		a = lo
	end
	if hi < a then
		a = hi
	end

	return a
end

Core.H = {
	fma = function(a, b, c) return a * b + c end,
	floor = floor,
	trunc = trunc,
	sin = sin,
	cos = cos,
	exp2 = function(x) return 2 ^ x end,
	log2 = log2,
	sqrt = sqrt,
	rsq = function(x) return 1 / sqrt(x) end,
	i2f = i2f,
	f2i = f2i,
	isnan = function(x) return x ~= x end,
	abs = abs,
	mn = mn,
	mx = mx,
	clamp = clamp,
	band = band,
	bor = bor,
	bxor = bxor,
	bnot = bnot,
	lshift = lshift,
	rshift = rshift,
	arshift = arshift,
	tobit = tobit,
	u32 = u32,
	imul = imul,
	toint = toint,
	touint = touint
}
Core.f2i = f2i
Core.i2f = i2f

local function v3(x, y, z)
	return {x, y, z}
end

local function vadd(a, b)
	return {a[1] + b[1], a[2] + b[2], a[3] + b[3]}
end

local function vscale(a, s)
	return {a[1] * s, a[2] * s, a[3] * s}
end

local function vmul(a, b)
	return {a[1] * b[1], a[2] * b[2], a[3] * b[3]}
end

local function vdot(a, b)
	return a[1] * b[1] + a[2] * b[2] + a[3] * b[3]
end

local function vnorm(a)
	return sqrt(vdot(a, a))
end

local function vcross(a, b)
	return {a[2] * b[3] - a[3] * b[2], a[3] * b[1] - a[1] * b[3], a[1] * b[2] - a[2] * b[1]}
end

local function mat3Apply(m, v)
	return {
		m[1][1] * v[1] + m[1][2] * v[2] + m[1][3] * v[3],
		m[2][1] * v[1] + m[2][2] * v[2] + m[2][3] * v[3],
		m[3][1] * v[1] + m[3][2] * v[2] + m[3][3] * v[3]
	}
end

local function inv3(m)
	local a, b, c = m[1][1], m[1][2], m[1][3]
	local d, e, f = m[2][1], m[2][2], m[2][3]
	local g, h, i = m[3][1], m[3][2], m[3][3]
	local A, B, C = e * i - f * h, f * g - d * i, d * h - e * g
	local det = a * A + b * B + c * C

	return {
		{A / det, (c * h - b * i) / det, (b * f - c * e) / det},
		{B / det, (a * i - c * g) / det, (c * d - a * f) / det},
		{C / det, (b * g - a * h) / det, (a * e - b * d) / det}
	}
end

local function mat4Mul(a, b)
	local out = {}
	for r = 1, 4 do
		local row = {}
		for c = 1, 4 do
			row[c] = a[r][1] * b[1][c] + a[r][2] * b[2][c] + a[r][3] * b[3][c] + a[r][4] * b[4][c]
		end
		out[r] = row
	end

	return out
end

local function mat4Apply(m, v)
	local out = {}
	for r = 1, 4 do
		out[r] = m[r][1] * v[1] + m[r][2] * v[2] + m[r][3] * v[3] + m[r][4] * v[4]
	end

	return out
end

local function mat4Inv(m)
	local a = {}
	for r = 1, 4 do
		a[r] = {m[r][1], m[r][2], m[r][3], m[r][4], r == 1 and 1 or 0, r == 2 and 1 or 0, r == 3 and 1 or 0, r == 4 and 1 or 0}
	end
	for c = 1, 4 do
		local best = c
		for r = c + 1, 4 do
			if abs(a[r][c]) > abs(a[best][c]) then
				best = r
			end
		end
		a[c], a[best] = a[best], a[c]

		local p = a[c][c]
		for k = 1, 8 do
			a[c][k] = a[c][k] / p
		end
		for r = 1, 4 do
			local f = a[r][c]
			if r ~= c and f ~= 0 then
				for k = 1, 8 do
					a[r][k] = a[r][k] - f * a[c][k]
				end
			end
		end
	end

	local out = {}
	for r = 1, 4 do
		out[r] = {a[r][5], a[r][6], a[r][7], a[r][8]}
	end

	return out
end

local function mat4Copy(m)
	return {
		{m[1][1], m[1][2], m[1][3], m[1][4]},
		{m[2][1], m[2][2], m[2][3], m[2][4]},
		{m[3][1], m[3][2], m[3][3], m[3][4]},
		{m[4][1], m[4][2], m[4][3], m[4][4]}
	}
end

local function mat4Identity()
	return {{1, 0, 0, 0}, {0, 1, 0, 0}, {0, 0, 1, 0}, {0, 0, 0, 1}}
end

Core.Mat4Mul = mat4Mul
Core.Mat4Apply = mat4Apply
Core.Mat4Inv = mat4Inv
Core.Mat4Copy = mat4Copy
Core.Mat4Identity = mat4Identity

local Rng = {}
Rng.__index = Rng

function Core.NewRng(seed)
	return setmetatable({s = seed % TWO32}, Rng)
end

function Rng:Step()
	local v = self.s
	local hi = floor(v / 65536)
	local lo = v % 65536
	local prod = (lo * LCG_MUL + (hi * LCG_MUL % 65536) * 65536) % TWO32
	self.s = (prod + LCG_ADD) % TWO32

	return v
end

function Rng:U()
	return self:Step() * U_SCALE
end

function Rng:Ri(n)
	return floor(self:Step() * floor(n) / TWO32)
end

local function buildTables()
	local x, y, z, w = 0x178EAB2C, tobit(0xE318145E), 0x45F0CDB4, 0x720A056D

	local function nxt()
		local t = bxor(x, lshift(x, 11))
		x, y, z = y, z, w
		w = bxor(bxor(w, rshift(w, 19)), bxor(t, rshift(t, 8)))

		return (i2f(bor(rshift(w, 9), 0x3F800000)) - 1) * 2 - 1
	end

	local diff, dir = {}, {}
	for i = 0, TAB_SIZE - 1 do
		local a1 = nxt()
		local a2 = nxt()
		local a3 = nxt()
		diff[i] = {a1, a2, a3}

		local b1 = nxt()
		local b2 = nxt()
		local b3 = nxt()
		local v = {b1, b2, b3}
		local n = vnorm(v)
		if n == 0 then
			n = 1
		end
		dir[i] = {v[1] / n, v[2] / n, v[3] / n}
	end

	return diff, dir
end

local TAB_DIFF, TAB_DIR = buildTables()
Core.TAB_DIFF = TAB_DIFF
Core.TAB_DIR = TAB_DIR

local function rotYTo(d)
	local n = vnorm(d)
	if n == 0 then return {{1, 0, 0}, {0, 1, 0}, {0, 0, 1}} end

	d = vscale(d, 1 / n)
	local c = d[2]
	if c > 1 - 1e-7 then return {{1, 0, 0}, {0, 1, 0}, {0, 0, 1}} end
	if c < -1 + 1e-7 then return {{1, 0, 0}, {0, -1, 0}, {0, 0, -1}} end

	local ax = vcross({0, 1, 0}, d)
	local s = vnorm(ax)
	ax = {ax[1] / s, ax[2] / s, ax[3] / s}
	local K = {{0, -ax[3], ax[2]}, {ax[3], 0, -ax[1]}, {-ax[2], ax[1], 0}}
	local out = {}
	for r = 1, 3 do
		out[r] = {}
		for col = 1, 3 do
			local kk = K[r][1] * K[1][col] + K[r][2] * K[2][col] + K[r][3] * K[3][col]
			out[r][col] = (r == col and 1 or 0) + s * K[r][col] + (1 - c) * kk
		end
	end

	return out
end

local LAT_DIR = {
	[0] = {1, 0, 0},
	[1] = {-1, 0, 0},
	[2] = {0, 1, 0},
	[3] = {0, -1, 0},
	[4] = {0, 0, 1},
	[5] = {0, 0, -1}
}

local function sphereDir(S, rng, rstart)
	local phi, y
	if S.ArcType == 1 then
		phi = 2 * pi * rng:U()
		y = 1 - rng:U() * (1 - cos(S.SweepLatitude))
	else
		local start = S.SweepStartRandom ~= 0 and 2 * pi * rstart or S.SweepStart
		phi = start + S.SweepLongitude * rng:U() - S.SweepLongitude * 0.5
		y = rng:U() * 2 - 1
	end

	local r = sqrt(math.max(0, 1 - y * y))
	local d = {r * sin(phi), y, r * cos(phi)}
	if S.ArcType == 1 then
		d = mat3Apply(rotYTo(LAT_DIR[S.VolumeLatitudeDir] or {0, 1, 0}), d)
	end

	return d
end

local SPHERE_TABLES = {
	[11] = {
		{0.720108, -0.531505, -0.446035},
		{-0.166366, -0.96613, -0.197267},
		{0.569659, 0.690528, 0.445712},
		{-0.878121, -0.202687, 0.433384},
		{-0.065675, -0.033182, -0.997289},
		{-0.383297, 0.877, -0.28975},
		{-0.866025, -0.09928, -0.490045},
		{-0.04415, -0.576034, 0.816233},
		{0.652201, 0.540154, -0.531852},
		{0.808219, -0.27809, 0.519084},
		{-0.346552, 0.579228, 0.737832}
	},
	[15] = {
		{0.25431, 0.493633, -0.831657},
		{-0.843081, -0.429718, -0.323352},
		{-0.510333, 0.513213, 0.690053},
		{-0.769811, -0.304973, 0.560698},
		{-0.448619, 0.074411, -0.89062},
		{0.853359, -0.168683, -0.49328},
		{0.832337, -0.097335, 0.545657},
		{-0.091704, 0.988889, -0.117002},
		{0.033386, -0.405217, 0.913611},
		{0.774138, 0.629441, -0.067189},
		{0.311688, 0.598324, 0.738145},
		{0.563209, -0.813709, 0.143782},
		{0.1425, -0.630277, -0.76318},
		{-0.260153, -0.96394, 0.056029},
		{-0.841225, 0.515941, -0.161694}
	},
	[33] = {
		{0.814391, -0.346771, -0.465314},
		{0.356001, -0.76838, -0.531842},
		{0.631558, 0.463121, -0.621815},
		{0.347823, 0.79428, 0.498134},
		{-0.40794, 0.157737, -0.89928},
		{0.021277, -0.625271, 0.780118},
		{-0.078258, -0.048026, 0.995776},
		{-0.528333, 0.75868, 0.381142},
		{0.654313, -0.755927, 0.021184},
		{0.029771, 0.835079, -0.549324},
		{-0.93607, -0.043111, -0.349163},
		{-0.698515, 0.503786, -0.50821},
		{0.914208, -0.296497, 0.276249},
		{0.703409, 0.707819, -0.064864},
		{-0.56125, -0.419885, 0.713229},
		{-0.932205, 0.32934, 0.150095},
		{0.447654, -0.106149, -0.887884},
		{0.141406, 0.989865, 0.013123},
		{-0.455079, 0.876, -0.159769},
		{0.410338, 0.284308, 0.866482},
		{-0.161682, 0.593946, 0.788091},
		{-0.034083, -0.463682, -0.885346},
		{-0.125385, -0.948897, -0.289609},
		{-0.693047, -0.683503, -0.229149},
		{-0.571233, -0.396204, -0.718828},
		{-0.917581, -0.312016, 0.246354},
		{0.562931, -0.33424, 0.755905},
		{0.970323, 0.14703, -0.191979},
		{0.088559, 0.400884, -0.911838},
		{0.843164, 0.302702, 0.444348},
		{-0.662693, 0.186908, 0.725192},
		{-0.409217, -0.868992, 0.2782},
		{0.235445, -0.913934, 0.330591}
	},
	[10] = {
		{0.76144, -0.259322, -0.594106},
		{-0.141654, -0.074596, 0.987102},
		{-0.38896, 0.817381, 0.424969},
		{-0.899619, -0.351896, 0.258563},
		{-0.275511, -0.474706, -0.835911},
		{-0.026659, -0.99563, 0.0895},
		{0.265127, 0.708638, -0.653866},
		{0.764044, -0.415716, 0.493373},
		{-0.758287, 0.414484, -0.503193},
		{0.700079, 0.631363, 0.333571}
	},
	[7] = {
		{0.839586, 0.141701, 0.52442},
		{-0.69878, -0.328924, -0.635228},
		{0.260453, 0.662019, -0.702777},
		{-0.170786, 0.911017, 0.37534},
		{-0.849687, -0.006727, 0.527244},
		{0.553175, -0.542239, -0.632435},
		{0.06604, -0.836844, 0.543444}
	},
	[1] = {
		{-0.188492, -0.914958, 0.356822}
	},
	[36] = {
		{0.658899, 0.096735, 0.745986},
		{-0.891234, 0.452763, -0.026612},
		{-0.50513, 0.850482, 0.14671},
		{0.908101, -0.157083, 0.388173},
		{-0.45372, -0.850532, -0.265958},
		{0.079634, -0.850845, -0.519347},
		{-0.332282, -0.802571, 0.495448},
		{-0.42009, 0.014424, -0.907368},
		{0.161665, 0.980654, 0.110374},
		{0.944872, -0.266302, -0.190528},
		{-0.310817, 0.289465, 0.905319},
		{0.281746, 0.710898, -0.644394},
		{0.676475, -0.647533, 0.350831},
		{-0.099927, -0.470496, -0.876726},
		{0.642364, -0.54265, -0.541202},
		{0.655259, 0.243467, -0.715094},
		{0.281769, -0.613278, 0.7379},
		{-0.571976, 0.580231, -0.579806},
		{-0.891025, 0.084842, -0.445956},
		{-0.027197, -0.988078, 0.151531},
		{-0.189785, 0.908816, -0.371531},
		{0.602853, 0.774904, -0.189981},
		{0.388628, -0.183275, -0.902983},
		{0.76973, 0.559465, 0.307432},
		{-0.022188, 0.36017, -0.932623},
		{0.180393, -0.0318, 0.98308},
		{-0.274995, -0.337668, 0.900199},
		{0.353586, 0.575929, 0.737077},
		{-0.713863, -0.402508, 0.57305},
		{0.941295, 0.271692, -0.200369},
		{-0.685718, -0.420696, -0.593975},
		{-0.098394, 0.804029, 0.586392},
		{-0.695021, 0.425495, 0.57957},
		{-0.855825, -0.516861, -0.02046},
		{0.467216, -0.881441, -0.069064},
		{-0.9553, -0.020843, 0.294902}
	},
	[5] = {
		{0.104637, -0.660762, 0.743266},
		{-0.449743, 0.599927, 0.661679},
		{0.692244, 0.692173, -0.204195},
		{0.44626, -0.669986, -0.593271},
		{-0.793397, 0.038647, -0.607477}
	},
	[6] = {
		{0.664168, -0.42178, 0.617237},
		{-0.373127, 0.560552, -0.739296},
		{0.450534, 0.830673, 0.32711},
		{-0.520176, -0.853162, -0.039137},
		{0.550231, -0.359836, -0.753501},
		{-0.771637, 0.243549, 0.587589}
	},
	[14] = {
		{0.53958, -0.481359, -0.690758},
		{0.569828, 0.582544, -0.579602},
		{-0.200914, 0.442357, -0.874045},
		{-0.157587, 0.984941, 0.071111},
		{-0.730867, 0.297634, 0.614204},
		{0.568808, 0.673956, 0.471423},
		{-0.401029, -0.434085, -0.806688},
		{-0.865304, 0.423775, -0.267701},
		{-0.863704, -0.503983, 0.004099},
		{0.03835, 0.163371, 0.985819},
		{0.997552, -0.007574, -0.069514},
		{-0.248976, -0.693391, 0.67618},
		{0.673842, -0.458002, 0.579803},
		{0.080416, -0.990183, -0.114331}
	},
	[16] = {
		{-0.391424, -0.853922, -0.342935},
		{-0.81797, 0.004526, -0.575243},
		{-0.248385, 0.955612, 0.158466},
		{-0.371866, -0.102472, 0.922613},
		{-0.292546, 0.71203, -0.638303},
		{0.684024, 0.240684, -0.688608},
		{0.395852, -0.656464, -0.642149},
		{0.979848, 0.120771, 0.159097},
		{0.546791, 0.832777, -0.086615},
		{0.691997, -0.717489, 0.079683},
		{0.26721, 0.557954, 0.785676},
		{-0.074428, -0.061517, -0.995327},
		{0.504633, -0.285653, 0.814707},
		{-0.152858, -0.862706, 0.482051},
		{-0.798847, 0.459375, 0.388354},
		{-0.922025, -0.343505, 0.178533}
	},
	[30] = {
		{0.891121, 0.433454, -0.134243},
		{0.272459, -0.444892, -0.853134},
		{-0.507073, 0.536061, -0.674919},
		{0.966294, 0.027886, 0.255927},
		{-0.274882, -0.380106, 0.883153},
		{-0.89612, -0.39939, -0.193537},
		{-0.594793, 0.431612, 0.678183},
		{-0.462517, -0.354923, -0.81247},
		{0.261208, -0.675616, 0.68943},
		{0.026471, -0.968477, 0.247693},
		{0.799269, -0.556636, 0.226552},
		{0.044351, -0.882295, -0.468603},
		{-0.5909, -0.716604, 0.370562},
		{0.847931, -0.223899, -0.480502},
		{0.351355, 0.883468, 0.309893},
		{-0.791536, -0.163806, 0.588761},
		{0.583414, -0.175256, 0.793041},
		{0.594873, 0.257165, -0.761572},
		{0.577393, -0.778861, -0.244934},
		{0.030092, 0.147175, 0.988653},
		{-0.167612, 0.981714, -0.090248},
		{-0.664729, 0.746491, 0.029778},
		{-0.027428, 0.078168, -0.996563},
		{0.606507, 0.453228, 0.653249},
		{0.053397, 0.684036, -0.727491},
		{-0.849154, 0.126092, -0.512872},
		{-0.101403, 0.723238, 0.683114},
		{0.473243, 0.827086, -0.303266},
		{-0.483068, -0.833821, -0.267186},
		{-0.968162, 0.21771, 0.12355}
	},
	[4] = {
		{0.676976, 0.235577, 0.697285},
		{-0.030787, 0.597098, -0.801577},
		{-0.894481, 0.07574, 0.440643},
		{0.248293, -0.908415, -0.336351}
	},
	[64] = {
		{-0.774945, 0.252126, -0.579562},
		{-0.254862, -0.963594, -0.080822},
		{-0.508779, -0.064758, -0.858458},
		{-0.048673, -0.342229, 0.938355},
		{-0.008184, 0.533348, 0.845857},
		{0.19971, -0.978981, -0.041365},
		{0.185368, -0.620745, 0.761783},
		{0.015548, -0.930675, 0.365515},
		{0.560599, 0.418111, -0.714781},
		{-0.377186, 0.762784, 0.525254},
		{0.980576, 0.03822, 0.192382},
		{-0.890919, -0.133834, -0.433996},
		{0.133685, -0.836444, -0.531498},
		{-0.656379, 0.463036, 0.595621},
		{-0.799399, 0.570347, -0.188852},
		{0.567317, -0.396926, 0.721527},
		{-0.538015, 0.838871, 0.082681},
		{0.377511, -0.433033, -0.818516},
		{0.735329, -0.435078, -0.519614},
		{0.615975, -0.786468, -0.045196},
		{0.063366, 0.137802, 0.988431},
		{0.881962, 0.239259, -0.406077},
		{0.493611, -0.751571, -0.437594},
		{-0.525639, -0.415716, -0.742216},
		{-0.06513, 0.938135, -0.340089},
		{0.37626, 0.894048, -0.243117},
		{-0.243546, -0.827169, -0.506436},
		{-0.878682, -0.433183, -0.200675},
		{0.908128, 0.418361, 0.01666},
		{-0.85554, -0.394511, 0.335278},
		{-0.029377, 0.395206, -0.918123},
		{-0.225737, 0.713467, -0.663331},
		{0.646283, -0.036539, -0.762222},
		{-0.439418, -0.844415, 0.30639},
		{0.418552, -0.801925, 0.426299},
		{0.758488, -0.567596, 0.320204},
		{0.407143, 0.669473, 0.621321},
		{0.939151, -0.137568, -0.314754},
		{-0.419125, 0.307809, -0.854159},
		{-0.171526, 0.983813, 0.051863},
		{0.247953, 0.707794, -0.661473},
		{0.790248, 0.399825, 0.46438},
		{0.281648, 0.142899, -0.948818},
		{0.019411, -0.157444, -0.987337},
		{-0.551217, 0.702604, -0.450008},
		{-0.609902, -0.416343, 0.674298},
		{-0.714256, -0.696704, 0.06665},
		{0.409184, -0.07074, 0.909705},
		{-0.098121, -0.514981, -0.851567},
		{-0.781609, 0.042087, 0.622347},
		{0.635885, 0.750116, 0.181595},
		{-0.974235, -0.016684, 0.224917},
		{-0.274737, -0.693907, 0.665592},
		{-0.977487, 0.170225, -0.12467},
		{-0.83859, 0.49086, 0.23627},
		{0.539714, 0.297941, 0.787363},
		{-0.395238, -0.126369, 0.909845},
		{0.923595, -0.383368, 0.001334},
		{-0.600392, -0.683831, -0.414615},
		{-0.384483, 0.291761, 0.875813},
		{0.253176, 0.950198, 0.181732},
		{0.695145, 0.639526, -0.328299},
		{0.020061, 0.849828, 0.526678},
		{0.830752, -0.116547, 0.544304}
	}
}

local SPHERE5_TABLES = {
	[6] = {
		{0.934172, -0.356822, 0.0},
		{0.934172, 0.356822, 0.0},
		{0.356822, 0.0, -0.934172},
		{0.57735, 0.57735, -0.57735},
		{0.57735, -0.57735, -0.57735},
		{0.356822, 0.0, 0.934172},
		{0.57735, -0.57735, 0.57735},
		{0.57735, 0.57735, 0.57735},
		{-0.934172, -0.356822, 0.0},
		{-0.934172, 0.356822, 0.0},
		{-0.356822, 0.0, 0.934172},
		{-0.57735, -0.57735, 0.57735},
		{-0.57735, 0.57735, 0.57735},
		{-0.356822, 0.0, -0.934172},
		{-0.57735, 0.57735, -0.57735},
		{-0.57735, -0.57735, -0.57735},
		{0.0, -0.934172, 0.356822},
		{0.0, 0.934172, 0.356822},
		{0.0, 0.934172, -0.356822},
		{0.0, -0.934172, -0.356822}
	},
	[0] = {
		{0.0, 1.0, 0.0},
		{0.0, -1.0, 0.0}
	},
	[1] = {
		{0.0, 1.0, 0.0},
		{-0.707107, -0.707107, 0.0},
		{0.707107, -0.707107, 0.0}
	},
	[2] = {
		{0.0, -1.0, 0.0},
		{0.471404, 0.333333, 0.816497},
		{0.471404, 0.333333, -0.816497},
		{-0.942809, 0.333333, 0.0}
	},
	[3] = {
		{0.0, 0.0, 1.0},
		{0.0, 1.0, 0.0},
		{0.0, 0.0, -1.0},
		{0.0, -1.0, 0.0},
		{1.0, 0.0, 0.0},
		{-1.0, 0.0, 0.0}
	},
	[4] = {
		{0.57735, 0.57735, -0.57735},
		{-0.57735, 0.57735, -0.57735},
		{-0.57735, 0.57735, 0.57735},
		{0.57735, 0.57735, 0.57735},
		{0.57735, -0.57735, -0.57735},
		{-0.57735, -0.57735, -0.57735},
		{-0.57735, -0.57735, 0.57735},
		{0.57735, -0.57735, 0.57735}
	},
	[5] = {
		{0.850651, 0.0, -0.525731},
		{0.850651, 0.0, 0.525731},
		{0.525731, -0.850651, 0.0},
		{0.0, -0.525731, 0.850651},
		{-0.525731, -0.850651, 0.0},
		{0.0, -0.525731, -0.850651},
		{0.0, 0.525731, -0.850651},
		{0.525731, 0.850651, 0.0},
		{0.0, 0.525731, 0.850651},
		{-0.850651, 0.0, 0.525731},
		{-0.525731, 0.850651, 0.0},
		{-0.850651, 0.0, -0.525731}
	}
}

local CIRCLE_TYPES = {[1] = true, [2] = true, [3] = true, [8] = true, [9] = true}

local function tableOf(S)
	local t = S.VolumeType

	return t == 5 and SPHERE5_TABLES[S.VolumeTblIndex] or t == 6 and SPHERE_TABLES[S.VolumeTblIndex64]
end

local function sphereTable(S, rng, R, alldir, t, k)
	local tbl = tableOf(S)
	if not tbl then
		error("VolumeType " .. t)
	end

	local cnt = #tbl

	local i
	if S.PrimEmitType == 2 then
		i = rng.seq6 or 0
		rng.seq6 = i + 1 < cnt and i + 1 or 0
	elseif S.PrimEmitType == 1 then
		i = floor(rng:U() * cnt)
	else
		i = k
	end

	local d = tbl[i + 1]
	if S.SweepLatitude < pi - 0.0001 and d[2] <= cos(S.SweepLatitude) then return end
	if S.VolumeLatitudeDir ~= 2 then
		d = mat3Apply(rotYTo(LAT_DIR[S.VolumeLatitudeDir]), d)
	end

	return vmul(d, R), vscale(d, alldir)
end

local FULL_CIRCLE_EPS = 0.0001

local function dividePick(S, rng, k, n)
	if not S.DivideEmit or S.PrimEmitType == 0 then return k end
	if S.PrimEmitType == 1 then return floor(rng:U() * n) end

	local i = (rng.seq6 or 0) % n
	rng.seq6 = i + 1

	return i
end

local function volume(em, rng, k, n, rstart, alldir, fs)
	local S = em.F.ShapeInfo
	local t = S.VolumeType
	local R = vmul({S.VolumeRadiusX, S.VolumeRadiusY, S.VolumeRadiusZ}, fs)
	if t == 0 then
		local d = TAB_DIR[rng:Ri(TAB_SIZE)]

		return {0, 0, 0}, vscale(d, alldir)
	end

	if CIRCLE_TYPES[t] then
		local start = S.SweepStartRandom ~= 0 and 2 * pi * rstart or S.SweepStart
		local L = S.SweepLongitude
		local th, rr
		if t == 2 then
			k = dividePick(S, rng, k, n)
			th = start - L * 0.5 + L / n * k + S.VolumeSurfacePosRand * (rng:U() * 2 - 1)
			rr = 1
		else
			th = start + L * rng:U() - L * 0.5
			local u = rng:U()
			rr = 1
			if t == 3 or t == 9 then
				rr = sqrt(u + (1 - u) * (1 - S.CaliberRatio) ^ 2)
			end
		end

		local p = {sin(th) * rr * R[1], 0, cos(th) * rr * R[3]}
		local d = {sin(th), 0, cos(th)}
		if t == 8 or t == 9 then
			p[2] = R[2] * (rng:U() * 2 - 1)
		end

		return p, vscale(d, alldir)
	end

	if t == 4 or t == 7 then
		local d = sphereDir(S, rng, rstart)
		local f = 1
		if t == 7 then
			f = 1 - S.CaliberRatio + S.CaliberRatio * sqrt(rng:U())
		end

		return vscale(vmul(d, R), f), vscale(d, alldir)
	end

	if t == 5 or t == 6 then
		return sphereTable(S, rng, R, alldir, t, k)
	end

	if t == 12 then
		local L = S.LineLength * R[3]

		return {0, 0, rng:U() * L - 0.5 * L * (1 + S.LineCenter)}, {0, 0, alldir}
	end

	if t == 13 then
		if S.PrimEmitType ~= 0 then
			n = S.NumDivideLine
			if S.PrimEmitType == 2 then
				k = (rng.seq6 or 0) % n
				rng.seq6 = k + 1
			else
				k = floor(rng:U() * n)
			end
		end

		local L = S.LineLength * R[3]
		local f = n > 1 and k / (n - 1) or 0.5

		return {0, 0, f * L - 0.5 * L * (1 + S.LineCenter)}, {0, 0, alldir}
	end

	if t == 15 then
		local count = #S.Points
		local i
		if S.PrimEmitType == 2 then
			i = (rng.seq6 or 0) % count
			rng.seq6 = i + 1
		else
			i = floor(rng:U() * count)
		end

		local q = S.Points[i + 1]

		return vmul({q[1], q[2], q[3]}, R), {q[4] * alldir, q[5] * alldir, q[6] * alldir}
	end

	error("VolumeType " .. t)
end

local EA_USED = {"EAOV", "EASS", "EATR", "EASL"}

function Core.EaEval(a, t)
	local k = a.keys
	local n = a.NumKeys
	if n == 0 then return end

	local last = k[n]
	if n > 1 and a.Loop ~= 0 then
		t = math.fmod(t, last[4])
	end

	if n == 1 or t < k[1][4] then
		return {k[1][1], k[1][2], k[1][3]}
	end

	if t >= last[4] then
		return {last[1], last[2], last[3]}
	end

	for i = 1, n - 1 do
		local a0, a1 = k[i], k[i + 1]
		if a0[4] <= t and t < a1[4] then
			local f = (t - a0[4]) / (a1[4] - a0[4])

			return {a0[1] + (a1[1] - a0[1]) * f, a0[2] + (a1[2] - a0[2]) * f, a0[3] + (a1[3] - a0[3]) * f}
		end
	end
end

function Core.EaValues(em, t)
	if not em.ea then return end

	local out = {}
	for _, m in ipairs(EA_USED) do
		if em.ea[m] then
			out[m] = Core.EaEval(em.ea[m], t)
		end
	end

	return out
end

local NO_ANIM = {}

local function spawn(em, rng, t, k, n, emvel, mat, anim)
	local F = em.F
	local P, V, S = F.ParticleData, F.ParticleVelocity, F.ParticleScale
	local SI = F.ShapeInfo
	anim = anim or NO_ANIM
	local fs = anim.EASS or {SI.VolumeFormScaleX, SI.VolumeFormScaleY, SI.VolumeFormScaleZ}
	local alldir = anim.EAOV and anim.EAOV[1] or V.AllDirection
	local rstart = rng:U()
	local pos, vec = volume(em, rng, k, n, rstart, alldir, fs)
	if not pos then return end

	local v1, v2, v3 = vec[1], vec[2], vec[3]
	if V.XZDiffusion ~= 0 then
		local x, z = pos[1], pos[3]
		if x * x + 0 * 0 + z * z <= FLT_EPS then
			x = rng:U() * 2 - 1
			z = rng:U() * 2 - 1
		end
		local nn = sqrt(x * x + 0 * 0 + z * z)
		local xd = V.XZDiffusion
		v1, v2, v3 = v1 + x / nn * xd, v2 + 0 / nn * xd, v3 + z / nn * xd
	end

	local uvel = rng:U()
	local pr = F.Emission.PositionRandom
	if pr ~= 0 then
		local d = TAB_DIR[rng:Ri(TAB_SIZE)]
		pos = {pos[1] + d[1] * pr, pos[2] + d[2] * pr, pos[3] + d[3] * pr}
	end

	local f = 1 - uvel * V.VelRandom / 100
	local d1, d2, d3 = V.DesignatedDirX, V.DesignatedDirY, V.DesignatedDirZ
	if V.DiffusionDirAngle ~= 0 then
		local phi = 2 * pi * rng:U()
		local c0 = 1 - V.DiffusionDirAngle / 90
		local c = c0 + (1 - c0) * rng:U()
		local s = sqrt(math.max(0, 1 - c * c))
		local dd = mat3Apply(rotYTo({d1, d2, d3}), {s * sin(phi), c, s * cos(phi)})
		d1, d2, d3 = dd[1], dd[2], dd[3]
	end

	local ds = V.DesignatedDirScale
	local diff = TAB_DIFF[rng:Ri(TAB_SIZE)]
	local inh = V.EmVelInherit
	local vel = {
		(v1 + d1 * ds) * f + V.DiffusionX * diff[1] + emvel[1] * inh,
		(v2 + d2 * ds) * f + V.DiffusionY * diff[2] + emvel[2] * inh,
		(v3 + d3 * ds) * f + V.DiffusionZ * diff[3] + emvel[3] * inh
	}

	local sb = anim.EASL
	local s1, s2, s3
	if sb then
		s1, s2, s3 = sb[1], sb[2], sb[3]
	else
		s1, s2, s3 = S.ScaleX, S.ScaleY, S.ScaleZ
	end
	local scale
	if S.ScaleRandomX == S.ScaleRandomY then
		local sc = 1 - rng:U() * S.ScaleRandomX / 100
		scale = {s1 * sc, s2 * sc, s3 * sc}
	else
		local sx = 1 - rng:U() * S.ScaleRandomX / 100
		local sy = 1 - rng:U() * S.ScaleRandomY / 100
		local sz = 1 - rng:U() * S.ScaleRandomZ / 100
		scale = {s1 * sx, s2 * sy, s3 * sz}
	end

	local mom = 1 + P.MomentumRandom - 2 * P.MomentumRandom * rng:U()
	local life = INF_LIFE
	if P.InfiniteLife == 0 then
		life = P.Life * (1 - rng:Ri(P.LifeRandom) * 0.01)
	end

	local r1 = rng:U()
	local r2 = rng:U()
	local r3 = rng:U()
	local r4 = rng:U()
	local st = em.S[112]

	return {
		birth = t,
		life = life,
		pos = pos,
		vel = vel,
		scale = scale,
		mom = mom,
		rnd = {r1, r2, r3, r4},
		rot0 = {st[1], st[2], st[3]},
		mat = mat
	}
end

local function worldGravity(m, g1, g2, g3)
	local r = {}
	for c = 1, 3 do
		local n = sqrt(m[1][c] ^ 2 + m[2][c] ^ 2 + m[3][c] ^ 2)
		for row = 1, 3 do
			r[row] = r[row] or {}
			r[row][c] = m[row][c] / n
		end
	end

	return mat3Apply(inv3(r), {g1, g2, g3})
end

local function cpuSteps(em, parts, fr)
	local F = em.F
	local a = F.EmitterStatic.AirRes
	local af = a ~= 1 and a ^ fr
	local E = F.Emission
	local g = E.GravityScale
	local world = g > 0 and E.IsWorldGravity ~= 0
	local g1, g2, g3 = E.GravityDirX * g, E.GravityDirY * g, E.GravityDirZ * g
	for i = 1, #parts do
		local p = parts[i]
		local pos, vel, mom = p.pos, p.vel, p.mom
		local x, y, z = vel[1], vel[2], vel[3]
		local diff = p.diff
		if not diff then
			diff = {0, 0, 0, 0}
			pos = {pos[1], pos[2], pos[3]}
			p.diff, p.pos = diff, pos
		end
		diff[1], diff[2], diff[3] = x * fr * mom, y * fr * mom, z * fr * mom
		pos[1], pos[2], pos[3] = pos[1] + diff[1], pos[2] + diff[2], pos[3] + diff[3]
		if af then
			x, y, z = x * af, y * af, z * af
		end
		if g > 0 then
			if world then
				local gw = p.gw
				if not gw then
					gw = worldGravity(p.mat, g1, g2, g3)
					p.gw = gw
				end
				x, y, z = x + gw[1] * fr, y + gw[2] * fr, z + gw[3] * fr
			else
				x, y, z = x + g1 * fr, y + g2 * fr, z + g3 * fr
			end
		end
		vel[1], vel[2], vel[3] = x, y, z
	end
end

local function gpuPos(em, p, age, fr)
	local St = em.S
	local T = age + fr
	local a = St[12][1]
	local s11 = St[11]
	local gs = s11[4]
	local g1, g2, g3 = s11[1] * gs, s11[2] * gs, s11[3] * gs
	local pos, vel = p.pos, p.vel
	if a == 1 then
		return {
			pos[1] + vel[1] * T + 0.5 * g1 * T * T,
			pos[2] + vel[2] * T + 0.5 * g2 * T * T,
			pos[3] + vel[3] * T + 0.5 * g3 * T * T
		}
	end

	local aT = a ^ T
	local k = (1 - aT) / (1 - a)
	local x = T - (aT - 1) / log(a)
	local d = 1 - a

	return {pos[1] + vel[1] * k + g1 * x / d, pos[2] + vel[2] * k + g2 * x / d, pos[3] + vel[3] * k + g3 * x / d}
end

Core.GpuPos = gpuPos

local Emitter = {}
Emitter.__index = Emitter

function Core.NewEmitter(em, seed, fr, window)
	return setmetatable({
		em = em,
		window = window,
		emitted = false,
		rng = Core.NewRng(seed),
		fr = fr or 1,
		t = 0,
		cntT = 0,
		acc = 0,
		nxt = 0,
		alphaFade = 1,
		parts = {},
		fi = 0,
		dead = false
	}, Emitter)
end

function Emitter:EmitCount(anim)
	local E = self.em.F.Emission
	local vt = self.em.F.ShapeInfo.VolumeType
	if anim and anim.EATR and vt ~= 5 and vt ~= 6 then
		return anim.EATR[1] + E.Rate * (E.RateRandom / -100) * self.rng:U()
	end

	return E.Rate * (1 - E.RateRandom / 100 * self.rng:U())
end

function Emitter:Emit(m, emvel, anim)
	local em, rng = self.em, self.rng
	local S = em.F.ShapeInfo
	local E = em.F.Emission
	self.acc = math.max(0, self.acc + self:EmitCount(anim))

	local n = floor(self.acc)
	if n == 0 then
		self.cntT = 0

		return
	end

	local div = 1
	if S.VolumeType == 2 then
		div = S.NumDivideCircle - floor(rng:U() * S.NumDivideCircleRandom * 0.01 * S.NumDivideCircle)
	elseif S.VolumeType == 13 and S.PrimEmitType == 0 then
		div = S.NumDivideLine - floor(rng:U() * S.NumDivideLineRandom * 0.01 * S.NumDivideLine)
	end

	local ndiv = div
	if S.SweepLongitude ~= 2 * pi and S.VolumeType ~= 13 then
		ndiv = math.max(1, div - 1)
	end
	if S.DivideEmit then
		ndiv = abs(S.SweepLongitude - 2 * pi) < FULL_CIRCLE_EPS and div or ndiv
		local tbl = tableOf(S)
		div = S.PrimEmitType == 0 and (tbl and #tbl or div) or 1
	end
	local parts = self.parts
	local before = #parts
	local mat = mat4Copy(m)
	for k = 0, n * div - 1 do
		parts[#parts + 1] = spawn(em, rng, self.t, k % div, ndiv, emvel, mat, anim)
	end
	self.emitted = self.emitted or #parts > before

	self.acc = self.acc - n
	self.cntT = self.cntT - self.nxt + self.fr
	self.nxt = E.Interval + 1 + rng:Ri(E.IntervalRandom)
end

function Emitter:Step(m, fading)
	if self.dead then return end

	local em, fr = self.em, self.fr
	local F = em.F
	local E, I, P = F.Emission, F.EmitterInfo, F.ParticleData
	local emvel = {0, 0, 0}
	if self.fi ~= 0 then
		local prev = self.prev
		local d = {m[1][4] - prev[1][4], m[2][4] - prev[2][4], m[3][4] - prev[3][4]}
		emvel = mat3Apply(inv3(m), d)
	end

	if fading and (I.IsFadeAlphaFade ~= 0 or I.IsScaleFade ~= 0) then
		self.alphaFade = self.alphaFade - (I.AlphaFadeTime >= 1 and fr / I.AlphaFadeTime or 2)
		if self.alphaFade < 0 then
			self.dead = true

			return
		end
	end

	local anim = Core.EaValues(em, self.t)
	local can = not (fading and I.IsFadeEmit ~= 0)
	local start, stop = E.Start, E.Start + E.Duration
	if self.window then
		start, stop = self.window[1], self.window[2]
	end

	local inWindow = E.IsOneTime == 0 or self.t < stop or self.window ~= nil and not self.emitted
	if can and start <= self.t and inWindow then
		if self.nxt <= self.cntT then
			self:Emit(m, emvel, anim)
		else
			self.cntT = self.cntT + fr
		end
	end

	if I.CalcType ~= 1 then
		cpuSteps(em, self.parts, fr)
	end

	self:Prune()

	local snap = self:Snapshot(m)
	self.prev = m
	self.fi = self.fi + 1
	self.t = self.t + fr

	local ended = E.IsOneTime ~= 0 and P.InfiniteLife == 0 and self.t > stop + P.Life
	if (ended or not can) and #self.parts == 0 then
		self.dead = true
	end

	return snap
end

function Emitter:Prune()
	local parts, t = self.parts, self.t
	local n = #parts
	local j = 0
	for i = 1, n do
		local p = parts[i]
		if t - p.birth < p.life then
			j = j + 1
			parts[j] = p
		end
	end
	for i = n, j + 1, -1 do
		parts[i] = nil
	end
end

function Emitter:Snapshot(m)
	local em, fr, t = self.em, self.fr, self.t
	local gpu = em.F.EmitterInfo.CalcType == 1
	local parts = self.parts
	local snap = self.snap
	if not snap then
		snap = {particles = {}}
		self.snap = snap
	end
	local list = snap.particles
	local count = #parts
	for i = 1, count do
		local p = parts[i]
		local age = t - p.birth
		local now = gpu and gpuPos(em, p, age, fr) or p.pos
		local x, y, z = now[1], now[2], now[3]
		local pm = p.mat
		local r1, r2, r3 = pm[1], pm[2], pm[3]
		local q = p.q
		if not q then
			q = {p = p, world = {}}
			p.q = q
		end
		q.age, q.posNow = age, now
		local w = q.world
		w[1] = r1[1] * x + r1[2] * y + r1[3] * z + r1[4]
		w[2] = r2[1] * x + r2[2] * y + r2[3] * z + r2[4]
		w[3] = r3[1] * x + r3[2] * y + r3[3] * z + r3[4]
		list[i] = q
	end
	for i = #list, count + 1, -1 do
		list[i] = nil
	end
	snap.t, snap.alphaFade, snap.mat, snap.warmCb = self.t, self.alphaFade, m, nil

	return snap
end

function Core.Camera(eye, target, fovy, aspect, near, far)
	near = near or 0.1
	far = far or 1000
	local f = {target[1] - eye[1], target[2] - eye[2], target[3] - eye[3]}
	f = vscale(f, 1 / vnorm(f))

	local r = vcross(f, {0, 1, 0})
	r = vscale(r, 1 / vnorm(r))

	local u = vcross(r, f)
	local view = {
		{r[1], r[2], r[3], -vdot(r, eye)},
		{u[1], u[2], u[3], -vdot(u, eye)},
		{-f[1], -f[2], -f[3], vdot(f, eye)},
		{0, 0, 0, 1}
	}
	local t = 1 / math.tan(math.rad(fovy) / 2)
	local proj = {
		{t / aspect, 0, 0, 0},
		{0, t, 0, 0},
		{0, 0, (far + near) / (near - far), 2 * far * near / (near - far)},
		{0, 0, -1, 0}
	}
	local bb = {
		{view[1][1], view[2][1], view[3][1], 0},
		{view[1][2], view[2][2], view[3][2], 0},
		{view[1][3], view[2][3], view[3][3], 0},
		{0, 0, 0, 1}
	}
	local vp = mat4Mul(proj, view)
	local rows = {}
	for _, m in ipairs({view, proj, vp, bb}) do
		for i = 1, 4 do
			rows[#rows + 1] = {m[i][1], m[i][2], m[i][3], m[i][4]}
		end
	end
	rows[#rows + 1] = {f[1], f[2], f[3], 0}
	rows[#rows + 1] = {eye[1], eye[2], eye[3], 1}
	rows[#rows + 1] = {near, far, near * far, far - near}

	return {cb = Core.Padded(rows), vp = vp, ivp = mat4Inv(vp), eye = eye}
end

local ZERO_ROW = {0, 0, 0, 0}

function Core.Padded(rows)
	local out = {}
	for i = 0, STATIC_ROWS - 1 do
		local r = rows[i + 1] or ZERO_ROW
		out[i] = {r[1], r[2], r[3], r[4]}
	end

	return out
end

function Core.DynamicCb(em, snap, fr)
	local I = em.F.EmitterInfo
	local m = snap.mat
	local rows = {
		{I.Color0R, I.Color0G, I.Color0B, I.Color0A},
		{I.Color1R, I.Color1G, I.Color1B, I.Color1A},
		{snap.t, #snap.particles, snap.t, fr}
	}
	local n = {}
	for c = 1, 3 do
		n[c] = sqrt(m[1][c] ^ 2 + m[2][c] ^ 2 + m[3][c] ^ 2)
	end
	local af = I.IsFadeAlphaFade ~= 0 and snap.alphaFade or 1
	local sf = I.IsScaleFade ~= 0 and snap.alphaFade or 1
	rows[4] = {af, sf * n[1], sf * n[2], sf * n[3]}
	for i = 1, 4 do
		rows[#rows + 1] = {m[i][1], m[i][2], m[i][3], m[i][4]}
	end
	for i = 1, 4 do
		local row = {m[i][1], m[i][2], m[i][3], m[i][4]}
		if i <= 3 then
			for c = 1, 3 do
				row[c] = row[c] / n[c]
			end
		end
		rows[#rows + 1] = row
	end

	return Core.Padded(rows)
end

local QUAD = {
	{pos = {-0.5, -0.5, 0}, uv = {0, 1}},
	{pos = {0.5, -0.5, 0}, uv = {1, 1}},
	{pos = {-0.5, 0.5, 0}, uv = {0, 0}},
	{pos = {0.5, 0.5, 0}, uv = {1, 0}}
}
local QUAD_IDX = {0, 1, 2, 2, 1, 3}

function Core.Geometry(em)
	if em.geo then return em.geo.verts, em.geo.idx end

	return QUAD, QUAD_IDX
end

local ZERO4 = {0, 0, 0, 0}
local ONE4 = {1, 1, 1, 1}
local ZERO3 = {0, 0, 0}

function Core.Draw(em, snap, cam, fr)
	local vs = em.vs
	local verts, idx = Core.Geometry(em)
	local D = Core.DynamicCb(em, snap, fr)
	local S, SI, W, P = em.S, em.SI, cam.cb, Core.PluginCb
	local ivp = cam.ivp
	local res = {}
	for pi, q in ipairs(snap.particles) do
		local p = q.p
		local m = p.mat
		local A = {
			LocalPosAttr = {p.pos[1], p.pos[2], p.pos[3], p.life},
			LocalVecAttr = {p.vel[1], p.vel[2], p.vel[3], p.birth},
			ScaleAttr = {p.scale[1], p.scale[2], p.scale[3], p.mom},
			RandomAttr = p.rnd,
			InitRotateAttr = {p.rot0[1], p.rot0[2], p.rot0[3], 0},
			EmtMat0Attr = m[1],
			EmtMat1Attr = m[2],
			EmtMat2Attr = m[3],
			EmtMat3Attr = ZERO4,
			LocalDiffAttr = p.diff or ZERO4,
			EmitterPluginAttr0 = ZERO4,
			EmitterPluginAttr1 = ZERO4,
			EmitterPluginAttr2 = ZERO4,
			EmitterPluginAttr3 = ZERO4,
			EmitterPluginAttr4 = ZERO4,
			VertexColor0Attr = ZERO4,
			Color0Attr = ONE4,
			Color1Attr = ONE4
		}
		local out = {}
		for vid, v in ipairs(verts) do
			local nrm = v.nrm or ZERO3
			A.PosAttr = {v.pos[1], v.pos[2], v.pos[3], 1}
			A.TexCoordAttr = {v.uv[1], v.uv[2], v.uv[1], v.uv[2]}
			A.NormalAttr = {nrm[1], nrm[2], nrm[3], 0}
			local o = vs(A, S, SI, D, W, P, vid - 1)
			local clip = o.gl_Position
			local w = mat4Apply(ivp, clip)
			o.world = {w[1] / w[4], w[2] / w[4], w[3] / w[4]}
			out[vid] = o
		end
		res[pi] = {q = q, verts = out}
	end

	return res, idx
end

Core.PluginCb = Core.Padded({})
Core.ONE4 = ONE4

function Core.LoadVs(code, name)
	local chunk, err = (CompileString and function(c, n)
		local f = CompileString(c, n, false)
		if isstring(f) then return nil, f end

		return f
	end or loadstring)(code, name)
	if not chunk then
		error(err)
	end

	return chunk(Core.H)
end

function Core.PrepareEmitter(em)
	em.S = Core.Padded(em.static)
	em.SI = Core.Padded(em.staticInt)

	return em
end

local function srt(I)
	local cx, sx = cos(I.RotateX), sin(I.RotateX)
	local cy, sy = cos(I.RotateY), sin(I.RotateY)
	local cz, sz = cos(I.RotateZ), sin(I.RotateZ)
	local rx = {{1, 0, 0, 0}, {0, cx, -sx, 0}, {0, sx, cx, 0}, {0, 0, 0, 1}}
	local ry = {{cy, 0, sy, 0}, {0, 1, 0, 0}, {-sy, 0, cy, 0}, {0, 0, 0, 1}}
	local rz = {{cz, -sz, 0, 0}, {sz, cz, 0, 0}, {0, 0, 1, 0}, {0, 0, 0, 1}}
	local r = mat4Mul(rz, mat4Mul(ry, rx))
	local s = {I.ScaleX, I.ScaleY, I.ScaleZ}
	for row = 1, 3 do
		for c = 1, 3 do
			r[row][c] = r[row][c] * s[c]
		end
	end
	r[1][4], r[2][4], r[3][4] = I.TransX, I.TransY, I.TransZ

	return r
end

Core.EmitterSrt = srt

local SRT_CACHE = setmetatable({}, {__mode = "k"})

function Core.ChildMat(pem, cem, loc, world, pmat)
	local I = cem.F.EmitterInfo
	local base = SRT_CACHE[I]
	if not base then
		base = srt(I)
		SRT_CACHE[I] = base
	end
	local m = mat4Copy(base)
	local follow = pem.F.EmitterInfo.FollowType == 1
	local pos = follow and world or loc
	for i = 1, 3 do
		m[i][4] = m[i][4] + pos[i]
	end
	if follow then
		return m
	end

	return mat4Mul(pmat, m)
end

function Core.ChildSeed(seed, i)
	return (seed + 1000 * (i + 1)) % TWO32
end

local EMPTY = {}

local function worldPos(p, out)
	local pos, pm = p.pos, p.mat
	local x, y, z = pos[1], pos[2], pos[3]
	local r1, r2, r3 = pm[1], pm[2], pm[3]
	out = out or {}
	out[1] = r1[1] * x + r1[2] * y + r1[3] * z + r1[4] * 1
	out[2] = r2[1] * x + r2[2] * y + r2[3] * z + r2[4] * 1
	out[3] = r3[1] * x + r3[2] * y + r3[3] * z + r3[4] * 1

	return out
end

local Children = {}
Children.__index = Children

function Core.NewChildren(pem, cem, seed, fr)
	return setmetatable({pem = pem, em = cem, seed = seed, fr = fr or 1, list = {}, byP = {}}, Children)
end

function Children:Track(psnap)
	local E = self.em.F.Emission
	for _, q in ipairs(psnap and psnap.particles or EMPTY) do
		local p = q.p
		local c = self.byP[p]
		if not c then
			local start = p.life * (E.Timing / 100)
			local stop = E.IsOneTime ~= 0 and start + E.Duration or E.Start + E.Duration
			local seed = Core.ChildSeed(self.seed, #self.list)
			c = {sim = Core.NewEmitter(self.em, seed, self.fr, {start, stop}), loc = {}, world = {}}
			self.list[#self.list + 1] = c
			self.byP[p] = c
		end
		local loc, pos = c.loc, p.pos
		loc[1], loc[2], loc[3] = pos[1], pos[2], pos[3]
		worldPos(p, c.world)
	end
end

function Children:Step(psnap, pmat, fading)
	self:Track(psnap)

	local out = {}
	for i, c in ipairs(self.list) do
		local snap = c.sim:Step(Core.ChildMat(self.pem, self.em, c.loc, c.world, pmat), fading)
		if snap then
			snap.instance = i - 1
			out[#out + 1] = snap
		end
	end

	return out
end

local Light = setmetatable({}, {__index = Emitter})
Light.__index = Light

function Core.NewLightChild(pem, cem, seed, fr)
	local e = Core.NewEmitter(cem, seed, fr)
	e.pem = pem
	e.states = {}

	return setmetatable(e, Light)
end

function Light:EmitFor(q, s, m, emvel)
	local E = self.em.F.Emission
	local age = q.age + self.fr
	local start = q.p.life * (E.Timing / 100)
	local stop = E.IsOneTime ~= 0 and start + E.Duration or q.p.life
	if age < start or age >= stop and s.flag then return end

	self.cntT, self.acc, self.nxt = s.cnt, s.acc, s.nxt
	local n0 = #self.parts
	if self.nxt <= self.cntT then
		self:Emit(m, emvel)
	else
		self.cntT = self.cntT + self.fr
	end
	s.cnt, s.acc, s.nxt = self.cntT, self.acc, self.nxt

	local parts = self.parts
	if #parts == n0 then return end

	local off = self.pem.F.EmitterInfo.FollowType == 1 and worldPos(q.p) or q.p.pos
	for i = n0 + 1, #parts do
		parts[i].pos = vadd(parts[i].pos, off)
		s.flag = true
	end
end

function Light:Step(psnap, pmat, fading)
	local em, fr = self.em, self.fr
	local I = em.F.EmitterInfo
	local fades = I.IsFadeAlphaFade ~= 0 or I.IsScaleFade ~= 0
	if fading and fades and em.F.ParticleData.InfiniteLife ~= 0 then
		self.alphaFade = self.alphaFade - fr / math.max(I.AlphaFadeTime, 1)
		if self.alphaFade < 0 then
			self.parts, psnap = {}, nil
		end
	end
	local m = Core.ChildMat(self.pem, em, ZERO3, ZERO3, pmat)
	local emvel = {0, 0, 0}
	if self.prev then
		local prev = self.prev
		emvel = mat3Apply(inv3(m), {m[1][4] - prev[1][4], m[2][4] - prev[2][4], m[3][4] - prev[3][4]})
	end

	for _, q in ipairs(psnap and psnap.particles or EMPTY) do
		local s = self.states[q.p]
		if not s then
			s = {cnt = 0, acc = 0, nxt = 0, flag = false}
			self.states[q.p] = s
		end
		self:EmitFor(q, s, m, emvel)
	end

	if em.F.EmitterInfo.CalcType ~= 1 then
		cpuSteps(em, self.parts, fr)
	end

	self:Prune()

	local snap = self:Snapshot(m)
	self.prev = m
	self.t = self.t + fr

	return snap
end

local function encode(v, out)
	local t = type(v)
	if t == "number" then
		if v ~= v then
			out[#out + 1] = "NaN"
		elseif v == huge then
			out[#out + 1] = "Infinity"
		elseif v == -huge then
			out[#out + 1] = "-Infinity"
		else
			out[#out + 1] = string.format("%.17g", v)
		end

		return
	end
	if t == "boolean" then
		out[#out + 1] = tostring(v)

		return
	end
	if t == "string" then
		out[#out + 1] = string.format("%q", v)

		return
	end
	if v[1] ~= nil or next(v) == nil then
		out[#out + 1] = "["
		for i = 1, #v do
			if i > 1 then
				out[#out + 1] = ","
			end
			encode(v[i], out)
		end
		out[#out + 1] = "]"

		return
	end

	out[#out + 1] = "{"
	local first = true
	for k, x in pairs(v) do
		if not first then
			out[#out + 1] = ","
		end
		first = false
		out[#out + 1] = string.format("%q:", tostring(k))
		encode(x, out)
	end
	out[#out + 1] = "}"
end

function Core.Json(v)
	local out = {}
	encode(v, out)

	return table.concat(out)
end

ZaPcf = ZaPcf or {}
ZaPcf.Core = Core

return Core

