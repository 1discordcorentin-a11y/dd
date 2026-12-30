-- oink.industries
-- lua source: lua/zarev/vp/za0247/ew0247_charge__soto_copy1_copy1.lua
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
			r5 = A.RandomAttr[3]
			r2 = A.RandomAttr[2]
			r7 = (r4 * 2.0)
			r8 = floor(r7)
			r7 = (r3 + 0)
			r9 = (r8 < 0.0)
			r10 = (r9 and 1.0 or 0.0)
			r9 = (r3 + (-0.17000000178813934))
			r11 = (r8 > 0.0)
			r8 = (r11 and 1.0 or 0.0)
			r11 = fma(r7, 0.94117643965156883, 0)
			r12 = (r5 * 2.0)
			r13 = (0.0 - r10)
			r10 = (r13 + r8)
			r8 = floor(r12)
			r12 = (r2 * 2.0)
			r13 = fma(r7, 0.94117643965156883, 0)
			r14 = floor(r12)
			r12 = fma(r7, 0.94117643965156883, 0)
			r7 = (r3 + (-0.33000001311302185))
			r15 = (r3 + (-0.40999999642372131))
			r16 = fma(1.6249998253770295, r9, 0.15999999642372131)
			r17 = fma(1.6249998253770295, r9, 0.15999999642372131)
			r18 = fma(1.6249998253770295, r9, 0.15999999642372131)
			r9 = A.InitRotateAttr[1]
			r19 = A.InitRotateAttr[2]
			r20 = A.InitRotateAttr[3]
			r21 = (r3 + (-0.47999998927116394))
			r22 = (r3 + (-0.57999998331069946))
			r23 = (r3 + (-0.69999998807907104))
			r24 = fma(3.6250006519259381, r7, 0.41999998688697815)
			r25 = fma(3.6250006519259381, r7, 0.41999998688697815)
			r26 = fma(3.6250006519259381, r7, 0.41999998688697815)
			r7 = fma(2.1428578727100107, r15, 0.70999997854232788)
			r27 = fma(2.1428578727100107, r15, 0.70999997854232788)
			r28 = fma(2.1428578727100107, r15, 0.70999997854232788)
			r15 = (r8 < 0.0)
			r29 = (r15 and 1.0 or 0.0)
			r15 = (r8 > 0.0)
			r8 = (r15 and 1.0 or 0.0)
			r15 = fma(0.79999988079070339, r21, 0.86000001430511475)
			r30 = fma(0.79999988079070339, r21, 0.86000001430511475)
			r31 = fma(0.79999988079070339, r21, 0.86000001430511475)
			r21 = (r14 < 0.0)
			r32 = (r21 and 1.0 or 0.0)
			r21 = fma(0.2500002483526767, r22, 0.93999999761581421)
			r33 = (r14 > 0.0)
			r14 = (r33 and 1.0 or 0.0)
			r33 = fma(0.2500002483526767, r22, 0.93999999761581421)
			r34 = fma(0.2500002483526767, r22, 0.93999999761581421)
			r22 = fma(r23, 0.09999990065892933, 0.97000002861022949)
			r35 = fma(r23, 0.09999990065892933, 0.97000002861022949)
			r36 = fma(r23, 0.09999990065892933, 0.97000002861022949)
			r23 = (r4 + r2)
			r37 = (r2 + r5)
			r38 = (r4 + r5)
			r39 = (0.0 - r32)
			r32 = (r39 + r14)
			r14 = fma(r23, 0.5, (-0.5))
			r23 = fma(r37, 0.5, (-0.5))
			r37 = fma(r38, 0.5, (-0.5))
			r38 = (r10 * 0)
			r10 = (0.0 - r29)
			r29 = (r10 + r8)
			r8 = (r14 * 0)
			r14 = (r23 * 0)
			r23 = (r37 * 0)
			r37 = fma(r8, 2.0, 0)
			r8 = fma(r14, 2.0, 0)
			r14 = A.ScaleAttr[4]
			r10 = fma(r23, 2.0, 0)
			r23 = (r3 >= 0)
			r39 = (r23 and 1.0 or 0.0)
			r23 = (r3 >= 0.17000000178813934)
			r40 = (r23 and 1.0 or 0.0)
			r23 = (r3 >= 0.33000001311302185)
			r41 = (r23 and 1.0 or 0.0)
			r23 = (r32 * 0)
			r32 = fma(r39, 0, 0)
			r42 = fma(r39, 0, 0)
			r43 = fma(r39, 0, 0)
			r44 = (0.0 - r40)
			r45 = fma(r39, r44, r39)
			r44 = (r1 + D[2][4])
			r39 = (r29 * 0)
			r29 = (r3 >= 0.40999999642372131)
			r46 = (r29 and 1.0 or 0.0)
			r29 = fma(r13, r45, r42)
			r42 = fma(r11, r45, r32)
			r11 = (0.0 - r41)
			r32 = fma(r40, r11, r40)
			r11 = A.LocalPosAttr[1]
			r40 = A.LocalPosAttr[2]
			r13 = A.LocalPosAttr[3]
			r47 = fma(r12, r45, r43)
			r45 = A.LocalVecAttr[1]
			r12 = A.LocalVecAttr[2]
			r43 = A.LocalVecAttr[3]
			r48 = (r10 * r38)
			r49 = fma(r16, r32, r42)
			r42 = (r44 * r44)
			r16 = (r38 * r20)
			r38 = (0.0 - r46)
			r50 = fma(r41, r38, r41)
			r38 = fma(r17, r32, r29)
			r29 = fma(r18, r32, r47)
			r18 = (r42 * 0)
			r42 = fma(r16, (-2.0), r20)
			r20 = fma(r48, (-2.0), r10)
			r48 = fma(r24, r50, r49)
			r49 = fma(r25, r50, r38)
			r38 = (r18 * 0.5)
			r25 = (r38 * 0)
			r38 = (r18 * 0.5)
			r24 = (r38 * (-1))
			r38 = (r18 * 0.5)
			r18 = (r38 * 0)
			r38 = fma(r44, r45, r25)
			r45 = fma(r44, r12, r24)
			r12 = fma(r44, r43, r18)
			r43 = (r37 * r23)
			r44 = fma(r26, r50, r29)
			r50 = (r3 >= 0.47999998927116394)
			r29 = (r50 and 1.0 or 0.0)
			r50 = fma(r38, r14, r11)
			r38 = fma(r45, r14, r40)
			r45 = fma(r12, r14, r13)
			r13 = fma(r43, (-2.0), r37)
			r37 = (r5 + (-0.5))
			r5 = (r3 >= 0.57999998331069946)
			r43 = (r5 and 1.0 or 0.0)
			r5 = (r50 * D[4][1])
			r14 = (r50 * D[5][1])
			r12 = (r50 * D[6][1])
			r50 = (0.0 - r29)
			r40 = fma(r46, r50, r46)
			r46 = (r8 * r39)
			r50 = (0.0 - r43)
			r11 = fma(r29, r50, r29)
			r29 = fma(r38, D[4][2], r5)
			r5 = fma(r38, D[5][2], r14)
			r14 = A.ScaleAttr[2]
			r50 = fma(r38, D[6][2], r12)
			r38 = fma(r28, r40, r44)
			r44 = fma(r7, r40, r48)
			r48 = (r3 >= 0.69999998807907104)
			r7 = (r48 and 1.0 or 0.0)
			r48 = fma(r45, D[4][3], r29)
			r29 = fma(r45, D[5][3], r5)
			r5 = fma(r45, D[6][3], r50)
			r45 = fma(r27, r40, r49)
			r49 = (r39 * r19)
			r39 = fma(r15, r11, r44)
			K[20] = (r48 + D[4][4])
			K[24] = (r29 + D[5][4])
			r29 = (0.0 - r7)
			r48 = fma(r43, r29, r43)
			K[23] = (r5 + D[6][4])
			r5 = fma(r30, r11, r45)
			r30 = (r2 + (-0.5))
			r2 = (0.0 - K[20])
			r45 = (r2 + W[17][1])
			r2 = (0.0 - K[24])
			r29 = (r2 + W[17][2])
			r2 = fma(r49, (-2.0), r19)
			r19 = (0.0 - K[23])
			r49 = (r19 + W[17][3])
			r19 = (r23 * r9)
			r23 = fma(r31, r11, r38)
			r31 = (r45 * r45)
			r38 = (r3 >= 1)
			r3 = (r38 and 1.0 or 0.0)
			r38 = fma(r30, 0, r2)
			r30 = (r4 + (-0.5))
			r4 = fma(r19, (-2.0), r9)
			r19 = fma(r46, (-2.0), r8)
			r8 = fma(r29, r29, r31)
			r31 = fma(r37, 0, r42)
			r42 = fma(r33, r48, r5)
			r5 = (0.0 - r3)
			r33 = fma(r7, r5, r7)
			r7 = fma(r30, 0, r4)
			r30 = A.ScaleAttr[3]
			r4 = fma(r21, r48, r39)
			r21 = fma(r49, r49, r8)
			r8 = fma(r34, r48, r23)
			r34 = rsq(r21)
			r21 = fma(r35, r33, r42)
			r42 = fma(r20, r1, r31)
			r20 = fma(r13, r1, r7)
			r7 = fma(r19, r1, r38)
			r1 = fma(r22, r33, r4)
			r4 = fma(r36, r33, r8)
			r8 = fma(r3, 1, r21)
			r21 = fma(r3, 1, r1)
			r1 = sin(r7)
			K[25] = (r49 * r34)
			r49 = cos(r42)
			K[26] = (r45 * r34)
			r45 = cos(r7)
			K[8] = (r29 * r34)
			r29 = fma(r3, 1, r4)
			r4 = (r8 * r14)
			r8 = (0.0 - W[1][2])
			r14 = (K[25] * r8)
			r8 = (0.0 - W[1][3])
			r3 = (K[26] * r8)
			K[30] = (r4 * D[3][3])
			r4 = cos(r20)
			r8 = (0.0 - W[1][3])
			r34 = (0.0 - r14)
			r14 = fma(K[8], r8, r34)
			r34 = sin(r20)
			r20 = (r29 * r30)
			r30 = (0.0 - W[1][1])
			r29 = (K[8] * r30)
			r30 = (0.0 - W[1][1])
			r8 = (0.0 - r3)
			r3 = fma(K[25], r30, r8)
			r8 = sin(r42)
			r42 = (r6 * r21)
			r6 = (r14 * r14)
			K[29] = (r20 * D[3][4])
			r20 = (0.0 - W[1][2])
			r21 = (0.0 - r29)
			r29 = fma(K[26], r20, r21)
			K[7] = (r42 * D[3][2])
			r42 = fma(r3, r3, r6)
			K[27] = (r49 * r4)
			r6 = (r4 * r1)
			r20 = (r4 * r45)
			r4 = (r34 * r45)
			r21 = (r34 * r1)
			r30 = fma(r29, r29, r42)
			K[9] = (r49 * r1)
			r1 = rsq(r30)
			K[10] = (r49 * r45)
			K[11] = (0.0 - r8)
			K[12] = (r34 * r49)
			r49 = (0.0 - r6)
			K[13] = fma(r8, r4, r49)
			r49 = (0.0 - r4)
			K[14] = fma(r8, r6, r49)
			K[15] = fma(r8, r20, r21)
			K[16] = fma(r8, r21, r20)
			K[17] = (r3 * r1)
			K[28] = (r14 * r1)
			K[18] = (r29 * r1)
			r29 = (K[25] * K[17])
			r1 = (K[8] * K[28])
			r14 = (K[26] * K[18])
			r3 = (0.0 - r29)
			K[19] = fma(K[8], K[18], r3)
			r3 = (0.0 - r1)
			K[21] = fma(K[26], K[17], r3)
			r3 = (0.0 - r14)
			K[22] = fma(K[25], K[28], r3)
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
			r6 = (K[30] * r5)
			r5 = (K[7] * r8)
			r8 = (r6 * K[11])
			r9 = (r6 * K[27])
			r10 = fma(r5, K[10], r8)
			r8 = (K[29] * r7)
			r7 = (r6 * K[12])
			r6 = fma(r5, K[15], r9)
			r9 = fma(K[9], r8, r10)
			r10 = fma(r5, K[13], r7)
			r5 = fma(K[14], r8, r6)
			r6 = (K[18] * r9)
			r7 = (K[28] * r9)
			r11 = (K[17] * r9)
			r9 = fma(K[16], r8, r10)
			r10 = fma(K[19], r5, r7)
			r7 = fma(K[21], r5, r6)
			r6 = fma(K[22], r5, r11)
			r11 = fma(K[26], r9, r10)
			r10 = (0.0 + r11)
			r11 = fma(K[8], r9, r6)
			r6 = fma(K[25], r9, r7)
			r7 = (K[20] + r10)
			r10 = (0.0 + r11)
			r11 = (0.0 + r6)
			r6 = (K[24] + r10)
			r10 = (r7 * W[0][1])
			r9 = (K[23] + r11)
			r11 = (r7 * W[1][1])
			r5 = (r7 * W[2][1])
			r8 = fma(r6, W[0][2], r10)
			r10 = (r7 * W[8][1])
			r12 = fma(r6, W[1][2], r11)
			r11 = fma(r6, W[2][2], r5)
			r5 = fma(r9, W[0][3], r8)
			r8 = (r7 * W[3][1])
			r13 = fma(r9, W[1][3], r12)
			r12 = fma(r9, W[2][3], r11)
			r11 = (r5 + W[0][4])
			r5 = fma(r6, W[3][2], r8)
			r8 = (r13 + W[1][4])
			r13 = (r12 + W[2][4])
			r12 = (r11 * W[7][1])
			r14 = (r11 * W[6][1])
			r11 = fma(r9, W[3][3], r5)
			r5 = (r13 + 0.05000000074505806)
			r13 = fma(r8, W[7][2], r12)
			r12 = fma(r8, W[6][2], r14)
			r8 = (r11 + W[3][4])
			r11 = (r7 * W[11][1])
			r14 = (r7 * W[9][1])
			r7 = fma(r5, W[7][3], r13)
			r13 = fma(r5, W[6][3], r12)
			r12 = fma(r6, W[8][2], r10)
			r10 = fma(r6, W[11][2], r11)
			r11 = fma(r6, W[9][2], r14)
			r14 = fma(r8, W[7][4], r7)
			r7 = (1.0 / r14)
			r14 = fma(r8, W[6][4], r13)
			r8 = fma(r9, W[11][3], r10)
			r10 = fma(r9, W[9][3], r11)
			r11 = fma(r9, W[8][3], r12)
			r12 = (r8 + W[11][4])
			r4 = r12
			r8 = (r14 * r7)
			r7 = (r10 + W[9][4])
			r10 = (r11 + W[8][4])
			r11 = (r8 * r12)
			r2 = r10
			r3 = r7
			r1 = r11
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

