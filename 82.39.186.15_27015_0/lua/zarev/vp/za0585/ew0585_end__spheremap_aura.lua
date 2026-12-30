-- oink.industries
-- lua source: lua/zarev/vp/za0585/ew0585_end__spheremap_aura.lua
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
			r7 = A.ScaleAttr[4]
			r8 = (r4 + r5)
			r9 = (r5 + r2)
			r10 = (r4 + r2)
			r11 = fma(r8, 0.5, (-0.5))
			r8 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = (r4 * 2.0)
			r12 = floor(r10)
			r10 = (r5 * 2.0)
			r13 = floor(r10)
			r10 = (r12 < 0.0)
			r14 = (r10 and 1.0 or 0.0)
			r10 = (r12 > 0.0)
			r12 = (r10 and 1.0 or 0.0)
			r10 = (r3 + (-0.070000000298023224))
			r15 = fma(1.0769229446642525, r10, 1.1599999666213989)
			r16 = fma(1.0769229446642525, r10, 1.1599999666213989)
			r17 = fma(1.0769229446642525, r10, 1.1599999666213989)
			r10 = (r2 * 2.0)
			r18 = (r3 + 0)
			r19 = floor(r10)
			r10 = (r13 < 0.0)
			r20 = (r10 and 1.0 or 0.0)
			r10 = fma(r18, 2.2857137991457588, 1)
			r21 = fma(r18, 2.2857137991457588, 1)
			r22 = fma(r18, 2.2857137991457588, 1)
			r18 = (r3 + (-0.40999999642372131))
			r23 = (r3 + (-0.20000000298023224))
			r24 = (r1 + D[2][4])
			r25 = (r13 > 0.0)
			r13 = (r25 and 1.0 or 0.0)
			r25 = (0.0 - r14)
			r14 = (r25 + r12)
			r25 = fma(0.18644070108195057, r18, 1.3899999856948853)
			r12 = fma(0.18644070108195057, r18, 1.3899999856948853)
			r26 = fma(0.42857160089778795, r23, 1.2999999523162842)
			r27 = (r19 < 0.0)
			r28 = (r27 and 1.0 or 0.0)
			r27 = fma(0.42857160089778795, r23, 1.2999999523162842)
			r29 = (r19 > 0.0)
			r19 = (r29 and 1.0 or 0.0)
			r29 = fma(0.42857160089778795, r23, 1.2999999523162842)
			r23 = fma(0.18644070108195057, r18, 1.3899999856948853)
			r18 = A.LocalPosAttr[1]
			r30 = A.LocalPosAttr[2]
			r31 = A.LocalPosAttr[3]
			r32 = (0.0 - r20)
			r20 = (r32 + r13)
			r13 = A.LocalVecAttr[1]
			r32 = A.LocalVecAttr[2]
			r33 = A.LocalVecAttr[3]
			r34 = (r3 >= 0)
			r35 = (r34 and 1.0 or 0.0)
			r34 = (0.0 - r28)
			r28 = (r34 + r19)
			r19 = (r3 >= 0.070000000298023224)
			r34 = (r19 and 1.0 or 0.0)
			r19 = (r24 * r24)
			r36 = (r11 * 0)
			r11 = fma(r35, (-1), 1)
			r37 = fma(r35, (-1), 1)
			r38 = fma(r35, (-1), 1)
			r39 = (r8 * 0)
			r8 = (0.0 - r34)
			r40 = fma(r35, r8, r35)
			r8 = (r19 * 0)
			r19 = fma(r36, 2.0, 0)
			r36 = (r9 * 0)
			r9 = fma(r39, 2.0, 0)
			r39 = fma(r10, r40, r11)
			r11 = fma(r21, r40, r37)
			r37 = (r8 * 0.5)
			r21 = (r37 * 0)
			r37 = fma(r36, 2.0, 0)
			r36 = (r8 * 0.5)
			r10 = (r36 * (-1))
			r36 = (r8 * 0.5)
			r8 = (r36 * 0)
			r36 = fma(r24, r13, r21)
			r21 = (r3 >= 0.20000000298023224)
			r13 = (r21 and 1.0 or 0.0)
			r21 = fma(r24, r32, r10)
			r10 = fma(r22, r40, r38)
			r40 = fma(r24, r33, r8)
			r24 = fma(r36, r7, r18)
			r18 = (0.0 - r13)
			r36 = fma(r34, r18, r34)
			r34 = fma(r21, r7, r30)
			r30 = A.InitRotateAttr[1]
			r21 = A.InitRotateAttr[2]
			r18 = A.InitRotateAttr[3]
			r33 = (r3 >= 0.40999999642372131)
			r8 = (r33 and 1.0 or 0.0)
			r33 = (r20 * 0)
			r20 = fma(r40, r7, r31)
			r7 = (r24 * D[4][1])
			r31 = fma(r16, r36, r11)
			r16 = (r24 * D[5][1])
			r11 = (0.0 - r8)
			r40 = fma(r13, r11, r13)
			r13 = fma(r17, r36, r10)
			r10 = (r24 * D[6][1])
			r24 = fma(r34, D[4][2], r7)
			r7 = (r28 * 0)
			r28 = fma(r15, r36, r39)
			r36 = fma(r27, r40, r31)
			r31 = fma(r34, D[5][2], r16)
			r16 = (r19 * r33)
			r27 = fma(r20, D[4][3], r24)
			r24 = fma(r34, D[6][2], r10)
			r34 = fma(r29, r40, r13)
			r29 = (r9 * r7)
			r13 = fma(r20, D[5][3], r31)
			r31 = fma(r16, (-2.0), r19)
			K[22] = (r27 + D[4][4])
			r27 = fma(r20, D[6][3], r24)
			r24 = (r33 * r30)
			r33 = (r3 >= 1)
			r3 = (r33 and 1.0 or 0.0)
			K[8] = (r13 + D[5][4])
			r13 = (r14 * 0)
			r14 = (0.0 - K[22])
			r33 = (r14 + W[17][1])
			K[24] = (r27 + D[6][4])
			r27 = fma(r24, (-2.0), r30)
			r30 = A.ScaleAttr[2]
			r24 = fma(r29, (-2.0), r9)
			r9 = (0.0 - K[8])
			r29 = (r9 + W[17][2])
			r9 = (r7 * r21)
			r7 = (r33 * r33)
			r14 = (0.0 - K[24])
			r20 = (r14 + W[17][3])
			r14 = fma(r26, r40, r28)
			r26 = (r37 * r13)
			r40 = (r13 * r18)
			r13 = (0.0 - r3)
			r28 = fma(r8, r13, r8)
			r8 = fma(r29, r29, r7)
			r7 = fma(r9, (-2.0), r21)
			r9 = (r4 + (-0.5))
			r4 = fma(r26, (-2.0), r37)
			r37 = A.ScaleAttr[3]
			r26 = fma(r40, (-2.0), r18)
			r18 = fma(r12, r28, r36)
			r12 = fma(r20, r20, r8)
			r8 = (r5 + (-0.5))
			r5 = rsq(r12)
			r12 = fma(r9, 0, r27)
			r27 = (r2 + (-0.5))
			r2 = fma(r25, r28, r14)
			r14 = fma(r3, 1.5, r18)
			r18 = fma(r23, r28, r34)
			r34 = fma(r8, 0, r7)
			r8 = fma(r31, r1, r12)
			r12 = fma(r27, 0, r26)
			r26 = fma(r3, 1.5, r2)
			r2 = (r14 * r30)
			r14 = fma(r3, 1.5, r18)
			r3 = fma(r24, r1, r34)
			K[13] = (r20 * r5)
			K[27] = (r33 * r5)
			K[9] = (r29 * r5)
			r5 = fma(r4, r1, r12)
			r12 = (r6 * r26)
			K[17] = (r2 * D[3][3])
			r2 = (0.0 - W[1][2])
			r26 = (K[13] * r2)
			r2 = (0.0 - W[1][3])
			r6 = (K[27] * r2)
			r2 = cos(r3)
			r4 = sin(r3)
			r3 = (r14 * r37)
			r37 = cos(r5)
			r14 = (0.0 - W[1][3])
			r1 = (0.0 - r26)
			r26 = fma(K[9], r14, r1)
			K[20] = (r12 * D[3][2])
			r12 = cos(r8)
			r1 = (0.0 - W[1][1])
			r14 = (0.0 - r6)
			r6 = fma(K[13], r1, r14)
			r1 = sin(r8)
			r8 = (0.0 - W[1][1])
			r14 = (K[9] * r8)
			r8 = (r26 * r26)
			K[30] = (r3 * D[3][4])
			K[12] = sin(r5)
			r5 = (0.0 - W[1][2])
			r3 = (0.0 - r14)
			r14 = fma(K[27], r5, r3)
			r3 = fma(r6, r6, r8)
			K[10] = (r37 * r2)
			K[11] = (r37 * r4)
			r8 = (r12 * r2)
			r5 = (r4 * r1)
			r29 = fma(r14, r14, r3)
			K[18] = (r37 * r12)
			r3 = rsq(r29)
			r29 = (r1 * r2)
			K[15] = (r37 * r1)
			r37 = (r4 * r12)
			K[23] = fma(K[12], r8, r5)
			K[19] = fma(K[12], r5, r8)
			r5 = (0.0 - r37)
			K[21] = fma(K[12], r29, r5)
			r5 = (0.0 - r29)
			K[7] = fma(K[12], r37, r5)
			K[25] = (r14 * r3)
			K[26] = (r6 * r3)
			K[28] = (r26 * r3)
			r3 = (K[27] * K[25])
			r26 = (K[13] * K[26])
			r6 = (K[9] * K[28])
			r14 = (0.0 - r3)
			K[14] = fma(K[13], K[28], r14)
			r14 = (0.0 - r26)
			K[29] = fma(K[9], K[25], r14)
			r14 = (0.0 - r6)
			K[16] = fma(K[27], K[26], r14)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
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
			r5 = (K[17] * r8)
			r8 = (K[20] * r6)
			r6 = (K[30] * r7)
			r7 = (0.0 - r5)
			r9 = (K[12] * r7)
			r7 = (K[18] * r5)
			r10 = (K[15] * r5)
			r5 = fma(K[10], r8, r9)
			r9 = fma(K[23], r8, r7)
			r7 = fma(K[21], r8, r10)
			r8 = fma(K[11], r6, r5)
			r5 = fma(K[7], r6, r9)
			r9 = fma(K[19], r6, r7)
			r7 = (K[25] * r8)
			r6 = (K[28] * r8)
			r10 = (K[26] * r8)
			r8 = fma(K[14], r5, r10)
			r10 = fma(K[16], r5, r7)
			r7 = fma(K[29], r5, r6)
			r5 = fma(K[27], r9, r7)
			r7 = fma(K[13], r9, r10)
			r10 = fma(K[9], r9, r8)
			r9 = (0.0 + r5)
			r5 = (0.0 + r7)
			r7 = (0.0 + r10)
			r10 = (K[22] + r9)
			r9 = (K[24] + r5)
			r5 = (K[8] + r7)
			r7 = (r10 * W[10][1])
			r8 = (r10 * W[11][1])
			r6 = (r10 * W[9][1])
			r11 = (r10 * W[8][1])
			r10 = fma(r5, W[10][2], r7)
			r7 = fma(r5, W[11][2], r8)
			r8 = fma(r5, W[9][2], r6)
			r6 = fma(r5, W[8][2], r11)
			r11 = fma(r9, W[10][3], r10)
			r10 = fma(r9, W[11][3], r7)
			r7 = fma(r9, W[9][3], r8)
			r8 = fma(r9, W[8][3], r6)
			r9 = (r11 + W[10][4])
			r11 = (r10 + W[11][4])
			r10 = (r7 + W[9][4])
			r7 = (r8 + W[8][4])
			r3 = r7
			r2 = r10
			r1 = r9
			r4 = r11
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

