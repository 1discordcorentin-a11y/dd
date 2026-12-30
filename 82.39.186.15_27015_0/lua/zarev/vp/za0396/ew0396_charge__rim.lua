-- oink.industries
-- lua source: lua/zarev/vp/za0396/ew0396_charge__rim.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48, r49, r50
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
			r2 = mn(0.0, r4)
			r5 = (r2 + (-0.0))
			r2 = clamp(r5, 0.0, 1.0)
			r5 = A.ScaleAttr[1]
			r6 = (r2 + r5)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r7 = A.InitRotateAttr[1]
			r8 = A.InitRotateAttr[2]
			r9 = A.InitRotateAttr[3]
			r10 = A.ScaleAttr[4]
			r11 = (r4 * 2.0)
			r12 = floor(r11)
			r11 = (r5 * 2.0)
			r13 = floor(r11)
			r11 = (r12 > 0.0)
			r14 = (r11 and 1.0 or 0.0)
			r11 = (r12 < 0.0)
			r12 = (r11 and 1.0 or 0.0)
			r11 = (r3 + 0)
			r15 = (r3 + (-0.17000000178813934))
			r16 = (0.0 - r12)
			r12 = (r14 + r16)
			r14 = fma(r11, 0.94117643965156883, 0)
			r16 = fma(r11, 0.94117643965156883, 0)
			r17 = fma(r11, 0.94117643965156883, 0)
			r11 = (r3 + (-0.33000001311302185))
			r18 = (r3 + (-0.40999999642372131))
			r19 = (r3 + (-0.47999998927116394))
			r20 = fma(1.6249998253770295, r15, 0.15999999642372131)
			r21 = fma(1.6249998253770295, r15, 0.15999999642372131)
			r22 = fma(1.6249998253770295, r15, 0.15999999642372131)
			r15 = (r3 + (-0.57999998331069946))
			r23 = (r2 * 2.0)
			r24 = (r13 > 0.0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = floor(r23)
			r23 = fma(3.6250006519259381, r11, 0.41999998688697815)
			r26 = fma(3.6250006519259381, r11, 0.41999998688697815)
			r27 = fma(3.6250006519259381, r11, 0.41999998688697815)
			r11 = fma(2.1428578727100107, r18, 0.70999997854232788)
			r28 = fma(2.1428578727100107, r18, 0.70999997854232788)
			r29 = fma(2.1428578727100107, r18, 0.70999997854232788)
			r18 = fma(0.79999988079070339, r19, 0.86000001430511475)
			r30 = (r13 < 0.0)
			r13 = (r30 and 1.0 or 0.0)
			r30 = fma(0.79999988079070339, r19, 0.86000001430511475)
			r31 = fma(0.79999988079070339, r19, 0.86000001430511475)
			r19 = (r4 + r5)
			r32 = (r5 + r2)
			r33 = (r4 + r2)
			r34 = fma(0.2500002483526767, r15, 0.93999999761581421)
			r35 = fma(0.2500002483526767, r15, 0.93999999761581421)
			r36 = fma(0.2500002483526767, r15, 0.93999999761581421)
			r15 = (0.0 - r13)
			r13 = (r25 + r15)
			r25 = fma(r19, 0.5, (-0.5))
			r19 = fma(r32, 0.5, (-0.5))
			r32 = fma(r33, 0.5, (-0.5))
			r33 = (r25 * 0)
			r25 = (r19 * 0)
			r19 = (r3 + (-0.69999998807907104))
			r15 = (r32 * 0)
			r32 = (r24 > 0.0)
			r37 = (r32 and 1.0 or 0.0)
			r32 = fma(r33, 2.0, 0)
			r33 = (r24 < 0.0)
			r24 = (r33 and 1.0 or 0.0)
			r33 = fma(r25, 2.0, 0)
			r25 = fma(r19, 0.09999990065892933, 0.97000002861022949)
			r38 = fma(r19, 0.09999990065892933, 0.97000002861022949)
			r39 = fma(r19, 0.09999990065892933, 0.97000002861022949)
			r19 = fma(r15, 2.0, 0)
			r15 = (0.0 - r24)
			r24 = (r37 + r15)
			r37 = (r12 * 0)
			r12 = (r3 >= 0)
			r15 = (r12 and 1.0 or 0.0)
			r12 = (r3 >= 0.17000000178813934)
			r40 = (r12 and 1.0 or 0.0)
			r12 = fma(r15, 0, 0)
			r41 = fma(r15, 0, 0)
			r42 = fma(r15, 0, 0)
			r43 = (0.0 - r40)
			r44 = fma(r15, r43, r15)
			r15 = (r1 + D[2][4])
			r43 = (r3 >= 0.33000001311302185)
			r45 = (r43 and 1.0 or 0.0)
			r43 = (r24 * 0)
			r24 = (r3 >= 0.40999999642372131)
			r46 = (r24 and 1.0 or 0.0)
			r24 = fma(r14, r44, r41)
			r14 = fma(r16, r44, r42)
			r42 = fma(r17, r44, r12)
			r17 = A.LocalPosAttr[1]
			r44 = A.LocalPosAttr[2]
			r12 = A.LocalPosAttr[3]
			r16 = A.LocalVecAttr[1]
			r41 = A.LocalVecAttr[2]
			r47 = A.LocalVecAttr[3]
			r48 = (0.0 - r45)
			r49 = fma(r40, r48, r40)
			r48 = (r19 * r37)
			r40 = (r37 * r9)
			r37 = (0.0 - r46)
			r50 = fma(r45, r37, r45)
			r37 = (r13 * 0)
			r13 = fma(r20, r49, r24)
			r20 = (r15 * r15)
			r24 = fma(r21, r49, r14)
			r21 = fma(r22, r49, r42)
			r22 = fma(r40, (-2.0), r9)
			r9 = fma(r48, (-2.0), r19)
			r19 = fma(r23, r50, r13)
			r13 = (r20 * 0)
			r20 = fma(r26, r50, r24)
			r24 = (r32 * r37)
			r26 = (r13 * 0.5)
			r23 = (r26 * 0)
			r26 = (r13 * 0.5)
			r48 = (r26 * (-1))
			r26 = (r13 * 0.5)
			r13 = (r26 * 0)
			r26 = fma(r15, r16, r23)
			r16 = fma(r15, r41, r48)
			r41 = fma(r15, r47, r13)
			r47 = (r33 * r43)
			r15 = fma(r27, r50, r21)
			r27 = (r3 >= 0.47999998927116394)
			r50 = (r27 and 1.0 or 0.0)
			r27 = fma(r26, r10, r17)
			r26 = fma(r16, r10, r44)
			r16 = fma(r41, r10, r12)
			r41 = (r2 + (-0.5))
			r2 = fma(r47, (-2.0), r33)
			r33 = (r37 * r7)
			r37 = (r27 * D[4][1])
			r47 = (r27 * D[5][1])
			r10 = (r27 * D[6][1])
			r27 = (0.0 - r50)
			r12 = fma(r46, r27, r46)
			r27 = fma(r41, 0, r22)
			r41 = (r43 * r8)
			r43 = fma(r26, D[4][2], r37)
			r37 = fma(r26, D[5][2], r47)
			r47 = fma(r26, D[6][2], r10)
			r26 = (r5 + (-0.5))
			r5 = fma(r24, (-2.0), r32)
			r32 = (r3 >= 0.57999998331069946)
			r24 = (r32 and 1.0 or 0.0)
			r32 = fma(r16, D[4][3], r43)
			r43 = fma(r16, D[5][3], r37)
			r37 = fma(r16, D[6][3], r47)
			r16 = fma(r33, (-2.0), r7)
			r7 = fma(r11, r12, r19)
			r19 = (r4 + (-0.5))
			K[19] = (r32 + D[4][4])
			K[18] = (r43 + D[5][4])
			r43 = fma(r41, (-2.0), r8)
			r41 = (r3 >= 0.69999998807907104)
			r8 = (r41 and 1.0 or 0.0)
			r41 = (0.0 - r24)
			r32 = fma(r50, r41, r50)
			K[17] = (r37 + D[6][4])
			r37 = (0.0 - K[19])
			r50 = (r37 + W[17][1])
			r37 = (0.0 - K[18])
			r41 = (r37 + W[17][2])
			r37 = fma(r29, r12, r15)
			r29 = fma(r19, 0, r16)
			r16 = fma(r18, r32, r7)
			r18 = (0.0 - r8)
			r7 = fma(r24, r18, r24)
			r24 = (r50 * r50)
			r18 = fma(r28, r12, r20)
			r28 = (0.0 - K[17])
			r12 = (r28 + W[17][3])
			r28 = fma(r26, 0, r43)
			r43 = fma(r31, r32, r37)
			r37 = fma(r34, r7, r16)
			r16 = fma(r41, r41, r24)
			r24 = fma(r30, r32, r18)
			r30 = fma(r5, r1, r29)
			r5 = A.ScaleAttr[2]
			r29 = (r3 >= 1)
			r3 = (r29 and 1.0 or 0.0)
			r29 = fma(r36, r7, r43)
			r43 = fma(r9, r1, r27)
			r27 = fma(r12, r12, r16)
			r16 = fma(r35, r7, r24)
			r7 = rsq(r27)
			r35 = (0.0 - r3)
			r24 = fma(r8, r35, r8)
			r35 = sqrt(r27)
			r27 = fma(r2, r1, r28)
			r2 = A.ScaleAttr[3]
			r28 = cos(r30)
			r1 = fma(r25, r24, r37)
			r37 = cos(r43)
			r25 = fma(r38, r24, r16)
			r38 = sin(r30)
			r30 = fma(r39, r24, r29)
			K[8] = (r12 * r7)
			r12 = sin(r27)
			r24 = cos(r27)
			r27 = fma(r3, 1, r1)
			K[26] = (r50 * r7)
			K[25] = (r41 * r7)
			r41 = (0.0 - W[1][2])
			r7 = (K[8] * r41)
			r41 = fma(r3, 1, r25)
			r25 = fma(r3, 1, r30)
			r30 = (r6 * r27)
			r6 = (0.0 - W[1][3])
			r27 = (K[26] * r6)
			r6 = (0.0 - W[1][1])
			r3 = (K[25] * r6)
			r6 = (0.0 - W[1][3])
			r50 = (0.0 - r7)
			r7 = fma(K[25], r6, r50)
			r6 = (r41 * r5)
			r5 = sin(r43)
			K[24] = (r37 * r28)
			K[23] = (r37 * r38)
			r43 = (0.0 - W[1][1])
			r41 = (0.0 - r27)
			r27 = fma(K[8], r43, r41)
			r43 = (0.0 - W[1][2])
			r41 = (0.0 - r3)
			r3 = fma(K[26], r43, r41)
			r41 = (r7 * r7)
			K[31] = (r6 * D[3][3])
			K[30] = (r37 * r12)
			r6 = (r28 * r24)
			r43 = (r38 * r24)
			K[7] = (r37 * r24)
			r37 = fma(r27, r27, r41)
			K[9] = (r30 * D[3][2])
			r30 = (r25 * r2)
			r25 = (r28 * r12)
			r28 = (r38 * r12)
			r38 = fma(r3, r3, r37)
			K[10] = (0.0 - r5)
			r37 = rsq(r38)
			K[11] = (r30 * D[3][4])
			r30 = (0.0 - r25)
			K[12] = fma(r5, r43, r30)
			K[13] = fma(r5, r6, r28)
			r30 = (0.0 - r43)
			K[28] = fma(r5, r25, r30)
			K[14] = fma(r5, r28, r6)
			K[15] = (r7 * r37)
			K[29] = (r3 * r37)
			K[16] = (r27 * r37)
			r27 = mn(r35, 1.5)
			r35 = (K[25] * K[15])
			r37 = (K[26] * K[29])
			r3 = (K[8] * K[16])
			r7 = (0.0 - r37)
			K[21] = fma(K[8], K[15], r7)
			r7 = (0.0 - r35)
			K[22] = fma(K[26], K[16], r7)
			r7 = (0.0 - r3)
			K[27] = fma(K[25], K[29], r7)
			K[20] = (r27 * 0.66666666666666663)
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[31] * r5)
			r5 = (r6 * K[10])
			r9 = (K[9] * r8)
			r8 = (r6 * K[24])
			r10 = (K[11] * r7)
			r7 = fma(r9, K[7], r5)
			r5 = (r6 * K[23])
			r6 = fma(r9, K[13], r8)
			r8 = fma(K[30], r10, r7)
			r7 = fma(r9, K[12], r5)
			r5 = fma(K[28], r10, r6)
			r6 = (K[16] * r8)
			r9 = (K[29] * r8)
			r11 = (K[15] * r8)
			r8 = fma(K[14], r10, r7)
			r10 = fma(K[21], r5, r6)
			r6 = fma(K[22], r5, r9)
			r9 = fma(K[27], r5, r11)
			r11 = fma(K[26], r8, r9)
			r9 = fma(K[25], r8, r10)
			r10 = (0.0 + r11)
			r11 = fma(K[8], r8, r6)
			r6 = (0.0 + r9)
			r9 = fma(r10, K[20], K[19])
			r10 = (0.0 + r11)
			r11 = fma(r6, K[20], K[18])
			r6 = (r9 * W[0][1])
			r8 = (r9 * W[1][1])
			r5 = fma(r10, K[20], K[17])
			r10 = (r9 * W[2][1])
			r7 = fma(r11, W[0][2], r6)
			r6 = fma(r11, W[1][2], r8)
			r8 = fma(r11, W[2][2], r10)
			r10 = fma(r5, W[0][3], r7)
			r7 = fma(r5, W[1][3], r6)
			r6 = fma(r5, W[2][3], r8)
			r8 = (r10 + W[0][4])
			r10 = (r9 * W[3][1])
			r12 = (r7 + W[1][4])
			r7 = (r6 + W[2][4])
			r6 = (r8 * W[6][1])
			r13 = (r8 * W[7][1])
			r8 = fma(r11, W[3][2], r10)
			r10 = (r7 + 0.30000001192092896)
			r7 = fma(r12, W[6][2], r6)
			r6 = fma(r12, W[7][2], r13)
			r12 = fma(r5, W[3][3], r8)
			r8 = (r9 * W[11][1])
			r13 = (r9 * W[8][1])
			r14 = (r9 * W[9][1])
			r9 = fma(r10, W[6][3], r7)
			r7 = fma(r10, W[7][3], r6)
			r6 = (r12 + W[3][4])
			r12 = fma(r11, W[11][2], r8)
			r8 = fma(r11, W[8][2], r13)
			r13 = fma(r11, W[9][2], r14)
			r14 = fma(r6, W[7][4], r7)
			r7 = fma(r5, W[11][3], r12)
			r12 = (1.0 / r14)
			r14 = fma(r6, W[6][4], r9)
			r9 = fma(r5, W[8][3], r8)
			r8 = fma(r5, W[9][3], r13)
			r13 = (r7 + W[11][4])
			r2 = r13
			r7 = (r14 * r12)
			r14 = (r9 + W[8][4])
			r9 = (r8 + W[9][4])
			r3 = r14
			r14 = (r7 * r13)
			r4 = r9
			r1 = r14
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

