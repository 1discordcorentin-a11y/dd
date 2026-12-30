-- oink.industries
-- lua source: lua/zarev/vp/za0060/ew0060_end__add_pink.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33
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
			r3 = A.RandomAttr[3]
			r4 = A.RandomAttr[2]
			r5 = (D[9][1] * D[9][1])
			r6 = (D[8][1] * D[8][1])
			r7 = (D[10][1] * D[10][1])
			r8 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[8][2], D[8][2], r6)
			r6 = A.ScaleAttr[1]
			r9 = A.ScaleAttr[2]
			r10 = A.ScaleAttr[3]
			r11 = fma(D[10][2], D[10][2], r7)
			r7 = (r2 * 2.0)
			r12 = (r2 + r3)
			r13 = floor(r7)
			r7 = fma(D[9][3], D[9][3], r8)
			r8 = (r3 + (-0.5))
			r14 = fma(r12, 0.5, (-0.5))
			r12 = (r2 + r4)
			r15 = (r4 + r3)
			r16 = mn(0.0, r2)
			r17 = (r3 * 2.0)
			r3 = fma(r12, 0.5, (-0.5))
			r12 = floor(r17)
			r17 = fma(r15, 0.5, (-0.5))
			r15 = fma(D[8][3], D[8][3], r5)
			r5 = (r4 * 2.0)
			r18 = (r16 + (-0.0))
			r16 = clamp(r18, 0.0, 1.0)
			r18 = fma(D[10][3], D[10][3], r11)
			r11 = floor(r5)
			r5 = (r10 * 1)
			r10 = sqrt(r7)
			r19 = (r3 * 0)
			r3 = (r16 + r6)
			r6 = sqrt(r18)
			r16 = (r17 * 0)
			K[7] = (r5 * D[3][4])
			r5 = sqrt(r15)
			r17 = (r14 * 0)
			r14 = (r12 < 0.0)
			r20 = (r14 and 1.0 or 0.0)
			r14 = (r12 > 0.0)
			r12 = (r14 and 1.0 or 0.0)
			r14 = (r9 * 1)
			r9 = (r11 < 0.0)
			r21 = (r9 and 1.0 or 0.0)
			r9 = (r11 > 0.0)
			r11 = (r9 and 1.0 or 0.0)
			r9 = (r13 < 0.0)
			r22 = (r9 and 1.0 or 0.0)
			r9 = (r13 > 0.0)
			r13 = (r9 and 1.0 or 0.0)
			r9 = (0.0 - r20)
			r20 = (r9 + r12)
			r12 = (0.0 - r21)
			r21 = (r12 + r11)
			r11 = r15
			r12 = r7
			r9 = r18
			K[17] = (r5 > 0.0)
			r5 = (r10 > 0.0)
			r10 = A.InitRotateAttr[1]
			r23 = A.InitRotateAttr[2]
			r24 = A.InitRotateAttr[3]
			r25 = (0.0 - r22)
			r22 = (r25 + r13)
			r25 = (r21 * 0)
			K[32] = (r6 > 0.0)
			r6 = fma(r19, 2.0, 0)
			r19 = A.ScaleAttr[4]
			r21 = (r22 * 0)
			r22 = fma(r16, 2.0, 0)
			r16 = fma(r17, 2.0, 0)
			r17 = (r20 * 0)
			r20 = A.LocalVecAttr[1]
			r13 = A.LocalVecAttr[2]
			r26 = A.LocalVecAttr[3]
			r27 = (r6 * r25)
			r28 = (r16 * r21)
			r29 = A.LocalPosAttr[1]
			r30 = A.LocalPosAttr[2]
			r31 = A.LocalPosAttr[3]
			r32 = fma(r27, (-2.0), r6)
			r6 = (r1 + D[2][4])
			r27 = (r21 * r24)
			r21 = (r25 * r10)
			r25 = (r17 * r23)
			r33 = fma(r28, (-2.0), r16)
			r16 = (r6 * r6)
			r28 = fma(r27, (-2.0), r24)
			r24 = (r22 * r17)
			r17 = fma(r21, (-2.0), r10)
			r10 = fma(r25, (-2.0), r23)
			r23 = (r16 * 0)
			r16 = (r4 + (-0.5))
			r4 = fma(r8, 0, r28)
			r8 = fma(r24, (-2.0), r22)
			r24 = (r2 + (-0.5))
			r2 = (r23 * 0.5)
			r22 = (r2 * 0)
			r2 = (r23 * 0.5)
			r28 = (r2 * (-1))
			r2 = (r23 * 0.5)
			r23 = (r2 * 0)
			r2 = (r3 * 1)
			if K[17] then
				r3 = rsq(r15)
				r11 = r3
			end
			r3 = fma(r24, 0, r17)
			r17 = r11
			if r5 then
				r24 = rsq(r7)
				r12 = r24
			end
			r24 = fma(r16, 0, r10)
			r10 = r12
			if K[32] then
				r12 = rsq(r18)
				r9 = r12
			end
			r12 = fma(r6, r20, r22)
			r20 = fma(r6, r26, r23)
			r23 = fma(r33, r1, r4)
			K[28] = (r2 * D[3][2])
			r2 = fma(r32, r1, r3)
			r3 = fma(r8, r1, r24)
			r24 = fma(r6, r13, r28)
			r6 = fma(r12, r19, r29)
			r12 = cos(r23)
			r29 = fma(r20, r19, r31)
			r20 = sin(r23)
			r23 = fma(r24, r19, r30)
			r19 = sin(r2)
			r30 = cos(r2)
			r2 = (r6 * D[6][1])
			r24 = cos(r3)
			r31 = (r6 * D[4][1])
			r28 = sin(r3)
			r3 = (r6 * D[5][1])
			if (not r5) then
				r10 = 0
			end
			r6 = fma(r23, D[6][2], r2)
			r2 = fma(r23, D[4][2], r31)
			r31 = fma(r23, D[5][2], r3)
			K[22] = (r14 * D[3][3])
			K[11] = (r12 * r19)
			K[12] = (r12 * r30)
			r14 = (r19 * r24)
			K[13] = (r12 * r24)
			r23 = (r30 * r24)
			r24 = (r30 * r28)
			r30 = (r19 * r28)
			K[31] = (r12 * r28)
			r28 = fma(r29, D[6][3], r6)
			r6 = fma(r29, D[4][3], r2)
			r2 = fma(r29, D[5][3], r31)
			K[33] = (0.0 - r20)
			K[9] = fma(r20, r23, r30)
			K[10] = fma(r20, r30, r23)
			r30 = (0.0 - r24)
			K[24] = fma(r20, r14, r30)
			r30 = (0.0 - r14)
			K[26] = fma(r20, r24, r30)
			K[29] = (r6 + D[4][4])
			r6 = K[10]
			r30 = K[9]
			K[25] = r10
			if K[17] then
				r24 = (r11 * D[10][1])
				r6 = r24
			end
			K[30] = r6
			if K[17] then
				K[8] = (r11 * D[9][1])
			end
			if (not K[17]) then
				K[30] = 0
			end
			if K[17] then
				K[15] = (r11 * D[8][1])
			end
			K[21] = (r2 + D[5][4])
			r2 = (K[29] * W[11][1])
			if r5 then
				r11 = (r10 * D[8][2])
				r30 = r11
			end
			K[20] = r30
			if r5 then
				r30 = (r10 * D[9][2])
				r17 = r30
			end
			r30 = (K[29] * W[10][1])
			K[16] = r17
			if r5 then
				r17 = (r10 * D[10][2])
				K[25] = r17
			end
			if (not r5) then
				K[16] = 0
			end
			if (not r5) then
				K[20] = 0
			end
			K[19] = (r28 + D[6][4])
			r28 = fma(K[21], W[11][2], r2)
			r2 = fma(K[21], W[10][2], r30)
			r30 = r28
			if K[32] then
				K[34] = (r9 * D[8][3])
			end
			r5 = fma(K[19], W[11][3], r28)
			r28 = fma(K[19], W[10][3], r2)
			if K[32] then
				K[23] = (r9 * D[9][3])
			end
			r2 = (r5 + W[11][4])
			r5 = (r28 + W[10][4])
			if K[32] then
				r28 = (r9 * D[10][3])
				r30 = r28
			end
			K[27] = r30
			if (not K[32]) then
				K[27] = 0
			end
			r30 = fma(0.0, r5, r2)
			r28 = (1.0 / r30)
			r30 = fma(0.0, r2, r5)
			r2 = (r30 * r28)
			r30 = (0.0 - W[18][2])
			r28 = fma(r2, W[18][4], r30)
			r30 = (1.0 / r28)
			r28 = (0.0 - W[18][3])
			r2 = fma(r30, r28, 0)
			r30 = (r2 * 0.10000000000000001)
			r2 = clamp(r30, 0.0, 1.0)
			K[14] = (r2 <= 0.0)
			if (not K[14]) then
			else
				K[18] = (W[18][2] * 5.0)
			end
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
			r5 = (K[7] * r7)
			r7 = r5
			r9 = (K[28] * r6)
			r6 = (K[22] * r8)
			r8 = (r6 * K[33])
			r10 = (0.0 * r6)
			r11 = (r6 * K[12])
			r12 = (r6 * K[11])
			r6 = fma(r9, K[13], r8)
			r8 = fma(r9, K[9], r11)
			r11 = fma(0.0, r9, r10)
			r10 = fma(r9, K[24], r12)
			r9 = fma(K[31], r5, r6)
			r12 = fma(K[26], r5, r8)
			r8 = fma(0.0, r5, r11)
			r13 = fma(K[10], r5, r10)
			r10 = r11
			r11 = r6
			if K[17] then
				r7 = K[8]
			end
			r6 = r7
			if (not K[17]) then
				r6 = 0
			end
			r7 = (0.0 + r9)
			if K[17] then
				r10 = K[15]
			end
			r9 = r10
			if (not K[17]) then
				r9 = 0
			end
			r10 = (r7 * K[30])
			r5 = (r7 * r6)
			r6 = (0.0 + r12)
			r12 = (r7 * r9)
			r7 = r12
			if K[32] then
				r11 = K[34]
			end
			r9 = fma(r6, K[25], r10)
			r10 = fma(r6, K[16], r5)
			r5 = fma(r6, K[20], r12)
			r6 = r11
			if (not K[32]) then
				r6 = 0
			end
			r11 = (0.0 + r13)
			if K[32] then
				r7 = K[23]
			end
			r13 = r7
			if (not K[32]) then
				r13 = 0
			end
			r7 = (r8 + 1.0)
			r8 = fma(r11, r6, r5)
			r6 = fma(r11, r13, r10)
			r10 = fma(K[29], r7, r8)
			r8 = fma(r11, K[27], r9)
			r9 = fma(K[21], r7, r6)
			r6 = (r10 * W[9][1])
			r11 = (r10 * W[8][1])
			r13 = fma(K[19], r7, r8)
			r8 = fma(r9, W[9][2], r6)
			r6 = fma(r9, W[8][2], r11)
			r11 = (r10 * W[10][1])
			r7 = fma(r13, W[9][3], r8)
			r8 = (r10 * W[11][1])
			r10 = fma(r13, W[8][3], r6)
			r6 = fma(r9, W[10][2], r11)
			r11 = (r7 + W[9][4])
			r7 = fma(r9, W[11][2], r8)
			r9 = (r10 + W[8][4])
			r10 = fma(r13, W[10][3], r6)
			r6 = fma(r13, W[11][3], r7)
			r13 = (r10 + W[10][4])
			r10 = (r6 + W[11][4])
			r4 = r9
			r3 = r11
			r1 = r13
			r2 = r10
			if (not K[14]) then
			else
				r1 = K[18]
				r3 = 0
				r4 = 0
			end
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

