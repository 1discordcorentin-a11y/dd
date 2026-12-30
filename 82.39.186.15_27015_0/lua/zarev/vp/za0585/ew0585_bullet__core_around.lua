-- oink.industries
-- lua source: lua/zarev/vp/za0585/ew0585_bullet__core_around.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30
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
			r3 = A.RandomAttr[2]
			r4 = A.RandomAttr[3]
			r5 = A.ScaleAttr[4]
			r6 = (r2 * 0)
			r7 = (r1 + 0)
			r8 = fma(r7, 0.083333333333333329, r6)
			r6 = floor(r8)
			r7 = A.ScaleAttr[1]
			r9 = A.ScaleAttr[2]
			r10 = A.ScaleAttr[3]
			r11 = (r3 * 2.0)
			r12 = floor(r11)
			r11 = mn(0.0, r2)
			r13 = (r4 * 2.0)
			r14 = floor(r13)
			r13 = (r11 + (-0.0))
			r11 = clamp(r13, 0.0, 1.0)
			r13 = (r12 < 0.0)
			r15 = (r13 and 1.0 or 0.0)
			r13 = (r10 * 1)
			r10 = (r2 * 2.0)
			r16 = (r9 * 1)
			r9 = floor(r10)
			r10 = (r11 + r7)
			r7 = (r2 + r3)
			r11 = (r3 + r4)
			r17 = (r12 > 0.0)
			r12 = (r17 and 1.0 or 0.0)
			r17 = (r2 + r4)
			r18 = (0.0 - r6)
			r6 = (r8 + r18)
			r18 = fma(r7, 0.5, (-0.5))
			r7 = (r14 < 0.0)
			r19 = (r7 and 1.0 or 0.0)
			r7 = fma(r11, 0.5, (-0.5))
			r11 = (r14 > 0.0)
			r14 = (r11 and 1.0 or 0.0)
			r11 = (0.0 - r15)
			r15 = (r11 + r12)
			r12 = fma(r17, 0.5, (-0.5))
			r17 = (r8 * 6.28318548)
			r8 = (r18 * 0)
			r18 = (0.0 - r19)
			r19 = (r18 + r14)
			r14 = (r7 * 0)
			r7 = (r9 < 0.0)
			r18 = (r7 and 1.0 or 0.0)
			r7 = (r12 * 0)
			r12 = (r9 > 0.0)
			r9 = (r12 and 1.0 or 0.0)
			r12 = fma(r8, 2.0, 0)
			r8 = cos(r17)
			r17 = fma(r14, 2.0, 0)
			r14 = (0.0 - r18)
			r18 = (r14 + r9)
			r9 = fma(r7, 2.0, 0)
			r7 = A.InitRotateAttr[1]
			r14 = A.InitRotateAttr[2]
			r11 = A.InitRotateAttr[3]
			r20 = (r15 * 0)
			r15 = (r18 * 0)
			r18 = (r12 * r20)
			r21 = (r6 >= 0.5)
			r22 = (r21 and 1.0 or 0.0)
			r21 = (r19 * 0)
			r19 = (r9 * r15)
			r23 = fma(r8, 0.5, 0.5)
			r8 = fma(r22, (-0.05000000074505806), 0.05000000074505806)
			r22 = A.LocalVecAttr[1]
			r24 = A.LocalVecAttr[2]
			r25 = A.LocalVecAttr[3]
			r26 = (r1 + D[2][4])
			r27 = fma(r18, (-2.0), r12)
			r18 = A.LocalPosAttr[1]
			r12 = A.LocalPosAttr[2]
			r28 = A.LocalPosAttr[3]
			r29 = (r17 * r21)
			r30 = fma(r19, (-2.0), r9)
			r9 = (r26 * r26)
			r19 = (r20 * r7)
			r20 = (r21 * r14)
			r21 = fma(r29, (-2.0), r17)
			r29 = (r15 * r11)
			r15 = (r9 * 0)
			r9 = fma(r19, (-2.0), r7)
			r7 = fma(r20, (-2.0), r14)
			r14 = fma(r29, (-2.0), r11)
			r29 = (r15 * 0.5)
			r11 = (r29 * 0)
			r29 = (r15 * 0.5)
			r20 = (r29 * (-1))
			r29 = (r15 * 0.5)
			r15 = (r29 * 0)
			r29 = fma(r26, r22, r11)
			r11 = fma(r26, r24, r20)
			r20 = fma(r26, r25, r15)
			r26 = (r4 + (-0.5))
			r4 = fma(r29, r5, r18)
			r18 = fma(r11, r5, r12)
			r12 = fma(r20, r5, r28)
			r20 = fma(r26, 0, r14)
			r14 = (r4 * D[5][1])
			r26 = (r4 * D[4][1])
			r28 = (r2 + (-0.5))
			r2 = fma(r18, D[4][2], r26)
			r26 = (r3 + (-0.5))
			r3 = fma(r28, 0, r9)
			r9 = (r4 * D[6][1])
			r4 = fma(r18, D[5][2], r14)
			r14 = fma(r12, D[4][3], r2)
			r2 = fma(r23, (-0.05000000074505806), 1.0)
			r23 = fma(r6, (-0.05000000074505806), 1.0)
			r6 = fma(r26, 0, r7)
			r7 = fma(r18, D[6][2], r9)
			r9 = fma(r12, D[5][3], r4)
			K[26] = (r14 + D[4][4])
			r14 = (r2 * 1)
			r2 = abs(r23)
			r23 = (r2 + (-0.0))
			r2 = (0.0 - r8)
			r8 = (r2 + 1.0)
			r2 = fma(r12, D[6][3], r7)
			K[21] = (r9 + D[5][4])
			r9 = (0.0 - K[26])
			r12 = (r9 + W[17][1])
			r9 = fma(0, r23, r14)
			K[9] = (r2 + D[6][4])
			r2 = (0.0 - K[21])
			r14 = (r2 + W[17][2])
			r2 = (r12 * r12)
			r23 = abs(r8)
			r8 = (r23 + (-0.0))
			r23 = fma(r21, r1, r6)
			r21 = (0.0 - K[9])
			r6 = (r21 + W[17][3])
			r21 = fma(r30, r1, r20)
			r20 = fma(r14, r14, r2)
			r2 = fma(0, r8, r9)
			r9 = fma(r27, r1, r3)
			r3 = fma(r6, r6, r20)
			r20 = rsq(r3)
			r3 = cos(r21)
			r1 = cos(r9)
			r27 = (r10 * 1)
			r10 = sin(r9)
			r9 = (r2 * r13)
			r13 = sin(r23)
			r8 = cos(r23)
			r23 = (r2 * r16)
			K[18] = (r6 * r20)
			r6 = (r2 * r27)
			K[23] = (r12 * r20)
			K[28] = (r14 * r20)
			K[29] = (r3 * r1)
			r14 = (r1 * r13)
			r20 = (0.0 - W[1][2])
			r12 = (K[18] * r20)
			r20 = (r1 * r8)
			r1 = (r10 * r8)
			K[7] = (r3 * r8)
			r8 = (0.0 - W[1][3])
			r27 = (K[23] * r8)
			r8 = (0.0 - W[1][1])
			r2 = (K[28] * r8)
			r8 = (0.0 - W[1][3])
			r16 = (0.0 - r12)
			r12 = fma(K[28], r8, r16)
			K[12] = (r3 * r10)
			r8 = (r10 * r13)
			K[13] = (r3 * r13)
			r3 = sin(r21)
			r21 = (0.0 - W[1][1])
			r13 = (0.0 - r27)
			r27 = fma(K[18], r21, r13)
			K[10] = (r6 * D[3][2])
			r6 = (r12 * r12)
			K[17] = (r9 * D[3][4])
			r9 = (0.0 - W[1][2])
			r13 = (0.0 - r2)
			r2 = fma(K[23], r9, r13)
			K[14] = (r23 * D[3][3])
			r23 = fma(r27, r27, r6)
			r6 = (0.0 - r14)
			K[19] = fma(r3, r1, r6)
			K[20] = fma(r3, r20, r8)
			r6 = fma(r2, r2, r23)
			r23 = (0.0 - r1)
			K[30] = fma(r3, r14, r23)
			r23 = rsq(r6)
			K[8] = fma(r3, r8, r20)
			K[25] = (0.0 - r3)
			K[11] = (r27 * r23)
			K[16] = (r2 * r23)
			K[15] = (r12 * r23)
			r12 = (K[18] * K[11])
			r23 = (K[23] * K[16])
			r2 = (K[28] * K[15])
			r27 = (0.0 - r12)
			K[24] = fma(K[28], K[16], r27)
			r27 = (0.0 - r23)
			K[22] = fma(K[18], K[15], r27)
			r27 = (0.0 - r2)
			K[27] = fma(K[23], K[11], r27)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13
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
			r6 = (K[10] * r8)
			r8 = (K[17] * r7)
			r7 = (K[14] * r5)
			r5 = (r7 * K[25])
			r9 = (r7 * K[12])
			r10 = (r7 * K[29])
			r7 = fma(r6, K[7], r5)
			r5 = fma(r6, K[19], r9)
			r9 = fma(r6, K[20], r10)
			r6 = fma(K[13], r8, r7)
			r7 = fma(K[8], r8, r5)
			r5 = fma(K[30], r8, r9)
			r8 = (K[15] * r6)
			r9 = (K[16] * r6)
			r10 = (K[11] * r6)
			r6 = fma(K[24], r5, r8)
			r8 = fma(K[27], r5, r9)
			r9 = fma(K[22], r5, r10)
			r10 = fma(K[23], r7, r6)
			r6 = fma(K[18], r7, r8)
			r8 = fma(K[28], r7, r9)
			r9 = (0.0 + r10)
			r10 = (0.0 + r8)
			r8 = (K[26] + r9)
			r9 = (0.0 + r6)
			r6 = (K[21] + r10)
			r10 = (r8 * W[0][1])
			r7 = (K[9] + r9)
			r9 = (r8 * W[1][1])
			r5 = fma(r6, W[0][2], r10)
			r10 = (r8 * W[2][1])
			r11 = fma(r6, W[1][2], r9)
			r9 = (r8 * W[3][1])
			r12 = fma(r7, W[0][3], r5)
			r5 = fma(r6, W[2][2], r10)
			r10 = fma(r7, W[1][3], r11)
			r11 = (r12 + W[0][4])
			r12 = fma(r6, W[3][2], r9)
			r9 = fma(r7, W[2][3], r5)
			r5 = (r10 + W[1][4])
			r10 = (r11 * W[7][1])
			r13 = (r11 * W[6][1])
			r11 = (r9 + W[2][4])
			r9 = fma(r7, W[3][3], r12)
			r12 = fma(r5, W[7][2], r10)
			r10 = fma(r5, W[6][2], r13)
			r5 = (r11 + 0.5)
			r11 = (r8 * W[9][1])
			r13 = (r9 + W[3][4])
			r9 = fma(r5, W[7][3], r12)
			r12 = fma(r5, W[6][3], r10)
			r5 = (r8 * W[11][1])
			r10 = (r8 * W[8][1])
			r8 = fma(r6, W[9][2], r11)
			r11 = fma(r13, W[7][4], r9)
			r9 = (1.0 / r11)
			r11 = fma(r6, W[8][2], r10)
			r10 = fma(r7, W[9][3], r8)
			r8 = fma(r6, W[11][2], r5)
			r5 = fma(r13, W[6][4], r12)
			r13 = fma(r7, W[8][3], r11)
			r11 = (r10 + W[9][4])
			r10 = fma(r7, W[11][3], r8)
			r7 = (r13 + W[8][4])
			r13 = (r5 * r9)
			r5 = (r10 + W[11][4])
			r10 = (r13 * r5)
			r3 = r7
			r2 = r11
			r1 = r10
			r4 = r5
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

