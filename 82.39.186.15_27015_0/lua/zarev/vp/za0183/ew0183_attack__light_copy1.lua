-- oink.industries
-- lua source: lua/zarev/vp/za0183/ew0183_attack__light_copy1.lua
local H = ...
local band = H.band
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23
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
			r3 = W[18][2]
		else
			r3 = 0
		end
		if K[5] then
			r2 = (r3 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[6]) then
		else
			r2 = A.RandomAttr[2]
			r3 = (r1 + D[2][4])
			r4 = A.RandomAttr[3]
			r5 = A.RandomAttr[1]
			r6 = A.ScaleAttr[4]
			r7 = (r2 * 2.0)
			r8 = floor(r7)
			r7 = (r4 * 2.0)
			r9 = floor(r7)
			r7 = A.LocalPosAttr[1]
			r10 = A.LocalPosAttr[2]
			r11 = A.LocalPosAttr[3]
			r12 = A.LocalVecAttr[1]
			r13 = A.LocalVecAttr[2]
			r14 = A.LocalVecAttr[3]
			r15 = (r5 * 2.0)
			r16 = floor(r15)
			r15 = (r3 * r3)
			r17 = (r8 > 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = (r8 < 0.0)
			K[15] = (r17 and 1.0 or 0.0)
			r17 = (r15 * 0)
			r15 = (r9 > 0.0)
			r8 = (r15 and 1.0 or 0.0)
			r15 = (0.0 - K[15])
			r19 = (r18 + r15)
			r15 = (r16 > 0.0)
			r18 = (r15 and 1.0 or 0.0)
			r15 = (r17 * 0.5)
			r20 = (r15 * 0)
			r15 = (r17 * 0.5)
			r21 = (r15 * (-1))
			r15 = (r17 * 0.5)
			r17 = (r15 * 0)
			r15 = (r9 < 0.0)
			r9 = (r15 and 1.0 or 0.0)
			r15 = (r16 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = fma(r3, r12, r20)
			r12 = fma(r3, r13, r21)
			r13 = fma(r3, r14, r17)
			r17 = (0.0 - r16)
			r16 = (r18 + r17)
			r17 = fma(r15, r6, r7)
			r7 = (0.0 - r9)
			r9 = (r8 + r7)
			r7 = fma(r12, r6, r10)
			r10 = fma(r13, r6, r11)
			r13 = (r17 * D[6][1])
			r11 = (r17 * D[4][1])
			r6 = (r17 * D[5][1])
			r17 = (r5 + r2)
			r12 = (r2 + r4)
			r8 = (r5 + r4)
			r15 = fma(r7, D[6][2], r13)
			r13 = fma(r7, D[4][2], r11)
			r11 = fma(r7, D[5][2], r6)
			r7 = A.InitRotateAttr[1]
			r6 = A.InitRotateAttr[2]
			r18 = A.InitRotateAttr[3]
			r3 = fma(r17, 0.5, (-0.5))
			r17 = fma(r10, D[4][3], r13)
			r13 = fma(r12, 0.5, (-0.5))
			r12 = fma(r8, 0.5, (-0.5))
			r8 = fma(r10, D[5][3], r11)
			K[20] = (r17 + D[4][4])
			r17 = (r3 * 0)
			r3 = (r13 * 0)
			r13 = (r12 * 0)
			r12 = fma(r10, D[6][3], r15)
			K[13] = (r8 + D[5][4])
			r8 = (r19 * 0)
			r19 = fma(r17, 2.0, 0)
			r17 = fma(r3, 2.0, 0)
			r3 = fma(r13, 2.0, 0)
			r13 = (r16 * 0)
			r16 = (0.0 - K[20])
			r10 = (r16 + W[17][1])
			r16 = (r9 * 0)
			K[18] = (r12 + D[6][4])
			r12 = A.ScaleAttr[1]
			r9 = A.ScaleAttr[2]
			r15 = (0.0 - K[13])
			r11 = (r15 + W[17][2])
			r15 = (r3 * r13)
			r14 = (r8 * r7)
			r21 = (r10 * r10)
			r20 = (r13 * r18)
			r13 = (0.0 - K[18])
			r22 = (r13 + W[17][3])
			r13 = (r16 * r6)
			r23 = fma(r15, (-2.0), r3)
			r3 = fma(r14, (-2.0), r7)
			r7 = fma(r11, r11, r21)
			r21 = fma(r20, (-2.0), r18)
			r18 = (r17 * r16)
			r16 = fma(r13, (-2.0), r6)
			r13 = (r19 * r8)
			r8 = (r2 + (-0.5))
			r2 = fma(r22, r22, r7)
			r7 = (r4 + (-0.5))
			r4 = rsq(r2)
			r6 = mn(0.0, r5)
			r20 = sqrt(r2)
			r2 = (r5 + (-0.5))
			r5 = fma(r18, (-2.0), r17)
			r18 = fma(r8, 0, r16)
			r16 = fma(r7, 6.2831854820251465, r21)
			r21 = (r6 + (-0.0))
			r6 = clamp(r21, 0.0, 1.0)
			r21 = (r9 * 1)
			r9 = fma(r13, (-2.0), r19)
			r13 = fma(r2, 0, r3)
			r2 = fma(r5, r1, r18)
			r5 = fma(r23, r1, r16)
			K[22] = (r22 * r4)
			K[10] = (r10 * r4)
			K[25] = (r11 * r4)
			r11 = (r6 + r12)
			K[27] = (r21 * D[3][3])
			r21 = fma(r9, r1, r13)
			r13 = (0.0 - W[1][2])
			r9 = (K[22] * r13)
			r13 = (0.0 - W[1][3])
			r1 = (K[10] * r13)
			r13 = (0.0 - W[1][1])
			r6 = (K[25] * r13)
			r13 = (r11 * 1)
			r11 = sin(r2)
			r12 = (0.0 - W[1][3])
			r4 = (0.0 - r9)
			r9 = fma(K[25], r12, r4)
			r4 = cos(r2)
			r2 = (0.0 - W[1][1])
			r12 = (0.0 - r1)
			r1 = fma(K[22], r2, r12)
			K[28] = (r13 * D[3][2])
			r13 = cos(r21)
			r12 = (r9 * r9)
			r2 = sin(r21)
			r21 = (0.0 - W[1][2])
			r10 = (0.0 - r6)
			r6 = fma(K[10], r21, r10)
			r21 = cos(r5)
			r10 = fma(r1, r1, r12)
			r12 = sin(r5)
			r5 = fma(r6, r6, r10)
			r10 = (r13 * r11)
			r22 = rsq(r5)
			r5 = (r2 * r11)
			r11 = (r2 * r4)
			r16 = (r13 * r4)
			K[23] = (r21 * r13)
			K[24] = (r21 * r2)
			K[12] = (r21 * r4)
			K[11] = (0.0 - r12)
			r4 = (0.0 - r10)
			K[9] = fma(r12, r11, r4)
			K[8] = fma(r12, r16, r5)
			K[17] = (r1 * r22)
			K[16] = (r6 * r22)
			K[14] = (r9 * r22)
			r22 = (K[22] * K[17])
			r9 = (K[10] * K[16])
			r6 = (K[25] * K[14])
			r1 = (0.0 - r22)
			K[19] = fma(K[25], K[16], r1)
			r1 = (0.0 - r9)
			K[7] = fma(K[22], K[14], r1)
			r1 = (0.0 - r6)
			K[26] = fma(K[10], K[17], r1)
			r1 = mn(r20, 5)
			K[21] = (r1 * 0.20000000000000001)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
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
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			r6 = K[15]
			if (not r5) then
				r8 = (-0.5)
			end
			if r7 then
				r6 = 0.5
			end
			r5 = r6
			if (not r7) then
				r5 = (-0.5)
			end
			r7 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r8)
			r8 = (K[27] * r5)
			r5 = (K[28] * r7)
			r7 = (r8 * K[11])
			r6 = (r8 * K[23])
			r9 = (r8 * K[24])
			r8 = fma(r5, K[12], r7)
			r7 = fma(r5, K[8], r6)
			r6 = fma(r5, K[9], r9)
			r9 = (0.0 + r8)
			r8 = (0.0 + r7)
			r7 = (K[14] * r9)
			r5 = (K[16] * r9)
			r10 = (K[17] * r9)
			r9 = (0.0 + r6)
			r6 = fma(K[19], r8, r7)
			r7 = fma(K[7], r8, r10)
			r10 = fma(K[26], r8, r5)
			r8 = fma(K[10], r9, r6)
			r6 = fma(K[25], r9, r7)
			r7 = fma(K[22], r9, r10)
			r9 = (0.0 + r8)
			r8 = (0.0 + r6)
			r6 = (0.0 + r7)
			r7 = fma(K[21], r9, K[20])
			r9 = fma(K[21], r8, K[13])
			r8 = (r7 * W[9][1])
			r10 = fma(r6, K[21], K[18])
			r6 = (r7 * W[8][1])
			r5 = (r7 * W[10][1])
			r11 = fma(r9, W[9][2], r8)
			r8 = (r7 * W[11][1])
			r7 = fma(r9, W[8][2], r6)
			r6 = fma(r9, W[10][2], r5)
			r5 = fma(r10, W[9][3], r11)
			r11 = fma(r9, W[11][2], r8)
			r8 = fma(r10, W[8][3], r7)
			r7 = fma(r10, W[10][3], r6)
			r6 = (r5 + W[9][4])
			r5 = fma(r10, W[11][3], r11)
			r11 = (r8 + W[8][4])
			r8 = (r7 + W[10][4])
			r7 = (r5 + W[11][4])
			r4 = r11
			r3 = r6
			r1 = r8
			r2 = r7
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

