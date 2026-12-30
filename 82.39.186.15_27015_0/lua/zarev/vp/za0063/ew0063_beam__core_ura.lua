-- oink.industries
-- lua source: lua/zarev/vp/za0063/ew0063_beam__core_ura.lua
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
			r2 = A.ScaleAttr[1]
			r3 = A.ScaleAttr[2]
			r4 = A.ScaleAttr[3]
			r5 = A.RandomAttr[1]
			r6 = A.RandomAttr[3]
			r7 = A.ScaleAttr[4]
			r8 = (D[10][1] * D[10][1])
			r9 = (r1 + 0)
			r10 = (r4 * 1)
			r4 = fma(D[10][2], D[10][2], r8)
			K[9] = (r10 * D[3][4])
			r10 = (r5 * 0)
			r8 = A.RandomAttr[2]
			r11 = fma(r9, 0.10000000000000001, r10)
			r9 = floor(r11)
			r10 = (D[8][1] * D[8][1])
			r12 = mn(0.0, r5)
			r13 = (D[9][1] * D[9][1])
			r14 = fma(D[8][2], D[8][2], r10)
			r10 = fma(D[9][2], D[9][2], r13)
			r13 = (r3 * 1)
			r3 = (r12 + (-0.0))
			r12 = clamp(r3, 0.0, 1.0)
			r3 = fma(D[8][3], D[8][3], r14)
			r14 = fma(D[9][3], D[9][3], r10)
			r10 = (r1 + 0)
			r15 = (r8 * 2.0)
			r16 = floor(r15)
			r15 = (r12 + r2)
			r12 = (r6 * 2.0)
			r2 = sqrt(r3)
			r17 = (r5 * 2.0)
			r18 = (r5 * 0)
			r19 = floor(r12)
			r12 = floor(r17)
			r17 = (0.0 - r9)
			r9 = (r11 + r17)
			r17 = (r11 * 6.28318548)
			r11 = fma(0.050000000000000003, r10, r18)
			r18 = (r5 + r8)
			r10 = floor(r11)
			r20 = (r16 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = (r8 + r6)
			r22 = (r16 > 0.0)
			r16 = (r22 and 1.0 or 0.0)
			r22 = sqrt(r14)
			K[30] = (r2 > 0.0)
			r2 = fma(r18, 0.5, (-0.5))
			r18 = (r19 < 0.0)
			r23 = (r18 and 1.0 or 0.0)
			r18 = fma(r20, 0.5, (-0.5))
			r20 = (r19 > 0.0)
			r19 = (r20 and 1.0 or 0.0)
			r20 = (0.0 - r21)
			r21 = (r20 + r16)
			K[22] = r14
			K[24] = r3
			r3 = fma(D[10][3], D[10][3], r4)
			r4 = (r12 < 0.0)
			r16 = (r4 and 1.0 or 0.0)
			r4 = (r18 * 0)
			r18 = (0.0 - r23)
			r23 = (r18 + r19)
			r19 = (r5 + r6)
			K[33] = (r22 > 0.0)
			r22 = (0.0 - r10)
			r10 = (r11 + r22)
			r22 = (r2 * 0)
			r2 = sqrt(r3)
			r18 = (r12 > 0.0)
			r12 = (r18 and 1.0 or 0.0)
			K[17] = r3
			r3 = (r11 * 6.28318548)
			r11 = fma(r19, 0.5, (-0.5))
			r19 = (0.0 - r16)
			r16 = (r19 + r12)
			r12 = cos(r17)
			r17 = cos(r3)
			r3 = (r11 * 0)
			r11 = (r23 * 0)
			K[11] = (r2 > 0.0)
			r2 = (r21 * 0)
			r21 = A.InitRotateAttr[1]
			r23 = A.InitRotateAttr[2]
			r19 = A.InitRotateAttr[3]
			r18 = fma(r22, 2.0, 0)
			r22 = fma(r4, 2.0, 0.087266460061073303)
			r4 = fma(r3, 2.0, 0)
			r3 = (r16 * 0)
			r16 = (r9 >= 0.5)
			r20 = (r16 and 1.0 or 0.0)
			r16 = fma(r12, 0.5, 0.5)
			r12 = fma(r17, 0.5, 0.5)
			r17 = (r18 * r2)
			r24 = (r10 >= 0.5)
			r25 = (r24 and 1.0 or 0.0)
			r24 = (r22 * r11)
			r26 = (r4 * r3)
			r27 = fma(r20, (-0.20000000298023224), 0.20000000298023224)
			r20 = fma(r9, (-0.20000000298023224), 1.0)
			r9 = fma(r10, 0, 1.0)
			r10 = fma(r16, (-0.20000000298023224), 1.0)
			r16 = fma(r25, 0, 0)
			r25 = fma(r12, 0, 1.0)
			r12 = fma(r17, (-2.0), r18)
			r18 = fma(r24, (-2.0), r22)
			r22 = A.LocalPosAttr[1]
			r24 = A.LocalPosAttr[2]
			r17 = A.LocalPosAttr[3]
			r28 = fma(r26, (-2.0), r4)
			r26 = A.LocalVecAttr[1]
			r4 = A.LocalVecAttr[2]
			r29 = A.LocalVecAttr[3]
			r30 = (r1 + D[2][4])
			r31 = (r2 * r21)
			r2 = (r3 * r19)
			r3 = (r11 * r23)
			r11 = (r30 * r30)
			r32 = fma(r31, (-2.0), r21)
			r31 = fma(r2, (-2.0), r19)
			r2 = (r10 * 1)
			r10 = (r11 * 0)
			r11 = (r25 * 1)
			r25 = fma(r3, (-2.0), r23)
			r3 = (r8 + (-0.5))
			r8 = (r5 + (-0.5))
			r5 = (r10 * 0.5)
			r23 = (r5 * (-1))
			r5 = (r10 * 0.5)
			r19 = (r5 * 0)
			r5 = (r6 + (-0.5))
			r6 = (r10 * 0.5)
			r10 = (r6 * 0)
			r6 = fma(r3, 0, r25)
			r25 = fma(r8, 0, r32)
			if K[33] then
				r32 = rsq(r14)
				K[22] = r32
			end
			r32 = abs(r20)
			r20 = (r32 + (-0.0))
			r32 = (0.0 - r27)
			r27 = (r32 + 1.0)
			r32 = abs(r9)
			r9 = (r32 + (-0.0))
			r32 = (0.0 - r16)
			r16 = (r32 + 1.0)
			r32 = fma(r5, 0, r31)
			r31 = fma(r30, r4, r23)
			r23 = fma(0, r20, r2)
			r2 = abs(r27)
			r27 = (r2 + (-0.0))
			r2 = fma(0, r9, r11)
			r9 = abs(r16)
			r16 = (r9 + (-0.0))
			r9 = fma(r30, r26, r10)
			r10 = fma(r12, r1, r25)
			r25 = fma(r28, r1, r32)
			r28 = fma(r18, r1, r6)
			r18 = fma(0, r27, r23)
			r23 = fma(r30, r29, r19)
			r29 = fma(0, r16, r2)
			r2 = fma(r9, r7, r22)
			r9 = (r15 * 1)
			r15 = fma(r31, r7, r24)
			r24 = cos(r10)
			r31 = sin(r10)
			r10 = (r2 * D[4][1])
			r22 = cos(r25)
			r16 = (r18 * r9)
			r9 = sin(r28)
			r18 = (r29 * r13)
			r13 = cos(r28)
			r28 = fma(r23, r7, r17)
			K[29] = sin(r25)
			r25 = (r2 * D[6][1])
			r23 = fma(r15, D[4][2], r10)
			if (not K[30]) then
				K[24] = 0
			end
			K[32] = (r16 * D[3][2])
			r16 = (r2 * D[5][1])
			if (not K[11]) then
				K[17] = 0
			end
			K[13] = (r18 * D[3][3])
			r18 = fma(r15, D[6][2], r25)
			K[31] = (r22 * r24)
			K[28] = (r22 * r31)
			r25 = (r24 * r9)
			r2 = (r31 * r13)
			r10 = (r31 * r9)
			r31 = (r24 * r13)
			K[19] = (r22 * r9)
			r9 = fma(r28, D[6][3], r18)
			K[15] = (r22 * r13)
			r13 = fma(r28, D[4][3], r23)
			r23 = (0.0 - r25)
			K[27] = fma(K[29], r2, r23)
			r23 = (0.0 - r2)
			K[21] = fma(K[29], r25, r23)
			K[23] = fma(K[29], r31, r10)
			K[7] = fma(K[29], r10, r31)
			K[8] = (0.0 - K[29])
			r10 = K[21]
			if K[30] then
				K[14] = rsq(K[24])
			end
			if K[11] then
				K[16] = rsq(K[17])
			end
			if K[33] then
				K[10] = (K[22] * D[9][2])
			end
			if K[33] then
				r31 = (K[22] * D[8][2])
				r10 = r31
			end
			K[12] = r10
			if K[33] then
				K[26] = (K[22] * D[10][2])
			end
			if (not K[33]) then
				K[12] = 0
			end
			r10 = fma(r15, D[5][2], r16)
			r15 = fma(r28, D[5][3], r10)
			K[18] = (r13 + D[4][4])
			K[25] = (r15 + D[5][4])
			K[20] = (r9 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21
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
			r8 = (K[9] * r7)
			r7 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = nx
			r9 = ny
			r10 = K[22]
			r11 = K[24]
			r12 = (K[32] * r7)
			r7 = (K[13] * r5)
			r5 = (0.0 - r9)
			r13 = (K[29] * r5)
			r5 = (K[28] * r9)
			r9 = (r7 * K[8])
			r14 = r13
			r13 = r9
			r15 = K[17]
			r16 = K[7]
			if K[30] then
				r14 = K[14]
			end
			r17 = (r7 * K[31])
			r18 = (r7 * K[28])
			r19 = fma(K[27], r6, r5)
			r6 = fma(r12, K[15], r9)
			r9 = r17
			r5 = r18
			r20 = r19
			r19 = r6
			if K[11] then
				r13 = K[16]
			end
			r21 = (0.0 * r7)
			r7 = fma(r12, K[23], r17)
			r17 = fma(r12, K[27], r18)
			r18 = fma(K[19], r8, r6)
			r6 = fma(0.0, r12, r21)
			if K[30] then
				r21 = (r14 * D[8][1])
				r11 = r21
			end
			r21 = fma(K[21], r8, r7)
			if K[30] then
				r7 = (r14 * D[9][1])
				r9 = r7
			end
			r7 = (0.0 + r18)
			r18 = r9
			if K[30] then
				r9 = (r14 * D[10][1])
				r5 = r9
			end
			r9 = r5
			if K[33] then
				r20 = K[10]
			end
			r5 = r20
			if (not K[30]) then
				r18 = 0
			end
			if K[33] then
				r19 = K[26]
			end
			r20 = fma(K[7], r8, r17)
			r17 = r19
			if (not K[30]) then
				r9 = 0
			end
			if K[11] then
				r19 = (r13 * D[8][3])
				r15 = r19
			end
			if K[11] then
				r19 = (r13 * D[9][3])
				r10 = r19
			end
			r19 = r10
			if K[11] then
				r10 = (r13 * D[10][3])
				r16 = r10
			end
			r10 = (0.0 + r21)
			r21 = (r7 * r11)
			r11 = fma(0.0, r8, r6)
			r8 = (r7 * r18)
			r18 = r16
			if (not K[33]) then
				r5 = 0
			end
			if (not K[33]) then
				r17 = 0
			end
			r16 = (r7 * r9)
			r7 = fma(r10, K[12], r21)
			r21 = (0.0 + r20)
			if (not K[11]) then
				r19 = 0
			end
			r20 = fma(r10, r5, r8)
			r5 = fma(r10, r17, r16)
			r10 = fma(r21, r15, r7)
			r15 = (r11 + 1.0)
			if (not K[11]) then
				r18 = 0
			end
			r11 = fma(r21, r19, r20)
			r19 = fma(K[18], r15, r10)
			r10 = fma(r21, r18, r5)
			r18 = fma(K[25], r15, r11)
			r11 = fma(K[20], r15, r10)
			r10 = (r19 * W[11][1])
			r15 = (r19 * W[10][1])
			r5 = (r19 * W[8][1])
			r21 = (r19 * W[9][1])
			r19 = fma(r18, W[10][2], r15)
			r15 = fma(r18, W[8][2], r5)
			r5 = fma(r18, W[9][2], r21)
			r21 = fma(r18, W[11][2], r10)
			r18 = fma(r11, W[10][3], r19)
			r19 = fma(r11, W[8][3], r15)
			r15 = fma(r11, W[11][3], r21)
			r21 = fma(r11, W[9][3], r5)
			r11 = (r15 + W[11][4])
			r15 = (r18 + W[10][4])
			r18 = (r19 + W[8][4])
			r19 = (r21 + W[9][4])
			r2 = r18
			r4 = r19
			r1 = r15
			r3 = r11
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

