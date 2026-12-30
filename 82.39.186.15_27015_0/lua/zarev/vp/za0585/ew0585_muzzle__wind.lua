-- oink.industries
-- lua source: lua/zarev/vp/za0585/ew0585_muzzle__wind.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38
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
			r6 = (r1 + 0)
			r7 = (r1 + 0)
			r8 = (r4 * 1)
			K[10] = (r8 * D[3][4])
			r8 = (r5 * 0)
			r4 = (r5 * 1)
			r9 = mn(0.0, r5)
			r10 = fma(0.050000000000000003, r6, r8)
			r8 = fma(r7, 0.050000000000000003, r4)
			r4 = floor(r10)
			r7 = A.RandomAttr[2]
			r6 = (D[8][1] * D[8][1])
			r11 = (D[9][1] * D[9][1])
			r12 = A.RandomAttr[3]
			r13 = (D[10][1] * D[10][1])
			r14 = fma(D[9][2], D[9][2], r11)
			r11 = fma(D[8][2], D[8][2], r6)
			r6 = fma(D[10][2], D[10][2], r13)
			r13 = (0.0 - r4)
			r4 = (r10 + r13)
			r13 = (r7 * 2.0)
			r15 = floor(r13)
			r13 = fma(D[8][3], D[8][3], r11)
			r11 = (r9 + (-0.0))
			r9 = clamp(r11, 0.0, 1.0)
			r11 = (r5 * 2.0)
			r16 = (r12 * 2.0)
			r17 = floor(r11)
			r11 = (r9 + r2)
			r2 = floor(r16)
			r16 = (r15 < 0.0)
			r9 = (r16 and 1.0 or 0.0)
			r16 = (r15 > 0.0)
			r15 = (r16 and 1.0 or 0.0)
			r16 = sqrt(r13)
			r18 = (r3 * 1)
			r3 = (r5 + r12)
			r19 = fma(D[10][3], D[10][3], r6)
			r6 = floor(r8)
			r20 = (0.0 - r9)
			r9 = (r20 + r15)
			r15 = fma(D[9][3], D[9][3], r14)
			r14 = (r17 < 0.0)
			r20 = (r14 and 1.0 or 0.0)
			r14 = fma(r3, 0.5, (-0.5))
			r3 = (r17 > 0.0)
			r17 = (r3 and 1.0 or 0.0)
			r3 = (r2 < 0.0)
			r21 = (r3 and 1.0 or 0.0)
			r3 = (r9 * 0)
			r9 = (r2 > 0.0)
			r2 = (r9 and 1.0 or 0.0)
			r9 = sqrt(r15)
			r22 = (r14 * 0)
			r14 = (0.0 - r20)
			r20 = (r14 + r17)
			r17 = (r5 + r7)
			r14 = (r7 + r12)
			r23 = (0.0 - r6)
			r6 = (r8 + r23)
			K[27] = (r16 > 0.0)
			r16 = (0.0 - r21)
			r21 = (r16 + r2)
			r16 = fma(r22, 2.0, 0)
			r22 = fma(r17, 0.5, (-0.5))
			r17 = fma(r14, 0.5, (-0.5))
			r14 = (r8 * 6.28318548)
			r8 = sqrt(r19)
			r2 = (r9 > 0.0)
			r9 = r13
			K[8] = r15
			r23 = r19
			r24 = (r22 * 0)
			r22 = (r10 * 6.28318548)
			r10 = (r17 * 0)
			r17 = fma(r24, 2.0, 0)
			r24 = (r21 * 0)
			r21 = A.InitRotateAttr[1]
			r25 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r27 = fma(r10, 2.0, 0)
			r10 = cos(r14)
			K[9] = (r8 > 0.0)
			r8 = cos(r22)
			r22 = (r6 >= 0.5)
			r14 = (r22 and 1.0 or 0.0)
			r22 = (r17 * r3)
			r28 = (r20 * 0)
			r20 = (r4 >= 0.5)
			r29 = (r20 and 1.0 or 0.0)
			r20 = fma(r6, (-0.20000000298023224), 1.0)
			r6 = fma(r14, (-0.20000000298023224), 0.20000000298023224)
			r14 = (r27 * r24)
			r30 = fma(r4, 0, 1.0)
			r4 = fma(r22, (-2.0), r17)
			r17 = fma(r10, 0.5, 0.5)
			r10 = A.ScaleAttr[4]
			r22 = fma(r8, 0.5, 0.5)
			r8 = fma(r29, 0, 0)
			r29 = A.LocalVecAttr[1]
			r31 = A.LocalVecAttr[2]
			r32 = A.LocalVecAttr[3]
			r33 = fma(r14, (-2.0), r27)
			r27 = A.LocalPosAttr[1]
			r14 = A.LocalPosAttr[2]
			r34 = A.LocalPosAttr[3]
			r35 = fma(r17, (-0.20000000298023224), 1.0)
			r17 = fma(r22, 0, 1.0)
			r22 = (r1 + D[2][4])
			r36 = (r16 * r28)
			r37 = (r3 * r21)
			r3 = (r24 * r25)
			r24 = (r28 * r26)
			r28 = (r22 * r22)
			r38 = fma(r36, (-2.0), r16)
			r16 = fma(r37, (-2.0), r21)
			r37 = fma(r3, (-2.0), r25)
			r3 = (1 * r35)
			r35 = (r28 * 0)
			r28 = fma(r24, (-2.0), r26)
			r24 = (r17 * 1)
			r17 = (r5 + (-0.5))
			r5 = (r12 + (-0.5))
			r12 = (r7 + (-0.5))
			r7 = (r35 * 0.5)
			r26 = (r7 * (-1))
			r7 = (r35 * 0.5)
			r25 = (r7 * 0)
			r7 = (r35 * 0.5)
			r35 = (r7 * 0)
			r7 = fma(r17, 0, r16)
			r16 = fma(r5, 0, r28)
			if K[27] then
				r28 = rsq(r13)
				r9 = r28
			end
			r28 = abs(r20)
			r20 = (r28 + (-0.0))
			r28 = r9
			if r2 then
				r13 = rsq(r15)
				K[8] = r13
			end
			r13 = (0.0 - r6)
			r6 = (r13 + 1.0)
			r13 = abs(r30)
			r30 = (r13 + (-0.0))
			r13 = (0.0 - r8)
			r8 = (r13 + 1.0)
			r13 = fma(r22, r29, r35)
			r35 = fma(r12, 0, r37)
			r37 = fma(0, r20, r3)
			r3 = abs(r6)
			r6 = (r3 + (-0.0))
			r3 = fma(r22, r32, r25)
			r32 = fma(r4, r1, r7)
			r7 = fma(r38, r1, r16)
			r38 = fma(0, r30, r24)
			r24 = fma(r22, r31, r26)
			r22 = abs(r8)
			r8 = (r22 + (-0.0))
			r22 = fma(r13, r10, r27)
			r13 = fma(r33, r1, r35)
			r1 = fma(0, r6, r37)
			r37 = fma(r3, r10, r34)
			r3 = fma(r24, r10, r14)
			r10 = fma(0, r8, r38)
			r38 = cos(r7)
			r8 = sin(r7)
			r7 = (r22 * D[6][1])
			r24 = cos(r32)
			r14 = sin(r32)
			r32 = (r11 * 1)
			r11 = cos(r13)
			r34 = (r10 * r18)
			r18 = (r22 * D[4][1])
			r10 = fma(r3, D[6][2], r7)
			K[25] = sin(r13)
			r13 = (r22 * D[5][1])
			r22 = (r1 * r32)
			K[24] = (r34 * D[3][3])
			r34 = fma(r3, D[4][2], r18)
			r18 = (r8 * r24)
			r32 = (r38 * r14)
			r1 = (r38 * r24)
			r7 = (r8 * r14)
			K[19] = (r11 * r24)
			K[7] = (r22 * D[3][2])
			r22 = fma(r37, D[6][3], r10)
			r10 = (0.0 - r18)
			K[23] = fma(K[25], r32, r10)
			K[28] = (r11 * r38)
			K[12] = (r11 * r8)
			K[11] = (r11 * r14)
			K[14] = fma(K[25], r7, r1)
			r14 = fma(r3, D[5][2], r13)
			r13 = fma(r37, D[4][3], r34)
			K[17] = fma(K[25], r1, r7)
			r1 = (0.0 - r32)
			K[15] = fma(K[25], r18, r1)
			r18 = K[19]
			if K[9] then
				K[22] = rsq(r19)
			end
			if K[27] then
				r19 = (r9 * D[8][1])
				r1 = r19
			else
				r1 = 1
			end
			K[16] = r1
			if (not K[27]) then
				K[16] = 0
			end
			if K[27] then
				K[29] = (r9 * D[9][1])
			end
			if K[27] then
				K[26] = (r9 * D[10][1])
			end
			if r2 then
				r9 = (K[8] * D[8][2])
				r28 = r9
			end
			K[30] = r28
			if (not r2) then
				K[30] = 0
			end
			if r2 then
				r28 = (K[8] * D[9][2])
				r18 = r28
			end
			K[21] = r18
			if r2 then
				r18 = (K[8] * D[10][2])
				r23 = r18
			end
			K[13] = r23
			if (not r2) then
				K[13] = 0
			end
			if (not r2) then
				K[21] = 0
			end
			r2 = fma(r37, D[5][3], r14)
			K[20] = (r13 + D[4][4])
			K[31] = (r2 + D[5][4])
			K[18] = (r22 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17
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
			r8 = (K[10] * r7)
			r7 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = r8
			r9 = ny
			r10 = (K[24] * r5)
			r5 = (K[7] * r7)
			r7 = (K[23] * r10)
			r11 = (K[23] * r9)
			r9 = (K[14] * r10)
			r12 = fma(K[28], r5, r7)
			r7 = r11
			r11 = r12
			r13 = K[8]
			if K[9] then
				r7 = K[22]
			end
			r14 = (K[11] * r10)
			r15 = (0.0 * r10)
			r10 = fma(K[12], r5, r9)
			r9 = fma(K[17], r8, r12)
			r12 = (0.0 - r5)
			r16 = fma(K[25], r12, r14)
			r12 = fma(K[15], r8, r10)
			r10 = r16
			r14 = r12
			r17 = (0.0 + r9)
			r9 = fma(0.0, r5, r15)
			r15 = fma(K[19], r8, r16)
			if K[27] then
				r10 = K[29]
			end
			r16 = r10
			if K[27] then
				r11 = K[26]
			end
			r10 = r11
			if (not K[27]) then
				r10 = 0
			end
			if (not K[27]) then
				r16 = 0
			end
			r11 = (0.0 + r12)
			r12 = (r17 * K[16])
			r5 = fma(0.0, r8, r9)
			if K[9] then
				r8 = (r7 * D[8][3])
				r13 = r8
			end
			r8 = r13
			if K[9] then
				r13 = (r7 * D[9][3])
				r6 = r13
			end
			r13 = r6
			if K[9] then
				r6 = (r7 * D[10][3])
				r14 = r6
			end
			r6 = r14
			r14 = (r17 * r10)
			r10 = (0.0 + r15)
			r15 = (r17 * r16)
			if (not K[9]) then
				r8 = 0
			end
			r16 = fma(r11, K[30], r12)
			r12 = fma(r11, K[13], r14)
			r14 = fma(r11, K[21], r15)
			if (not K[9]) then
				r13 = 0
			end
			r15 = (r5 + 1.0)
			r5 = fma(r10, r8, r16)
			if (not K[9]) then
				r6 = 0
			end
			r16 = fma(r10, r13, r14)
			r14 = fma(K[20], r15, r5)
			r5 = fma(r10, r6, r12)
			r12 = fma(K[31], r15, r16)
			r16 = (r14 * W[9][1])
			r10 = (r14 * W[8][1])
			r6 = fma(K[18], r15, r5)
			r15 = (r14 * W[10][1])
			r5 = fma(r12, W[9][2], r16)
			r16 = fma(r12, W[8][2], r10)
			r10 = (r14 * W[11][1])
			r14 = fma(r12, W[10][2], r15)
			r15 = fma(r6, W[9][3], r5)
			r5 = fma(r6, W[8][3], r16)
			r16 = fma(r12, W[11][2], r10)
			r12 = fma(r6, W[10][3], r14)
			r14 = (r15 + W[9][4])
			r15 = (r5 + W[8][4])
			r5 = fma(r6, W[11][3], r16)
			r6 = (r12 + W[10][4])
			r12 = (r5 + W[11][4])
			r3 = r15
			r2 = r14
			r1 = r6
			r4 = r12
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

