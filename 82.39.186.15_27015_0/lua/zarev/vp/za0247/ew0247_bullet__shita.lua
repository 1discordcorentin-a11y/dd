-- oink.industries
-- lua source: lua/zarev/vp/za0247/ew0247_bullet__shita.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31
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
		r2 = r3
		if K[5] then
			r2 = W[18][2]
		end
		if K[5] then
			r3 = (r2 * 5.0)
			K[4] = f2i(r3)
		end
		if (not K[6]) then
		else
			r3 = A.RandomAttr[2]
			r2 = A.RandomAttr[1]
			r4 = A.RandomAttr[3]
			r5 = A.ScaleAttr[4]
			r6 = (r1 + 0)
			r7 = (r2 * 0)
			r8 = fma(r6, 0.0625, r7)
			r6 = A.ScaleAttr[1]
			r7 = A.ScaleAttr[2]
			r9 = A.ScaleAttr[3]
			r10 = (r1 + D[2][4])
			r11 = (r3 * 2.0)
			r12 = floor(r11)
			r11 = (r4 * 2.0)
			r13 = mn(0.0, r2)
			r14 = floor(r11)
			r11 = (r13 + (-0.0))
			r13 = clamp(r11, 0.0, 1.0)
			r11 = (r12 < 0.0)
			r15 = (r11 and 1.0 or 0.0)
			r11 = (r12 > 0.0)
			r12 = (r11 and 1.0 or 0.0)
			r11 = (r14 < 0.0)
			r16 = (r11 and 1.0 or 0.0)
			r11 = (r9 * 1)
			r9 = (r14 > 0.0)
			r14 = (r9 and 1.0 or 0.0)
			r9 = (r3 + r4)
			r17 = (0.0 - r15)
			r15 = (r17 + r12)
			r17 = floor(r8)
			r12 = (r13 + r6)
			r13 = fma(r9, 0.5, (-0.5))
			r9 = (r2 + r3)
			r6 = (r7 * 1)
			r7 = (r2 * 2.0)
			r18 = floor(r7)
			r7 = (r13 * 0)
			r13 = (r2 + r4)
			r19 = fma(r9, 0.5, (-0.5))
			r9 = (0.0 - r17)
			r17 = (r8 + r9)
			r9 = (r8 * 6.28318548)
			r8 = fma(r13, 0.5, (-0.5))
			r13 = (r19 * 0)
			r19 = (0.0 - r16)
			r16 = (r19 + r14)
			r19 = (r18 < 0.0)
			r14 = (r19 and 1.0 or 0.0)
			r19 = A.InitRotateAttr[1]
			r20 = A.InitRotateAttr[2]
			r21 = A.InitRotateAttr[3]
			r22 = (r8 * 0)
			r8 = cos(r9)
			r9 = fma(r13, 2.0, 0)
			r13 = (r18 > 0.0)
			r18 = (r13 and 1.0 or 0.0)
			r13 = (r15 * 0)
			r15 = fma(r7, 2.0, 0)
			r7 = fma(r22, 2.0, 0)
			r22 = (0.0 - r14)
			r14 = (r22 + r18)
			r18 = (r9 * r13)
			r22 = (r17 >= 0.5)
			r23 = (r22 and 1.0 or 0.0)
			r22 = (r16 * 0)
			r16 = (r14 * 0)
			r14 = fma(r8, 0.5, 0.5)
			r8 = fma(r23, (-0.02500000037252903), 0.02500000037252903)
			r23 = A.LocalPosAttr[1]
			r24 = A.LocalPosAttr[2]
			r25 = A.LocalPosAttr[3]
			r26 = fma(r18, (-2.0), r9)
			r9 = A.LocalVecAttr[1]
			r18 = A.LocalVecAttr[2]
			r27 = A.LocalVecAttr[3]
			r28 = (r10 * r10)
			r29 = (r15 * r22)
			r30 = (r7 * r16)
			r31 = (r13 * r19)
			r13 = (r22 * r20)
			r22 = (r16 * r21)
			r16 = (r28 * 0)
			r28 = fma(r29, (-2.0), r15)
			r29 = fma(r30, (-2.0), r7)
			r30 = fma(r31, (-2.0), r19)
			r31 = fma(r13, (-2.0), r20)
			r20 = fma(r22, (-2.0), r21)
			r21 = (r16 * 0.5)
			r22 = (r21 * 0)
			r21 = (r16 * 0.5)
			r13 = (r21 * (-1))
			r21 = fma(r14, (-0.02500000037252903), 1.0)
			r14 = (r16 * 0.5)
			r16 = (r14 * 0)
			r14 = fma(r10, r9, r22)
			r22 = fma(r10, r18, r13)
			r18 = (r21 * 1)
			r21 = fma(r14, r5, r23)
			r14 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = fma(r10, r27, r16)
			r16 = fma(r22, r5, r24)
			r24 = (r21 * D[4][1])
			r22 = fma(r14, 0, r20)
			r14 = fma(r4, 0, r30)
			r30 = fma(r2, r5, r25)
			r2 = (r21 * D[5][1])
			r5 = fma(r16, D[4][2], r24)
			r24 = (r3 + (-0.5))
			r3 = fma(r17, (-0.02500000037252903), 1.0)
			r17 = (r21 * D[6][1])
			r21 = fma(r16, D[5][2], r2)
			r2 = fma(r30, D[4][3], r5)
			r5 = fma(r24, 0, r31)
			r24 = abs(r3)
			r3 = (r24 + (-0.0))
			r24 = fma(r16, D[6][2], r17)
			r16 = fma(r30, D[5][3], r21)
			K[17] = (r2 + D[4][4])
			r2 = fma(r26, r1, r14)
			r26 = fma(r28, r1, r5)
			r28 = fma(0, r3, r18)
			r18 = fma(r30, D[6][3], r24)
			K[13] = (r16 + D[5][4])
			r16 = (0.0 - K[17])
			r24 = (r16 + W[17][1])
			r16 = (0.0 - r8)
			r8 = (r16 + 1.0)
			r16 = fma(r29, r1, r22)
			K[14] = (r18 + D[6][4])
			r18 = (0.0 - K[13])
			r29 = (r18 + W[17][2])
			r18 = (r24 * r24)
			r22 = abs(r8)
			r8 = (r22 + (-0.0))
			r22 = (0.0 - K[14])
			r1 = (r22 + W[17][3])
			r22 = fma(r29, r29, r18)
			r18 = fma(0, r8, r28)
			r28 = (r12 * 1)
			r12 = fma(r1, r1, r22)
			r22 = cos(r16)
			r8 = sin(r16)
			r16 = rsq(r12)
			r12 = cos(r2)
			r30 = (r18 * r28)
			r28 = sin(r2)
			r2 = cos(r26)
			r3 = sin(r26)
			r26 = (r18 * r6)
			r6 = (r18 * r11)
			K[22] = (r1 * r16)
			K[24] = (r24 * r16)
			K[21] = (r29 * r16)
			K[30] = (r22 * r12)
			r16 = (r12 * r2)
			r29 = (r28 * r2)
			r24 = (0.0 - W[1][2])
			r1 = (K[22] * r24)
			r24 = (0.0 - W[1][3])
			r18 = (K[24] * r24)
			K[27] = (r22 * r2)
			K[26] = (r22 * r28)
			r2 = (r12 * r3)
			r12 = (r28 * r3)
			r28 = (0.0 - W[1][3])
			r24 = (0.0 - r1)
			r1 = fma(K[21], r28, r24)
			K[11] = (r22 * r3)
			K[8] = (r26 * D[3][3])
			K[9] = (r30 * D[3][2])
			r30 = (0.0 - W[1][1])
			r26 = (0.0 - r18)
			r18 = fma(K[22], r30, r26)
			r26 = (0.0 - W[1][1])
			r30 = (K[21] * r26)
			r26 = (r1 * r1)
			r22 = (0.0 - W[1][2])
			r3 = (0.0 - r30)
			r30 = fma(K[24], r22, r3)
			r3 = fma(r18, r18, r26)
			r26 = (0.0 - r2)
			K[18] = fma(r8, r29, r26)
			K[19] = fma(r8, r16, r12)
			K[20] = (r6 * D[3][4])
			r6 = fma(r30, r30, r3)
			r3 = (0.0 - r29)
			K[7] = fma(r8, r2, r3)
			r3 = rsq(r6)
			K[25] = fma(r8, r12, r16)
			K[28] = (0.0 - r8)
			K[12] = (r18 * r3)
			K[16] = (r1 * r3)
			K[15] = (r30 * r3)
			r30 = (K[22] * K[12])
			r3 = (0.0 - r30)
			K[23] = fma(K[21], K[15], r3)
			r3 = (K[21] * K[16])
			r30 = (K[24] * K[15])
			r1 = (0.0 - r3)
			K[29] = fma(K[24], K[12], r1)
			r1 = (0.0 - r30)
			K[10] = fma(K[22], K[16], r1)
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
			r6 = (K[8] * r5)
			r5 = (K[9] * r8)
			r8 = (r6 * K[28])
			r9 = (K[20] * r7)
			r7 = (r6 * K[30])
			r10 = (r6 * K[26])
			r6 = fma(r5, K[27], r8)
			r8 = fma(r5, K[19], r7)
			r7 = fma(K[11], r9, r6)
			r6 = fma(K[7], r9, r8)
			r8 = (K[16] * r7)
			r11 = fma(r5, K[18], r10)
			r5 = fma(K[25], r9, r11)
			r9 = fma(K[23], r6, r8)
			r8 = (K[15] * r7)
			r11 = (K[12] * r7)
			r7 = fma(K[24], r5, r9)
			r9 = fma(K[29], r6, r8)
			r8 = fma(K[10], r6, r11)
			r11 = (0.0 + r7)
			r7 = fma(K[22], r5, r9)
			r9 = fma(K[21], r5, r8)
			r8 = (K[17] + r11)
			r11 = (0.0 + r7)
			r7 = (0.0 + r9)
			r9 = (K[14] + r11)
			r11 = (K[13] + r7)
			r7 = (r8 * W[0][1])
			r5 = (r8 * W[1][1])
			r6 = (r8 * W[2][1])
			r10 = fma(r11, W[0][2], r7)
			r7 = fma(r11, W[1][2], r5)
			r5 = fma(r11, W[2][2], r6)
			r6 = fma(r9, W[0][3], r10)
			r10 = (r8 * W[3][1])
			r12 = fma(r9, W[1][3], r7)
			r7 = fma(r9, W[2][3], r5)
			r5 = (r6 + W[0][4])
			r6 = (r8 * W[11][1])
			r13 = (r8 * W[8][1])
			r14 = (r8 * W[9][1])
			r8 = fma(r11, W[3][2], r10)
			r10 = (r12 + W[1][4])
			r12 = (r7 + W[2][4])
			r7 = (r5 * W[7][1])
			r15 = fma(r11, W[11][2], r6)
			r6 = fma(r11, W[8][2], r13)
			r13 = fma(r11, W[9][2], r14)
			r14 = fma(r9, W[3][3], r8)
			r8 = (r12 + 0)
			r12 = fma(r10, W[7][2], r7)
			r7 = (r5 * W[6][1])
			r5 = (r14 + W[3][4])
			r14 = fma(r8, W[7][3], r12)
			r12 = fma(r10, W[6][2], r7)
			r10 = fma(r9, W[11][3], r15)
			r15 = fma(r5, W[7][4], r14)
			r14 = fma(r8, W[6][3], r12)
			r12 = (1.0 / r15)
			r15 = fma(r9, W[8][3], r6)
			r6 = fma(r9, W[9][3], r13)
			r13 = (r10 + W[11][4])
			r10 = fma(r5, W[6][4], r14)
			r14 = (r10 * r12)
			r10 = (r15 + W[8][4])
			r15 = (r6 + W[9][4])
			r6 = (r14 * r13)
			r2 = r10
			r3 = r15
			r1 = r6
			r4 = r13
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

