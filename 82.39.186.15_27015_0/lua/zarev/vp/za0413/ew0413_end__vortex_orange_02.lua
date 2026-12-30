-- oink.industries
-- lua source: lua/zarev/vp/za0413/ew0413_end__vortex_orange_02.lua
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
			r7 = (r12 * 0)
			r12 = (D[9][1] * D[9][1])
			r5 = (r13 * 0)
			r13 = (D[8][1] * D[8][1])
			r14 = (D[10][1] * D[10][1])
			r15 = fma(D[9][2], D[9][2], r12)
			r12 = (r6 * 1)
			r6 = (r3 * 2.0)
			r16 = (r4 * 2.0)
			r4 = floor(r6)
			r6 = fma(D[8][2], D[8][2], r13)
			r13 = floor(r16)
			r16 = fma(D[10][2], D[10][2], r14)
			r14 = (r2 * 2.0)
			r17 = floor(r14)
			r14 = fma(D[8][3], D[8][3], r6)
			r6 = (r10 * 0)
			r10 = (r4 < 0.0)
			r18 = (r10 and 1.0 or 0.0)
			r10 = (r4 > 0.0)
			r4 = (r10 and 1.0 or 0.0)
			r10 = sqrt(r14)
			r19 = (r13 < 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = (r13 > 0.0)
			r13 = (r19 and 1.0 or 0.0)
			K[31] = (r12 * D[3][3])
			r12 = (0.0 - r18)
			r18 = (r12 + r4)
			r12 = (r17 < 0.0)
			r4 = (r12 and 1.0 or 0.0)
			r12 = fma(D[9][3], D[9][3], r15)
			r15 = r14
			r14 = sqrt(r12)
			K[15] = (r10 > 0.0)
			r10 = A.InitRotateAttr[1]
			r19 = A.InitRotateAttr[2]
			r21 = A.InitRotateAttr[3]
			r22 = fma(D[10][3], D[10][3], r16)
			r16 = r22
			r23 = (r17 > 0.0)
			r17 = (r23 and 1.0 or 0.0)
			r23 = sqrt(r22)
			r24 = A.ScaleAttr[4]
			r25 = (0.0 - r20)
			r20 = (r25 + r13)
			r13 = (r18 * 0)
			r18 = (0.0 - r4)
			r4 = (r18 + r17)
			r17 = fma(r5, 2.0, 0)
			r5 = fma(r6, 2.0, 0)
			r6 = (r4 * 0)
			r4 = fma(r7, 2.0, 0)
			r7 = A.LocalVecAttr[1]
			r18 = A.LocalVecAttr[2]
			r25 = A.LocalVecAttr[3]
			K[26] = (r23 > 0.0)
			K[16] = (r14 > 0.0)
			r14 = (r6 * r21)
			r23 = (r20 * 0)
			r20 = A.LocalPosAttr[1]
			r26 = A.LocalPosAttr[2]
			r27 = A.LocalPosAttr[3]
			r28 = (r1 + D[2][4])
			r29 = (r4 * r13)
			r30 = (r5 * r6)
			r6 = (r13 * r10)
			r13 = fma(r14, (-2.0), r21)
			r21 = (r28 * r28)
			r14 = fma(r29, (-2.0), r4)
			r29 = (r17 * r23)
			r4 = (r23 * r19)
			r23 = fma(r6, (-2.0), r10)
			r6 = (r21 * 0)
			r21 = fma(r29, (-2.0), r17)
			r29 = fma(r4, (-2.0), r19)
			r19 = fma(r30, (-2.0), r5)
			r30 = fma(r9, 0, r13)
			r9 = (r3 + (-0.5))
			r3 = (r2 + (-0.5))
			r2 = (r6 * 0.5)
			r13 = (r2 * (-1))
			r2 = (r6 * 0.5)
			r5 = (r2 * 0)
			r2 = (r6 * 0.5)
			r6 = (r2 * 0)
			r2 = fma(r3, 0, r23)
			if K[26] then
				r3 = rsq(r22)
				r16 = r3
			end
			r3 = fma(r9, 0, r29)
			r29 = fma(r28, r7, r6)
			r6 = fma(r28, r18, r13)
			r13 = fma(r19, r1, r30)
			r19 = fma(r28, r25, r5)
			r25 = fma(r14, r1, r2)
			r2 = fma(r21, r1, r3)
			r21 = (r11 * 1)
			r11 = fma(r6, r24, r26)
			r6 = fma(r29, r24, r20)
			r29 = fma(r19, r24, r27)
			r24 = cos(r13)
			r19 = sin(r13)
			K[21] = (r21 * D[3][2])
			r21 = sin(r25)
			r13 = cos(r25)
			r25 = (r6 * D[6][1])
			r27 = cos(r2)
			r20 = (r6 * D[4][1])
			r26 = sin(r2)
			r2 = (r6 * D[5][1])
			K[8] = (r8 * D[3][4])
			r8 = r27
			if (not K[15]) then
				r15 = 0
			end
			r6 = fma(r11, D[6][2], r25)
			r25 = fma(r11, D[4][2], r20)
			r20 = fma(r11, D[5][2], r2)
			K[18] = (r24 * r21)
			K[19] = (r24 * r13)
			r2 = fma(r29, D[6][3], r6)
			r6 = (r21 * r27)
			r11 = (r21 * r26)
			K[10] = (r24 * r26)
			r21 = (r26 * r13)
			r26 = (r27 * r13)
			r13 = fma(r29, D[4][3], r25)
			r25 = fma(r29, D[5][3], r20)
			K[13] = (r24 * r27)
			K[14] = r15
			if K[15] then
				r24 = rsq(r15)
				r8 = r24
			end
			K[30] = (0.0 - r19)
			r24 = (0.0 - r21)
			K[7] = fma(r19, r6, r24)
			K[29] = fma(r19, r26, r11)
			r24 = (0.0 - r6)
			K[22] = fma(r19, r21, r24)
			K[23] = fma(r19, r11, r26)
			r26 = K[23]
			if K[16] then
				K[11] = rsq(r12)
			end
			if K[15] then
				r12 = (r8 * D[8][1])
				K[14] = r12
			end
			r12 = K[14]
			if K[15] then
				K[24] = (r8 * D[10][1])
			end
			if K[15] then
				K[9] = (r8 * D[9][1])
			end
			if K[26] then
				r8 = (r16 * D[8][3])
				r12 = r8
			end
			K[27] = r12
			if (not K[26]) then
				K[27] = 0
			end
			if K[26] then
				r12 = (r16 * D[9][3])
				r26 = r12
			end
			K[28] = r26
			if K[26] then
				K[12] = (r16 * D[10][3])
			end
			if (not K[26]) then
				K[28] = 0
			end
			K[25] = (r13 + D[4][4])
			K[20] = (r25 + D[5][4])
			K[17] = (r2 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[31] * r8)
			r8 = nx
			r9 = (K[21] * r6)
			r6 = r8
			r8 = (K[8] * r7)
			r7 = r8
			r10 = (r5 * K[30])
			r11 = (0.0 * r5)
			r12 = (r5 * K[19])
			r13 = (r5 * K[18])
			r5 = fma(r9, K[13], r10)
			r14 = fma(0.0, r9, r11)
			r15 = r11
			r11 = r10
			if K[16] then
				r15 = K[11]
			end
			r10 = fma(r9, K[29], r12)
			r12 = fma(K[10], r8, r5)
			r5 = fma(r9, K[7], r13)
			r9 = fma(K[22], r8, r10)
			r10 = (0.0 + r12)
			if K[15] then
				r6 = K[24]
			end
			r12 = r6
			if (not K[15]) then
				r12 = 0
			end
			if K[15] then
				r11 = K[9]
			end
			r6 = fma(0.0, r8, r14)
			r14 = fma(K[23], r8, r5)
			r8 = r11
			if (not K[15]) then
				r8 = 0
			end
			r11 = r8
			if K[16] then
				r5 = (r15 * D[8][2])
				r7 = r5
			end
			r5 = r7
			if (not K[16]) then
				r5 = 0
			end
			r7 = (0.0 + r9)
			r9 = (r10 * K[14])
			r13 = (r10 * r12)
			r12 = (r10 * r8)
			r8 = r5
			r10 = r9
			if K[16] then
				r16 = (r15 * D[9][2])
				r11 = r16
			end
			r16 = r11
			r11 = fma(r7, r5, r9)
			if (not K[16]) then
				r16 = 0
			end
			r5 = (0.0 + r14)
			if K[16] then
				r14 = (r15 * D[10][2])
				r8 = r14
			end
			r14 = r8
			if (not K[16]) then
				r14 = 0
			end
			if K[26] then
				r10 = K[12]
			end
			r8 = r10
			r10 = (r6 + 1.0)
			r6 = fma(r7, r16, r12)
			r12 = fma(r5, K[27], r11)
			r11 = fma(r7, r14, r13)
			if (not K[26]) then
				r8 = 0
			end
			r7 = fma(r5, K[28], r6)
			r6 = fma(K[25], r10, r12)
			r12 = fma(r5, r8, r11)
			r11 = fma(K[20], r10, r7)
			r7 = (r6 * W[9][1])
			r8 = (r6 * W[8][1])
			r5 = fma(K[17], r10, r12)
			r10 = (r6 * W[10][1])
			r12 = fma(r11, W[9][2], r7)
			r7 = fma(r11, W[8][2], r8)
			r8 = (r6 * W[11][1])
			r6 = fma(r11, W[10][2], r10)
			r10 = fma(r5, W[9][3], r12)
			r12 = fma(r5, W[8][3], r7)
			r7 = fma(r5, W[10][3], r6)
			r6 = (r10 + W[9][4])
			r10 = fma(r11, W[11][2], r8)
			r11 = (r12 + W[8][4])
			r12 = (r7 + W[10][4])
			r7 = fma(r5, W[11][3], r10)
			r5 = (r7 + W[11][4])
			r4 = r11
			r3 = r6
			r1 = r12
			r2 = r5
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

