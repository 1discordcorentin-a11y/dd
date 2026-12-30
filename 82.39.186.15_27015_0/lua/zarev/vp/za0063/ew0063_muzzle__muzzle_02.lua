-- oink.industries
-- lua source: lua/zarev/vp/za0063/ew0063_muzzle__muzzle_02.lua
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
			r2 = A.RandomAttr[3]
			r3 = A.RandomAttr[2]
			r4 = A.RandomAttr[1]
			r5 = (D[9][1] * D[9][1])
			r6 = (D[8][1] * D[8][1])
			r7 = (D[10][1] * D[10][1])
			r8 = fma(D[9][2], D[9][2], r5)
			r5 = (r2 * 2.0)
			r9 = fma(D[8][2], D[8][2], r6)
			r6 = floor(r5)
			r5 = fma(D[10][2], D[10][2], r7)
			r7 = A.ScaleAttr[1]
			r10 = A.ScaleAttr[2]
			r11 = A.ScaleAttr[3]
			r12 = (r3 * 2.0)
			r13 = floor(r12)
			r12 = (r4 * 2.0)
			r14 = (r4 + r3)
			r15 = floor(r12)
			r12 = (r3 + r2)
			r16 = (r4 + r2)
			r17 = mn(0.0, r4)
			r18 = fma(r12, 0.5, (-0.5))
			r12 = fma(r14, 0.5, (-0.5))
			r14 = fma(r16, 0.5, (-0.5))
			r16 = (r6 < 0.0)
			r19 = (r16 and 1.0 or 0.0)
			r16 = fma(D[9][3], D[9][3], r8)
			r8 = (r13 < 0.0)
			r20 = (r8 and 1.0 or 0.0)
			r8 = fma(D[8][3], D[8][3], r9)
			r9 = (r13 > 0.0)
			r13 = (r9 and 1.0 or 0.0)
			r9 = (r17 + (-0.0))
			r17 = clamp(r9, 0.0, 1.0)
			r9 = (r6 > 0.0)
			r6 = (r9 and 1.0 or 0.0)
			r9 = (r12 * 0)
			r12 = (r15 < 0.0)
			r21 = (r12 and 1.0 or 0.0)
			r12 = (0.0 - r20)
			r20 = (r12 + r13)
			r12 = (r15 > 0.0)
			r15 = (r12 and 1.0 or 0.0)
			r12 = (0.0 - r19)
			r19 = (r12 + r6)
			r12 = A.InitRotateAttr[1]
			r6 = A.InitRotateAttr[2]
			r13 = A.InitRotateAttr[3]
			r22 = (r17 + r7)
			r17 = fma(r9, 2.0, 0)
			r9 = (0.0 - r21)
			r21 = (r9 + r15)
			r9 = (r18 * 0)
			r18 = sqrt(r16)
			r15 = r8
			r7 = r16
			r23 = sqrt(r8)
			r24 = (r14 * 0)
			r14 = fma(r9, 2.0, (-0.01745329238474369))
			r9 = (r20 * 0)
			r20 = (r10 * 1)
			r10 = (r11 * 1)
			r11 = (r19 * 0)
			r19 = fma(r24, 2.0, 0)
			K[32] = (r18 > 0.0)
			r18 = (r21 * 0)
			K[9] = (r23 > 0.0)
			r23 = (r17 * r9)
			r21 = (r9 * r12)
			r9 = (r18 * r13)
			r24 = (r14 * r11)
			r25 = fma(r23, (-2.0), r17)
			r23 = A.ScaleAttr[4]
			r17 = (r2 + (-0.5))
			r2 = fma(r21, (-2.0), r12)
			r21 = fma(r9, (-2.0), r13)
			r13 = (r11 * r6)
			r11 = fma(r24, (-2.0), r14)
			r24 = A.LocalVecAttr[1]
			r14 = A.LocalVecAttr[2]
			r9 = A.LocalVecAttr[3]
			r12 = (r19 * r18)
			r18 = A.LocalPosAttr[1]
			r26 = A.LocalPosAttr[2]
			r27 = A.LocalPosAttr[3]
			r28 = (r1 + D[2][4])
			r29 = fma(r13, (-2.0), r6)
			r6 = (r4 + (-0.5))
			r4 = (r3 + (-0.5))
			r3 = fma(r17, 0, r21)
			r17 = fma(r12, (-2.0), r19)
			r19 = (r28 * r28)
			r12 = fma(r6, 0, r2)
			r2 = fma(r4, 6.2831854820251465, r29)
			r29 = fma(r17, r1, r3)
			r3 = (r19 * 0)
			r19 = fma(r25, r1, r12)
			r25 = fma(r11, r1, r2)
			r11 = fma(D[10][3], D[10][3], r5)
			r5 = (r3 * 0.5)
			r2 = (r5 * (-1))
			r5 = (r3 * 0.5)
			r1 = (r5 * 0)
			r5 = (r3 * 0.5)
			r3 = (r5 * 0)
			r5 = cos(r29)
			r12 = fma(r28, r24, r3)
			r3 = r5
			if K[9] then
				r24 = rsq(r8)
				r15 = r24
			end
			r24 = cos(r19)
			r8 = (r22 * 1)
			r22 = sin(r19)
			K[33] = (r20 * D[3][3])
			r20 = sin(r25)
			K[10] = (r10 * D[3][4])
			r10 = cos(r25)
			r25 = fma(r28, r14, r2)
			r14 = sin(r29)
			r29 = fma(r28, r9, r1)
			r9 = sqrt(r11)
			r28 = fma(r12, r23, r18)
			r12 = r15
			if K[32] then
				r15 = rsq(r16)
				r7 = r15
			end
			K[12] = (r8 * D[3][2])
			r8 = fma(r25, r23, r26)
			r26 = fma(r29, r23, r27)
			r27 = r7
			if (not K[9]) then
				r12 = 0
			end
			K[28] = (r5 * r24)
			r23 = (r22 * r20)
			r29 = (r24 * r10)
			K[16] = (0.0 - r14)
			K[17] = (r5 * r10)
			r25 = (r22 * r10)
			r10 = (r24 * r20)
			K[21] = fma(r14, r29, r23)
			K[11] = (r5 * r20)
			K[31] = (r5 * r22)
			K[27] = (r9 > 0.0)
			r9 = (0.0 - r25)
			K[14] = fma(r14, r10, r9)
			r9 = (0.0 - r10)
			K[30] = fma(r14, r25, r9)
			K[8] = r12
			if K[27] then
				r9 = rsq(r11)
				r3 = r9
			end
			K[22] = fma(r14, r23, r29)
			if K[9] then
				K[25] = (r12 * D[8][1])
			end
			r23 = (r28 * D[4][1])
			if K[32] then
				K[13] = (r7 * D[8][2])
			end
			if K[9] then
				K[18] = (r12 * D[10][1])
			end
			if K[9] then
				r14 = (r12 * D[9][1])
				K[8] = r14
			end
			r14 = (r28 * D[5][1])
			r12 = fma(r8, D[4][2], r23)
			r23 = (r28 * D[6][1])
			r28 = r23
			if K[32] then
				K[29] = (r7 * D[9][2])
			end
			if K[27] then
				K[7] = (r3 * D[8][3])
			end
			r29 = fma(r8, D[5][2], r14)
			r14 = fma(r26, D[4][3], r12)
			r12 = fma(r8, D[6][2], r23)
			if K[32] then
				r8 = (r7 * D[10][2])
				r28 = r8
			end
			K[19] = r28
			if (not K[32]) then
				K[19] = 0
			end
			if K[27] then
				r28 = (r3 * D[9][3])
				r27 = r28
			end
			K[24] = r27
			if (not K[27]) then
				K[24] = 0
			end
			r27 = fma(r26, D[5][3], r29)
			K[23] = (r14 + D[4][4])
			if K[27] then
				K[26] = (r3 * D[10][3])
			end
			r3 = fma(r26, D[6][3], r12)
			K[20] = (r27 + D[5][4])
			K[15] = (r3 + D[6][4])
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
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, (-1), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[33] * r8)
			r8 = (K[10] * r7)
			r7 = r5
			r9 = r8
			r10 = (K[12] * r6)
			r6 = (r5 * K[16])
			r11 = (r5 * K[28])
			r12 = fma(r10, K[17], r6)
			r13 = (0.0 * r5)
			r14 = fma(r10, K[21], r11)
			r11 = fma(K[11], r8, r12)
			r12 = r6
			r6 = r13
			r15 = fma(0.0, r10, r13)
			r13 = (r5 * K[31])
			if K[9] then
				r12 = K[25]
			end
			r5 = fma(K[14], r8, r14)
			r14 = r12
			if (not K[9]) then
				r14 = 0
			end
			r12 = (0.0 + r11)
			r11 = fma(0.0, r8, r15)
			r15 = fma(r10, K[30], r13)
			if K[32] then
				r7 = K[13]
			end
			r13 = r7
			if (not K[32]) then
				r13 = 0
			end
			r7 = (0.0 + r5)
			r5 = (r12 * r14)
			r14 = r5
			if K[9] then
				r6 = K[18]
			end
			r10 = r6
			r6 = fma(r8, K[22], r15)
			r15 = fma(r7, r13, r5)
			if (not K[9]) then
				r10 = 0
			end
			r5 = (r12 * K[8])
			if K[32] then
				r9 = K[29]
			end
			r13 = r9
			if K[27] then
				r14 = K[7]
			end
			r9 = r14
			if (not K[32]) then
				r13 = 0
			end
			r14 = r13
			if (not K[27]) then
				r9 = 0
			end
			r8 = (0.0 + r6)
			r6 = (r12 * r10)
			r10 = fma(r7, r13, r5)
			r5 = fma(r8, r9, r15)
			r9 = (r11 + 1.0)
			if K[27] then
				r14 = K[26]
			end
			r11 = fma(r7, K[19], r6)
			r6 = r14
			if (not K[27]) then
				r6 = 0
			end
			r14 = fma(r8, K[24], r10)
			r10 = fma(K[23], r9, r5)
			r5 = fma(r8, r6, r11)
			r8 = fma(K[20], r9, r14)
			r14 = (r10 * W[0][1])
			r11 = (r10 * W[1][1])
			r6 = (r10 * W[9][1])
			r7 = fma(K[15], r9, r5)
			r5 = (r10 * W[2][1])
			r9 = fma(r8, W[0][2], r14)
			r14 = fma(r8, W[1][2], r11)
			r11 = (r10 * W[3][1])
			r15 = (r10 * W[8][1])
			r13 = fma(r8, W[9][2], r6)
			r6 = fma(r8, W[2][2], r5)
			r5 = fma(r7, W[0][3], r9)
			r9 = fma(r7, W[1][3], r14)
			r14 = fma(r8, W[3][2], r11)
			r11 = fma(r8, W[8][2], r15)
			r15 = fma(r7, W[9][3], r13)
			r13 = fma(r7, W[2][3], r6)
			r6 = (r5 + W[0][4])
			r5 = (r9 + W[1][4])
			r9 = fma(r7, W[3][3], r14)
			r14 = fma(r7, W[8][3], r11)
			r11 = (r13 + W[2][4])
			r13 = (r6 * W[7][1])
			r12 = (r6 * W[6][1])
			r6 = (r9 + W[3][4])
			r9 = (r15 + W[9][4])
			r15 = (r14 + W[8][4])
			r4 = r9
			r9 = (r11 + (-0.10000000149011612))
			r2 = r15
			r15 = fma(r5, W[7][2], r13)
			r13 = fma(r5, W[6][2], r12)
			r5 = (r10 * W[11][1])
			r10 = fma(r9, W[7][3], r15)
			r15 = fma(r9, W[6][3], r13)
			r13 = fma(r8, W[11][2], r5)
			r8 = fma(r6, W[7][4], r10)
			r10 = fma(r6, W[6][4], r15)
			r15 = (1.0 / r8)
			r8 = fma(r7, W[11][3], r13)
			r13 = (r8 + W[11][4])
			r3 = r13
			r8 = (r10 * r15)
			r10 = (r8 * r13)
			r1 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

