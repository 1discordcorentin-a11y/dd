-- oink.industries
-- lua source: lua/zarev/vp/za0585/ew0585_end__glow.lua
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
			r9 = A.ScaleAttr[4]
			r11 = (r4 * 2.0)
			r12 = floor(r11)
			r11 = (r3 + (-0.070000000298023224))
			r13 = fma(1.0769229446642525, r11, 1.1599999666213989)
			r14 = fma(1.0769229446642525, r11, 1.1599999666213989)
			r15 = fma(1.0769229446642525, r11, 1.1599999666213989)
			r11 = (r5 * 2.0)
			r16 = (r2 * 2.0)
			r17 = floor(r11)
			r11 = (r12 < 0.0)
			r18 = (r11 and 1.0 or 0.0)
			r11 = (r3 + 0)
			r19 = (r12 > 0.0)
			r12 = (r19 and 1.0 or 0.0)
			r19 = floor(r16)
			r16 = (r1 + D[2][4])
			r20 = fma(r11, 2.2857137991457588, 1)
			r21 = (0.0 - r18)
			r18 = (r21 + r12)
			r12 = fma(r11, 2.2857137991457588, 1)
			r21 = fma(r11, 2.2857137991457588, 1)
			r11 = (r3 + (-0.20000000298023224))
			r22 = (r3 + (-0.40999999642372131))
			r23 = (r17 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (r19 < 0.0)
			r25 = (r23 and 1.0 or 0.0)
			r23 = fma(0.42857160089778795, r11, 1.2999999523162842)
			r26 = (r17 > 0.0)
			r17 = (r26 and 1.0 or 0.0)
			r26 = fma(0.42857160089778795, r11, 1.2999999523162842)
			r27 = (r19 > 0.0)
			r19 = (r27 and 1.0 or 0.0)
			r27 = fma(0.42857160089778795, r11, 1.2999999523162842)
			r11 = fma(0.18644070108195057, r22, 1.3899999856948853)
			r28 = fma(0.18644070108195057, r22, 1.3899999856948853)
			r29 = fma(0.18644070108195057, r22, 1.3899999856948853)
			r22 = A.LocalPosAttr[1]
			r30 = A.LocalPosAttr[2]
			r31 = A.LocalPosAttr[3]
			r32 = (0.0 - r24)
			r24 = (r32 + r17)
			r32 = (0.0 - r25)
			r25 = (r32 + r19)
			r19 = A.LocalVecAttr[1]
			r32 = A.LocalVecAttr[2]
			r17 = A.LocalVecAttr[3]
			r33 = (r3 >= 0)
			r34 = (r33 and 1.0 or 0.0)
			r33 = (r3 >= 0.070000000298023224)
			r35 = (r33 and 1.0 or 0.0)
			r33 = (r16 * r16)
			r36 = fma(r34, (-1), 1)
			r37 = fma(r34, (-1), 1)
			r38 = fma(r34, (-1), 1)
			r39 = (0.0 - r35)
			r40 = fma(r34, r39, r34)
			r39 = (r8 * 0)
			r8 = (r33 * 0)
			r33 = (r10 * 0)
			r10 = (r7 * 0)
			r7 = fma(r20, r40, r36)
			r36 = fma(r39, 2.0, 0)
			r39 = (r8 * 0.5)
			r20 = (r39 * 0)
			r39 = fma(r33, 2.0, 0)
			r33 = (r8 * 0.5)
			r34 = (r33 * (-1))
			r33 = fma(r10, 2.0, 0)
			r10 = (r8 * 0.5)
			r8 = (r10 * 0)
			r10 = fma(r16, r19, r20)
			r20 = fma(r16, r32, r34)
			r34 = fma(r12, r40, r37)
			r37 = fma(r21, r40, r38)
			r38 = fma(r16, r17, r8)
			r8 = A.InitRotateAttr[1]
			r16 = A.InitRotateAttr[2]
			r17 = A.InitRotateAttr[3]
			r40 = (r3 >= 0.20000000298023224)
			r21 = (r40 and 1.0 or 0.0)
			r40 = fma(r10, r9, r22)
			r22 = fma(r20, r9, r30)
			r30 = (r24 * 0)
			r24 = (r3 >= 0.40999999642372131)
			r20 = (r24 and 1.0 or 0.0)
			r24 = fma(r38, r9, r31)
			r31 = (0.0 - r21)
			r9 = fma(r35, r31, r35)
			r31 = (r40 * D[4][1])
			r35 = (r40 * D[5][1])
			r38 = (r40 * D[6][1])
			r40 = (0.0 - r20)
			r10 = fma(r21, r40, r21)
			r21 = (r18 * 0)
			r18 = fma(r13, r9, r7)
			r13 = fma(r22, D[4][2], r31)
			r31 = fma(r22, D[5][2], r35)
			r35 = fma(r14, r9, r34)
			r14 = fma(r15, r9, r37)
			r37 = fma(r22, D[6][2], r38)
			r38 = fma(r23, r10, r18)
			r23 = fma(r24, D[4][3], r13)
			r13 = fma(r24, D[5][3], r31)
			r31 = fma(r26, r10, r35)
			r26 = fma(r27, r10, r14)
			r27 = fma(r24, D[6][3], r37)
			r24 = (r39 * r30)
			K[26] = (r23 + D[4][4])
			K[25] = (r13 + D[5][4])
			r13 = (r30 * r8)
			r30 = (r25 * 0)
			K[22] = (r27 + D[6][4])
			r27 = fma(r24, (-2.0), r39)
			r39 = (0.0 - K[26])
			r24 = (r39 + W[17][1])
			r39 = (0.0 - K[25])
			r25 = (r39 + W[17][2])
			r39 = fma(r13, (-2.0), r8)
			r8 = (r3 >= 1)
			r3 = (r8 and 1.0 or 0.0)
			r8 = (0.0 - K[22])
			r13 = (r8 + W[17][3])
			r8 = (r21 * r17)
			r23 = (r24 * r24)
			r37 = (r30 * r16)
			r10 = (r33 * r30)
			r30 = (0.0 - r3)
			r14 = fma(r20, r30, r20)
			r20 = A.ScaleAttr[2]
			r30 = (r5 + (-0.5))
			r5 = fma(r8, (-2.0), r17)
			r17 = fma(r25, r25, r23)
			r23 = fma(r37, (-2.0), r16)
			r16 = A.ScaleAttr[3]
			r37 = (r4 + (-0.5))
			r4 = fma(r11, r14, r38)
			r38 = fma(r28, r14, r31)
			r31 = fma(r29, r14, r26)
			r29 = fma(r13, r13, r17)
			r17 = (r36 * r21)
			r21 = rsq(r29)
			r29 = fma(r37, 0, r39)
			r37 = (r2 + (-0.5))
			r2 = fma(r3, 1.5, r4)
			r4 = fma(r3, 1.5, r38)
			r38 = fma(r3, 1.5, r31)
			r3 = fma(r10, (-2.0), r33)
			r33 = fma(r30, 0, r23)
			r23 = fma(r17, (-2.0), r36)
			r17 = fma(r37, 0, r5)
			r37 = (r6 * r2)
			K[10] = (r13 * r21)
			K[14] = (r24 * r21)
			K[11] = (r25 * r21)
			r21 = (r4 * r20)
			r4 = fma(r27, r1, r29)
			r29 = fma(r3, r1, r33)
			r33 = (0.0 - W[1][2])
			r3 = (K[10] * r33)
			r33 = (0.0 - W[1][3])
			r27 = (K[14] * r33)
			r33 = fma(r23, r1, r17)
			K[18] = (r37 * D[3][2])
			r37 = (r38 * r16)
			r38 = (0.0 - W[1][3])
			r16 = (0.0 - r3)
			r3 = fma(K[11], r38, r16)
			r38 = cos(r4)
			r16 = (0.0 - W[1][1])
			r17 = (K[11] * r16)
			r16 = sin(r4)
			r4 = (0.0 - W[1][1])
			r23 = (0.0 - r27)
			r27 = fma(K[10], r4, r23)
			K[7] = (r21 * D[3][3])
			K[15] = (r37 * D[3][4])
			r37 = cos(r29)
			r21 = (r3 * r3)
			r23 = sin(r29)
			r29 = (0.0 - W[1][2])
			r4 = (0.0 - r17)
			r17 = fma(K[14], r29, r4)
			r4 = cos(r33)
			r29 = sin(r33)
			r33 = fma(r27, r27, r21)
			r21 = fma(r17, r17, r33)
			r33 = (r38 * r37)
			r1 = rsq(r21)
			r21 = (r16 * r37)
			K[16] = (r4 * r37)
			K[12] = (r4 * r38)
			r37 = (r16 * r23)
			K[13] = (0.0 - r29)
			K[21] = (r4 * r16)
			r16 = (r38 * r23)
			K[23] = (r4 * r23)
			K[17] = fma(r29, r33, r37)
			K[20] = (r27 * r1)
			r27 = (0.0 - r16)
			K[30] = fma(r29, r21, r27)
			K[29] = (r17 * r1)
			r17 = (0.0 - r21)
			K[27] = fma(r29, r16, r17)
			K[28] = (r3 * r1)
			r1 = (K[10] * K[20])
			K[8] = fma(r29, r37, r33)
			r33 = (K[14] * K[29])
			r37 = (0.0 - r1)
			K[9] = fma(K[11], K[29], r37)
			r37 = (K[11] * K[28])
			r1 = (0.0 - r33)
			K[24] = fma(K[10], K[28], r1)
			r1 = (0.0 - r37)
			K[19] = fma(K[14], K[20], r1)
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
			r6 = (K[7] * r5)
			r5 = (K[18] * r8)
			r8 = (K[15] * r7)
			r7 = (r6 * K[13])
			r9 = (r6 * K[12])
			r10 = fma(r5, K[16], r7)
			r7 = (r6 * K[21])
			r6 = fma(r5, K[17], r9)
			r9 = fma(K[23], r8, r10)
			r10 = fma(r5, K[30], r7)
			r5 = fma(K[27], r8, r6)
			r6 = (K[28] * r9)
			r7 = fma(K[8], r8, r10)
			r10 = (K[20] * r9)
			r8 = (K[29] * r9)
			r9 = fma(K[9], r5, r6)
			r6 = fma(K[24], r5, r10)
			r10 = fma(K[14], r7, r9)
			r9 = fma(K[19], r5, r8)
			r5 = fma(K[11], r7, r6)
			r6 = (0.0 + r10)
			r10 = fma(K[10], r7, r9)
			r7 = (0.0 + r5)
			r5 = (K[26] + r6)
			r6 = (0.0 + r10)
			r10 = (K[25] + r7)
			r7 = (r5 * W[0][1])
			r9 = (K[22] + r6)
			r6 = (r5 * W[1][1])
			r8 = (r5 * W[2][1])
			r11 = (r5 * W[11][1])
			r12 = (r5 * W[8][1])
			r13 = fma(r10, W[0][2], r7)
			r7 = fma(r10, W[1][2], r6)
			r6 = fma(r10, W[2][2], r8)
			r8 = fma(r9, W[0][3], r13)
			r13 = (r5 * W[3][1])
			r14 = fma(r9, W[1][3], r7)
			r7 = fma(r9, W[2][3], r6)
			r6 = fma(r10, W[8][2], r12)
			r12 = (r8 + W[0][4])
			r8 = fma(r10, W[3][2], r13)
			r13 = (r14 + W[1][4])
			r14 = (r7 + W[2][4])
			r7 = fma(r9, W[8][3], r6)
			r6 = (r12 * W[7][1])
			r15 = fma(r9, W[3][3], r8)
			r8 = (r12 * W[6][1])
			r12 = (r14 + 0.30000001192092896)
			r14 = (r5 * W[9][1])
			r5 = fma(r13, W[7][2], r6)
			r6 = (r15 + W[3][4])
			r15 = fma(r10, W[9][2], r14)
			r14 = fma(r10, W[11][2], r11)
			r11 = fma(r12, W[7][3], r5)
			r5 = fma(r13, W[6][2], r8)
			r13 = fma(r9, W[9][3], r15)
			r15 = fma(r9, W[11][3], r14)
			r14 = fma(r6, W[7][4], r11)
			r11 = fma(r12, W[6][3], r5)
			r12 = (1.0 / r14)
			r14 = (r13 + W[9][4])
			r13 = (r15 + W[11][4])
			r15 = fma(r6, W[6][4], r11)
			r11 = (r15 * r12)
			r15 = (r7 + W[8][4])
			r7 = (r11 * r13)
			r3 = r15
			r2 = r14
			r1 = r7
			r4 = r13
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

