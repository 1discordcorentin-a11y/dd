-- oink.industries
-- lua source: lua/zarev/vp/za0585/ew0585_charge__moon_light_02.lua
local H = ...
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25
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
			r2 = A.ScaleAttr[1]
			r5 = (D[8][1] * D[8][1])
			r6 = fma(D[8][2], D[8][2], r5)
			r5 = (D[10][1] * D[10][1])
			r7 = (D[9][1] * D[9][1])
			r8 = fma(D[10][2], D[10][2], r5)
			r5 = fma(D[9][2], D[9][2], r7)
			r7 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r7)
			r9 = mn(0.0, r4)
			r10 = fma(D[9][3], D[9][3], r5)
			r5 = fma(D[10][3], D[10][3], r8)
			r8 = sqrt(r10)
			r11 = (r9 + (-0.0))
			r9 = clamp(r11, 0.0, 1.0)
			r11 = sqrt(r5)
			r12 = (r6 > 0.0)
			r6 = (r9 + r2)
			r2 = (r8 > 0.0)
			r9 = r8
			if r12 then
				r8 = rsq(r7)
				r7 = r8
			else
				r7 = 0
			end
			r8 = (r11 > 0.0)
			r11 = r7
			if (not r12) then
				r11 = 0
			end
			K[25] = r11
			if (not r12) then
				r9 = 0
			end
			K[16] = r9
			if r2 then
				r9 = rsq(r10)
				r10 = r9
			else
				r10 = 0
			end
			r9 = r10
			if r8 then
				r10 = rsq(r5)
				r5 = r10
			else
				r5 = 0
			end
			r10 = r5
			if r12 then
				r5 = (r11 * D[8][1])
				K[16] = r5
			end
			if r12 then
				r5 = (r11 * D[9][1])
				K[30] = r5
			else
				K[30] = 0
			end
			if r12 then
				r12 = (r11 * D[10][1])
				K[25] = r12
			end
			if (not r2) then
				r9 = 0
			end
			K[15] = r9
			if (not r8) then
				r10 = 0
			end
			K[20] = r10
			if r2 then
				r12 = (r9 * D[8][2])
				K[18] = r12
			else
				K[18] = 0
			end
			if r2 then
				r12 = (r9 * D[9][2])
				K[13] = r12
			else
				K[13] = 0
			end
			if r8 then
				r12 = (r10 * D[8][3])
				K[27] = r12
			else
				K[27] = 0
			end
			if r8 then
				r12 = (r10 * D[9][3])
				K[24] = r12
			else
				K[24] = 0
			end
			if r2 then
				r2 = (r9 * D[10][2])
				K[15] = r2
			end
			if r8 then
				r8 = (r10 * D[10][3])
				K[20] = r8
			end
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = A.RandomAttr[2]
			r10 = (r4 * 2.0)
			r2 = A.RandomAttr[3]
			r9 = floor(r10)
			r10 = (r3 + 0)
			r12 = (r8 * 2.0)
			r11 = (r4 + r8)
			r5 = floor(r12)
			r12 = (r2 * 2.0)
			r7 = floor(r12)
			r12 = (r9 < 0.0)
			r13 = (r12 and 1.0 or 0.0)
			r12 = (r8 + r2)
			r14 = (r4 + r2)
			r15 = (r9 > 0.0)
			r9 = (r15 and 1.0 or 0.0)
			r15 = fma(r11, 0.5, (-0.5))
			r11 = (r5 < 0.0)
			r16 = (r11 and 1.0 or 0.0)
			r11 = (r5 > 0.0)
			r5 = (r11 and 1.0 or 0.0)
			r11 = (r3 >= 0)
			r17 = (r11 and 1.0 or 0.0)
			r11 = fma(r10, 0.30000001192092896, 0.80000001192092896)
			r18 = (0.0 - r16)
			r16 = (r18 + r5)
			r5 = (0.0 - r13)
			r13 = (r5 + r9)
			r9 = (r7 < 0.0)
			r5 = (r9 and 1.0 or 0.0)
			r9 = fma(r10, 0, 1)
			r18 = (r7 > 0.0)
			r7 = (r18 and 1.0 or 0.0)
			r18 = fma(r10, 0.30000001192092896, 0.80000001192092896)
			r10 = fma(r17, (-0.80000001192092896), 0.80000001192092896)
			r19 = A.InitRotateAttr[1]
			r20 = A.InitRotateAttr[2]
			r21 = A.InitRotateAttr[3]
			r22 = (r3 >= 1)
			r3 = (r22 and 1.0 or 0.0)
			r22 = fma(r12, 0.5, (-0.5))
			r12 = fma(r14, 0.5, (-0.5))
			r14 = (r15 * 0)
			r15 = (0.0 - r5)
			r5 = (r15 + r7)
			r7 = fma(r17, (-0.80000001192092896), 0.80000001192092896)
			r15 = fma(r17, (-1), 1)
			r23 = (0.0 - r3)
			r24 = fma(r17, r23, r17)
			r17 = (r22 * 0)
			r22 = fma(r14, 2.0, 0)
			r14 = (r16 * 0)
			r16 = (r12 * 0)
			r12 = (r5 * 0)
			r5 = fma(r11, r24, r10)
			r10 = (r13 * 0)
			r13 = A.ScaleAttr[2]
			r11 = fma(r18, r24, r7)
			r7 = (r22 * r14)
			r18 = fma(r16, 2.0, 0)
			r16 = (r14 * r19)
			r14 = fma(r7, (-2.0), r22)
			r22 = A.ScaleAttr[3]
			r7 = (r12 * r20)
			r23 = fma(r17, 2.0, 0)
			r17 = (r10 * r21)
			r25 = (r18 * r10)
			r10 = fma(r16, (-2.0), r19)
			r16 = (r4 + (-0.5))
			r4 = fma(r7, (-2.0), r20)
			r7 = (r23 * r12)
			r12 = fma(r17, (-2.0), r21)
			r21 = (r8 + (-0.5))
			r8 = (r2 + (-0.5))
			r2 = fma(r9, r24, r15)
			r15 = fma(r7, (-2.0), r23)
			r7 = fma(r16, 0, r10)
			r16 = fma(r21, 0, r4)
			r4 = fma(r25, (-2.0), r18)
			r18 = fma(r8, 0, r12)
			r8 = fma(r3, 1.1000000238418579, r5)
			r5 = fma(r3, 1, r2)
			r2 = fma(r3, 1.1000000238418579, r11)
			r3 = fma(r14, r1, r7)
			r14 = fma(r15, r1, r16)
			r16 = fma(r4, r1, r18)
			r18 = (r6 * r8)
			r6 = (r5 * r13)
			r5 = (r2 * r22)
			r22 = sin(r3)
			K[9] = (r18 * D[3][2])
			r18 = cos(r3)
			r3 = sin(r14)
			K[10] = (r6 * D[3][3])
			r6 = cos(r14)
			K[28] = (r5 * D[3][4])
			r5 = cos(r16)
			r14 = sin(r16)
			r16 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r13 = A.LocalPosAttr[3]
			r8 = (r22 * r3)
			r4 = (r6 * r18)
			K[21] = (r5 * r6)
			K[22] = (r5 * r18)
			K[23] = (0.0 - r14)
			r1 = (r3 * r18)
			K[26] = (r5 * r3)
			r3 = (r22 * r6)
			K[12] = (r5 * r22)
			K[11] = fma(r14, r4, r8)
			K[29] = fma(r14, r8, r4)
			r8 = (0.0 - r1)
			K[8] = fma(r14, r3, r8)
			r8 = (0.0 - r3)
			K[17] = fma(r14, r1, r8)
			r14 = (r16 * D[6][1])
			r1 = (r16 * D[4][1])
			r8 = (r16 * D[5][1])
			r16 = fma(r2, D[6][2], r14)
			r14 = fma(r2, D[4][2], r1)
			r1 = fma(r2, D[5][2], r8)
			r8 = fma(r13, D[4][3], r14)
			r14 = fma(r13, D[6][3], r16)
			r16 = fma(r13, D[5][3], r1)
			K[7] = (r8 + D[4][4])
			K[14] = (r16 + D[5][4])
			K[19] = (r14 + D[6][4])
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
		r2 = 0
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 1
			r3 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, (-1), r6)
			r6 = (K[9] * r8)
			r8 = (K[10] * r5)
			r5 = (K[28] * r7)
			r7 = (r8 * K[23])
			r9 = fma(r6, K[21], r7)
			r7 = (r8 * K[22])
			r10 = (0.0 * r8)
			r11 = (r8 * K[12])
			r8 = fma(K[26], r5, r9)
			r9 = fma(r6, K[11], r7)
			r7 = fma(0.0, r6, r10)
			r10 = fma(r6, K[8], r11)
			r6 = fma(K[17], r5, r9)
			r9 = (0.0 + r8)
			r8 = fma(K[29], r5, r10)
			r10 = (0.0 + r6)
			r6 = (r9 * K[16])
			r11 = fma(0.0, r5, r7)
			r7 = (r9 * K[30])
			r5 = (0.0 + r8)
			r8 = fma(r10, K[18], r6)
			r6 = (r9 * K[25])
			r9 = (r11 + 1.0)
			r11 = fma(r10, K[13], r7)
			r7 = fma(r5, K[27], r8)
			r8 = fma(r10, K[15], r6)
			r10 = fma(r5, K[24], r11)
			r11 = fma(K[7], r9, r7)
			r7 = fma(r5, K[20], r8)
			r8 = fma(K[14], r9, r10)
			r10 = (r11 * W[0][1])
			r5 = (r11 * W[1][1])
			r6 = fma(K[19], r9, r7)
			r7 = (r11 * W[2][1])
			r9 = fma(r8, W[0][2], r10)
			r10 = fma(r8, W[1][2], r5)
			r5 = fma(r8, W[2][2], r7)
			r7 = fma(r6, W[0][3], r9)
			r9 = (r11 * W[3][1])
			r12 = fma(r6, W[1][3], r10)
			r10 = fma(r6, W[2][3], r5)
			r5 = (r7 + W[0][4])
			r7 = fma(r8, W[3][2], r9)
			r9 = (r12 + W[1][4])
			r12 = (r10 + W[2][4])
			r10 = (r5 * W[7][1])
			r13 = (r5 * W[6][1])
			r5 = fma(r6, W[3][3], r7)
			r7 = (r12 + 0)
			r12 = fma(r9, W[7][2], r10)
			r10 = (r11 * W[9][1])
			r14 = (r5 + W[3][4])
			r5 = fma(r9, W[6][2], r13)
			r9 = (r11 * W[8][1])
			r13 = fma(r7, W[7][3], r12)
			r12 = fma(r8, W[9][2], r10)
			r10 = (r11 * W[11][1])
			r11 = fma(r14, W[7][4], r13)
			r13 = fma(r7, W[6][3], r5)
			r7 = (1.0 / r11)
			r11 = fma(r8, W[8][2], r9)
			r9 = fma(r6, W[9][3], r12)
			r12 = fma(r8, W[11][2], r10)
			r10 = fma(r14, W[6][4], r13)
			r13 = fma(r6, W[8][3], r11)
			r11 = (r9 + W[9][4])
			r9 = fma(r6, W[11][3], r12)
			r6 = (r10 * r7)
			r7 = (r13 + W[8][4])
			r13 = (r9 + W[11][4])
			r9 = (r6 * r13)
			r3 = r7
			r2 = r11
			r1 = r9
			r4 = r13
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

