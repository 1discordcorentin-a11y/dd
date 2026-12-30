-- oink.industries
-- lua source: lua/zarev/vp/za0061/ew0061_bubble__bubble_s.lua
local H = ...
local abs = H.abs
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43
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
			r4 = A.EmtMat0Attr[1]
			r2 = A.EmtMat0Attr[2]
			r5 = A.EmtMat0Attr[3]
			r6 = A.RandomAttr[1]
			r7 = A.EmtMat1Attr[1]
			r8 = A.EmtMat1Attr[2]
			r9 = A.EmtMat1Attr[3]
			r10 = (r1 + 10)
			r11 = A.EmtMat2Attr[1]
			r12 = A.EmtMat2Attr[2]
			r13 = A.EmtMat2Attr[3]
			r14 = (r1 + 0)
			r15 = (r2 * r2)
			r16 = (r4 * r4)
			r17 = (r6 * 1)
			r18 = (r6 * 0)
			r19 = fma(r8, r8, r15)
			r15 = fma(r7, r7, r16)
			r16 = fma(0.025000000000000001, r10, r17)
			r17 = fma(r14, 0.02, r18)
			r18 = floor(r16)
			r14 = fma(r12, r12, r19)
			r19 = floor(r17)
			r10 = fma(r11, r11, r15)
			r15 = sqrt(r14)
			r20 = (r5 * r5)
			r21 = sqrt(r10)
			r22 = (r16 * 6.28318548)
			r23 = (r17 * 6.28318548)
			r24 = mn(0.0, r6)
			r25 = fma(r9, r9, r20)
			r20 = (0.0 - r18)
			r18 = (r16 + r20)
			r20 = (0.0 - r19)
			r19 = (r17 + r20)
			r17 = A.ScaleAttr[1]
			r20 = cos(r22)
			r22 = (r24 + (-0.0))
			r24 = clamp(r22, 0.0, 1.0)
			r22 = cos(r23)
			r23 = (r15 > 0.0)
			r15 = fma(r13, r13, r25)
			r25 = (r21 > 0.0)
			r21 = sqrt(r15)
			r16 = (r19 >= 0.5)
			r26 = (r16 and 1.0 or 0.0)
			r16 = r14
			r27 = r10
			if r23 then
				r28 = rsq(r14)
				r16 = r28
			end
			r28 = fma(r20, 0.5, 0.5)
			if r25 then
				r20 = rsq(r10)
				r27 = r20
			end
			r20 = fma(r22, 0.5, 0.5)
			r22 = (r21 > 0.0)
			r21 = fma(r19, (-0.20000000298023224), 1.0)
			r19 = (r18 >= 0.5)
			r10 = (r19 and 1.0 or 0.0)
			r19 = fma(r18, (-0.20000000298023224), 1.0)
			r18 = fma(r28, (-0.20000000298023224), 1.0)
			r28 = fma(r20, (-0.20000000298023224), 1.0)
			if r22 then
				r20 = rsq(r15)
				r15 = r20
			else
				r15 = 0
			end
			r20 = fma(r26, (-0.20000000298023224), 0.20000000298023224)
			r26 = fma(r10, (-0.20000000298023224), 0.20000000298023224)
			r10 = (r18 * 1)
			r18 = abs(r21)
			r21 = (r18 + (-0.0))
			r18 = (r24 + r17)
			r17 = (1 * r28)
			r28 = abs(r19)
			r19 = (r28 + (-0.0))
			r28 = (0.0 - r20)
			r20 = (r28 + 1.0)
			r28 = (0.0 - r26)
			r26 = (r28 + 1.0)
			r28 = r17
			r24 = r26
			r14 = r21
			r29 = r19
			r30 = r15
			if r23 then
				r31 = (r16 * r2)
				r32 = r31
			else
				r32 = 0.20000000298023224
			end
			K[27] = r32
			if r23 then
				r32 = (r16 * r12)
				r31 = r32
			else
				r31 = 0.20000000298023224
			end
			K[33] = r31
			if (not r23) then
				K[33] = 0
			end
			r31 = fma(0, r19, r10)
			r19 = fma(0, r21, r17)
			r17 = abs(r20)
			r20 = (r17 + (-0.0))
			r17 = abs(r26)
			r26 = (r17 + (-0.0))
			r17 = r19
			r21 = r31
			if r22 then
				r10 = (r15 * r5)
				r28 = r10
			end
			K[10] = r28
			if r25 then
				r28 = (r27 * r4)
				r24 = r28
			end
			K[24] = r24
			if r25 then
				r24 = (r27 * r7)
				r14 = r24
			end
			K[18] = r14
			if r25 then
				r14 = (r27 * r11)
				r29 = r14
			end
			r14 = fma(0, r20, r19)
			r19 = fma(0, r26, r31)
			K[8] = r29
			if r22 then
				r29 = (r15 * r9)
				r17 = r29
			end
			K[11] = r17
			if r23 then
				r17 = (r16 * r8)
				r21 = r17
			end
			K[31] = r21
			if r22 then
				r21 = (r15 * r13)
				r30 = r21
			end
			K[21] = r30
			if (not r25) then
				K[8] = 0
			end
			if (not r25) then
				K[18] = 0
			end
			if (not r25) then
				K[24] = 0
			end
			if (not r23) then
				K[31] = 0
			end
			if (not r23) then
				K[27] = 0
			end
			if (not r22) then
				K[21] = 0
			end
			if (not r22) then
				K[11] = 0
			end
			if (not r22) then
				K[10] = 0
			end
			r22 = (1.0 / r3)
			r3 = (r1 * r22)
			r22 = A.LocalPosAttr[1]
			r23 = A.LocalPosAttr[2]
			r25 = A.LocalPosAttr[3]
			r30 = A.RandomAttr[2]
			r21 = A.RandomAttr[3]
			r15 = A.EmtMat1Attr[4]
			r17 = A.EmtMat2Attr[4]
			r16 = A.EmtMat0Attr[4]
			r29 = (r4 * r22)
			r4 = (r7 * r22)
			r7 = (r11 * r22)
			r11 = fma(r2, r23, r29)
			r2 = fma(r8, r23, r4)
			r4 = fma(r12, r23, r7)
			r7 = (r6 + r30)
			r23 = fma(r5, r25, r11)
			r11 = (r30 + r21)
			r5 = (r6 + r21)
			r12 = fma(r13, r25, r4)
			r13 = fma(r7, 0.5, (-0.5))
			r7 = fma(r11, 0.5, (-0.5))
			r11 = fma(r5, 0.5, (-0.5))
			r5 = fma(r9, r25, r2)
			r25 = (r21 * 2.0)
			r2 = floor(r25)
			r25 = (r6 * 2.0)
			r9 = floor(r25)
			r25 = (r30 * 2.0)
			r4 = floor(r25)
			r25 = (r3 + 0)
			r8 = (r3 + (-0.20999999344348907))
			r29 = (r2 < 0.0)
			r22 = (r29 and 1.0 or 0.0)
			r29 = (r13 * 0.01745329238474369)
			r13 = (r2 > 0.0)
			r2 = (r13 and 1.0 or 0.0)
			r13 = (r7 * 0.01745329238474369)
			r7 = (r9 < 0.0)
			r31 = (r7 and 1.0 or 0.0)
			r7 = fma(5.2999999329447753, r25, 0.34999999403953552)
			r26 = (r9 > 0.0)
			r9 = (r26 and 1.0 or 0.0)
			r26 = fma(5.2999999329447753, r25, 0.34999999403953552)
			r20 = fma(5.2999999329447753, r25, 0.34999999403953552)
			r25 = (0.0 - r22)
			r22 = (r25 + r2)
			r2 = (r3 + (-0.5))
			r25 = fma((-0.31034452460184225), r8, 1.059999942779541)
			r27 = (0.0 - r31)
			r31 = (r27 + r9)
			r9 = (r3 + (-0.10000000149011612))
			r27 = fma((-0.31034452460184225), r8, 1.059999942779541)
			r24 = fma(r2, (-1), 0.97000002861022949)
			r28 = fma(r2, (-1), 0.97000002861022949)
			r10 = fma(r2, (-1), 0.97000002861022949)
			r2 = (r4 < 0.0)
			r32 = (r2 and 1.0 or 0.0)
			r2 = fma(1.636363279228342, r9, 0.87999999523162842)
			r33 = fma(1.636363279228342, r9, 0.87999999523162842)
			r34 = fma(1.636363279228342, r9, 0.87999999523162842)
			r9 = fma((-0.31034452460184225), r8, 1.059999942779541)
			r8 = (r31 * 1)
			r31 = (r4 > 0.0)
			r4 = (r31 and 1.0 or 0.0)
			r31 = (r3 + (-0.75))
			r35 = fma(r29, 2.0, 0.052359879016876221)
			r29 = fma(r13, 2.0, 0.052359879016876221)
			r13 = A.InitRotateAttr[1]
			r36 = A.InitRotateAttr[2]
			r37 = A.InitRotateAttr[3]
			r38 = (r11 * 0.01745329238474369)
			r11 = (r3 >= 0)
			r39 = (r11 and 1.0 or 0.0)
			r11 = (0.0 - r32)
			r32 = (r11 + r4)
			r4 = fma(r31, (-1.4800001382827759), 0.72000002861022949)
			r11 = fma(r31, (-1.4800001382827759), 0.72000002861022949)
			r40 = fma(r31, (-1.4800001382827759), 0.72000002861022949)
			r31 = (r3 >= 0.10000000149011612)
			r41 = (r31 and 1.0 or 0.0)
			r31 = fma(r38, 2.0, 0.052359879016876221)
			r38 = fma(r39, (-0.34999999403953552), 0.34999999403953552)
			r42 = fma(r39, (-0.34999999403953552), 0.34999999403953552)
			r43 = fma(r39, (-0.34999999403953552), 0.34999999403953552)
			K[15] = (r5 + r15)
			r15 = (0.0 - r39)
			r5 = fma(r41, r15, r39)
			K[19] = (r12 + r17)
			r12 = (r3 >= 0.20999999344348907)
			r17 = (r12 and 1.0 or 0.0)
			K[22] = (r23 + r16)
			r23 = (r3 >= 0.5)
			r16 = (r23 and 1.0 or 0.0)
			r23 = fma(r26, r5, r42)
			r26 = fma(r7, r5, r43)
			r43 = (0.0 - r17)
			r7 = fma(r41, r43, r41)
			r41 = fma(r20, r5, r38)
			r20 = (r22 * 1)
			r22 = (r31 * r8)
			r5 = (r8 * r37)
			r8 = fma(r33, r7, r23)
			r23 = (0.0 - r16)
			r33 = fma(r17, r23, r17)
			r17 = (r3 >= 0.75)
			r23 = (r17 and 1.0 or 0.0)
			r17 = fma(r2, r7, r26)
			r26 = (r3 >= 1)
			r3 = (r26 and 1.0 or 0.0)
			r26 = fma(r34, r7, r41)
			r7 = (r32 * 1)
			r32 = fma(r27, r33, r8)
			r8 = (0.0 - r23)
			r27 = fma(r16, r8, r16)
			r16 = A.ScaleAttr[2]
			r8 = fma(r25, r33, r17)
			r25 = (r29 * r20)
			r17 = (r20 * r36)
			r20 = (0.0 - r3)
			r41 = fma(r23, r20, r23)
			r23 = fma(r9, r33, r26)
			r33 = fma(r28, r27, r32)
			r28 = fma(r5, (-2.0), r37)
			r5 = (r35 * r7)
			r37 = fma(r17, (-2.0), r36)
			r17 = (r21 + (-0.5))
			r21 = (0.0 - W[17][1])
			r36 = (K[22] + r21)
			r21 = (r7 * r13)
			r7 = fma(r11, r41, r33)
			r33 = fma(r24, r27, r8)
			r24 = fma(r25, (-2.0), r29)
			r25 = fma(r17, 6.2831854820251465, r28)
			r28 = (r36 * r36)
			r36 = fma(r21, (-2.0), r13)
			r13 = A.ScaleAttr[3]
			r21 = (r6 + (-0.5))
			r6 = (r30 + (-0.5))
			r30 = fma(r3, 0.34999999403953552, r7)
			r7 = fma(r4, r41, r33)
			r33 = fma(r22, (-2.0), r31)
			r22 = fma(r5, (-2.0), r35)
			r5 = fma(r21, 6.2831854820251465, r36)
			r36 = fma(r6, 6.2831854820251465, r37)
			r6 = (r30 * r16)
			r16 = fma(r10, r27, r23)
			r10 = fma(r3, 0.34999999403953552, r7)
			r7 = (0.0 - W[17][2])
			r23 = (K[15] + r7)
			r7 = fma(r33, r1, r25)
			r25 = fma(r22, r1, r5)
			r5 = fma(r24, r1, r36)
			r36 = (r14 * r6)
			r14 = fma(r40, r41, r16)
			r41 = (r18 * r10)
			r18 = fma(r23, r23, r28)
			r23 = (0.0 - W[17][3])
			r28 = (K[19] + r23)
			r23 = cos(r7)
			K[36] = (r36 * D[3][3])
			r36 = sin(r7)
			r7 = cos(r25)
			r10 = fma(r3, 0.34999999403953552, r14)
			r14 = sin(r25)
			r25 = (r19 * r41)
			r41 = cos(r5)
			r19 = fma(r28, r28, r18)
			r18 = sin(r5)
			r5 = sqrt(r19)
			r19 = (r10 * r13)
			K[14] = (r25 * D[3][2])
			K[17] = (r23 * r7)
			K[16] = (r19 * D[3][4])
			r19 = (r7 * r41)
			r25 = (r14 * r18)
			K[20] = (r23 * r41)
			K[23] = (0.0 - r36)
			r10 = (r7 * r18)
			r7 = (r14 * r41)
			K[35] = (r23 * r14)
			K[29] = (r23 * r18)
			K[28] = fma(r36, r19, r25)
			r23 = (0.0 - r10)
			K[32] = fma(r36, r7, r23)
			r23 = (0.0 - r7)
			K[34] = fma(r36, r10, r23)
			K[7] = fma(r36, r25, r19)
			K[30] = (r5 > 3)
			K[12] = r5
			r25 = mn(r5, 3)
			if K[30] then
				r19 = mx(r5, 40)
				K[12] = r19
			end
			K[9] = (r25 * 0.33333333333333331)
			K[13] = (0.0 - K[22])
			K[25] = (0.0 - K[15])
			K[26] = (0.0 - K[19])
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
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[36] * r5)
			r5 = (K[14] * r8)
			r8 = (r6 * K[23])
			r9 = (K[16] * r7)
			r7 = (r6 * K[17])
			r10 = fma(r5, K[20], r8)
			r8 = (r6 * K[35])
			r11 = (0.0 * r6)
			r6 = fma(r5, K[28], r7)
			r7 = fma(K[29], r9, r10)
			r10 = fma(r5, K[32], r8)
			r8 = fma(0.0, r5, r11)
			r11 = fma(K[34], r9, r6)
			r6 = (0.0 + r7)
			r7 = fma(K[7], r9, r10)
			r10 = fma(0.0, r9, r8)
			r9 = (0.0 + r11)
			r11 = (r6 * K[24])
			r8 = (r6 * K[8])
			r5 = (r6 * K[18])
			r12 = (0.0 + r7)
			r7 = (r10 + 1.0)
			r10 = fma(r9, K[27], r11)
			r11 = fma(r9, K[33], r8)
			r8 = fma(r9, K[31], r5)
			r5 = r6
			r6 = r7
			if K[30] then
				r5 = 40
			end
			r9 = r5
			if K[30] then
				r13 = (1.0 / r5)
				r9 = r13
			end
			r13 = fma(r12, K[10], r10)
			r10 = fma(r12, K[11], r8)
			r8 = fma(r12, K[21], r11)
			r12 = fma(K[22], r7, r13)
			r13 = fma(K[15], r7, r10)
			r10 = fma(K[19], r7, r8)
			r7 = (K[13] + r12)
			if K[30] then
				r12 = (K[12] * r9)
				r6 = r12
			end
			r12 = (K[25] + r13)
			r13 = (K[26] + r10)
			r10 = fma(K[9], r7, K[22])
			r9 = r10
			if K[30] then
				r10 = fma(r7, r6, K[22])
				r9 = r10
			end
			r10 = fma(K[9], r12, K[15])
			r7 = f2i(r10)
			if K[30] then
				r10 = fma(r12, r6, K[15])
				r7 = f2i(r10)
			end
			r10 = fma(K[9], r13, K[19])
			r12 = f2i(r10)
			if K[30] then
				r10 = fma(r13, r6, K[19])
				r12 = f2i(r10)
			end
			r10 = (r9 * W[0][1])
			r6 = (r9 * W[2][1])
			r13 = (r9 * W[1][1])
			r8 = fma(i2f(r7), W[0][2], r10)
			r10 = fma(i2f(r7), W[2][2], r6)
			r6 = fma(i2f(r7), W[1][2], r13)
			r13 = fma(i2f(r12), W[0][3], r8)
			r8 = fma(i2f(r12), W[2][3], r10)
			r10 = fma(i2f(r12), W[1][3], r6)
			r6 = (r9 * W[3][1])
			r11 = (r13 + W[0][4])
			r13 = (r8 + W[2][4])
			r8 = (r10 + W[1][4])
			r10 = fma(i2f(r7), W[3][2], r6)
			r6 = (r11 * W[7][1])
			r5 = (r13 + 0.30000001192092896)
			r13 = fma(i2f(r12), W[3][3], r10)
			r10 = fma(r8, W[7][2], r6)
			r6 = (r11 * W[6][1])
			r11 = (r13 + W[3][4])
			r13 = fma(r5, W[7][3], r10)
			r10 = fma(r8, W[6][2], r6)
			r8 = (r9 * W[11][1])
			r6 = fma(r11, W[7][4], r13)
			r13 = (r9 * W[9][1])
			r14 = (1.0 / r6)
			r6 = fma(r5, W[6][3], r10)
			r5 = fma(i2f(r7), W[11][2], r8)
			r8 = (r9 * W[8][1])
			r9 = fma(i2f(r7), W[9][2], r13)
			r13 = fma(r11, W[6][4], r6)
			r11 = fma(i2f(r12), W[11][3], r5)
			r5 = fma(i2f(r7), W[8][2], r8)
			r8 = fma(i2f(r12), W[9][3], r9)
			r9 = (r13 * r14)
			r14 = (r11 + W[11][4])
			r11 = fma(i2f(r12), W[8][3], r5)
			r5 = (r8 + W[9][4])
			r8 = (r14 * r9)
			r9 = (r11 + W[8][4])
			r2 = r9
			r3 = r5
			r1 = r8
			r4 = r14
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

