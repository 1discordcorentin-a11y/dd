-- oink.industries
-- lua source: lua/zarev/vp/za0094/ew0094_charge__ring.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42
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
			r2 = A.RandomAttr[3]
			r10 = (r5 * 2.0)
			r15 = floor(r10)
			r10 = (r1 + D[2][4])
			r18 = (r5 + r9)
			r19 = A.LocalVecAttr[1]
			r20 = A.LocalVecAttr[2]
			r21 = A.LocalVecAttr[3]
			r22 = (r9 * 2.0)
			r23 = floor(r22)
			r22 = (r9 + r2)
			r24 = (r5 + r2)
			r25 = fma(r18, 0.5, (-0.5))
			r18 = (r2 * 2.0)
			r26 = fma(r22, 0.5, (-0.5))
			r22 = floor(r18)
			r18 = fma(r24, 0.5, (-0.5))
			r24 = (r15 > 0.0)
			r27 = (r24 and 1.0 or 0.0)
			r24 = (r15 < 0.0)
			r15 = (r24 and 1.0 or 0.0)
			r24 = (r1 < 0.0010000000474974513)
			r28 = (0.0 - r15)
			r15 = (r27 + r28)
			r27 = (r10 * (-0.029146317580716615))
			r28 = exp2(r27)
			r27 = fma(r28, (-49.498363421199251), 49.498363421199251)
			r28 = (0.0 - r27)
			r27 = (r10 + r28)
			r28 = (r27 * 50.000047683761295)
			r27 = (r28 * 0.0024999999441206455)
			r28 = (r27 * 0)
			r29 = (r27 * 0)
			r30 = (r27 * (-1))
			r27 = (r10 * (-0.029146317580716615))
			r10 = exp2(r27)
			r27 = fma(r10, (-50.000047683761295), 50.000047683761295)
			r10 = fma(r27, r20, r29)
			r29 = fma(r27, r21, r30)
			r30 = fma(r27, r19, r28)
			r27 = (r23 > 0.0)
			r28 = (r27 and 1.0 or 0.0)
			r27 = (r1 * (-0.029146317580716615))
			r31 = exp2(r27)
			r27 = fma((-49.498363421199251), r31, 49.498363421199251)
			r31 = (0.0 - r27)
			r27 = (r1 + r31)
			r31 = (r27 * 50.000047683761295)
			r27 = (r31 * 0.0024999999441206455)
			r31 = (r27 * 0)
			r32 = (r27 * 0)
			r33 = (r27 * (-1))
			r27 = (r1 * (-0.029146317580716615))
			r34 = exp2(r27)
			r27 = fma(r34, (-50.000047683761295), 50.000047683761295)
			r34 = (r23 < 0.0)
			r23 = (r34 and 1.0 or 0.0)
			r34 = fma(r27, r19, r31)
			r31 = fma(r27, r20, r32)
			r32 = (r3 + 0)
			r35 = (r22 > 0.0)
			r36 = (r35 and 1.0 or 0.0)
			r35 = fma(r27, r21, r33)
			r33 = r34
			r34 = r31
			r31 = r35
			if r24 then
				r24 = (r19 * r19)
				r35 = fma(r20, r20, r24)
				r24 = fma(r21, r21, r35)
				r35 = rsq(r24)
				r24 = (r35 * r19)
				r19 = (r35 * r20)
				r20 = (r35 * r21)
				r21 = fma(r24, (-0.0010000000474974513), r30)
				r24 = fma(r19, (-0.0010000000474974513), r10)
				r19 = fma(r20, (-0.0010000000474974513), r29)
				r33 = r21
				r34 = r24
				r31 = r19
			end
			r19 = (0.0 - r33)
			r33 = (r30 + r19)
			r19 = (0.0 - r34)
			r34 = (r10 + r19)
			r19 = fma(r32, (-1.7300000190734863), 3.2699999809265137)
			r24 = fma(r32, (-1.7300000190734863), 3.2699999809265137)
			r21 = fma(r32, (-1.7300000190734863), 3.2699999809265137)
			r32 = (r22 < 0.0)
			r22 = (r32 and 1.0 or 0.0)
			r32 = (r33 * D[4][1])
			r20 = (r33 * D[6][1])
			r35 = (r33 * D[5][1])
			r33 = (0.0 - r31)
			r31 = (r29 + r33)
			r33 = (0.0 - r23)
			r23 = (r28 + r33)
			r28 = fma(r34, D[4][2], r32)
			r32 = fma(r34, D[6][2], r20)
			r20 = fma(r34, D[5][2], r35)
			r35 = (r3 >= 0)
			r34 = (r35 and 1.0 or 0.0)
			r35 = (r26 * 0)
			r26 = (r3 >= 1)
			r3 = (r26 and 1.0 or 0.0)
			r26 = fma(r31, D[4][3], r28)
			r28 = fma(r31, D[6][3], r32)
			r32 = A.ScaleAttr[2]
			r33 = fma(r31, D[5][3], r20)
			r20 = (0.0 - r22)
			r22 = (r36 + r20)
			r20 = (0.0 + r26)
			r26 = A.ScaleAttr[3]
			r36 = (0.0 + r28)
			r28 = fma(r34, (-3.2699999809265137), 3.2699999809265137)
			r31 = (0.0 + r33)
			r33 = (r20 * r20)
			r27 = fma(r34, (-3.2699999809265137), 3.2699999809265137)
			r37 = (0.0 - r3)
			r38 = fma(r34, r37, r34)
			r37 = fma(r31, r31, r33)
			r33 = r20
			r20 = r31
			r31 = r36
			r39 = fma(r34, (-3.2699999809265137), 3.2699999809265137)
			r34 = A.InitRotateAttr[1]
			r40 = A.InitRotateAttr[2]
			r41 = A.InitRotateAttr[3]
			r42 = (r25 * 0)
			r25 = (r18 * 0)
			r18 = fma(r36, r36, r37)
			r37 = fma(r19, r38, r27)
			r19 = sqrt(r18)
			r18 = fma(r24, r38, r28)
			r28 = fma(r21, r38, r39)
			r38 = fma(r42, 2.0, 0)
			r42 = (r23 * 0)
			r23 = (r22 * 0)
			r22 = fma(r35, 2.0, 0)
			r35 = fma(r3, 1.5399999618530273, r37)
			r37 = fma(r3, 1.5399999618530273, r18)
			r18 = fma(r3, 1.5399999618530273, r28)
			r3 = (r38 * r42)
			r28 = (r22 * r23)
			r21 = fma(r25, 2.0, 0)
			r25 = (r19 < 0.0010000000474974513)
			r19 = (r37 * r32)
			r32 = (r15 * 0)
			r15 = (r11 * r35)
			r11 = (r18 * r26)
			r26 = fma(r3, (-2.0), r38)
			r3 = (r42 * r34)
			r42 = (r23 * r40)
			if r25 then
				r25 = (r30 * D[5][1])
				r23 = (r30 * D[6][1])
				r38 = (r30 * D[4][1])
				r18 = fma(r10, D[5][2], r25)
				r25 = fma(r10, D[6][2], r23)
				r23 = fma(r10, D[4][2], r38)
				r38 = fma(r29, D[5][3], r18)
				r18 = fma(r29, D[6][3], r25)
				r25 = fma(r29, D[4][3], r23)
				r23 = (0.0 + r38)
				r38 = (0.0 + r18)
				r18 = (0.0 + r25)
				r33 = r18
				r20 = r23
				r31 = r38
			end
			r38 = (r33 * r33)
			r23 = (r20 * r12)
			r18 = (r31 * r14)
			r25 = (r32 * r41)
			r35 = fma(r3, (-2.0), r34)
			r3 = fma(r42, (-2.0), r40)
			r42 = fma(r20, r20, r38)
			r38 = fma(r28, (-2.0), r22)
			r28 = (r21 * r32)
			r32 = (r18 == r23)
			r18 = fma(r25, (-2.0), r41)
			r41 = A.ScaleAttr[4]
			r25 = (r9 + (-0.5))
			r9 = A.LocalPosAttr[1]
			r23 = A.LocalPosAttr[2]
			r22 = A.LocalPosAttr[3]
			r40 = fma(r31, r31, r42)
			r42 = (r5 + (-0.5))
			r5 = rsq(r40)
			r40 = (r2 + (-0.5))
			r2 = fma(r28, (-2.0), r21)
			r28 = fma(r25, 0, r3)
			K[8] = (r11 * D[3][4])
			if r32 then
				r11 = fma(r16, 0.0010000000474974513, r12)
				r4 = r11
			end
			if r32 then
				r11 = fma(r17, 0.0010000000474974513, r14)
				r13 = r11
			end
			K[20] = (r15 * D[3][2])
			if r32 then
				r32 = fma(r7, 0.0010000000474974513, r6)
				r8 = r32
			end
			r32 = fma(r42, 0, r35)
			r35 = fma(r40, 0, r18)
			r40 = fma(r38, r1, r28)
			K[17] = (r19 * D[3][3])
			r19 = (r5 * r20)
			r20 = (r5 * r31)
			r31 = (r5 * r33)
			r5 = fma(r26, r1, r32)
			r26 = fma(r2, r1, r35)
			r1 = (0.0 - r4)
			r35 = (r19 * r1)
			r1 = (0.0 - r8)
			r2 = (r20 * r1)
			r1 = fma(r30, r41, r9)
			r9 = fma(r10, r41, r23)
			r23 = (0.0 - r13)
			r10 = (0.0 - r35)
			r35 = fma(r20, r23, r10)
			r10 = cos(r26)
			r23 = (0.0 - r13)
			r13 = (r31 * r23)
			r23 = sin(r26)
			r26 = (0.0 - r4)
			r4 = (0.0 - r2)
			r2 = fma(r31, r26, r4)
			r4 = (r1 * D[4][1])
			r26 = (r1 * D[5][1])
			r30 = cos(r5)
			r32 = (r35 * r35)
			r33 = (0.0 - r8)
			r8 = (0.0 - r13)
			r13 = fma(r19, r33, r8)
			r8 = sin(r5)
			r5 = fma(r29, r41, r22)
			r29 = sin(r40)
			r22 = fma(r2, r2, r32)
			r32 = cos(r40)
			r40 = (r1 * D[6][1])
			r1 = fma(r9, D[4][2], r4)
			r4 = fma(r9, D[5][2], r26)
			r26 = fma(r13, r13, r22)
			r22 = (r30 * r10)
			r41 = rsq(r26)
			r26 = fma(r5, D[4][3], r1)
			r1 = fma(r9, D[6][2], r40)
			r9 = fma(r5, D[5][3], r4)
			r4 = (r30 * r29)
			r40 = (r32 * r30)
			r30 = (r8 * r32)
			r33 = (r8 * r29)
			r38 = (r32 * r10)
			r32 = (r29 * r10)
			r29 = (r22 * r31)
			r28 = (r22 * r20)
			r18 = (0.0 - r30)
			r42 = fma(r23, r4, r18)
			r18 = (r13 * r41)
			r13 = fma(r23, r40, r33)
			r6 = (0.0 - r4)
			r4 = fma(r23, r30, r6)
			r6 = (r35 * r41)
			r35 = fma(r23, r33, r40)
			r33 = (r2 * r41)
			r2 = (r19 * r18)
			r41 = (r22 * r19)
			r22 = (r13 * r19)
			r40 = (r42 * r19)
			r30 = (r8 * r10)
			r10 = (0.0 - r6)
			r8 = fma(r23, r10, r29)
			r29 = (0.0 - r18)
			r10 = fma(r23, r29, r28)
			r28 = (r13 * r31)
			r29 = (r20 * r6)
			r7 = (0.0 - r2)
			r2 = fma(r20, r33, r7)
			r7 = (0.0 - r33)
			r15 = fma(r23, r7, r41)
			r41 = fma(r38, r33, r22)
			r22 = fma(r32, r33, r40)
			r40 = (r31 * r33)
			r33 = (r42 * r31)
			r23 = (0.0 - r29)
			r29 = fma(r31, r18, r23)
			r23 = fma(r38, r6, r28)
			K[16] = fma(r30, r2, r8)
			r8 = (r13 * r20)
			r13 = (0.0 - r40)
			r40 = fma(r19, r6, r13)
			r19 = fma(r32, r6, r33)
			K[18] = fma(r30, r29, r15)
			K[19] = fma(r4, r2, r23)
			r23 = (r42 * r20)
			r42 = fma(r38, r18, r8)
			K[21] = fma(r30, r40, r10)
			K[15] = fma(r35, r2, r19)
			K[7] = fma(r4, r29, r41)
			r41 = fma(r32, r18, r23)
			K[12] = fma(r4, r40, r42)
			K[9] = fma(r35, r29, r22)
			K[10] = (r26 + D[4][4])
			K[11] = fma(r35, r40, r41)
			r35 = fma(r5, D[6][3], r1)
			K[13] = (r9 + D[5][4])
			K[14] = (r35 + D[6][4])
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
			r8 = fma(0.5, (-1), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[20] * r6)
			r6 = (K[17] * r8)
			r8 = (K[8] * r7)
			r7 = (r6 * K[16])
			r9 = (r6 * K[18])
			r10 = fma(r5, K[19], r7)
			r7 = (r6 * K[21])
			r6 = fma(r5, K[7], r9)
			r9 = fma(r8, K[15], r10)
			r10 = fma(r5, K[12], r7)
			r7 = fma(r8, K[9], r6)
			r6 = (K[10] + r9)
			r9 = fma(r8, K[11], r10)
			r8 = (K[13] + r7)
			r7 = (0.0 + r6)
			r6 = (K[14] + r9)
			r9 = (0.0 + r8)
			r8 = (r7 * W[0][1])
			r10 = (r7 * W[1][1])
			r5 = (r7 * W[2][1])
			r11 = (0.0 + r6)
			r6 = (r7 * W[9][1])
			r12 = fma(r9, W[0][2], r8)
			r8 = fma(r9, W[1][2], r10)
			r10 = fma(r9, W[2][2], r5)
			r5 = (r7 * W[8][1])
			r13 = fma(r9, W[9][2], r6)
			r6 = fma(r11, W[0][3], r12)
			r12 = (r7 * W[3][1])
			r14 = fma(r11, W[1][3], r8)
			r8 = fma(r11, W[2][3], r10)
			r10 = fma(r9, W[8][2], r5)
			r5 = fma(r11, W[9][3], r13)
			r13 = (r6 + W[0][4])
			r6 = fma(r9, W[3][2], r12)
			r12 = (r14 + W[1][4])
			r14 = (r8 + W[2][4])
			r8 = fma(r11, W[8][3], r10)
			r10 = (r5 + W[9][4])
			r5 = (r13 * W[7][1])
			r3 = r10
			r10 = fma(r11, W[3][3], r6)
			r6 = (r14 + 0.20000000298023224)
			r14 = (r13 * W[6][1])
			r13 = (r8 + W[8][4])
			r8 = fma(r12, W[7][2], r5)
			r2 = r13
			r13 = (r10 + W[3][4])
			r10 = fma(r12, W[6][2], r14)
			r12 = (r7 * W[11][1])
			r7 = fma(r6, W[7][3], r8)
			r8 = fma(r6, W[6][3], r10)
			r6 = fma(r9, W[11][2], r12)
			r9 = fma(r13, W[7][4], r7)
			r7 = (1.0 / r9)
			r9 = fma(r13, W[6][4], r8)
			r8 = fma(r11, W[11][3], r6)
			r11 = (r8 + W[11][4])
			r4 = r11
			r8 = (r9 * r7)
			r7 = (r8 * r11)
			r1 = r7
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

