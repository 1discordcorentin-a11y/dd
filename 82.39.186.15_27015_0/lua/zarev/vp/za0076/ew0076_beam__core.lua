-- oink.industries
-- lua source: lua/zarev/vp/za0076/ew0076_beam__core.lua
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
			r8 = (r7 * 1)
			K[17] = (r8 * D[3][4])
			r8 = (r2 * 0)
			r7 = (r1 + 0)
			r9 = fma(r7, 0.20000000000000001, r8)
			r8 = (D[9][1] * D[9][1])
			r7 = (D[8][1] * D[8][1])
			r10 = (D[10][1] * D[10][1])
			r11 = fma(D[9][2], D[9][2], r8)
			r8 = fma(D[10][2], D[10][2], r10)
			r10 = fma(D[8][2], D[8][2], r7)
			K[8] = fma(D[9][3], D[9][3], r11)
			r11 = (r3 * 2.0)
			r7 = sqrt(K[8])
			r12 = floor(r11)
			r11 = fma(D[8][3], D[8][3], r10)
			r10 = fma(D[10][3], D[10][3], r8)
			r8 = sqrt(r11)
			r13 = r10
			r14 = r11
			r15 = (r12 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = (r1 + D[2][4])
			r17 = (r12 > 0.0)
			r12 = (r17 and 1.0 or 0.0)
			r17 = sqrt(r10)
			r18 = (r1 + 0)
			K[11] = (r8 > 0.0)
			r8 = (r4 * 2.0)
			K[9] = (r7 > 0.0)
			r7 = floor(r8)
			r8 = (r2 * 2.0)
			K[33] = (r17 > 0.0)
			r17 = floor(r8)
			r8 = (r2 * 0)
			r19 = mn(0.0, r2)
			r20 = (0.0 - r16)
			r16 = (r20 + r12)
			r12 = (r15 * r15)
			r20 = fma(0.050000000000000003, r18, r8)
			r8 = (r19 + (-0.0))
			r19 = clamp(r8, 0.0, 1.0)
			r8 = (r12 * 0)
			r12 = (r7 < 0.0)
			r18 = (r12 and 1.0 or 0.0)
			r12 = (r17 < 0.0)
			r21 = (r12 and 1.0 or 0.0)
			r12 = (r19 + r5)
			r5 = (r7 > 0.0)
			r7 = (r5 and 1.0 or 0.0)
			r5 = (r8 * 0.5)
			r19 = (r5 * (-1))
			r5 = (r17 > 0.0)
			r17 = (r5 and 1.0 or 0.0)
			r5 = (r8 * 0.5)
			r22 = (r5 * 0)
			r5 = (r6 * 1)
			r6 = (0.0 - r18)
			r18 = (r6 + r7)
			r6 = (0.0 - r21)
			r21 = (r6 + r17)
			r6 = (r8 * 0.5)
			r8 = (r6 * 0)
			r6 = (r2 + r3)
			r17 = (r3 + r4)
			r7 = (r2 + r4)
			r23 = fma(r6, 0.5, (-0.5))
			r6 = fma(r17, 0.5, (-0.5))
			r17 = fma(r7, 0.5, (-0.5))
			r7 = floor(r9)
			r24 = (r23 * 0)
			r23 = floor(r20)
			r25 = (r4 + (-0.5))
			r4 = (r6 * 0)
			r6 = (r17 * 0)
			r17 = (r16 * 0)
			r16 = fma(r4, 2.0, 0.087266460061073303)
			r4 = (0.0 - r7)
			r7 = (r9 + r4)
			r4 = (0.0 - r23)
			r23 = (r20 + r4)
			r4 = (r9 * 6.28318548)
			r9 = (r20 * 6.28318548)
			r20 = fma(r24, 2.0, 0)
			r24 = fma(r6, 2.0, 0)
			r6 = (r21 * 0)
			r21 = (r18 * 0)
			r18 = (r24 * r6)
			r26 = cos(r4)
			r4 = A.InitRotateAttr[1]
			r27 = A.InitRotateAttr[2]
			r28 = A.InitRotateAttr[3]
			r29 = cos(r9)
			r9 = (r7 >= 0.5)
			r30 = (r9 and 1.0 or 0.0)
			r9 = (r16 * r21)
			r31 = (r23 >= 0.5)
			r32 = (r31 and 1.0 or 0.0)
			r31 = fma(r18, (-2.0), r24)
			r24 = fma(r30, (-0.10000000149011612), 0.10000000149011612)
			r30 = fma(r26, 0.5, 0.5)
			r26 = fma(r29, 0.5, 0.5)
			r29 = fma(r7, (-0.10000000149011612), 1.0)
			r7 = fma(r32, 0, 0)
			r32 = (r20 * r17)
			r18 = (r17 * r4)
			r17 = (r21 * r27)
			r21 = fma(r26, 0, 1.0)
			r26 = (r6 * r28)
			r6 = fma(r32, (-2.0), r20)
			r20 = fma(r18, (-2.0), r4)
			r18 = fma(r17, (-2.0), r27)
			r27 = fma(r23, 0, 1.0)
			r23 = fma(r26, (-2.0), r28)
			r26 = fma(r30, (-0.10000000149011612), 1.0)
			r30 = A.LocalVecAttr[1]
			r28 = A.LocalVecAttr[2]
			r17 = A.LocalVecAttr[3]
			r4 = (r3 + (-0.5))
			r3 = fma(r9, (-2.0), r16)
			r9 = fma(r25, 0, r23)
			r25 = fma(r4, 0, r18)
			r4 = abs(r29)
			r29 = (r4 + (-0.0))
			r4 = A.ScaleAttr[4]
			r18 = (0.0 - r24)
			r24 = (r18 + 1.0)
			r18 = abs(r27)
			r27 = (r18 + (-0.0))
			r18 = A.LocalPosAttr[1]
			r23 = A.LocalPosAttr[2]
			r16 = A.LocalPosAttr[3]
			r32 = (r2 + (-0.5))
			r2 = (r26 * 1)
			r26 = (r21 * 1)
			r21 = (0.0 - r7)
			r7 = (r21 + 1.0)
			r21 = fma(r15, r28, r19)
			r19 = fma(r32, 0, r20)
			r32 = fma(r15, r30, r8)
			r30 = fma(r15, r17, r22)
			r15 = fma(0, r29, r2)
			r2 = fma(0, r27, r26)
			r26 = abs(r24)
			r24 = (r26 + (-0.0))
			r26 = abs(r7)
			r7 = (r26 + (-0.0))
			r26 = fma(0, r24, r15)
			r24 = fma(0, r7, r2)
			r7 = fma(r21, r4, r23)
			r21 = fma(r3, r1, r25)
			r3 = fma(r6, r1, r19)
			r6 = fma(r31, r1, r9)
			r9 = fma(r30, r4, r16)
			r16 = fma(r32, r4, r18)
			r32 = (r12 * 1)
			r12 = (r24 * r5)
			r24 = (r26 * r32)
			r26 = cos(r6)
			r32 = (r16 * D[6][1])
			r5 = sin(r21)
			r18 = (r16 * D[4][1])
			r4 = cos(r21)
			r21 = (r16 * D[5][1])
			r16 = cos(r3)
			r30 = sin(r3)
			r3 = fma(r7, D[6][2], r32)
			K[19] = sin(r6)
			r6 = fma(r7, D[4][2], r18)
			r18 = fma(r7, D[5][2], r21)
			if K[33] then
				r21 = rsq(r10)
				r13 = r21
			end
			K[32] = (r26 * r5)
			K[23] = (r26 * r4)
			r21 = (r5 * r16)
			r10 = (r5 * r30)
			K[12] = (r26 * r30)
			r5 = (r30 * r4)
			K[30] = (r26 * r16)
			K[31] = (r24 * D[3][2])
			r24 = (r16 * r4)
			r16 = fma(r9, D[6][3], r3)
			r3 = fma(r9, D[5][3], r18)
			r18 = fma(r9, D[4][3], r6)
			K[25] = (r12 * D[3][3])
			r12 = (0.0 - r21)
			K[27] = fma(K[19], r5, r12)
			r12 = (0.0 - r5)
			K[26] = fma(K[19], r21, r12)
			K[18] = fma(K[19], r24, r10)
			K[13] = fma(K[19], r10, r24)
			if K[11] then
				r24 = rsq(r11)
				r11 = r24
			else
				r11 = 0
			end
			K[10] = (0.0 - K[19])
			r24 = r11
			if (not K[11]) then
				r24 = 0
			end
			K[7] = r24
			if K[11] then
				r11 = (r24 * D[8][1])
				r14 = r11
			end
			K[24] = r14
			if K[11] then
				K[29] = (r24 * D[9][1])
			end
			if K[11] then
				r14 = (r24 * D[10][1])
				K[7] = r14
			end
			if (not K[11]) then
				K[24] = 0
			end
			if K[9] then
				K[21] = rsq(K[8])
			end
			if K[33] then
				K[22] = (r13 * D[10][3])
			end
			if K[33] then
				r14 = (r13 * D[8][3])
				r24 = r14
			else
				r24 = 0
			end
			K[16] = r24
			if K[33] then
				K[20] = (r13 * D[9][3])
			end
			if (not K[33]) then
				K[16] = 0
			end
			K[15] = (r18 + D[4][4])
			K[28] = (r16 + D[6][4])
			K[14] = (r3 + D[5][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19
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
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = (K[17] * r7)
			r7 = fma(0.5, 0, r5)
			r5 = K[8]
			r9 = (K[31] * r7)
			r7 = nx
			r10 = ny
			r11 = nz
			r12 = (K[25] * r8)
			r8 = K[32]
			r13 = K[26]
			r14 = (K[30] * r10)
			r15 = (r12 * K[30])
			r16 = (0.0 - r10)
			r17 = (K[19] * r16)
			r16 = (K[12] * r10)
			r10 = (r12 * K[10])
			r18 = (r12 * K[12])
			r19 = (0.0 * r12)
			r12 = fma(K[23], r7, r17)
			r17 = fma(K[18], r7, r14)
			r14 = fma(r9, K[18], r15)
			r15 = fma(r9, K[23], r10)
			r10 = fma(r9, K[27], r18)
			r18 = fma(0.0, r9, r19)
			r9 = r19
			if (not K[11]) then
				r9 = 0
			end
			r19 = r9
			if K[11] then
				r19 = K[29]
			end
			r9 = fma(K[27], r7, r16)
			r7 = r9
			if K[9] then
				r7 = K[21]
			end
			r9 = fma(K[32], r11, r12)
			r12 = fma(K[26], r11, r17)
			r11 = fma(K[32], r6, r15)
			r15 = fma(K[26], r6, r14)
			r14 = r12
			if K[9] then
				r12 = (r7 * D[10][2])
				r8 = r12
			end
			r12 = r8
			if K[9] then
				r8 = (r7 * D[9][2])
				r5 = r8
			end
			r8 = r5
			if K[9] then
				r5 = (r7 * D[8][2])
				r13 = r5
			end
			r5 = r13
			if (not K[9]) then
				r12 = 0
			end
			if (not K[9]) then
				r8 = 0
			end
			if (not K[9]) then
				r5 = 0
			end
			r13 = fma(K[13], r6, r10)
			r10 = (r9 * K[24])
			r9 = r10
			if K[33] then
				r14 = K[22]
			end
			r10 = r14
			if K[33] then
				r9 = K[20]
			end
			r14 = r9
			if (not K[33]) then
				r10 = 0
			end
			if (not K[33]) then
				r14 = 0
			end
			r9 = fma(0.0, r6, r18)
			r6 = (0.0 + r11)
			r11 = (r6 * K[24])
			r18 = (r6 * K[7])
			r7 = (0.0 + r15)
			r15 = (r6 * r19)
			r19 = fma(r7, r5, r11)
			r11 = fma(r7, r12, r18)
			r18 = fma(r7, r8, r15)
			r7 = (0.0 + r13)
			r13 = fma(r7, K[16], r19)
			r19 = fma(r7, r10, r11)
			r10 = fma(r7, r14, r18)
			r14 = (r9 + 1.0)
			r9 = fma(K[15], r14, r13)
			r13 = fma(K[14], r14, r10)
			r10 = (r9 * W[9][1])
			r18 = (r9 * W[11][1])
			r7 = (r9 * W[10][1])
			r11 = (r9 * W[8][1])
			r9 = fma(K[28], r14, r19)
			r19 = fma(r13, W[9][2], r10)
			r10 = fma(r13, W[11][2], r18)
			r18 = fma(r13, W[10][2], r7)
			r7 = fma(r13, W[8][2], r11)
			r13 = fma(r9, W[9][3], r19)
			r19 = fma(r9, W[11][3], r10)
			r10 = fma(r9, W[10][3], r18)
			r18 = fma(r9, W[8][3], r7)
			r7 = (r13 + W[9][4])
			r13 = (r19 + W[11][4])
			r19 = (r10 + W[10][4])
			r10 = (r18 + W[8][4])
			r2 = r10
			r4 = r7
			r1 = r19
			r3 = r13
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

