-- oink.industries
-- lua source: lua/zarev/vp/za0585/ew0585_end__core.lua
local H = ...
local abs = H.abs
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45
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
			r2 = (r1 + 0)
			r5 = (r4 * 0)
			r6 = fma(r2, 0.083333333333333329, r5)
			r5 = (r6 * 6.28318548)
			r2 = floor(r6)
			r7 = cos(r5)
			r5 = (0.0 - r2)
			r2 = (r6 + r5)
			r5 = fma(r7, 0.5, 0.5)
			r7 = A.ScaleAttr[1]
			r6 = (r2 >= 0.5)
			r8 = (r6 and 1.0 or 0.0)
			r6 = fma(r2, (-0.05000000074505806), 1.0)
			r2 = fma(r5, (-0.05000000074505806), 1.0)
			r5 = fma(r8, (-0.05000000074505806), 0.05000000074505806)
			r8 = abs(r6)
			r6 = (r8 + (-0.0))
			r8 = (r2 * 1)
			r2 = mn(0.0, r4)
			r9 = (0.0 - r5)
			r5 = (r9 + 1.0)
			r9 = fma(0, r6, r8)
			r6 = (r2 + (-0.0))
			r2 = clamp(r6, 0.0, 1.0)
			r6 = abs(r5)
			r5 = (r6 + (-0.0))
			r6 = (r2 + r7)
			r2 = fma(0, r5, r9)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[2]
			r9 = A.RandomAttr[3]
			r7 = A.ScaleAttr[4]
			r8 = (r4 + r5)
			r10 = (r5 + r9)
			r11 = fma(r8, 0.5, (-0.5))
			r8 = (r4 + r9)
			r12 = (r4 * 2.0)
			r13 = floor(r12)
			r12 = fma(r10, 0.5, (-0.5))
			r10 = fma(r8, 0.5, (-0.5))
			r8 = (r13 < 0.0)
			r14 = (r8 and 1.0 or 0.0)
			r8 = (r13 > 0.0)
			r13 = (r8 and 1.0 or 0.0)
			r8 = (r5 * 2.0)
			r15 = (0.0 - r14)
			r14 = (r15 + r13)
			r13 = (r9 * 2.0)
			r15 = floor(r8)
			r8 = floor(r13)
			r13 = (r3 + (-0.20000000298023224))
			r16 = (r15 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = (r8 < 0.0)
			r18 = (r16 and 1.0 or 0.0)
			r16 = (r3 + 0)
			r19 = (r3 + (-0.070000000298023224))
			r20 = (r3 + (-0.40999999642372131))
			r21 = (r15 > 0.0)
			r15 = (r21 and 1.0 or 0.0)
			r21 = fma(0.42857160089778795, r13, 1.2999999523162842)
			r22 = (r8 > 0.0)
			r8 = (r22 and 1.0 or 0.0)
			r22 = fma(0.42857160089778795, r13, 1.2999999523162842)
			r23 = fma(r16, 2.2857137991457588, 1)
			r24 = fma(r16, 2.2857137991457588, 1)
			r25 = fma(r16, 2.2857137991457588, 1)
			r16 = fma(1.0769229446642525, r19, 1.1599999666213989)
			r26 = fma(1.0769229446642525, r19, 1.1599999666213989)
			r27 = fma(1.0769229446642525, r19, 1.1599999666213989)
			r19 = fma(0.42857160089778795, r13, 1.2999999523162842)
			r13 = fma(0.18644070108195057, r20, 1.3899999856948853)
			r28 = fma(0.18644070108195057, r20, 1.3899999856948853)
			r29 = fma(0.18644070108195057, r20, 1.3899999856948853)
			r20 = (0.0 - r17)
			r17 = (r20 + r15)
			r15 = A.LocalPosAttr[1]
			r20 = A.LocalPosAttr[2]
			r30 = A.LocalPosAttr[3]
			r31 = (0.0 - r18)
			r18 = (r31 + r8)
			r8 = A.LocalVecAttr[1]
			r31 = A.LocalVecAttr[2]
			r32 = A.LocalVecAttr[3]
			r33 = (r1 + D[2][4])
			r34 = (r14 * 0)
			r14 = A.InitRotateAttr[1]
			r35 = A.InitRotateAttr[2]
			r36 = A.InitRotateAttr[3]
			r37 = (r3 >= 0)
			r38 = (r37 and 1.0 or 0.0)
			r37 = (r3 >= 0.070000000298023224)
			r39 = (r37 and 1.0 or 0.0)
			r37 = (r33 * r33)
			r40 = fma(r38, (-1), 1)
			r41 = fma(r38, (-1), 1)
			r42 = fma(r38, (-1), 1)
			r43 = (0.0 - r39)
			r44 = fma(r38, r43, r38)
			r43 = (r11 * 0)
			r11 = (r12 * 0)
			r12 = (r37 * 0)
			r37 = (r10 * 0)
			r10 = fma(r23, r44, r40)
			r40 = fma(r43, 2.0, 0)
			r43 = fma(r11, 2.0, 0)
			r11 = (r12 * 0.5)
			r23 = (r11 * 0)
			r11 = fma(r37, 2.0, 0)
			r37 = (r12 * 0.5)
			r38 = (r37 * (-1))
			r37 = (r3 >= 0.20000000298023224)
			r45 = (r37 and 1.0 or 0.0)
			r37 = (r12 * 0.5)
			r12 = (r37 * 0)
			r37 = fma(r33, r8, r23)
			r23 = fma(r33, r31, r38)
			r38 = fma(r24, r44, r41)
			r41 = fma(r25, r44, r42)
			r44 = (0.0 - r45)
			r25 = fma(r39, r44, r39)
			r44 = fma(r33, r32, r12)
			r32 = fma(r37, r7, r15)
			r37 = fma(r23, r7, r20)
			r23 = (r17 * 0)
			r17 = (r3 >= 0.40999999642372131)
			r20 = (r17 and 1.0 or 0.0)
			r17 = fma(r16, r25, r10)
			r10 = fma(r26, r25, r38)
			r38 = (r32 * D[4][1])
			r26 = fma(r27, r25, r41)
			r27 = fma(r44, r7, r30)
			r30 = (r32 * D[5][1])
			r44 = (r11 * r34)
			r7 = (r34 * r36)
			r34 = fma(r37, D[4][2], r38)
			r38 = (r32 * D[6][1])
			r32 = (0.0 - r20)
			r41 = fma(r45, r32, r45)
			r32 = fma(r37, D[5][2], r30)
			r30 = (r18 * 0)
			r18 = fma(r44, (-2.0), r11)
			r11 = fma(r27, D[4][3], r34)
			r34 = fma(r7, (-2.0), r36)
			r36 = fma(r37, D[6][2], r38)
			r38 = fma(r27, D[5][3], r32)
			r32 = fma(r21, r41, r17)
			r17 = fma(r22, r41, r10)
			K[22] = (r11 + D[4][4])
			r11 = fma(r19, r41, r26)
			r26 = fma(r27, D[6][3], r36)
			K[15] = (r38 + D[5][4])
			r38 = (r40 * r23)
			r27 = (r43 * r30)
			r36 = (0.0 - K[22])
			r41 = (r36 + W[17][1])
			r36 = (r3 >= 1)
			r3 = (r36 and 1.0 or 0.0)
			r36 = A.ScaleAttr[2]
			K[20] = (r26 + D[6][4])
			r26 = (0.0 - K[15])
			r19 = (r26 + W[17][2])
			r26 = fma(r38, (-2.0), r40)
			r38 = (r23 * r14)
			r23 = (r41 * r41)
			r40 = (r30 * r35)
			r30 = (0.0 - K[20])
			r10 = (r30 + W[17][3])
			r30 = fma(r27, (-2.0), r43)
			r27 = (r9 + (-0.5))
			r9 = (0.0 - r3)
			r43 = fma(r20, r9, r20)
			r20 = A.ScaleAttr[3]
			r9 = fma(r19, r19, r23)
			r23 = fma(r38, (-2.0), r14)
			r38 = fma(r40, (-2.0), r35)
			r35 = (r4 + (-0.5))
			r4 = (r5 + (-0.5))
			r5 = fma(r10, r10, r9)
			r9 = fma(r27, 0, r34)
			r27 = rsq(r5)
			r5 = fma(r28, r43, r17)
			r17 = fma(r13, r43, r32)
			r13 = fma(r35, 0, r23)
			r23 = fma(r4, 0, r38)
			r4 = fma(r29, r43, r11)
			r29 = fma(r18, r1, r9)
			r9 = fma(r3, 1.5, r5)
			r5 = fma(r3, 1.5, r17)
			r17 = fma(r26, r1, r13)
			r13 = fma(r30, r1, r23)
			r30 = fma(r3, 1.5, r4)
			K[7] = (r10 * r27)
			K[28] = (r41 * r27)
			K[25] = (r19 * r27)
			r19 = (r9 * r36)
			r36 = (r6 * r5)
			r5 = (0.0 - W[1][2])
			r6 = (K[7] * r5)
			r5 = (0.0 - W[1][3])
			r9 = (K[28] * r5)
			r5 = (0.0 - W[1][1])
			r27 = (K[25] * r5)
			r5 = (r30 * r20)
			r30 = cos(r29)
			r20 = cos(r13)
			r41 = (0.0 - W[1][3])
			r10 = (0.0 - r6)
			r6 = fma(K[25], r41, r10)
			r41 = sin(r13)
			r13 = (0.0 - W[1][1])
			r10 = (0.0 - r9)
			r9 = fma(K[7], r13, r10)
			r13 = cos(r17)
			r10 = (r2 * r19)
			r19 = sin(r17)
			r17 = (r2 * r36)
			r36 = (0.0 - W[1][2])
			r3 = (0.0 - r27)
			r27 = fma(K[28], r36, r3)
			r36 = (r2 * r5)
			r2 = sin(r29)
			r29 = (r6 * r6)
			K[27] = (r10 * D[3][3])
			K[26] = (r17 * D[3][2])
			r17 = fma(r9, r9, r29)
			K[8] = (r30 * r20)
			K[29] = (r36 * D[3][4])
			r36 = (r13 * r20)
			r29 = fma(r27, r27, r17)
			r17 = (r19 * r20)
			r20 = rsq(r29)
			K[13] = (r30 * r19)
			r29 = (r19 * r41)
			K[11] = (r30 * r13)
			K[12] = (0.0 - r2)
			r19 = (r13 * r41)
			K[14] = (r30 * r41)
			K[16] = fma(r2, r36, r29)
			r41 = (0.0 - r19)
			K[19] = fma(r2, r17, r41)
			K[17] = (r9 * r20)
			K[18] = (r27 * r20)
			K[23] = (r6 * r20)
			r6 = (0.0 - r17)
			K[21] = fma(r2, r19, r6)
			r19 = (K[7] * K[17])
			r6 = (K[28] * K[18])
			K[30] = fma(r2, r29, r36)
			r36 = (0.0 - r19)
			K[9] = fma(K[25], K[18], r36)
			r36 = (K[25] * K[23])
			r19 = (0.0 - r6)
			K[10] = fma(K[7], K[23], r19)
			r19 = (0.0 - r36)
			K[24] = fma(K[28], K[17], r19)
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
			r6 = (K[27] * r5)
			r5 = (K[26] * r8)
			r8 = (r6 * K[12])
			r9 = (K[29] * r7)
			r7 = (r6 * K[11])
			r10 = fma(r5, K[8], r8)
			r8 = (r6 * K[13])
			r6 = fma(r5, K[16], r7)
			r7 = fma(K[14], r9, r10)
			r10 = fma(r5, K[19], r8)
			r5 = fma(K[21], r9, r6)
			r6 = (K[23] * r7)
			r8 = (K[17] * r7)
			r11 = fma(K[30], r9, r10)
			r10 = (K[18] * r7)
			r7 = fma(K[9], r5, r6)
			r6 = fma(K[10], r5, r8)
			r8 = fma(K[28], r11, r7)
			r7 = fma(K[24], r5, r10)
			r10 = fma(K[25], r11, r6)
			r6 = (0.0 + r8)
			r8 = fma(K[7], r11, r7)
			r7 = (0.0 + r10)
			r10 = (K[22] + r6)
			r6 = (0.0 + r8)
			r8 = (K[15] + r7)
			r7 = (r10 * W[0][1])
			r11 = (K[20] + r6)
			r6 = (r10 * W[1][1])
			r5 = (r10 * W[2][1])
			r9 = (r10 * W[9][1])
			r12 = fma(r8, W[0][2], r7)
			r7 = (r10 * W[8][1])
			r13 = fma(r8, W[1][2], r6)
			r6 = fma(r8, W[2][2], r5)
			r5 = (r10 * W[3][1])
			r14 = fma(r8, W[9][2], r9)
			r9 = fma(r11, W[0][3], r12)
			r12 = (r10 * W[11][1])
			r10 = fma(r11, W[1][3], r13)
			r13 = fma(r11, W[2][3], r6)
			r6 = fma(r8, W[8][2], r7)
			r7 = fma(r11, W[9][3], r14)
			r14 = (r9 + W[0][4])
			r9 = fma(r8, W[3][2], r5)
			r5 = (r10 + W[1][4])
			r10 = (r13 + W[2][4])
			r13 = fma(r8, W[11][2], r12)
			r8 = fma(r11, W[8][3], r6)
			r6 = (r14 * W[7][1])
			r12 = fma(r11, W[3][3], r9)
			r9 = (r14 * W[6][1])
			r14 = (r10 + 0.5)
			r10 = (r7 + W[9][4])
			r7 = fma(r11, W[11][3], r13)
			r13 = fma(r5, W[7][2], r6)
			r6 = (r12 + W[3][4])
			r12 = fma(r5, W[6][2], r9)
			r9 = (r8 + W[8][4])
			r8 = fma(r14, W[7][3], r13)
			r13 = fma(r14, W[6][3], r12)
			r12 = fma(r6, W[7][4], r8)
			r8 = fma(r6, W[6][4], r13)
			r6 = (1.0 / r12)
			r12 = (r8 * r6)
			r8 = (r7 + W[11][4])
			r7 = (r12 * r8)
			r3 = r9
			r2 = r10
			r1 = r7
			r4 = r8
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

