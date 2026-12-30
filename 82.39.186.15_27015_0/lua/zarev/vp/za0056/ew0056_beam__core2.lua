-- oink.industries
-- lua source: lua/zarev/vp/za0056/ew0056_beam__core2.lua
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
			r5 = A.ScaleAttr[1]
			r6 = A.ScaleAttr[2]
			r7 = A.ScaleAttr[3]
			r8 = (r1 + 0)
			r9 = (r1 + 0)
			r10 = (r4 * 0)
			r11 = (r4 * 0)
			r12 = fma(0.083333333333333329, r8, r10)
			r8 = fma(r9, 0.050000000000000003, r11)
			r11 = floor(r8)
			r9 = (D[9][1] * D[9][1])
			r10 = (r7 * 1)
			r7 = fma(D[9][2], D[9][2], r9)
			r9 = (D[10][1] * D[10][1])
			K[11] = (r10 * D[3][4])
			r10 = mn(0.0, r4)
			r13 = (D[8][1] * D[8][1])
			r14 = (r10 + (-0.0))
			r10 = clamp(r14, 0.0, 1.0)
			r14 = (r4 * 2.0)
			r15 = floor(r14)
			r14 = fma(D[8][2], D[8][2], r13)
			r13 = (r10 + r5)
			r5 = (r2 * 2.0)
			r10 = floor(r5)
			r5 = fma(D[10][2], D[10][2], r9)
			r9 = fma(D[8][3], D[8][3], r14)
			r14 = (r6 * 1)
			r6 = (r2 + r3)
			r16 = (r3 * 2.0)
			r17 = floor(r16)
			r16 = (r15 < 0.0)
			r18 = (r16 and 1.0 or 0.0)
			r16 = (r15 > 0.0)
			r15 = (r16 and 1.0 or 0.0)
			r16 = (r4 + r3)
			r19 = fma(D[9][3], D[9][3], r7)
			r7 = fma(r6, 0.5, (-0.5))
			r6 = fma(r16, 0.5, (-0.5))
			r16 = (r7 * 0)
			r7 = (r10 < 0.0)
			r20 = (r7 and 1.0 or 0.0)
			r7 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r9)
			r21 = (r10 > 0.0)
			r10 = (r21 and 1.0 or 0.0)
			r21 = sqrt(r7)
			r22 = (r4 + r2)
			r23 = (r17 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (r6 * 0)
			r6 = sqrt(r19)
			r25 = (r17 > 0.0)
			r17 = (r25 and 1.0 or 0.0)
			r25 = fma(r16, 2.0, 0.087266460061073303)
			r16 = (0.0 - r20)
			r20 = (r16 + r10)
			r16 = (0.0 - r18)
			r18 = (r16 + r15)
			r15 = fma(r22, 0.5, (-0.5))
			r22 = r7
			K[9] = r9
			r16 = r19
			r10 = (0.0 - r24)
			r24 = (r10 + r17)
			r17 = (r15 * 0)
			K[13] = (r5 > 0.0)
			r5 = floor(r12)
			r15 = (r6 > 0.0)
			r6 = (r1 + D[2][4])
			r10 = fma(r17, 2.0, 0)
			r17 = fma(r23, 2.0, 0)
			r23 = (r12 * 6.28318548)
			r26 = (r8 * 6.28318548)
			r27 = (r6 * r6)
			r28 = cos(r23)
			r23 = cos(r26)
			r26 = (0.0 - r5)
			r5 = (r12 + r26)
			r12 = (0.0 - r11)
			r11 = (r8 + r12)
			r8 = (r27 * 0)
			r27 = (r8 * 0.5)
			r12 = (r27 * (-1))
			r27 = (r8 * 0.5)
			r26 = (r27 * 0)
			r27 = (r8 * 0.5)
			r8 = (r27 * 0)
			r27 = (r24 * 0)
			r24 = (r20 * 0)
			r20 = (r5 >= 0.5)
			r29 = (r20 and 1.0 or 0.0)
			r20 = (r18 * 0)
			r18 = fma(r28, 0.5, 0.5)
			r28 = fma(r23, 0.5, 0.5)
			K[31] = (r21 > 0.0)
			r21 = fma(r29, (-0.20000000298023224), 0.20000000298023224)
			r29 = A.InitRotateAttr[1]
			r23 = A.InitRotateAttr[2]
			r30 = A.InitRotateAttr[3]
			r31 = (r11 >= 0.5)
			r32 = (r31 and 1.0 or 0.0)
			r31 = fma(r5, (-0.20000000298023224), 1.0)
			r5 = fma(r11, 0, 1.0)
			r11 = fma(r18, (-0.20000000298023224), 1.0)
			r18 = fma(r32, 0, 0)
			r32 = fma(r28, 0, 1.0)
			r28 = (r25 * r27)
			r33 = fma(r28, (-2.0), r25)
			r25 = (r24 * r29)
			r28 = (r27 * r23)
			r27 = (r20 * r30)
			r34 = (r10 * r24)
			r24 = fma(r25, (-2.0), r29)
			r25 = fma(r28, (-2.0), r23)
			r28 = fma(r27, (-2.0), r30)
			r27 = A.LocalVecAttr[1]
			r30 = A.LocalVecAttr[2]
			r23 = A.LocalVecAttr[3]
			r29 = fma(r34, (-2.0), r10)
			r34 = (r17 * r20)
			r20 = (r4 + (-0.5))
			r10 = (r3 + (-0.5))
			r3 = (1 * r11)
			r11 = (r32 * 1)
			r32 = fma(r20, 0, r24)
			r20 = A.ScaleAttr[4]
			r24 = fma(r10, 0, r28)
			r28 = A.LocalPosAttr[1]
			r10 = A.LocalPosAttr[2]
			r35 = A.LocalPosAttr[3]
			r36 = fma(r34, (-2.0), r17)
			r34 = fma(r6, r30, r12)
			r12 = (r2 + (-0.5))
			r30 = abs(r5)
			r5 = (r30 + (-0.0))
			r30 = abs(r31)
			r31 = (r30 + (-0.0))
			r30 = fma(r12, 0, r25)
			r25 = fma(r6, r27, r8)
			r8 = (0.0 - r21)
			r21 = (r8 + 1.0)
			r8 = (0.0 - r18)
			r18 = (r8 + 1.0)
			r8 = fma(r6, r23, r26)
			r23 = fma(r29, r1, r32)
			r29 = fma(r36, r1, r24)
			r36 = fma(r33, r1, r30)
			r33 = fma(0, r31, r3)
			r3 = fma(0, r5, r11)
			r5 = abs(r21)
			r21 = (r5 + (-0.0))
			r5 = abs(r18)
			r18 = (r5 + (-0.0))
			r5 = fma(r25, r20, r28)
			r25 = fma(0, r21, r33)
			r21 = fma(0, r18, r3)
			r18 = fma(r8, r20, r35)
			r8 = (r13 * 1)
			r13 = (r25 * r8)
			r8 = cos(r29)
			r25 = cos(r23)
			r35 = sin(r23)
			r23 = cos(r36)
			r3 = sin(r36)
			r36 = fma(r34, r20, r10)
			r20 = (r21 * r14)
			r21 = (r5 * D[6][1])
			r14 = (r5 * D[5][1])
			r34 = (r5 * D[4][1])
			r5 = fma(r36, D[4][2], r34)
			r34 = fma(r36, D[6][2], r21)
			K[30] = (r13 * D[3][2])
			r13 = r2
			r2 = r4
			if K[31] then
				r4 = rsq(r7)
				r22 = r4
			end
			K[23] = (r8 * r25)
			r4 = sin(r29)
			r29 = (r25 * r3)
			r7 = (r25 * r23)
			r25 = fma(r36, D[5][2], r14)
			r14 = (r35 * r23)
			if K[13] then
				K[28] = rsq(r9)
			end
			K[29] = (r8 * r35)
			r9 = (r35 * r3)
			r35 = fma(r18, D[5][3], r25)
			K[26] = (r20 * D[3][3])
			if (not K[13]) then
				K[9] = 0
			end
			r20 = fma(r18, D[4][3], r5)
			r5 = fma(r18, D[6][3], r34)
			K[27] = fma(r4, r7, r9)
			K[24] = fma(r4, r9, r7)
			r9 = (0.0 - r29)
			K[20] = fma(r4, r14, r9)
			r9 = (0.0 - r14)
			K[19] = fma(r4, r29, r9)
			if r15 then
				r9 = rsq(r19)
				r19 = r9
			else
				r19 = 0
			end
			K[15] = (r8 * r23)
			K[14] = (r8 * r3)
			r3 = K[15]
			if r15 then
				r8 = (r19 * D[10][2])
				r16 = r8
			end
			K[12] = r16
			if r15 then
				r16 = (r19 * D[9][2])
				r13 = r16
			end
			K[10] = r13
			if r15 then
				r13 = (r19 * D[8][2])
				r2 = r13
			end
			K[22] = r2
			if (not r15) then
				K[12] = 0
			end
			if (not r15) then
				K[10] = 0
			end
			if (not r15) then
				K[22] = 0
			end
			K[25] = (0.0 - r4)
			if K[31] then
				r4 = (r22 * D[10][3])
				r3 = r4
			end
			K[17] = r3
			if K[31] then
				r3 = (r22 * D[9][3])
				r4 = r3
			else
				r4 = 0
			end
			K[18] = r4
			if K[31] then
				K[16] = (r22 * D[8][3])
			end
			if (not K[31]) then
				K[17] = 0
			end
			if (not K[31]) then
				K[18] = 0
			end
			K[21] = (r20 + D[4][4])
			K[7] = (r35 + D[5][4])
			K[8] = (r5 + D[6][4])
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
			r8 = (K[11] * r7)
			r7 = fma(0.5, 0, r5)
			r5 = r7
			r9 = fma(0.5, 0, r6)
			r6 = (K[30] * r7)
			if K[13] then
				r5 = K[28]
			end
			r7 = r5
			r5 = K[9]
			if (not K[13]) then
				r7 = 0
			end
			r10 = r7
			if K[13] then
				r11 = (r7 * D[8][1])
				r12 = r11
			else
				r12 = 0
			end
			if K[13] then
				r11 = (r7 * D[10][1])
				r5 = r11
			end
			if K[13] then
				r11 = (r7 * D[9][1])
				r10 = r11
			end
			r11 = (K[26] * r9)
			r9 = (r11 * K[23])
			r7 = (r11 * K[29])
			r13 = (r11 * K[25])
			r14 = (0.0 * r11)
			r11 = fma(r6, K[20], r7)
			r7 = fma(r6, K[27], r9)
			r15 = fma(r6, K[15], r13)
			r13 = r9
			if K[31] then
				r13 = K[16]
			end
			r9 = r13
			if (not K[31]) then
				r9 = 0
			end
			r13 = fma(0.0, r6, r14)
			r6 = fma(K[14], r8, r15)
			r15 = fma(K[19], r8, r7)
			r7 = (0.0 + r6)
			r6 = fma(K[24], r8, r11)
			r11 = (0.0 + r15)
			r15 = (r7 * r5)
			r5 = (r7 * r10)
			r10 = (0.0 + r6)
			r6 = fma(r11, K[12], r15)
			r15 = fma(r11, K[10], r5)
			r5 = (r7 * r12)
			r12 = fma(r10, K[17], r6)
			r6 = fma(r11, K[22], r5)
			r5 = fma(r10, K[18], r15)
			r15 = fma(r10, r9, r6)
			r6 = fma(0.0, r8, r13)
			r13 = (r6 + 1.0)
			r6 = fma(K[21], r13, r15)
			r15 = fma(K[7], r13, r5)
			r5 = fma(K[8], r13, r12)
			r13 = (r6 * W[9][1])
			r12 = (r6 * W[10][1])
			r8 = (r6 * W[8][1])
			r10 = (r6 * W[11][1])
			r6 = fma(r15, W[9][2], r13)
			r13 = fma(r15, W[10][2], r12)
			r12 = fma(r15, W[8][2], r8)
			r8 = fma(r15, W[11][2], r10)
			r10 = fma(r5, W[9][3], r6)
			r6 = fma(r5, W[10][3], r13)
			r13 = fma(r5, W[8][3], r12)
			r12 = fma(r5, W[11][3], r8)
			r5 = (r10 + W[9][4])
			r10 = (r6 + W[10][4])
			r6 = (r13 + W[8][4])
			r2 = r6
			r3 = r5
			r1 = r10
			r10 = (r12 + W[11][4])
			r4 = r10
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

