-- oink.industries
-- lua source: lua/zarev/vp/za0188/ew0188_bullet__main.lua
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
			r6 = mn(0.0, r4)
			r7 = fma(r2, 0.050000000000000003, r5)
			r5 = (D[8][1] * D[8][1])
			r2 = (D[10][1] * D[10][1])
			r8 = (r6 + (-0.0))
			r6 = clamp(r8, 0.0, 1.0)
			r8 = (D[9][1] * D[9][1])
			r9 = fma(D[8][2], D[8][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[9][2], D[9][2], r8)
			r8 = fma(D[8][3], D[8][3], r9)
			r9 = floor(r7)
			r10 = (r7 * 6.28318548)
			r11 = sqrt(r8)
			r12 = fma(D[9][3], D[9][3], r2)
			r2 = sqrt(r12)
			r13 = cos(r10)
			r10 = (0.0 - r9)
			r9 = (r7 + r10)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r7 = (r11 > 0.0)
			r11 = A.ScaleAttr[1]
			r14 = (r2 > 0.0)
			r2 = fma(r13, 0.5, 0.5)
			r13 = (r9 >= 0.5)
			r15 = (r13 and 1.0 or 0.0)
			r13 = r8
			r16 = r12
			r17 = r10
			r18 = r11
			if r7 then
				r19 = rsq(r8)
				r13 = r19
			end
			r19 = (r5 > 0.0)
			if r14 then
				r5 = rsq(r12)
				r16 = r5
			end
			r5 = fma(r9, (-0.029999999329447746), 1.0)
			r9 = fma(r2, (-0.029999999329447746), 1.0)
			r2 = fma(r15, (-0.029999999329447746), 0.029999999329447746)
			if r19 then
				r15 = rsq(r10)
				r17 = r15
			end
			r15 = (r9 * 1)
			r9 = abs(r5)
			r5 = (r9 + (-0.0))
			r9 = (r6 + r11)
			r6 = (0.0 - r2)
			r2 = (r6 + 1.0)
			r6 = r15
			if r7 then
				r11 = (r13 * D[8][1])
				r18 = r11
			end
			K[34] = r18
			if r14 then
				r18 = (r16 * D[8][2])
				r11 = r18
			else
				r11 = 0.029999999329447746
			end
			K[36] = r11
			if r14 then
				r11 = (r16 * D[9][2])
				r18 = r11
			else
				r18 = 0
			end
			r11 = fma(0, r5, r15)
			r5 = r11
			K[24] = r18
			if r7 then
				r18 = (r13 * D[10][1])
				r6 = r18
			end
			r18 = abs(r2)
			r2 = (r18 + (-0.0))
			K[11] = r6
			if r14 then
				r6 = (r16 * D[10][2])
				r16 = r6
			else
				r16 = 1
			end
			K[27] = r16
			if r19 then
				r16 = (r17 * D[8][3])
				r6 = r16
			else
				r6 = 0
			end
			K[31] = r6
			if r19 then
				r6 = (r17 * D[9][3])
				r16 = r6
			else
				r16 = 1
			end
			K[9] = r16
			if r19 then
				r16 = (r17 * D[10][3])
				r17 = r16
			else
				r17 = 0
			end
			K[15] = r17
			if (not r7) then
				K[11] = 0
			end
			r17 = fma(0, r2, r11)
			if r7 then
				r11 = (r13 * D[9][1])
				r5 = r11
			end
			K[25] = r5
			if (not r7) then
				K[25] = 0
			end
			if (not r7) then
				K[34] = 0
			end
			if (not r14) then
				K[27] = 0
			end
			if (not r14) then
				K[24] = 0
			end
			if (not r14) then
				K[36] = 0
			end
			if (not r19) then
				K[15] = 0
			end
			if (not r19) then
				K[9] = 0
			end
			if (not r19) then
				K[31] = 0
			end
			r19 = (1.0 / r3)
			r3 = (r1 * r19)
			r19 = A.RandomAttr[2]
			r14 = A.RandomAttr[3]
			r7 = (r4 * 2.0)
			r5 = floor(r7)
			r7 = (r19 * 2.0)
			r11 = floor(r7)
			r7 = (r14 * 2.0)
			r13 = (r4 + r19)
			r2 = floor(r7)
			r7 = (r5 < 0.0)
			r16 = (r7 and 1.0 or 0.0)
			r7 = (r5 > 0.0)
			r5 = (r7 and 1.0 or 0.0)
			r7 = (r3 + (-0.0099999997764825821))
			r6 = (r11 < 0.0)
			r18 = (r6 and 1.0 or 0.0)
			r6 = (r3 + (-0.18000000715255737))
			r15 = (0.0 - r16)
			r16 = (r15 + r5)
			r15 = (r3 + (-0.43999999761581421))
			r5 = (r11 > 0.0)
			r11 = (r5 and 1.0 or 0.0)
			r5 = (r3 + (-0.80000001192092896))
			r10 = fma(3.529411751815605, r7, 0.25999999046325684)
			r12 = fma(3.529411751815605, r7, 0.25999999046325684)
			r8 = fma(3.529411751815605, r7, 0.25999999046325684)
			r7 = fma(0.53846150319251662, r6, 0.86000001430511475)
			r20 = fma(0.53846150319251662, r6, 0.86000001430511475)
			r21 = fma((-1.0999999105930276), r5, 0.81999999284744263)
			r22 = fma(0.53846150319251662, r6, 0.86000001430511475)
			r6 = fma((-1.0999999105930276), r5, 0.81999999284744263)
			r23 = (r2 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = fma((-1.0999999105930276), r5, 0.81999999284744263)
			r5 = (r2 > 0.0)
			r2 = (r5 and 1.0 or 0.0)
			r5 = fma((-0.5), r15, 1)
			r25 = fma((-0.5), r15, 1)
			r26 = fma((-0.5), r15, 1)
			r15 = (r3 >= 0.0099999997764825821)
			r27 = (r15 and 1.0 or 0.0)
			r15 = (r19 + r14)
			r28 = (0.0 - r18)
			r18 = (r28 + r11)
			r28 = (r4 + r14)
			r11 = (0.0 - r24)
			r24 = (r11 + r2)
			r2 = fma(r27, (-0.25999999046325684), 0.25999999046325684)
			r11 = fma(r13, 0.5, (-0.5))
			r13 = fma(r15, 0.5, (-0.5))
			r15 = A.InitRotateAttr[1]
			r29 = A.InitRotateAttr[2]
			r30 = A.InitRotateAttr[3]
			r31 = fma(r28, 0.5, (-0.5))
			r28 = (r3 >= 0.18000000715255737)
			r32 = (r28 and 1.0 or 0.0)
			r28 = (r16 * 0)
			r16 = (r31 * 0)
			r31 = fma(r27, (-0.25999999046325684), 0.25999999046325684)
			r33 = (r3 >= 0.43999999761581421)
			r34 = (r33 and 1.0 or 0.0)
			r33 = (0.0 - r27)
			r35 = fma(r32, r33, r27)
			r33 = fma(r27, (-0.25999999046325684), 0.25999999046325684)
			r27 = (r11 * 0)
			r11 = fma(r16, 2.0, 0)
			r16 = (r13 * 0)
			r13 = (0.0 - r34)
			r36 = fma(r32, r13, r32)
			r13 = fma(r10, r35, r31)
			r10 = fma(r12, r35, r2)
			r12 = fma(r8, r35, r33)
			r8 = (r3 >= 0.80000001192092896)
			r33 = (r8 and 1.0 or 0.0)
			r8 = (r18 * 0)
			r18 = fma(r7, r36, r13)
			r7 = (r11 * r28)
			r13 = (r28 * r30)
			r28 = (0.0 - r33)
			r35 = fma(r34, r28, r34)
			r28 = fma(r20, r36, r10)
			r10 = fma(r27, 2.0, 0)
			r27 = fma(r16, 2.0, 0)
			r16 = (r24 * 0)
			r24 = fma(r22, r36, r12)
			r22 = fma(r13, (-2.0), r30)
			r13 = A.ScaleAttr[2]
			r30 = fma(r25, r35, r28)
			r25 = (r3 >= 1)
			r3 = (r25 and 1.0 or 0.0)
			r25 = (r27 * r16)
			r28 = fma(r26, r35, r24)
			r26 = A.ScaleAttr[3]
			r24 = (0.0 - r3)
			r36 = fma(r33, r24, r33)
			r33 = (r10 * r8)
			r24 = (r8 * r15)
			r8 = (r16 * r29)
			r16 = fma(r5, r35, r18)
			r5 = fma(r25, (-2.0), r27)
			r25 = fma(r6, r36, r30)
			r30 = (r14 + (-0.5))
			r14 = fma(r24, (-2.0), r15)
			r15 = fma(r8, (-2.0), r29)
			r29 = (r4 + (-0.5))
			r4 = (r19 + (-0.5))
			r19 = fma(r21, r36, r16)
			r21 = fma(r23, r36, r28)
			r28 = fma(r3, 0.60000002384185791, r25)
			r25 = fma(r7, (-2.0), r11)
			r7 = fma(r33, (-2.0), r10)
			r10 = fma(r30, 6.2831854820251465, r22)
			r22 = fma(r29, 0, r14)
			r29 = fma(r4, 6.2831854820251465, r15)
			r4 = fma(r3, 0.60000002384185791, r19)
			r19 = fma(r3, 0.60000002384185791, r21)
			r21 = (r28 * r13)
			r13 = fma(r25, r1, r10)
			r25 = fma(r7, r1, r22)
			r22 = fma(r5, r1, r29)
			r29 = (r9 * r4)
			r4 = (r19 * r26)
			r26 = (r17 * r21)
			r21 = cos(r13)
			K[21] = (r26 * D[3][3])
			r26 = sin(r25)
			r19 = cos(r25)
			r25 = (r17 * r4)
			r4 = sin(r22)
			r9 = (r17 * r29)
			r17 = cos(r22)
			r22 = sin(r13)
			K[30] = (r25 * D[3][4])
			r25 = A.LocalPosAttr[1]
			r13 = A.LocalPosAttr[2]
			r29 = A.LocalPosAttr[3]
			K[26] = (r9 * D[3][2])
			K[35] = (r21 * r26)
			K[23] = (r19 * r21)
			r9 = (r26 * r4)
			r1 = (r26 * r17)
			r26 = (r19 * r17)
			K[33] = (r21 * r17)
			K[10] = (0.0 - r22)
			r17 = (r19 * r4)
			K[8] = (r21 * r4)
			K[14] = fma(r22, r26, r9)
			r21 = (0.0 - r17)
			K[17] = fma(r22, r1, r21)
			r21 = (0.0 - r1)
			K[22] = fma(r22, r17, r21)
			K[20] = fma(r22, r9, r26)
			r26 = (r25 * D[6][1])
			r22 = (r25 * D[4][1])
			r9 = (r25 * D[5][1])
			r25 = fma(r13, D[6][2], r26)
			r26 = fma(r13, D[4][2], r22)
			r22 = fma(r13, D[5][2], r9)
			r9 = fma(r29, D[4][3], r26)
			r26 = fma(r29, D[5][3], r22)
			K[16] = (r9 + D[4][4])
			r9 = fma(r29, D[6][3], r25)
			r25 = A.LocalDiffAttr[1]
			r29 = A.LocalDiffAttr[2]
			r22 = A.LocalDiffAttr[3]
			K[29] = (r26 + D[5][4])
			K[32] = (r9 + D[6][4])
			K[28] = (0.0 - K[16])
			K[19] = (0.0 - K[29])
			K[13] = (0.0 - K[32])
			r9 = (r25 * D[6][1])
			r26 = (r25 * D[5][1])
			r13 = (r25 * D[4][1])
			r25 = fma(r29, D[6][2], r9)
			r9 = fma(r29, D[5][2], r26)
			r26 = fma(r29, D[4][2], r13)
			r13 = fma(r22, D[6][3], r25)
			r25 = fma(r22, D[5][3], r9)
			r9 = fma(r22, D[4][3], r26)
			K[18] = (0.0 + r13)
			K[12] = (0.0 + r25)
			K[7] = (0.0 + r9)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = K[34]
			r6 = K[36]
			r7 = px
			r8 = py
			r9 = pz
			r10 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0, r7)
			r7 = (K[21] * r10)
			r10 = (K[30] * r9)
			r9 = (K[26] * r8)
			r8 = (r7 * K[10])
			r11 = (r7 * K[23])
			r12 = (r7 * K[35])
			r13 = fma(r9, K[33], r8)
			r8 = (0.0 * r7)
			r7 = fma(r9, K[14], r11)
			r11 = fma(K[8], r10, r13)
			r13 = fma(r9, K[17], r12)
			r12 = fma(0.0, r9, r8)
			r8 = fma(K[22], r10, r7)
			r7 = (0.0 + r11)
			r11 = fma(K[20], r10, r13)
			r13 = (0.0 + r8)
			r8 = (r7 * K[34])
			r9 = (0.0 + r11)
			r11 = fma(0.0, r10, r12)
			r12 = (r7 * K[25])
			r10 = fma(r13, K[36], r8)
			r8 = (r7 * K[11])
			r7 = (r11 + 1.0)
			r11 = fma(r13, K[24], r12)
			r12 = fma(r9, K[31], r10)
			r10 = fma(r13, K[27], r8)
			r8 = fma(r9, K[9], r11)
			r11 = fma(K[16], r7, r12)
			r12 = fma(r9, K[15], r10)
			r10 = fma(K[29], r7, r8)
			r8 = (K[28] + r11)
			r9 = fma(K[32], r7, r12)
			r7 = (K[19] + r10)
			r12 = (r8 * r8)
			r13 = (K[13] + r9)
			r14 = fma(r7, r7, r12)
			r12 = fma(r13, r13, r14)
			r14 = sqrt(r12)
			r15 = (r14 > 0.0)
			r14 = r11
			r16 = r10
			r17 = r9
			if r15 then
				r15 = (K[7] * K[7])
				r18 = rsq(r12)
				r12 = (K[18] + 9.99999997E-07)
				r19 = (0.0 < D[2][4])
				r20 = fma(K[12], K[12], r15)
				r15 = fma(r12, r12, r20)
				r20 = (r8 * r18)
				r8 = sqrt(r15)
				r21 = (r7 * r18)
				r7 = (r13 * r18)
				r13 = r8
				if r19 then
					r5 = K[7]
				end
				r18 = r5
				if r19 then
					r6 = K[12]
				end
				r5 = (r8 > 0.0)
				r8 = r6
				if r19 then
					r13 = r12
				end
				r6 = r13
				if (not r19) then
					r19 = (K[7] * K[7])
					r13 = A.LocalVecAttr[1]
					r22 = A.LocalVecAttr[2]
					r23 = A.LocalVecAttr[3]
					r24 = fma(K[12], K[12], r19)
					r19 = fma(r12, r12, r24)
					r24 = rsq(r19)
					r19 = (r13 * r13)
					r13 = (K[7] * r24)
					r25 = fma(r22, r22, r19)
					r22 = (r12 * r24)
					r19 = fma(r23, r23, r25)
					r25 = (K[12] * r24)
					r24 = sqrt(r19)
					r19 = (r25 * r24)
					r25 = (r13 * r24)
					r13 = (r22 * r24)
					r6 = r13
					r18 = r25
					r8 = r19
				end
				if r5 then
					r5 = (r6 * 3)
					r6 = rsq(r15)
					r15 = (K[7] * r6)
					r19 = (K[12] * r6)
					r25 = (r12 * r6)
					r6 = (r18 * 3)
					r18 = (r15 * r20)
					r15 = fma(r19, r21, r18)
					r18 = fma(r25, r7, r15)
					r15 = (r8 * 3)
					r8 = fma(r18, r6, r11)
					r11 = fma(r18, r15, r10)
					r10 = fma(r18, r5, r9)
					r14 = r8
					r16 = r11
					r17 = r10
				end
			end
			r10 = (r14 * W[0][1])
			r11 = (r14 * W[2][1])
			r8 = (r14 * W[1][1])
			r9 = (r14 * W[11][1])
			r5 = (r14 * W[9][1])
			r18 = fma(r16, W[0][2], r10)
			r10 = fma(r16, W[2][2], r11)
			r11 = fma(r16, W[1][2], r8)
			r8 = (r14 * W[3][1])
			r15 = (r14 * W[8][1])
			r14 = fma(r16, W[11][2], r9)
			r9 = fma(r17, W[0][3], r18)
			r18 = fma(r17, W[2][3], r10)
			r10 = fma(r17, W[1][3], r11)
			r11 = fma(r16, W[3][2], r8)
			r8 = fma(r16, W[8][2], r15)
			r15 = fma(r17, W[11][3], r14)
			r14 = (r9 + W[0][4])
			r9 = (r18 + W[2][4])
			r18 = (r10 + W[1][4])
			r10 = fma(r17, W[3][3], r11)
			r11 = fma(r17, W[8][3], r8)
			r8 = (r15 + W[11][4])
			r15 = (r14 * W[7][1])
			r6 = (r9 + 0.30000001192092896)
			r9 = (r14 * W[6][1])
			r14 = (r10 + W[3][4])
			r10 = (r11 + W[8][4])
			r11 = fma(r18, W[7][2], r15)
			r15 = fma(r18, W[6][2], r9)
			r18 = fma(r6, W[7][3], r11)
			r11 = fma(r6, W[6][3], r15)
			r6 = fma(r16, W[9][2], r5)
			r16 = fma(r14, W[7][4], r18)
			r18 = (1.0 / r16)
			r16 = fma(r14, W[6][4], r11)
			r14 = fma(r17, W[9][3], r6)
			r17 = (r14 + W[9][4])
			r14 = (r16 * r18)
			r18 = (r14 * r8)
			r4 = r10
			r2 = r17
			r1 = r18
			r3 = r8
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

