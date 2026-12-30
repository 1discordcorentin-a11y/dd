-- oink.industries
-- lua source: lua/zarev/vp/za0063/ew0063_beam__tubu.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36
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
			r5 = (D[8][1] * D[8][1])
			r6 = (D[9][1] * D[9][1])
			r7 = fma(D[8][2], D[8][2], r5)
			r5 = (D[10][1] * D[10][1])
			r8 = (r2 * 2.0)
			r9 = fma(D[9][2], D[9][2], r6)
			r6 = A.ScaleAttr[1]
			r10 = A.ScaleAttr[2]
			r11 = A.ScaleAttr[3]
			r12 = floor(r8)
			r8 = (r3 * 2.0)
			r13 = (r4 * 2.0)
			r14 = floor(r8)
			r8 = fma(D[10][2], D[10][2], r5)
			r5 = floor(r13)
			r13 = mn(0.0, r4)
			r15 = fma(D[9][3], D[9][3], r9)
			r9 = (r3 + (-0.5))
			r16 = fma(D[8][3], D[8][3], r7)
			r7 = (r13 + (-0.0))
			r13 = clamp(r7, 0.0, 1.0)
			r7 = fma(D[10][3], D[10][3], r8)
			r8 = sqrt(r15)
			r17 = (r12 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = (r14 < 0.0)
			r19 = (r17 and 1.0 or 0.0)
			r17 = (r12 > 0.0)
			r12 = (r17 and 1.0 or 0.0)
			r17 = (r14 > 0.0)
			r14 = (r17 and 1.0 or 0.0)
			r17 = (r13 + r6)
			r6 = (r5 < 0.0)
			r13 = (r6 and 1.0 or 0.0)
			r6 = (r4 + r2)
			r20 = (r5 > 0.0)
			r5 = (r20 and 1.0 or 0.0)
			r20 = (0.0 - r18)
			r18 = (r20 + r12)
			r20 = (0.0 - r19)
			r19 = (r20 + r14)
			r14 = (r2 + r3)
			r20 = (r4 + r3)
			r3 = fma(r6, 0.5, (-0.5))
			r6 = (0.0 - r13)
			r13 = (r6 + r5)
			r5 = A.InitRotateAttr[1]
			r6 = A.InitRotateAttr[2]
			r12 = A.InitRotateAttr[3]
			r21 = r16
			r22 = r7
			r23 = r15
			r24 = (r8 > 0.0)
			r8 = fma(r14, 0.5, (-0.5))
			r14 = fma(r20, 0.5, (-0.5))
			r20 = (r3 * 0)
			r3 = sqrt(r7)
			r25 = (r18 * 0)
			r18 = (r8 * 0)
			r8 = sqrt(r16)
			r26 = (r14 * 0)
			r14 = fma(r20, 2.0, 0)
			r20 = (r19 * 0)
			r19 = A.ScaleAttr[4]
			r27 = (r13 * 0)
			r13 = fma(r18, 2.0, 0)
			r18 = fma(r26, 2.0, 0)
			r26 = (r14 * r25)
			r28 = (r1 + D[2][4])
			r29 = (r8 > 0.0)
			r8 = (r25 * r5)
			r25 = (r3 > 0.0)
			r3 = A.LocalVecAttr[1]
			r30 = A.LocalVecAttr[2]
			r31 = A.LocalVecAttr[3]
			r32 = fma(r26, (-2.0), r14)
			r14 = A.LocalPosAttr[1]
			r26 = A.LocalPosAttr[2]
			r33 = A.LocalPosAttr[3]
			r34 = (r20 * r6)
			r35 = fma(r8, (-2.0), r5)
			r8 = (r27 * r12)
			r5 = (r28 * r28)
			r36 = (r13 * r20)
			r20 = (r18 * r27)
			r27 = fma(r34, (-2.0), r6)
			r34 = (r2 + (-0.5))
			r2 = fma(r8, (-2.0), r12)
			r8 = (r5 * 0)
			r5 = (r4 + (-0.5))
			r4 = fma(r36, (-2.0), r13)
			r13 = fma(r20, (-2.0), r18)
			r20 = fma(r34, 0, r27)
			r27 = fma(r9, 0, r2)
			r2 = (r8 * 0.5)
			r9 = (r2 * 0)
			r2 = (r8 * 0.5)
			r34 = (r2 * (-1))
			r2 = fma(r5, 0, r35)
			r35 = (r8 * 0.5)
			r8 = (r35 * 0)
			r35 = r18
			r18 = fma(r28, r3, r9)
			if r29 then
				r9 = rsq(r16)
				r21 = r9
			end
			r9 = fma(r32, r1, r2)
			r32 = r21
			if r25 then
				r2 = rsq(r7)
				r22 = r2
			end
			r2 = fma(r4, r1, r20)
			if r24 then
				r20 = rsq(r15)
				r23 = r20
			end
			r20 = fma(r28, r30, r34)
			r30 = fma(r13, r1, r27)
			r13 = fma(r28, r31, r8)
			r31 = fma(r18, r19, r14)
			r18 = (r11 * 1)
			r11 = cos(r9)
			r14 = sin(r9)
			r9 = fma(r20, r19, r26)
			r26 = sin(r2)
			r20 = cos(r2)
			r2 = (r31 * D[5][1])
			K[29] = sin(r30)
			r28 = (r31 * D[6][1])
			r8 = cos(r30)
			r27 = (r31 * D[4][1])
			r31 = fma(r13, r19, r33)
			r19 = (r10 * 1)
			r10 = (r17 * 1)
			r17 = fma(r9, D[5][2], r2)
			r2 = fma(r9, D[6][2], r28)
			r28 = fma(r9, D[4][2], r27)
			r9 = r30
			r30 = r28
			if r29 then
				r27 = (r21 * D[9][1])
				r35 = r27
			end
			r27 = (r26 * r11)
			r33 = (r14 * r20)
			r13 = (r20 * r11)
			r1 = (r14 * r26)
			r34 = fma(r31, D[5][3], r17)
			r17 = fma(r31, D[6][3], r2)
			r2 = fma(r31, D[4][3], r28)
			r28 = (0.0 - r27)
			K[10] = fma(K[29], r33, r28)
			r28 = (0.0 - r33)
			K[26] = fma(K[29], r27, r28)
			K[13] = (r20 * r8)
			K[14] = fma(K[29], r13, r1)
			K[15] = fma(K[29], r1, r13)
			r1 = r27
			r27 = r13
			K[31] = r35
			if r29 then
				r35 = (r21 * D[8][1])
				r1 = r35
			end
			K[7] = r1
			if r29 then
				r1 = (r21 * D[10][1])
				r9 = r1
			end
			K[8] = (r11 * r8)
			K[22] = (r14 * r8)
			K[23] = (r26 * r8)
			K[24] = (r18 * D[3][4])
			K[25] = r9
			if r25 then
				r9 = (r22 * D[8][3])
				r32 = r9
			end
			K[28] = r32
			if r25 then
				r32 = (r22 * D[9][3])
				r30 = r32
			end
			K[30] = r30
			if r25 then
				r30 = (r22 * D[10][3])
				r27 = r30
			end
			K[12] = (r19 * D[3][3])
			K[11] = (r10 * D[3][2])
			K[9] = r27
			if r24 then
				r27 = (r23 * D[8][2])
				r10 = r27
			else
				r10 = 0
			end
			K[20] = r10
			if r24 then
				r10 = (r23 * D[9][2])
				r27 = r10
			else
				r27 = 0
			end
			K[17] = r27
			if r24 then
				r27 = (r23 * D[10][2])
				r23 = r27
			else
				r23 = 0
			end
			K[27] = r23
			if (not r29) then
				K[25] = 0
			end
			if (not r29) then
				K[31] = 0
			end
			if (not r29) then
				K[7] = 0
			end
			if (not r24) then
				K[27] = 0
			end
			if (not r24) then
				K[17] = 0
			end
			if (not r24) then
				K[20] = 0
			end
			if (not r25) then
				K[9] = 0
			end
			if (not r25) then
				K[30] = 0
			end
			if (not r25) then
				K[28] = 0
			end
			K[33] = (r34 + D[5][4])
			K[32] = (r17 + D[6][4])
			K[21] = (r2 + D[4][4])
			r2 = (0.0 - K[21])
			r17 = (r2 + W[17][1])
			r2 = (0.0 - K[33])
			r34 = (r2 + W[17][2])
			r2 = (0.0 - K[32])
			r25 = (r2 + W[17][3])
			r2 = (r17 * r17)
			r24 = fma(r34, r34, r2)
			r2 = fma(r25, r25, r24)
			r24 = rsq(r2)
			r2 = (r17 * r24)
			r17 = (r25 * r24)
			r25 = (r34 * r24)
			K[18] = (r2 * 0)
			K[19] = (r17 * 0)
			K[16] = (r25 * 0)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[24] * r7)
			r7 = (K[11] * r8)
			r8 = (K[12] * r5)
			r5 = (0.0 - r8)
			r9 = (K[29] * r5)
			r5 = (K[8] * r8)
			r10 = fma(K[13], r7, r9)
			r9 = (K[22] * r8)
			r11 = fma(K[14], r7, r5)
			r5 = (0.0 * r8)
			r8 = fma(K[10], r7, r9)
			r9 = fma(K[23], r6, r10)
			r10 = fma(K[26], r6, r11)
			r11 = fma(0.0, r7, r5)
			r5 = fma(K[15], r6, r8)
			r8 = (0.0 + r9)
			r9 = fma(0.0, r6, r11)
			r6 = (r8 * K[25])
			r11 = (r8 * K[7])
			r7 = (r8 * K[31])
			r8 = (0.0 + r10)
			r10 = fma(r8, K[20], r11)
			r11 = fma(r8, K[27], r6)
			r6 = fma(r8, K[17], r7)
			r7 = (0.0 + r5)
			r5 = fma(r7, K[30], r6)
			r6 = fma(r7, K[9], r11)
			r11 = fma(r7, K[28], r10)
			r7 = (r9 + 1.0)
			r9 = fma(K[32], r7, r6)
			r6 = fma(K[33], r7, r5)
			r5 = fma(K[21], r7, r11)
			r7 = (r5 + K[18])
			r5 = (r6 + K[16])
			r6 = (r7 * W[11][1])
			r11 = (r7 * W[10][1])
			r10 = (r7 * W[8][1])
			r8 = (r7 * W[9][1])
			r7 = (r9 + K[19])
			r9 = fma(r5, W[11][2], r6)
			r6 = fma(r5, W[10][2], r11)
			r11 = fma(r5, W[8][2], r10)
			r10 = fma(r5, W[9][2], r8)
			r5 = fma(r7, W[11][3], r9)
			r9 = fma(r7, W[10][3], r6)
			r6 = fma(r7, W[8][3], r11)
			r11 = fma(r7, W[9][3], r10)
			r7 = (r5 + W[11][4])
			r5 = (r9 + W[10][4])
			r9 = (r6 + W[8][4])
			r6 = (r11 + W[9][4])
			r2 = r9
			r4 = r6
			r1 = r5
			r3 = r7
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

