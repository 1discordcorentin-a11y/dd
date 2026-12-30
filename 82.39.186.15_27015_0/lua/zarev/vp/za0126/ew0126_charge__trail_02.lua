-- oink.industries
-- lua source: lua/zarev/vp/za0126/ew0126_charge__trail_02.lua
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
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = (D[9][1] * D[9][1])
			r5 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = fma(D[10][3], D[10][3], r2)
			r2 = A.ScaleAttr[1]
			r7 = mn(0.0, r4)
			r8 = sqrt(r5)
			r9 = (r7 + (-0.0))
			r7 = clamp(r9, 0.0, 1.0)
			r9 = sqrt(r6)
			r10 = (r8 > 0.0)
			r8 = (r9 > 0.0)
			if r10 then
				r9 = rsq(r5)
				r5 = r9
			else
				r5 = 0
			end
			r9 = (r7 + r2)
			r7 = r5
			if (not r10) then
				r7 = 0
			end
			r5 = r7
			if r8 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if r10 then
				r6 = (r7 * D[10][2])
				r11 = r6
			else
				r11 = 0
			end
			r6 = r11
			if r10 then
				r12 = (r7 * D[9][2])
				r13 = r12
			else
				r13 = 0
			end
			if r10 then
				r10 = (r7 * D[8][2])
				r5 = r10
			end
			if (not r8) then
				r2 = 0
			end
			r10 = r2
			if r8 then
				r7 = (r2 * D[10][3])
				r12 = r7
			else
				r12 = 0
			end
			if r8 then
				r7 = (r2 * D[9][3])
				r14 = r7
			else
				r14 = 0
			end
			if r8 then
				r8 = (r2 * D[8][3])
				r10 = r8
			end
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = A.RandomAttr[3]
			r2 = A.LocalDiffAttr[1]
			r7 = A.LocalDiffAttr[2]
			r15 = A.LocalDiffAttr[3]
			r16 = (r4 * 2.0)
			r17 = A.RandomAttr[2]
			r18 = floor(r16)
			r16 = (r18 < 0.0)
			r19 = (r16 and 1.0 or 0.0)
			r16 = (r4 + r8)
			r20 = (r18 > 0.0)
			r18 = (r20 and 1.0 or 0.0)
			r20 = (r2 * D[6][1])
			r21 = (r2 * D[5][1])
			r22 = (r2 * D[4][1])
			r2 = fma(r16, 0.5, (-0.5))
			r16 = (r4 + r17)
			r23 = (r17 + r8)
			r24 = fma(r7, D[6][2], r20)
			r20 = fma(r7, D[5][2], r21)
			r21 = fma(r7, D[4][2], r22)
			r7 = fma(r16, 0.5, (-0.5))
			r16 = fma(r23, 0.5, (-0.5))
			r23 = (r8 * 2.0)
			r22 = (r17 * 2.0)
			r25 = floor(r23)
			r23 = floor(r22)
			r22 = (r7 * 0)
			r7 = fma(r15, D[6][3], r24)
			r24 = (0.0 - r19)
			r19 = (r24 + r18)
			r18 = fma(r15, D[5][3], r20)
			r20 = fma(r15, D[4][3], r21)
			r15 = (r3 + 0)
			r21 = (r25 < 0.0)
			r24 = (r21 and 1.0 or 0.0)
			r21 = (r2 * 0)
			r2 = (r25 > 0.0)
			r25 = (r2 and 1.0 or 0.0)
			r2 = r5
			r26 = (r23 < 0.0)
			r27 = (r26 and 1.0 or 0.0)
			r26 = (r23 > 0.0)
			r23 = (r26 and 1.0 or 0.0)
			r26 = fma(r15, 0.24000000953674316, 1)
			r28 = (0.0 - r24)
			r24 = (r28 + r25)
			r25 = fma(r15, 0.24000000953674316, 1)
			r28 = fma(r15, 0.24000000953674316, 1)
			r15 = (r3 >= 0)
			r29 = (r15 and 1.0 or 0.0)
			r15 = fma(r22, 2.0, 0)
			r22 = (r3 >= 1)
			r3 = (r22 and 1.0 or 0.0)
			r22 = (0.0 + r7)
			r7 = (0.0 - r27)
			r27 = (r7 + r23)
			r23 = (r16 * 0)
			r16 = fma(r21, 2.0, 0)
			r21 = fma(r29, (-1), 1)
			r7 = (0.0 - r3)
			r30 = fma(r29, r7, r29)
			r7 = (0.0 + r18)
			r18 = (r22 + 9.99999997E-07)
			r22 = fma(r23, 2.0, 0)
			r23 = fma(r26, r30, r21)
			r21 = fma(r29, (-1), 1)
			r26 = (r7 * r11)
			r31 = (0.0 + r20)
			r20 = fma(r29, (-1), 1)
			r29 = A.InitRotateAttr[1]
			r32 = A.InitRotateAttr[2]
			r33 = A.InitRotateAttr[3]
			r34 = (r18 * r13)
			r35 = fma(r25, r30, r21)
			r25 = (r31 * r31)
			r21 = fma(r28, r30, r20)
			r30 = (r19 * 0)
			r19 = (r27 * 0)
			r27 = (r34 == r26)
			r34 = A.ScaleAttr[3]
			r26 = (r24 * 0)
			r24 = fma(r7, r7, r25)
			r25 = fma(r3, 1.2400000095367432, r23)
			r23 = fma(r3, 1.2400000095367432, r35)
			r35 = A.ScaleAttr[2]
			r20 = fma(r3, 1.2400000095367432, r21)
			r21 = (r16 * r30)
			r3 = (r15 * r19)
			r28 = fma(r18, r18, r24)
			r24 = (r22 * r26)
			r36 = rsq(r28)
			r28 = (r9 * r25)
			r25 = fma(r21, (-2.0), r16)
			if r27 then
				r21 = fma(r12, 0.0010000000474974513, r11)
				r6 = r21
			end
			r21 = (r8 + (-0.5))
			r8 = (r30 * r33)
			r30 = (r19 * r29)
			r19 = (r26 * r32)
			r26 = fma(r3, (-2.0), r15)
			r15 = fma(r24, (-2.0), r22)
			r22 = (r4 + (-0.5))
			r4 = fma(r8, (-2.0), r33)
			r33 = fma(r30, (-2.0), r29)
			r30 = (r7 * r36)
			r7 = (r20 * r34)
			r34 = fma(r19, (-2.0), r32)
			r32 = A.LocalPosAttr[1]
			r19 = A.LocalPosAttr[2]
			r20 = A.LocalPosAttr[3]
			r29 = r13
			if r27 then
				r8 = fma(r10, 0.0010000000474974513, r5)
				r2 = r8
			end
			r8 = (r17 + (-0.5))
			r17 = fma(r21, 0, r4)
			r4 = (r18 * r36)
			if r27 then
				r27 = fma(r14, 0.0010000000474974513, r13)
				r29 = r27
			end
			r27 = (r31 * r36)
			r31 = (0.0 - r6)
			r36 = (r30 * r31)
			r31 = fma(r22, 0, r33)
			r33 = fma(r8, 0, r34)
			r34 = (0.0 - r2)
			r8 = (r4 * r34)
			r34 = fma(r25, r1, r17)
			r17 = (0.0 - r29)
			r25 = (r27 * r17)
			r17 = (0.0 - r29)
			r29 = (0.0 - r36)
			r36 = fma(r4, r17, r29)
			r29 = fma(r26, r1, r31)
			r31 = fma(r15, r1, r33)
			r1 = (0.0 - r6)
			r6 = (0.0 - r8)
			r8 = fma(r27, r1, r6)
			K[15] = (r7 * D[3][4])
			r7 = (0.0 - r2)
			r2 = (0.0 - r25)
			r25 = fma(r30, r7, r2)
			r7 = (r36 * r36)
			r2 = sin(r34)
			r1 = cos(r34)
			r34 = (r32 * D[6][1])
			r6 = cos(r29)
			r15 = fma(r8, r8, r7)
			r7 = sin(r29)
			r29 = (r32 * D[4][1])
			r33 = (r32 * D[5][1])
			r32 = sin(r31)
			r26 = fma(r25, r25, r15)
			r15 = fma(r19, D[6][2], r34)
			r34 = rsq(r26)
			r26 = fma(r19, D[4][2], r29)
			K[12] = (r28 * D[3][2])
			r28 = cos(r31)
			r31 = fma(r19, D[5][2], r33)
			r19 = (r1 * r6)
			r33 = (r2 * r7)
			r29 = (r23 * r35)
			r35 = (r7 * r1)
			r23 = (r2 * r6)
			r17 = fma(r20, D[6][3], r15)
			r15 = fma(r32, r33, r19)
			r22 = fma(r32, r19, r33)
			r19 = (r25 * r34)
			r25 = (r8 * r34)
			r8 = (r1 * r28)
			r1 = (r7 * r28)
			r7 = (0.0 - r23)
			r33 = fma(r32, r35, r7)
			r7 = (r15 * r27)
			r14 = (r15 * r30)
			r13 = (r15 * r4)
			r15 = (r2 * r28)
			r2 = (0.0 - r35)
			r35 = fma(r32, r23, r2)
			r23 = (r36 * r34)
			r36 = (r30 * r19)
			r34 = fma(r33, r25, r14)
			r14 = (r6 * r28)
			r28 = (r15 * r30)
			r6 = (r35 * r30)
			r2 = fma(r33, r23, r7)
			K[11] = (r29 * D[3][3])
			r29 = (r15 * r27)
			r7 = (r4 * r23)
			r18 = (0.0 - r36)
			r36 = fma(r4, r25, r18)
			r18 = fma(r33, r19, r13)
			r13 = (r15 * r4)
			r15 = (r35 * r4)
			r4 = (r35 * r27)
			r35 = fma(r8, r25, r28)
			r28 = fma(r22, r25, r6)
			r6 = (r27 * r25)
			r25 = (0.0 - r7)
			r7 = fma(r27, r19, r25)
			r27 = fma(r8, r23, r29)
			K[10] = fma(r1, r36, r2)
			r2 = fma(r8, r19, r13)
			r13 = (0.0 - r6)
			r6 = fma(r30, r23, r13)
			K[7] = fma(r1, r7, r34)
			r34 = fma(r22, r23, r4)
			r4 = (0.0 - r36)
			K[8] = fma(r32, r4, r27)
			r4 = (0.0 - r7)
			K[20] = fma(r32, r4, r35)
			K[19] = fma(r1, r6, r18)
			K[13] = fma(r14, r36, r34)
			r34 = fma(r22, r19, r15)
			r19 = fma(r20, D[4][3], r26)
			r26 = (0.0 - r6)
			K[16] = fma(r32, r26, r2)
			K[21] = fma(r14, r7, r28)
			r28 = fma(r20, D[5][3], r31)
			K[18] = (r19 + D[4][4])
			K[17] = fma(r14, r6, r34)
			K[14] = (r28 + D[5][4])
			K[9] = (r17 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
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
			r6 = (K[15] * r7)
			r7 = (K[12] * r8)
			r8 = (K[11] * r5)
			r5 = (r8 * K[10])
			r9 = (r8 * K[7])
			r10 = fma(r7, K[8], r5)
			r5 = (r8 * K[19])
			r8 = fma(r7, K[20], r9)
			r9 = fma(r6, K[13], r10)
			r10 = fma(r7, K[16], r5)
			r7 = fma(r6, K[21], r8)
			r8 = (K[18] + r9)
			r9 = fma(r6, K[17], r10)
			r10 = (K[14] + r7)
			r7 = (0.0 + r8)
			r8 = (K[9] + r9)
			r9 = (0.0 + r10)
			r10 = (r7 * W[0][1])
			r6 = (r7 * W[1][1])
			r5 = (r7 * W[2][1])
			r11 = (0.0 + r8)
			r8 = (r7 * W[9][1])
			r12 = fma(r9, W[0][2], r10)
			r10 = fma(r9, W[1][2], r6)
			r6 = fma(r9, W[2][2], r5)
			r5 = (r7 * W[3][1])
			r13 = fma(r9, W[9][2], r8)
			r8 = fma(r11, W[0][3], r12)
			r12 = fma(r11, W[1][3], r10)
			r10 = fma(r11, W[2][3], r6)
			r6 = fma(r9, W[3][2], r5)
			r5 = fma(r11, W[9][3], r13)
			r13 = (r8 + W[0][4])
			r8 = (r12 + W[1][4])
			r12 = (r10 + W[2][4])
			r10 = fma(r11, W[3][3], r6)
			r6 = (r5 + W[9][4])
			r5 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r12 + 0)
			r12 = (r10 + W[3][4])
			r10 = fma(r8, W[7][2], r5)
			r5 = fma(r8, W[6][2], r14)
			r8 = (r7 * W[11][1])
			r14 = (r7 * W[8][1])
			r7 = fma(r13, W[7][3], r10)
			r10 = fma(r13, W[6][3], r5)
			r13 = fma(r9, W[11][2], r8)
			r8 = fma(r9, W[8][2], r14)
			r9 = fma(r12, W[7][4], r7)
			r7 = fma(r12, W[6][4], r10)
			r10 = (1.0 / r9)
			r9 = fma(r11, W[11][3], r13)
			r13 = fma(r11, W[8][3], r8)
			r8 = (r9 + W[11][4])
			r9 = (r13 + W[8][4])
			r13 = (r7 * r10)
			r7 = (r13 * r8)
			r3 = r9
			r2 = r6
			r1 = r7
			r4 = r8
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

