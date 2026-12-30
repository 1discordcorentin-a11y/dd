-- oink.industries
-- lua source: lua/zarev/vp/za0413/ew0413_wind_impact__wind.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37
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
			K[28] = (r7 * D[3][4])
			r7 = (r5 * 0)
			r4 = (r5 * 0)
			r8 = fma(r6, 0.050000000000000003, r7)
			r6 = A.RandomAttr[2]
			r7 = (r1 + 0)
			r9 = mn(0.0, r5)
			r10 = (D[8][1] * D[8][1])
			r11 = (D[10][1] * D[10][1])
			r12 = fma(0.050000000000000003, r7, r4)
			r7 = A.RandomAttr[3]
			r4 = floor(r12)
			r13 = fma(D[8][2], D[8][2], r10)
			r10 = fma(D[10][2], D[10][2], r11)
			r11 = (D[9][1] * D[9][1])
			r14 = fma(D[8][3], D[8][3], r13)
			r13 = fma(D[9][2], D[9][2], r11)
			r11 = (r6 * 2.0)
			r15 = floor(r11)
			r11 = (r9 + (-0.0))
			r9 = clamp(r11, 0.0, 1.0)
			r11 = (0.0 - r4)
			r4 = (r12 + r11)
			r11 = (r7 * 2.0)
			r16 = floor(r11)
			r11 = (r5 * 2.0)
			r17 = (r3 * 1)
			r3 = floor(r11)
			r11 = (r9 + r2)
			r9 = sqrt(r14)
			r2 = (r15 < 0.0)
			r18 = (r2 and 1.0 or 0.0)
			r2 = fma(D[9][3], D[9][3], r13)
			r13 = (r15 > 0.0)
			r15 = (r13 and 1.0 or 0.0)
			r13 = sqrt(r2)
			r19 = (r5 + r7)
			r20 = (r16 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = (r16 > 0.0)
			r16 = (r20 and 1.0 or 0.0)
			r20 = (0.0 - r18)
			r18 = (r20 + r15)
			r15 = (r3 < 0.0)
			r20 = (r15 and 1.0 or 0.0)
			r15 = fma(D[10][3], D[10][3], r10)
			r10 = floor(r8)
			r22 = (r3 > 0.0)
			r3 = (r22 and 1.0 or 0.0)
			r22 = fma(r19, 0.5, (-0.5))
			r19 = (0.0 - r21)
			r21 = (r19 + r16)
			K[27] = (r9 > 0.0)
			r9 = (0.0 - r20)
			r20 = (r9 + r3)
			r9 = (r5 + r6)
			r3 = (r6 + r7)
			K[24] = (r13 > 0.0)
			r13 = r14
			r16 = r15
			r19 = r2
			r23 = fma(r9, 0.5, (-0.5))
			r9 = fma(r3, 0.5, (-0.5))
			r3 = (r8 * 6.28318548)
			r24 = (0.0 - r10)
			r10 = (r8 + r24)
			r24 = sqrt(r15)
			r8 = (r22 * 0)
			r22 = (r23 * 0)
			r23 = (r12 * 6.28318548)
			r12 = (r9 * 0)
			r9 = fma(r22, 2.0, 0)
			r22 = A.InitRotateAttr[1]
			r25 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r27 = fma(r12, 2.0, 0)
			r12 = cos(r3)
			r3 = (r10 >= 0.5)
			r28 = (r3 and 1.0 or 0.0)
			r3 = cos(r23)
			r23 = fma(r8, 2.0, 0)
			r8 = (r20 * 0)
			r20 = (r18 * 0)
			r18 = (r21 * 0)
			K[30] = (r24 > 0.0)
			r24 = (r9 * r20)
			r21 = (r4 >= 0.5)
			r29 = (r21 and 1.0 or 0.0)
			r21 = (r23 * r8)
			r30 = fma(r12, 0.5, 0.5)
			r12 = A.ScaleAttr[4]
			r31 = fma(r3, 0.5, 0.5)
			r3 = fma(r28, (-0.10000000149011612), 0.10000000149011612)
			r28 = (r27 * r18)
			r32 = fma(r10, (-0.10000000149011612), 1.0)
			r10 = fma(r4, 0, 1.0)
			r4 = fma(r30, (-0.10000000149011612), 1.0)
			r30 = fma(r31, 0, 1.0)
			r31 = fma(r29, 0, 0)
			r29 = A.LocalVecAttr[1]
			r33 = A.LocalVecAttr[2]
			r34 = A.LocalVecAttr[3]
			r35 = fma(r24, (-2.0), r9)
			r9 = fma(r28, (-2.0), r27)
			r27 = A.LocalPosAttr[1]
			r28 = A.LocalPosAttr[2]
			r24 = A.LocalPosAttr[3]
			r36 = (r1 + D[2][4])
			r37 = (r20 * r22)
			r20 = (r18 * r25)
			r18 = (r8 * r26)
			r8 = fma(r21, (-2.0), r23)
			r21 = (r36 * r36)
			r23 = fma(r37, (-2.0), r22)
			r22 = fma(r20, (-2.0), r25)
			r25 = fma(r18, (-2.0), r26)
			r26 = (1 * r4)
			r4 = (r21 * 0)
			r21 = (r30 * 1)
			r30 = (r5 + (-0.5))
			r5 = (r7 + (-0.5))
			r7 = (r6 + (-0.5))
			r6 = (r4 * 0.5)
			r18 = (r6 * (-1))
			r6 = (r4 * 0.5)
			r20 = (r6 * 0)
			r6 = (r4 * 0.5)
			r4 = (r6 * 0)
			r6 = fma(r30, 0, r23)
			r30 = fma(r5, 6.2831854820251465, r25)
			if K[27] then
				r5 = rsq(r14)
				r13 = r5
			end
			r5 = abs(r32)
			r32 = (r5 + (-0.0))
			r5 = r13
			if K[30] then
				r14 = rsq(r15)
				r16 = r14
			end
			r14 = abs(r10)
			r10 = (r14 + (-0.0))
			if K[24] then
				r14 = rsq(r2)
				r19 = r14
			end
			r14 = (0.0 - r31)
			r31 = (r14 + 1.0)
			r14 = (0.0 - r3)
			r3 = (r14 + 1.0)
			r14 = fma(r7, 0, r22)
			r22 = fma(r35, r1, r6)
			r6 = fma(0, r32, r26)
			r32 = fma(0, r10, r21)
			r21 = abs(r31)
			r31 = (r21 + (-0.0))
			r21 = fma(r8, r1, r30)
			r30 = fma(r36, r29, r4)
			r29 = fma(r36, r33, r18)
			r33 = abs(r3)
			r3 = (r33 + (-0.0))
			r33 = fma(r36, r34, r20)
			r20 = fma(0, r31, r32)
			r32 = fma(r9, r1, r14)
			r14 = fma(r30, r12, r27)
			r27 = fma(0, r3, r6)
			r6 = sin(r21)
			r3 = fma(r29, r12, r28)
			r28 = cos(r21)
			r21 = fma(r33, r12, r24)
			r33 = sin(r22)
			r12 = (r11 * 1)
			r11 = cos(r22)
			r22 = (r20 * r17)
			r20 = (r27 * r12)
			r12 = cos(r32)
			r27 = (r14 * D[6][1])
			K[31] = sin(r32)
			r32 = (r14 * D[4][1])
			K[26] = (r22 * D[3][3])
			r22 = (r14 * D[5][1])
			r14 = (r6 * r11)
			K[23] = (r20 * D[3][2])
			r20 = fma(r3, D[6][2], r27)
			r27 = fma(r3, D[4][2], r32)
			r32 = (r28 * r33)
			r17 = fma(r3, D[5][2], r22)
			r22 = (r28 * r11)
			r3 = (r6 * r33)
			K[32] = (r12 * r28)
			K[29] = (r12 * r11)
			r11 = (0.0 - r14)
			K[10] = fma(K[31], r32, r11)
			K[12] = (r12 * r33)
			K[11] = fma(K[31], r3, r22)
			r33 = fma(r21, D[4][3], r27)
			r27 = fma(r21, D[6][3], r20)
			r20 = fma(r21, D[5][3], r17)
			K[18] = fma(K[31], r22, r3)
			K[19] = (r12 * r6)
			r12 = (0.0 - r32)
			K[13] = fma(K[31], r14, r12)
			r14 = K[31]
			r12 = r19
			if K[27] then
				K[8] = (r13 * D[8][1])
			end
			if K[27] then
				K[15] = (r13 * D[9][1])
			end
			if K[27] then
				K[14] = (r13 * D[10][1])
			end
			if K[30] then
				K[25] = (r16 * D[8][3])
			end
			if K[30] then
				K[20] = (r16 * D[9][3])
			end
			if K[30] then
				r13 = (r16 * D[10][3])
				r5 = r13
			end
			K[7] = r5
			if K[24] then
				K[22] = (r19 * D[8][2])
			end
			if K[24] then
				r5 = (r19 * D[9][2])
				r14 = r5
			end
			K[9] = r14
			if (not K[24]) then
				K[9] = 0
			end
			if K[24] then
				r14 = (r19 * D[10][2])
				r12 = r14
			end
			K[17] = r12
			if (not K[24]) then
				K[17] = 0
			end
			K[21] = (r33 + D[4][4])
			if (not K[30]) then
				K[7] = 0
			end
			K[16] = (r20 + D[5][4])
			K[33] = (r27 + D[6][4])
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
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = (K[28] * r7)
			r7 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = ny
			r9 = nx
			r10 = (K[26] * r5)
			r5 = (K[23] * r7)
			r7 = (K[10] * r10)
			r11 = (K[12] * r10)
			r12 = (K[11] * r10)
			r13 = (0.0 * r10)
			r10 = (K[11] * r6)
			r14 = fma(K[32], r5, r7)
			r7 = (K[12] * r6)
			r6 = (0.0 - r5)
			r15 = fma(K[31], r6, r11)
			r11 = fma(K[19], r5, r12)
			r12 = fma(0.0, r5, r13)
			r13 = fma(K[18], r8, r14)
			r5 = (0.0 - r9)
			r6 = fma(K[31], r5, r7)
			r5 = fma(K[13], r8, r11)
			r7 = r11
			r11 = r10
			r10 = r14
			r14 = r6
			r6 = r9
			r9 = r15
			if K[27] then
				r7 = K[8]
			end
			r16 = r7
			if (not K[27]) then
				r16 = 0
			end
			r7 = (0.0 + r13)
			if K[27] then
				r11 = K[15]
			end
			r13 = r11
			if K[27] then
				r10 = K[14]
			end
			r11 = r10
			if K[30] then
				r14 = K[25]
			end
			r10 = r14
			if K[30] then
				r6 = K[20]
			end
			r14 = r6
			r6 = fma(K[29], r8, r15)
			r15 = (0.0 + r5)
			if K[24] then
				r9 = K[22]
			end
			r5 = r9
			if (not K[27]) then
				r13 = 0
			end
			if (not K[24]) then
				r5 = 0
			end
			r9 = (r7 * r16)
			if (not K[27]) then
				r11 = 0
			end
			r16 = fma(0.0, r8, r12)
			if (not K[30]) then
				r10 = 0
			end
			r12 = (0.0 + r6)
			r6 = (r7 * r13)
			r13 = fma(r15, r5, r9)
			r5 = (r7 * r11)
			if (not K[30]) then
				r14 = 0
			end
			r7 = (r16 + 1.0)
			r16 = fma(r15, K[9], r6)
			r6 = fma(r12, r10, r13)
			r13 = fma(r15, K[17], r5)
			r5 = fma(r12, r14, r16)
			r14 = fma(K[21], r7, r6)
			r6 = fma(r12, K[7], r13)
			r12 = fma(K[16], r7, r5)
			r5 = (r14 * W[9][1])
			r13 = fma(K[33], r7, r6)
			r7 = (r14 * W[8][1])
			r6 = fma(r12, W[9][2], r5)
			r5 = (r14 * W[10][1])
			r16 = fma(r12, W[8][2], r7)
			r7 = fma(r13, W[9][3], r6)
			r6 = fma(r12, W[10][2], r5)
			r5 = (r14 * W[11][1])
			r14 = fma(r13, W[8][3], r16)
			r16 = (r7 + W[9][4])
			r7 = fma(r13, W[10][3], r6)
			r6 = fma(r12, W[11][2], r5)
			r5 = (r14 + W[8][4])
			r14 = (r7 + W[10][4])
			r7 = fma(r13, W[11][3], r6)
			r6 = (r7 + W[11][4])
			r4 = r5
			r3 = r16
			r1 = r14
			r2 = r6
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

