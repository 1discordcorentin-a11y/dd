-- oink.industries
-- lua source: lua/zarev/vp/za0566/ew0566_deru__wind_copy2_copy1_copy1_copy1_copy1.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41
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
			r9 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r10 = (r2 * 2.0)
			r15 = floor(r10)
			r10 = (r1 + D[2][4])
			r18 = (r9 * 2.0)
			r19 = floor(r18)
			r18 = A.LocalVecAttr[1]
			r20 = A.LocalVecAttr[2]
			r21 = A.LocalVecAttr[3]
			r22 = (r2 + r9)
			r23 = (r15 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (r1 < 0.0010000000474974513)
			r25 = (r9 + r6)
			r26 = (r2 + r6)
			r27 = fma(r22, 0.5, (-0.5))
			r22 = fma(r25, 0.5, (-0.5))
			r25 = (r15 > 0.0)
			r15 = (r25 and 1.0 or 0.0)
			r25 = fma(r26, 0.5, (-0.5))
			r26 = (0.0 - r24)
			r24 = (r26 + r15)
			r15 = (r10 * (-1/0))
			r26 = exp2(r15)
			r15 = fma((-0), r26, 0)
			r26 = (0.0 - r15)
			r15 = (r10 + r26)
			r26 = (r15 * 1)
			r15 = (r26 * 0)
			r26 = (r15 * 0)
			r28 = (r15 * (-1))
			r29 = (r15 * 0)
			r15 = (r10 * (-1/0))
			r10 = exp2(r15)
			r15 = fma(r10, (-1), 1)
			r10 = fma(r15, r18, r26)
			r26 = fma(r15, r20, r28)
			r28 = fma(r15, r21, r29)
			r29 = (r1 * (-1/0))
			r15 = exp2(r29)
			r29 = fma((-0), r15, 0)
			r15 = (0.0 - r29)
			r29 = (r1 + r15)
			r15 = (r29 * 1)
			r29 = (r15 * 0)
			r15 = (r29 * 0)
			r30 = (r29 * (-1))
			r31 = (r29 * 0)
			r29 = (r1 * (-1/0))
			r32 = exp2(r29)
			r29 = fma(r32, (-1), 1)
			r32 = (r3 >= 0)
			r33 = (r32 and 1.0 or 0.0)
			r32 = (r3 + 0)
			r34 = fma(r29, r20, r30)
			r30 = fma(r29, r21, r31)
			r31 = (r3 >= 1)
			r3 = (r31 and 1.0 or 0.0)
			r31 = fma(r29, r18, r15)
			r15 = r31
			r31 = r34
			r34 = r30
			if r23 then
				r23 = (r18 * r18)
				r30 = fma(r20, r20, r23)
				r23 = fma(r21, r21, r30)
				r30 = rsq(r23)
				r23 = (r30 * r18)
				r18 = (r30 * r20)
				r20 = (r30 * r21)
				r30 = fma(r23, (-0.0010000000474974513), r10)
				r23 = fma(r18, (-0.0010000000474974513), r26)
				r18 = fma(r20, (-0.0010000000474974513), r28)
				r15 = r30
				r31 = r23
				r34 = r18
			end
			r18 = (0.0 - r15)
			r15 = (r10 + r18)
			r18 = (r19 < 0.0)
			r23 = (r18 and 1.0 or 0.0)
			r18 = (0.0 - r31)
			r31 = (r26 + r18)
			r18 = (r19 > 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = fma(r32, 0.34000003337860107, 1.0199999809265137)
			r30 = fma(r32, 0, 1)
			r20 = (r15 * D[4][1])
			r21 = fma(r32, 0.34000003337860107, 1.0199999809265137)
			r32 = (r15 * D[6][1])
			r29 = (r15 * D[5][1])
			r15 = (0.0 - r23)
			r23 = (r15 + r19)
			r19 = (0.0 - r34)
			r34 = (r28 + r19)
			r19 = fma(r31, D[4][2], r20)
			r20 = fma(r31, D[6][2], r32)
			r32 = fma(r31, D[5][2], r29)
			r29 = fma(r34, D[4][3], r19)
			r19 = fma(r34, D[6][3], r20)
			r20 = fma(r34, D[5][3], r32)
			r32 = (r6 * 2.0)
			r34 = fma(r33, (-1.0199999809265137), 1.0199999809265137)
			r31 = floor(r32)
			r32 = (0.0 + r29)
			r29 = fma(r33, (-1.0199999809265137), 1.0199999809265137)
			r15 = (0.0 + r20)
			r20 = A.ScaleAttr[3]
			r35 = (0.0 + r19)
			r19 = (r27 * 0)
			r27 = (r32 * r32)
			r36 = r32
			r32 = r15
			r37 = r35
			r38 = fma(r15, r15, r27)
			r27 = (r31 < 0.0)
			r15 = (r27 and 1.0 or 0.0)
			r27 = fma(r33, (-1), 1)
			r39 = (r31 > 0.0)
			r31 = (r39 and 1.0 or 0.0)
			r39 = A.ScaleAttr[2]
			r40 = (0.0 - r3)
			r41 = fma(r33, r40, r33)
			r33 = (r25 * 0)
			r25 = fma(r35, r35, r38)
			r35 = sqrt(r25)
			r25 = (0.0 - r15)
			r15 = (r25 + r31)
			r31 = A.InitRotateAttr[1]
			r25 = A.InitRotateAttr[2]
			r38 = A.InitRotateAttr[3]
			r40 = fma(r18, r41, r34)
			r34 = fma(r30, r41, r27)
			r30 = fma(r21, r41, r29)
			r29 = (r22 * 0)
			r22 = fma(r19, 2.0, 0)
			r19 = (r23 * 0)
			r23 = fma(r3, 1.3600000143051147, r40)
			r40 = fma(r3, 1, r34)
			r34 = fma(r3, 1.3600000143051147, r30)
			r3 = fma(r29, 2.0, 0)
			r29 = (r15 * 0)
			r15 = (r35 < 0.0010000000474974513)
			r35 = (r22 * r19)
			r30 = (r24 * 0)
			r24 = (r34 * r20)
			r20 = fma(r33, 2.0, 0)
			r33 = (r11 * r23)
			r11 = (r40 * r39)
			r40 = fma(r35, (-2.0), r22)
			r22 = (r3 * r29)
			if r15 then
				r15 = (r10 * D[6][1])
				r35 = (r10 * D[5][1])
				r39 = (r10 * D[4][1])
				r23 = fma(r26, D[6][2], r15)
				r15 = fma(r26, D[5][2], r35)
				r35 = fma(r26, D[4][2], r39)
				r39 = fma(r28, D[6][3], r23)
				r23 = fma(r28, D[5][3], r15)
				r15 = fma(r28, D[4][3], r35)
				r35 = (0.0 + r39)
				r39 = (0.0 + r23)
				r23 = (0.0 + r15)
				r36 = r23
				r32 = r39
				r37 = r35
			end
			r35 = (r36 * r36)
			r39 = (r12 * r32)
			r23 = (r37 * r14)
			r15 = (r29 * r25)
			r29 = (r30 * r38)
			r34 = fma(r22, (-2.0), r3)
			r22 = fma(r32, r32, r35)
			r35 = (r19 * r31)
			r19 = (r20 * r30)
			r30 = (r23 == r39)
			r23 = fma(r15, (-2.0), r25)
			r15 = fma(r29, (-2.0), r38)
			r29 = A.ScaleAttr[4]
			r38 = fma(r37, r37, r22)
			r22 = A.LocalPosAttr[1]
			r25 = A.LocalPosAttr[2]
			r39 = A.LocalPosAttr[3]
			r3 = (r9 + (-0.5))
			r9 = rsq(r38)
			r38 = fma(r35, (-2.0), r31)
			r31 = (r6 + (-0.5))
			r6 = (r2 + (-0.5))
			r2 = fma(r19, (-2.0), r20)
			if r30 then
				r19 = fma(r16, 0.0010000000474974513, r12)
				r4 = r19
			end
			r19 = fma(r3, 0, r23)
			if r30 then
				r23 = fma(r7, 0.0010000000474974513, r5)
				r8 = r23
			end
			if r30 then
				r30 = fma(r17, 0.0010000000474974513, r14)
				r13 = r30
			end
			r30 = fma(r31, 0.78539818525314331, r15)
			r31 = fma(r6, 0.34906584024429321, r38)
			K[16] = (r11 * D[3][3])
			r11 = fma(r34, r1, r19)
			r34 = (r9 * r32)
			r32 = (r9 * r37)
			r37 = (r9 * r36)
			r9 = fma(r2, r1, r30)
			r30 = fma(r40, r1, r31)
			K[8] = (r33 * D[3][2])
			r33 = (0.0 - r4)
			r31 = (r34 * r33)
			r33 = (0.0 - r8)
			r40 = (r32 * r33)
			r33 = (0.0 - r13)
			r1 = (r37 * r33)
			r33 = fma(r10, r29, r22)
			r10 = fma(r26, r29, r25)
			r26 = (0.0 - r13)
			r13 = (0.0 - r31)
			r31 = fma(r32, r26, r13)
			r13 = cos(r30)
			r26 = (0.0 - r4)
			r4 = (0.0 - r40)
			r40 = fma(r37, r26, r4)
			r4 = sin(r30)
			r30 = (0.0 - r8)
			r8 = (0.0 - r1)
			r1 = fma(r34, r30, r8)
			r8 = fma(r28, r29, r39)
			r28 = (r33 * D[6][1])
			r39 = cos(r11)
			r29 = (r31 * r31)
			r30 = sin(r11)
			K[17] = (r24 * D[3][4])
			r24 = sin(r9)
			r11 = (r33 * D[5][1])
			r26 = cos(r9)
			r9 = fma(r10, D[6][2], r28)
			r28 = fma(r40, r40, r29)
			r29 = (r33 * D[4][1])
			r33 = fma(r10, D[5][2], r11)
			r11 = fma(r1, r1, r28)
			r28 = (r13 * r39)
			r25 = rsq(r11)
			r11 = fma(r10, D[4][2], r29)
			r10 = (r39 * r24)
			r29 = (r24 * r30)
			r22 = (r13 * r24)
			r24 = (r26 * r30)
			r2 = (r13 * r26)
			r36 = (r39 * r26)
			r26 = (r13 * r30)
			r30 = fma(r8, D[5][3], r33)
			r33 = (r22 * r37)
			r13 = (0.0 - r10)
			r39 = fma(r4, r24, r13)
			r13 = (0.0 - r24)
			r24 = fma(r4, r10, r13)
			r13 = (r1 * r25)
			r1 = (r2 * r32)
			r10 = fma(r4, r29, r36)
			r19 = (r31 * r25)
			r31 = fma(r4, r36, r29)
			r29 = (r2 * r37)
			r36 = (r2 * r34)
			r2 = (r40 * r25)
			r40 = fma(r39, r13, r1)
			r1 = (r22 * r34)
			r25 = fma(r10, r19, r33)
			r33 = (r22 * r32)
			r22 = (r34 * r13)
			r6 = fma(r39, r19, r29)
			r29 = fma(r39, r2, r36)
			r36 = fma(r10, r2, r1)
			r1 = (0.0 - r34)
			r39 = (r4 * r1)
			r1 = fma(r10, r13, r33)
			r10 = (0.0 - r22)
			r22 = fma(r32, r2, r10)
			r10 = (r32 * r19)
			r33 = (0.0 - r32)
			r32 = (r4 * r33)
			r33 = (0.0 - r37)
			r38 = (r4 * r33)
			r33 = fma(r26, r2, r39)
			r39 = (r37 * r2)
			K[15] = fma(r31, r22, r6)
			r6 = (0.0 - r10)
			r10 = fma(r37, r13, r6)
			r37 = fma(r26, r19, r38)
			r38 = (0.0 - r39)
			r39 = fma(r34, r19, r38)
			K[18] = fma(r24, r22, r25)
			K[19] = fma(r31, r10, r29)
			r29 = fma(r26, r13, r32)
			K[20] = fma(r28, r22, r37)
			K[21] = fma(r31, r39, r40)
			r40 = fma(r8, D[4][3], r11)
			K[7] = fma(r24, r10, r36)
			K[14] = fma(r24, r39, r1)
			K[9] = (r40 + D[4][4])
			K[10] = fma(r28, r10, r33)
			r33 = fma(r8, D[6][3], r9)
			K[11] = fma(r28, r39, r29)
			K[12] = (r30 + D[5][4])
			K[13] = (r33 + D[6][4])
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
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0.10000000149011612, r5)
			r5 = (K[17] * r7)
			r7 = (K[16] * r8)
			r8 = (K[8] * r6)
			r6 = (r7 * K[15])
			r9 = fma(r8, K[18], r6)
			r6 = (r7 * K[19])
			r10 = (r7 * K[21])
			r7 = fma(r5, K[20], r9)
			r9 = fma(r8, K[7], r6)
			r6 = fma(r8, K[14], r10)
			r8 = (K[9] + r7)
			r7 = fma(r5, K[10], r9)
			r9 = fma(r5, K[11], r6)
			r6 = (0.0 + r8)
			r8 = (K[12] + r7)
			r7 = (r6 * W[11][1])
			r5 = (r6 * W[10][1])
			r10 = (r6 * W[9][1])
			r11 = (K[13] + r9)
			r9 = (0.0 + r8)
			r8 = (r6 * W[8][1])
			r6 = (0.0 + r11)
			r11 = fma(r9, W[11][2], r7)
			r7 = fma(r9, W[10][2], r5)
			r5 = fma(r9, W[9][2], r10)
			r10 = fma(r9, W[8][2], r8)
			r8 = fma(r6, W[11][3], r11)
			r11 = fma(r6, W[10][3], r7)
			r7 = fma(r6, W[9][3], r5)
			r5 = fma(r6, W[8][3], r10)
			r6 = (r8 + W[11][4])
			r8 = (r11 + W[10][4])
			r11 = (r7 + W[9][4])
			r7 = (r5 + W[8][4])
			r2 = r7
			r4 = r11
			r1 = r8
			r3 = r6
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

