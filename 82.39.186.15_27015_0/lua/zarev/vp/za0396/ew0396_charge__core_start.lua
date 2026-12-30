-- oink.industries
-- lua source: lua/zarev/vp/za0396/ew0396_charge__core_start.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local sin = H.sin
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39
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
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r7 = (r4 + r5)
			r8 = (r5 + r2)
			r9 = (r4 + r2)
			r10 = fma(r7, 0.5, (-0.5))
			r7 = fma(r8, 0.5, (-0.5))
			r8 = fma(r9, 0.5, (-0.5))
			r9 = (r4 * 2.0)
			r11 = floor(r9)
			r9 = (r11 < 0.0)
			r12 = (r9 and 1.0 or 0.0)
			r9 = (r11 > 0.0)
			r11 = (r9 and 1.0 or 0.0)
			r9 = (r3 + 0)
			r13 = (r3 + (-0.55000001192092896))
			r14 = fma(r9, 0.39999998509883899, 0.12999999523162842)
			r15 = fma(r9, 0.39999998509883899, 0.12999999523162842)
			r16 = fma(r9, 0.39999998509883899, 0.12999999523162842)
			r9 = (r2 * 2.0)
			r17 = (0.0 - r12)
			r12 = (r17 + r11)
			r17 = floor(r9)
			r9 = (r5 * 2.0)
			r11 = (r3 + (-0.20000000298023224))
			r18 = floor(r9)
			r9 = fma(3.5454551858351167, r13, 0.57999998331069946)
			r19 = fma(3.5454551858351167, r13, 0.57999998331069946)
			r20 = fma(3.5454551858351167, r13, 0.57999998331069946)
			r13 = (r3 + (-0.87999999523162842))
			r21 = (r3 + (-0.37000000476837158))
			r22 = fma(0.47058821982578442, r11, 0.20999999344348907)
			r23 = fma(0.47058821982578442, r11, 0.20999999344348907)
			r24 = (r3 + (-0.76999998092651367))
			r25 = fma(0.47058821982578442, r11, 0.20999999344348907)
			r11 = (r17 < 0.0)
			r26 = (r11 and 1.0 or 0.0)
			r11 = fma(1.6111110007321436, r21, 0.28999999165534973)
			r27 = fma(1.6111110007321436, r21, 0.28999999165534973)
			r28 = fma(1.6111110007321436, r21, 0.28999999165534973)
			r21 = fma(2.272726977167089, r24, 1.3600000143051147)
			r29 = fma(1.3333330021964311, r13, 1.6100000143051147)
			r30 = (r17 > 0.0)
			r17 = (r30 and 1.0 or 0.0)
			r30 = fma(2.272726977167089, r24, 1.3600000143051147)
			r31 = (r18 < 0.0)
			r32 = (r31 and 1.0 or 0.0)
			r31 = fma(2.272726977167089, r24, 1.3600000143051147)
			r24 = (r18 > 0.0)
			r18 = (r24 and 1.0 or 0.0)
			r24 = fma(1.3333330021964311, r13, 1.6100000143051147)
			r33 = fma(1.3333330021964311, r13, 1.6100000143051147)
			r13 = (0.0 - r26)
			r26 = (r13 + r17)
			r13 = (r3 >= 0)
			r17 = (r13 and 1.0 or 0.0)
			r13 = (0.0 - r32)
			r32 = (r13 + r18)
			r13 = (r3 >= 0.20000000298023224)
			r18 = (r13 and 1.0 or 0.0)
			r13 = fma(r17, (-0.12999999523162842), 0.12999999523162842)
			r34 = fma(r17, (-0.12999999523162842), 0.12999999523162842)
			r35 = fma(r17, (-0.12999999523162842), 0.12999999523162842)
			r36 = (r7 * 0)
			r7 = (0.0 - r17)
			r37 = fma(r18, r7, r17)
			r7 = (r10 * 0)
			r10 = (r8 * 0)
			r8 = fma(r36, 2.0, 0)
			r36 = (r3 >= 0.37000000476837158)
			r17 = (r36 and 1.0 or 0.0)
			r36 = fma(r7, 2.0, 0)
			r7 = fma(r10, 2.0, 0)
			r10 = fma(r14, r37, r13)
			r14 = fma(r15, r37, r34)
			r34 = fma(r16, r37, r35)
			r16 = (0.0 - r17)
			r35 = fma(r18, r16, r18)
			r16 = A.InitRotateAttr[1]
			r18 = A.InitRotateAttr[2]
			r37 = A.InitRotateAttr[3]
			r15 = (r32 * 0)
			r32 = (r3 >= 0.55000001192092896)
			r13 = (r32 and 1.0 or 0.0)
			r32 = (r26 * 0)
			r26 = fma(r22, r35, r10)
			r22 = fma(r25, r35, r34)
			r25 = (0.0 - r13)
			r34 = fma(r17, r25, r17)
			r17 = (r12 * 0)
			r12 = fma(r23, r35, r14)
			r23 = (r36 * r15)
			r14 = fma(r11, r34, r26)
			r11 = (r8 * r32)
			r26 = (r7 * r17)
			r35 = fma(r27, r34, r12)
			r12 = A.ScaleAttr[4]
			r27 = fma(r28, r34, r22)
			r28 = fma(r23, (-2.0), r36)
			r36 = fma(r11, (-2.0), r8)
			r8 = A.LocalVecAttr[1]
			r11 = A.LocalVecAttr[2]
			r23 = A.LocalVecAttr[3]
			r34 = fma(r26, (-2.0), r7)
			r7 = (r32 * r18)
			r32 = A.LocalPosAttr[1]
			r26 = A.LocalPosAttr[2]
			r22 = A.LocalPosAttr[3]
			r25 = (r1 + D[2][4])
			r10 = (r3 >= 0.76999998092651367)
			r38 = (r10 and 1.0 or 0.0)
			r10 = (r15 * r16)
			r15 = (r17 * r37)
			r17 = (r2 + (-0.5))
			r2 = fma(r7, (-2.0), r18)
			r18 = (r25 * r25)
			r7 = (0.0 - r38)
			r39 = fma(r13, r7, r13)
			r13 = fma(r10, (-2.0), r16)
			r10 = (r3 >= 0.87999999523162842)
			r16 = (r10 and 1.0 or 0.0)
			r10 = fma(r15, (-2.0), r37)
			r15 = (r4 + (-0.5))
			r4 = (r18 * 0)
			r18 = fma(r9, r39, r14)
			r9 = fma(r19, r39, r35)
			r19 = fma(r20, r39, r27)
			r27 = (0.0 - r16)
			r20 = fma(r38, r27, r38)
			r38 = (r5 + (-0.5))
			r5 = (r4 * 0.5)
			r27 = (r5 * 0)
			r5 = (r4 * 0.5)
			r39 = (r5 * (-1))
			r5 = (r4 * 0.5)
			r4 = (r5 * 0)
			r5 = (r3 >= 1)
			r3 = (r5 and 1.0 or 0.0)
			r5 = fma(r15, 0, r13)
			r15 = fma(r38, 0, r2)
			r38 = fma(r17, 0, r10)
			r10 = fma(r21, r20, r9)
			r9 = A.ScaleAttr[2]
			r21 = fma(r25, r8, r27)
			r8 = A.ScaleAttr[3]
			r27 = fma(r31, r20, r19)
			r31 = (0.0 - r3)
			r19 = fma(r16, r31, r16)
			r16 = fma(r25, r11, r39)
			r39 = fma(r28, r1, r5)
			r28 = fma(r36, r1, r15)
			r36 = fma(r34, r1, r38)
			r1 = fma(r30, r20, r18)
			r30 = fma(r25, r23, r4)
			r25 = fma(r33, r19, r27)
			r33 = fma(r24, r19, r10)
			r24 = fma(r29, r19, r1)
			r29 = cos(r39)
			r1 = sin(r39)
			r39 = fma(r21, r12, r32)
			K[8] = sin(r36)
			r32 = fma(r30, r12, r22)
			r22 = cos(r28)
			r30 = fma(r3, 1.7699999809265137, r33)
			r33 = cos(r36)
			r36 = fma(r3, 1.7699999809265137, r25)
			r25 = sin(r28)
			r28 = fma(r3, 1.7699999809265137, r24)
			r24 = fma(r16, r12, r26)
			r26 = (r39 * D[5][1])
			r12 = (r39 * D[6][1])
			r16 = (r39 * D[4][1])
			r39 = (r30 * r9)
			r30 = (r36 * r8)
			r8 = (r6 * r28)
			r28 = fma(r24, D[5][2], r26)
			r26 = fma(r24, D[6][2], r12)
			r12 = (r29 * r22)
			K[16] = (r33 * r22)
			r6 = (r1 * r22)
			r22 = (r1 * r25)
			K[19] = (r33 * r1)
			K[12] = (r33 * r29)
			r1 = fma(r24, D[4][2], r16)
			r24 = (r29 * r25)
			K[15] = (r39 * D[3][3])
			K[20] = (r33 * r25)
			r25 = fma(r32, D[5][3], r28)
			r28 = fma(r32, D[6][3], r26)
			r26 = fma(r32, D[4][3], r1)
			r1 = (0.0 - r24)
			K[21] = fma(K[8], r6, r1)
			K[7] = (r8 * D[3][2])
			r8 = (0.0 - r6)
			K[13] = fma(K[8], r24, r8)
			K[9] = fma(K[8], r12, r22)
			K[17] = fma(K[8], r22, r12)
			K[14] = (r30 * D[3][4])
			K[11] = (r26 + D[4][4])
			K[18] = (r25 + D[5][4])
			K[10] = (r28 + D[6][4])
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
			r6 = (K[15] * r5)
			r5 = (K[7] * r8)
			r8 = (0.0 - r6)
			r9 = (K[8] * r8)
			r8 = (K[12] * r6)
			r10 = (K[14] * r7)
			r7 = fma(K[16], r5, r9)
			r9 = fma(K[9], r5, r8)
			r8 = (K[19] * r6)
			r6 = fma(K[20], r10, r7)
			r7 = fma(K[13], r10, r9)
			r9 = fma(K[21], r5, r8)
			r8 = (r6 * W[12][1])
			r5 = (r6 * W[13][1])
			r11 = fma(K[17], r10, r9)
			r10 = fma(r7, W[12][2], r8)
			r8 = (r6 * W[14][1])
			r6 = fma(r7, W[13][2], r5)
			r5 = fma(r11, W[12][3], r10)
			r10 = fma(r7, W[14][2], r8)
			r8 = fma(r11, W[13][3], r6)
			r6 = (r5 + W[12][4])
			r5 = (r8 + W[13][4])
			r8 = fma(r11, W[14][3], r10)
			r11 = (K[11] + r6)
			r6 = (K[18] + r5)
			r5 = (r8 + W[14][4])
			r8 = (r11 * W[11][1])
			r10 = (r11 * W[10][1])
			r7 = (r11 * W[9][1])
			r9 = (r11 * W[8][1])
			r11 = (K[10] + r5)
			r5 = fma(r6, W[11][2], r8)
			r8 = fma(r6, W[10][2], r10)
			r10 = fma(r6, W[9][2], r7)
			r7 = fma(r6, W[8][2], r9)
			r9 = fma(r11, W[11][3], r5)
			r5 = fma(r11, W[10][3], r8)
			r8 = fma(r11, W[9][3], r10)
			r10 = fma(r11, W[8][3], r7)
			r7 = (r9 + W[11][4])
			r9 = (r5 + W[10][4])
			r5 = (r8 + W[9][4])
			r8 = (r10 + W[8][4])
			r3 = r8
			r4 = r5
			r1 = r9
			r2 = r7
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

