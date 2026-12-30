-- oink.industries
-- lua source: lua/zarev/vp/za0408/ew408_rock__sub_glow.lua
local H = ...
local abs = H.abs
local band = H.band
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = (r1 + 0)
			r5 = (r4 * 0)
			r6 = fma(r2, 0.16666666666666666, r5)
			r5 = (r6 * 6.28318548)
			r2 = floor(r6)
			r7 = cos(r5)
			r5 = A.ScaleAttr[1]
			r8 = (0.0 - r2)
			r2 = (r6 + r8)
			r6 = fma(r7, 0.5, 0.5)
			r7 = (r2 >= 0.5)
			r8 = (r7 and 1.0 or 0.0)
			r7 = fma(r2, (-0.20000000298023224), 1.0)
			r2 = fma(r6, (-0.20000000298023224), 1.0)
			r6 = fma(r8, (-0.20000000298023224), 0.20000000298023224)
			r8 = abs(r7)
			r7 = (r8 + (-0.0))
			K[10] = (r2 * 1)
			r2 = mn(0.0, r4)
			r4 = (0.0 - r6)
			r6 = (r4 + 1.0)
			r4 = fma(0, r7, K[10])
			r7 = (r2 + (-0.0))
			r2 = clamp(r7, 0.0, 1.0)
			r7 = abs(r6)
			r6 = (r7 + (-0.0))
			r7 = (r2 + r5)
			r2 = fma(0, r6, r4)
			r6 = (1.0 / r3)
			r3 = (r1 * r6)
			r6 = A.ScaleAttr[2]
			r4 = A.ScaleAttr[4]
			r5 = (r3 >= 0)
			r8 = (r5 and 1.0 or 0.0)
			r5 = (r3 >= 1)
			r9 = (r5 and 1.0 or 0.0)
			r5 = (r3 + 0)
			r3 = fma(r8, (-0.49000000953674316), 0.49000000953674316)
			r10 = (r1 + D[2][4])
			r1 = (0.0 - r9)
			r11 = fma(r8, r1, r8)
			r1 = fma(r8, (-0.49000000953674316), 0.49000000953674316)
			r8 = fma(1.5399999618530273, r5, 0.49000000953674316)
			r12 = fma(1.5399999618530273, r5, 0.49000000953674316)
			r5 = A.LocalVecAttr[1]
			r13 = A.LocalVecAttr[2]
			r14 = A.LocalVecAttr[3]
			r15 = fma(r8, r11, r3)
			r3 = A.LocalPosAttr[1]
			r8 = A.LocalPosAttr[2]
			r16 = A.LocalPosAttr[3]
			r17 = fma(r12, r11, r1)
			r11 = (r10 * r10)
			r12 = (r2 * D[3][2])
			r1 = fma(r9, 2.0299999713897705, r15)
			r15 = fma(r9, 2.0299999713897705, r17)
			r17 = (r2 * D[3][3])
			r2 = (r11 * 0)
			r11 = (r1 * r12)
			r12 = (r15 * r17)
			r15 = (r2 * 0.5)
			r17 = (r15 * 0)
			r15 = (r2 * 0.5)
			r1 = (r15 * (-1))
			r15 = (r2 * 0.5)
			r2 = (r15 * 0)
			K[7] = (r7 * r11)
			r11 = fma(r10, r5, r17)
			K[13] = (r12 * r6)
			r12 = fma(r10, r13, r1)
			r1 = fma(r10, r14, r2)
			r10 = fma(r11, r4, r3)
			r3 = fma(r12, r4, r8)
			r8 = fma(r1, r4, r16)
			r16 = (r10 * D[4][1])
			r4 = (r10 * D[5][1])
			r1 = (r10 * D[6][1])
			r10 = fma(r3, D[4][2], r16)
			r16 = fma(r3, D[5][2], r4)
			r4 = fma(r3, D[6][2], r1)
			r1 = fma(r8, D[4][3], r10)
			r10 = fma(r8, D[5][3], r16)
			r16 = fma(r8, D[6][3], r4)
			K[8] = (r1 + D[4][4])
			K[12] = (r10 + D[5][4])
			K[14] = (r16 + D[6][4])
			r16 = (K[8] * W[10][1])
			r10 = (K[8] * W[11][1])
			r1 = fma(K[12], W[11][2], r10)
			r10 = fma(K[12], W[10][2], r16)
			r16 = fma(K[14], W[11][3], r1)
			r1 = fma(K[14], W[10][3], r10)
			r10 = (r16 + W[11][4])
			r16 = (r1 + W[10][4])
			r1 = fma(0.0, r16, r10)
			r4 = fma(0.0, r10, r16)
			r16 = (1.0 / r1)
			r1 = (r4 * 0)
			r10 = (0.0 - r1)
			r1 = fma(r16, r10, 0)
			r10 = (0.0 - r1)
			r1 = (r4 + r10)
			r10 = (r16 * r1)
			r16 = (0.0 - W[18][2])
			r1 = fma(r10, W[18][4], r16)
			r10 = (1.0 / r1)
			r1 = (0.0 - W[18][3])
			r16 = fma(r10, r1, 0)
			r1 = (r16 * 0.33333333333333331)
			r16 = clamp(r1, 0.0, 1.0)
			K[11] = (r16 <= 0.0)
			if (not K[11]) then
			else
				K[9] = (W[18][2] * 5.0)
			end
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			r6 = K[10]
			if r7 then
				r6 = 0.5
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0, r9)
			r9 = (K[7] * r5)
			r5 = (K[13] * r8)
			r8 = (r9 * W[12][1])
			r7 = (r9 * W[13][1])
			r6 = (r9 * W[14][1])
			r9 = fma(r5, W[12][2], r8)
			r8 = fma(r5, W[13][2], r7)
			r7 = fma(r5, W[14][2], r6)
			r6 = fma(0.0, W[12][3], r9)
			r9 = fma(0.0, W[13][3], r8)
			r8 = fma(0.0, W[14][3], r7)
			r7 = (r6 + W[12][4])
			r6 = (r9 + W[13][4])
			r9 = (r8 + W[14][4])
			r8 = (r7 + K[8])
			r7 = (r6 + K[12])
			r6 = (r9 + K[14])
			r9 = (r8 * W[0][1])
			r5 = (r8 * W[1][1])
			r10 = (r8 * W[2][1])
			r11 = fma(r7, W[0][2], r9)
			r9 = fma(r7, W[1][2], r5)
			r5 = fma(r7, W[2][2], r10)
			r10 = (r8 * W[3][1])
			r12 = fma(r6, W[0][3], r11)
			r11 = fma(r6, W[1][3], r9)
			r9 = fma(r6, W[2][3], r5)
			r5 = fma(r7, W[3][2], r10)
			r10 = (r12 + W[0][4])
			r12 = (r11 + W[1][4])
			r11 = (r9 + W[2][4])
			r9 = fma(r6, W[3][3], r5)
			r5 = (r10 * W[7][1])
			r13 = (r10 * W[6][1])
			r10 = (r11 + 0)
			r11 = (r9 + W[3][4])
			r9 = (r8 * W[9][1])
			r14 = fma(r12, W[7][2], r5)
			r5 = fma(r12, W[6][2], r13)
			r13 = fma(r7, W[9][2], r9)
			r9 = fma(r10, W[7][3], r14)
			r14 = fma(r10, W[6][3], r5)
			r5 = (r8 * W[11][1])
			r10 = (r8 * W[8][1])
			r8 = fma(r11, W[7][4], r9)
			r9 = fma(r6, W[9][3], r13)
			r13 = (1.0 / r8)
			r8 = fma(r7, W[8][2], r10)
			r10 = fma(r7, W[11][2], r5)
			r7 = fma(r11, W[6][4], r14)
			r14 = (r9 + W[9][4])
			r9 = fma(r6, W[8][3], r8)
			r8 = fma(r6, W[11][3], r10)
			r10 = (r7 * r13)
			r7 = (r9 + W[8][4])
			r9 = (r8 + W[11][4])
			r8 = (r10 * r9)
			r4 = r7
			r3 = r14
			r1 = r8
			r2 = r9
			if (not K[11]) then
			else
				r1 = K[9]
				r3 = 0
				r4 = 0
			end
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

