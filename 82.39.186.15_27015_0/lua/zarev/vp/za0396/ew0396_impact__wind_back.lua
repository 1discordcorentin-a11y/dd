-- oink.industries
-- lua source: lua/zarev/vp/za0396/ew0396_impact__wind_back.lua
local H = ...
local abs = H.abs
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38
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
			r2 = A.ScaleAttr[1]
			r3 = A.ScaleAttr[2]
			r4 = A.ScaleAttr[3]
			r5 = A.RandomAttr[1]
			r6 = (r1 + 0)
			r7 = (r4 * 1)
			K[12] = (r7 * D[3][4])
			r7 = (r5 * 1)
			r4 = mn(0.0, r5)
			r8 = (r5 * 0)
			r9 = fma(r6, 0.050000000000000003, r7)
			r6 = A.RandomAttr[2]
			r7 = (r1 + 0)
			r10 = (D[10][1] * D[10][1])
			r11 = (D[8][1] * D[8][1])
			r12 = fma(0.050000000000000003, r7, r8)
			r8 = A.RandomAttr[3]
			r7 = fma(D[10][2], D[10][2], r10)
			r10 = fma(D[8][2], D[8][2], r11)
			r11 = (D[9][1] * D[9][1])
			r13 = (r4 + (-0.0))
			r4 = clamp(r13, 0.0, 1.0)
			r13 = floor(r12)
			r14 = fma(D[9][2], D[9][2], r11)
			r11 = (r6 * 2.0)
			r15 = (r4 + r2)
			r4 = floor(r11)
			r11 = (0.0 - r13)
			r13 = (r12 + r11)
			r11 = (r8 * 2.0)
			r2 = floor(r11)
			r11 = (r5 * 2.0)
			r16 = floor(r11)
			r11 = (r3 * 1)
			r3 = fma(D[9][3], D[9][3], r14)
			r14 = (r5 + r8)
			r17 = (r4 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = fma(D[8][3], D[8][3], r10)
			r10 = (r4 > 0.0)
			r4 = (r10 and 1.0 or 0.0)
			r10 = sqrt(r3)
			r19 = sqrt(r17)
			r20 = (r2 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = fma(r14, 0.5, (-0.5))
			r14 = (r2 > 0.0)
			r2 = (r14 and 1.0 or 0.0)
			r14 = (r16 < 0.0)
			r22 = (r14 and 1.0 or 0.0)
			r14 = (0.0 - r18)
			r18 = (r14 + r4)
			r4 = (r16 > 0.0)
			r16 = (r4 and 1.0 or 0.0)
			r4 = fma(D[10][3], D[10][3], r7)
			r7 = floor(r9)
			r14 = (0.0 - r21)
			r21 = (r14 + r2)
			r14 = (r6 + r8)
			r2 = (r20 * 0)
			r20 = (r18 * 0)
			r18 = (0.0 - r22)
			r22 = (r18 + r16)
			r16 = (r5 + r6)
			K[8] = (r19 > 0.0)
			r19 = fma(r14, 0.5, (-0.5))
			K[31] = (r10 > 0.0)
			r10 = r17
			r14 = r4
			r18 = r3
			r23 = fma(r16, 0.5, (-0.5))
			r16 = (r9 * 6.28318548)
			r24 = (0.0 - r7)
			r7 = (r9 + r24)
			r9 = sqrt(r4)
			r24 = (r19 * 0)
			r19 = (r21 * 0)
			r21 = (r23 * 0)
			r23 = (r12 * 6.28318548)
			r12 = fma(r2, 2.0, 0)
			r2 = fma(r24, 2.0, 0)
			r24 = cos(r16)
			r16 = fma(r21, 2.0, 0)
			r21 = A.InitRotateAttr[1]
			r25 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r27 = (r22 * 0)
			r22 = cos(r23)
			K[7] = (r9 > 0.0)
			r9 = (r7 >= 0.5)
			r23 = (r9 and 1.0 or 0.0)
			r9 = (r16 * r20)
			r28 = fma(r7, (-0.20000000298023224), 1.0)
			r7 = (r13 >= 0.5)
			r29 = (r7 and 1.0 or 0.0)
			r7 = fma(r13, 0, 1.0)
			r13 = fma(r24, 0.5, 0.5)
			r24 = A.ScaleAttr[4]
			r30 = fma(r23, (-0.20000000298023224), 0.20000000298023224)
			r23 = (r2 * r19)
			r31 = fma(r9, (-2.0), r16)
			r9 = fma(r22, 0.5, 0.5)
			r22 = fma(r29, 0, 0)
			r29 = A.LocalVecAttr[1]
			r16 = A.LocalVecAttr[2]
			r32 = A.LocalVecAttr[3]
			r33 = fma(r13, (-0.20000000298023224), 1.0)
			r13 = (r12 * r27)
			r34 = fma(r23, (-2.0), r2)
			r2 = A.LocalPosAttr[1]
			r23 = A.LocalPosAttr[2]
			r35 = A.LocalPosAttr[3]
			r36 = fma(r9, 0, 1.0)
			r9 = (r1 + D[2][4])
			r37 = (r20 * r21)
			r20 = (r19 * r25)
			r19 = (r27 * r26)
			r27 = (r9 * r9)
			r38 = fma(r13, (-2.0), r12)
			r12 = fma(r37, (-2.0), r21)
			r37 = (1 * r33)
			r33 = (r36 * 1)
			r36 = (r27 * 0)
			r27 = fma(r19, (-2.0), r26)
			r26 = fma(r20, (-2.0), r25)
			r20 = (r5 + (-0.5))
			r5 = (r8 + (-0.5))
			r8 = (r6 + (-0.5))
			r6 = (r36 * 0.5)
			r25 = (r6 * (-1))
			r6 = (r36 * 0.5)
			r19 = (r6 * 0)
			r6 = (r36 * 0.5)
			r36 = (r6 * 0)
			r6 = fma(r20, 0, r12)
			r20 = fma(r5, 0, r27)
			if K[8] then
				r27 = rsq(r17)
				r10 = r27
			end
			r27 = abs(r28)
			r28 = (r27 + (-0.0))
			r27 = r10
			if K[7] then
				r17 = rsq(r4)
				r14 = r17
			end
			r17 = abs(r7)
			r7 = (r17 + (-0.0))
			if K[31] then
				r17 = rsq(r3)
				r18 = r17
			end
			r17 = (0.0 - r22)
			r22 = (r17 + 1.0)
			r17 = (0.0 - r30)
			r30 = (r17 + 1.0)
			r17 = fma(r8, 0, r26)
			r26 = fma(r31, r1, r6)
			r31 = fma(0, r28, r37)
			r37 = fma(0, r7, r33)
			r33 = abs(r22)
			r22 = (r33 + (-0.0))
			r33 = fma(r38, r1, r20)
			r38 = fma(r9, r29, r36)
			r29 = fma(r9, r16, r25)
			r16 = abs(r30)
			r30 = (r16 + (-0.0))
			r16 = fma(r9, r32, r19)
			r19 = fma(0, r22, r37)
			r37 = fma(r34, r1, r17)
			r17 = fma(r38, r24, r2)
			r2 = fma(0, r30, r31)
			r31 = sin(r33)
			r30 = fma(r29, r24, r23)
			r29 = cos(r33)
			r33 = fma(r16, r24, r35)
			r35 = sin(r26)
			r16 = (r15 * 1)
			r15 = cos(r26)
			r26 = (r19 * r11)
			r19 = (r2 * r16)
			r16 = cos(r37)
			r2 = (r17 * D[6][1])
			K[27] = sin(r37)
			r37 = (r17 * D[4][1])
			K[28] = (r26 * D[3][3])
			r26 = (r17 * D[5][1])
			r17 = (r31 * r15)
			K[23] = (r19 * D[3][2])
			r19 = fma(r30, D[6][2], r2)
			r2 = fma(r30, D[4][2], r37)
			r37 = (r29 * r35)
			r11 = fma(r30, D[5][2], r26)
			r26 = (r29 * r15)
			r30 = (r31 * r35)
			K[32] = (r16 * r29)
			K[29] = (r16 * r15)
			r15 = (0.0 - r17)
			K[11] = fma(K[27], r37, r15)
			K[13] = (r16 * r35)
			K[22] = fma(K[27], r30, r26)
			r35 = fma(r33, D[4][3], r2)
			r2 = fma(r33, D[6][3], r19)
			r19 = fma(r33, D[5][3], r11)
			K[18] = fma(K[27], r26, r30)
			K[19] = (r16 * r31)
			r16 = (0.0 - r37)
			K[14] = fma(K[27], r17, r16)
			r17 = K[27]
			r16 = r18
			if K[8] then
				K[9] = (r10 * D[8][1])
			end
			if K[8] then
				K[16] = (r10 * D[9][1])
			end
			if K[8] then
				K[15] = (r10 * D[10][1])
			end
			if K[7] then
				K[25] = (r14 * D[8][3])
			end
			if K[7] then
				K[20] = (r14 * D[9][3])
			end
			if K[7] then
				r10 = (r14 * D[10][3])
				r27 = r10
			end
			K[24] = r27
			if K[31] then
				K[26] = (r18 * D[8][2])
			end
			if K[31] then
				r27 = (r18 * D[9][2])
				r17 = r27
			end
			K[10] = r17
			if (not K[31]) then
				K[10] = 0
			end
			if K[31] then
				r17 = (r18 * D[10][2])
				r16 = r17
			end
			K[17] = r16
			if (not K[31]) then
				K[17] = 0
			end
			K[21] = (r35 + D[4][4])
			if (not K[7]) then
				K[24] = 0
			end
			K[30] = (r19 + D[5][4])
			K[33] = (r2 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16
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
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = (K[12] * r7)
			r7 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = ny
			r9 = nx
			r10 = (K[28] * r5)
			r5 = (K[23] * r7)
			r7 = (K[11] * r10)
			r11 = (K[13] * r10)
			r12 = (K[22] * r10)
			r13 = (0.0 * r10)
			r10 = (K[22] * r6)
			r14 = fma(K[32], r5, r7)
			r7 = (K[13] * r6)
			r6 = (0.0 - r5)
			r15 = fma(K[27], r6, r11)
			r11 = fma(K[19], r5, r12)
			r12 = fma(0.0, r5, r13)
			r13 = fma(K[18], r8, r14)
			r5 = (0.0 - r9)
			r6 = fma(K[27], r5, r7)
			r5 = fma(K[14], r8, r11)
			r7 = r11
			r11 = r10
			r10 = r14
			r14 = r6
			r6 = r9
			r9 = r15
			if K[8] then
				r7 = K[9]
			end
			r16 = r7
			if (not K[8]) then
				r16 = 0
			end
			r7 = (0.0 + r13)
			if K[8] then
				r11 = K[16]
			end
			r13 = r11
			if K[8] then
				r10 = K[15]
			end
			r11 = r10
			if K[7] then
				r14 = K[25]
			end
			r10 = r14
			if K[7] then
				r6 = K[20]
			end
			r14 = r6
			r6 = fma(K[29], r8, r15)
			r15 = (0.0 + r5)
			if K[31] then
				r9 = K[26]
			end
			r5 = r9
			if (not K[8]) then
				r13 = 0
			end
			if (not K[31]) then
				r5 = 0
			end
			r9 = (r7 * r16)
			if (not K[8]) then
				r11 = 0
			end
			r16 = fma(0.0, r8, r12)
			if (not K[7]) then
				r10 = 0
			end
			r8 = (0.0 + r6)
			r6 = (r7 * r13)
			r13 = fma(r15, r5, r9)
			r5 = (r7 * r11)
			if (not K[7]) then
				r14 = 0
			end
			r7 = (r16 + 1.0)
			r16 = fma(r15, K[10], r6)
			r6 = fma(r8, r10, r13)
			r13 = fma(r15, K[17], r5)
			r15 = fma(r8, r14, r16)
			r16 = fma(K[21], r7, r6)
			r6 = fma(r8, K[24], r13)
			r8 = fma(K[30], r7, r15)
			r15 = (r16 * W[9][1])
			r13 = fma(K[33], r7, r6)
			r6 = (r16 * W[8][1])
			r7 = fma(r8, W[9][2], r15)
			r15 = (r16 * W[10][1])
			r14 = fma(r8, W[8][2], r6)
			r6 = fma(r13, W[9][3], r7)
			r7 = fma(r8, W[10][2], r15)
			r15 = (r16 * W[11][1])
			r16 = fma(r13, W[8][3], r14)
			r14 = (r6 + W[9][4])
			r6 = fma(r13, W[10][3], r7)
			r7 = fma(r8, W[11][2], r15)
			r15 = (r16 + W[8][4])
			r16 = (r6 + W[10][4])
			r6 = fma(r13, W[11][3], r7)
			r13 = (r6 + W[11][4])
			r3 = r15
			r4 = r14
			r1 = r16
			r2 = r13
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

