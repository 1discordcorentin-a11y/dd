-- oink.industries
-- lua source: lua/zarev/vp/za0585/ew0585_charge__moon_light_01.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = fma(D[8][3], D[8][3], r5)
			r5 = A.RandomAttr[1]
			r7 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r4)
			r8 = fma(D[10][3], D[10][3], r2)
			r9 = sqrt(r7)
			r10 = (r6 > 0.0)
			r6 = sqrt(r8)
			r11 = (r9 > 0.0)
			r12 = A.ScaleAttr[1]
			r13 = mn(0.0, r5)
			r14 = r2
			r2 = r6
			r15 = r9
			if r10 then
				r9 = rsq(r4)
				r14 = r9
			end
			r9 = (r6 > 0.0)
			r6 = r14
			if r11 then
				r14 = rsq(r7)
				r7 = r14
			else
				r7 = 0
			end
			r14 = r7
			if (not r10) then
				r6 = 0
			end
			K[27] = r6
			if (not r10) then
				r2 = 0
			end
			r7 = (r13 + (-0.0))
			r13 = clamp(r7, 0.0, 1.0)
			K[18] = r2
			if (not r10) then
				r15 = 0
			end
			K[30] = r15
			if (not r11) then
				r14 = 0
			end
			K[25] = r14
			if r9 then
				r15 = rsq(r8)
				r8 = r15
			else
				r8 = 0
			end
			r15 = r8
			if r10 then
				r8 = (r6 * D[8][1])
				K[30] = r8
			end
			if r10 then
				r8 = (r6 * D[9][1])
				K[18] = r8
			end
			if r11 then
				r8 = (r14 * D[8][2])
				r2 = r8
			else
				r2 = 0
			end
			K[8] = r2
			if r11 then
				r2 = (r14 * D[9][2])
				r8 = r2
			else
				r8 = 0
			end
			r2 = (r13 + r12)
			K[20] = r8
			if r10 then
				r10 = (r6 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r10 = (r14 * D[10][2])
				K[25] = r10
			end
			if (not r11) then
				K[20] = 0
			end
			if (not r11) then
				K[8] = 0
			end
			if (not r9) then
				r15 = 0
			end
			K[15] = r15
			if r9 then
				r11 = (r15 * D[8][3])
				K[12] = r11
			else
				K[12] = 0
			end
			if r9 then
				r11 = (r15 * D[9][3])
				K[7] = r11
			else
				K[7] = 0
			end
			if r9 then
				r9 = (r15 * D[10][3])
				K[15] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r15 = (r5 * 2.0)
			r11 = floor(r15)
			r15 = A.RandomAttr[3]
			r10 = (r9 * 2.0)
			r14 = floor(r10)
			r10 = (r11 < 0.0)
			r6 = (r10 and 1.0 or 0.0)
			r10 = (r5 + r9)
			r8 = (r11 > 0.0)
			r11 = (r8 and 1.0 or 0.0)
			r8 = (r15 * 2.0)
			r13 = (r9 + r15)
			r12 = floor(r8)
			r8 = (r5 + r15)
			r7 = (r14 < 0.0)
			r4 = (r7 and 1.0 or 0.0)
			r7 = (r14 > 0.0)
			r14 = (r7 and 1.0 or 0.0)
			r7 = (0.0 - r6)
			r6 = (r7 + r11)
			r7 = fma(r10, 0.5, (-0.5))
			r10 = fma(r13, 0.5, (-0.5))
			r13 = fma(r8, 0.5, (-0.5))
			r8 = (r12 < 0.0)
			r11 = (r8 and 1.0 or 0.0)
			r8 = (r3 + 0)
			r16 = (r12 > 0.0)
			r12 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r4)
			r4 = (r16 + r14)
			r16 = (r3 >= 0)
			r14 = (r16 and 1.0 or 0.0)
			r16 = fma(r8, 0.30000001192092896, 0.80000001192092896)
			r17 = (0.0 - r11)
			r11 = (r17 + r12)
			r12 = fma(r8, 0, 1)
			r17 = fma(r14, (-1), 1)
			r18 = fma(r8, 0.30000001192092896, 0.80000001192092896)
			r8 = A.InitRotateAttr[1]
			r19 = A.InitRotateAttr[2]
			r20 = A.InitRotateAttr[3]
			r21 = (r10 * 0)
			r10 = (r3 >= 1)
			r3 = (r10 and 1.0 or 0.0)
			r10 = fma(r14, (-0.80000001192092896), 0.80000001192092896)
			r22 = fma(r14, (-0.80000001192092896), 0.80000001192092896)
			r23 = (r7 * 0)
			r7 = (0.0 - r3)
			r24 = fma(r14, r7, r14)
			r7 = fma(r21, 2.0, 0)
			r21 = fma(r23, 2.0, 0)
			r23 = (r4 * 0)
			r4 = (r13 * 0)
			r13 = fma(r12, r24, r17)
			r12 = (r6 * 0)
			r6 = A.ScaleAttr[2]
			r17 = fma(r16, r24, r10)
			r10 = fma(r18, r24, r22)
			r22 = (r11 * 0)
			r11 = (r21 * r23)
			r18 = fma(r4, 2.0, 0)
			r4 = A.ScaleAttr[3]
			r24 = (r23 * r8)
			r23 = (r12 * r20)
			r16 = (r22 * r19)
			r14 = (r18 * r12)
			r12 = (r7 * r22)
			r22 = fma(r11, (-2.0), r21)
			r21 = fma(r24, (-2.0), r8)
			r24 = fma(r23, (-2.0), r20)
			r20 = fma(r16, (-2.0), r19)
			r16 = (r15 + (-0.5))
			r15 = (r5 + (-0.5))
			r5 = (r9 + (-0.5))
			r9 = fma(r14, (-2.0), r18)
			r14 = fma(r12, (-2.0), r7)
			r7 = fma(r3, 1.1000000238418579, r17)
			r17 = fma(r16, 0, r24)
			r16 = fma(r15, 0, r21)
			r15 = fma(r5, 0, r20)
			r20 = fma(r3, 1, r13)
			r13 = fma(r3, 1.1000000238418579, r10)
			r10 = (r2 * r7)
			r2 = fma(r9, r1, r17)
			r17 = fma(r22, r1, r16)
			r22 = fma(r14, r1, r15)
			r15 = (r20 * r6)
			r20 = (r13 * r4)
			K[9] = (r10 * D[3][2])
			r10 = cos(r2)
			K[10] = (r15 * D[3][3])
			r15 = sin(r2)
			r2 = cos(r17)
			K[13] = (r20 * D[3][4])
			r20 = sin(r17)
			r17 = sin(r22)
			r13 = cos(r22)
			r22 = A.LocalPosAttr[1]
			r4 = A.LocalPosAttr[2]
			r6 = A.LocalPosAttr[3]
			K[21] = (0.0 - r15)
			K[22] = (r10 * r2)
			r1 = (r17 * r2)
			r14 = (r20 * r17)
			r16 = (r13 * r2)
			K[26] = (r10 * r13)
			K[14] = (r10 * r17)
			r17 = (r20 * r13)
			K[29] = (r10 * r20)
			K[11] = fma(r15, r16, r14)
			K[28] = fma(r15, r14, r16)
			r16 = (0.0 - r1)
			K[19] = fma(r15, r17, r16)
			r16 = (0.0 - r17)
			K[17] = fma(r15, r1, r16)
			r1 = (r22 * D[6][1])
			r15 = (r22 * D[4][1])
			r16 = (r22 * D[5][1])
			r22 = fma(r4, D[6][2], r1)
			r1 = fma(r4, D[4][2], r15)
			r15 = fma(r4, D[5][2], r16)
			r16 = fma(r6, D[6][3], r22)
			r22 = fma(r6, D[4][3], r1)
			r1 = fma(r6, D[5][3], r15)
			K[23] = (r22 + D[4][4])
			K[16] = (r1 + D[5][4])
			K[24] = (r16 + D[6][4])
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
			r5 = fma(0.5, (-0.40000000596046448), r6)
			r6 = (K[9] * r8)
			r8 = (K[10] * r5)
			r5 = (K[13] * r7)
			r7 = (0.0 * r8)
			r9 = (r8 * K[21])
			r10 = fma(0.0, r6, r7)
			r7 = fma(r6, K[26], r9)
			r9 = (r8 * K[22])
			r11 = (r8 * K[29])
			r8 = fma(K[14], r5, r7)
			r7 = fma(r6, K[11], r9)
			r9 = fma(r6, K[19], r11)
			r6 = (0.0 + r8)
			r8 = fma(K[17], r5, r7)
			r7 = fma(K[28], r5, r9)
			r9 = fma(0.0, r5, r10)
			r5 = (0.0 + r8)
			r8 = (r6 * K[30])
			r10 = (r6 * K[18])
			r11 = (0.0 + r7)
			r7 = fma(r5, K[8], r8)
			r8 = (r6 * K[27])
			r6 = fma(r5, K[20], r10)
			r10 = (r9 + 1.0)
			r9 = fma(r11, K[12], r7)
			r7 = fma(r5, K[25], r8)
			r5 = fma(r11, K[7], r6)
			r6 = fma(K[23], r10, r9)
			r9 = fma(r11, K[15], r7)
			r7 = fma(K[16], r10, r5)
			r5 = (r6 * W[0][1])
			r11 = (r6 * W[1][1])
			r8 = fma(K[24], r10, r9)
			r9 = (r6 * W[2][1])
			r10 = (r6 * W[3][1])
			r12 = fma(r7, W[0][2], r5)
			r5 = fma(r7, W[1][2], r11)
			r11 = fma(r7, W[2][2], r9)
			r9 = fma(r7, W[3][2], r10)
			r10 = fma(r8, W[0][3], r12)
			r12 = fma(r8, W[1][3], r5)
			r5 = fma(r8, W[2][3], r11)
			r11 = fma(r8, W[3][3], r9)
			r9 = (r10 + W[0][4])
			r10 = (r12 + W[1][4])
			r12 = (r5 + W[2][4])
			r5 = (r6 * W[9][1])
			r13 = (r9 * W[7][1])
			r14 = (r9 * W[6][1])
			r9 = (r11 + W[3][4])
			r11 = (r12 + 0)
			r12 = fma(r10, W[7][2], r13)
			r13 = fma(r10, W[6][2], r14)
			r14 = (r6 * W[8][1])
			r10 = fma(r7, W[9][2], r5)
			r5 = (r6 * W[11][1])
			r6 = fma(r11, W[7][3], r12)
			r12 = fma(r11, W[6][3], r13)
			r11 = fma(r7, W[8][2], r14)
			r14 = fma(r8, W[9][3], r10)
			r10 = fma(r7, W[11][2], r5)
			r7 = fma(r9, W[7][4], r6)
			r6 = fma(r9, W[6][4], r12)
			r12 = (1.0 / r7)
			r7 = fma(r8, W[8][3], r11)
			r11 = (r14 + W[9][4])
			r14 = fma(r8, W[11][3], r10)
			r8 = (r14 + W[11][4])
			r14 = (r6 * r12)
			r6 = (r7 + W[8][4])
			r7 = (r14 * r8)
			r3 = r6
			r2 = r11
			r1 = r7
			r4 = r8
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

