-- oink.industries
-- lua source: lua/zarev/vp/za0412/ew0412_bullet__edge_aura.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29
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
			r7 = (r3 + 0)
			r8 = (r4 * 2.0)
			r9 = floor(r8)
			r8 = A.ScaleAttr[4]
			r10 = (r5 * 2.0)
			r11 = floor(r10)
			r10 = (r4 + r5)
			r12 = (r5 + r2)
			r13 = (r9 < 0.0)
			r14 = (r13 and 1.0 or 0.0)
			r13 = (r4 + r2)
			r15 = (r9 > 0.0)
			r9 = (r15 and 1.0 or 0.0)
			r15 = (r2 * 2.0)
			r16 = fma(r7, 0, 1)
			r17 = floor(r15)
			r15 = fma(r10, 0.5, (-0.5))
			r10 = (0.0 - r14)
			r14 = (r10 + r9)
			r9 = fma(r7, 0, 1)
			r10 = fma(r12, 0.5, (-0.5))
			r12 = fma(r13, 0.5, (-0.5))
			r13 = A.LocalVecAttr[1]
			r18 = A.LocalVecAttr[2]
			r19 = A.LocalVecAttr[3]
			r20 = fma(r7, 0, 1)
			r7 = A.LocalPosAttr[1]
			r21 = A.LocalPosAttr[2]
			r22 = A.LocalPosAttr[3]
			r23 = (r1 + D[2][4])
			r24 = (r11 < 0.0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = (r17 < 0.0)
			r26 = (r24 and 1.0 or 0.0)
			r24 = (r15 * 0)
			r15 = (r17 > 0.0)
			r17 = (r15 and 1.0 or 0.0)
			r15 = (r23 * r23)
			r27 = (r11 > 0.0)
			r11 = (r27 and 1.0 or 0.0)
			r27 = (r12 * 0)
			r12 = (r10 * 0)
			r10 = (r15 * 0)
			r15 = fma(r24, 2.0, 0)
			r24 = (0.0 - r25)
			r25 = (r24 + r11)
			r11 = fma(r12, 2.0, 0)
			r12 = (0.0 - r26)
			r26 = (r12 + r17)
			r17 = fma(r27, 2.0, 0)
			r27 = (r10 * 0.5)
			r12 = (r27 * 0)
			r27 = (r10 * 0.5)
			r24 = (r27 * (-1))
			r27 = (r10 * 0.5)
			r10 = (r27 * 0)
			r27 = r24
			r28 = fma(r23, r13, r12)
			r13 = (r3 >= 0)
			r12 = (r13 and 1.0 or 0.0)
			r13 = (r3 >= 1)
			r3 = (r13 and 1.0 or 0.0)
			r13 = fma(r23, r18, r24)
			r24 = fma(r28, r8, r7)
			r28 = fma(r12, (-1), 1)
			r7 = fma(r12, (-1), 1)
			r18 = (0.0 - r3)
			r29 = fma(r12, r18, r12)
			r18 = fma(r23, r19, r10)
			r23 = fma(r13, r8, r21)
			r21 = (r24 * D[4][1])
			r13 = fma(r12, (-1), 1)
			r12 = fma(r16, r29, r28)
			r28 = (r24 * D[5][1])
			r16 = fma(r18, r8, r22)
			r22 = A.ScaleAttr[3]
			r8 = (r25 * 0)
			r25 = fma(r23, D[4][2], r21)
			r21 = fma(r9, r29, r13)
			r13 = A.InitRotateAttr[1]
			r9 = A.InitRotateAttr[2]
			r18 = A.InitRotateAttr[3]
			r19 = (r24 * D[6][1])
			r24 = fma(r23, D[5][2], r28)
			r28 = fma(r20, r29, r7)
			r7 = fma(r16, D[4][3], r25)
			r25 = fma(r3, 1, r12)
			r12 = fma(r3, 1, r21)
			r21 = fma(r23, D[6][2], r19)
			r19 = A.ScaleAttr[2]
			r23 = fma(r16, D[5][3], r24)
			r24 = (r26 * 0)
			K[20] = (r7 + D[4][4])
			r7 = (r14 * 0)
			r14 = (r6 * r12)
			r12 = fma(r16, D[6][3], r21)
			K[14] = (r23 + D[5][4])
			r23 = fma(r3, 1, r28)
			r3 = (0.0 - K[20])
			r28 = (r3 + W[17][1])
			r3 = (r17 * r7)
			K[24] = (r12 + D[6][4])
			r12 = (0.0 - K[14])
			r16 = (r12 + W[17][2])
			r12 = (r28 * r28)
			r21 = fma(r3, (-2.0), r17)
			r3 = (r7 * r18)
			r7 = (0.0 - K[24])
			r17 = (r7 + W[17][3])
			r7 = (r8 * r13)
			r6 = (r24 * r9)
			r26 = fma(r16, r16, r12)
			r12 = (r11 * r24)
			r24 = fma(r3, (-2.0), r18)
			r3 = (r2 + (-0.5))
			r2 = fma(r7, (-2.0), r13)
			r13 = fma(r6, (-2.0), r9)
			r6 = fma(r17, r17, r26)
			r26 = (r4 + (-0.5))
			r4 = rsq(r6)
			r9 = (r15 * r8)
			r8 = sqrt(r6)
			r6 = (r5 + (-0.5))
			r5 = fma(r12, (-2.0), r11)
			r11 = fma(r3, 0, r24)
			r24 = (r25 * r19)
			r19 = fma(r26, 0, r2)
			r26 = fma(r9, (-2.0), r15)
			r9 = fma(r6, 0, r13)
			K[33] = (r14 * D[3][2])
			r14 = fma(r21, r1, r11)
			K[28] = (r24 * D[3][3])
			r24 = (r23 * r22)
			r22 = fma(r26, r1, r19)
			r19 = fma(r5, r1, r9)
			K[13] = (r17 * r4)
			K[22] = (r28 * r4)
			K[10] = (r16 * r4)
			r4 = (0.0 - W[1][2])
			r16 = (K[13] * r4)
			r4 = cos(r14)
			r28 = (0.0 - W[1][3])
			r17 = (K[22] * r28)
			K[18] = sin(r14)
			r14 = (0.0 - W[1][1])
			r28 = (K[10] * r14)
			r14 = cos(r22)
			r9 = sin(r22)
			r22 = (0.0 - W[1][3])
			r5 = (0.0 - r16)
			r16 = fma(K[10], r22, r5)
			r5 = cos(r19)
			r22 = (0.0 - W[1][1])
			r1 = (0.0 - r17)
			r17 = fma(K[13], r22, r1)
			r22 = sin(r19)
			K[7] = (r24 * D[3][4])
			r24 = (0.0 - W[1][2])
			r19 = (0.0 - r28)
			r28 = fma(K[22], r24, r19)
			K[32] = (r8 > 0)
			r19 = (r16 * r16)
			K[31] = (r4 * r14)
			K[9] = (r4 * r9)
			r24 = fma(r17, r17, r19)
			r19 = (r14 * r5)
			K[8] = (r4 * r5)
			r1 = (r9 * r5)
			r5 = (r9 * r22)
			r9 = (r22 * r14)
			r14 = fma(r28, r28, r24)
			K[16] = (r4 * r22)
			r22 = rsq(r14)
			K[27] = fma(K[18], r19, r5)
			r14 = (0.0 - r9)
			K[26] = fma(K[18], r1, r14)
			K[23] = fma(K[18], r5, r19)
			r5 = (0.0 - r1)
			K[21] = fma(K[18], r9, r5)
			r9 = r8
			if K[32] then
				r27 = 100
			end
			r5 = r27
			if K[32] then
				r1 = (1.0 / r27)
				r5 = r1
			end
			K[30] = (r17 * r22)
			K[12] = (r28 * r22)
			K[11] = (r16 * r22)
			r22 = mn(r8, 0)
			r16 = (K[13] * K[30])
			r28 = (K[22] * K[12])
			r17 = (K[10] * K[11])
			r1 = (0.0 - r16)
			K[15] = fma(K[10], K[12], r1)
			r1 = (0.0 - r28)
			K[17] = fma(K[13], K[11], r1)
			r1 = (0.0 - r17)
			K[19] = fma(K[22], K[30], r1)
			K[25] = (r22 * (1/0))
			if K[32] then
				r22 = mx(r8, 100)
				r9 = r22
			end
			if K[32] then
				K[29] = (r9 * r5)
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
			r6 = (K[33] * r8)
			r8 = (K[28] * r5)
			r5 = (K[7] * r7)
			r7 = (0.0 - r8)
			r9 = (K[18] * r7)
			r7 = fma(K[8], r6, r9)
			r9 = (K[31] * r8)
			r10 = (K[9] * r8)
			r8 = r5
			r11 = fma(K[27], r6, r9)
			r9 = fma(K[26], r6, r10)
			r10 = fma(K[16], r5, r7)
			r7 = fma(K[21], r5, r11)
			r11 = (K[12] * r10)
			r6 = (K[30] * r10)
			r12 = (K[11] * r10)
			r10 = fma(K[23], r5, r9)
			r5 = fma(K[15], r7, r12)
			r12 = fma(K[17], r7, r6)
			if K[32] then
				r8 = K[29]
			end
			r6 = fma(K[22], r10, r5)
			r5 = fma(K[19], r7, r11)
			r11 = fma(K[10], r10, r12)
			r12 = (0.0 + r6)
			r6 = fma(K[13], r10, r5)
			r5 = (0.0 + r11)
			r11 = fma(K[25], r12, K[20])
			r10 = r11
			if K[32] then
				r11 = fma(r12, r8, K[20])
				r10 = r11
			end
			r11 = (0.0 + r6)
			r6 = fma(r5, K[25], K[14])
			r12 = r6
			if K[32] then
				r6 = fma(r5, r8, K[14])
				r12 = r6
			end
			r6 = (r10 * W[0][1])
			r5 = fma(r11, K[25], K[24])
			r7 = r5
			if K[32] then
				r5 = fma(r11, r8, K[24])
				r7 = r5
			end
			r5 = (r10 * W[2][1])
			r11 = (r10 * W[1][1])
			r8 = fma(r12, W[0][2], r6)
			r6 = fma(r12, W[2][2], r5)
			r5 = fma(r12, W[1][2], r11)
			r11 = fma(r7, W[0][3], r8)
			r8 = (r10 * W[3][1])
			r9 = fma(r7, W[2][3], r6)
			r6 = fma(r7, W[1][3], r5)
			r5 = (r11 + W[0][4])
			r11 = fma(r12, W[3][2], r8)
			r8 = (r9 + W[2][4])
			r9 = (r6 + W[1][4])
			r6 = (r5 * W[7][1])
			r13 = fma(r7, W[3][3], r11)
			r11 = (r8 + 0.57999998331069946)
			r8 = (r5 * W[6][1])
			r5 = fma(r9, W[7][2], r6)
			r6 = (r13 + W[3][4])
			r13 = fma(r9, W[6][2], r8)
			r9 = fma(r11, W[7][3], r5)
			r5 = (r10 * W[11][1])
			r8 = (r10 * W[9][1])
			r14 = (r10 * W[8][1])
			r10 = fma(r11, W[6][3], r13)
			r13 = fma(r6, W[7][4], r9)
			r9 = fma(r12, W[11][2], r5)
			r5 = (1.0 / r13)
			r13 = fma(r12, W[9][2], r8)
			r8 = fma(r12, W[8][2], r14)
			r14 = fma(r6, W[6][4], r10)
			r10 = fma(r7, W[11][3], r9)
			r9 = fma(r7, W[9][3], r13)
			r13 = fma(r7, W[8][3], r8)
			r7 = (r14 * r5)
			r14 = (r10 + W[11][4])
			r10 = (r13 + W[8][4])
			r13 = (r9 + W[9][4])
			r9 = (r14 * r7)
			r3 = r10
			r4 = r13
			r1 = r9
			r2 = r14
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

