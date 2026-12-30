-- oink.industries
-- lua source: lua/zarev/vp/za0408/ew0408_bullet__sentan_glow.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34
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
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = mn(0.0, r4)
			r9 = sqrt(r6)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			if r11 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = r2
			if (not r11) then
				r5 = 0
			end
			K[13] = r5
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r12) then
				r2 = 0
			end
			K[10] = r2
			if r9 then
				r6 = rsq(r10)
				r10 = r6
			else
				r10 = 0
			end
			r6 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[30] = r10
			else
				K[30] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[17] = r10
			else
				K[17] = 0
			end
			if r12 then
				r10 = (r2 * D[8][2])
				r13 = r10
			else
				r13 = 0
			end
			K[8] = r13
			if r12 then
				r13 = (r2 * D[9][2])
				r10 = r13
			else
				r10 = 0
			end
			r13 = (r8 + r7)
			K[18] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[13] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[10] = r11
			end
			if (not r12) then
				K[18] = 0
			end
			if (not r12) then
				K[8] = 0
			end
			if (not r9) then
				r6 = 0
			end
			K[15] = r6
			if r9 then
				r12 = (r6 * D[8][3])
				K[27] = r12
			else
				K[27] = 0
			end
			if r9 then
				r12 = (r6 * D[9][3])
				K[25] = r12
			else
				K[25] = 0
			end
			if r9 then
				r9 = (r6 * D[10][3])
				K[15] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r12 = (r4 + r9)
			r11 = (r9 + r6)
			r2 = (r4 + r6)
			r5 = fma(r12, 0.5, (-0.5))
			r12 = fma(r11, 0.5, (-0.5))
			r11 = fma(r2, 0.5, (-0.5))
			r2 = (r4 * 2.0)
			r10 = floor(r2)
			r2 = (r10 < 0.0)
			r7 = (r2 and 1.0 or 0.0)
			r2 = (r6 * 2.0)
			r8 = floor(r2)
			r2 = (r10 > 0.0)
			r10 = (r2 and 1.0 or 0.0)
			r2 = (r3 + 0)
			r14 = (0.0 - r7)
			r7 = (r14 + r10)
			r10 = (r9 * 2.0)
			r14 = fma(r2, 2.3333341404795829, 0.52999997138977051)
			r15 = floor(r10)
			r10 = fma(r2, 0, 1)
			r16 = fma(r2, 2.3333341404795829, 0.52999997138977051)
			r2 = (r3 + (-0.17000000178813934))
			r17 = (r5 * 0)
			r5 = fma(0.33333336092807747, r2, 0.80000001192092896)
			r18 = (r15 < 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = fma(0, r2, 1)
			r20 = fma(0.33333336092807747, r2, 0.80000001192092896)
			r2 = (r3 + (-0.059999998658895493))
			r21 = (r15 > 0.0)
			r15 = (r21 and 1.0 or 0.0)
			r21 = (r12 * 0)
			r12 = (r11 * 0)
			r11 = (r8 < 0.0)
			r22 = (r11 and 1.0 or 0.0)
			r11 = fma(1.1818181048493761, r2, 0.67000001668930054)
			r23 = (r8 > 0.0)
			r8 = (r23 and 1.0 or 0.0)
			r23 = fma(0, r2, 1)
			r24 = fma(1.1818181048493761, r2, 0.67000001668930054)
			r2 = (0.0 - r19)
			r19 = (r2 + r15)
			r15 = (r3 >= 0)
			r2 = (r15 and 1.0 or 0.0)
			r15 = (r3 + (-0.34999999403953552))
			r25 = (0.0 - r22)
			r22 = (r25 + r8)
			r25 = (r3 >= 0.059999998658895493)
			r8 = (r25 and 1.0 or 0.0)
			r25 = fma(r2, (-1), 1)
			r26 = fma(0.21538459140168162, r15, 0.86000001430511475)
			r27 = fma(0, r15, 1)
			r28 = fma(0.21538459140168162, r15, 0.86000001430511475)
			r15 = fma(r2, (-0.52999997138977051), 0.52999997138977051)
			r29 = (0.0 - r8)
			r30 = fma(r2, r29, r2)
			r29 = fma(r17, 2.0, 0)
			r17 = (r3 >= 0.17000000178813934)
			r31 = (r17 and 1.0 or 0.0)
			r17 = fma(r21, 2.0, 0)
			r21 = fma(r12, 2.0, 0)
			r12 = A.InitRotateAttr[1]
			r32 = A.InitRotateAttr[2]
			r33 = A.InitRotateAttr[3]
			r34 = fma(r10, r30, r25)
			r10 = fma(r2, (-0.52999997138977051), 0.52999997138977051)
			r2 = fma(r14, r30, r15)
			r14 = (0.0 - r31)
			r15 = fma(r8, r14, r8)
			r14 = (r19 * 0)
			r19 = (r3 >= 0.34999999403953552)
			r8 = (r19 and 1.0 or 0.0)
			r19 = (r22 * 0)
			r22 = fma(r16, r30, r10)
			r10 = fma(r11, r15, r2)
			r11 = (r7 * 0)
			r7 = (0.0 - r8)
			r2 = fma(r31, r7, r31)
			r31 = fma(r24, r15, r22)
			r22 = fma(r23, r15, r34)
			r23 = A.ScaleAttr[2]
			r15 = (r29 * r14)
			r34 = (r17 * r19)
			r24 = fma(r5, r2, r10)
			r5 = fma(r20, r2, r31)
			r20 = fma(r18, r2, r22)
			r22 = A.ScaleAttr[3]
			r18 = fma(r15, (-2.0), r29)
			r29 = A.ScaleAttr[4]
			r15 = (r14 * r12)
			r14 = (r3 >= 1)
			r3 = (r14 and 1.0 or 0.0)
			r14 = A.LocalVecAttr[1]
			r2 = A.LocalVecAttr[2]
			r31 = A.LocalVecAttr[3]
			r10 = (r1 + D[2][4])
			r7 = fma(r34, (-2.0), r17)
			r17 = (r21 * r11)
			r34 = (r11 * r33)
			r11 = fma(r15, (-2.0), r12)
			r12 = (r19 * r32)
			r19 = (r10 * r10)
			r15 = (0.0 - r3)
			r30 = fma(r8, r15, r8)
			r8 = fma(r17, (-2.0), r21)
			r21 = fma(r34, (-2.0), r33)
			r33 = (r6 + (-0.5))
			r6 = (r4 + (-0.5))
			r4 = (r19 * 0)
			r19 = fma(r26, r30, r24)
			r26 = fma(r27, r30, r20)
			r20 = fma(r28, r30, r5)
			r28 = fma(r33, 0, r21)
			r33 = fma(r12, (-2.0), r32)
			r32 = fma(r6, 0, r11)
			r6 = (r9 + (-0.5))
			r9 = (r4 * 0.5)
			r11 = (r9 * (-1))
			r9 = (r4 * 0.5)
			r12 = (r9 * 0)
			r9 = (r4 * 0.5)
			r4 = (r9 * 0)
			r9 = fma(r6, 0, r33)
			r33 = A.LocalPosAttr[1]
			r6 = A.LocalPosAttr[2]
			r21 = A.LocalPosAttr[3]
			r5 = fma(r3, 1, r26)
			r26 = fma(r18, r1, r32)
			r18 = fma(r8, r1, r28)
			r28 = fma(r3, 1, r20)
			r20 = fma(r3, 1, r19)
			r3 = fma(r7, r1, r9)
			r7 = (r5 * r23)
			r23 = fma(r10, r14, r4)
			r4 = (r28 * r22)
			r22 = cos(r18)
			r28 = (r13 * r20)
			r20 = sin(r18)
			r18 = sin(r26)
			K[24] = (r7 * D[3][3])
			r7 = cos(r26)
			r26 = fma(r10, r2, r11)
			r11 = cos(r3)
			r2 = fma(r10, r31, r12)
			r10 = sin(r3)
			K[7] = (r28 * D[3][2])
			r28 = fma(r23, r29, r33)
			K[26] = (r4 * D[3][4])
			K[28] = (0.0 - r20)
			K[9] = (r22 * r7)
			r4 = (r7 * r11)
			r23 = (r18 * r10)
			K[12] = (r22 * r11)
			K[11] = (r22 * r18)
			r33 = (r18 * r11)
			r18 = (r7 * r10)
			K[14] = fma(r20, r4, r23)
			K[29] = (r22 * r10)
			r10 = (0.0 - r18)
			K[16] = fma(r20, r33, r10)
			r10 = (0.0 - r33)
			K[20] = fma(r20, r18, r10)
			K[23] = fma(r20, r23, r4)
			r20 = fma(r26, r29, r6)
			r6 = (r28 * D[4][1])
			r26 = (r28 * D[6][1])
			r4 = fma(r2, r29, r21)
			r29 = (r28 * D[5][1])
			r28 = fma(r20, D[4][2], r6)
			r6 = fma(r20, D[6][2], r26)
			r26 = fma(r20, D[5][2], r29)
			r20 = fma(r4, D[4][3], r28)
			r28 = fma(r4, D[5][3], r26)
			K[21] = (r20 + D[4][4])
			r20 = fma(r4, D[6][3], r6)
			K[22] = (r28 + D[5][4])
			K[19] = (r20 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[24] * r5)
			r5 = (K[7] * r8)
			r8 = (r6 * K[28])
			r9 = (r6 * K[9])
			r10 = (K[26] * r7)
			r7 = fma(r5, K[12], r8)
			r8 = (r6 * K[11])
			r11 = fma(r5, K[14], r9)
			r9 = (0.0 * r6)
			r6 = fma(K[29], r10, r7)
			r7 = fma(r5, K[16], r8)
			r8 = fma(K[20], r10, r11)
			r11 = fma(0.0, r5, r9)
			r5 = (0.0 + r6)
			r6 = fma(r10, K[23], r7)
			r7 = (0.0 + r8)
			r8 = (r5 * K[30])
			r9 = (r5 * K[17])
			r12 = (0.0 + r6)
			r6 = fma(r7, K[8], r8)
			r8 = fma(0.0, r10, r11)
			r11 = (r5 * K[13])
			r5 = fma(r7, K[18], r9)
			r9 = fma(r12, K[27], r6)
			r6 = (r8 + 1.0)
			r8 = fma(r7, K[10], r11)
			r7 = fma(r12, K[25], r5)
			r5 = fma(K[21], r6, r9)
			r9 = fma(r12, K[15], r8)
			r8 = fma(K[22], r6, r7)
			r7 = (r5 * W[0][1])
			r12 = (r5 * W[1][1])
			r11 = fma(K[19], r6, r9)
			r6 = (r5 * W[2][1])
			r9 = fma(r8, W[0][2], r7)
			r7 = fma(r8, W[1][2], r12)
			r12 = (r5 * W[3][1])
			r10 = (r5 * W[9][1])
			r13 = (r5 * W[8][1])
			r14 = fma(r8, W[2][2], r6)
			r6 = fma(r11, W[0][3], r9)
			r9 = fma(r11, W[1][3], r7)
			r7 = fma(r8, W[3][2], r12)
			r12 = fma(r8, W[9][2], r10)
			r10 = fma(r11, W[2][3], r14)
			r14 = (r6 + W[0][4])
			r6 = (r9 + W[1][4])
			r9 = fma(r11, W[3][3], r7)
			r7 = fma(r8, W[8][2], r13)
			r13 = (r10 + W[2][4])
			r10 = (r14 * W[7][1])
			r15 = (r14 * W[6][1])
			r14 = (r9 + W[3][4])
			r9 = fma(r11, W[9][3], r12)
			r12 = (r13 + 0.15000000596046448)
			r13 = fma(r6, W[7][2], r10)
			r10 = fma(r11, W[8][3], r7)
			r7 = fma(r6, W[6][2], r15)
			r6 = (r5 * W[11][1])
			r5 = (r9 + W[9][4])
			r9 = fma(r12, W[7][3], r13)
			r3 = r5
			r5 = fma(r12, W[6][3], r7)
			r7 = fma(r8, W[11][2], r6)
			r8 = (r10 + W[8][4])
			r10 = fma(r14, W[7][4], r9)
			r4 = r8
			r8 = fma(r14, W[6][4], r5)
			r14 = (1.0 / r10)
			r10 = fma(r11, W[11][3], r7)
			r11 = (r10 + W[11][4])
			r2 = r11
			r10 = (r8 * r14)
			r8 = (r10 * r11)
			r1 = r8
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

