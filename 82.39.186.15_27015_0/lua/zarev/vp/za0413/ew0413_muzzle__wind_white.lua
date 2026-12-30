-- oink.industries
-- lua source: lua/zarev/vp/za0413/ew0413_muzzle__wind_white.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36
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
			r2 = A.RandomAttr[1]
			r3 = A.RandomAttr[2]
			r4 = (r1 + 0)
			r5 = (D[10][1] * D[10][1])
			r6 = (D[8][1] * D[8][1])
			r7 = fma(D[10][2], D[10][2], r5)
			r5 = (r2 * 2.0)
			r8 = floor(r5)
			r5 = (r2 * 1)
			r9 = (D[9][1] * D[9][1])
			r10 = fma(D[8][2], D[8][2], r6)
			r6 = A.RandomAttr[3]
			r11 = fma(r4, 0.050000000000000003, r5)
			r4 = A.ScaleAttr[1]
			r5 = A.ScaleAttr[2]
			r12 = A.ScaleAttr[3]
			r13 = fma(D[9][2], D[9][2], r9)
			r9 = fma(D[8][3], D[8][3], r10)
			r10 = (r3 * 2.0)
			r14 = mn(0.0, r2)
			r15 = floor(r10)
			r10 = fma(D[9][3], D[9][3], r13)
			r13 = (r14 + (-0.0))
			r14 = clamp(r13, 0.0, 1.0)
			r13 = (r8 < 0.0)
			r16 = (r13 and 1.0 or 0.0)
			r13 = (r6 * 2.0)
			r17 = fma(D[10][3], D[10][3], r7)
			r7 = floor(r11)
			r18 = (r3 + r6)
			r19 = floor(r13)
			r13 = (r5 * 1)
			r5 = (r12 * 1)
			r12 = (r14 + r4)
			r4 = sqrt(r10)
			r14 = (r15 < 0.0)
			r20 = (r14 and 1.0 or 0.0)
			r14 = (r15 > 0.0)
			r15 = (r14 and 1.0 or 0.0)
			r14 = sqrt(r9)
			r21 = (r1 + D[2][4])
			r22 = (r8 > 0.0)
			r8 = (r22 and 1.0 or 0.0)
			r22 = (r2 + r6)
			r23 = (0.0 - r7)
			r7 = (r11 + r23)
			r23 = (0.0 - r20)
			r20 = (r23 + r15)
			r15 = (0.0 - r16)
			r16 = (r15 + r8)
			r15 = (r2 + r3)
			K[20] = (r4 > 0.0)
			r4 = (r19 < 0.0)
			r8 = (r4 and 1.0 or 0.0)
			r4 = (r11 * 6.28318548)
			K[32] = (r14 > 0.0)
			r14 = fma(r15, 0.5, (-0.5))
			r15 = (r19 > 0.0)
			r19 = (r15 and 1.0 or 0.0)
			r15 = fma(r18, 0.5, (-0.5))
			r18 = fma(r22, 0.5, (-0.5))
			r22 = r9
			r11 = r10
			r23 = r17
			r24 = sqrt(r17)
			r25 = (r14 * 0)
			r14 = (0.0 - r8)
			r8 = (r14 + r19)
			r14 = (r15 * 0)
			r15 = (r18 * 0)
			r18 = (r20 * 0)
			r20 = fma(r25, 2.0, 0)
			r25 = cos(r4)
			r4 = fma(r14, 2.0, 0)
			r14 = fma(r15, 2.0, 0)
			r15 = A.InitRotateAttr[1]
			r19 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r27 = (r8 * 0)
			r8 = (r20 * r18)
			r28 = A.ScaleAttr[4]
			r29 = (r7 >= 0.5)
			r30 = (r29 and 1.0 or 0.0)
			r29 = fma(r7, (-0.20000000298023224), 1.0)
			r7 = (r4 * r27)
			r31 = fma(r25, 0.5, 0.5)
			K[11] = (r24 > 0.0)
			r24 = A.LocalVecAttr[1]
			r25 = A.LocalVecAttr[2]
			r32 = A.LocalVecAttr[3]
			r33 = fma(r30, (-0.20000000298023224), 0.20000000298023224)
			r30 = fma(r8, (-2.0), r20)
			r20 = fma(r31, (-0.20000000298023224), 1.0)
			r31 = A.LocalPosAttr[1]
			r8 = A.LocalPosAttr[2]
			r34 = A.LocalPosAttr[3]
			r35 = (r16 * 0)
			r16 = fma(r7, (-2.0), r4)
			r4 = (r21 * r21)
			r7 = (r14 * r35)
			r36 = (r18 * r15)
			r18 = (r27 * r19)
			r27 = (r35 * r26)
			r35 = (r4 * 0)
			r4 = (r20 * 1)
			r20 = fma(r7, (-2.0), r14)
			r7 = fma(r36, (-2.0), r15)
			r15 = fma(r18, (-2.0), r19)
			r19 = fma(r27, (-2.0), r26)
			r27 = (r35 * 0.5)
			r26 = (r27 * (-1))
			r27 = (r35 * 0.5)
			r18 = (r27 * 0)
			r27 = (r35 * 0.5)
			r35 = (r27 * 0)
			r27 = (r3 + (-0.5))
			r3 = (r2 + (-0.5))
			if K[32] then
				r2 = rsq(r9)
				r22 = r2
			end
			r2 = (r6 + (-0.5))
			if K[20] then
				r6 = rsq(r10)
				r11 = r6
			end
			r6 = abs(r29)
			r29 = (r6 + (-0.0))
			if K[11] then
				r6 = rsq(r17)
				r23 = r6
			end
			r6 = (0.0 - r33)
			r33 = (r6 + 1.0)
			r6 = fma(r21, r24, r35)
			r35 = fma(r27, 0, r15)
			r27 = fma(r3, 0, r7)
			r7 = fma(r2, 0, r19)
			r19 = fma(0, r29, r4)
			r29 = abs(r33)
			r33 = (r29 + (-0.0))
			r29 = fma(r21, r25, r26)
			r25 = fma(r16, r1, r35)
			r35 = fma(r30, r1, r27)
			r27 = fma(r20, r1, r7)
			r7 = fma(r21, r32, r18)
			r18 = fma(r6, r28, r31)
			r31 = fma(0, r33, r19)
			r33 = fma(r29, r28, r8)
			r29 = (r12 * 1)
			r12 = cos(r35)
			r8 = fma(r7, r28, r34)
			r34 = cos(r27)
			r28 = sin(r35)
			r35 = (r18 * D[6][1])
			r7 = cos(r25)
			r19 = (r18 * D[4][1])
			r6 = sin(r25)
			r25 = (r18 * D[5][1])
			r18 = (r31 * r13)
			r13 = (r31 * r29)
			r29 = (r31 * r5)
			r5 = fma(r33, D[6][2], r35)
			r35 = fma(r33, D[4][2], r19)
			r19 = fma(r33, D[5][2], r25)
			K[22] = (r13 * D[3][2])
			r13 = sin(r27)
			K[9] = (r34 * r28)
			K[8] = (r29 * D[3][4])
			r29 = (r28 * r7)
			r27 = (r28 * r6)
			K[29] = (r34 * r6)
			K[31] = (r34 * r12)
			K[30] = (r34 * r7)
			K[13] = (r18 * D[3][3])
			r18 = (r6 * r12)
			r6 = (r7 * r12)
			r7 = fma(r8, D[6][3], r5)
			r5 = fma(r8, D[4][3], r35)
			r35 = (0.0 - r18)
			K[17] = fma(r13, r29, r35)
			K[18] = fma(r13, r6, r27)
			r35 = (0.0 - r29)
			K[15] = fma(r13, r18, r35)
			K[33] = fma(r13, r27, r6)
			K[28] = (0.0 - r13)
			r13 = fma(r8, D[5][3], r19)
			r19 = K[29]
			if K[32] then
				r8 = (r22 * D[8][1])
				r19 = r8
			end
			K[25] = r19
			if (not K[32]) then
				K[25] = 0
			end
			r19 = K[25]
			if K[32] then
				K[27] = (r22 * D[9][1])
			end
			if K[32] then
				K[23] = (r22 * D[10][1])
			end
			if K[20] then
				K[21] = (r11 * D[8][2])
			end
			if K[20] then
				K[12] = (r11 * D[9][2])
			end
			if K[20] then
				K[10] = (r11 * D[10][2])
			end
			if K[11] then
				r11 = (r23 * D[8][3])
				r19 = r11
			end
			K[26] = r19
			if (not K[11]) then
				K[26] = 0
			end
			if K[11] then
				K[24] = (r23 * D[9][3])
			end
			if K[11] then
				K[7] = (r23 * D[10][3])
			end
			K[19] = (r5 + D[4][4])
			K[16] = (r13 + D[5][4])
			K[14] = (r7 + D[6][4])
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
			r5 = fma(0.5, (-1.0499999523162842), r6)
			r6 = ny
			r9 = nx
			r10 = (K[22] * r8)
			r8 = (K[13] * r5)
			r5 = (K[8] * r7)
			r7 = (r8 * K[28])
			r11 = (r8 * K[31])
			r12 = (K[9] * r6)
			r6 = fma(r10, K[30], r7)
			r7 = (r8 * K[9])
			r13 = (0.0 * r8)
			r8 = fma(r10, K[18], r11)
			r11 = fma(K[17], r9, r12)
			r12 = fma(K[29], r5, r6)
			r6 = fma(r10, K[17], r7)
			r9 = fma(0.0, r10, r13)
			r13 = fma(K[15], r5, r8)
			r8 = r5
			r10 = r6
			r14 = r11
			r11 = r9
			r15 = r7
			r7 = (0.0 + r12)
			r12 = fma(K[33], r5, r6)
			r6 = fma(0.0, r5, r9)
			if K[32] then
				r8 = K[27]
			end
			r9 = r8
			if (not K[32]) then
				r9 = 0
			end
			if K[32] then
				r10 = K[23]
			end
			r8 = r10
			if (not K[32]) then
				r8 = 0
			end
			r10 = r8
			if K[20] then
				r14 = K[21]
			end
			r5 = r14
			if (not K[20]) then
				r5 = 0
			end
			r14 = (0.0 + r13)
			r13 = (r7 * K[25])
			r16 = r5
			if K[20] then
				r11 = K[12]
			end
			r17 = r11
			if K[20] then
				r15 = K[10]
			end
			r11 = (r7 * r8)
			r8 = (r7 * r9)
			r9 = r15
			if (not K[20]) then
				r9 = 0
			end
			if (not K[20]) then
				r17 = 0
			end
			r15 = fma(r14, r5, r13)
			r5 = (0.0 + r12)
			if K[11] then
				r16 = K[24]
			end
			r12 = r16
			if K[11] then
				r10 = K[7]
			end
			r16 = fma(r14, r9, r11)
			r11 = fma(r14, r17, r8)
			r17 = r10
			if (not K[11]) then
				r17 = 0
			end
			if (not K[11]) then
				r12 = 0
			end
			r10 = (r6 + 1.0)
			r6 = fma(r5, K[26], r15)
			r15 = fma(r5, r17, r16)
			r17 = fma(r5, r12, r11)
			r12 = fma(K[19], r10, r6)
			r6 = fma(K[16], r10, r17)
			r17 = (r12 * W[9][1])
			r11 = fma(K[14], r10, r15)
			r10 = (r12 * W[8][1])
			r15 = fma(r6, W[9][2], r17)
			r17 = (r12 * W[10][1])
			r5 = fma(r6, W[8][2], r10)
			r10 = fma(r11, W[9][3], r15)
			r15 = fma(r6, W[10][2], r17)
			r17 = (r12 * W[11][1])
			r12 = fma(r11, W[8][3], r5)
			r5 = (r10 + W[9][4])
			r10 = fma(r11, W[10][3], r15)
			r15 = fma(r6, W[11][2], r17)
			r17 = (r12 + W[8][4])
			r12 = (r10 + W[10][4])
			r10 = fma(r11, W[11][3], r15)
			r11 = (r10 + W[11][4])
			r4 = r17
			r3 = r5
			r1 = r12
			r2 = r11
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

