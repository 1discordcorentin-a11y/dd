-- oink.industries
-- lua source: lua/zarev/vp/za0408/ew0408_end__core.lua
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
			r2 = A.RandomAttr[1]
			r3 = (r1 + 0)
			r4 = (r1 + 0)
			r5 = (r2 * 0)
			r6 = (r2 * 0)
			r7 = A.ScaleAttr[1]
			r8 = A.ScaleAttr[2]
			r9 = A.ScaleAttr[3]
			r10 = fma(0.050000000000000003, r3, r5)
			r3 = floor(r10)
			r5 = fma(r4, 0.083333333333333329, r6)
			r6 = A.RandomAttr[3]
			r4 = A.RandomAttr[2]
			r11 = (D[9][1] * D[9][1])
			r12 = mn(0.0, r2)
			r13 = (D[8][1] * D[8][1])
			r14 = (D[10][1] * D[10][1])
			r15 = fma(D[9][2], D[9][2], r11)
			r11 = fma(D[8][2], D[8][2], r13)
			r13 = fma(D[10][2], D[10][2], r14)
			r14 = (r12 + (-0.0))
			r12 = clamp(r14, 0.0, 1.0)
			r14 = fma(D[9][3], D[9][3], r15)
			r15 = (r9 * 1)
			r9 = (r8 * 1)
			r8 = (r12 + r7)
			r12 = (r6 * 2.0)
			K[12] = fma(D[10][3], D[10][3], r13)
			r13 = floor(r12)
			r12 = (r2 * 2.0)
			r7 = floor(r12)
			r12 = (r4 * 2.0)
			r16 = floor(r12)
			K[11] = (r15 * D[3][4])
			r15 = fma(D[8][3], D[8][3], r11)
			r11 = (0.0 - r3)
			r3 = (r10 + r11)
			r11 = (r13 < 0.0)
			r12 = (r11 and 1.0 or 0.0)
			r11 = (r13 > 0.0)
			r13 = (r11 and 1.0 or 0.0)
			r11 = (r7 < 0.0)
			r17 = (r11 and 1.0 or 0.0)
			r11 = (r2 + r4)
			r18 = (r7 > 0.0)
			r7 = (r18 and 1.0 or 0.0)
			r18 = (r2 + r6)
			r19 = (0.0 - r12)
			r12 = (r19 + r13)
			r19 = r15
			r13 = (r16 < 0.0)
			r20 = (r13 and 1.0 or 0.0)
			r13 = (0.0 - r17)
			r17 = (r13 + r7)
			r7 = floor(r5)
			r13 = (r16 > 0.0)
			r16 = (r13 and 1.0 or 0.0)
			r13 = fma(r18, 0.5, (-0.5))
			r18 = fma(r11, 0.5, (-0.5))
			r11 = (r10 * 6.28318548)
			r10 = (0.0 - r20)
			r20 = (r10 + r16)
			r16 = (r4 + r6)
			r10 = (r13 * 0)
			r13 = sqrt(r14)
			r21 = (r18 * 0)
			r18 = sqrt(r15)
			r22 = (r12 * 0)
			r12 = (0.0 - r7)
			r7 = (r5 + r12)
			r12 = (r5 * 6.28318548)
			r5 = fma(r16, 0.5, (-0.5))
			r16 = fma(r10, 2.0, 0)
			r10 = (r20 * 0)
			r20 = fma(r21, 2.0, 0)
			r21 = cos(r11)
			r11 = A.InitRotateAttr[1]
			r23 = A.InitRotateAttr[2]
			r24 = A.InitRotateAttr[3]
			r25 = (r5 * 0)
			r5 = cos(r12)
			K[14] = (r18 > 0.0)
			r18 = (r7 >= 0.5)
			r12 = (r18 and 1.0 or 0.0)
			r18 = (r17 * 0)
			r17 = fma(r25, 2.0, 0.087266460061073303)
			K[30] = (r13 > 0.0)
			r13 = fma(r21, 0.5, 0.5)
			r21 = (r3 >= 0.5)
			r25 = (r21 and 1.0 or 0.0)
			r21 = (r20 * r10)
			r26 = fma(r12, (-0.20000000298023224), 0.20000000298023224)
			r12 = fma(r5, 0.5, 0.5)
			r5 = A.ScaleAttr[4]
			r27 = (r17 * r22)
			r28 = fma(r25, 0, 0)
			r25 = fma(r7, (-0.20000000298023224), 1.0)
			r7 = fma(r3, 0, 1.0)
			r3 = fma(r12, (-0.20000000298023224), 1.0)
			r12 = fma(r13, 0, 1.0)
			r13 = fma(r21, (-2.0), r20)
			r20 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r29 = A.LocalVecAttr[3]
			r30 = fma(r27, (-2.0), r17)
			r27 = A.LocalPosAttr[1]
			r17 = A.LocalPosAttr[2]
			r31 = A.LocalPosAttr[3]
			r32 = (r1 + D[2][4])
			r33 = (r10 * r11)
			r10 = (r16 * r18)
			r34 = (r18 * r24)
			r18 = (r22 * r23)
			r22 = (r32 * r32)
			r35 = (r3 * 1)
			r3 = fma(r10, (-2.0), r16)
			r16 = fma(r33, (-2.0), r11)
			r11 = (r12 * 1)
			r12 = (r22 * 0)
			r22 = fma(r18, (-2.0), r23)
			r18 = fma(r34, (-2.0), r24)
			r34 = (r2 + (-0.5))
			r2 = (r6 + (-0.5))
			r6 = (r4 + (-0.5))
			r4 = (r12 * 0.5)
			r24 = (r4 * (-1))
			r4 = (r12 * 0.5)
			r23 = (r4 * 0)
			r4 = (r12 * 0.5)
			r12 = (r4 * 0)
			r4 = abs(r25)
			r25 = (r4 + (-0.0))
			r4 = (0.0 - r26)
			r26 = (r4 + 1.0)
			r4 = fma(r34, 0, r16)
			r34 = fma(r2, 0, r18)
			r2 = fma(r6, 0, r22)
			r6 = abs(r7)
			r7 = (r6 + (-0.0))
			r6 = (0.0 - r28)
			r28 = (r6 + 1.0)
			r6 = fma(r32, r20, r12)
			r12 = fma(r32, r21, r24)
			r21 = fma(r32, r29, r23)
			r23 = fma(0, r25, r35)
			r25 = abs(r26)
			r26 = (r25 + (-0.0))
			r25 = fma(r13, r1, r4)
			r4 = fma(r3, r1, r34)
			r3 = fma(r30, r1, r2)
			r1 = fma(0, r7, r11)
			r11 = abs(r28)
			r28 = (r11 + (-0.0))
			r11 = fma(r6, r5, r27)
			r6 = fma(r12, r5, r17)
			r12 = sqrt(K[12])
			r17 = fma(r21, r5, r31)
			r5 = fma(0, r26, r23)
			r26 = fma(0, r28, r1)
			r1 = cos(r4)
			r28 = (r8 * 1)
			r8 = sin(r25)
			r23 = cos(r25)
			r21 = (r11 * D[6][1])
			r31 = r25
			if K[14] then
				r25 = rsq(r15)
				r31 = r25
			end
			r25 = (r11 * D[4][1])
			r15 = sin(r3)
			r27 = (r26 * r9)
			r26 = cos(r3)
			r3 = (r11 * D[5][1])
			r11 = sin(r4)
			if (not K[14]) then
				r19 = 0
			end
			K[15] = (r12 > 0.0)
			r12 = (r5 * r28)
			r28 = fma(r6, D[6][2], r21)
			r21 = fma(r6, D[4][2], r25)
			K[25] = (r27 * D[3][3])
			r27 = fma(r6, D[5][2], r3)
			K[23] = (r1 * r8)
			K[20] = (r1 * r23)
			K[21] = (r12 * D[3][2])
			r12 = (r8 * r15)
			K[19] = (r1 * r15)
			r6 = (r15 * r23)
			r15 = (r8 * r26)
			r8 = (r23 * r26)
			r23 = fma(r17, D[6][3], r28)
			r28 = fma(r17, D[4][3], r21)
			K[26] = (r1 * r26)
			r1 = (0.0 - r6)
			K[28] = fma(r11, r15, r1)
			K[29] = fma(r11, r8, r12)
			r1 = (0.0 - r15)
			K[13] = fma(r11, r6, r1)
			K[10] = fma(r11, r12, r8)
			K[16] = (0.0 - r11)
			r11 = K[19]
			K[22] = r19
			if K[30] then
				K[18] = rsq(r14)
			end
			if K[15] then
				K[8] = rsq(K[12])
			end
			if K[14] then
				K[9] = (r31 * D[9][1])
			end
			if K[14] then
				r14 = (r31 * D[8][1])
				r11 = r14
			end
			K[24] = r11
			if (not K[14]) then
				K[24] = 0
			end
			if K[14] then
				r11 = (r31 * D[10][1])
				K[22] = r11
			end
			K[27] = (r28 + D[4][4])
			r28 = fma(r17, D[5][3], r27)
			K[7] = (r28 + D[5][4])
			K[17] = (r23 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = K[12]
			r9 = (K[11] * r7)
			r7 = nx
			r10 = ny
			r11 = (K[25] * r5)
			r5 = (K[21] * r8)
			r8 = (r11 * K[16])
			r12 = (K[23] * r10)
			r10 = (r11 * K[23])
			r13 = (r11 * K[20])
			r14 = (0.0 * r11)
			r11 = fma(r5, K[26], r8)
			r15 = r8
			r8 = r10
			r16 = r11
			if K[30] then
				r15 = K[18]
			end
			r17 = fma(K[28], r7, r12)
			r12 = fma(r5, K[28], r10)
			r10 = fma(r5, K[29], r13)
			r13 = fma(0.0, r5, r14)
			r5 = fma(K[19], r9, r11)
			r11 = r17
			r17 = r12
			r14 = r15
			if K[15] then
				r11 = K[8]
			end
			r7 = fma(K[10], r9, r12)
			if K[14] then
				r17 = K[9]
			end
			r12 = r17
			if (not K[14]) then
				r12 = 0
			end
			r17 = r12
			r18 = fma(K[13], r9, r10)
			r10 = (0.0 + r5)
			if K[30] then
				r5 = (r15 * D[9][2])
				r8 = r5
			end
			r5 = r8
			if (not K[30]) then
				r5 = 0
			end
			r8 = r5
			if K[30] then
				r19 = (r15 * D[10][2])
				r16 = r19
			end
			r19 = r16
			if K[30] then
				r16 = (r15 * D[8][2])
				r14 = r16
			end
			r16 = r14
			if (not K[30]) then
				r16 = 0
			end
			r14 = (0.0 + r18)
			r18 = (r10 * K[24])
			r15 = (r10 * r12)
			r12 = fma(0.0, r9, r13)
			r9 = fma(r14, r16, r18)
			if K[15] then
				r16 = (r11 * D[8][3])
				r6 = r16
			end
			r16 = r6
			if (not K[15]) then
				r16 = 0
			end
			r6 = (0.0 + r7)
			if (not K[30]) then
				r19 = 0
			end
			r7 = fma(r14, r5, r15)
			r15 = (r10 * K[22])
			if K[15] then
				r10 = (r11 * D[9][3])
				r17 = r10
			end
			r10 = r17
			if K[15] then
				r17 = (r11 * D[10][3])
				r8 = r17
			end
			r17 = r8
			if (not K[15]) then
				r10 = 0
			end
			r8 = (r12 + 1.0)
			r12 = fma(r6, r16, r9)
			r9 = fma(r14, r19, r15)
			if (not K[15]) then
				r17 = 0
			end
			r15 = fma(r6, r10, r7)
			r10 = fma(K[27], r8, r12)
			r12 = fma(r6, r17, r9)
			r9 = fma(K[7], r8, r15)
			r15 = (r10 * W[9][1])
			r17 = (r10 * W[11][1])
			r6 = (r10 * W[10][1])
			r7 = (r10 * W[8][1])
			r10 = fma(K[17], r8, r12)
			r8 = fma(r9, W[9][2], r15)
			r15 = fma(r9, W[11][2], r17)
			r17 = fma(r9, W[10][2], r6)
			r6 = fma(r9, W[8][2], r7)
			r7 = fma(r10, W[9][3], r8)
			r8 = fma(r10, W[11][3], r15)
			r15 = fma(r10, W[10][3], r17)
			r17 = fma(r10, W[8][3], r6)
			r10 = (r7 + W[9][4])
			r7 = (r8 + W[11][4])
			r8 = (r15 + W[10][4])
			r15 = (r17 + W[8][4])
			r4 = r15
			r3 = r10
			r1 = r8
			r2 = r7
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

