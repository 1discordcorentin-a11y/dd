-- oink.industries
-- lua source: lua/zarev/vp/za0412/ew0412_end__edge_aura.lua
local H = ...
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
			r9 = (r2 * 2.0)
			r11 = floor(r9)
			r9 = (r4 * 2.0)
			r12 = floor(r9)
			r9 = (r1 + D[2][4])
			r13 = (r11 > 0.0)
			r14 = (r13 and 1.0 or 0.0)
			r13 = (r8 * 0)
			r8 = (r5 * 2.0)
			r15 = floor(r8)
			r8 = (r12 > 0.0)
			r16 = (r8 and 1.0 or 0.0)
			r8 = (r3 + 0)
			r17 = (r3 + (-0.11999999731779099))
			r18 = (r3 + (-0.27000001072883606))
			r19 = fma(r8, 2.3333331470688141, 1)
			r20 = fma(r8, 2.3333331470688141, 1)
			r21 = fma(r8, 2.3333331470688141, 1)
			r8 = (r15 > 0.0)
			r22 = (r8 and 1.0 or 0.0)
			r8 = fma(r18, 0.24000027656558473, 1.3999999761581421)
			r23 = (r15 < 0.0)
			r15 = (r23 and 1.0 or 0.0)
			r23 = (r3 + (-0.51999998092651367))
			r24 = fma(r18, 0.24000027656558473, 1.3999999761581421)
			r25 = fma(r18, 0.24000027656558473, 1.3999999761581421)
			r18 = (r12 < 0.0)
			r12 = (r18 and 1.0 or 0.0)
			r18 = fma(0.79999996026357378, r17, 1.2799999713897705)
			r26 = (0.0 - r15)
			r15 = (r22 + r26)
			r26 = fma(0.79999996026357378, r17, 1.2799999713897705)
			r22 = fma(0.79999996026357378, r17, 1.2799999713897705)
			r17 = fma(r23, 0.083333250549107771, 1.4600000381469727)
			r27 = fma(r23, 0.083333250549107771, 1.4600000381469727)
			r28 = fma(r23, 0.083333250549107771, 1.4600000381469727)
			r23 = (r11 < 0.0)
			r11 = (r23 and 1.0 or 0.0)
			r23 = (r3 >= 0)
			r29 = (r23 and 1.0 or 0.0)
			r23 = (r3 >= 0.11999999731779099)
			r30 = (r23 and 1.0 or 0.0)
			r23 = (0.0 - r12)
			r12 = (r16 + r23)
			r16 = (0.0 - r11)
			r11 = (r14 + r16)
			r16 = A.ScaleAttr[4]
			r14 = fma(r29, (-1), 1)
			r23 = fma(r29, (-1), 1)
			r31 = fma(r29, (-1), 1)
			r32 = (0.0 - r29)
			r33 = fma(r30, r32, r29)
			r32 = A.LocalVecAttr[1]
			r29 = A.LocalVecAttr[2]
			r34 = A.LocalVecAttr[3]
			r35 = (r10 * 0)
			r10 = (r7 * 0)
			r7 = A.LocalPosAttr[1]
			r36 = A.LocalPosAttr[2]
			r37 = A.LocalPosAttr[3]
			r38 = (r9 * r9)
			r39 = fma(r21, r33, r23)
			r23 = fma(r35, 2.0, 0)
			r35 = fma(r10, 2.0, 0)
			r10 = fma(r13, 2.0, 0)
			r13 = fma(r19, r33, r31)
			r19 = (r38 * 0)
			r38 = fma(r20, r33, r14)
			r33 = (r15 * 0)
			r15 = (r3 >= 0.27000001072883606)
			r14 = (r15 and 1.0 or 0.0)
			r15 = (r11 * 0)
			r11 = (r3 >= 0.51999998092651367)
			r20 = (r11 and 1.0 or 0.0)
			r11 = (r19 * 0.5)
			r31 = (r11 * 0)
			r11 = (r19 * 0.5)
			r21 = (r11 * (-1))
			r11 = (0.0 - r14)
			r40 = fma(r30, r11, r30)
			r30 = (r19 * 0.5)
			r19 = (r30 * 0)
			r30 = fma(r9, r32, r31)
			r31 = fma(r9, r29, r21)
			r21 = fma(r18, r40, r13)
			r13 = A.InitRotateAttr[1]
			r18 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r32 = (r23 * r33)
			r11 = (r12 * 0)
			r12 = fma(r22, r40, r39)
			r22 = fma(r30, r16, r7)
			r7 = fma(r9, r34, r19)
			r19 = fma(r31, r16, r36)
			r36 = fma(r32, (-2.0), r23)
			r23 = (r10 * r11)
			r32 = (0.0 - r20)
			r31 = fma(r14, r32, r14)
			r14 = (r22 * D[4][1])
			r32 = fma(r7, r16, r37)
			r37 = A.ScaleAttr[2]
			r16 = (r22 * D[5][1])
			r7 = (r3 >= 1)
			r3 = (r7 and 1.0 or 0.0)
			r7 = fma(r26, r40, r38)
			r38 = fma(r8, r31, r21)
			r21 = fma(r19, D[4][2], r14)
			r14 = (r22 * D[6][1])
			r22 = fma(r19, D[5][2], r16)
			r16 = (r35 * r15)
			r8 = fma(r24, r31, r7)
			r24 = fma(r25, r31, r12)
			r25 = fma(r32, D[4][3], r21)
			r21 = fma(r19, D[6][2], r14)
			r19 = fma(r32, D[5][3], r22)
			r22 = (r11 * r29)
			r11 = (r33 * r13)
			r33 = fma(r16, (-2.0), r35)
			r35 = A.ScaleAttr[3]
			K[22] = (r25 + D[4][4])
			r25 = fma(r32, D[6][3], r21)
			K[20] = (r19 + D[5][4])
			r19 = fma(r22, (-2.0), r29)
			r29 = (0.0 - r3)
			r22 = fma(r20, r29, r20)
			r20 = fma(r11, (-2.0), r13)
			r13 = (0.0 - K[22])
			r11 = (r13 + W[17][1])
			K[18] = (r25 + D[6][4])
			r25 = (0.0 - K[20])
			r13 = (r25 + W[17][2])
			r25 = (r2 + (-0.5))
			r2 = fma(r17, r22, r38)
			r38 = (r15 * r18)
			r15 = (r11 * r11)
			r17 = (0.0 - K[18])
			r29 = (r17 + W[17][3])
			r17 = fma(r27, r22, r8)
			r8 = fma(r25, 0, r19)
			r25 = fma(r3, 1.5, r2)
			r2 = fma(r38, (-2.0), r18)
			r18 = fma(r13, r13, r15)
			r15 = (r5 + (-0.5))
			r5 = (r4 + (-0.5))
			r4 = fma(r28, r22, r24)
			r22 = (r6 * r25)
			r25 = fma(r23, (-2.0), r10)
			r23 = fma(r29, r29, r18)
			r18 = fma(r15, 0, r2)
			r2 = rsq(r23)
			r15 = fma(r5, 0, r20)
			r5 = sqrt(r23)
			r23 = fma(r3, 1.5, r17)
			r17 = fma(r3, 1.5, r4)
			r3 = fma(r25, r1, r8)
			K[12] = (r22 * D[3][2])
			r22 = fma(r33, r1, r18)
			r18 = fma(r36, r1, r15)
			r15 = (r23 * r37)
			r37 = (r17 * r35)
			K[17] = (r29 * r2)
			r29 = sin(r22)
			K[25] = (r11 * r2)
			r11 = cos(r22)
			K[23] = (r13 * r2)
			K[16] = (r15 * D[3][3])
			r15 = cos(r3)
			K[26] = (r37 * D[3][4])
			r37 = cos(r18)
			r2 = (0.0 - W[1][2])
			r13 = (K[17] * r2)
			r2 = sin(r18)
			r18 = (0.0 - W[1][3])
			r22 = (K[25] * r18)
			r18 = (0.0 - W[1][1])
			r35 = (K[23] * r18)
			r18 = (0.0 - W[1][3])
			r17 = (0.0 - r13)
			r13 = fma(K[23], r18, r17)
			r17 = (0.0 - W[1][1])
			r18 = (0.0 - r22)
			r22 = fma(K[17], r17, r18)
			K[11] = sin(r3)
			r3 = (0.0 - W[1][2])
			r17 = (0.0 - r35)
			r35 = fma(K[25], r3, r17)
			K[9] = (r15 * r11)
			K[10] = (r15 * r29)
			r3 = (r37 * r11)
			r17 = (r13 * r13)
			r18 = (r2 * r11)
			K[19] = (r15 * r37)
			K[13] = (r5 > 0)
			r11 = (r37 * r29)
			r37 = fma(r22, r22, r17)
			K[15] = (r15 * r2)
			r15 = (r29 * r2)
			r2 = (0.0 - r18)
			K[21] = fma(K[11], r11, r2)
			r2 = fma(r35, r35, r37)
			r37 = (0.0 - r11)
			K[32] = fma(K[11], r18, r37)
			r37 = rsq(r2)
			K[7] = fma(K[11], r3, r15)
			K[29] = fma(K[11], r15, r3)
			r15 = r9
			r9 = r5
			if K[13] then
				r15 = 100
			end
			r3 = r15
			if K[13] then
				r2 = (1.0 / r15)
				r3 = r2
			end
			r2 = mn(r5, 0)
			if K[13] then
				r15 = mx(r5, 100)
				r9 = r15
			end
			K[14] = (r22 * r37)
			K[31] = (r35 * r37)
			K[33] = (r13 * r37)
			r37 = (K[17] * K[14])
			r13 = (K[25] * K[31])
			r35 = (K[23] * K[33])
			r22 = (0.0 - r37)
			K[24] = fma(K[23], K[31], r22)
			r22 = (0.0 - r13)
			K[30] = fma(K[17], K[33], r22)
			r22 = (0.0 - r35)
			K[28] = fma(K[25], K[14], r22)
			K[8] = (r2 * (1/0))
			if K[13] then
				K[27] = (r9 * r3)
			end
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[12] * r8)
			r8 = (K[16] * r5)
			r5 = (K[26] * r7)
			r7 = (0.0 - r8)
			r9 = (K[11] * r7)
			r7 = (K[19] * r8)
			r10 = fma(K[9], r6, r9)
			r9 = (K[15] * r8)
			r8 = r5
			r11 = fma(K[7], r6, r7)
			r7 = fma(K[32], r6, r9)
			r6 = fma(K[10], r5, r10)
			r10 = fma(K[21], r5, r11)
			r11 = fma(K[29], r5, r7)
			r7 = (K[33] * r6)
			r5 = (K[14] * r6)
			r9 = (K[31] * r6)
			if K[13] then
				r8 = K[27]
			end
			r6 = fma(K[24], r10, r7)
			r7 = fma(K[30], r10, r5)
			r5 = fma(K[28], r10, r9)
			r10 = fma(K[25], r11, r6)
			r6 = fma(K[23], r11, r7)
			r7 = (0.0 + r10)
			r10 = fma(K[17], r11, r5)
			r11 = (0.0 + r6)
			r6 = fma(r7, K[8], K[22])
			r5 = r6
			if K[13] then
				r6 = fma(r7, r8, K[22])
				r5 = r6
			end
			r6 = (0.0 + r10)
			r10 = fma(K[8], r11, K[20])
			r7 = r10
			if K[13] then
				r10 = fma(r11, r8, K[20])
				r7 = r10
			end
			r10 = (r5 * W[0][1])
			r11 = fma(r6, K[8], K[18])
			r9 = r11
			if K[13] then
				r11 = fma(r6, r8, K[18])
				r9 = r11
			end
			r11 = (r5 * W[2][1])
			r6 = (r5 * W[1][1])
			r8 = fma(r7, W[0][2], r10)
			r10 = fma(r7, W[2][2], r11)
			r11 = fma(r7, W[1][2], r6)
			r6 = fma(r9, W[0][3], r8)
			r8 = (r5 * W[3][1])
			r12 = fma(r9, W[2][3], r10)
			r10 = fma(r9, W[1][3], r11)
			r11 = (r6 + W[0][4])
			r6 = fma(r7, W[3][2], r8)
			r8 = (r12 + W[2][4])
			r12 = (r10 + W[1][4])
			r10 = (r11 * W[7][1])
			r13 = fma(r9, W[3][3], r6)
			r6 = (r8 + 0.20000000298023224)
			r8 = fma(r12, W[7][2], r10)
			r10 = (r11 * W[6][1])
			r11 = (r13 + W[3][4])
			r13 = (r5 * W[11][1])
			r14 = fma(r6, W[7][3], r8)
			r8 = fma(r12, W[6][2], r10)
			r12 = (r5 * W[9][1])
			r10 = (r5 * W[8][1])
			r5 = fma(r11, W[7][4], r14)
			r14 = fma(r6, W[6][3], r8)
			r8 = (1.0 / r5)
			r5 = fma(r7, W[11][2], r13)
			r13 = fma(r7, W[9][2], r12)
			r12 = fma(r7, W[8][2], r10)
			r10 = fma(r11, W[6][4], r14)
			r14 = fma(r9, W[11][3], r5)
			r5 = fma(r9, W[9][3], r13)
			r13 = (r10 * r8)
			r8 = fma(r9, W[8][3], r12)
			r12 = (r14 + W[11][4])
			r14 = (r5 + W[9][4])
			r5 = (r8 + W[8][4])
			r8 = (r13 * r12)
			r3 = r5
			r4 = r14
			r1 = r8
			r2 = r12
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

