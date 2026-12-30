-- oink.industries
-- lua source: lua/zarev/vp/za0250/ew0250_end__yuka_water.lua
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
			r4 = A.RandomAttr[1]
			r5 = (D[9][1] * D[9][1])
			r6 = (D[8][1] * D[8][1])
			r7 = (D[10][1] * D[10][1])
			r8 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[8][2], D[8][2], r6)
			r6 = fma(D[10][2], D[10][2], r7)
			r7 = A.ScaleAttr[1]
			r9 = A.ScaleAttr[2]
			r10 = A.ScaleAttr[3]
			r11 = fma(D[9][3], D[9][3], r8)
			r8 = fma(D[8][3], D[8][3], r5)
			r5 = (r4 + r2)
			r12 = (r2 + r3)
			r13 = (r4 + r3)
			r14 = (r2 * 2.0)
			r15 = floor(r14)
			r14 = (r3 * 2.0)
			r16 = (r9 * 1)
			r9 = floor(r14)
			r14 = (r4 * 2.0)
			r17 = floor(r14)
			r14 = fma(r5, 0.5, (-0.5))
			r5 = fma(r12, 0.5, (-0.5))
			r12 = fma(r13, 0.5, (-0.5))
			K[25] = (r16 * D[3][3])
			r16 = sqrt(r8)
			r13 = (r10 * 1)
			r10 = (r15 < 0.0)
			r18 = (r10 and 1.0 or 0.0)
			r10 = fma(D[10][3], D[10][3], r6)
			r6 = (r15 > 0.0)
			r15 = (r6 and 1.0 or 0.0)
			r6 = (r9 < 0.0)
			r19 = (r6 and 1.0 or 0.0)
			r6 = (r9 > 0.0)
			r9 = (r6 and 1.0 or 0.0)
			K[18] = (r13 * D[3][4])
			r13 = (0.0 - r18)
			r18 = (r13 + r15)
			r15 = mn(0.0, r4)
			r13 = (0.0 - r19)
			r19 = (r13 + r9)
			r13 = A.InitRotateAttr[1]
			r9 = A.InitRotateAttr[2]
			r6 = A.InitRotateAttr[3]
			r20 = sqrt(r11)
			r21 = (r17 < 0.0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = (r5 * 0)
			r5 = (r17 > 0.0)
			r17 = (r5 and 1.0 or 0.0)
			r5 = (r15 + (-0.0))
			r15 = clamp(r5, 0.0, 1.0)
			K[30] = (r16 > 0.0)
			r16 = (r12 * 0)
			r12 = A.ScaleAttr[4]
			r5 = (0.0 - r22)
			r22 = (r5 + r17)
			r17 = r11
			r5 = r10
			r23 = r8
			r24 = (r15 + r7)
			r15 = (r14 * 0)
			r14 = (r18 * 0)
			r18 = fma(r21, 2.0, 0.02617993950843811)
			r21 = fma(r16, 2.0, 0)
			r16 = fma(r15, 2.0, 0)
			r15 = (r14 * r13)
			r7 = (r19 * 0)
			r19 = (r22 * 0)
			r22 = (r16 * r14)
			r14 = A.LocalVecAttr[1]
			r25 = A.LocalVecAttr[2]
			r26 = A.LocalVecAttr[3]
			r27 = (r1 + D[2][4])
			K[28] = (r20 > 0.0)
			r20 = A.LocalPosAttr[1]
			r28 = A.LocalPosAttr[2]
			r29 = A.LocalPosAttr[3]
			r30 = fma(r15, (-2.0), r13)
			r13 = fma(r22, (-2.0), r16)
			r22 = (r27 * r27)
			r16 = (r21 * r19)
			r15 = (r18 * r7)
			r31 = (r7 * r9)
			r7 = (r19 * r6)
			r19 = (r4 + (-0.5))
			r4 = (r22 * 0)
			r22 = fma(r16, (-2.0), r21)
			r21 = fma(r15, (-2.0), r18)
			r18 = fma(r31, (-2.0), r9)
			r31 = fma(r7, (-2.0), r6)
			r6 = fma(r19, 0, r30)
			r30 = (r4 * 0.5)
			r19 = (r30 * (-1))
			r30 = (r4 * 0.5)
			r7 = (r30 * 0)
			r30 = (r3 + (-0.5))
			r3 = (r2 + (-0.5))
			r2 = (r4 * 0.5)
			r4 = (r2 * 0)
			r2 = fma(r30, 0, r31)
			r31 = sqrt(r10)
			r30 = fma(r3, 6.2831854820251465, r18)
			if K[28] then
				r18 = rsq(r11)
				r17 = r18
			end
			r18 = fma(r27, r14, r4)
			r4 = fma(r13, r1, r6)
			r13 = fma(r27, r25, r19)
			r25 = (r24 * 1)
			r24 = fma(r22, r1, r2)
			r22 = fma(r21, r1, r30)
			r1 = fma(r18, r12, r20)
			r20 = fma(r27, r26, r7)
			r26 = cos(r4)
			r7 = fma(r13, r12, r28)
			r13 = sin(r24)
			K[11] = (r25 * D[3][2])
			r25 = cos(r24)
			r24 = (r1 * D[6][1])
			r28 = sin(r22)
			r27 = (r1 * D[4][1])
			r18 = cos(r22)
			r22 = (r1 * D[5][1])
			K[29] = sin(r4)
			r4 = fma(r20, r12, r29)
			K[26] = (r31 > 0.0)
			r31 = fma(r7, D[6][2], r24)
			r24 = fma(r7, D[4][2], r27)
			r27 = fma(r7, D[5][2], r22)
			if K[26] then
				r22 = rsq(r10)
				r5 = r22
			end
			r22 = (r13 * r28)
			r10 = (r25 * r28)
			K[10] = (r26 * r28)
			r28 = (r18 * r13)
			r7 = (r25 * r18)
			K[12] = (r26 * r18)
			K[13] = (r26 * r25)
			K[14] = (r26 * r13)
			r26 = fma(r4, D[6][3], r31)
			r31 = (0.0 - r28)
			K[31] = fma(K[29], r10, r31)
			K[32] = fma(K[29], r7, r22)
			K[33] = fma(K[29], r22, r7)
			r22 = (0.0 - r10)
			K[8] = fma(K[29], r28, r22)
			r28 = K[31]
			if K[30] then
				r22 = rsq(r8)
				r28 = r22
			end
			r22 = fma(r4, D[4][3], r24)
			r24 = fma(r4, D[5][3], r27)
			if K[30] then
				r4 = (r28 * D[8][1])
				r23 = r4
			end
			K[16] = r23
			if K[30] then
				K[15] = (r28 * D[9][1])
			end
			if K[30] then
				K[27] = (r28 * D[10][1])
			end
			if (not K[30]) then
				K[16] = 0
			end
			r28 = K[16]
			if K[28] then
				K[20] = (r17 * D[8][2])
			end
			if K[28] then
				K[19] = (r17 * D[9][2])
			end
			if K[28] then
				K[7] = (r17 * D[10][2])
			end
			if K[26] then
				r17 = (r5 * D[8][3])
				r28 = r17
			end
			K[21] = r28
			if K[26] then
				K[23] = (r5 * D[9][3])
			end
			if K[26] then
				K[22] = (r5 * D[10][3])
			end
			if (not K[26]) then
				K[21] = 0
			end
			K[24] = (r22 + D[4][4])
			K[9] = (r24 + D[5][4])
			K[17] = (r26 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18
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
			r6 = (K[25] * r5)
			r5 = (K[18] * r7)
			r7 = r5
			r9 = nx
			r10 = ny
			r11 = (K[11] * r8)
			r8 = (0.0 * r6)
			r12 = r9
			r9 = (K[13] * r6)
			r13 = (K[31] * r6)
			r14 = (K[32] * r6)
			r6 = (K[32] * r10)
			r10 = fma(K[14], r11, r9)
			r9 = fma(K[33], r11, r13)
			r13 = fma(K[10], r5, r9)
			r9 = fma(0.0, r11, r8)
			r8 = r6
			if K[30] then
				r12 = K[15]
			end
			r6 = r12
			if K[30] then
				r8 = K[27]
			end
			r12 = fma(K[8], r11, r14)
			r11 = r8
			r8 = r12
			if (not K[30]) then
				r11 = 0
			end
			r14 = r11
			if (not K[30]) then
				r6 = 0
			end
			r15 = r6
			r16 = (0.0 - r5)
			r17 = fma(K[29], r16, r10)
			r16 = (0.0 + r13)
			r13 = fma(K[12], r5, r12)
			r12 = r16
			if K[28] then
				r8 = K[20]
			end
			r10 = (r16 * K[16])
			r18 = r8
			if (not K[28]) then
				r18 = 0
			end
			r8 = (0.0 + r17)
			r17 = fma(0.0, r5, r9)
			r5 = (r16 * r11)
			r11 = (r16 * r6)
			if K[28] then
				r12 = K[19]
			end
			r16 = r12
			if K[28] then
				r7 = K[7]
			end
			r12 = r7
			if K[26] then
				r15 = K[23]
			end
			r7 = r15
			if K[26] then
				r14 = K[22]
			end
			r15 = r14
			if (not K[28]) then
				r16 = 0
			end
			r14 = (0.0 + r13)
			r13 = fma(r8, r18, r10)
			if (not K[26]) then
				r7 = 0
			end
			r10 = (r17 + 1.0)
			r17 = fma(r8, r16, r11)
			if (not K[28]) then
				r12 = 0
			end
			r16 = fma(r14, K[21], r13)
			if (not K[26]) then
				r15 = 0
			end
			r13 = fma(r14, r7, r17)
			r17 = fma(r8, r12, r5)
			r12 = fma(K[24], r10, r16)
			r16 = fma(K[9], r10, r13)
			r13 = fma(r14, r15, r17)
			r14 = (r12 * W[9][1])
			r15 = (r12 * W[11][1])
			r17 = (r12 * W[10][1])
			r5 = (r12 * W[8][1])
			r12 = fma(K[17], r10, r13)
			r10 = fma(r16, W[9][2], r14)
			r14 = fma(r16, W[11][2], r15)
			r15 = fma(r16, W[10][2], r17)
			r17 = fma(r16, W[8][2], r5)
			r5 = fma(r12, W[9][3], r10)
			r10 = fma(r12, W[11][3], r14)
			r14 = fma(r12, W[10][3], r15)
			r15 = fma(r12, W[8][3], r17)
			r17 = (r5 + W[9][4])
			r5 = (r10 + W[11][4])
			r10 = (r14 + W[10][4])
			r14 = (r15 + W[8][4])
			r3 = r14
			r4 = r17
			r1 = r10
			r2 = r5
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

