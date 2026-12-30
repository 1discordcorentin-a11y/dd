-- oink.industries
-- lua source: lua/zarev/vp/za0430/ew0430_bullet__shock.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30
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
			r3 = A.RandomAttr[3]
			r4 = A.RandomAttr[1]
			r5 = (D[9][1] * D[9][1])
			r6 = (D[8][1] * D[8][1])
			r7 = (D[10][1] * D[10][1])
			r8 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[8][2], D[8][2], r6)
			r6 = fma(D[10][2], D[10][2], r7)
			r7 = A.ScaleAttr[1]
			r9 = A.ScaleAttr[2]
			r10 = A.ScaleAttr[3]
			r11 = fma(D[9][3], D[9][3], r8)
			r8 = (r2 + r3)
			r12 = (r3 + (-0.5))
			r13 = (r4 + r2)
			r14 = (r4 + r3)
			r15 = fma(r8, 0.5, (-0.5))
			r8 = (r2 * 2.0)
			r16 = floor(r8)
			r8 = fma(r13, 0.5, (-0.5))
			r13 = fma(r14, 0.5, (-0.5))
			r14 = (r4 * 2.0)
			r17 = floor(r14)
			r14 = (r9 * 1)
			r9 = (r10 * 1)
			r10 = mn(0.0, r4)
			r18 = (r13 * 0)
			r13 = fma(D[8][3], D[8][3], r5)
			r5 = (r3 * 2.0)
			r3 = floor(r5)
			r5 = (r16 < 0.0)
			r19 = (r5 and 1.0 or 0.0)
			r5 = (r16 > 0.0)
			r16 = (r5 and 1.0 or 0.0)
			K[20] = (r14 * D[3][3])
			r14 = (r10 + (-0.0))
			r10 = clamp(r14, 0.0, 1.0)
			r14 = (r17 < 0.0)
			r5 = (r14 and 1.0 or 0.0)
			r14 = fma(D[10][3], D[10][3], r6)
			r6 = (r17 > 0.0)
			r17 = (r6 and 1.0 or 0.0)
			r6 = (r10 + r7)
			r7 = (0.0 - r19)
			r19 = (r7 + r16)
			r7 = sqrt(r13)
			r16 = (r8 * 0)
			K[9] = (r9 * D[3][4])
			r9 = (0.0 - r5)
			r5 = (r9 + r17)
			r9 = r11
			r17 = A.InitRotateAttr[1]
			r8 = A.InitRotateAttr[2]
			r10 = A.InitRotateAttr[3]
			r20 = (r3 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = (r3 > 0.0)
			r3 = (r20 and 1.0 or 0.0)
			r20 = sqrt(r14)
			r22 = (r15 * 0)
			r15 = sqrt(r11)
			r23 = (r19 * 0)
			r19 = (0.0 - r21)
			r21 = (r19 + r3)
			K[32] = (r7 > 0.0)
			r7 = (r21 * 0)
			r21 = A.ScaleAttr[4]
			r3 = fma(r16, 2.0, 0)
			r16 = fma(r22, 2.0, 0)
			r22 = fma(r18, 2.0, 0)
			r18 = (r5 * 0)
			r5 = (r3 * r23)
			K[23] = (r15 > 0.0)
			r15 = (r23 * r17)
			r23 = A.LocalPosAttr[1]
			r19 = A.LocalPosAttr[2]
			r24 = A.LocalPosAttr[3]
			K[10] = (r20 > 0.0)
			r20 = A.LocalVecAttr[1]
			r25 = A.LocalVecAttr[2]
			r26 = A.LocalVecAttr[3]
			r27 = (r1 + D[2][4])
			r28 = (r18 * r10)
			r29 = (r7 * r8)
			r30 = fma(r15, (-2.0), r17)
			r15 = fma(r5, (-2.0), r3)
			r5 = (r22 * r18)
			r18 = (r27 * r27)
			r3 = fma(r28, (-2.0), r10)
			r28 = fma(r29, (-2.0), r8)
			r8 = (r16 * r7)
			r7 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = (r18 * 0)
			r18 = fma(r5, (-2.0), r22)
			r22 = fma(r12, 6.2831854820251465, r3)
			r12 = fma(r8, (-2.0), r16)
			r8 = fma(r7, 0, r30)
			r7 = fma(r4, 0, r28)
			r4 = (r2 * 0.5)
			r28 = (r4 * (-1))
			r4 = (r2 * 0.5)
			r16 = (r4 * 0)
			r4 = (r2 * 0.5)
			r2 = (r4 * 0)
			r4 = r30
			r30 = r28
			r3 = fma(r15, r1, r8)
			if K[32] then
				r15 = rsq(r13)
				r4 = r15
			end
			r15 = fma(r18, r1, r22)
			r22 = fma(r12, r1, r7)
			r12 = fma(r27, r20, r2)
			r2 = (r6 * 1)
			r6 = fma(r27, r25, r28)
			if K[23] then
				r25 = rsq(r11)
				r30 = r25
			end
			r25 = fma(r27, r26, r16)
			if (not K[23]) then
				r9 = 0
			end
			r26 = sin(r3)
			r16 = cos(r3)
			r3 = fma(r12, r21, r23)
			r12 = sin(r15)
			r23 = cos(r15)
			K[17] = (r2 * D[3][2])
			r2 = cos(r22)
			r15 = fma(r6, r21, r19)
			r6 = sin(r22)
			r22 = fma(r25, r21, r24)
			r25 = (r3 * D[6][1])
			r21 = (r3 * D[5][1])
			r24 = (r3 * D[4][1])
			K[18] = r9
			r9 = r16
			r3 = r6
			if K[23] then
				r19 = (r30 * D[8][2])
				K[18] = r19
			end
			r19 = fma(r15, D[6][2], r25)
			r25 = (r16 * r12)
			r27 = (r26 * r23)
			r11 = (r12 * r26)
			r28 = (r16 * r23)
			K[13] = (r2 * r26)
			K[14] = fma(r15, D[5][2], r21)
			K[15] = (r2 * r23)
			r23 = (0.0 - r25)
			K[16] = fma(r6, r27, r23)
			r23 = fma(r15, D[4][2], r24)
			K[30] = fma(r6, r11, r28)
			K[7] = (r2 * r12)
			r12 = (0.0 - r27)
			K[25] = fma(r6, r25, r12)
			K[22] = fma(r6, r28, r11)
			K[24] = (0.0 - r6)
			K[27] = (r2 * r16)
			if K[10] then
				K[12] = rsq(r14)
			end
			if K[32] then
				K[11] = (r4 * D[8][1])
			end
			if K[32] then
				K[19] = (r4 * D[9][1])
			end
			if K[32] then
				r14 = (r4 * D[10][1])
				r9 = r14
			end
			K[21] = r9
			if (not K[32]) then
				K[21] = 0
			end
			if K[23] then
				K[8] = (r30 * D[9][2])
			end
			r9 = fma(r22, D[4][3], r23)
			if K[23] then
				r23 = (r30 * D[10][2])
				r3 = r23
			end
			K[28] = r3
			if (not K[23]) then
				K[28] = 0
			end
			r3 = fma(r22, D[5][3], K[14])
			K[26] = (r9 + D[4][4])
			r9 = fma(r22, D[6][3], r19)
			K[31] = (r3 + D[5][4])
			K[29] = (r9 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17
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
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0.20000000298023224, r6)
			r6 = (K[20] * r5)
			r5 = (K[9] * r7)
			r7 = (K[17] * r8)
			r8 = r7
			r9 = (r6 * K[13])
			r10 = (0.0 * r6)
			r11 = (r6 * K[16])
			r12 = (r6 * K[30])
			r6 = fma(0.0, r7, r10)
			r13 = fma(r7, K[24], r9)
			r9 = fma(r7, K[15], r11)
			r11 = fma(r7, K[7], r12)
			r7 = r12
			r12 = r10
			r10 = r6
			r14 = K[18]
			r15 = K[14]
			if K[10] then
				r8 = K[12]
			end
			if K[32] then
				r7 = K[11]
			end
			r16 = r7
			if (not K[32]) then
				r16 = 0
			end
			r7 = r16
			if K[32] then
				r12 = K[19]
			end
			r17 = fma(K[22], r5, r9)
			r9 = r12
			if (not K[32]) then
				r9 = 0
			end
			r12 = fma(K[25], r5, r11)
			r11 = fma(0.0, r5, r6)
			r6 = fma(K[27], r5, r13)
			r5 = (0.0 + r17)
			r17 = (0.0 + r12)
			if K[23] then
				r10 = K[8]
			end
			r12 = r10
			if (not K[23]) then
				r12 = 0
			end
			r10 = (0.0 + r6)
			r6 = (r5 * r16)
			r16 = (r5 * r9)
			r9 = (r5 * K[21])
			if K[10] then
				r5 = (r8 * D[8][3])
				r7 = r5
			end
			r5 = r7
			if (not K[10]) then
				r5 = 0
			end
			r7 = fma(r17, K[18], r6)
			r6 = fma(r17, r12, r16)
			if K[10] then
				r12 = (r8 * D[9][3])
				r14 = r12
			end
			r12 = fma(r10, r5, r7)
			r5 = r14
			if (not K[10]) then
				r5 = 0
			end
			r14 = (r11 + 1.0)
			if K[10] then
				r11 = (r8 * D[10][3])
				r15 = r11
			end
			r11 = fma(r17, K[28], r9)
			r9 = r15
			if (not K[10]) then
				r9 = 0
			end
			r15 = fma(r10, r5, r6)
			r5 = fma(K[26], r14, r12)
			r12 = fma(r10, r9, r11)
			r9 = fma(K[31], r14, r15)
			r15 = (r5 * W[0][1])
			r10 = (r5 * W[9][1])
			r11 = (r5 * W[8][1])
			r6 = fma(K[29], r14, r12)
			r14 = (r5 * W[1][1])
			r12 = (r5 * W[2][1])
			r17 = fma(r9, W[0][2], r15)
			r15 = fma(r9, W[9][2], r10)
			r10 = fma(r9, W[1][2], r14)
			r14 = fma(r9, W[2][2], r12)
			r12 = fma(r6, W[0][3], r17)
			r17 = (r5 * W[3][1])
			r8 = fma(r9, W[8][2], r11)
			r11 = fma(r6, W[9][3], r15)
			r15 = fma(r6, W[1][3], r10)
			r10 = fma(r6, W[2][3], r14)
			r14 = (r12 + W[0][4])
			r12 = fma(r9, W[3][2], r17)
			r17 = fma(r6, W[8][3], r8)
			r8 = (r11 + W[9][4])
			r11 = (r15 + W[1][4])
			r15 = (r10 + W[2][4])
			r10 = (r14 * W[7][1])
			r7 = fma(r6, W[3][3], r12)
			r12 = (r14 * W[6][1])
			r14 = (r15 + 0.20000000298023224)
			r15 = fma(r11, W[7][2], r10)
			r10 = (r7 + W[3][4])
			r7 = fma(r11, W[6][2], r12)
			r11 = (r5 * W[11][1])
			r5 = fma(r14, W[7][3], r15)
			r15 = fma(r14, W[6][3], r7)
			r7 = fma(r9, W[11][2], r11)
			r9 = fma(r10, W[7][4], r5)
			r5 = (1.0 / r9)
			r9 = fma(r10, W[6][4], r15)
			r10 = fma(r6, W[11][3], r7)
			r6 = (r10 + W[11][4])
			r10 = (r17 + W[8][4])
			r17 = (r9 * r5)
			r9 = (r17 * r6)
			r3 = r10
			r2 = r8
			r1 = r9
			r4 = r6
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

