-- oink.industries
-- lua source: lua/zarev/vp/za0242/ew0242_crunch__kiba_ue.lua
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
			r2 = A.RandomAttr[1]
			r3 = A.RandomAttr[2]
			r4 = A.RandomAttr[3]
			r5 = A.ScaleAttr[1]
			r6 = A.ScaleAttr[2]
			r7 = A.ScaleAttr[3]
			r8 = mn(0.0, r2)
			r9 = (r2 + r3)
			r10 = (r8 + (-0.0))
			r8 = clamp(r10, 0.0, 1.0)
			r10 = (r3 + r4)
			r11 = (r2 + r4)
			r12 = fma(r9, 0.5, (-0.5))
			r9 = (r4 + (-0.5))
			r13 = fma(r10, 0.5, (-0.5))
			r10 = fma(r11, 0.5, (-0.5))
			r11 = (r8 + r5)
			r8 = (r7 * 1)
			r7 = (r3 * 2.0)
			r5 = (r12 * 0)
			r12 = floor(r7)
			r7 = (D[9][1] * D[9][1])
			r14 = (D[8][1] * D[8][1])
			r15 = (r6 * 1)
			r6 = (r13 * 0)
			r13 = fma(D[9][2], D[9][2], r7)
			r7 = fma(D[8][2], D[8][2], r14)
			r14 = (r2 * 2.0)
			r16 = floor(r14)
			r14 = (r4 * 2.0)
			r4 = floor(r14)
			r14 = (D[10][1] * D[10][1])
			K[23] = (r15 * D[3][3])
			r15 = fma(D[9][3], D[9][3], r13)
			r13 = fma(D[10][2], D[10][2], r14)
			r14 = (r10 * 0)
			r10 = fma(D[8][3], D[8][3], r7)
			r7 = (r4 < 0.0)
			r17 = (r7 and 1.0 or 0.0)
			r7 = (r4 > 0.0)
			r4 = (r7 and 1.0 or 0.0)
			r7 = fma(D[10][3], D[10][3], r13)
			r13 = (r16 < 0.0)
			r18 = (r13 and 1.0 or 0.0)
			r13 = (r16 > 0.0)
			r16 = (r13 and 1.0 or 0.0)
			r13 = (r12 < 0.0)
			r19 = (r13 and 1.0 or 0.0)
			r13 = (0.0 - r17)
			r17 = (r13 + r4)
			r4 = (r12 > 0.0)
			r12 = (r4 and 1.0 or 0.0)
			r4 = sqrt(r10)
			r13 = (0.0 - r18)
			r18 = (r13 + r16)
			r16 = A.InitRotateAttr[1]
			r13 = A.InitRotateAttr[2]
			r20 = A.InitRotateAttr[3]
			r21 = fma(r6, 2.0, 0)
			r6 = (0.0 - r19)
			r19 = (r6 + r12)
			r6 = r10
			r12 = r7
			r22 = sqrt(r15)
			r23 = (r19 * 0)
			K[8] = (r4 > 0.0)
			r4 = sqrt(r7)
			r19 = A.ScaleAttr[4]
			r24 = (r18 * 0)
			r18 = fma(r5, 2.0, 0)
			r5 = fma(r14, 2.0, 0)
			r14 = A.LocalVecAttr[1]
			r25 = A.LocalVecAttr[2]
			r26 = A.LocalVecAttr[3]
			K[31] = (r22 > 0.0)
			r22 = (r24 * r20)
			r27 = (r17 * 0)
			r17 = (r1 + D[2][4])
			K[10] = (r4 > 0.0)
			r4 = A.LocalPosAttr[1]
			r28 = A.LocalPosAttr[2]
			r29 = A.LocalPosAttr[3]
			r30 = (r18 * r23)
			r31 = (r5 * r24)
			r24 = fma(r22, (-2.0), r20)
			r20 = (r23 * r16)
			r23 = (r17 * r17)
			r22 = fma(r30, (-2.0), r18)
			r30 = (r21 * r27)
			r18 = (r27 * r13)
			r27 = fma(r20, (-2.0), r16)
			r20 = (r23 * 0)
			r23 = fma(r30, (-2.0), r21)
			r30 = fma(r18, (-2.0), r13)
			r13 = fma(r31, (-2.0), r5)
			r5 = fma(r9, 0, r24)
			r24 = (r2 + (-0.5))
			r2 = (r3 + (-0.5))
			r3 = (r20 * 0.5)
			r9 = (r3 * (-1))
			r3 = (r20 * 0.5)
			r31 = (r3 * 0)
			r3 = (r20 * 0.5)
			r20 = (r3 * 0)
			r3 = r31
			r18 = fma(r24, 0, r27)
			r27 = fma(r2, 0, r30)
			r30 = fma(r17, r14, r20)
			r14 = fma(r17, r25, r9)
			r25 = fma(r13, r1, r5)
			r13 = fma(r17, r26, r31)
			if K[8] then
				r26 = rsq(r10)
				r3 = r26
			end
			r26 = fma(r22, r1, r18)
			r18 = fma(r23, r1, r27)
			r23 = (r11 * 1)
			r11 = fma(r14, r19, r28)
			r14 = fma(r30, r19, r4)
			K[15] = (r8 * D[3][4])
			r8 = cos(r25)
			K[18] = (r23 * D[3][2])
			r23 = sin(r26)
			r30 = cos(r26)
			r26 = (r14 * D[6][1])
			r4 = sin(r18)
			r28 = (r14 * D[4][1])
			r27 = cos(r18)
			r18 = fma(r13, r19, r29)
			r19 = sin(r25)
			r25 = (r14 * D[5][1])
			r14 = fma(r11, D[6][2], r26)
			r26 = fma(r11, D[4][2], r28)
			if K[8] then
				r28 = (r3 * D[8][1])
				r6 = r28
			end
			r28 = fma(r11, D[5][2], r25)
			K[17] = r6
			if (not K[8]) then
				K[17] = 0
			end
			K[19] = (r8 * r30)
			r6 = fma(r18, D[6][3], r14)
			r14 = (r23 * r4)
			K[9] = (r8 * r4)
			r11 = (r4 * r30)
			r4 = (r23 * r27)
			r25 = (r27 * r30)
			K[12] = (r8 * r23)
			r23 = fma(r18, D[4][3], r26)
			r26 = fma(r18, D[5][3], r28)
			K[29] = (r8 * r27)
			K[30] = (0.0 - r19)
			r8 = (0.0 - r11)
			K[7] = fma(r19, r4, r8)
			K[27] = fma(r19, r14, r25)
			r8 = (0.0 - r4)
			K[20] = fma(r19, r11, r8)
			K[21] = fma(r19, r25, r14)
			r25 = K[19]
			if K[10] then
				r14 = rsq(r7)
				r25 = r14
			end
			if K[31] then
				K[16] = rsq(r15)
			end
			if K[8] then
				K[24] = (r3 * D[10][1])
			end
			if K[8] then
				K[28] = (r3 * D[9][1])
			end
			if K[10] then
				r3 = (r25 * D[8][3])
				r12 = r3
			end
			K[13] = r12
			if K[10] then
				K[14] = (r25 * D[9][3])
			end
			if K[10] then
				K[26] = (r25 * D[10][3])
			end
			if (not K[10]) then
				K[13] = 0
			end
			K[11] = (r23 + D[4][4])
			K[22] = (r26 + D[5][4])
			K[25] = (r6 + D[6][4])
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
		r2 = 0
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[23] * r5)
			r5 = nx
			r9 = ny
			r10 = (K[18] * r8)
			r8 = (K[15] * r7)
			r7 = r5
			r5 = r8
			r11 = (r6 * K[30])
			r12 = (0.0 * r6)
			r13 = (r6 * K[12])
			r14 = (r6 * K[19])
			r6 = (K[19] * r9)
			r9 = r6
			r6 = r11
			r15 = K[17]
			r16 = fma(r10, K[29], r11)
			r11 = fma(0.0, r10, r12)
			r12 = fma(r10, K[21], r14)
			if K[31] then
				r9 = K[16]
			end
			r14 = fma(r10, K[7], r13)
			r13 = fma(K[9], r8, r16)
			r16 = fma(K[20], r8, r12)
			if K[8] then
				r6 = K[24]
			end
			r12 = r6
			if K[8] then
				r7 = K[28]
			end
			r6 = (0.0 + r13)
			r13 = r7
			r7 = r6
			if (not K[8]) then
				r12 = 0
			end
			r10 = r12
			if (not K[8]) then
				r13 = 0
			end
			r17 = fma(0.0, r8, r11)
			r11 = fma(K[27], r8, r14)
			r8 = r13
			if K[31] then
				r14 = (r9 * D[8][2])
				r5 = r14
			end
			r14 = (r6 * K[17])
			r18 = r5
			if (not K[31]) then
				r18 = 0
			end
			r5 = (0.0 + r16)
			r16 = (r6 * r12)
			r12 = (r6 * r13)
			if K[10] then
				r8 = K[14]
			end
			r6 = r8
			if K[10] then
				r7 = K[26]
			end
			r8 = r7
			r7 = (0.0 + r11)
			r11 = fma(r5, r18, r14)
			if K[31] then
				r14 = (r9 * D[9][2])
				r10 = r14
			end
			r14 = r10
			if (not K[31]) then
				r14 = 0
			end
			if K[31] then
				r10 = (r9 * D[10][2])
				r15 = r10
			end
			r10 = r15
			if (not K[31]) then
				r10 = 0
			end
			r15 = (r17 + 1.0)
			r17 = fma(r7, K[13], r11)
			if (not K[10]) then
				r6 = 0
			end
			r11 = fma(r5, r14, r12)
			r12 = fma(r5, r10, r16)
			if (not K[10]) then
				r8 = 0
			end
			r5 = fma(K[11], r15, r17)
			r17 = fma(r7, r6, r11)
			r6 = fma(r7, r8, r12)
			r8 = (r5 * W[9][1])
			r7 = (r5 * W[11][1])
			r12 = (r5 * W[10][1])
			r11 = fma(K[22], r15, r17)
			r17 = (r5 * W[8][1])
			r5 = fma(K[25], r15, r6)
			r6 = fma(r11, W[9][2], r8)
			r8 = fma(r11, W[11][2], r7)
			r7 = fma(r11, W[10][2], r12)
			r12 = fma(r11, W[8][2], r17)
			r11 = fma(r5, W[9][3], r6)
			r6 = fma(r5, W[11][3], r8)
			r8 = fma(r5, W[10][3], r7)
			r7 = fma(r5, W[8][3], r12)
			r5 = (r11 + W[9][4])
			r11 = (r6 + W[11][4])
			r6 = (r8 + W[10][4])
			r8 = (r7 + W[8][4])
			r2 = r8
			r3 = r5
			r1 = r6
			r4 = r11
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

