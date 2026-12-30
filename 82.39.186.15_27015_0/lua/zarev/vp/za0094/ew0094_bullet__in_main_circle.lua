-- oink.industries
-- lua source: lua/zarev/vp/za0094/ew0094_bullet__in_main_circle.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41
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
			r7 = (r5 * 2.0)
			r9 = floor(r7)
			r7 = (r2 * 2.0)
			r10 = floor(r7)
			r7 = (r9 > 0.0)
			r11 = (r7 and 1.0 or 0.0)
			r7 = (r10 < 0.0)
			r12 = (r7 and 1.0 or 0.0)
			r7 = (r10 > 0.0)
			r10 = (r7 and 1.0 or 0.0)
			r7 = (r5 + r2)
			r13 = (r8 < 0.0)
			r14 = (r13 and 1.0 or 0.0)
			r13 = (r4 + r2)
			r15 = (0.0 - r12)
			r12 = (r15 + r10)
			r15 = (r8 > 0.0)
			r8 = (r15 and 1.0 or 0.0)
			r15 = (r9 < 0.0)
			r9 = (r15 and 1.0 or 0.0)
			r15 = (r3 + 0)
			r10 = (r3 + (-0.47999998927116394))
			r16 = (r4 + r5)
			r17 = (0.0 - r14)
			r14 = (r17 + r8)
			r17 = fma(r15, 1.541666720993818, 0)
			r8 = fma(0.3461538527667874, r10, 0.74000000953674316)
			r18 = fma(r15, 1.541666720993818, 0)
			r19 = fma(r15, 1.541666720993818, 0)
			r15 = fma(0.3461538527667874, r10, 0.74000000953674316)
			r20 = fma(0.3461538527667874, r10, 0.74000000953674316)
			r10 = fma(r7, 0.5, (-0.5))
			r7 = fma(r13, 0.5, (-0.5))
			r13 = fma(r16, 0.5, (-0.5))
			r16 = (0.0 - r9)
			r9 = (r16 + r11)
			r11 = (r3 >= 0)
			r16 = (r11 and 1.0 or 0.0)
			r11 = (r10 * 0)
			r10 = (r7 * 0)
			r7 = A.InitRotateAttr[1]
			r21 = A.InitRotateAttr[2]
			r22 = A.InitRotateAttr[3]
			r23 = (r3 >= 0.47999998927116394)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (r13 * 0)
			r13 = A.ScaleAttr[3]
			r25 = fma(r16, 0, 0)
			r26 = fma(r16, 0, 0)
			r27 = (0.0 - r24)
			r28 = fma(r16, r27, r16)
			r27 = (r3 >= 1)
			r3 = (r27 and 1.0 or 0.0)
			r27 = fma(r16, 0, 0)
			r16 = A.ScaleAttr[2]
			r29 = fma(r23, 2.0, 0)
			r23 = (r9 * 0)
			r9 = A.LocalVecAttr[1]
			r30 = A.LocalVecAttr[2]
			r31 = A.LocalVecAttr[3]
			r32 = fma(r17, r28, r25)
			r25 = fma(r18, r28, r26)
			r26 = (0.0 - r3)
			r18 = fma(r24, r26, r24)
			r26 = fma(r19, r28, r27)
			r19 = A.ScaleAttr[4]
			r28 = (r14 * 0)
			r14 = fma(r8, r18, r32)
			r32 = A.LocalPosAttr[1]
			r8 = A.LocalPosAttr[2]
			r27 = A.LocalPosAttr[3]
			r24 = fma(r15, r18, r25)
			r25 = fma(r20, r18, r26)
			r18 = A.EmtMat2Attr[1]
			r26 = A.EmtMat2Attr[2]
			r20 = A.EmtMat2Attr[3]
			r15 = A.EmtMat2Attr[4]
			r17 = (r29 * r23)
			r33 = (r28 * r22)
			r34 = fma(r11, 2.0, 0)
			r11 = (r12 * 0)
			r12 = fma(r3, 0.92000001668930054, r14)
			r14 = fma(r3, 0.92000001668930054, r24)
			r24 = fma(r10, 2.0, 0)
			r10 = (r23 * r7)
			r23 = A.EmtMat1Attr[1]
			r35 = A.EmtMat1Attr[2]
			r36 = A.EmtMat1Attr[3]
			r37 = A.EmtMat1Attr[4]
			r38 = fma(r3, 0.92000001668930054, r25)
			r25 = fma(r17, (-2.0), r29)
			r29 = A.EmtMat0Attr[1]
			r17 = A.EmtMat0Attr[2]
			r3 = A.EmtMat0Attr[3]
			r39 = A.EmtMat0Attr[4]
			r40 = (r1 + D[2][4])
			r41 = fma(r33, (-2.0), r22)
			r22 = (r34 * r11)
			r33 = fma(r10, (-2.0), r7)
			r7 = (r24 * r28)
			r28 = (r11 * r21)
			r11 = (r40 * r40)
			r10 = (r4 + (-0.5))
			r4 = fma(r22, (-2.0), r34)
			r22 = (r2 + (-0.5))
			r2 = fma(r7, (-2.0), r24)
			r24 = (r11 * 0)
			r11 = fma(r28, (-2.0), r21)
			r21 = fma(r10, 0, r33)
			r10 = fma(r22, 0, r41)
			r22 = (r5 + (-0.5))
			r5 = (r24 * 0.5)
			r41 = (r5 * (-1))
			r5 = (r24 * 0.5)
			r33 = (r5 * 0)
			r5 = (r24 * 0.5)
			r24 = (r5 * 0)
			r5 = fma(r22, 0, r11)
			r22 = fma(r40, r9, r24)
			r9 = fma(r25, r1, r21)
			r21 = fma(r40, r30, r41)
			r30 = fma(r2, r1, r10)
			r10 = fma(r40, r31, r33)
			r40 = fma(r4, r1, r5)
			r1 = fma(r22, r19, r32)
			r22 = (r6 * r12)
			r6 = fma(r21, r19, r8)
			r21 = cos(r9)
			r8 = (r1 * r18)
			r18 = sin(r9)
			r9 = sin(r40)
			r12 = (r1 * r23)
			r23 = cos(r40)
			r40 = (r1 * r29)
			r1 = cos(r30)
			r29 = fma(r10, r19, r27)
			K[16] = sin(r30)
			r30 = (r14 * r16)
			r14 = fma(r6, r26, r8)
			r26 = (r38 * r13)
			r13 = fma(r6, r35, r12)
			r12 = fma(r6, r17, r40)
			r40 = fma(r29, r20, r14)
			r20 = (r9 * r21)
			r14 = (r18 * r9)
			r17 = (r18 * r23)
			r6 = (r23 * r21)
			r35 = fma(r29, r36, r13)
			r13 = fma(r29, r3, r12)
			K[31] = (r18 * r1)
			K[30] = (r23 * r1)
			r23 = (0.0 - r20)
			K[28] = fma(K[16], r17, r23)
			K[14] = fma(K[16], r6, r14)
			K[15] = fma(K[16], r14, r6)
			r6 = (0.0 - r17)
			K[13] = fma(K[16], r20, r6)
			K[11] = (r9 * r1)
			K[12] = (r21 * r1)
			K[9] = (r40 + r15)
			K[10] = (r35 + r37)
			K[19] = (r13 + r39)
			K[20] = (r22 * D[3][2])
			K[17] = (r30 * D[3][3])
			K[18] = (r26 * D[3][4])
			r26 = (0.0 - K[19])
			r30 = (r26 + W[17][1])
			r26 = (0.0 - K[10])
			r22 = (r26 + W[17][2])
			r26 = (0.0 - K[9])
			r39 = (r26 + W[17][3])
			r26 = (r30 * r30)
			r13 = fma(r22, r22, r26)
			r26 = fma(r39, r39, r13)
			r13 = rsq(r26)
			r26 = (r30 * r13)
			r30 = (r22 * r13)
			r22 = (r39 * r13)
			K[8] = (r26 * (-0.10000000149011612))
			K[29] = (r30 * (-0.10000000149011612))
			K[7] = (r22 * (-0.10000000149011612))
			K[25] = (K[19] + K[8])
			r22 = (0.0 - W[17][1])
			r30 = (K[25] + r22)
			K[21] = (K[10] + K[29])
			r22 = (0.0 - W[17][2])
			r26 = (K[21] + r22)
			r22 = (r30 * r30)
			K[23] = (K[9] + K[7])
			r30 = fma(r26, r26, r22)
			r26 = (0.0 - W[17][3])
			r22 = (K[23] + r26)
			r26 = fma(r22, r22, r30)
			r22 = sqrt(r26)
			r26 = mn(r22, 2)
			K[26] = (r26 * 0.5)
			K[22] = (0.0 - K[25])
			K[24] = (0.0 - K[21])
			K[27] = (0.0 - K[23])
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
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[18] * r7)
			r7 = (K[17] * r8)
			r8 = (K[20] * r6)
			r6 = (0.0 - r7)
			r9 = (K[16] * r6)
			r6 = (K[12] * r7)
			r10 = (K[31] * r7)
			r7 = fma(K[30], r8, r9)
			r9 = fma(K[14], r8, r6)
			r6 = fma(K[28], r8, r10)
			r10 = fma(K[11], r5, r7)
			r7 = fma(K[13], r5, r9)
			r9 = fma(K[15], r5, r6)
			r5 = (r10 * W[12][1])
			r6 = (r10 * W[13][1])
			r8 = fma(r7, W[12][2], r5)
			r5 = (r10 * W[14][1])
			r10 = fma(r7, W[13][2], r6)
			r6 = fma(r9, W[12][3], r8)
			r8 = fma(r7, W[14][2], r5)
			r7 = fma(r9, W[13][3], r10)
			r10 = (r6 + W[12][4])
			r6 = fma(r9, W[14][3], r8)
			r9 = (r7 + W[13][4])
			r7 = (K[19] + r10)
			r10 = (r6 + W[14][4])
			r6 = (K[10] + r9)
			r9 = (r7 + K[8])
			r7 = (K[9] + r10)
			r10 = (r6 + K[29])
			r6 = (K[22] + r9)
			r9 = (r7 + K[7])
			r7 = (K[24] + r10)
			r10 = fma(K[26], r6, K[25])
			r6 = (K[27] + r9)
			r9 = fma(K[26], r7, K[21])
			r7 = (r10 * W[11][1])
			r8 = (r10 * W[10][1])
			r5 = (r10 * W[8][1])
			r11 = (r10 * W[9][1])
			r10 = fma(K[26], r6, K[23])
			r6 = fma(r9, W[11][2], r7)
			r7 = fma(r9, W[10][2], r8)
			r8 = fma(r9, W[8][2], r5)
			r5 = fma(r9, W[9][2], r11)
			r11 = fma(r10, W[11][3], r6)
			r6 = fma(r10, W[10][3], r7)
			r7 = fma(r10, W[8][3], r8)
			r8 = fma(r10, W[9][3], r5)
			r5 = (r11 + W[11][4])
			r11 = (r6 + W[10][4])
			r6 = (r7 + W[8][4])
			r7 = (r8 + W[9][4])
			r2 = r6
			r3 = r7
			r1 = r11
			r4 = r5
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

