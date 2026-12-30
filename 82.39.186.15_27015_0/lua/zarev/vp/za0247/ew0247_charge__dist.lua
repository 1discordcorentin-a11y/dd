-- oink.industries
-- lua source: lua/zarev/vp/za0247/ew0247_charge__dist.lua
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
			r11 = (r3 + 0)
			r9 = fma(r11, 0.94117643965156883, 0)
			r13 = fma(r11, 0.94117643965156883, 0)
			r14 = fma(r11, 0.94117643965156883, 0)
			r11 = (r3 + (-0.17000000178813934))
			r15 = (r2 * 2.0)
			r16 = floor(r15)
			r15 = (r5 * 2.0)
			r17 = fma(1.6249998253770295, r11, 0.15999999642372131)
			r18 = floor(r15)
			r15 = fma(1.6249998253770295, r11, 0.15999999642372131)
			r19 = fma(1.6249998253770295, r11, 0.15999999642372131)
			r11 = (r3 + (-0.33000001311302185))
			r20 = (r3 + (-0.57999998331069946))
			r21 = (r10 * 0)
			r10 = (r16 < 0.0)
			r22 = (r10 and 1.0 or 0.0)
			r10 = (r3 + (-0.40999999642372131))
			r23 = fma(3.6250006519259381, r11, 0.41999998688697815)
			r24 = fma(3.6250006519259381, r11, 0.41999998688697815)
			r25 = fma(3.6250006519259381, r11, 0.41999998688697815)
			r11 = (r3 + (-0.69999998807907104))
			r26 = (r16 > 0.0)
			r16 = (r26 and 1.0 or 0.0)
			r26 = fma(0.2500002483526767, r20, 0.93999999761581421)
			r27 = fma(0.2500002483526767, r20, 0.93999999761581421)
			r28 = fma(0.2500002483526767, r20, 0.93999999761581421)
			r20 = (r18 < 0.0)
			r29 = (r20 and 1.0 or 0.0)
			r20 = fma(r11, 0.09999990065892933, 0.97000002861022949)
			r30 = fma(r11, 0.09999990065892933, 0.97000002861022949)
			r31 = fma(r11, 0.09999990065892933, 0.97000002861022949)
			r11 = (0.0 - r22)
			r22 = (r11 + r16)
			r16 = (r7 * 0)
			r7 = (r8 * 0)
			r8 = fma(2.1428578727100107, r10, 0.70999997854232788)
			r11 = (r18 > 0.0)
			r18 = (r11 and 1.0 or 0.0)
			r11 = fma(r21, 2.0, 0)
			r21 = fma(r16, 2.0, 0)
			r16 = fma(r7, 2.0, 0)
			r7 = fma(2.1428578727100107, r10, 0.70999997854232788)
			r32 = fma(2.1428578727100107, r10, 0.70999997854232788)
			r10 = (r3 + (-0.47999998927116394))
			r33 = (0.0 - r29)
			r29 = (r33 + r18)
			r33 = fma(0.79999988079070339, r10, 0.86000001430511475)
			r18 = fma(0.79999988079070339, r10, 0.86000001430511475)
			r34 = fma(0.79999988079070339, r10, 0.86000001430511475)
			r10 = (r3 >= 0)
			r35 = (r10 and 1.0 or 0.0)
			r10 = (r3 >= 0.17000000178813934)
			r36 = (r10 and 1.0 or 0.0)
			r10 = fma(r35, 0, 0)
			r37 = fma(r35, 0, 0)
			r38 = fma(r35, 0, 0)
			r39 = (0.0 - r36)
			r40 = fma(r35, r39, r35)
			r39 = (r22 * 0)
			r22 = (r12 * 0)
			r12 = fma(r13, r40, r37)
			r13 = fma(r9, r40, r10)
			r9 = (r3 >= 0.33000001311302185)
			r10 = (r9 and 1.0 or 0.0)
			r9 = fma(r14, r40, r38)
			r14 = (r29 * 0)
			r29 = (0.0 - r10)
			r40 = fma(r36, r29, r36)
			r36 = (r3 >= 0.40999999642372131)
			r29 = (r36 and 1.0 or 0.0)
			r36 = fma(r17, r40, r13)
			r17 = A.InitRotateAttr[1]
			r13 = A.InitRotateAttr[2]
			r38 = A.InitRotateAttr[3]
			r37 = fma(r15, r40, r12)
			r15 = (0.0 - r29)
			r12 = fma(r10, r15, r10)
			r10 = fma(r19, r40, r9)
			r9 = fma(r23, r12, r36)
			r36 = (r21 * r39)
			r23 = fma(r25, r12, r10)
			r10 = (r11 * r14)
			r25 = fma(r36, (-2.0), r21)
			r36 = fma(r10, (-2.0), r11)
			r10 = (r14 * r17)
			r14 = (r39 * r13)
			r39 = (r22 * r38)
			r11 = (r16 * r22)
			r22 = fma(r24, r12, r37)
			r12 = fma(r10, (-2.0), r17)
			r17 = fma(r14, (-2.0), r13)
			r13 = fma(r39, (-2.0), r38)
			r38 = A.LocalVecAttr[1]
			r39 = A.LocalVecAttr[2]
			r14 = A.LocalVecAttr[3]
			r10 = (r1 + D[2][4])
			r37 = fma(r11, (-2.0), r16)
			r11 = (r3 >= 0.47999998927116394)
			r16 = (r11 and 1.0 or 0.0)
			r11 = (r10 * r10)
			r24 = (0.0 - r16)
			r21 = fma(r29, r24, r29)
			r29 = (r11 * 0)
			r11 = fma(r8, r21, r9)
			r8 = fma(r32, r21, r23)
			r23 = fma(r7, r21, r22)
			r22 = (r29 * 0.5)
			r7 = (r22 * 0)
			r22 = (r29 * 0.5)
			r21 = (r22 * (-1))
			r22 = (r29 * 0.5)
			r29 = (r22 * 0)
			r22 = (r3 >= 0.57999998331069946)
			r32 = (r22 and 1.0 or 0.0)
			r22 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r4 = fma(r10, r38, r7)
			r38 = fma(r10, r39, r21)
			r39 = (0.0 - r32)
			r21 = fma(r16, r39, r16)
			r16 = fma(r10, r14, r29)
			r10 = A.LocalPosAttr[1]
			r14 = A.LocalPosAttr[2]
			r29 = A.LocalPosAttr[3]
			r39 = fma(r22, 0, r13)
			r22 = A.ScaleAttr[4]
			r13 = fma(r34, r21, r8)
			r34 = fma(r18, r21, r23)
			r18 = (r5 + (-0.5))
			r5 = fma(r2, 0, r12)
			r2 = fma(r33, r21, r11)
			r21 = fma(r37, r1, r39)
			r39 = fma(r18, 0, r17)
			r18 = fma(r36, r1, r5)
			r5 = (r3 >= 0.69999998807907104)
			r36 = (r5 and 1.0 or 0.0)
			r5 = fma(r25, r1, r39)
			r39 = (0.0 - r36)
			r1 = fma(r32, r39, r32)
			r39 = (r3 >= 1)
			r3 = (r39 and 1.0 or 0.0)
			r39 = fma(r26, r1, r2)
			r2 = fma(r4, r22, r10)
			r10 = (0.0 - r3)
			r4 = fma(r36, r10, r36)
			r10 = fma(r27, r1, r34)
			r27 = fma(r38, r22, r14)
			r14 = A.ScaleAttr[2]
			r38 = cos(r21)
			r34 = cos(r18)
			r36 = fma(r28, r1, r13)
			r28 = sin(r5)
			r13 = cos(r5)
			r5 = sin(r18)
			r18 = fma(r20, r4, r39)
			r39 = (r2 * D[6][1])
			r20 = (r2 * D[4][1])
			r1 = (r2 * D[5][1])
			r2 = A.ScaleAttr[3]
			r26 = fma(r30, r4, r10)
			r10 = fma(r31, r4, r36)
			r36 = fma(r16, r22, r29)
			r16 = fma(r3, 1, r18)
			r18 = fma(r27, D[4][2], r20)
			r20 = fma(r27, D[5][2], r1)
			r1 = fma(r3, 1, r26)
			r26 = fma(r3, 1, r10)
			r10 = fma(r27, D[6][2], r39)
			K[24] = (r38 * r34)
			r27 = (r34 * r28)
			r39 = (r34 * r13)
			r34 = fma(r36, D[4][3], r18)
			r18 = (r5 * r13)
			K[27] = (r38 * r13)
			K[12] = (r38 * r5)
			r13 = (r5 * r28)
			K[13] = (r38 * r28)
			r28 = fma(r36, D[5][3], r20)
			K[21] = (r34 + D[4][4])
			r34 = sin(r21)
			r21 = (r26 * r2)
			r26 = (r6 * r16)
			r16 = fma(r36, D[6][3], r10)
			K[9] = (r28 + D[5][4])
			r28 = (0.0 - K[21])
			r36 = (r28 + W[17][1])
			r28 = (r1 * r14)
			K[7] = (r16 + D[6][4])
			r16 = (0.0 - K[9])
			r1 = (r16 + W[17][2])
			r16 = (r36 * r36)
			r14 = (0.0 - r27)
			K[29] = fma(r34, r18, r14)
			r14 = (0.0 - r18)
			K[28] = fma(r34, r27, r14)
			r14 = (0.0 - K[7])
			r27 = (r14 + W[17][3])
			r14 = fma(r1, r1, r16)
			K[25] = (r26 * D[3][2])
			r26 = fma(r27, r27, r14)
			r14 = rsq(r26)
			K[18] = (r28 * D[3][3])
			K[19] = fma(r34, r39, r13)
			K[15] = fma(r34, r13, r39)
			K[14] = (r27 * r14)
			K[23] = (r36 * r14)
			K[22] = (r1 * r14)
			K[26] = (r21 * D[3][4])
			r21 = (0.0 - W[1][2])
			r14 = (K[14] * r21)
			r21 = (0.0 - W[1][3])
			r1 = (K[23] * r21)
			r21 = (0.0 - W[1][1])
			r36 = (K[22] * r21)
			r21 = (0.0 - W[1][3])
			r27 = (0.0 - r14)
			r14 = fma(K[22], r21, r27)
			r27 = (0.0 - W[1][1])
			r21 = (0.0 - r1)
			r1 = fma(K[14], r27, r21)
			r21 = (0.0 - W[1][2])
			r27 = (0.0 - r36)
			r36 = fma(K[23], r21, r27)
			r21 = (r14 * r14)
			r27 = fma(r1, r1, r21)
			K[8] = (0.0 - r34)
			r34 = fma(r36, r36, r27)
			r27 = rsq(r34)
			K[20] = (r1 * r27)
			K[30] = (r14 * r27)
			K[17] = (r36 * r27)
			r36 = (K[14] * K[20])
			r27 = (K[23] * K[17])
			r14 = (K[22] * K[30])
			r1 = (0.0 - r36)
			K[16] = fma(K[22], K[17], r1)
			r1 = (0.0 - r27)
			K[10] = fma(K[14], K[30], r1)
			r1 = (0.0 - r14)
			K[11] = fma(K[23], K[20], r1)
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
			r5 = (K[18] * r8)
			r8 = (K[25] * r6)
			r6 = (K[26] * r7)
			r7 = (r5 * K[24])
			r9 = (r5 * K[8])
			r10 = (r5 * K[12])
			r5 = fma(r8, K[19], r7)
			r7 = fma(r8, K[27], r9)
			r9 = fma(r8, K[29], r10)
			r8 = fma(K[28], r6, r5)
			r5 = fma(K[13], r6, r7)
			r7 = fma(K[15], r6, r9)
			r6 = (K[30] * r5)
			r9 = (K[20] * r5)
			r10 = (K[17] * r5)
			r5 = fma(K[16], r8, r6)
			r6 = fma(K[10], r8, r9)
			r9 = fma(K[11], r8, r10)
			r10 = fma(K[23], r7, r5)
			r5 = fma(K[22], r7, r6)
			r6 = (0.0 + r10)
			r10 = (0.0 + r5)
			r5 = fma(K[14], r7, r9)
			r9 = (K[21] + r6)
			r6 = (K[9] + r10)
			r10 = (0.0 + r5)
			r5 = (r9 * W[0][1])
			r7 = (r9 * W[1][1])
			r8 = (K[7] + r10)
			r10 = fma(r6, W[0][2], r5)
			r5 = (r9 * W[2][1])
			r11 = fma(r6, W[1][2], r7)
			r7 = (r9 * W[3][1])
			r12 = fma(r8, W[0][3], r10)
			r10 = fma(r6, W[2][2], r5)
			r5 = fma(r8, W[1][3], r11)
			r11 = (r12 + W[0][4])
			r12 = fma(r8, W[2][3], r10)
			r10 = (r5 + W[1][4])
			r5 = (r11 * W[7][1])
			r13 = (r11 * W[6][1])
			r11 = (r12 + W[2][4])
			r12 = fma(r6, W[3][2], r7)
			r7 = fma(r10, W[7][2], r5)
			r5 = (r11 + 0.10000000149011612)
			r11 = fma(r10, W[6][2], r13)
			r10 = fma(r8, W[3][3], r12)
			r12 = (r9 * W[9][1])
			r13 = fma(r5, W[7][3], r7)
			r7 = (r10 + W[3][4])
			r10 = fma(r5, W[6][3], r11)
			r11 = (r9 * W[8][1])
			r5 = (r9 * W[11][1])
			r9 = fma(r6, W[9][2], r12)
			r12 = fma(r7, W[7][4], r13)
			r13 = (1.0 / r12)
			r12 = fma(r6, W[8][2], r11)
			r11 = fma(r6, W[11][2], r5)
			r6 = fma(r8, W[9][3], r9)
			r9 = fma(r7, W[6][4], r10)
			r7 = fma(r8, W[8][3], r12)
			r12 = (r6 + W[9][4])
			r6 = fma(r8, W[11][3], r11)
			r11 = (r9 * r13)
			r13 = (r7 + W[8][4])
			r7 = (r6 + W[11][4])
			r6 = (r11 * r7)
			r2 = r13
			r3 = r12
			r1 = r6
			r4 = r7
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

