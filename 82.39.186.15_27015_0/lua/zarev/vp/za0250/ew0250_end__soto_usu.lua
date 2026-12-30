-- oink.industries
-- lua source: lua/zarev/vp/za0250/ew0250_end__soto_usu.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32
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
			r8 = (D[9][1] * D[9][1])
			r9 = mn(0.0, r2)
			r10 = (r2 + r3)
			r11 = (r9 + (-0.0))
			r9 = clamp(r11, 0.0, 1.0)
			r11 = (r3 + r4)
			r12 = (r2 + r4)
			r13 = fma(r10, 0.5, (-0.5))
			r10 = fma(r11, 0.5, (-0.5))
			r11 = fma(r12, 0.5, (-0.5))
			r12 = (r9 + r5)
			r9 = (r6 * 1)
			r6 = (r13 * 0)
			r13 = (r10 * 0)
			r10 = (D[8][1] * D[8][1])
			r5 = (r7 * 1)
			r7 = fma(D[9][2], D[9][2], r8)
			r8 = fma(D[8][2], D[8][2], r10)
			r10 = (r4 * 2.0)
			r14 = (r3 * 2.0)
			r15 = floor(r10)
			r10 = floor(r14)
			r14 = (r2 * 2.0)
			r16 = (D[10][1] * D[10][1])
			r17 = floor(r14)
			r14 = fma(D[8][3], D[8][3], r8)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = fma(D[10][2], D[10][2], r16)
			r16 = (r15 < 0.0)
			r18 = (r16 and 1.0 or 0.0)
			r16 = (r15 > 0.0)
			r15 = (r16 and 1.0 or 0.0)
			K[30] = (r9 * D[3][3])
			r9 = (r10 < 0.0)
			r16 = (r9 and 1.0 or 0.0)
			r9 = (r10 > 0.0)
			r10 = (r9 and 1.0 or 0.0)
			r9 = sqrt(r14)
			r19 = fma(D[10][3], D[10][3], r7)
			r7 = (r17 < 0.0)
			r20 = (r7 and 1.0 or 0.0)
			r7 = (0.0 - r16)
			r16 = (r7 + r10)
			r10 = A.InitRotateAttr[1]
			r7 = A.InitRotateAttr[2]
			r21 = A.InitRotateAttr[3]
			r22 = (r17 > 0.0)
			r17 = (r22 and 1.0 or 0.0)
			r22 = r8
			r23 = r14
			r24 = r19
			r25 = sqrt(r8)
			r26 = (0.0 - r18)
			r18 = (r26 + r15)
			K[24] = (r9 > 0.0)
			r9 = (r11 * 0)
			r11 = sqrt(r19)
			r26 = (0.0 - r20)
			r20 = (r26 + r17)
			r26 = (r16 * 0)
			r16 = fma(r6, 2.0, 0)
			r6 = fma(r13, 2.0, 0.01745329238474369)
			r13 = (r20 * 0)
			r20 = A.ScaleAttr[4]
			r17 = fma(r9, 2.0, 0)
			r9 = (r16 * r26)
			r15 = (r18 * 0)
			K[17] = (r25 > 0.0)
			r25 = A.LocalVecAttr[1]
			r18 = A.LocalVecAttr[2]
			r27 = A.LocalVecAttr[3]
			r28 = (r1 + D[2][4])
			K[9] = (r11 > 0.0)
			r11 = A.LocalPosAttr[1]
			r29 = A.LocalPosAttr[2]
			r30 = A.LocalPosAttr[3]
			r31 = (r13 * r21)
			r32 = fma(r9, (-2.0), r16)
			r9 = (r4 + (-0.5))
			r4 = (r17 * r13)
			r13 = (r28 * r28)
			r16 = fma(r31, (-2.0), r21)
			r31 = (r6 * r15)
			r21 = (r15 * r7)
			r15 = (r26 * r10)
			r26 = fma(r4, (-2.0), r17)
			r4 = fma(r31, (-2.0), r6)
			r31 = (r13 * 0)
			r13 = fma(r21, (-2.0), r7)
			r7 = fma(r15, (-2.0), r10)
			r10 = fma(r9, 0, r16)
			r9 = (r2 + (-0.5))
			r2 = (r3 + (-0.5))
			r3 = (r31 * 0.5)
			r16 = (r3 * (-1))
			r3 = (r31 * 0.5)
			r15 = (r3 * 0)
			r3 = (r31 * 0.5)
			r31 = (r3 * 0)
			r3 = fma(r9, 0, r7)
			if K[17] then
				r9 = rsq(r8)
				r22 = r9
			end
			r9 = fma(r2, 0, r13)
			r13 = fma(r26, r1, r10)
			r10 = fma(r28, r25, r31)
			r31 = fma(r28, r18, r16)
			r16 = fma(r28, r27, r15)
			r27 = fma(r32, r1, r3)
			r32 = fma(r4, r1, r9)
			r4 = (r12 * 1)
			r12 = fma(r10, r20, r11)
			K[25] = (r5 * D[3][4])
			r5 = fma(r31, r20, r29)
			r29 = sin(r13)
			K[32] = (r4 * D[3][2])
			r4 = cos(r27)
			r31 = sin(r27)
			r27 = (r12 * D[6][1])
			r10 = cos(r13)
			r11 = (r12 * D[5][1])
			r9 = cos(r32)
			r1 = sin(r32)
			r32 = (r12 * D[4][1])
			r12 = r13
			if K[24] then
				r13 = rsq(r14)
				r12 = r13
			end
			r13 = fma(r16, r20, r30)
			r30 = fma(r5, D[6][2], r27)
			r27 = fma(r5, D[5][2], r11)
			if (not K[24]) then
				r23 = 0
			end
			K[28] = (0.0 - r29)
			r11 = fma(r5, D[4][2], r32)
			r32 = fma(r13, D[6][3], r30)
			K[21] = (r10 * r4)
			r30 = (r4 * r9)
			r5 = (r31 * r9)
			K[10] = (r10 * r9)
			r9 = (r31 * r1)
			r20 = (r4 * r1)
			K[11] = (r10 * r31)
			K[12] = (r10 * r1)
			r10 = K[10]
			K[33] = r23
			r23 = r5
			r1 = r11
			if K[9] then
				r31 = rsq(r19)
				r10 = r31
			end
			K[22] = fma(r29, r30, r9)
			r31 = (0.0 - r20)
			K[23] = fma(r29, r5, r31)
			r31 = (0.0 - r5)
			K[27] = fma(r29, r20, r31)
			K[26] = fma(r29, r9, r30)
			if K[24] then
				r29 = (r12 * D[8][1])
				K[33] = r29
			end
			r29 = K[33]
			if K[17] then
				K[16] = (r22 * D[8][2])
			end
			if K[24] then
				K[29] = (r12 * D[9][1])
			end
			if K[17] then
				r9 = (r22 * D[9][2])
				r24 = r9
			end
			K[7] = r24
			if K[9] then
				r24 = (r10 * D[8][3])
				r29 = r24
			end
			K[31] = r29
			if (not K[17]) then
				K[7] = 0
			end
			if (not K[9]) then
				K[31] = 0
			end
			if K[17] then
				K[8] = (r22 * D[10][2])
			end
			if K[24] then
				r22 = (r12 * D[10][1])
				r23 = r22
			end
			K[19] = r23
			if (not K[24]) then
				K[19] = 0
			end
			r23 = fma(r13, D[4][3], r11)
			if K[9] then
				K[14] = (r10 * D[9][3])
			end
			r11 = fma(r13, D[5][3], r27)
			K[18] = (r23 + D[4][4])
			if K[9] then
				r23 = (r10 * D[10][3])
				r1 = r23
			end
			K[20] = r1
			if (not K[9]) then
				K[20] = 0
			end
			K[13] = (r11 + D[5][4])
			K[15] = (r32 + D[6][4])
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
			r6 = (K[30] * r5)
			r5 = (K[25] * r7)
			r7 = r5
			r9 = (K[32] * r8)
			r8 = r9
			r10 = (r6 * K[28])
			r11 = (r6 * K[21])
			r12 = fma(r9, K[10], r10)
			r10 = (r6 * K[11])
			r13 = (0.0 * r6)
			r6 = fma(K[12], r5, r12)
			r12 = fma(r9, K[22], r11)
			r11 = r12
			r14 = fma(r9, K[23], r10)
			r10 = (0.0 + r6)
			r6 = fma(K[27], r5, r12)
			r12 = fma(0.0, r9, r13)
			if K[17] then
				r8 = K[16]
			end
			r13 = r8
			if K[24] then
				r11 = K[29]
			end
			r8 = r11
			if (not K[17]) then
				r13 = 0
			end
			r11 = (r10 * K[33])
			r9 = (0.0 + r6)
			r6 = r13
			if (not K[24]) then
				r8 = 0
			end
			r15 = fma(K[26], r5, r14)
			r14 = fma(r9, r13, r11)
			r13 = (r10 * r8)
			r8 = (0.0 + r15)
			r15 = fma(0.0, r5, r12)
			if K[17] then
				r7 = K[8]
			end
			r5 = r7
			r7 = fma(r9, K[7], r13)
			r13 = fma(r8, K[31], r14)
			if K[9] then
				r6 = K[14]
			end
			r14 = r6
			if (not K[17]) then
				r5 = 0
			end
			if (not K[9]) then
				r14 = 0
			end
			r6 = (r10 * K[19])
			r10 = (r15 + 1.0)
			r15 = fma(r8, r14, r7)
			r14 = fma(r9, r5, r6)
			r6 = fma(K[18], r10, r13)
			r13 = fma(r8, K[20], r14)
			r8 = fma(K[13], r10, r15)
			r15 = (r6 * W[11][1])
			r14 = (r6 * W[9][1])
			r9 = (r6 * W[8][1])
			r5 = (r6 * W[10][1])
			r6 = fma(K[15], r10, r13)
			r13 = fma(r8, W[11][2], r15)
			r15 = fma(r8, W[9][2], r14)
			r14 = fma(r8, W[8][2], r9)
			r9 = fma(r8, W[10][2], r5)
			r8 = fma(r6, W[11][3], r13)
			r13 = fma(r6, W[9][3], r15)
			r15 = fma(r6, W[8][3], r14)
			r14 = fma(r6, W[10][3], r9)
			r6 = (r8 + W[11][4])
			r8 = (r13 + W[9][4])
			r13 = (r15 + W[8][4])
			r15 = (r14 + W[10][4])
			r3 = r13
			r4 = r8
			r1 = r15
			r2 = r6
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

