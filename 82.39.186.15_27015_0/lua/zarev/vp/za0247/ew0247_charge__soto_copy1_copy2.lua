-- oink.industries
-- lua source: lua/zarev/vp/za0247/ew0247_charge__soto_copy1_copy2.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48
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
			r7 = (r4 * 2.0)
			r8 = floor(r7)
			r7 = (r8 < 0.0)
			r9 = (r7 and 1.0 or 0.0)
			r7 = (r3 + 0)
			r10 = (r8 > 0.0)
			r8 = (r10 and 1.0 or 0.0)
			r10 = (r5 * 2.0)
			r11 = (r3 + (-0.17000000178813934))
			r12 = floor(r10)
			r10 = (0.0 - r9)
			r9 = (r10 + r8)
			r10 = fma(r7, 0.94117643965156883, 0)
			r8 = fma(r7, 0.94117643965156883, 0)
			r13 = fma(r7, 0.94117643965156883, 0)
			r7 = fma(1.6249998253770295, r11, 0.15999999642372131)
			r14 = fma(1.6249998253770295, r11, 0.15999999642372131)
			r15 = fma(1.6249998253770295, r11, 0.15999999642372131)
			r11 = (r3 + (-0.40999999642372131))
			r16 = (r2 * 2.0)
			r17 = (r3 + (-0.33000001311302185))
			r18 = floor(r16)
			r16 = (r3 + (-0.47999998927116394))
			r19 = fma(2.1428578727100107, r11, 0.70999997854232788)
			r20 = fma(2.1428578727100107, r11, 0.70999997854232788)
			r21 = fma(2.1428578727100107, r11, 0.70999997854232788)
			r11 = fma(3.6250006519259381, r17, 0.41999998688697815)
			r22 = fma(3.6250006519259381, r17, 0.41999998688697815)
			r23 = fma(3.6250006519259381, r17, 0.41999998688697815)
			r17 = (r3 + (-0.69999998807907104))
			r24 = (r3 + (-0.57999998331069946))
			r25 = (r12 < 0.0)
			r26 = (r25 and 1.0 or 0.0)
			r25 = (r12 > 0.0)
			r12 = (r25 and 1.0 or 0.0)
			r25 = fma(0.79999988079070339, r16, 0.86000001430511475)
			r27 = fma(0.79999988079070339, r16, 0.86000001430511475)
			r28 = fma(0.79999988079070339, r16, 0.86000001430511475)
			r16 = fma(r17, 0.09999990065892933, 0.97000002861022949)
			r29 = fma(r17, 0.09999990065892933, 0.97000002861022949)
			r30 = fma(r17, 0.09999990065892933, 0.97000002861022949)
			r17 = fma(0.2500002483526767, r24, 0.93999999761581421)
			r31 = fma(0.2500002483526767, r24, 0.93999999761581421)
			r32 = fma(0.2500002483526767, r24, 0.93999999761581421)
			r24 = (r4 + r5)
			r33 = (r18 < 0.0)
			r34 = (r33 and 1.0 or 0.0)
			r33 = (0.0 - r26)
			r26 = (r33 + r12)
			r33 = (r18 > 0.0)
			r18 = (r33 and 1.0 or 0.0)
			r33 = (r5 + r2)
			r12 = (r4 + r2)
			r35 = fma(r24, 0.5, (-0.5))
			r24 = fma(r33, 0.5, (-0.5))
			r33 = fma(r12, 0.5, (-0.5))
			r12 = (r35 * 0)
			r35 = (0.0 - r34)
			r34 = (r35 + r18)
			r18 = (r3 >= 0)
			r35 = (r18 and 1.0 or 0.0)
			r18 = (r24 * 0)
			r24 = (r33 * 0)
			r33 = (r3 >= 0.17000000178813934)
			r36 = (r33 and 1.0 or 0.0)
			r33 = fma(r12, 2.0, 0)
			r12 = fma(r18, 2.0, 0)
			r18 = fma(r35, 0, 0)
			r37 = A.ScaleAttr[4]
			r38 = fma(r35, 0, 0)
			r39 = fma(r35, 0, 0)
			r40 = (0.0 - r35)
			r41 = fma(r36, r40, r35)
			r35 = fma(r24, 2.0, 0)
			r24 = (r34 * 0)
			r34 = (r3 >= 0.33000001311302185)
			r40 = (r34 and 1.0 or 0.0)
			r34 = fma(r10, r41, r18)
			r18 = fma(r8, r41, r38)
			r8 = A.LocalVecAttr[1]
			r38 = A.LocalVecAttr[2]
			r10 = A.LocalVecAttr[3]
			r42 = fma(r13, r41, r39)
			r13 = A.LocalPosAttr[1]
			r41 = A.LocalPosAttr[2]
			r39 = A.LocalPosAttr[3]
			r43 = (0.0 - r40)
			r44 = fma(r36, r43, r36)
			r36 = (r26 * 0)
			r26 = A.InitRotateAttr[1]
			r43 = A.InitRotateAttr[2]
			r45 = A.InitRotateAttr[3]
			r46 = (r1 + D[2][4])
			r47 = (r3 >= 0.40999999642372131)
			r48 = (r47 and 1.0 or 0.0)
			r47 = fma(r14, r44, r18)
			r14 = fma(r7, r44, r34)
			r7 = fma(r15, r44, r42)
			r42 = (r33 * r36)
			r15 = (r46 * r46)
			r44 = (0.0 - r48)
			r34 = fma(r40, r44, r40)
			r40 = (r9 * 0)
			r9 = fma(r42, (-2.0), r33)
			r42 = (r15 * 0)
			r15 = fma(r11, r34, r14)
			r14 = fma(r22, r34, r47)
			r22 = fma(r23, r34, r7)
			r7 = (r12 * r24)
			r34 = (r35 * r40)
			r23 = (r42 * 0.5)
			r47 = (r23 * 0)
			r23 = (r42 * 0.5)
			r11 = (r23 * (-1))
			r23 = (r42 * 0.5)
			r42 = (r23 * 0)
			r23 = fma(r46, r8, r47)
			r8 = fma(r7, (-2.0), r12)
			r12 = fma(r46, r38, r11)
			r38 = (r36 * r26)
			r36 = fma(r46, r10, r42)
			r10 = (r3 >= 0.47999998927116394)
			r42 = (r10 and 1.0 or 0.0)
			r10 = fma(r23, r37, r13)
			r13 = (r40 * r45)
			r40 = fma(r12, r37, r41)
			r41 = fma(r38, (-2.0), r26)
			r26 = fma(r36, r37, r39)
			r39 = (0.0 - r42)
			r36 = fma(r48, r39, r48)
			r48 = (r10 * D[4][1])
			r39 = (r10 * D[5][1])
			r37 = (r10 * D[6][1])
			r10 = fma(r13, (-2.0), r45)
			r45 = A.ScaleAttr[2]
			r13 = (r24 * r43)
			r24 = fma(r20, r36, r14)
			r20 = fma(r40, D[4][2], r48)
			r48 = (r3 >= 0.57999998331069946)
			r14 = (r48 and 1.0 or 0.0)
			r48 = fma(r40, D[5][2], r39)
			r39 = fma(r19, r36, r15)
			r15 = fma(r21, r36, r22)
			r22 = fma(r40, D[6][2], r37)
			r37 = fma(r26, D[4][3], r20)
			r20 = (0.0 - r14)
			r40 = fma(r42, r20, r42)
			r42 = fma(r26, D[5][3], r48)
			r48 = (r4 + (-0.5))
			r4 = fma(r13, (-2.0), r43)
			r43 = fma(r26, D[6][3], r22)
			K[8] = (r37 + D[4][4])
			r37 = fma(r25, r40, r39)
			K[27] = (r42 + D[5][4])
			r42 = (r3 >= 0.69999998807907104)
			r25 = (r42 and 1.0 or 0.0)
			r42 = fma(r48, 0, r41)
			r48 = (r3 >= 1)
			r3 = (r48 and 1.0 or 0.0)
			r48 = (0.0 - K[8])
			r41 = (r48 + W[17][1])
			r48 = fma(r27, r40, r24)
			K[11] = (r43 + D[6][4])
			r43 = (0.0 - r25)
			r27 = fma(r14, r43, r14)
			r43 = (0.0 - K[27])
			r14 = (r43 + W[17][2])
			r43 = fma(r28, r40, r15)
			r28 = (r41 * r41)
			r15 = (0.0 - r3)
			r40 = fma(r25, r15, r25)
			r25 = (r2 + (-0.5))
			r2 = fma(r31, r27, r48)
			r48 = (0.0 - K[11])
			r31 = (r48 + W[17][3])
			r48 = fma(r32, r27, r43)
			r43 = fma(r14, r14, r28)
			r28 = fma(r17, r27, r37)
			r37 = fma(r25, 0, r10)
			r10 = (r5 + (-0.5))
			r5 = fma(r9, r1, r42)
			r9 = fma(r30, r40, r48)
			r48 = A.ScaleAttr[3]
			r30 = fma(r31, r31, r43)
			r43 = fma(r34, (-2.0), r35)
			r34 = rsq(r30)
			r30 = fma(r10, 0, r4)
			r10 = fma(r16, r40, r28)
			r28 = fma(r29, r40, r2)
			r2 = fma(r3, 1, r9)
			r9 = fma(r43, r1, r37)
			r37 = fma(r8, r1, r30)
			r1 = fma(r3, 1, r10)
			r10 = fma(r3, 1, r28)
			K[18] = (r31 * r34)
			K[17] = (r41 * r34)
			K[16] = (r14 * r34)
			r34 = cos(r5)
			r14 = (0.0 - W[1][2])
			r41 = (K[18] * r14)
			r14 = cos(r9)
			r31 = (0.0 - W[1][3])
			r28 = (K[17] * r31)
			r31 = sin(r5)
			r5 = (r6 * r1)
			r1 = cos(r37)
			r6 = (r10 * r45)
			r45 = sin(r37)
			r37 = (0.0 - W[1][3])
			r10 = (0.0 - r41)
			r41 = fma(K[16], r37, r10)
			r37 = sin(r9)
			r9 = (r2 * r48)
			r48 = (0.0 - W[1][1])
			r2 = (0.0 - r28)
			r28 = fma(K[18], r48, r2)
			r48 = (0.0 - W[1][1])
			r2 = (K[16] * r48)
			K[29] = (r5 * D[3][2])
			K[14] = (r6 * D[3][3])
			r6 = (r41 * r41)
			K[12] = (r9 * D[3][4])
			r9 = (0.0 - W[1][2])
			r5 = (0.0 - r2)
			r2 = fma(K[17], r9, r5)
			r5 = fma(r28, r28, r6)
			K[19] = (r14 * r31)
			r6 = (r31 * r1)
			r9 = (r31 * r45)
			K[22] = (r14 * r34)
			K[23] = (r14 * r1)
			r31 = fma(r2, r2, r5)
			K[21] = (r14 * r45)
			r14 = rsq(r31)
			r31 = (r34 * r45)
			r45 = (r34 * r1)
			K[26] = (0.0 - r37)
			r34 = (0.0 - r31)
			K[7] = fma(r37, r6, r34)
			K[28] = fma(r37, r45, r9)
			r34 = (0.0 - r6)
			K[9] = fma(r37, r31, r34)
			K[10] = fma(r37, r9, r45)
			K[13] = (r41 * r14)
			K[30] = (r28 * r14)
			K[15] = (r2 * r14)
			r2 = (K[16] * K[13])
			r14 = (K[18] * K[30])
			r28 = (K[17] * K[15])
			r41 = (0.0 - r2)
			K[20] = fma(K[17], K[30], r41)
			r41 = (0.0 - r14)
			K[24] = fma(K[16], K[15], r41)
			r41 = (0.0 - r28)
			K[25] = fma(K[18], K[13], r41)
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
			r4 = 1
			r3 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[14] * r5)
			r5 = (K[29] * r8)
			r8 = (r6 * K[26])
			r9 = (K[12] * r7)
			r7 = (r6 * K[22])
			r10 = fma(r5, K[23], r8)
			r8 = (r6 * K[19])
			r6 = fma(K[21], r9, r10)
			r10 = fma(r5, K[28], r7)
			r7 = fma(r5, K[7], r8)
			r5 = (K[15] * r6)
			r8 = (K[13] * r6)
			r11 = (K[30] * r6)
			r6 = fma(K[9], r9, r10)
			r10 = fma(K[10], r9, r7)
			r9 = fma(K[20], r6, r5)
			r5 = fma(K[24], r6, r8)
			r8 = fma(K[25], r6, r11)
			r11 = fma(K[18], r10, r9)
			r9 = fma(K[17], r10, r5)
			r5 = fma(K[16], r10, r8)
			r10 = (0.0 + r11)
			r11 = (0.0 + r9)
			r9 = (0.0 + r5)
			r5 = (K[8] + r11)
			r11 = (K[27] + r9)
			r9 = (K[11] + r10)
			r10 = (r5 * W[0][1])
			r8 = (r5 * W[1][1])
			r6 = (r5 * W[2][1])
			r7 = fma(r11, W[0][2], r10)
			r10 = fma(r11, W[1][2], r8)
			r8 = fma(r11, W[2][2], r6)
			r6 = (r5 * W[3][1])
			r12 = fma(r9, W[0][3], r7)
			r7 = fma(r9, W[1][3], r10)
			r10 = fma(r9, W[2][3], r8)
			r8 = fma(r11, W[3][2], r6)
			r6 = (r12 + W[0][4])
			r12 = (r7 + W[1][4])
			r7 = (r10 + W[2][4])
			r10 = (r6 * W[7][1])
			r13 = fma(r9, W[3][3], r8)
			r8 = (r7 + 0.05000000074505806)
			r7 = (r6 * W[6][1])
			r6 = fma(r12, W[7][2], r10)
			r10 = (r13 + W[3][4])
			r13 = (r5 * W[9][1])
			r14 = fma(r12, W[6][2], r7)
			r7 = fma(r8, W[7][3], r6)
			r6 = (r5 * W[11][1])
			r12 = (r5 * W[8][1])
			r5 = fma(r8, W[6][3], r14)
			r14 = fma(r10, W[7][4], r7)
			r7 = fma(r11, W[11][2], r6)
			r6 = (1.0 / r14)
			r14 = fma(r11, W[9][2], r13)
			r13 = fma(r11, W[8][2], r12)
			r11 = fma(r10, W[6][4], r5)
			r5 = fma(r9, W[11][3], r7)
			r7 = fma(r9, W[9][3], r14)
			r14 = fma(r9, W[8][3], r13)
			r13 = (r11 * r6)
			r6 = (r5 + W[11][4])
			r5 = (r7 + W[9][4])
			r7 = (r14 + W[8][4])
			r14 = (r13 * r6)
			r2 = r7
			r3 = r5
			r1 = r14
			r4 = r6
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

