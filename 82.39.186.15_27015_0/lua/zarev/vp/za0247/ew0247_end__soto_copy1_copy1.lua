-- oink.industries
-- lua source: lua/zarev/vp/za0247/ew0247_end__soto_copy1_copy1.lua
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
			r7 = (r4 * 2.0)
			r8 = floor(r7)
			r7 = (r4 + r5)
			r9 = (r5 + r2)
			r10 = (r4 + r2)
			r11 = fma(r7, 0.5, (-0.5))
			r7 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = (r2 * 2.0)
			r12 = floor(r10)
			r10 = (r5 * 2.0)
			r13 = floor(r10)
			r10 = (r3 + 0)
			r14 = (r8 < 0.0)
			r15 = (r14 and 1.0 or 0.0)
			r14 = (r8 > 0.0)
			r8 = (r14 and 1.0 or 0.0)
			r14 = fma(r10, 2.2857137991457588, 1)
			r16 = fma(r10, 2.2857137991457588, 1)
			r17 = fma(r10, 2.2857137991457588, 1)
			r10 = (0.0 - r15)
			r15 = (r10 + r8)
			r8 = (r3 + (-0.40999999642372131))
			r10 = (r12 < 0.0)
			r18 = (r10 and 1.0 or 0.0)
			r10 = (r12 > 0.0)
			r12 = (r10 and 1.0 or 0.0)
			r10 = (r3 + (-0.070000000298023224))
			r19 = fma(0.18644070108195057, r8, 1.3899999856948853)
			r20 = (r13 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = (r3 + (-0.20000000298023224))
			r22 = (r13 > 0.0)
			r13 = (r22 and 1.0 or 0.0)
			r22 = (r3 >= 0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = (0.0 - r18)
			r18 = (r22 + r12)
			r12 = (r3 >= 0.070000000298023224)
			r22 = (r12 and 1.0 or 0.0)
			r12 = (r1 + D[2][4])
			r24 = fma(1.0769229446642525, r10, 1.1599999666213989)
			r25 = fma(1.0769229446642525, r10, 1.1599999666213989)
			r26 = fma(1.0769229446642525, r10, 1.1599999666213989)
			r10 = fma(0.18644070108195057, r8, 1.3899999856948853)
			r27 = fma(0.18644070108195057, r8, 1.3899999856948853)
			r8 = fma(0.42857160089778795, r20, 1.2999999523162842)
			r28 = fma(0.42857160089778795, r20, 1.2999999523162842)
			r29 = fma(0.42857160089778795, r20, 1.2999999523162842)
			r20 = (0.0 - r21)
			r21 = (r20 + r13)
			r20 = A.ScaleAttr[4]
			r13 = fma(r23, (-1), 1)
			r30 = A.LocalVecAttr[1]
			r31 = A.LocalVecAttr[2]
			r32 = A.LocalVecAttr[3]
			r33 = (r11 * 0)
			r11 = (r7 * 0)
			r7 = (r9 * 0)
			r9 = A.LocalPosAttr[1]
			r34 = A.LocalPosAttr[2]
			r35 = A.LocalPosAttr[3]
			r36 = fma(r23, (-1), 1)
			r37 = fma(r23, (-1), 1)
			r38 = (0.0 - r22)
			r39 = fma(r23, r38, r23)
			r23 = (r12 * r12)
			r38 = fma(r14, r39, r36)
			r14 = fma(r16, r39, r13)
			r16 = (r23 * 0)
			r23 = fma(r17, r39, r37)
			r17 = fma(r33, 2.0, 0)
			r33 = fma(r11, 2.0, 0)
			r11 = fma(r7, 2.0, 0)
			r7 = (r3 >= 0.20000000298023224)
			r39 = (r7 and 1.0 or 0.0)
			r7 = (r16 * 0.5)
			r37 = (r7 * 0)
			r7 = (r16 * 0.5)
			r13 = (r7 * (-1))
			r7 = (r16 * 0.5)
			r16 = (r7 * 0)
			r7 = fma(r12, r30, r37)
			r37 = (0.0 - r39)
			r30 = fma(r22, r37, r22)
			r37 = fma(r12, r31, r13)
			r31 = fma(r12, r32, r16)
			r32 = A.InitRotateAttr[1]
			r16 = A.InitRotateAttr[2]
			r12 = A.InitRotateAttr[3]
			r13 = (r18 * 0)
			r18 = (r21 * 0)
			r21 = fma(r7, r20, r9)
			r9 = fma(r24, r30, r38)
			r24 = fma(r37, r20, r34)
			r34 = (r3 >= 0.40999999642372131)
			r37 = (r34 and 1.0 or 0.0)
			r34 = fma(r31, r20, r35)
			r35 = fma(r25, r30, r14)
			r25 = (r21 * D[4][1])
			r14 = (r21 * D[5][1])
			r20 = (r21 * D[6][1])
			r21 = (0.0 - r37)
			r31 = fma(r39, r21, r39)
			r39 = fma(r26, r30, r23)
			r30 = (r15 * 0)
			r15 = fma(r24, D[4][2], r25)
			r25 = fma(r24, D[5][2], r14)
			r14 = (r17 * r18)
			r26 = fma(r28, r31, r35)
			r28 = (r33 * r13)
			r35 = fma(r24, D[6][2], r20)
			r24 = fma(r34, D[4][3], r15)
			r15 = fma(r34, D[5][3], r25)
			r25 = fma(r29, r31, r39)
			r29 = fma(r14, (-2.0), r17)
			r17 = fma(r28, (-2.0), r33)
			r33 = fma(r34, D[6][3], r35)
			K[24] = (r24 + D[4][4])
			K[23] = (r15 + D[5][4])
			r15 = (r11 * r30)
			r24 = (r3 >= 1)
			r3 = (r24 and 1.0 or 0.0)
			r24 = (r18 * r32)
			K[22] = (r33 + D[6][4])
			r33 = (0.0 - K[24])
			r18 = (r33 + W[17][1])
			r33 = (0.0 - K[23])
			r35 = (r33 + W[17][2])
			r33 = fma(r15, (-2.0), r11)
			r15 = (r30 * r12)
			r30 = fma(r24, (-2.0), r32)
			r24 = A.ScaleAttr[2]
			r32 = (0.0 - K[22])
			r11 = (r32 + W[17][3])
			r32 = (r18 * r18)
			r34 = fma(r8, r31, r9)
			r9 = (r13 * r16)
			r13 = (0.0 - r3)
			r31 = fma(r37, r13, r37)
			r37 = fma(r15, (-2.0), r12)
			r12 = (r2 + (-0.5))
			r2 = fma(r35, r35, r32)
			r32 = (r4 + (-0.5))
			r4 = fma(r9, (-2.0), r16)
			r9 = A.ScaleAttr[3]
			r16 = fma(r19, r31, r34)
			r19 = fma(r10, r31, r26)
			r10 = fma(r27, r31, r25)
			r25 = fma(r11, r11, r2)
			r2 = (r5 + (-0.5))
			r5 = rsq(r25)
			r25 = fma(r12, 0, r37)
			r37 = fma(r3, 1.5, r16)
			r16 = fma(r3, 1.5, r19)
			r19 = fma(r32, 0, r30)
			r32 = fma(r2, 0, r4)
			r2 = fma(r3, 1.5, r10)
			r10 = (r6 * r37)
			r6 = (r16 * r24)
			r16 = fma(r33, r1, r25)
			r25 = fma(r29, r1, r19)
			r29 = fma(r17, r1, r32)
			K[9] = (r11 * r5)
			K[12] = (r18 * r5)
			K[11] = (r35 * r5)
			K[17] = (r10 * D[3][2])
			K[30] = (r6 * D[3][3])
			r6 = (0.0 - W[1][2])
			r10 = (K[9] * r6)
			r6 = cos(r16)
			r35 = (0.0 - W[1][3])
			r5 = (K[12] * r35)
			r35 = (r2 * r9)
			r9 = cos(r25)
			r2 = sin(r25)
			r25 = (0.0 - W[1][3])
			r18 = (0.0 - r10)
			r10 = fma(K[11], r25, r18)
			r25 = sin(r29)
			r18 = (0.0 - W[1][1])
			r11 = (K[11] * r18)
			r18 = cos(r29)
			r29 = (0.0 - W[1][1])
			r17 = (0.0 - r5)
			r5 = fma(K[9], r29, r17)
			r29 = sin(r16)
			K[29] = (r35 * D[3][4])
			r35 = (r10 * r10)
			r16 = (0.0 - W[1][2])
			r17 = (0.0 - r11)
			r11 = fma(K[12], r16, r17)
			K[10] = (r6 * r9)
			r17 = fma(r5, r5, r35)
			K[15] = (r2 * r6)
			K[16] = (r6 * r25)
			r35 = (r9 * r25)
			r16 = (r9 * r18)
			r9 = (r2 * r25)
			r25 = fma(r11, r11, r17)
			K[14] = (r6 * r18)
			r6 = rsq(r25)
			K[21] = (0.0 - r29)
			r25 = (r2 * r18)
			K[19] = fma(r29, r16, r9)
			r2 = (0.0 - r35)
			K[20] = fma(r29, r25, r2)
			r2 = (0.0 - r25)
			K[7] = fma(r29, r35, r2)
			K[8] = fma(r29, r9, r16)
			K[26] = (r5 * r6)
			K[27] = (r10 * r6)
			K[28] = (r11 * r6)
			r6 = (K[9] * K[26])
			r11 = (K[11] * K[27])
			r10 = (K[12] * K[28])
			r5 = (0.0 - r6)
			K[13] = fma(K[11], K[28], r5)
			r5 = (0.0 - r11)
			K[18] = fma(K[12], K[26], r5)
			r5 = (0.0 - r10)
			K[25] = fma(K[9], K[27], r5)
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
			r6 = (K[17] * r8)
			r8 = (K[30] * r5)
			r5 = (K[29] * r7)
			r7 = (r8 * K[21])
			r9 = (r8 * K[10])
			r10 = fma(r6, K[14], r7)
			r7 = (r8 * K[15])
			r8 = fma(r6, K[19], r9)
			r9 = fma(K[16], r5, r10)
			r10 = fma(r6, K[20], r7)
			r7 = fma(K[7], r5, r8)
			r8 = (K[28] * r9)
			r6 = (K[27] * r9)
			r11 = (K[26] * r9)
			r9 = fma(K[8], r5, r10)
			r10 = fma(K[13], r7, r6)
			r6 = fma(K[18], r7, r8)
			r8 = fma(K[25], r7, r11)
			r11 = fma(K[12], r9, r10)
			r10 = (0.0 + r11)
			r11 = fma(K[11], r9, r8)
			r8 = fma(K[9], r9, r6)
			r9 = (K[24] + r10)
			r10 = (0.0 + r11)
			r11 = (0.0 + r8)
			r8 = (r9 * W[0][1])
			r6 = (K[23] + r10)
			r10 = (K[22] + r11)
			r11 = (r9 * W[1][1])
			r7 = (r9 * W[2][1])
			r5 = fma(r6, W[0][2], r8)
			r8 = (r9 * W[11][1])
			r12 = (r9 * W[9][1])
			r13 = (r9 * W[8][1])
			r14 = fma(r6, W[1][2], r11)
			r11 = fma(r6, W[2][2], r7)
			r7 = fma(r10, W[0][3], r5)
			r5 = (r9 * W[3][1])
			r9 = fma(r10, W[1][3], r14)
			r14 = fma(r10, W[2][3], r11)
			r11 = (r7 + W[0][4])
			r7 = fma(r6, W[3][2], r5)
			r5 = (r9 + W[1][4])
			r9 = (r14 + W[2][4])
			r14 = (r11 * W[7][1])
			r15 = (r11 * W[6][1])
			r11 = fma(r10, W[3][3], r7)
			r7 = fma(r6, W[11][2], r8)
			r8 = (r9 + 0.05000000074505806)
			r9 = fma(r5, W[7][2], r14)
			r14 = fma(r5, W[6][2], r15)
			r15 = (r11 + W[3][4])
			r11 = fma(r8, W[7][3], r9)
			r9 = fma(r8, W[6][3], r14)
			r14 = fma(r6, W[9][2], r12)
			r12 = fma(r6, W[8][2], r13)
			r6 = fma(r10, W[11][3], r7)
			r7 = fma(r15, W[7][4], r11)
			r11 = fma(r15, W[6][4], r9)
			r15 = (1.0 / r7)
			r7 = fma(r10, W[9][3], r14)
			r14 = fma(r10, W[8][3], r12)
			r12 = (r6 + W[11][4])
			r4 = r12
			r6 = (r11 * r15)
			r15 = (r7 + W[9][4])
			r7 = (r14 + W[8][4])
			r14 = (r6 * r12)
			r2 = r7
			r3 = r15
			r1 = r14
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

