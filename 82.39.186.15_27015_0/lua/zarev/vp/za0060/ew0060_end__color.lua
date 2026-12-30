-- oink.industries
-- lua source: lua/zarev/vp/za0060/ew0060_end__color.lua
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
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35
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
			r3 = W[18][2]
		else
			r3 = 0
		end
		if K[5] then
			r2 = (r3 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[6]) then
		else
			r2 = A.ScaleAttr[1]
			r3 = A.ScaleAttr[2]
			r4 = A.ScaleAttr[3]
			r5 = (r1 + 0)
			r6 = A.RandomAttr[1]
			r7 = (r1 + 0)
			r8 = (D[9][1] * D[9][1])
			r9 = fma(D[9][2], D[9][2], r8)
			r8 = (r4 * 1)
			r4 = (r6 * 0)
			r10 = (r6 * 0)
			K[10] = (r8 * D[3][4])
			r8 = mn(0.0, r6)
			r11 = fma(D[9][3], D[9][3], r9)
			r9 = fma(r5, 0.050000000000000003, r4)
			r5 = fma(r7, 0.10000000000000001, r10)
			r10 = A.RandomAttr[3]
			r7 = r11
			r4 = A.RandomAttr[2]
			r12 = (D[8][1] * D[8][1])
			r13 = fma(D[8][2], D[8][2], r12)
			r12 = (D[10][1] * D[10][1])
			r14 = (r6 + r10)
			r15 = fma(D[10][2], D[10][2], r12)
			r12 = fma(D[8][3], D[8][3], r13)
			r13 = (r4 * 2.0)
			r16 = (r4 + r10)
			r17 = floor(r13)
			r13 = fma(r14, 0.5, (-0.5))
			r14 = (r10 * 2.0)
			r18 = floor(r14)
			r14 = fma(r16, 0.5, (-0.5))
			r16 = sqrt(r12)
			r19 = (r8 + (-0.0))
			r8 = clamp(r19, 0.0, 1.0)
			r19 = (r6 * 2.0)
			r20 = floor(r19)
			r19 = (r3 * 1)
			r3 = (r8 + r2)
			r8 = (r17 < 0.0)
			r2 = (r8 and 1.0 or 0.0)
			r8 = (r17 > 0.0)
			r17 = (r8 and 1.0 or 0.0)
			r8 = (r14 * 0)
			r14 = (r18 < 0.0)
			r21 = (r14 and 1.0 or 0.0)
			r14 = (r13 * 0)
			r13 = (r18 > 0.0)
			r18 = (r13 and 1.0 or 0.0)
			r13 = fma(D[10][3], D[10][3], r15)
			r15 = floor(r9)
			r22 = (0.0 - r2)
			r2 = (r22 + r17)
			r22 = (r20 < 0.0)
			r17 = (r22 and 1.0 or 0.0)
			r22 = (0.0 - r21)
			r21 = (r22 + r18)
			r22 = floor(r5)
			r18 = (r20 > 0.0)
			r20 = (r18 and 1.0 or 0.0)
			r18 = (r6 + r4)
			K[21] = (r16 > 0.0)
			r16 = sqrt(r11)
			r23 = (r2 * 0)
			r2 = (0.0 - r17)
			r17 = (r2 + r20)
			r20 = fma(r18, 0.5, (-0.5))
			r18 = (r5 * 6.28318548)
			r2 = (0.0 - r15)
			r15 = (r9 + r2)
			r2 = (r9 * 6.28318548)
			r9 = (0.0 - r22)
			r22 = (r5 + r9)
			r9 = sqrt(r13)
			r5 = (r20 * 0)
			K[14] = (r16 > 0.0)
			r16 = cos(r18)
			r18 = r12
			r20 = r13
			r24 = fma(r5, 2.0, 0)
			r5 = fma(r8, 2.0, 0.087266460061073303)
			r8 = fma(r14, 2.0, 0)
			r14 = (r21 * 0)
			r21 = cos(r2)
			K[27] = (r9 > 0.0)
			r9 = A.InitRotateAttr[1]
			r2 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r26 = (r15 >= 0.5)
			r27 = (r26 and 1.0 or 0.0)
			r26 = (r17 * 0)
			r17 = (r22 >= 0.5)
			r28 = (r17 and 1.0 or 0.0)
			r17 = (r24 * r23)
			r29 = fma(r16, 0.5, 0.5)
			r16 = fma(r27, 0, 0)
			r27 = (r1 + D[2][4])
			r30 = fma(r28, (-0.25), 0.25)
			r28 = (r5 * r14)
			r31 = fma(r21, 0.5, 0.5)
			r21 = A.LocalVecAttr[1]
			r32 = A.LocalVecAttr[2]
			r33 = A.LocalVecAttr[3]
			r34 = fma(r17, (-2.0), r24)
			r24 = fma(r22, (-0.25), 1.0)
			r22 = (r27 * r27)
			r17 = fma(r15, 0, 1.0)
			r15 = fma(r28, (-2.0), r5)
			r5 = (r8 * r26)
			r28 = fma(r29, (-0.25), 1.0)
			r29 = fma(r31, 0, 1.0)
			r31 = (r22 * 0)
			r22 = (r26 * r25)
			r26 = (r23 * r9)
			r23 = (r14 * r2)
			r14 = fma(r5, (-2.0), r8)
			r8 = (r31 * 0.5)
			r5 = (r8 * 0)
			r8 = (r31 * 0.5)
			r35 = (r8 * (-1))
			r8 = fma(r22, (-2.0), r25)
			r25 = fma(r26, (-2.0), r9)
			r26 = fma(r23, (-2.0), r2)
			r23 = (r31 * 0.5)
			r31 = (r23 * 0)
			r23 = (r6 + (-0.5))
			r6 = A.ScaleAttr[4]
			r2 = (r10 + (-0.5))
			r10 = (r4 + (-0.5))
			r4 = (1 * r28)
			if K[21] then
				r28 = rsq(r12)
				r18 = r28
			end
			r28 = abs(r24)
			r24 = (r28 + (-0.0))
			r28 = A.LocalPosAttr[1]
			r12 = A.LocalPosAttr[2]
			r9 = A.LocalPosAttr[3]
			r22 = (0.0 - r30)
			r30 = (r22 + 1.0)
			r22 = r18
			if K[14] then
				r18 = rsq(r11)
				r7 = r18
			end
			r18 = fma(r23, 0, r25)
			if K[27] then
				r23 = rsq(r13)
				r20 = r23
			end
			r23 = fma(r2, 0, r8)
			r8 = fma(r10, 0, r26)
			r26 = (r29 * 1)
			r29 = abs(r17)
			r17 = (r29 + (-0.0))
			r29 = (0.0 - r16)
			r16 = (r29 + 1.0)
			r29 = fma(r27, r21, r5)
			r5 = abs(r30)
			r30 = (r5 + (-0.0))
			r5 = fma(0, r24, r4)
			r4 = fma(r14, r1, r23)
			r14 = fma(r34, r1, r18)
			r34 = fma(r15, r1, r8)
			r1 = fma(0, r17, r26)
			r17 = abs(r16)
			r16 = (r17 + (-0.0))
			r17 = fma(r27, r32, r35)
			r35 = fma(r27, r33, r31)
			r27 = fma(0, r30, r5)
			r30 = (r3 * 1)
			r3 = cos(r4)
			r5 = fma(0, r16, r1)
			r1 = sin(r14)
			r16 = fma(r29, r6, r28)
			r29 = cos(r14)
			r14 = fma(r17, r6, r12)
			r17 = cos(r34)
			r12 = (r27 * r30)
			r27 = sin(r34)
			r34 = (r5 * r19)
			r5 = (r16 * D[4][1])
			r19 = (r16 * D[6][1])
			r30 = (r16 * D[5][1])
			r16 = fma(r35, r6, r9)
			K[29] = (r12 * D[3][2])
			K[26] = (r34 * D[3][3])
			r34 = fma(r14, D[4][2], r5)
			K[24] = sin(r4)
			r4 = fma(r14, D[6][2], r19)
			r19 = fma(r14, D[5][2], r30)
			r30 = r20
			if (not K[21]) then
				r22 = 0
			end
			r14 = (r1 * r17)
			K[34] = (r3 * r17)
			r5 = (r29 * r17)
			K[32] = (r3 * r29)
			r17 = (r29 * r27)
			K[13] = (r3 * r1)
			r29 = (r1 * r27)
			r1 = fma(r16, D[6][3], r4)
			r4 = fma(r16, D[4][3], r34)
			r34 = fma(r16, D[5][3], r19)
			r16 = (0.0 - r17)
			K[35] = fma(K[24], r14, r16)
			K[16] = (r3 * r27)
			K[19] = fma(K[24], r5, r29)
			K[18] = fma(K[24], r29, r5)
			r5 = (0.0 - r14)
			K[28] = fma(K[24], r17, r5)
			K[31] = (0.0 - K[24])
			r17 = K[35]
			r5 = K[19]
			K[20] = r22
			if K[21] then
				r14 = (r22 * D[8][1])
				r17 = r14
			end
			K[30] = r17
			if K[21] then
				K[17] = (r22 * D[10][1])
			end
			if K[14] then
				K[33] = (r7 * D[8][2])
			end
			if K[14] then
				K[23] = (r7 * D[9][2])
			end
			if K[14] then
				r17 = (r7 * D[10][2])
				r5 = r17
			end
			K[36] = (r4 + D[4][4])
			K[7] = r5
			if K[21] then
				r5 = (r22 * D[9][1])
				K[20] = r5
			end
			if (not K[21]) then
				K[30] = 0
			end
			K[9] = (r34 + D[5][4])
			r34 = (K[36] * W[11][1])
			r5 = (K[36] * W[10][1])
			if (not K[14]) then
				K[7] = 0
			end
			r22 = fma(K[9], W[11][2], r34)
			r34 = fma(K[9], W[10][2], r5)
			if K[27] then
				K[15] = (r20 * D[8][3])
			end
			K[25] = (r1 + D[6][4])
			if K[27] then
				K[22] = (r20 * D[9][3])
			end
			r1 = fma(K[25], W[11][3], r22)
			r22 = fma(K[25], W[10][3], r34)
			if K[27] then
				r34 = (r20 * D[10][3])
				r30 = r34
			end
			r34 = (r1 + W[11][4])
			r1 = (r22 + W[10][4])
			K[8] = r30
			if (not K[27]) then
				K[8] = 0
			end
			r30 = fma(0.0, r1, r34)
			r22 = (1.0 / r30)
			r30 = fma(0.0, r34, r1)
			r34 = (r30 * r22)
			r30 = (0.0 - W[18][2])
			r22 = fma(r34, W[18][4], r30)
			r34 = (1.0 / r22)
			r22 = (0.0 - W[18][3])
			r30 = fma(r34, r22, 0)
			r22 = (r30 * 0.10000000000000001)
			r30 = clamp(r22, 0.0, 1.0)
			K[12] = (r30 <= 0.0)
			if (not K[12]) then
			else
				K[11] = (W[18][2] * 5.0)
			end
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = (K[10] * r7)
			r7 = r8
			r9 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = nx
			r10 = ny
			r11 = (K[29] * r9)
			r9 = (K[26] * r5)
			r5 = (0.0 - r10)
			r10 = (K[24] * r5)
			r5 = (r9 * K[31])
			r12 = (r9 * K[32])
			r13 = (r9 * K[13])
			r14 = (0.0 * r9)
			r9 = fma(K[34], r6, r10)
			r6 = fma(r11, K[34], r5)
			r5 = fma(r11, K[19], r12)
			r12 = fma(r11, K[35], r13)
			r13 = fma(0.0, r11, r14)
			r14 = fma(K[16], r8, r6)
			r6 = fma(K[28], r8, r5)
			r5 = fma(K[18], r8, r12)
			r11 = fma(0.0, r8, r13)
			r8 = r9
			r9 = r13
			r13 = r12
			if K[21] then
				r8 = K[17]
			end
			r12 = r8
			if K[14] then
				r7 = K[33]
			end
			r8 = r7
			if K[14] then
				r9 = K[23]
			end
			r7 = r9
			if (not K[21]) then
				r12 = 0
			end
			r9 = (0.0 + r14)
			r14 = r9
			if (not K[14]) then
				r7 = 0
			end
			r10 = (0.0 + r6)
			r6 = (r9 * r12)
			r12 = (r9 * K[20])
			if (not K[14]) then
				r8 = 0
			end
			r15 = (r9 * K[30])
			r9 = fma(r10, K[7], r6)
			r6 = fma(r10, r7, r12)
			if K[27] then
				r13 = K[15]
			end
			r12 = fma(r10, r8, r15)
			r15 = r13
			if (not K[27]) then
				r15 = 0
			end
			r13 = (0.0 + r5)
			if K[27] then
				r14 = K[22]
			end
			r5 = r14
			if (not K[27]) then
				r5 = 0
			end
			r14 = (r11 + 1.0)
			r11 = fma(r13, r15, r12)
			r15 = fma(r13, r5, r6)
			r6 = fma(K[36], r14, r11)
			r11 = fma(r13, K[8], r9)
			r13 = fma(K[9], r14, r15)
			r15 = (r6 * W[9][1])
			r9 = fma(K[25], r14, r11)
			r11 = (r6 * W[8][1])
			r14 = fma(r13, W[9][2], r15)
			r15 = (r6 * W[10][1])
			r5 = fma(r13, W[8][2], r11)
			r11 = fma(r9, W[9][3], r14)
			r14 = (r6 * W[11][1])
			r6 = fma(r13, W[10][2], r15)
			r15 = fma(r9, W[8][3], r5)
			r5 = (r11 + W[9][4])
			r11 = fma(r13, W[11][2], r14)
			r14 = fma(r9, W[10][3], r6)
			r6 = (r15 + W[8][4])
			r15 = fma(r9, W[11][3], r11)
			r11 = (r14 + W[10][4])
			r14 = (r15 + W[11][4])
			r4 = r6
			r3 = r5
			r1 = r11
			r2 = r14
			if (not K[12]) then
			else
				r1 = K[11]
				r3 = 0
				r4 = 0
			end
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

