-- oink.industries
-- lua source: lua/zarev/vp/za0247/ew0247_end__soto_copy1.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39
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
			r10 = (r3 + 0)
			r13 = (r12 < 0.0)
			r14 = (r13 and 1.0 or 0.0)
			r13 = (r3 + (-0.070000000298023224))
			r15 = (r12 > 0.0)
			r12 = (r15 and 1.0 or 0.0)
			r15 = (r5 * 2.0)
			r16 = floor(r15)
			r15 = fma(r10, 2.2857137991457588, 1)
			r17 = fma(1.0769229446642525, r13, 1.1599999666213989)
			r18 = fma(1.0769229446642525, r13, 1.1599999666213989)
			r19 = fma(1.0769229446642525, r13, 1.1599999666213989)
			r13 = (r2 * 2.0)
			r20 = fma(r10, 2.2857137991457588, 1)
			r21 = floor(r13)
			r13 = fma(r10, 2.2857137991457588, 1)
			r10 = (r3 + (-0.20000000298023224))
			r22 = (r3 + (-0.40999999642372131))
			r23 = fma(0.42857160089778795, r10, 1.2999999523162842)
			r24 = fma(0.42857160089778795, r10, 1.2999999523162842)
			r25 = fma(0.42857160089778795, r10, 1.2999999523162842)
			r10 = (r16 < 0.0)
			r26 = (r10 and 1.0 or 0.0)
			r10 = (r3 >= 0)
			r27 = (r10 and 1.0 or 0.0)
			r10 = (r16 > 0.0)
			r16 = (r10 and 1.0 or 0.0)
			r10 = (r1 + D[2][4])
			r28 = (r3 >= 0.070000000298023224)
			r29 = (r28 and 1.0 or 0.0)
			r28 = (0.0 - r14)
			r14 = (r28 + r12)
			r12 = (r21 < 0.0)
			r28 = (r12 and 1.0 or 0.0)
			r12 = fma(0.18644070108195057, r22, 1.3899999856948853)
			r30 = (r21 > 0.0)
			r21 = (r30 and 1.0 or 0.0)
			r30 = fma(0.18644070108195057, r22, 1.3899999856948853)
			r31 = fma(0.18644070108195057, r22, 1.3899999856948853)
			r22 = (0.0 - r26)
			r26 = (r22 + r16)
			r22 = A.LocalVecAttr[1]
			r16 = A.LocalVecAttr[2]
			r32 = A.LocalVecAttr[3]
			r33 = fma(r27, (-1), 1)
			r34 = (0.0 - r28)
			r28 = (r34 + r21)
			r21 = fma(r27, (-1), 1)
			r34 = fma(r27, (-1), 1)
			r35 = (0.0 - r29)
			r36 = fma(r27, r35, r27)
			r27 = A.LocalPosAttr[1]
			r35 = A.LocalPosAttr[2]
			r37 = A.LocalPosAttr[3]
			r38 = (r10 * r10)
			r39 = (r11 * 0)
			r11 = (r8 * 0)
			r8 = (r38 * 0)
			r38 = (r9 * 0)
			r9 = fma(r15, r36, r33)
			r33 = fma(r39, 2.0, 0)
			r39 = fma(r11, 2.0, 0)
			r11 = fma(r20, r36, r21)
			r21 = (r8 * 0.5)
			r20 = (r21 * 0)
			r21 = (r8 * 0.5)
			r15 = (r21 * (-1))
			r21 = fma(r38, 2.0, 0)
			r38 = (r8 * 0.5)
			r8 = (r38 * 0)
			r38 = fma(r10, r22, r20)
			r20 = (r3 >= 0.20000000298023224)
			r22 = (r20 and 1.0 or 0.0)
			r20 = (r28 * 0)
			r28 = fma(r10, r16, r15)
			r15 = fma(r13, r36, r34)
			r13 = fma(r10, r32, r8)
			r10 = A.InitRotateAttr[1]
			r32 = A.InitRotateAttr[2]
			r8 = A.InitRotateAttr[3]
			r36 = fma(r38, r7, r27)
			r27 = (0.0 - r22)
			r38 = fma(r29, r27, r29)
			r27 = (r26 * 0)
			r26 = fma(r28, r7, r35)
			r28 = (r14 * 0)
			r14 = (r3 >= 0.40999999642372131)
			r35 = (r14 and 1.0 or 0.0)
			r14 = (r36 * D[4][1])
			r29 = fma(r18, r38, r11)
			r11 = (r36 * D[5][1])
			r18 = fma(r13, r7, r37)
			r37 = fma(r19, r38, r15)
			r15 = (0.0 - r35)
			r19 = fma(r22, r15, r22)
			r22 = fma(r26, D[4][2], r14)
			r14 = (r36 * D[6][1])
			r36 = fma(r26, D[5][2], r11)
			r11 = fma(r17, r38, r9)
			r38 = (r33 * r27)
			r17 = fma(r25, r19, r37)
			r25 = fma(r18, D[4][3], r22)
			r22 = fma(r26, D[6][2], r14)
			r26 = fma(r18, D[5][3], r36)
			r36 = fma(r23, r19, r11)
			r23 = fma(r24, r19, r29)
			r19 = fma(r38, (-2.0), r33)
			K[23] = (r25 + D[4][4])
			r25 = fma(r18, D[6][3], r22)
			K[22] = (r26 + D[5][4])
			r26 = (r3 >= 1)
			r3 = (r26 and 1.0 or 0.0)
			r26 = (r39 * r20)
			r22 = (r20 * r32)
			r20 = (0.0 - K[23])
			r18 = (r20 + W[17][1])
			K[30] = (r25 + D[6][4])
			r25 = (0.0 - K[22])
			r20 = (r25 + W[17][2])
			r25 = (r27 * r10)
			r27 = fma(r26, (-2.0), r39)
			r26 = fma(r22, (-2.0), r32)
			r22 = (r18 * r18)
			r32 = (0.0 - K[30])
			r39 = (r32 + W[17][3])
			r32 = (0.0 - r3)
			r33 = fma(r35, r32, r35)
			r35 = A.ScaleAttr[3]
			r32 = fma(r25, (-2.0), r10)
			r25 = A.ScaleAttr[2]
			r10 = fma(r20, r20, r22)
			r22 = fma(r12, r33, r36)
			r36 = (r21 * r28)
			r12 = (r28 * r8)
			r28 = (r5 + (-0.5))
			r5 = (r2 + (-0.5))
			r2 = fma(r39, r39, r10)
			r10 = fma(r3, 1.5, r22)
			r22 = rsq(r2)
			r2 = fma(r12, (-2.0), r8)
			r12 = (r4 + (-0.5))
			r4 = fma(r30, r33, r23)
			r23 = fma(r28, 0, r26)
			r26 = (r6 * r10)
			r10 = fma(r36, (-2.0), r21)
			r21 = fma(r5, 0, r2)
			r2 = fma(r12, 0, r32)
			r12 = fma(r31, r33, r17)
			r31 = fma(r3, 1.5, r4)
			r4 = fma(r27, r1, r23)
			K[10] = (r39 * r22)
			K[12] = (r18 * r22)
			K[11] = (r20 * r22)
			r20 = fma(r10, r1, r21)
			r21 = fma(r19, r1, r2)
			r2 = fma(r3, 1.5, r12)
			r12 = (0.0 - W[1][2])
			r3 = (K[10] * r12)
			r12 = (r31 * r25)
			K[25] = (r26 * D[3][2])
			r26 = (0.0 - W[1][3])
			r31 = (K[12] * r26)
			r26 = (0.0 - W[1][3])
			r25 = (0.0 - r3)
			r3 = fma(K[11], r26, r25)
			r25 = cos(r20)
			r26 = (r2 * r35)
			r2 = cos(r21)
			r35 = sin(r21)
			K[19] = (r12 * D[3][3])
			r12 = sin(r4)
			r21 = (0.0 - W[1][1])
			r19 = (K[11] * r21)
			r21 = cos(r4)
			r4 = (0.0 - W[1][1])
			r1 = (0.0 - r31)
			r31 = fma(K[10], r4, r1)
			r4 = (r3 * r3)
			K[29] = (r26 * D[3][4])
			r26 = sin(r20)
			r20 = (0.0 - W[1][2])
			r1 = (0.0 - r19)
			r19 = fma(K[12], r20, r1)
			r20 = fma(r31, r31, r4)
			K[9] = (r25 * r2)
			K[15] = (r35 * r25)
			r4 = (r2 * r12)
			r1 = (r2 * r21)
			r2 = fma(r19, r19, r20)
			r20 = (r35 * r12)
			r10 = rsq(r2)
			r2 = (r35 * r21)
			K[14] = (r25 * r21)
			K[21] = (0.0 - r26)
			K[24] = (r25 * r12)
			K[18] = fma(r26, r1, r20)
			r25 = (0.0 - r4)
			K[20] = fma(r26, r2, r25)
			r25 = (0.0 - r2)
			K[7] = fma(r26, r4, r25)
			K[8] = fma(r26, r20, r1)
			K[26] = (r31 * r10)
			K[27] = (r3 * r10)
			K[28] = (r19 * r10)
			r10 = (K[10] * K[26])
			r19 = (K[11] * K[27])
			r3 = (K[12] * K[28])
			r31 = (0.0 - r10)
			K[13] = fma(K[11], K[28], r31)
			r31 = (0.0 - r19)
			K[17] = fma(K[12], K[26], r31)
			r31 = (0.0 - r3)
			K[16] = fma(K[10], K[27], r31)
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
			r6 = (K[25] * r8)
			r8 = (K[19] * r5)
			r5 = (K[29] * r7)
			r7 = (r8 * K[21])
			r9 = (r8 * K[9])
			r10 = (r8 * K[15])
			r8 = fma(r6, K[14], r7)
			r7 = fma(r6, K[18], r9)
			r9 = fma(K[24], r5, r8)
			r8 = fma(r6, K[20], r10)
			r6 = fma(K[7], r5, r7)
			r7 = (K[28] * r9)
			r10 = (K[27] * r9)
			r11 = (K[26] * r9)
			r9 = fma(K[8], r5, r8)
			r5 = fma(K[13], r6, r10)
			r10 = fma(K[17], r6, r7)
			r7 = fma(K[16], r6, r11)
			r11 = fma(K[12], r9, r5)
			r5 = fma(K[10], r9, r10)
			r10 = fma(K[11], r9, r7)
			r9 = (0.0 + r11)
			r11 = (0.0 + r10)
			r10 = (0.0 + r5)
			r5 = (K[23] + r9)
			r9 = (K[22] + r11)
			r11 = (r5 * W[0][1])
			r7 = (r5 * W[1][1])
			r6 = (K[30] + r10)
			r10 = (r5 * W[2][1])
			r8 = fma(r9, W[0][2], r11)
			r11 = fma(r9, W[1][2], r7)
			r7 = fma(r9, W[2][2], r10)
			r10 = fma(r6, W[0][3], r8)
			r8 = (r5 * W[3][1])
			r12 = fma(r6, W[1][3], r11)
			r11 = fma(r6, W[2][3], r7)
			r7 = (r10 + W[0][4])
			r10 = fma(r9, W[3][2], r8)
			r8 = (r12 + W[1][4])
			r12 = (r11 + W[2][4])
			r11 = (r7 * W[7][1])
			r13 = fma(r6, W[3][3], r10)
			r10 = (r12 + 0.05000000074505806)
			r12 = fma(r8, W[7][2], r11)
			r11 = (r7 * W[6][1])
			r7 = (r13 + W[3][4])
			r13 = (r5 * W[11][1])
			r14 = fma(r10, W[7][3], r12)
			r12 = fma(r8, W[6][2], r11)
			r11 = (r5 * W[9][1])
			r8 = fma(r7, W[7][4], r14)
			r14 = (r5 * W[8][1])
			r5 = (1.0 / r8)
			r8 = fma(r10, W[6][3], r12)
			r10 = fma(r9, W[11][2], r13)
			r13 = fma(r9, W[9][2], r11)
			r11 = fma(r9, W[8][2], r14)
			r14 = fma(r7, W[6][4], r8)
			r8 = fma(r6, W[11][3], r10)
			r10 = fma(r6, W[9][3], r13)
			r13 = fma(r6, W[8][3], r11)
			r6 = (r14 * r5)
			r5 = (r8 + W[11][4])
			r8 = (r10 + W[9][4])
			r10 = (r13 + W[8][4])
			r13 = (r6 * r5)
			r2 = r10
			r3 = r8
			r1 = r13
			r4 = r5
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

