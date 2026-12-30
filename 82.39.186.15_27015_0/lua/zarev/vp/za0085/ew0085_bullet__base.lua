-- oink.industries
-- lua source: lua/zarev/vp/za0085/ew0085_bullet__base.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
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
			r2 = A.RandomAttr[2]
			r3 = A.RandomAttr[3]
			r4 = (r1 + D[2][4])
			r5 = A.RandomAttr[1]
			r6 = A.ScaleAttr[4]
			r7 = A.LocalVecAttr[1]
			r8 = A.LocalVecAttr[2]
			r9 = A.LocalVecAttr[3]
			r10 = A.LocalPosAttr[1]
			r11 = A.LocalPosAttr[2]
			r12 = A.LocalPosAttr[3]
			r13 = (r2 * 2.0)
			r14 = floor(r13)
			r13 = (r2 + r3)
			r15 = (r3 * 2.0)
			r16 = (r4 * r4)
			r17 = floor(r15)
			r15 = (r5 + r2)
			r18 = A.ScaleAttr[1]
			r19 = A.ScaleAttr[2]
			r20 = A.ScaleAttr[3]
			r21 = fma(r13, 0.5, (-0.5))
			r13 = (r5 * 2.0)
			r22 = (r5 + r3)
			r23 = floor(r13)
			r13 = (r16 * 0)
			r16 = mn(0.0, r5)
			r24 = fma(r15, 0.5, (-0.5))
			r15 = fma(r22, 0.5, (-0.5))
			r22 = (r13 * 0.5)
			r25 = (r22 * 0)
			r22 = (r14 < 0.0)
			r26 = (r22 and 1.0 or 0.0)
			r22 = (r13 * 0.5)
			r27 = (r22 * (-1))
			r22 = (r17 < 0.0)
			r28 = (r22 and 1.0 or 0.0)
			r22 = (r16 + (-0.0))
			r16 = clamp(r22, 0.0, 1.0)
			r22 = (r13 * 0.5)
			r13 = (r22 * 0)
			r22 = (r14 > 0.0)
			r14 = (r22 and 1.0 or 0.0)
			r22 = (r17 > 0.0)
			r17 = (r22 and 1.0 or 0.0)
			r22 = fma(r4, r7, r25)
			r25 = fma(r4, r8, r27)
			r27 = fma(r4, r9, r13)
			r13 = (0.0 - r28)
			r28 = (r13 + r17)
			r17 = (0.0 - r26)
			r26 = (r17 + r14)
			r17 = (r23 < 0.0)
			r14 = (r17 and 1.0 or 0.0)
			r17 = fma(r22, r6, r10)
			r10 = fma(r25, r6, r11)
			r11 = fma(r27, r6, r12)
			r6 = (r23 > 0.0)
			r23 = (r6 and 1.0 or 0.0)
			r6 = (r17 * D[5][1])
			r12 = (r17 * D[6][1])
			r27 = (r17 * D[4][1])
			r17 = (0.0 - r14)
			r14 = (r17 + r23)
			r17 = (r26 * 0)
			r26 = fma(r10, D[5][2], r6)
			r6 = fma(r10, D[6][2], r12)
			r12 = fma(r10, D[4][2], r27)
			r10 = A.InitRotateAttr[1]
			r27 = A.InitRotateAttr[2]
			r23 = A.InitRotateAttr[3]
			r25 = (r15 * 0)
			r15 = (r19 * 1)
			r19 = fma(r11, D[5][3], r26)
			r26 = fma(r11, D[6][3], r6)
			r6 = fma(r11, D[4][3], r12)
			r12 = (r14 * 0)
			r14 = (r24 * 0)
			K[26] = (r6 + D[4][4])
			r6 = (r21 * 0)
			K[18] = (r19 + D[5][4])
			K[19] = (r26 + D[6][4])
			r26 = (0.0 - K[26])
			r19 = (r26 + W[17][1])
			r26 = fma(r6, 2.0, 0)
			r6 = (0.0 - K[18])
			r21 = (r6 + W[17][2])
			r6 = fma(r25, 2.0, 0)
			r25 = fma(r14, 2.0, 0)
			r14 = (0.0 - K[19])
			r24 = (r14 + W[17][3])
			r14 = (r19 * r19)
			r11 = (r12 * r23)
			r22 = (r6 * r12)
			r12 = (r25 * r17)
			r13 = (r17 * r10)
			r17 = fma(r21, r21, r14)
			r14 = fma(r11, (-2.0), r23)
			r11 = (r28 * 0)
			r28 = fma(r12, (-2.0), r25)
			r12 = fma(r13, (-2.0), r10)
			r10 = fma(r24, r24, r17)
			r17 = (r5 + (-0.5))
			r5 = rsq(r10)
			r10 = (r11 * r27)
			r13 = (r3 + (-0.5))
			r3 = (r26 * r11)
			r11 = fma(r22, (-2.0), r6)
			r22 = (r16 + r18)
			r18 = fma(r17, 0, r12)
			r17 = fma(r10, (-2.0), r27)
			r10 = (r2 + (-0.5))
			r2 = fma(r13, 0, r14)
			r13 = fma(r3, (-2.0), r26)
			r3 = (r20 * 1)
			r20 = fma(r28, r1, r18)
			K[27] = (r24 * r5)
			r24 = fma(r10, 0, r17)
			K[22] = (r19 * r5)
			K[28] = (r21 * r5)
			r5 = fma(r11, r1, r2)
			K[24] = (r15 * D[3][3])
			r15 = (0.0 - W[1][2])
			r2 = (K[27] * r15)
			r15 = fma(r13, r1, r24)
			r13 = (0.0 - W[1][3])
			r1 = (K[22] * r13)
			r13 = (r22 * 1)
			r22 = (0.0 - W[1][1])
			r24 = (K[28] * r22)
			r22 = (0.0 - W[1][3])
			r11 = (0.0 - r2)
			r2 = fma(K[28], r22, r11)
			r22 = cos(r5)
			r11 = (0.0 - W[1][1])
			r21 = (0.0 - r1)
			r1 = fma(K[27], r11, r21)
			r21 = cos(r15)
			K[30] = (r13 * D[3][2])
			K[15] = sin(r5)
			r5 = (r2 * r2)
			r13 = sin(r20)
			K[16] = (r3 * D[3][4])
			r3 = sin(r15)
			r15 = (0.0 - W[1][2])
			r11 = (0.0 - r24)
			r24 = fma(K[22], r15, r11)
			r15 = cos(r20)
			r20 = fma(r1, r1, r5)
			r5 = fma(r24, r24, r20)
			r20 = (r13 * r21)
			r11 = rsq(r5)
			r5 = (r15 * r3)
			r19 = (r15 * r21)
			r17 = (r13 * r3)
			K[7] = (r22 * r15)
			K[8] = (r22 * r21)
			K[20] = (r22 * r13)
			K[21] = (r22 * r3)
			r22 = (0.0 - r5)
			K[23] = fma(K[15], r20, r22)
			r22 = (0.0 - r20)
			K[25] = fma(K[15], r5, r22)
			K[13] = fma(K[15], r19, r17)
			K[12] = (r1 * r11)
			K[11] = (r2 * r11)
			K[10] = (r24 * r11)
			r11 = (K[27] * K[12])
			K[17] = fma(K[15], r17, r19)
			r19 = (0.0 - r11)
			K[14] = fma(K[28], K[10], r19)
			r19 = (K[22] * K[10])
			r11 = (K[28] * K[11])
			r17 = (0.0 - r19)
			K[29] = fma(K[27], K[11], r17)
			r17 = (0.0 - r11)
			K[9] = fma(K[22], K[12], r17)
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
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[24] * r5)
			r5 = (K[30] * r8)
			r8 = (K[16] * r7)
			r7 = (0.0 - r6)
			r9 = (K[15] * r7)
			r7 = (r6 * K[7])
			r10 = fma(r5, K[8], r9)
			r9 = (r6 * K[20])
			r6 = fma(r5, K[13], r7)
			r7 = fma(K[21], r8, r10)
			r10 = fma(r5, K[23], r9)
			r9 = fma(K[25], r8, r6)
			r6 = (K[11] * r7)
			r5 = fma(K[17], r8, r10)
			r8 = (K[12] * r7)
			r10 = (K[10] * r7)
			r7 = fma(K[14], r9, r6)
			r6 = fma(K[22], r5, r7)
			r7 = fma(K[29], r9, r8)
			r8 = fma(K[9], r9, r10)
			r10 = (0.0 + r6)
			r6 = fma(K[28], r5, r7)
			r7 = fma(K[27], r5, r8)
			r8 = (K[26] + r10)
			r10 = (0.0 + r6)
			r6 = (0.0 + r7)
			r7 = (r8 * W[0][1])
			r5 = (K[18] + r10)
			r10 = (K[19] + r6)
			r6 = (r8 * W[2][1])
			r9 = (r8 * W[1][1])
			r11 = fma(r5, W[0][2], r7)
			r7 = fma(r5, W[2][2], r6)
			r6 = fma(r5, W[1][2], r9)
			r9 = fma(r10, W[0][3], r11)
			r11 = (r8 * W[3][1])
			r12 = fma(r10, W[2][3], r7)
			r7 = fma(r10, W[1][3], r6)
			r6 = (r9 + W[0][4])
			r9 = fma(r5, W[3][2], r11)
			r11 = (r12 + W[2][4])
			r12 = (r7 + W[1][4])
			r7 = (r6 * W[7][1])
			r13 = (r11 + (-0.05000000074505806))
			r11 = fma(r10, W[3][3], r9)
			r9 = (r6 * W[6][1])
			r6 = fma(r12, W[7][2], r7)
			r7 = (r8 * W[9][1])
			r14 = (r11 + W[3][4])
			r11 = fma(r13, W[7][3], r6)
			r6 = fma(r12, W[6][2], r9)
			r9 = (r8 * W[8][1])
			r12 = fma(r5, W[9][2], r7)
			r7 = (r8 * W[11][1])
			r8 = fma(r14, W[7][4], r11)
			r11 = (1.0 / r8)
			r8 = fma(r5, W[8][2], r9)
			r9 = fma(r10, W[9][3], r12)
			r12 = fma(r13, W[6][3], r6)
			r13 = fma(r5, W[11][2], r7)
			r7 = fma(r10, W[8][3], r8)
			r8 = (r9 + W[9][4])
			r9 = fma(r14, W[6][4], r12)
			r12 = fma(r10, W[11][3], r13)
			r10 = (r7 + W[8][4])
			r7 = (r9 * r11)
			r9 = (r12 + W[11][4])
			r12 = (r7 * r9)
			r4 = r10
			r3 = r8
			r1 = r12
			r2 = r9
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

