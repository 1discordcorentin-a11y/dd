-- oink.industries
-- lua source: lua/zarev/vp/za0056/ew0056_charge__trail_n_4.lua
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
			r4 = (D[9][1] * D[9][1])
			r2 = (D[10][1] * D[10][1])
			r5 = fma(D[9][2], D[9][2], r4)
			r4 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[9][3], D[9][3], r5)
			r5 = A.RandomAttr[1]
			r6 = fma(D[10][3], D[10][3], r4)
			r4 = sqrt(r2)
			r7 = sqrt(r6)
			r8 = A.ScaleAttr[1]
			r9 = (r4 > 0.0)
			r4 = (r7 > 0.0)
			r7 = mn(0.0, r5)
			if r9 then
				r10 = rsq(r2)
				r2 = r10
			else
				r2 = 0
			end
			r10 = r2
			if r4 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r9) then
				r10 = 0
			end
			r6 = r10
			r11 = (r7 + (-0.0))
			r7 = clamp(r11, 0.0, 1.0)
			if (not r4) then
				r2 = 0
			end
			r11 = (r7 + r8)
			r8 = r2
			if r9 then
				r7 = (r10 * D[10][2])
				r12 = r7
			else
				r12 = 0
			end
			r7 = r12
			if r9 then
				r13 = (r10 * D[9][2])
				r14 = r13
			else
				r14 = 0
			end
			r13 = r14
			if r4 then
				r15 = (r2 * D[10][3])
				r16 = r15
			else
				r16 = 0
			end
			if r4 then
				r15 = (r2 * D[9][3])
				r17 = r15
			else
				r17 = 0
			end
			if r9 then
				r9 = (r10 * D[8][2])
				r6 = r9
			end
			if r4 then
				r4 = (r2 * D[8][3])
				r8 = r4
			end
			r4 = (1.0 / r3)
			r3 = (r1 * r4)
			r4 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r9 = (r5 * 2.0)
			r10 = A.LocalDiffAttr[1]
			r15 = A.LocalDiffAttr[2]
			r18 = A.LocalDiffAttr[3]
			r19 = floor(r9)
			r9 = (r19 > 0.0)
			r20 = (r9 and 1.0 or 0.0)
			r9 = (r19 < 0.0)
			r19 = (r9 and 1.0 or 0.0)
			r9 = (r4 + r2)
			r21 = (r5 + r2)
			r22 = (r2 * 2.0)
			r23 = floor(r22)
			r22 = (r10 * D[6][1])
			r24 = (r10 * D[5][1])
			r25 = (r10 * D[4][1])
			r10 = (r5 + r4)
			r26 = fma(r9, 0.5, (-0.5))
			r9 = fma(r15, D[6][2], r22)
			r22 = fma(r15, D[5][2], r24)
			r24 = fma(r15, D[4][2], r25)
			r25 = fma(r10, 0.5, (-0.5))
			r10 = fma(r21, 0.5, (-0.5))
			r21 = (r4 * 2.0)
			r15 = (r26 * 0)
			r26 = floor(r21)
			r21 = (r3 + 0)
			r27 = fma(r18, D[5][3], r22)
			r22 = fma(r18, D[6][3], r9)
			r9 = fma(r18, D[4][3], r24)
			r24 = (0.0 - r19)
			r19 = (r20 + r24)
			r20 = (r26 > 0.0)
			r24 = (r20 and 1.0 or 0.0)
			r20 = fma(0.24000000953674316, r21, 1)
			r18 = (r26 < 0.0)
			r26 = (r18 and 1.0 or 0.0)
			r18 = fma(0.24000000953674316, r21, 1)
			r28 = fma(0.24000000953674316, r21, 1)
			r21 = (r23 > 0.0)
			r29 = (r21 and 1.0 or 0.0)
			r21 = (r25 * 0)
			r25 = (r23 < 0.0)
			r23 = (r25 and 1.0 or 0.0)
			r25 = (0.0 - r26)
			r26 = (r24 + r25)
			r24 = (r3 >= 0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = (0.0 + r27)
			r27 = (0.0 - r23)
			r23 = (r29 + r27)
			r27 = (0.0 + r22)
			r22 = (r3 >= 1)
			r3 = (r22 and 1.0 or 0.0)
			r22 = fma(r25, (-1), 1)
			r29 = fma(r25, (-1), 1)
			r30 = fma(r25, (-1), 1)
			r31 = (r23 * 0)
			r23 = (0.0 + r9)
			r9 = (0.0 - r25)
			r32 = fma(r3, r9, r25)
			r25 = A.InitRotateAttr[1]
			r9 = A.InitRotateAttr[2]
			r33 = A.InitRotateAttr[3]
			r34 = (r27 + 9.99999997E-07)
			r27 = (r10 * 0)
			r10 = (r23 * r23)
			r35 = fma(r15, 2.0, 0)
			r15 = fma(r28, r32, r29)
			r29 = (r24 * r12)
			r28 = (r34 * r14)
			r36 = fma(r21, 2.0, 0)
			r21 = fma(r24, r24, r10)
			r10 = fma(r27, 2.0, 0)
			r27 = fma(r20, r32, r30)
			r30 = fma(r18, r32, r22)
			r32 = (r26 * 0)
			r26 = fma(r34, r34, r21)
			r21 = (r19 * 0)
			r19 = rsq(r26)
			r26 = (r28 == r29)
			r29 = A.ScaleAttr[3]
			r28 = (r35 * r31)
			r18 = fma(r3, 1.2400000095367432, r27)
			r27 = fma(r3, 1.2400000095367432, r30)
			r30 = A.ScaleAttr[2]
			r22 = fma(r3, 1.2400000095367432, r15)
			r3 = (r31 * r9)
			r31 = (r36 * r32)
			r15 = (r10 * r21)
			r20 = (r32 * r25)
			r32 = fma(r28, (-2.0), r35)
			r28 = (r21 * r33)
			r21 = fma(r3, (-2.0), r9)
			r3 = fma(r31, (-2.0), r36)
			r36 = fma(r15, (-2.0), r10)
			r10 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r31 = A.LocalPosAttr[3]
			r9 = (r4 + (-0.5))
			r4 = r6
			if r26 then
				r35 = fma(r16, 0.0010000000474974513, r12)
				r7 = r35
			end
			r35 = (r24 * r19)
			r24 = fma(r20, (-2.0), r25)
			r25 = fma(r28, (-2.0), r33)
			r28 = (r5 + (-0.5))
			r5 = (r2 + (-0.5))
			r2 = fma(r9, 0, r21)
			if r26 then
				r21 = fma(r8, 0.0010000000474974513, r6)
				r4 = r21
			end
			r21 = (r34 * r19)
			if r26 then
				r26 = fma(r17, 0.0010000000474974513, r14)
				r13 = r26
			end
			r26 = (0.0 - r7)
			r17 = (r35 * r26)
			r26 = (r22 * r29)
			r29 = fma(r28, 0, r24)
			r28 = fma(r5, 0, r25)
			r5 = (r23 * r19)
			r23 = (0.0 - r4)
			r19 = (r21 * r23)
			r23 = (0.0 - r13)
			r25 = (0.0 - r17)
			r17 = fma(r21, r23, r25)
			r25 = fma(r32, r1, r2)
			r2 = fma(r3, r1, r29)
			r29 = fma(r36, r1, r28)
			r28 = (0.0 - r13)
			r13 = (r5 * r28)
			r28 = (0.0 - r7)
			r7 = (0.0 - r19)
			r19 = fma(r5, r28, r7)
			r7 = (r17 * r17)
			r28 = (r10 * D[6][1])
			r1 = (r10 * D[4][1])
			r36 = (0.0 - r4)
			r4 = (0.0 - r13)
			r13 = fma(r35, r36, r4)
			r36 = sin(r2)
			r4 = cos(r2)
			r2 = fma(r19, r19, r7)
			r7 = cos(r29)
			r3 = sin(r29)
			r29 = (r10 * D[5][1])
			r10 = cos(r25)
			K[19] = (r26 * D[3][4])
			r26 = fma(r15, D[6][2], r28)
			r28 = sin(r25)
			r25 = fma(r13, r13, r2)
			r2 = (r27 * r30)
			r30 = rsq(r25)
			r25 = fma(r15, D[5][2], r29)
			r29 = fma(r15, D[4][2], r1)
			r15 = (r11 * r18)
			r18 = (r4 * r7)
			r11 = (r36 * r3)
			r1 = (r36 * r7)
			r27 = (r3 * r10)
			r32 = (r7 * r10)
			r7 = (r3 * r4)
			r3 = (r36 * r10)
			r36 = (r4 * r10)
			r4 = fma(r28, r11, r18)
			r10 = fma(r28, r18, r11)
			r18 = (r19 * r30)
			r19 = (r27 * r35)
			r11 = (r13 * r30)
			r13 = (r17 * r30)
			r30 = (r27 * r5)
			r17 = (0.0 - r7)
			r23 = fma(r28, r1, r17)
			r17 = (0.0 - r1)
			r1 = fma(r28, r7, r17)
			r7 = (r27 * r21)
			r27 = (r4 * r5)
			r17 = (r4 * r35)
			r24 = (r4 * r21)
			r4 = fma(r32, r18, r19)
			r19 = (r35 * r11)
			r22 = fma(r32, r13, r30)
			r30 = (r1 * r35)
			r14 = fma(r32, r11, r7)
			r32 = (r21 * r13)
			r7 = fma(r23, r13, r27)
			K[9] = (r2 * D[3][3])
			r2 = (0.0 - r19)
			r19 = fma(r21, r18, r2)
			r2 = fma(r23, r18, r17)
			r17 = (r1 * r21)
			r21 = fma(r10, r18, r30)
			r30 = (r1 * r5)
			r1 = (r5 * r18)
			r18 = (0.0 - r32)
			r32 = fma(r5, r11, r18)
			K[14] = (r15 * D[3][2])
			K[16] = fma(r3, r19, r7)
			r7 = fma(r23, r11, r24)
			r23 = (0.0 - r1)
			r1 = fma(r35, r13, r23)
			K[12] = fma(r3, r32, r2)
			r2 = fma(r10, r13, r30)
			r30 = (0.0 - r19)
			K[8] = fma(r28, r30, r22)
			K[18] = fma(r3, r1, r7)
			r3 = (0.0 - r32)
			K[20] = fma(r28, r3, r4)
			K[21] = fma(r36, r19, r2)
			r2 = fma(r31, D[4][3], r29)
			K[15] = fma(r36, r32, r21)
			r32 = fma(r10, r11, r17)
			r17 = (0.0 - r1)
			K[17] = fma(r28, r17, r14)
			r28 = fma(r31, D[5][3], r25)
			K[7] = (r2 + D[4][4])
			K[11] = fma(r36, r1, r32)
			r36 = fma(r31, D[6][3], r26)
			K[13] = (r28 + D[5][4])
			K[10] = (r36 + D[6][4])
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[19] * r7)
			r7 = (K[9] * r8)
			r8 = (K[14] * r6)
			r6 = (r7 * K[16])
			r9 = (r7 * K[12])
			r10 = fma(r8, K[8], r6)
			r6 = (r7 * K[18])
			r7 = fma(r8, K[20], r9)
			r9 = fma(r5, K[21], r10)
			r10 = fma(r8, K[17], r6)
			r6 = fma(r5, K[15], r7)
			r7 = (K[7] + r9)
			r9 = fma(r5, K[11], r10)
			r10 = (K[13] + r6)
			r6 = (0.0 + r7)
			r7 = (K[10] + r9)
			r9 = (0.0 + r10)
			r10 = (r6 * W[0][1])
			r5 = (r6 * W[1][1])
			r8 = (r6 * W[2][1])
			r11 = (0.0 + r7)
			r7 = (r6 * W[9][1])
			r12 = fma(r9, W[0][2], r10)
			r10 = fma(r9, W[1][2], r5)
			r5 = fma(r9, W[2][2], r8)
			r8 = (r6 * W[3][1])
			r13 = fma(r9, W[9][2], r7)
			r7 = fma(r11, W[0][3], r12)
			r12 = fma(r11, W[1][3], r10)
			r10 = fma(r11, W[2][3], r5)
			r5 = fma(r11, W[9][3], r13)
			r13 = (r7 + W[0][4])
			r7 = fma(r9, W[3][2], r8)
			r8 = (r12 + W[1][4])
			r12 = (r10 + W[2][4])
			r10 = (r5 + W[9][4])
			r5 = (r13 * W[7][1])
			r3 = r10
			r10 = fma(r11, W[3][3], r7)
			r7 = (r12 + 0)
			r12 = (r13 * W[6][1])
			r13 = fma(r8, W[7][2], r5)
			r5 = (r10 + W[3][4])
			r10 = fma(r8, W[6][2], r12)
			r8 = (r6 * W[11][1])
			r12 = fma(r7, W[7][3], r13)
			r13 = (r6 * W[8][1])
			r6 = fma(r7, W[6][3], r10)
			r7 = fma(r9, W[11][2], r8)
			r8 = fma(r5, W[7][4], r12)
			r12 = fma(r9, W[8][2], r13)
			r9 = (1.0 / r8)
			r8 = fma(r5, W[6][4], r6)
			r6 = fma(r11, W[11][3], r7)
			r7 = fma(r11, W[8][3], r12)
			r11 = (r6 + W[11][4])
			r6 = (r7 + W[8][4])
			r4 = r11
			r7 = (r8 * r9)
			r2 = r6
			r6 = (r7 * r11)
			r1 = r6
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

