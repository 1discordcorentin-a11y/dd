-- oink.industries
-- lua source: lua/zarev/vp/za0247/ew0247_end__dist.lua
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
			r21 = (r25 * 0)
			r25 = fma(r13, r9, r7)
			r13 = fma(r22, D[4][2], r31)
			r31 = fma(r22, D[5][2], r35)
			r35 = fma(r14, r9, r34)
			r14 = fma(r15, r9, r37)
			r37 = fma(r22, D[6][2], r38)
			r38 = fma(r23, r10, r25)
			r23 = fma(r24, D[4][3], r13)
			r13 = fma(r24, D[5][3], r31)
			r31 = (r39 * r30)
			r25 = fma(r26, r10, r35)
			r26 = fma(r27, r10, r14)
			r27 = fma(r24, D[6][3], r37)
			K[26] = (r23 + D[4][4])
			K[25] = (r13 + D[5][4])
			r13 = fma(r31, (-2.0), r39)
			r39 = (r21 * r16)
			r31 = (r30 * r8)
			K[14] = (r27 + D[6][4])
			r27 = (0.0 - K[26])
			r30 = (r27 + W[17][1])
			r27 = (0.0 - K[25])
			r23 = (r27 + W[17][2])
			r27 = (r18 * 0)
			r18 = fma(r39, (-2.0), r16)
			r16 = fma(r31, (-2.0), r8)
			r8 = (0.0 - K[14])
			r31 = (r8 + W[17][3])
			r8 = (r30 * r30)
			r39 = (r3 >= 1)
			r3 = (r39 and 1.0 or 0.0)
			r39 = (r27 * r17)
			r24 = (r33 * r21)
			r21 = (r5 + (-0.5))
			r5 = (r36 * r27)
			r27 = fma(r23, r23, r8)
			r8 = (0.0 - r3)
			r37 = fma(r20, r8, r20)
			r20 = A.ScaleAttr[2]
			r8 = fma(r39, (-2.0), r17)
			r17 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = fma(r31, r31, r27)
			r27 = A.ScaleAttr[3]
			r39 = fma(r11, r37, r38)
			r38 = rsq(r2)
			r2 = fma(r28, r37, r25)
			r25 = fma(r29, r37, r26)
			r29 = fma(r17, 0, r16)
			r16 = fma(r24, (-2.0), r33)
			r33 = fma(r3, 1.5, r39)
			r39 = fma(r3, 1.5, r2)
			r2 = fma(r3, 1.5, r25)
			r25 = fma(r21, 0, r18)
			r21 = fma(r5, (-2.0), r36)
			r36 = fma(r4, 0, r8)
			r8 = (r6 * r33)
			K[10] = (r31 * r38)
			K[22] = (r30 * r38)
			K[11] = (r23 * r38)
			r38 = fma(r13, r1, r29)
			r29 = (r39 * r20)
			r20 = fma(r16, r1, r25)
			r25 = (0.0 - W[1][2])
			r16 = (K[10] * r25)
			r25 = (0.0 - W[1][3])
			r39 = (K[22] * r25)
			r25 = fma(r21, r1, r36)
			K[18] = (r8 * D[3][2])
			r8 = (r2 * r27)
			r27 = (0.0 - W[1][3])
			r2 = (0.0 - r16)
			r16 = fma(K[11], r27, r2)
			r27 = cos(r38)
			r2 = (0.0 - W[1][1])
			r36 = (K[11] * r2)
			r2 = sin(r38)
			r38 = (0.0 - W[1][1])
			r21 = (0.0 - r39)
			r39 = fma(K[10], r38, r21)
			K[7] = (r29 * D[3][3])
			K[15] = (r8 * D[3][4])
			r8 = cos(r20)
			r29 = (r16 * r16)
			r21 = sin(r20)
			r20 = (0.0 - W[1][2])
			r38 = (0.0 - r36)
			r36 = fma(K[22], r20, r38)
			r38 = cos(r25)
			r20 = sin(r25)
			r25 = fma(r39, r39, r29)
			r29 = fma(r36, r36, r25)
			r25 = (r27 * r8)
			r1 = rsq(r29)
			r29 = (r2 * r8)
			K[16] = (r38 * r8)
			K[12] = (r38 * r27)
			r8 = (r2 * r21)
			K[13] = (0.0 - r20)
			K[21] = (r38 * r2)
			r2 = (r27 * r21)
			K[23] = (r38 * r21)
			K[17] = fma(r20, r25, r8)
			K[20] = (r39 * r1)
			r39 = (0.0 - r2)
			K[30] = fma(r20, r29, r39)
			K[29] = (r36 * r1)
			r36 = (0.0 - r29)
			K[27] = fma(r20, r2, r36)
			K[28] = (r16 * r1)
			r1 = (K[10] * K[20])
			K[8] = fma(r20, r8, r25)
			r25 = (K[22] * K[29])
			r8 = (0.0 - r1)
			K[9] = fma(K[11], K[29], r8)
			r8 = (K[11] * K[28])
			r1 = (0.0 - r25)
			K[24] = fma(K[10], K[28], r1)
			r1 = (0.0 - r8)
			K[19] = fma(K[22], K[20], r1)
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
			r10 = fma(K[22], r7, r9)
			r9 = fma(K[19], r5, r8)
			r5 = fma(K[11], r7, r6)
			r6 = (0.0 + r10)
			r10 = fma(K[10], r7, r9)
			r7 = (0.0 + r5)
			r5 = (K[26] + r6)
			r6 = (0.0 + r10)
			r10 = (K[25] + r7)
			r7 = (r5 * W[0][1])
			r9 = (K[14] + r6)
			r6 = (r5 * W[1][1])
			r8 = (r5 * W[2][1])
			r11 = (r5 * W[9][1])
			r12 = (r5 * W[8][1])
			r13 = fma(r10, W[0][2], r7)
			r7 = fma(r10, W[1][2], r6)
			r6 = fma(r10, W[2][2], r8)
			r8 = (r5 * W[3][1])
			r14 = fma(r10, W[9][2], r11)
			r11 = fma(r9, W[0][3], r13)
			r13 = (r5 * W[11][1])
			r5 = fma(r9, W[1][3], r7)
			r7 = fma(r9, W[2][3], r6)
			r6 = fma(r10, W[8][2], r12)
			r12 = fma(r9, W[9][3], r14)
			r14 = (r11 + W[0][4])
			r11 = fma(r10, W[3][2], r8)
			r8 = (r5 + W[1][4])
			r5 = (r7 + W[2][4])
			r7 = fma(r10, W[11][2], r13)
			r10 = fma(r9, W[8][3], r6)
			r6 = (r14 * W[7][1])
			r13 = fma(r9, W[3][3], r11)
			r11 = (r14 * W[6][1])
			r14 = (r5 + 0.10000000149011612)
			r5 = fma(r9, W[11][3], r7)
			r7 = fma(r8, W[7][2], r6)
			r6 = (r13 + W[3][4])
			r13 = fma(r8, W[6][2], r11)
			r8 = fma(r14, W[7][3], r7)
			r7 = fma(r14, W[6][3], r13)
			r13 = fma(r6, W[7][4], r8)
			r8 = (1.0 / r13)
			r13 = fma(r6, W[6][4], r7)
			r6 = (r12 + W[9][4])
			r12 = (r13 * r8)
			r13 = (r10 + W[8][4])
			r10 = (r5 + W[11][4])
			r5 = (r12 * r10)
			r2 = r13
			r3 = r6
			r1 = r5
			r4 = r10
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

