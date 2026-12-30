-- oink.industries
-- lua source: lua/zarev/vp/za0247/ew0247_charge__shita.lua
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
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40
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
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r7 = (r4 + r5)
			r8 = (r5 + r2)
			r9 = (r4 + r2)
			r10 = fma(r7, 0.5, (-0.5))
			r7 = fma(r8, 0.5, (-0.5))
			r8 = fma(r9, 0.5, (-0.5))
			r9 = (r4 * 2.0)
			r11 = floor(r9)
			r9 = (r11 < 0.0)
			r12 = (r9 and 1.0 or 0.0)
			r9 = (r3 + (-0.47999998927116394))
			r13 = (r11 > 0.0)
			r11 = (r13 and 1.0 or 0.0)
			r13 = (0.0 - r12)
			r12 = (r13 + r11)
			r13 = (r5 * 2.0)
			r11 = (r3 + 0)
			r14 = floor(r13)
			r13 = (r2 * 2.0)
			r15 = floor(r13)
			r13 = fma(0.79999988079070339, r9, 0.86000001430511475)
			r16 = fma(0.79999988079070339, r9, 0.86000001430511475)
			r17 = fma(0.79999988079070339, r9, 0.86000001430511475)
			r9 = (r7 * 0)
			r7 = fma(r11, 0.94117643965156883, 0)
			r18 = fma(r11, 0.94117643965156883, 0)
			r19 = fma(r11, 0.94117643965156883, 0)
			r11 = (r3 + (-0.69999998807907104))
			r20 = (r15 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = (r10 * 0)
			r10 = (r15 > 0.0)
			r15 = (r10 and 1.0 or 0.0)
			r10 = (r8 * 0)
			r8 = (r14 < 0.0)
			r22 = (r8 and 1.0 or 0.0)
			r8 = (r14 > 0.0)
			r14 = (r8 and 1.0 or 0.0)
			r8 = fma(r9, 2.0, 0)
			r9 = (r3 >= 0)
			r23 = (r9 and 1.0 or 0.0)
			r9 = (0.0 - r21)
			r21 = (r9 + r15)
			r9 = (0.0 - r22)
			r22 = (r9 + r14)
			r9 = (r3 >= 0.17000000178813934)
			r14 = (r9 and 1.0 or 0.0)
			r9 = fma(r11, 0.09999990065892933, 0.97000002861022949)
			r15 = fma(r11, 0.09999990065892933, 0.97000002861022949)
			r24 = fma(r11, 0.09999990065892933, 0.97000002861022949)
			r11 = fma(r20, 2.0, 0)
			r20 = fma(r10, 2.0, 0)
			r10 = fma(r23, 0, 0)
			r25 = fma(r23, 0, 0)
			r26 = fma(r23, 0, 0)
			r27 = (0.0 - r14)
			r28 = fma(r23, r27, r23)
			r23 = (r3 + (-0.17000000178813934))
			r27 = (r22 * 0)
			r22 = fma(r7, r28, r10)
			r7 = (r3 >= 0.33000001311302185)
			r10 = (r7 and 1.0 or 0.0)
			r7 = fma(1.6249998253770295, r23, 0.15999999642372131)
			r29 = fma(r18, r28, r25)
			r25 = fma(r19, r28, r26)
			r26 = A.InitRotateAttr[1]
			r19 = A.InitRotateAttr[2]
			r28 = A.InitRotateAttr[3]
			r18 = (r3 + (-0.33000001311302185))
			r30 = fma(1.6249998253770295, r23, 0.15999999642372131)
			r31 = (0.0 - r10)
			r32 = fma(r14, r31, r14)
			r31 = fma(1.6249998253770295, r23, 0.15999999642372131)
			r23 = (r3 >= 0.40999999642372131)
			r14 = (r23 and 1.0 or 0.0)
			r23 = (r12 * 0)
			r12 = fma(3.6250006519259381, r18, 0.41999998688697815)
			r33 = fma(r7, r32, r22)
			r22 = fma(r30, r32, r29)
			r30 = (0.0 - r14)
			r29 = fma(r10, r30, r10)
			r30 = fma(3.6250006519259381, r18, 0.41999998688697815)
			r10 = (r21 * 0)
			r21 = fma(r31, r32, r25)
			r32 = (r20 * r23)
			r25 = fma(3.6250006519259381, r18, 0.41999998688697815)
			r18 = fma(r12, r29, r22)
			r22 = fma(r30, r29, r33)
			r33 = (r8 * r10)
			r30 = (r11 * r27)
			r12 = A.ScaleAttr[4]
			r31 = fma(r32, (-2.0), r20)
			r32 = fma(r25, r29, r21)
			r25 = fma(r33, (-2.0), r8)
			r8 = fma(r30, (-2.0), r11)
			r30 = (r3 + (-0.40999999642372131))
			r11 = (r3 + (-0.57999998331069946))
			r33 = (r10 * r19)
			r10 = (r27 * r26)
			r27 = fma(2.1428578727100107, r30, 0.70999997854232788)
			r29 = fma(2.1428578727100107, r30, 0.70999997854232788)
			r21 = fma(2.1428578727100107, r30, 0.70999997854232788)
			r30 = fma(0.2500002483526767, r11, 0.93999999761581421)
			r20 = fma(0.2500002483526767, r11, 0.93999999761581421)
			r7 = fma(0.2500002483526767, r11, 0.93999999761581421)
			r11 = (r3 >= 0.47999998927116394)
			r34 = (r11 and 1.0 or 0.0)
			r11 = fma(r10, (-2.0), r26)
			r26 = fma(r33, (-2.0), r19)
			r19 = (r23 * r28)
			r23 = A.LocalVecAttr[1]
			r33 = A.LocalVecAttr[2]
			r10 = A.LocalVecAttr[3]
			r35 = (r1 + D[2][4])
			r36 = A.LocalPosAttr[1]
			r37 = A.LocalPosAttr[2]
			r38 = A.LocalPosAttr[3]
			r39 = (0.0 - r34)
			r40 = fma(r14, r39, r14)
			r39 = (r35 * r35)
			r14 = fma(r19, (-2.0), r28)
			r28 = fma(r27, r40, r22)
			r27 = fma(r29, r40, r18)
			r29 = fma(r21, r40, r32)
			r21 = (r39 * 0)
			r39 = (r3 >= 0.57999998331069946)
			r32 = (r39 and 1.0 or 0.0)
			r39 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = (r5 + (-0.5))
			r5 = (r21 * 0.5)
			r40 = (r5 * 0)
			r5 = (r21 * 0.5)
			r18 = (r5 * (-1))
			r5 = (r21 * 0.5)
			r21 = (r5 * 0)
			r5 = fma(r35, r23, r40)
			r40 = fma(r35, r33, r18)
			r33 = fma(r4, 0, r14)
			r4 = fma(r39, 0, r11)
			r11 = fma(r35, r10, r21)
			r35 = (r3 >= 0.69999998807907104)
			r21 = (r35 and 1.0 or 0.0)
			r35 = fma(r5, r12, r36)
			r36 = fma(r40, r12, r37)
			r37 = (0.0 - r32)
			r40 = fma(r34, r37, r34)
			r34 = fma(r8, r1, r4)
			r8 = fma(r11, r12, r38)
			r38 = (r3 >= 1)
			r3 = (r38 and 1.0 or 0.0)
			r38 = (r35 * D[4][1])
			r11 = (r35 * D[5][1])
			r12 = (0.0 - r21)
			r4 = fma(r32, r12, r32)
			r32 = A.ScaleAttr[2]
			r12 = (r35 * D[6][1])
			r35 = fma(r13, r40, r28)
			r13 = fma(r16, r40, r27)
			r16 = fma(r36, D[4][2], r38)
			r38 = (0.0 - r3)
			r27 = fma(r21, r38, r21)
			r38 = fma(r36, D[5][2], r11)
			r11 = fma(r17, r40, r29)
			r17 = fma(r36, D[6][2], r12)
			r36 = fma(r8, D[4][3], r16)
			r16 = fma(r30, r4, r35)
			r30 = fma(r8, D[5][3], r38)
			r38 = fma(r20, r4, r13)
			r20 = fma(r7, r4, r11)
			r7 = fma(r8, D[6][3], r17)
			K[18] = (r36 + D[4][4])
			K[16] = (r30 + D[5][4])
			r30 = fma(r2, 0, r26)
			r26 = (0.0 - K[18])
			r2 = (r26 + W[17][1])
			K[28] = (r7 + D[6][4])
			r7 = (0.0 - K[16])
			r26 = (r7 + W[17][2])
			r7 = fma(r31, r1, r33)
			r33 = fma(r9, r27, r16)
			r9 = fma(r25, r1, r30)
			r25 = A.ScaleAttr[3]
			r30 = (r2 * r2)
			r1 = fma(r15, r27, r38)
			r15 = fma(r24, r27, r20)
			r24 = (0.0 - K[28])
			r20 = (r24 + W[17][3])
			r24 = fma(r26, r26, r30)
			r30 = cos(r7)
			r27 = cos(r34)
			r38 = sin(r34)
			r34 = fma(r3, 1, r33)
			r33 = fma(r20, r20, r24)
			r24 = sin(r9)
			r16 = fma(r3, 1, r1)
			r1 = cos(r9)
			r9 = fma(r3, 1, r15)
			r3 = rsq(r33)
			r33 = sin(r7)
			r7 = (r6 * r34)
			r34 = (r16 * r32)
			K[7] = (r30 * r27)
			r16 = (r9 * r25)
			r9 = (r27 * r24)
			r25 = (r27 * r1)
			K[8] = (r20 * r3)
			r20 = (r38 * r1)
			K[24] = (r30 * r1)
			K[9] = (r30 * r38)
			r1 = (r38 * r24)
			K[10] = (r30 * r24)
			K[11] = (r2 * r3)
			K[19] = (r26 * r3)
			r3 = (0.0 - W[1][2])
			r26 = (K[8] * r3)
			K[15] = fma(r33, r25, r1)
			K[12] = fma(r33, r1, r25)
			K[13] = (r7 * D[3][2])
			K[14] = (r34 * D[3][3])
			r34 = (0.0 - W[1][3])
			r7 = (K[11] * r34)
			r34 = (0.0 - W[1][3])
			r25 = (0.0 - r26)
			r26 = fma(K[19], r34, r25)
			r25 = (0.0 - W[1][1])
			r34 = (K[19] * r25)
			r25 = (0.0 - W[1][1])
			r1 = (0.0 - r7)
			r7 = fma(K[8], r25, r1)
			r1 = (r26 * r26)
			r25 = (0.0 - W[1][2])
			r3 = (0.0 - r34)
			r34 = fma(K[11], r25, r3)
			r25 = (0.0 - r9)
			K[22] = fma(r33, r20, r25)
			r25 = fma(r7, r7, r1)
			K[23] = (r16 * D[3][4])
			r16 = fma(r34, r34, r25)
			K[25] = (0.0 - r33)
			r25 = rsq(r16)
			r16 = (0.0 - r20)
			K[29] = fma(r33, r9, r16)
			K[27] = (r7 * r25)
			K[30] = (r26 * r25)
			K[26] = (r34 * r25)
			r25 = (K[8] * K[27])
			r34 = (K[11] * K[26])
			r26 = (0.0 - r25)
			K[21] = fma(K[19], K[26], r26)
			r26 = (K[19] * K[30])
			r25 = (0.0 - r34)
			K[20] = fma(K[8], K[30], r25)
			r25 = (0.0 - r26)
			K[17] = fma(K[11], K[27], r25)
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
			r5 = fma(0.5, 0, r6)
			r6 = (K[13] * r8)
			r8 = (K[14] * r5)
			r5 = (r8 * K[7])
			r9 = (r8 * K[9])
			r10 = (r8 * K[25])
			r8 = (K[23] * r7)
			r7 = fma(r6, K[22], r9)
			r9 = fma(r6, K[24], r10)
			r10 = fma(r6, K[15], r5)
			r5 = fma(K[12], r8, r7)
			r7 = fma(K[10], r8, r9)
			r9 = fma(K[29], r8, r10)
			r8 = (K[30] * r7)
			r10 = (K[27] * r7)
			r6 = (K[26] * r7)
			r7 = fma(K[21], r9, r8)
			r8 = fma(K[20], r9, r10)
			r10 = fma(K[11], r5, r7)
			r7 = fma(K[17], r9, r6)
			r9 = fma(K[19], r5, r8)
			r8 = (0.0 + r10)
			r10 = fma(K[8], r5, r7)
			r7 = (0.0 + r9)
			r9 = (K[18] + r8)
			r8 = (0.0 + r10)
			r10 = (K[16] + r7)
			r7 = (r9 * W[0][1])
			r5 = (K[28] + r8)
			r8 = (r9 * W[1][1])
			r6 = (r9 * W[2][1])
			r11 = fma(r10, W[0][2], r7)
			r7 = (r9 * W[9][1])
			r12 = fma(r10, W[1][2], r8)
			r8 = fma(r10, W[2][2], r6)
			r6 = fma(r5, W[0][3], r11)
			r11 = (r9 * W[3][1])
			r13 = fma(r10, W[9][2], r7)
			r7 = fma(r5, W[1][3], r12)
			r12 = fma(r5, W[2][3], r8)
			r8 = (r6 + W[0][4])
			r6 = (r9 * W[11][1])
			r14 = fma(r10, W[3][2], r11)
			r11 = (r9 * W[8][1])
			r9 = (r7 + W[1][4])
			r7 = (r12 + W[2][4])
			r12 = (r8 * W[7][1])
			r15 = fma(r5, W[3][3], r14)
			r14 = (r8 * W[6][1])
			r8 = fma(r10, W[11][2], r6)
			r6 = fma(r10, W[8][2], r11)
			r10 = (r7 + 0)
			r7 = fma(r9, W[7][2], r12)
			r12 = (r15 + W[3][4])
			r15 = fma(r9, W[6][2], r14)
			r9 = fma(r10, W[7][3], r7)
			r7 = fma(r5, W[11][3], r8)
			r8 = fma(r10, W[6][3], r15)
			r10 = fma(r12, W[7][4], r9)
			r9 = (1.0 / r10)
			r10 = fma(r12, W[6][4], r8)
			r8 = fma(r5, W[8][3], r6)
			r6 = fma(r5, W[9][3], r13)
			r13 = (r7 + W[11][4])
			r7 = (r10 * r9)
			r10 = (r8 + W[8][4])
			r8 = (r6 + W[9][4])
			r6 = (r7 * r13)
			r2 = r10
			r3 = r8
			r1 = r6
			r4 = r13
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

