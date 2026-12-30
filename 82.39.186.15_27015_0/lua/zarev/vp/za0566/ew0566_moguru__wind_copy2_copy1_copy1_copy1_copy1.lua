-- oink.industries
-- lua source: lua/zarev/vp/za0566/ew0566_moguru__wind_copy2_copy1_copy1_copy1_copy1.lua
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
			r2 = fma(D[9][3], D[9][3], r5)
			r5 = A.RandomAttr[1]
			r6 = fma(D[10][3], D[10][3], r4)
			r4 = sqrt(r2)
			r7 = sqrt(r6)
			r8 = (r4 > 0.0)
			r4 = A.ScaleAttr[1]
			r9 = (r7 > 0.0)
			r7 = mn(0.0, r5)
			if r8 then
				r10 = rsq(r2)
				r2 = r10
			else
				r2 = 0
			end
			r10 = r2
			if r9 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r8) then
				r10 = 0
			end
			r6 = r10
			r11 = (r7 + (-0.0))
			r7 = clamp(r11, 0.0, 1.0)
			if (not r9) then
				r2 = 0
			end
			r11 = (r7 + r4)
			r7 = r2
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
				r15 = (r2 * D[10][3])
				r16 = r15
			else
				r16 = 0
			end
			if r9 then
				r15 = (r2 * D[9][3])
				r17 = r15
			else
				r17 = 0
			end
			if r8 then
				r8 = (r10 * D[8][2])
				r6 = r8
			end
			r8 = r6
			if r9 then
				r9 = (r2 * D[8][3])
				r7 = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r2 = (r5 * 2.0)
			r10 = (r1 + D[2][4])
			r15 = floor(r2)
			r2 = A.RandomAttr[3]
			r18 = (r5 + r9)
			r19 = A.LocalVecAttr[1]
			r20 = A.LocalVecAttr[2]
			r21 = A.LocalVecAttr[3]
			r22 = (r9 * 2.0)
			r23 = floor(r22)
			r22 = (r1 < 0.0010000000474974513)
			r24 = fma(r18, 0.5, (-0.5))
			r18 = (r15 < 0.0)
			r25 = (r18 and 1.0 or 0.0)
			r18 = (r9 + r2)
			r26 = (r5 + r2)
			r27 = fma(r18, 0.5, (-0.5))
			r18 = fma(r26, 0.5, (-0.5))
			r26 = (r15 > 0.0)
			r15 = (r26 and 1.0 or 0.0)
			r26 = (0.0 - r25)
			r25 = (r26 + r15)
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
			r10 = fma(r15, r19, r26)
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
			r34 = (r3 >= 1)
			r3 = (r34 and 1.0 or 0.0)
			r34 = fma(r29, r20, r30)
			r30 = fma(r29, r21, r31)
			r31 = fma(r29, r19, r15)
			r15 = r31
			r31 = r34
			r34 = r30
			if r22 then
				r22 = (r19 * r19)
				r30 = fma(r20, r20, r22)
				r22 = fma(r21, r21, r30)
				r30 = rsq(r22)
				r22 = (r30 * r19)
				r19 = (r30 * r20)
				r20 = (r30 * r21)
				r21 = fma(r22, (-0.0010000000474974513), r10)
				r22 = fma(r19, (-0.0010000000474974513), r26)
				r19 = fma(r20, (-0.0010000000474974513), r28)
				r15 = r21
				r31 = r22
				r34 = r19
			end
			r19 = (0.0 - r15)
			r15 = (r10 + r19)
			r19 = (r23 < 0.0)
			r22 = (r19 and 1.0 or 0.0)
			r19 = (0.0 - r31)
			r31 = (r26 + r19)
			r19 = (r23 > 0.0)
			r23 = (r19 and 1.0 or 0.0)
			r19 = (0.0 - r34)
			r34 = (r28 + r19)
			r19 = fma(r32, 0.34000003337860107, 1.0199999809265137)
			r21 = (r15 * D[4][1])
			r20 = (r15 * D[6][1])
			r30 = (r15 * D[5][1])
			r15 = (0.0 - r22)
			r22 = (r15 + r23)
			r23 = fma(r32, 0, 1)
			r15 = fma(r31, D[4][2], r21)
			r21 = fma(r31, D[6][2], r20)
			r20 = fma(r31, D[5][2], r30)
			r30 = fma(r32, 0.34000003337860107, 1.0199999809265137)
			r32 = (r2 * 2.0)
			r31 = floor(r32)
			r32 = fma(r34, D[4][3], r15)
			r15 = fma(r34, D[5][3], r20)
			r20 = fma(r34, D[6][3], r21)
			r21 = (0.0 + r32)
			r32 = A.ScaleAttr[2]
			r34 = (0.0 + r15)
			r15 = (0.0 + r20)
			r20 = fma(r33, (-1.0199999809265137), 1.0199999809265137)
			r29 = (r24 * 0)
			r24 = (r21 * r21)
			r35 = (r31 < 0.0)
			r36 = (r35 and 1.0 or 0.0)
			r35 = r21
			r21 = r34
			r37 = r15
			r38 = (r31 > 0.0)
			r31 = (r38 and 1.0 or 0.0)
			r38 = fma(r34, r34, r24)
			r24 = fma(r33, (-1.0199999809265137), 1.0199999809265137)
			r34 = fma(r33, (-1), 1)
			r39 = (r27 * 0)
			r27 = A.ScaleAttr[3]
			r40 = (0.0 - r3)
			r41 = fma(r33, r40, r33)
			r33 = (0.0 - r36)
			r36 = (r33 + r31)
			r31 = fma(r15, r15, r38)
			r15 = A.InitRotateAttr[1]
			r38 = A.InitRotateAttr[2]
			r33 = A.InitRotateAttr[3]
			r40 = sqrt(r31)
			r31 = (r18 * 0)
			r18 = fma(r19, r41, r24)
			r19 = fma(r23, r41, r34)
			r23 = fma(r29, 2.0, 0)
			r29 = fma(r30, r41, r20)
			r30 = (r22 * 0)
			r22 = fma(r3, 1.3600000143051147, r18)
			r18 = fma(r39, 2.0, 0)
			r39 = fma(r3, 1, r19)
			r19 = (r36 * 0)
			r36 = fma(r3, 1.3600000143051147, r29)
			r29 = (r40 < 0.0010000000474974513)
			r40 = (r23 * r30)
			r3 = fma(r31, 2.0, 0)
			r31 = (r39 * r32)
			r32 = (r25 * 0)
			r25 = (r11 * r22)
			r22 = (r36 * r27)
			r36 = fma(r40, (-2.0), r23)
			r40 = (r18 * r19)
			if r29 then
				r29 = (r10 * D[6][1])
				r23 = (r10 * D[5][1])
				r27 = (r10 * D[4][1])
				r11 = fma(r26, D[6][2], r29)
				r29 = fma(r26, D[5][2], r23)
				r23 = fma(r26, D[4][2], r27)
				r27 = fma(r28, D[6][3], r11)
				r11 = fma(r28, D[5][3], r29)
				r29 = fma(r28, D[4][3], r23)
				r23 = (0.0 + r27)
				r27 = (0.0 + r11)
				r11 = (0.0 + r29)
				r35 = r11
				r21 = r27
				r37 = r23
			end
			r23 = (r35 * r35)
			r27 = (r12 * r21)
			r11 = (r37 * r14)
			r29 = (r32 * r33)
			r39 = fma(r40, (-2.0), r18)
			r40 = (r19 * r38)
			r19 = fma(r21, r21, r23)
			r23 = (r30 * r15)
			r30 = (r3 * r32)
			r32 = (r11 == r27)
			r11 = fma(r29, (-2.0), r33)
			r29 = A.ScaleAttr[4]
			r33 = fma(r40, (-2.0), r38)
			r40 = A.LocalPosAttr[1]
			r38 = A.LocalPosAttr[2]
			r27 = A.LocalPosAttr[3]
			r18 = fma(r37, r37, r19)
			r19 = (r2 + (-0.5))
			r2 = rsq(r18)
			r18 = (r9 + (-0.5))
			r9 = fma(r23, (-2.0), r15)
			r15 = (r5 + (-0.5))
			r5 = fma(r30, (-2.0), r3)
			if r32 then
				r30 = fma(r16, 0.0010000000474974513, r12)
				r4 = r30
			end
			if r32 then
				r30 = fma(r7, 0.0010000000474974513, r6)
				r8 = r30
			end
			if r32 then
				r32 = fma(r17, 0.0010000000474974513, r14)
				r13 = r32
			end
			r32 = fma(r19, 0.78539818525314331, r11)
			r11 = fma(r18, 0, r33)
			r18 = fma(r15, 0.34906584024429321, r9)
			K[16] = (r25 * D[3][2])
			K[7] = (r22 * D[3][4])
			r22 = (r2 * r21)
			r21 = (r2 * r35)
			r35 = (r2 * r37)
			r37 = fma(r5, r1, r32)
			r32 = fma(r39, r1, r11)
			r39 = fma(r36, r1, r18)
			r36 = (0.0 - r4)
			r18 = (r22 * r36)
			r36 = (0.0 - r13)
			r1 = (r21 * r36)
			r36 = (0.0 - r8)
			r11 = (r35 * r36)
			r36 = fma(r26, r29, r38)
			r26 = fma(r10, r29, r40)
			r40 = (0.0 - r13)
			r13 = (0.0 - r18)
			r18 = fma(r35, r40, r13)
			r13 = sin(r37)
			r40 = (0.0 - r4)
			r4 = (0.0 - r11)
			r11 = fma(r21, r40, r4)
			r4 = cos(r37)
			r37 = (0.0 - r8)
			r8 = (0.0 - r1)
			r1 = fma(r22, r37, r8)
			r8 = fma(r28, r29, r27)
			r27 = (r26 * D[6][1])
			r28 = cos(r32)
			r29 = (r18 * r18)
			r37 = sin(r32)
			r32 = (r26 * D[5][1])
			r40 = cos(r39)
			r10 = sin(r39)
			r39 = fma(r36, D[6][2], r27)
			r27 = fma(r11, r11, r29)
			r29 = (r26 * D[4][1])
			r26 = fma(r36, D[5][2], r32)
			r32 = fma(r8, D[6][3], r39)
			r39 = fma(r1, r1, r27)
			r27 = (r13 * r37)
			r38 = rsq(r39)
			r39 = (r28 * r4)
			r5 = (r28 * r13)
			r2 = (r40 * r13)
			r13 = (r4 * r37)
			r25 = (r40 * r4)
			r4 = (r40 * r28)
			r28 = fma(r10, r27, r39)
			r15 = fma(r10, r39, r27)
			r39 = (r40 * r37)
			r40 = (0.0 - r13)
			r37 = fma(r10, r5, r40)
			r40 = (0.0 - r5)
			r5 = fma(r10, r13, r40)
			r40 = (r25 * r21)
			r13 = (r18 * r38)
			r18 = (r1 * r38)
			r1 = (r11 * r38)
			r11 = (r25 * r35)
			r38 = (r25 * r22)
			r25 = (r2 * r21)
			r27 = (r2 * r22)
			r9 = (r2 * r35)
			r2 = fma(r5, r13, r40)
			r40 = (r22 * r18)
			r33 = fma(r36, D[4][2], r29)
			r36 = fma(r5, r18, r11)
			r11 = fma(r5, r1, r38)
			r38 = fma(r28, r13, r25)
			r25 = fma(r28, r1, r27)
			r27 = fma(r28, r18, r9)
			r9 = (0.0 - r22)
			r28 = (r10 * r9)
			K[10] = (r31 * D[3][3])
			r31 = (r35 * r13)
			r9 = (0.0 - r40)
			r40 = fma(r35, r1, r9)
			r9 = (0.0 - r35)
			r35 = (r10 * r9)
			r9 = (0.0 - r21)
			r5 = (r10 * r9)
			r10 = fma(r39, r1, r28)
			r28 = (r21 * r1)
			r1 = (0.0 - r31)
			r31 = fma(r21, r18, r1)
			K[15] = fma(r15, r40, r2)
			r2 = fma(r39, r13, r5)
			r5 = (0.0 - r28)
			r28 = fma(r22, r13, r5)
			K[19] = fma(r15, r31, r11)
			K[18] = fma(r37, r40, r38)
			K[20] = fma(r4, r40, r2)
			K[21] = fma(r37, r31, r25)
			K[17] = fma(r15, r28, r36)
			r15 = fma(r8, D[4][3], r33)
			r33 = fma(r39, r18, r35)
			K[8] = fma(r37, r28, r27)
			K[9] = fma(r4, r31, r10)
			r31 = fma(r8, D[5][3], r26)
			K[11] = (r15 + D[4][4])
			K[12] = fma(r4, r28, r33)
			K[13] = (r31 + D[5][4])
			K[14] = (r32 + D[6][4])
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
			r8 = fma(0.5, 0.10000000149011612, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[7] * r7)
			r7 = (K[10] * r5)
			r5 = (K[16] * r8)
			r8 = (r7 * K[15])
			r9 = (r7 * K[19])
			r10 = fma(r5, K[18], r8)
			r8 = (r7 * K[17])
			r7 = fma(r5, K[21], r9)
			r9 = fma(r6, K[20], r10)
			r10 = fma(r5, K[8], r8)
			r5 = fma(r6, K[9], r7)
			r7 = (K[11] + r9)
			r9 = fma(r6, K[12], r10)
			r10 = (K[13] + r5)
			r5 = (0.0 + r7)
			r7 = (K[14] + r9)
			r9 = (0.0 + r10)
			r10 = (r5 * W[11][1])
			r6 = (r5 * W[10][1])
			r8 = (r5 * W[9][1])
			r11 = (r5 * W[8][1])
			r5 = (0.0 + r7)
			r7 = fma(r9, W[11][2], r10)
			r10 = fma(r9, W[10][2], r6)
			r6 = fma(r9, W[9][2], r8)
			r8 = fma(r9, W[8][2], r11)
			r9 = fma(r5, W[11][3], r7)
			r7 = fma(r5, W[10][3], r10)
			r10 = fma(r5, W[9][3], r6)
			r6 = fma(r5, W[8][3], r8)
			r5 = (r9 + W[11][4])
			r9 = (r7 + W[10][4])
			r7 = (r10 + W[9][4])
			r10 = (r6 + W[8][4])
			r2 = r10
			r4 = r7
			r1 = r9
			r3 = r5
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

