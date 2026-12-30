-- oink.industries
-- lua source: lua/zarev/vp/za0094/ew0094_bullet__in_glow.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35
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
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = sqrt(r7)
			r8 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r8)
			r9 = fma(D[10][3], D[10][3], r2)
			r2 = A.ScaleAttr[1]
			r10 = (r5 > 0.0)
			r5 = sqrt(r9)
			r11 = (r6 > 0.0)
			r6 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = (r5 > 0.0)
			r5 = r7
			if r11 then
				r7 = rsq(r8)
				r8 = r7
			else
				r8 = 0
			end
			r7 = r8
			if (not r10) then
				r5 = 0
			end
			K[29] = r5
			r8 = (r6 + (-0.0))
			r6 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[31] = r7
			if r12 then
				r8 = rsq(r9)
				r9 = r8
			else
				r9 = 0
			end
			r8 = r9
			if r10 then
				r9 = (r5 * D[8][1])
				K[34] = r9
			else
				K[34] = 0
			end
			if r10 then
				r9 = (r5 * D[9][1])
				K[20] = r9
			else
				K[20] = 0
			end
			if r11 then
				r9 = (r7 * D[8][2])
				r13 = r9
			else
				r13 = 0
			end
			K[10] = r13
			if r11 then
				r13 = (r7 * D[9][2])
				r9 = r13
			else
				r9 = 0
			end
			r13 = (r6 + r2)
			K[22] = r9
			if r10 then
				r10 = (r5 * D[10][1])
				K[29] = r10
			end
			if r11 then
				r10 = (r7 * D[10][2])
				K[31] = r10
			end
			if (not r11) then
				K[22] = 0
			end
			if (not r11) then
				K[10] = 0
			end
			if (not r12) then
				r8 = 0
			end
			K[16] = r8
			if r12 then
				r11 = (r8 * D[8][3])
				K[13] = r11
			else
				K[13] = 0
			end
			if r12 then
				r11 = (r8 * D[9][3])
				K[7] = r11
			else
				K[7] = 0
			end
			if r12 then
				r12 = (r8 * D[10][3])
				K[16] = r12
			end
			r12 = (1.0 / r3)
			r3 = (r1 * r12)
			r12 = A.RandomAttr[2]
			r8 = A.RandomAttr[3]
			r11 = (r4 + r12)
			r10 = (r4 * 2.0)
			r7 = (r12 + r8)
			r5 = floor(r10)
			r10 = (r4 + r8)
			r9 = fma(r11, 0.5, (-0.5))
			r11 = fma(r7, 0.5, (-0.5))
			r7 = fma(r10, 0.5, (-0.5))
			r10 = (r12 * 2.0)
			r6 = (r5 > 0.0)
			r2 = (r6 and 1.0 or 0.0)
			r6 = floor(r10)
			r10 = (r5 < 0.0)
			r5 = (r10 and 1.0 or 0.0)
			r10 = (r3 + (-0.11999999731779099))
			r14 = (0.0 - r5)
			r5 = (r2 + r14)
			r2 = (r8 * 2.0)
			r14 = floor(r2)
			r2 = (r3 + 0)
			r15 = fma(r10, (-2.363636400581389), 0.61000001430511475)
			r16 = fma(r10, (-2.363636400581389), 0.61000001430511475)
			r17 = fma(r10, (-2.363636400581389), 0.61000001430511475)
			r10 = (r3 + (-0.23000000417232513))
			r18 = fma(r2, (-3.2499999534338704), 1)
			r19 = fma(r2, (-3.2499999534338704), 1)
			r20 = fma(r2, (-3.2499999534338704), 1)
			r2 = (r6 > 0.0)
			r21 = (r2 and 1.0 or 0.0)
			r2 = (r3 + (-0.38999998569488525))
			r22 = (r6 < 0.0)
			r6 = (r22 and 1.0 or 0.0)
			r22 = fma((-0.81250006402843444), r10, 0.34999999403953552)
			r23 = fma((-0.81250006402843444), r10, 0.34999999403953552)
			r24 = fma((-0.81250006402843444), r10, 0.34999999403953552)
			r10 = (r14 > 0.0)
			r25 = (r10 and 1.0 or 0.0)
			r10 = (r14 < 0.0)
			r14 = (r10 and 1.0 or 0.0)
			r10 = (0.0 - r6)
			r6 = (r21 + r10)
			r21 = (r3 >= 0)
			r10 = (r21 and 1.0 or 0.0)
			r21 = (r3 >= 0.11999999731779099)
			r26 = (r21 and 1.0 or 0.0)
			r21 = fma((-0.36065572729292711), r2, 0.2199999988079071)
			r27 = fma((-0.36065572729292711), r2, 0.2199999988079071)
			r28 = fma((-0.36065572729292711), r2, 0.2199999988079071)
			r2 = (0.0 - r14)
			r14 = (r25 + r2)
			r25 = fma(r10, (-1), 1)
			r2 = fma(r10, (-1), 1)
			r29 = fma(r10, (-1), 1)
			r30 = (0.0 - r26)
			r31 = fma(r10, r30, r10)
			r10 = (r9 * 0)
			r9 = (r11 * 0)
			r11 = (r7 * 0)
			r7 = (r3 >= 0.23000000417232513)
			r30 = (r7 and 1.0 or 0.0)
			r7 = fma(r10, 2.0, 0)
			r10 = fma(r9, 2.0, 0)
			r9 = fma(r11, 2.0, 0)
			r11 = (0.0 - r30)
			r32 = fma(r26, r11, r26)
			r11 = fma(r19, r31, r25)
			r19 = fma(r18, r31, r2)
			r2 = (r3 >= 0.38999998569488525)
			r18 = (r2 and 1.0 or 0.0)
			r2 = fma(r20, r31, r29)
			r29 = A.InitRotateAttr[1]
			r20 = A.InitRotateAttr[2]
			r31 = A.InitRotateAttr[3]
			r25 = (r6 * 0)
			r6 = (r14 * 0)
			r14 = (r5 * 0)
			r5 = (0.0 - r18)
			r26 = fma(r30, r5, r30)
			r30 = fma(r16, r32, r11)
			r16 = A.ScaleAttr[4]
			r11 = fma(r17, r32, r2)
			r2 = A.ScaleAttr[3]
			r17 = (r7 * r25)
			r5 = fma(r15, r32, r19)
			r32 = A.ScaleAttr[2]
			r15 = (r10 * r6)
			r19 = fma(r24, r26, r11)
			r24 = fma(r17, (-2.0), r7)
			r17 = fma(r23, r26, r30)
			r23 = fma(r22, r26, r5)
			r5 = A.LocalVecAttr[1]
			r26 = A.LocalVecAttr[2]
			r22 = A.LocalVecAttr[3]
			r30 = fma(r15, (-2.0), r10)
			r10 = (r3 >= 1)
			r3 = (r10 and 1.0 or 0.0)
			r10 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r7 = A.LocalPosAttr[3]
			r11 = (r1 + D[2][4])
			r33 = (r9 * r14)
			r34 = (r14 * r31)
			r14 = (r6 * r20)
			r6 = (r25 * r29)
			r25 = (0.0 - r3)
			r35 = fma(r18, r25, r18)
			r25 = (r11 * r11)
			r18 = fma(r33, (-2.0), r9)
			r9 = fma(r34, (-2.0), r31)
			r31 = fma(r14, (-2.0), r20)
			r20 = fma(r6, (-2.0), r29)
			r29 = fma(r35, r27, r17)
			r27 = (r25 * 0)
			r25 = fma(r35, r28, r19)
			r19 = (r12 + (-0.5))
			r12 = fma(r35, r21, r23)
			r21 = (r4 + (-0.5))
			r4 = (r8 + (-0.5))
			r8 = (r27 * 0.5)
			r35 = (r8 * (-1))
			r8 = (r27 * 0.5)
			r23 = (r8 * 0)
			r8 = (r27 * 0.5)
			r27 = (r8 * 0)
			r8 = fma(r19, 0, r31)
			r19 = fma(r11, r5, r27)
			r5 = fma(r3, 0, r12)
			r12 = fma(r3, 0, r29)
			r29 = fma(r21, 0, r20)
			r21 = fma(r4, 0, r9)
			r4 = fma(r11, r26, r35)
			r26 = fma(r11, r22, r23)
			r22 = fma(r19, r16, r10)
			r19 = (r13 * r5)
			r13 = (r12 * r32)
			r12 = fma(r24, r1, r29)
			r29 = fma(r18, r1, r21)
			r18 = fma(r30, r1, r8)
			r8 = fma(r4, r16, r15)
			r4 = fma(r26, r16, r7)
			r7 = (r22 * D[5][1])
			K[21] = (r19 * D[3][2])
			r19 = (r22 * D[6][1])
			r26 = (r22 * D[4][1])
			K[24] = (r13 * D[3][3])
			r13 = fma(r3, 0, r25)
			r25 = fma(r8, D[5][2], r7)
			r7 = cos(r29)
			r3 = fma(r8, D[4][2], r26)
			r26 = sin(r12)
			r22 = cos(r12)
			r12 = sin(r29)
			r29 = (r13 * r2)
			r13 = cos(r18)
			r2 = fma(r8, D[6][2], r19)
			r19 = sin(r18)
			r18 = fma(r4, D[5][3], r25)
			r25 = fma(r4, D[4][3], r3)
			K[11] = (r29 * D[3][4])
			r29 = fma(r4, D[6][3], r2)
			K[15] = (r18 + D[5][4])
			K[14] = (r25 + D[4][4])
			K[18] = (r7 * r13)
			r25 = (r13 * r26)
			r18 = (r22 * r13)
			K[23] = (r7 * r22)
			r13 = (r22 * r19)
			r22 = (r26 * r19)
			K[28] = (0.0 - r12)
			K[26] = (r7 * r19)
			K[25] = (r7 * r26)
			r26 = (0.0 - W[17][1])
			r7 = (K[14] + r26)
			r26 = (0.0 - r13)
			K[33] = fma(r12, r25, r26)
			K[8] = fma(r12, r18, r22)
			r26 = (0.0 - r25)
			K[32] = fma(r12, r13, r26)
			r26 = (r7 * r7)
			K[27] = (r29 + D[6][4])
			K[9] = fma(r12, r22, r18)
			r18 = (0.0 - W[17][2])
			r22 = (K[15] + r18)
			r18 = fma(r22, r22, r26)
			r22 = (0.0 - W[17][3])
			r26 = (K[27] + r22)
			r22 = fma(r26, r26, r18)
			r18 = sqrt(r22)
			r22 = mn(r18, 4)
			K[12] = (r22 * 0.25)
			K[30] = (0.0 - K[14])
			K[19] = (0.0 - K[15])
			K[17] = (0.0 - K[27])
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
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[21] * r6)
			r6 = (K[24] * r8)
			r8 = (K[11] * r7)
			r7 = (r6 * K[28])
			r9 = (r6 * K[23])
			r10 = fma(r5, K[18], r7)
			r7 = (r6 * K[25])
			r11 = fma(r5, K[8], r9)
			r9 = fma(K[26], r8, r10)
			r10 = (0.0 * r6)
			r6 = fma(r5, K[33], r7)
			r7 = fma(K[32], r8, r11)
			r11 = (0.0 + r9)
			r9 = fma(0.0, r5, r10)
			r5 = fma(K[9], r8, r6)
			r6 = (0.0 + r7)
			r7 = (r11 * K[34])
			r10 = (r11 * K[20])
			r12 = fma(0.0, r8, r9)
			r8 = (0.0 + r5)
			r5 = fma(r6, K[10], r7)
			r7 = (r11 * K[29])
			r11 = fma(r6, K[22], r10)
			r10 = (r12 + 1.0)
			r12 = fma(r8, K[13], r5)
			r5 = fma(r6, K[31], r7)
			r7 = fma(r8, K[7], r11)
			r11 = fma(K[14], r10, r12)
			r12 = fma(r8, K[16], r5)
			r8 = fma(K[15], r10, r7)
			r7 = (K[30] + r11)
			r11 = fma(K[27], r10, r12)
			r10 = (K[19] + r8)
			r8 = fma(K[12], r7, K[14])
			r7 = (K[17] + r11)
			r11 = fma(K[12], r10, K[15])
			r10 = (r8 * W[0][1])
			r12 = fma(K[12], r7, K[27])
			r7 = (r8 * W[1][1])
			r5 = (r8 * W[2][1])
			r6 = fma(r11, W[0][2], r10)
			r10 = fma(r11, W[1][2], r7)
			r7 = fma(r11, W[2][2], r5)
			r5 = fma(r12, W[0][3], r6)
			r6 = (r8 * W[3][1])
			r9 = fma(r12, W[1][3], r10)
			r10 = fma(r12, W[2][3], r7)
			r7 = (r5 + W[0][4])
			r5 = fma(r11, W[3][2], r6)
			r6 = (r9 + W[1][4])
			r9 = (r10 + W[2][4])
			r10 = (r7 * W[7][1])
			r13 = (r7 * W[6][1])
			r7 = fma(r12, W[3][3], r5)
			r5 = (r8 * W[11][1])
			r14 = (r9 + 0.25)
			r9 = fma(r6, W[7][2], r10)
			r10 = fma(r6, W[6][2], r13)
			r13 = (r7 + W[3][4])
			r7 = (r8 * W[9][1])
			r6 = (r8 * W[8][1])
			r8 = fma(r14, W[7][3], r9)
			r9 = fma(r14, W[6][3], r10)
			r14 = fma(r11, W[11][2], r5)
			r5 = fma(r11, W[9][2], r7)
			r7 = fma(r13, W[7][4], r8)
			r8 = fma(r13, W[6][4], r9)
			r9 = (1.0 / r7)
			r7 = fma(r11, W[8][2], r6)
			r6 = fma(r12, W[11][3], r14)
			r14 = fma(r12, W[9][3], r5)
			r5 = fma(r12, W[8][3], r7)
			r12 = (r8 * r9)
			r9 = (r6 + W[11][4])
			r6 = (r14 + W[9][4])
			r14 = (r5 + W[8][4])
			r5 = (r12 * r9)
			r2 = r14
			r3 = r6
			r1 = r5
			r4 = r9
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

