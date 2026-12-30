-- oink.industries
-- lua source: lua/zarev/vp/za0225/ew0225_bullet__0f.lua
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r9 > 0.0)
			r9 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r10) then
				r12 = 0
			end
			K[27] = r12
			if r11 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r9 + (-0.0))
			r9 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[24] = r7
			if (not r2) then
				r5 = 0
			end
			K[10] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[29] = r6
			else
				K[29] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[8] = r6
			else
				K[8] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[23] = r6
			else
				K[23] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[7] = r6
			else
				K[7] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[20] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[12] = r9
			else
				K[12] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[24] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[10] = r11
			end
			if (not r2) then
				K[20] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[3]
			r11 = A.RandomAttr[2]
			r5 = (r4 * 2.0)
			r7 = floor(r5)
			r5 = (r2 * 2.0)
			r10 = floor(r5)
			r5 = (r11 * 2.0)
			r12 = (r7 < 0.0)
			r9 = (r12 and 1.0 or 0.0)
			r12 = (r7 > 0.0)
			r7 = (r12 and 1.0 or 0.0)
			r12 = floor(r5)
			r5 = (r3 + (-0.20999999344348907))
			r6 = (0.0 - r9)
			r9 = (r6 + r7)
			r7 = (r10 < 0.0)
			r6 = (r7 and 1.0 or 0.0)
			r7 = (r3 + (-0.31000000238418579))
			r13 = (r10 > 0.0)
			r10 = (r13 and 1.0 or 0.0)
			r13 = fma(0, r5, 0.76999998092651367)
			r14 = fma(0, r5, 2.5)
			r15 = fma(0, r5, 0.76999998092651367)
			r5 = (0.0 - r6)
			r6 = (r5 + r10)
			r10 = (r3 + (-0.30000001192092896))
			r5 = fma(r7, 1.8275859730138964, 1.25)
			r16 = fma(r7, 0, 2.5)
			r17 = fma(r7, 1.8275859730138964, 1.25)
			r7 = (r3 + (-0.60000002384185791))
			r18 = fma(48.000047683761295, r10, 0.76999998092651367)
			r19 = fma(0, r10, 2.5)
			r20 = fma(48.000047683761295, r10, 0.76999998092651367)
			r10 = fma(0, r7, 1.7799999713897705)
			r21 = fma(0, r7, 2.5)
			r22 = fma(0, r7, 1.7799999713897705)
			r7 = (r3 >= 0)
			r23 = (r7 and 1.0 or 0.0)
			r7 = (r3 + 0)
			r24 = (r1 * (-0.029146317580716615))
			r25 = (r3 >= 0.20999999344348907)
			r26 = (r25 and 1.0 or 0.0)
			r25 = (r4 + r11)
			r27 = (r12 < 0.0)
			r28 = (r27 and 1.0 or 0.0)
			r27 = fma(r23, (-0.76999998092651367), 0.76999998092651367)
			r29 = (r12 > 0.0)
			r12 = (r29 and 1.0 or 0.0)
			r29 = fma(r23, (-2.5), 2.5)
			r30 = fma(r23, (-0.76999998092651367), 0.76999998092651367)
			r31 = fma(r7, 0, 0.76999998092651367)
			r32 = (0.0 - r26)
			r33 = fma(r23, r32, r23)
			r23 = (r11 + r2)
			r32 = (0.0 - r28)
			r28 = (r32 + r12)
			r32 = (r4 + r2)
			r12 = fma(r31, r33, r27)
			r31 = A.InitRotateAttr[1]
			r27 = A.InitRotateAttr[2]
			r34 = A.InitRotateAttr[3]
			r35 = fma(r25, 0.5, (-0.5))
			r25 = exp2(r24)
			r24 = fma(r7, 0, 2.5)
			r36 = (r3 >= 0.30000001192092896)
			r37 = (r36 and 1.0 or 0.0)
			r36 = fma(r23, 0.5, (-0.5))
			r23 = fma(r32, 0.5, (-0.5))
			r32 = fma(r7, 0, 0.76999998092651367)
			r7 = (r3 >= 0.31000000238418579)
			r38 = (r7 and 1.0 or 0.0)
			r7 = (r35 * 0)
			r35 = (0.0 - r37)
			r39 = fma(r26, r35, r26)
			r35 = fma(r24, r33, r29)
			r24 = (r36 * 0)
			r36 = (r23 * 0)
			r23 = fma(r32, r33, r30)
			r32 = fma(r25, (-50.000047683761295), 50.000047683761295)
			r25 = fma(r7, 2.0, 0)
			r7 = (r28 * 0)
			r28 = (0.0 - r38)
			r33 = fma(r37, r28, r37)
			r37 = fma(r13, r39, r12)
			r12 = fma(r14, r39, r35)
			r14 = (r3 >= 0.60000002384185791)
			r35 = (r14 and 1.0 or 0.0)
			r14 = fma(r24, 2.0, 0)
			r24 = fma(r36, 2.0, 0.034906584769487381)
			r36 = (r9 * 0)
			r9 = fma(r15, r39, r23)
			r15 = (r6 * 0)
			r6 = (r25 * r7)
			r39 = fma(r18, r33, r37)
			r18 = fma(r19, r33, r12)
			r19 = (r7 * r31)
			r7 = (0.0 - r35)
			r12 = fma(r38, r7, r38)
			r38 = (r36 * r34)
			r7 = fma(r20, r33, r9)
			r9 = (r24 * r36)
			r36 = fma(r6, (-2.0), r25)
			r6 = (r14 * r15)
			r25 = fma(r19, (-2.0), r31)
			r19 = fma(r5, r12, r39)
			r5 = (r15 * r27)
			r15 = fma(r38, (-2.0), r34)
			r38 = (r3 >= 1)
			r3 = (r38 and 1.0 or 0.0)
			r38 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r4 = fma(r9, (-2.0), r24)
			r9 = A.ScaleAttr[2]
			r24 = fma(r5, (-2.0), r27)
			r27 = fma(r6, (-2.0), r14)
			r14 = (0.0 - r3)
			r6 = fma(r35, r14, r35)
			r35 = fma(r38, 6.2831854820251465, r15)
			r15 = fma(r17, r12, r7)
			r7 = fma(r2, 0, r25)
			r2 = (r11 + (-0.5))
			r11 = fma(r16, r12, r18)
			r12 = A.ScaleAttr[3]
			r16 = fma(r10, r6, r19)
			r19 = fma(r22, r6, r15)
			r15 = fma(r4, r32, r35)
			r35 = A.ScaleAttr[4]
			r4 = fma(r2, 0, r24)
			r2 = fma(r36, r32, r7)
			r7 = fma(r21, r6, r11)
			r11 = (r1 + D[2][4])
			r1 = fma(r3, 1.7799999713897705, r16)
			r16 = fma(r27, r32, r4)
			r32 = cos(r15)
			r27 = sin(r15)
			r15 = fma(r3, 2.5, r7)
			r7 = A.LocalPosAttr[1]
			r4 = A.LocalPosAttr[2]
			r21 = A.LocalPosAttr[3]
			r6 = fma(r3, 1.7799999713897705, r19)
			r19 = cos(r2)
			r3 = sin(r2)
			r2 = A.LocalVecAttr[1]
			r36 = A.LocalVecAttr[2]
			r24 = A.LocalVecAttr[3]
			r22 = (r15 * r9)
			r15 = sin(r16)
			r9 = cos(r16)
			r16 = (r8 * r1)
			r1 = (r6 * r12)
			K[13] = (r22 * D[3][3])
			r22 = (r19 * r27)
			r12 = (r3 * r32)
			K[18] = (r16 * D[3][2])
			r16 = (r27 * r3)
			r6 = (r19 * r32)
			r8 = (0.0 - r22)
			K[21] = fma(r15, r12, r8)
			r8 = (r11 * (-1/0))
			r10 = exp2(r8)
			r8 = fma((-0), r10, 0)
			r10 = (0.0 - r8)
			r8 = (r11 + r10)
			r10 = (r8 * 1)
			r8 = (r10 * 0)
			r10 = (r8 * 0)
			r18 = (r8 * (-1))
			r25 = (r8 * 0)
			r8 = (r11 * (-1/0))
			r11 = exp2(r8)
			r8 = fma(r11, (-1), 1)
			K[22] = fma(r15, r16, r6)
			K[25] = (r1 * D[3][4])
			K[28] = (r9 * r32)
			r32 = fma(r8, r2, r10)
			K[26] = (r9 * r27)
			K[30] = fma(r15, r6, r16)
			K[11] = (r9 * r3)
			r3 = (0.0 - r12)
			K[9] = fma(r15, r22, r3)
			r22 = fma(r8, r36, r18)
			r18 = fma(r32, r35, r7)
			r32 = fma(r8, r24, r25)
			r8 = fma(r22, r35, r4)
			K[15] = (r9 * r19)
			K[16] = (0.0 - r15)
			r15 = (r18 * D[4][1])
			r9 = (r18 * D[6][1])
			r19 = (r18 * D[5][1])
			r18 = fma(r32, r35, r21)
			r35 = fma(r8, D[4][2], r15)
			r15 = fma(r8, D[5][2], r19)
			r19 = fma(r18, D[4][3], r35)
			r35 = fma(r8, D[6][2], r9)
			r9 = fma(r18, D[5][3], r15)
			K[19] = (r19 + D[4][4])
			r19 = fma(r18, D[6][3], r35)
			K[14] = (r9 + D[5][4])
			K[17] = (r19 + D[6][4])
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, (-1), r6)
			r6 = (K[13] * r5)
			r5 = (K[18] * r8)
			r8 = (r6 * K[21])
			r9 = (r6 * K[22])
			r10 = (K[25] * r7)
			r7 = fma(r5, K[28], r8)
			r8 = fma(r5, K[26], r9)
			r9 = fma(r10, K[30], r7)
			r7 = (r6 * K[11])
			r11 = fma(r10, K[9], r8)
			r8 = (0.0 * r6)
			r6 = (0.0 + r9)
			r9 = fma(r5, K[16], r7)
			r7 = (0.0 + r11)
			r11 = (r6 * K[29])
			r12 = fma(0.0, r5, r8)
			r5 = fma(K[15], r10, r9)
			r9 = (r6 * K[8])
			r8 = fma(r7, K[23], r11)
			r11 = fma(0.0, r10, r12)
			r10 = (0.0 + r5)
			r5 = (r6 * K[27])
			r6 = fma(r7, K[7], r9)
			r9 = fma(r10, K[20], r8)
			r8 = (r11 + 1.0)
			r11 = fma(r7, K[24], r5)
			r5 = fma(r10, K[12], r6)
			r6 = fma(K[19], r8, r9)
			r9 = fma(r10, K[10], r11)
			r10 = fma(K[14], r8, r5)
			r5 = (r6 * W[0][1])
			r11 = (r6 * W[1][1])
			r7 = fma(K[17], r8, r9)
			r9 = (r6 * W[2][1])
			r8 = fma(r10, W[0][2], r5)
			r5 = fma(r10, W[1][2], r11)
			r11 = (r6 * W[3][1])
			r12 = (r6 * W[9][1])
			r13 = (r6 * W[8][1])
			r14 = fma(r10, W[2][2], r9)
			r9 = fma(r7, W[0][3], r8)
			r8 = fma(r7, W[1][3], r5)
			r5 = fma(r10, W[3][2], r11)
			r11 = fma(r10, W[8][2], r13)
			r13 = fma(r7, W[2][3], r14)
			r14 = (r9 + W[0][4])
			r9 = (r8 + W[1][4])
			r8 = fma(r7, W[3][3], r5)
			r5 = fma(r7, W[8][3], r11)
			r11 = (r13 + W[2][4])
			r13 = (r14 * W[7][1])
			r15 = (r14 * W[6][1])
			r14 = (r8 + W[3][4])
			r8 = (r5 + W[8][4])
			r5 = (r11 + 0)
			r3 = r8
			r8 = fma(r9, W[7][2], r13)
			r13 = fma(r9, W[6][2], r15)
			r15 = (r6 * W[11][1])
			r6 = fma(r5, W[7][3], r8)
			r8 = fma(r5, W[6][3], r13)
			r5 = fma(r10, W[11][2], r15)
			r15 = fma(r10, W[9][2], r12)
			r10 = fma(r14, W[7][4], r6)
			r6 = fma(r14, W[6][4], r8)
			r8 = (1.0 / r10)
			r10 = fma(r7, W[11][3], r5)
			r5 = fma(r7, W[9][3], r15)
			r7 = (r10 + W[11][4])
			r10 = (r5 + W[9][4])
			r4 = r7
			r5 = (r6 * r8)
			r2 = r10
			r10 = (r5 * r7)
			r1 = r10
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

