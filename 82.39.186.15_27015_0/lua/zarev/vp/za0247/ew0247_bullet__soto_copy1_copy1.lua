-- oink.industries
-- lua source: lua/zarev/vp/za0247/ew0247_bullet__soto_copy1_copy1.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27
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
			r5 = A.ScaleAttr[1]
			r6 = A.ScaleAttr[2]
			r7 = A.ScaleAttr[3]
			r8 = A.ScaleAttr[4]
			r9 = (r1 + D[2][4])
			r10 = A.LocalPosAttr[1]
			r11 = A.LocalPosAttr[2]
			r12 = A.LocalPosAttr[3]
			r13 = (r2 + r3)
			r14 = (r3 * 2.0)
			r15 = mn(0.0, r2)
			r16 = floor(r14)
			r14 = (r3 + r4)
			r17 = (r2 + r4)
			r18 = fma(r13, 0.5, (-0.5))
			r13 = (r4 * 2.0)
			r19 = floor(r13)
			r13 = fma(r14, 0.5, (-0.5))
			r14 = fma(r17, 0.5, (-0.5))
			r17 = A.LocalVecAttr[1]
			r20 = A.LocalVecAttr[2]
			r21 = A.LocalVecAttr[3]
			r22 = (r15 + (-0.0))
			r15 = clamp(r22, 0.0, 1.0)
			r22 = (r9 * r9)
			r23 = (r2 * 2.0)
			r24 = floor(r23)
			r23 = (r22 * 0)
			r22 = (r15 + r5)
			r15 = (r16 < 0.0)
			r5 = (r15 and 1.0 or 0.0)
			r15 = (r23 * 0.5)
			r25 = (r15 * 0)
			r15 = (r23 * 0.5)
			r26 = (r15 * (-1))
			r15 = (r23 * 0.5)
			r23 = (r15 * 0)
			r15 = (r16 > 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = (r19 < 0.0)
			r27 = (r15 and 1.0 or 0.0)
			r15 = (r19 > 0.0)
			r19 = (r15 and 1.0 or 0.0)
			r15 = fma(r9, r17, r25)
			r25 = fma(r9, r20, r26)
			r26 = fma(r9, r21, r23)
			r23 = (r24 < 0.0)
			r21 = (r23 and 1.0 or 0.0)
			r23 = fma(r15, r8, r10)
			r15 = (r24 > 0.0)
			r24 = (r15 and 1.0 or 0.0)
			r15 = (r18 * 0)
			r18 = fma(r25, r8, r11)
			r25 = fma(r26, r8, r12)
			r8 = (0.0 - r5)
			r5 = (r8 + r16)
			r16 = (r23 * D[4][1])
			r8 = (0.0 - r21)
			r21 = (r8 + r24)
			r8 = (0.0 - r27)
			r27 = (r8 + r19)
			r19 = A.InitRotateAttr[1]
			r8 = A.InitRotateAttr[2]
			r24 = A.InitRotateAttr[3]
			r26 = (r23 * D[5][1])
			r12 = fma(r18, D[4][2], r16)
			r16 = fma(r15, 2.0, 0)
			r15 = (r23 * D[6][1])
			r23 = (r5 * 0)
			r5 = fma(r18, D[5][2], r26)
			r26 = fma(r25, D[4][3], r12)
			r12 = (r27 * 0)
			r27 = (r13 * 0)
			r13 = fma(r18, D[6][2], r15)
			r15 = (r14 * 0)
			r14 = fma(r25, D[5][3], r5)
			K[18] = (r26 + D[4][4])
			r26 = fma(r25, D[6][3], r13)
			K[29] = (r14 + D[5][4])
			r14 = (0.0 - K[18])
			r25 = (r14 + W[17][1])
			r14 = (r21 * 0)
			r21 = fma(r27, 2.0, 0)
			r27 = fma(r15, 2.0, 0)
			r15 = (r23 * r19)
			K[14] = (r26 + D[6][4])
			r26 = (0.0 - K[29])
			r13 = (r26 + W[17][2])
			r26 = (r25 * r25)
			r5 = (r14 * r24)
			r18 = fma(r15, (-2.0), r19)
			r15 = (0.0 - K[14])
			r19 = (r15 + W[17][3])
			r15 = fma(r13, r13, r26)
			r26 = fma(r5, (-2.0), r24)
			r5 = (r12 * r8)
			r24 = (r21 * r12)
			r12 = (r3 + (-0.5))
			r3 = (r16 * r23)
			r23 = fma(r19, r19, r15)
			r15 = (r27 * r14)
			r14 = rsq(r23)
			r23 = fma(r5, (-2.0), r8)
			r8 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r4 = fma(r24, (-2.0), r21)
			r21 = fma(r3, (-2.0), r16)
			r16 = fma(r12, 0, r23)
			r23 = fma(r15, (-2.0), r27)
			r27 = fma(r2, 0, r26)
			r2 = fma(r8, 0, r18)
			r18 = (r6 * 1)
			r6 = (r7 * 1)
			K[21] = (r19 * r14)
			r19 = fma(r4, r1, r16)
			K[23] = (r25 * r14)
			K[19] = (r13 * r14)
			r13 = fma(r23, r1, r27)
			r23 = fma(r21, r1, r2)
			r21 = (0.0 - W[1][2])
			r2 = (K[21] * r21)
			K[17] = (r18 * D[3][3])
			r18 = (0.0 - W[1][3])
			r21 = (K[23] * r18)
			K[10] = (r6 * D[3][4])
			r6 = sin(r19)
			r18 = (0.0 - W[1][3])
			r1 = (0.0 - r2)
			r2 = fma(K[19], r18, r1)
			r1 = cos(r19)
			r19 = (r22 * 1)
			r22 = cos(r13)
			r18 = (0.0 - W[1][1])
			r27 = (0.0 - r21)
			r21 = fma(K[21], r18, r27)
			r27 = cos(r23)
			r18 = (0.0 - W[1][1])
			r14 = (K[19] * r18)
			r18 = sin(r23)
			r23 = (r2 * r2)
			K[16] = (r19 * D[3][2])
			r19 = sin(r13)
			r13 = (0.0 - W[1][2])
			r25 = (0.0 - r14)
			r14 = fma(K[23], r13, r25)
			r13 = fma(r21, r21, r23)
			K[12] = (r22 * r1)
			K[13] = (r22 * r27)
			r23 = (r27 * r6)
			r25 = (r27 * r1)
			r27 = fma(r14, r14, r13)
			K[30] = (r18 * r22)
			r13 = rsq(r27)
			r27 = (r18 * r6)
			r4 = (r18 * r1)
			K[7] = (0.0 - r19)
			K[20] = (r22 * r6)
			K[22] = fma(r19, r25, r27)
			r6 = (0.0 - r23)
			K[28] = fma(r19, r4, r6)
			r6 = (0.0 - r4)
			K[26] = fma(r19, r23, r6)
			K[11] = fma(r19, r27, r25)
			K[15] = (r2 * r13)
			K[9] = (r21 * r13)
			K[8] = (r14 * r13)
			r14 = (K[19] * K[15])
			r13 = (K[21] * K[9])
			r21 = (K[23] * K[8])
			r2 = (0.0 - r14)
			K[27] = fma(K[23], K[9], r2)
			r2 = (0.0 - r13)
			K[24] = fma(K[19], K[8], r2)
			r2 = (0.0 - r21)
			K[25] = fma(K[21], K[15], r2)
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
			r6 = (K[10] * r7)
			r7 = (K[17] * r5)
			r5 = (K[16] * r8)
			r8 = (r7 * K[7])
			r9 = (r7 * K[13])
			r10 = fma(r5, K[12], r8)
			r8 = (r7 * K[30])
			r7 = fma(r5, K[22], r9)
			r9 = fma(r5, K[28], r8)
			r8 = fma(K[20], r6, r10)
			r10 = fma(K[26], r6, r7)
			r7 = fma(K[11], r6, r9)
			r9 = (K[15] * r8)
			r6 = (K[8] * r8)
			r5 = (K[9] * r8)
			r8 = fma(K[24], r10, r9)
			r9 = fma(K[27], r10, r6)
			r6 = fma(K[25], r10, r5)
			r5 = fma(K[23], r7, r8)
			r8 = fma(K[21], r7, r9)
			r9 = fma(K[19], r7, r6)
			r7 = (0.0 + r5)
			r5 = (0.0 + r9)
			r9 = (K[18] + r7)
			r7 = (0.0 + r8)
			r8 = (K[29] + r5)
			r5 = (r9 * W[0][1])
			r6 = (K[14] + r7)
			r7 = (r9 * W[1][1])
			r10 = (r9 * W[2][1])
			r11 = fma(r8, W[0][2], r5)
			r5 = fma(r8, W[1][2], r7)
			r7 = fma(r8, W[2][2], r10)
			r10 = fma(r6, W[0][3], r11)
			r11 = (r9 * W[3][1])
			r12 = fma(r6, W[1][3], r5)
			r5 = fma(r6, W[2][3], r7)
			r7 = (r10 + W[0][4])
			r10 = fma(r8, W[3][2], r11)
			r11 = (r12 + W[1][4])
			r12 = (r5 + W[2][4])
			r5 = (r7 * W[7][1])
			r13 = (r7 * W[6][1])
			r7 = fma(r6, W[3][3], r10)
			r10 = (r12 + 0.05000000074505806)
			r12 = fma(r11, W[7][2], r5)
			r5 = fma(r11, W[6][2], r13)
			r11 = (r7 + W[3][4])
			r7 = (r9 * W[11][1])
			r13 = fma(r10, W[7][3], r12)
			r12 = fma(r10, W[6][3], r5)
			r5 = (r9 * W[9][1])
			r10 = fma(r8, W[11][2], r7)
			r7 = fma(r11, W[7][4], r13)
			r13 = fma(r11, W[6][4], r12)
			r11 = (1.0 / r7)
			r7 = (r9 * W[8][1])
			r9 = fma(r8, W[9][2], r5)
			r5 = fma(r8, W[8][2], r7)
			r8 = fma(r6, W[11][3], r10)
			r10 = fma(r6, W[8][3], r5)
			r5 = fma(r6, W[9][3], r9)
			r9 = (r13 * r11)
			r13 = (r8 + W[11][4])
			r4 = r13
			r8 = (r10 + W[8][4])
			r10 = (r5 + W[9][4])
			r2 = r8
			r8 = (r9 * r13)
			r3 = r10
			r1 = r8
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

