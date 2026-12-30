-- oink.industries
-- lua source: lua/zarev/vp/za0056/ew0056_charge__trail_n_2.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37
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
			r2 = A.RandomAttr[1]
			r6 = fma(D[9][3], D[9][3], r5)
			r5 = fma(D[10][3], D[10][3], r4)
			r4 = sqrt(r6)
			r7 = sqrt(r5)
			r8 = (r4 > 0.0)
			r4 = A.ScaleAttr[1]
			r9 = (r7 > 0.0)
			r7 = mn(0.0, r2)
			r10 = (r7 + (-0.0))
			r7 = clamp(r10, 0.0, 1.0)
			if r8 then
				r10 = rsq(r6)
				r6 = r10
			else
				r6 = 0
			end
			r10 = r6
			if r9 then
				r6 = rsq(r5)
				r5 = r6
			else
				r5 = 0
			end
			r6 = r5
			if (not r8) then
				r10 = 0
			end
			r5 = r10
			if (not r9) then
				r6 = 0
			end
			r11 = (r7 + r4)
			r7 = r6
			if r8 then
				r4 = (r10 * D[10][2])
				r12 = r4
			else
				r12 = 0
			end
			r4 = r12
			if r8 then
				r13 = (r10 * D[9][2])
				r14 = r13
			else
				r14 = 0
			end
			r13 = r14
			if r9 then
				r15 = (r6 * D[10][3])
				r16 = r15
			else
				r16 = 0
			end
			if r9 then
				r15 = (r6 * D[9][3])
				r17 = r15
			else
				r17 = 0
			end
			if r8 then
				r8 = (r10 * D[8][2])
				r5 = r8
			end
			r8 = r5
			if r9 then
				r9 = (r6 * D[8][3])
				r7 = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[3]
			r6 = A.LocalDiffAttr[1]
			r10 = A.LocalDiffAttr[2]
			r15 = A.LocalDiffAttr[3]
			r18 = A.RandomAttr[2]
			r19 = (r2 + r9)
			r20 = (r9 * 2.0)
			r21 = floor(r20)
			r20 = (r6 * D[6][1])
			r22 = (r6 * D[5][1])
			r23 = (r6 * D[4][1])
			r6 = fma(r19, 0.5, (-0.5))
			r19 = (r2 + r18)
			r24 = (r18 + r9)
			r25 = fma(r10, D[6][2], r20)
			r20 = fma(r10, D[5][2], r22)
			r22 = fma(r10, D[4][2], r23)
			r23 = (r2 * 2.0)
			r10 = floor(r23)
			r23 = fma(r19, 0.5, (-0.5))
			r19 = fma(r24, 0.5, (-0.5))
			r24 = (r6 * 0)
			r6 = (r18 * 2.0)
			r26 = (r19 * 0)
			r19 = floor(r6)
			r6 = fma(r24, 2.0, 0)
			r24 = (r10 < 0.0)
			r27 = (r24 and 1.0 or 0.0)
			r24 = (r3 + 0)
			r28 = (r10 > 0.0)
			r10 = (r28 and 1.0 or 0.0)
			r28 = fma(r15, D[5][3], r20)
			r20 = fma(r24, 0.19999998807907104, 0.80000001192092896)
			r29 = fma(r24, 0.19999998807907104, 0.80000001192092896)
			r30 = (r19 < 0.0)
			r31 = (r30 and 1.0 or 0.0)
			r30 = (0.0 - r27)
			r27 = (r30 + r10)
			r30 = (r19 > 0.0)
			r19 = (r30 and 1.0 or 0.0)
			r30 = fma(r15, D[6][3], r25)
			r25 = fma(r15, D[4][3], r22)
			r22 = fma(r24, 0.19999998807907104, 0.80000001192092896)
			r24 = (r21 < 0.0)
			r15 = (r24 and 1.0 or 0.0)
			r24 = (r21 > 0.0)
			r21 = (r24 and 1.0 or 0.0)
			r24 = (0.0 - r31)
			r31 = (r24 + r19)
			r19 = (r3 >= 0)
			r24 = (r19 and 1.0 or 0.0)
			r19 = (0.0 + r25)
			r25 = (r3 >= 1)
			r3 = (r25 and 1.0 or 0.0)
			r25 = (0.0 - r15)
			r15 = (r25 + r21)
			r21 = fma(r24, (-0.80000001192092896), 0.80000001192092896)
			r25 = fma(r24, (-0.80000001192092896), 0.80000001192092896)
			r10 = fma(r24, (-0.80000001192092896), 0.80000001192092896)
			r32 = (0.0 - r3)
			r33 = fma(r24, r32, r24)
			r24 = (r23 * 0)
			r23 = A.InitRotateAttr[1]
			r32 = A.InitRotateAttr[2]
			r34 = A.InitRotateAttr[3]
			r35 = (r27 * 0)
			r27 = (0.0 + r30)
			r30 = fma(r29, r33, r10)
			r29 = (0.0 + r28)
			r28 = fma(r26, 2.0, 0)
			r26 = fma(r20, r33, r25)
			r25 = fma(r22, r33, r21)
			r21 = (r27 + 9.99999997E-07)
			r27 = fma(r3, 1, r30)
			r30 = (r19 * r19)
			r33 = (r29 * r12)
			r22 = fma(r24, 2.0, 0)
			r24 = (r15 * 0)
			r15 = (r21 * r14)
			r20 = (r31 * 0)
			r31 = fma(r29, r29, r30)
			r30 = fma(r3, 1, r25)
			r25 = fma(r3, 1, r26)
			r3 = (r15 == r33)
			r33 = A.ScaleAttr[3]
			r15 = fma(r21, r21, r31)
			r31 = (r22 * r20)
			r26 = rsq(r15)
			r15 = (r28 * r24)
			r10 = (r20 * r23)
			r20 = (r6 * r35)
			r36 = (r35 * r34)
			r35 = (r24 * r32)
			r24 = fma(r31, (-2.0), r22)
			r22 = fma(r15, (-2.0), r28)
			r28 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r31 = A.LocalPosAttr[3]
			r37 = fma(r10, (-2.0), r23)
			r23 = (r2 + (-0.5))
			if r3 then
				r2 = fma(r16, 0.0010000000474974513, r12)
				r4 = r2
			end
			r2 = fma(r36, (-2.0), r34)
			if r3 then
				r34 = fma(r7, 0.0010000000474974513, r5)
				r8 = r34
			end
			r34 = (r29 * r26)
			r29 = (r21 * r26)
			r21 = fma(r35, (-2.0), r32)
			if r3 then
				r3 = fma(r17, 0.0010000000474974513, r14)
				r13 = r3
			end
			r3 = (r9 + (-0.5))
			r9 = (r18 + (-0.5))
			r18 = (0.0 - r4)
			r14 = (r34 * r18)
			r18 = fma(r23, 0, r37)
			r23 = (r19 * r26)
			r19 = A.ScaleAttr[2]
			r26 = (0.0 - r8)
			r37 = (r29 * r26)
			r26 = fma(r20, (-2.0), r6)
			r20 = fma(r3, 0, r2)
			r2 = fma(r9, 0, r21)
			r9 = (0.0 - r13)
			r21 = (0.0 - r14)
			r14 = fma(r29, r9, r21)
			r21 = (r25 * r33)
			r33 = (0.0 - r4)
			r4 = (0.0 - r37)
			r37 = fma(r23, r33, r4)
			r33 = fma(r24, r1, r18)
			r24 = fma(r26, r1, r20)
			r20 = (r28 * D[6][1])
			r26 = (r28 * D[4][1])
			r18 = (r28 * D[5][1])
			r28 = (0.0 - r13)
			r13 = (r23 * r28)
			r28 = fma(r22, r1, r2)
			r2 = (r14 * r14)
			r22 = fma(r15, D[6][2], r20)
			r20 = (r11 * r27)
			r27 = sin(r33)
			r11 = cos(r33)
			r33 = (0.0 - r8)
			r8 = (0.0 - r13)
			r13 = fma(r34, r33, r8)
			r8 = sin(r24)
			r33 = cos(r24)
			r24 = fma(r37, r37, r2)
			r2 = cos(r28)
			r1 = fma(r15, D[4][2], r26)
			r26 = sin(r28)
			r28 = fma(r15, D[5][2], r18)
			r18 = (r30 * r19)
			K[13] = (r20 * D[3][2])
			K[11] = (r21 * D[3][4])
			r21 = fma(r13, r13, r24)
			r24 = fma(r31, D[4][3], r1)
			r1 = rsq(r21)
			K[9] = (r18 * D[3][3])
			r18 = (r8 * r11)
			r21 = (r27 * r33)
			r20 = (r33 * r11)
			r19 = (r27 * r8)
			r30 = (r8 * r2)
			r8 = (r33 * r2)
			r33 = (r27 * r2)
			r27 = (0.0 - r18)
			r15 = fma(r26, r21, r27)
			r27 = (0.0 - r21)
			r21 = fma(r26, r18, r27)
			r27 = fma(r26, r19, r20)
			r18 = (r30 * r23)
			r4 = (r14 * r1)
			r14 = (r13 * r1)
			r13 = (r11 * r2)
			r11 = fma(r26, r20, r19)
			r20 = (r37 * r1)
			r37 = (r27 * r34)
			r1 = (r30 * r29)
			r19 = (r30 * r34)
			r30 = fma(r8, r4, r18)
			r18 = (r27 * r23)
			r2 = (r34 * r14)
			r25 = (r27 * r29)
			r27 = fma(r15, r20, r37)
			r37 = fma(r8, r14, r1)
			r1 = fma(r8, r20, r19)
			r8 = (r21 * r34)
			r19 = (r29 * r4)
			r9 = fma(r15, r4, r18)
			r18 = (0.0 - r2)
			r2 = fma(r29, r20, r18)
			r18 = (r21 * r23)
			r3 = (r23 * r20)
			r6 = fma(r11, r20, r8)
			r8 = (0.0 - r19)
			r19 = fma(r23, r14, r8)
			K[19] = fma(r33, r2, r9)
			r9 = fma(r15, r14, r25)
			r25 = fma(r11, r4, r18)
			r18 = (0.0 - r3)
			r3 = fma(r34, r4, r18)
			K[12] = fma(r33, r19, r27)
			r27 = (0.0 - r2)
			K[21] = fma(r26, r27, r30)
			r27 = (0.0 - r19)
			K[18] = fma(r26, r27, r1)
			r1 = (r21 * r29)
			K[14] = fma(r33, r3, r9)
			K[16] = fma(r13, r2, r25)
			K[15] = fma(r13, r19, r6)
			r6 = fma(r31, D[5][3], r28)
			r28 = fma(r11, r14, r1)
			r11 = (0.0 - r3)
			K[7] = fma(r26, r11, r37)
			K[8] = (r24 + D[4][4])
			K[17] = (r6 + D[5][4])
			K[20] = fma(r13, r3, r28)
			r28 = fma(r31, D[6][3], r22)
			K[10] = (r28 + D[6][4])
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
			r6 = (K[9] * r5)
			r5 = (K[13] * r8)
			r8 = (r6 * K[19])
			r9 = (K[11] * r7)
			r7 = (r6 * K[12])
			r10 = fma(r5, K[21], r8)
			r8 = fma(r5, K[18], r7)
			r7 = (r6 * K[14])
			r6 = fma(r9, K[16], r10)
			r10 = fma(r9, K[15], r8)
			r8 = fma(r5, K[7], r7)
			r7 = (K[8] + r6)
			r6 = (K[17] + r10)
			r10 = fma(r9, K[20], r8)
			r8 = (0.0 + r7)
			r7 = (0.0 + r6)
			r6 = (K[10] + r10)
			r10 = (r8 * W[0][1])
			r9 = (r8 * W[1][1])
			r5 = (r8 * W[2][1])
			r11 = (r8 * W[11][1])
			r12 = (r8 * W[9][1])
			r13 = (0.0 + r6)
			r6 = fma(r7, W[0][2], r10)
			r10 = fma(r7, W[1][2], r9)
			r9 = fma(r7, W[2][2], r5)
			r5 = (r8 * W[3][1])
			r14 = (r8 * W[8][1])
			r8 = fma(r7, W[11][2], r11)
			r11 = fma(r13, W[0][3], r6)
			r6 = fma(r13, W[1][3], r10)
			r10 = fma(r13, W[2][3], r9)
			r9 = fma(r7, W[3][2], r5)
			r5 = fma(r7, W[9][2], r12)
			r12 = fma(r7, W[8][2], r14)
			r14 = (r11 + W[0][4])
			r11 = (r6 + W[1][4])
			r6 = (r10 + W[2][4])
			r10 = fma(r13, W[3][3], r9)
			r9 = fma(r13, W[11][3], r8)
			r8 = fma(r13, W[9][3], r5)
			r5 = (r14 * W[7][1])
			r7 = (r14 * W[6][1])
			r14 = (r6 + 0)
			r6 = (r10 + W[3][4])
			r10 = fma(r13, W[8][3], r12)
			r13 = (r9 + W[11][4])
			r9 = fma(r11, W[7][2], r5)
			r5 = fma(r11, W[6][2], r7)
			r11 = (r8 + W[9][4])
			r8 = (r10 + W[8][4])
			r10 = fma(r14, W[7][3], r9)
			r2 = r8
			r3 = r11
			r11 = fma(r14, W[6][3], r5)
			r5 = fma(r6, W[7][4], r10)
			r10 = fma(r6, W[6][4], r11)
			r6 = (1.0 / r5)
			r5 = (r10 * r6)
			r10 = (r5 * r13)
			r1 = r10
			r4 = r13
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

