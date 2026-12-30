-- oink.industries
-- lua source: lua/zarev/vp/za0247/ew0247_charge__main.lua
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
			r9 = (r11 > 0.0)
			r11 = (r9 and 1.0 or 0.0)
			r9 = (0.0 - r12)
			r12 = (r9 + r11)
			r9 = (r5 * 2.0)
			r11 = floor(r9)
			r9 = (r2 * 2.0)
			r13 = floor(r9)
			r9 = (r3 + 0)
			r14 = (r3 + (-0.33000001311302185))
			r15 = (r3 + (-0.17000000178813934))
			r16 = fma(r9, 0.94117643965156883, 0)
			r17 = fma(r9, 0.94117643965156883, 0)
			r18 = (r3 + (-0.40999999642372131))
			r19 = fma(r9, 0.94117643965156883, 0)
			r9 = fma(3.6250006519259381, r14, 0.41999998688697815)
			r20 = fma(3.6250006519259381, r14, 0.41999998688697815)
			r21 = fma(3.6250006519259381, r14, 0.41999998688697815)
			r14 = fma(1.6249998253770295, r15, 0.15999999642372131)
			r22 = (r11 < 0.0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = fma(1.6249998253770295, r15, 0.15999999642372131)
			r24 = (r11 > 0.0)
			r11 = (r24 and 1.0 or 0.0)
			r24 = (r3 + (-0.69999998807907104))
			r25 = (r13 < 0.0)
			r26 = (r25 and 1.0 or 0.0)
			r25 = fma(1.6249998253770295, r15, 0.15999999642372131)
			r15 = (r13 > 0.0)
			r13 = (r15 and 1.0 or 0.0)
			r15 = fma(2.1428578727100107, r18, 0.70999997854232788)
			r27 = fma(2.1428578727100107, r18, 0.70999997854232788)
			r28 = fma(2.1428578727100107, r18, 0.70999997854232788)
			r18 = fma(r24, 0.09999990065892933, 0.97000002861022949)
			r29 = fma(r24, 0.09999990065892933, 0.97000002861022949)
			r30 = fma(r24, 0.09999990065892933, 0.97000002861022949)
			r24 = (0.0 - r23)
			r23 = (r24 + r11)
			r11 = (0.0 - r26)
			r26 = (r11 + r13)
			r11 = (r10 * 0)
			r10 = (r7 * 0)
			r7 = (r3 + (-0.57999998331069946))
			r13 = (r8 * 0)
			r8 = (r3 + (-0.47999998927116394))
			r24 = fma(r11, 2.0, 0)
			r11 = fma(r10, 2.0, 0)
			r10 = fma(0.2500002483526767, r7, 0.93999999761581421)
			r31 = fma(0.2500002483526767, r7, 0.93999999761581421)
			r32 = fma(0.2500002483526767, r7, 0.93999999761581421)
			r7 = fma(r13, 2.0, 0)
			r13 = fma(0.79999988079070339, r8, 0.86000001430511475)
			r33 = fma(0.79999988079070339, r8, 0.86000001430511475)
			r34 = fma(0.79999988079070339, r8, 0.86000001430511475)
			r8 = (r3 >= 0)
			r35 = (r8 and 1.0 or 0.0)
			r8 = (r3 >= 0.17000000178813934)
			r36 = (r8 and 1.0 or 0.0)
			r8 = fma(r35, 0, 0)
			r37 = fma(r35, 0, 0)
			r38 = fma(r35, 0, 0)
			r39 = (0.0 - r36)
			r40 = fma(r35, r39, r35)
			r35 = fma(r17, r40, r37)
			r17 = fma(r16, r40, r8)
			r8 = fma(r19, r40, r38)
			r40 = (r23 * 0)
			r23 = (r3 >= 0.33000001311302185)
			r19 = (r23 and 1.0 or 0.0)
			r23 = (0.0 - r19)
			r38 = fma(r36, r23, r36)
			r23 = (r26 * 0)
			r26 = (r3 >= 0.40999999642372131)
			r36 = (r26 and 1.0 or 0.0)
			r26 = fma(r14, r38, r17)
			r14 = (r12 * 0)
			r12 = fma(r22, r38, r35)
			r22 = fma(r25, r38, r8)
			r25 = A.InitRotateAttr[1]
			r8 = A.InitRotateAttr[2]
			r38 = A.InitRotateAttr[3]
			r35 = (0.0 - r36)
			r17 = fma(r19, r35, r19)
			r35 = (r1 + D[2][4])
			r19 = (r3 >= 0.47999998927116394)
			r16 = (r19 and 1.0 or 0.0)
			r19 = fma(r9, r17, r26)
			r26 = fma(r20, r17, r12)
			r20 = fma(r21, r17, r22)
			r22 = (r11 * r23)
			r21 = (r7 * r14)
			r17 = (r24 * r40)
			r12 = fma(r21, (-2.0), r7)
			r7 = fma(r22, (-2.0), r11)
			r11 = (r40 * r25)
			r40 = (r23 * r8)
			r23 = (r14 * r38)
			r14 = fma(r17, (-2.0), r24)
			r24 = fma(r11, (-2.0), r25)
			r25 = fma(r40, (-2.0), r8)
			r40 = fma(r23, (-2.0), r38)
			r23 = A.LocalVecAttr[1]
			r38 = A.LocalVecAttr[2]
			r8 = A.LocalVecAttr[3]
			r11 = (r35 * r35)
			r17 = (0.0 - r16)
			r22 = fma(r36, r17, r36)
			r17 = (r11 * 0)
			r11 = fma(r15, r22, r19)
			r15 = fma(r27, r22, r26)
			r27 = (r17 * 0.5)
			r26 = (r27 * 0)
			r27 = (r17 * 0.5)
			r19 = (r27 * (-1))
			r27 = (r3 >= 0.57999998331069946)
			r36 = (r27 and 1.0 or 0.0)
			r27 = fma(r28, r22, r20)
			r20 = (r17 * 0.5)
			r17 = (r20 * 0)
			r20 = (r4 + (-0.5))
			r4 = (r5 + (-0.5))
			r5 = (r2 + (-0.5))
			r2 = (0.0 - r36)
			r28 = fma(r16, r2, r16)
			r2 = fma(r20, 0, r24)
			r24 = fma(r4, 0, r25)
			r4 = fma(r5, 0, r40)
			r5 = fma(r33, r28, r15)
			r33 = A.ScaleAttr[4]
			r15 = fma(r35, r23, r26)
			r23 = fma(r35, r38, r19)
			r38 = fma(r35, r8, r17)
			r8 = A.LocalPosAttr[1]
			r17 = A.LocalPosAttr[2]
			r35 = A.LocalPosAttr[3]
			r19 = fma(r14, r1, r2)
			r2 = fma(r7, r1, r24)
			r7 = (r3 >= 0.69999998807907104)
			r24 = (r7 and 1.0 or 0.0)
			r7 = fma(r12, r1, r4)
			r1 = fma(r13, r28, r11)
			r13 = fma(r34, r28, r27)
			r28 = (0.0 - r24)
			r27 = fma(r36, r28, r36)
			r36 = fma(r31, r27, r5)
			r5 = (r3 >= 1)
			r3 = (r5 and 1.0 or 0.0)
			r5 = fma(r32, r27, r13)
			r13 = fma(r15, r33, r8)
			r8 = fma(r10, r27, r1)
			r1 = (0.0 - r3)
			r27 = fma(r24, r1, r24)
			r1 = fma(r23, r33, r17)
			r17 = fma(r18, r27, r8)
			r18 = fma(r29, r27, r36)
			r29 = fma(r30, r27, r5)
			r30 = fma(r3, 1, r17)
			r17 = (r13 * D[4][1])
			r27 = A.ScaleAttr[2]
			r5 = (r13 * D[6][1])
			r36 = fma(r38, r33, r35)
			r35 = (r13 * D[5][1])
			r13 = fma(r1, D[4][2], r17)
			r17 = cos(r19)
			r38 = cos(r7)
			r33 = fma(r1, D[5][2], r35)
			r35 = sin(r19)
			r19 = fma(r36, D[4][3], r13)
			r13 = sin(r2)
			r8 = fma(r1, D[6][2], r5)
			r5 = cos(r2)
			r2 = fma(r3, 1, r18)
			r18 = fma(r3, 1, r29)
			r29 = A.ScaleAttr[3]
			r3 = fma(r36, D[5][3], r33)
			K[22] = (r19 + D[4][4])
			r19 = (r6 * r30)
			r30 = fma(r36, D[6][3], r8)
			K[20] = (r38 * r17)
			K[30] = (r38 * r35)
			K[19] = (r38 * r13)
			K[17] = (r38 * r5)
			K[12] = (r3 + D[5][4])
			r3 = (0.0 - K[22])
			r38 = (r3 + W[17][1])
			K[14] = (r30 + D[6][4])
			r30 = sin(r7)
			r7 = (r2 * r27)
			r27 = (0.0 - K[12])
			r2 = (r27 + W[17][2])
			r27 = (r38 * r38)
			r3 = (0.0 - K[14])
			r36 = (r3 + W[17][3])
			r3 = (r17 * r13)
			r8 = (r35 * r5)
			r6 = (r17 * r5)
			r17 = (r35 * r13)
			r35 = fma(r2, r2, r27)
			r27 = (r18 * r29)
			r18 = (0.0 - r3)
			K[9] = fma(r30, r8, r18)
			r18 = (0.0 - r8)
			K[28] = fma(r30, r3, r18)
			K[8] = fma(r30, r6, r17)
			r3 = fma(r36, r36, r35)
			K[7] = fma(r30, r17, r6)
			r17 = rsq(r3)
			K[11] = (r19 * D[3][2])
			K[25] = (r36 * r17)
			K[23] = (r38 * r17)
			K[15] = (r2 * r17)
			r2 = (0.0 - W[1][2])
			r17 = (K[25] * r2)
			K[21] = (r7 * D[3][3])
			K[18] = (r27 * D[3][4])
			r27 = (0.0 - W[1][3])
			r7 = (K[23] * r27)
			r27 = (0.0 - W[1][1])
			r2 = (K[15] * r27)
			r27 = (0.0 - W[1][3])
			r38 = (0.0 - r17)
			r17 = fma(K[15], r27, r38)
			r27 = (0.0 - W[1][1])
			r38 = (0.0 - r7)
			r7 = fma(K[25], r27, r38)
			r38 = (0.0 - W[1][2])
			r27 = (0.0 - r2)
			r2 = fma(K[23], r38, r27)
			r38 = (r17 * r17)
			r27 = fma(r7, r7, r38)
			K[10] = (0.0 - r30)
			r30 = fma(r2, r2, r27)
			r27 = rsq(r30)
			K[29] = (r7 * r27)
			K[27] = (r2 * r27)
			K[26] = (r17 * r27)
			r27 = (K[25] * K[29])
			r17 = (K[23] * K[27])
			r2 = (0.0 - r27)
			K[24] = fma(K[15], K[27], r2)
			r2 = (0.0 - r17)
			K[13] = fma(K[25], K[26], r2)
			r2 = (K[15] * K[26])
			r17 = (0.0 - r2)
			K[16] = fma(K[23], K[29], r17)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[11] * r6)
			r6 = (K[21] * r8)
			r8 = (K[18] * r7)
			r7 = (r6 * K[20])
			r9 = (r6 * K[10])
			r10 = (r6 * K[30])
			r6 = fma(r5, K[17], r9)
			r9 = fma(r5, K[8], r7)
			r7 = fma(r5, K[9], r10)
			r5 = fma(K[19], r8, r6)
			r6 = fma(K[7], r8, r7)
			r7 = fma(K[28], r8, r9)
			r8 = (K[26] * r5)
			r9 = (K[29] * r5)
			r10 = fma(K[24], r7, r8)
			r8 = (K[27] * r5)
			r5 = fma(K[13], r7, r9)
			r9 = fma(K[23], r6, r10)
			r10 = fma(K[15], r6, r5)
			r5 = fma(K[16], r7, r8)
			r8 = (0.0 + r9)
			r9 = (0.0 + r10)
			r10 = fma(K[25], r6, r5)
			r5 = (K[22] + r8)
			r8 = (K[12] + r9)
			r9 = (0.0 + r10)
			r10 = (r5 * W[0][1])
			r6 = (r5 * W[1][1])
			r7 = (K[14] + r9)
			r9 = fma(r8, W[0][2], r10)
			r10 = (r5 * W[2][1])
			r11 = fma(r7, W[0][3], r9)
			r9 = fma(r8, W[1][2], r6)
			r6 = fma(r8, W[2][2], r10)
			r10 = (r11 + W[0][4])
			r11 = fma(r7, W[1][3], r9)
			r9 = fma(r7, W[2][3], r6)
			r6 = (r10 * W[7][1])
			r12 = (r11 + W[1][4])
			r11 = (r9 + W[2][4])
			r9 = (r10 * W[6][1])
			r10 = (r11 + 0.05000000074505806)
			r11 = fma(r12, W[7][2], r6)
			r6 = fma(r12, W[6][2], r9)
			r12 = (r5 * W[3][1])
			r9 = fma(r10, W[7][3], r11)
			r11 = fma(r10, W[6][3], r6)
			r6 = fma(r8, W[3][2], r12)
			r12 = fma(r7, W[3][3], r6)
			r6 = (r12 + W[3][4])
			r12 = (r5 * W[11][1])
			r10 = fma(r6, W[7][4], r9)
			r9 = (r5 * W[8][1])
			r13 = (1.0 / r10)
			r10 = (r5 * W[9][1])
			r5 = fma(r8, W[11][2], r12)
			r12 = fma(r6, W[6][4], r11)
			r6 = fma(r8, W[8][2], r9)
			r9 = fma(r8, W[9][2], r10)
			r10 = fma(r7, W[11][3], r5)
			r5 = fma(r7, W[8][3], r6)
			r6 = (r12 * r13)
			r12 = fma(r7, W[9][3], r9)
			r9 = (r10 + W[11][4])
			r10 = (r5 + W[8][4])
			r5 = (r12 + W[9][4])
			r12 = (r6 * r9)
			r2 = r10
			r3 = r5
			r1 = r12
			r4 = r9
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

