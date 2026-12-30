-- oink.industries
-- lua source: lua/zarev/vp/za0087/ew0087_hit__thunder04_a.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48, r49, r50, r51, r52, r53, r54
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
			r4 = A.EmtMat0Attr[2]
			r2 = A.EmtMat0Attr[3]
			r5 = A.EmtMat1Attr[2]
			r6 = A.EmtMat1Attr[3]
			r7 = A.EmtMat2Attr[2]
			r8 = A.EmtMat2Attr[3]
			r9 = (r4 * r4)
			r10 = A.RandomAttr[1]
			r11 = (r2 * r2)
			r12 = fma(r5, r5, r9)
			r9 = fma(r6, r6, r11)
			r11 = fma(r7, r7, r12)
			r12 = sqrt(r11)
			r13 = fma(r8, r8, r9)
			r9 = sqrt(r13)
			r14 = mn(0.0, r10)
			r15 = (r14 + (-0.0))
			r14 = clamp(r15, 0.0, 1.0)
			r15 = (r12 > 0.0)
			r12 = A.ScaleAttr[1]
			r16 = (r9 > 0.0)
			if r15 then
				r9 = rsq(r11)
				r11 = r9
			else
				r11 = 0
			end
			r9 = r11
			if r16 then
				r11 = rsq(r13)
				r13 = r11
			else
				r13 = 0
			end
			if (not r15) then
				r9 = 0
			end
			r11 = r9
			r17 = (r14 + r12)
			if r15 then
				r14 = (r9 * r7)
				r12 = r14
			else
				r12 = 0
			end
			r14 = r12
			if r15 then
				r18 = (r9 * r5)
				r19 = r18
			else
				r19 = 0
			end
			r18 = r19
			if r15 then
				r15 = (r9 * r4)
				r11 = r15
			end
			r15 = r11
			if r16 then
				r9 = (r13 * r8)
				r20 = r9
			else
				r20 = 0
			end
			if r16 then
				r9 = (r13 * r6)
				r21 = r9
			else
				r21 = 0
			end
			if r16 then
				r16 = (r13 * r2)
				r13 = r16
			else
				r13 = 0
			end
			r16 = (1.0 / r3)
			r3 = (r1 * r16)
			r16 = A.RandomAttr[2]
			r9 = A.RandomAttr[3]
			r22 = (r10 * 2.0)
			r23 = floor(r22)
			r22 = (r10 + r16)
			r24 = (r16 + r9)
			r25 = (r10 + r9)
			r26 = fma(r22, 0.5, (-0.5))
			r22 = fma(r24, 0.5, (-0.5))
			r24 = fma(r25, 0.5, (-0.5))
			r25 = (r23 < 0.0)
			r27 = (r25 and 1.0 or 0.0)
			r25 = (r9 * 2.0)
			r28 = floor(r25)
			r25 = (r23 > 0.0)
			r23 = (r25 and 1.0 or 0.0)
			r25 = (r16 * 2.0)
			r29 = floor(r25)
			r25 = (r3 + 0)
			r30 = (0.0 - r27)
			r27 = (r30 + r23)
			r23 = A.LocalVecAttr[1]
			r30 = A.LocalVecAttr[2]
			r31 = A.LocalVecAttr[3]
			r32 = (r1 + D[2][4])
			r33 = fma(r25, 2.8750003026798439, 1.1499999761581421)
			r34 = fma(r25, 0.75000004656612984, 1)
			r35 = fma(r25, 2.8750003026798439, 1.1499999761581421)
			r25 = (r3 + (-0.15999999642372131))
			r36 = (r29 < 0.0)
			r37 = (r36 and 1.0 or 0.0)
			r36 = fma(r25, 1.5999995231628845, 1.6100000143051147)
			r38 = fma(r25, 0.045350189922733014, 1.1200000047683716)
			r39 = fma(r25, 1.5999995231628845, 1.6100000143051147)
			r25 = (r29 > 0.0)
			r29 = (r25 and 1.0 or 0.0)
			r25 = (r28 < 0.0)
			r40 = (r25 and 1.0 or 0.0)
			r25 = (r3 + (-0.36000001430511475))
			r41 = (r1 < 0.0010000000474974513)
			r42 = (r28 > 0.0)
			r28 = (r42 and 1.0 or 0.0)
			r42 = (0.0 - r37)
			r37 = (r42 + r29)
			r29 = fma(0.53125006402842845, r25, 1.9299999475479126)
			r42 = fma(0.032703020409562154, r25, 1.1290700435638428)
			r43 = fma(0.53125006402842845, r25, 1.9299999475479126)
			r25 = (0.0 - r40)
			r40 = (r25 + r28)
			r25 = (r32 * (-0.029146317580716615))
			r28 = exp2(r25)
			r25 = fma((-49.498363421199251), r28, 49.498363421199251)
			r28 = (0.0 - r25)
			r25 = (r32 + r28)
			r28 = (r25 * 50.000047683761295)
			r25 = (r28 * 0)
			r28 = (r25 * 0)
			r44 = (r25 * (-1))
			r45 = (r25 * 0)
			r25 = (r32 * (-0.029146317580716615))
			r32 = exp2(r25)
			r25 = fma(r32, (-50.000047683761295), 50.000047683761295)
			r32 = fma(r25, r23, r28)
			r28 = fma(r25, r30, r44)
			r44 = fma(r25, r31, r45)
			r45 = (r1 * (-0.029146317580716615))
			r25 = exp2(r45)
			r45 = fma((-49.498363421199251), r25, 49.498363421199251)
			r25 = (0.0 - r45)
			r45 = (r1 + r25)
			r25 = (r45 * 50.000047683761295)
			r45 = (r25 * 0)
			r25 = (r45 * 0)
			r46 = (r45 * (-1))
			r47 = (r45 * 0)
			r45 = (r1 * (-0.029146317580716615))
			r48 = exp2(r45)
			r45 = fma(r48, (-50.000047683761295), 50.000047683761295)
			r48 = fma(r45, r30, r46)
			r46 = fma(r45, r31, r47)
			r47 = fma(r45, r23, r25)
			r45 = r47
			r47 = r48
			r48 = r46
			if r41 then
				r41 = (r23 * r23)
				r46 = fma(r30, r30, r41)
				r41 = fma(r31, r31, r46)
				r46 = rsq(r41)
				r41 = (r46 * r23)
				r23 = (r46 * r30)
				r30 = (r46 * r31)
				r31 = fma(r41, (-0.0010000000474974513), r32)
				r41 = fma(r23, (-0.0010000000474974513), r28)
				r23 = fma(r30, (-0.0010000000474974513), r44)
				r45 = r31
				r47 = r41
				r48 = r23
			end
			r23 = A.EmtMat0Attr[1]
			r41 = (r26 * 0)
			r26 = (r22 * 0)
			r22 = A.EmtMat1Attr[1]
			r31 = (r24 * 0)
			r24 = A.EmtMat2Attr[1]
			r30 = (r3 >= 0)
			r46 = (r30 and 1.0 or 0.0)
			r30 = fma(r41, 2.0, 0)
			r41 = (r1 * (-0.074000599547213899))
			r1 = (0.0 - r45)
			r45 = (r32 + r1)
			r1 = (r3 >= 0.15999999642372131)
			r25 = (r1 and 1.0 or 0.0)
			r1 = fma(r26, 2.0, 0.052359879016876221)
			r26 = fma(r31, 2.0, 0)
			r31 = (0.0 - r47)
			r47 = (r28 + r31)
			r31 = exp2(r41)
			r41 = (r45 * r23)
			r49 = fma(r46, (-1.1499999761581421), 1.1499999761581421)
			r50 = fma(r46, (-1), 1)
			r51 = fma(r46, (-1.1499999761581421), 1.1499999761581421)
			r52 = (0.0 - r25)
			r53 = fma(r46, r52, r46)
			r46 = (0.0 - r48)
			r48 = (r44 + r46)
			r46 = (r45 * r22)
			r52 = fma(r47, r4, r41)
			r41 = fma(r35, r53, r51)
			r51 = fma(r33, r53, r49)
			r33 = fma(r34, r53, r50)
			r50 = (r45 * r24)
			r45 = fma(r47, r5, r46)
			r46 = fma(r48, r2, r52)
			r52 = fma(r31, (-19.999995231629555), 19.999995231629555)
			r31 = (r3 >= 0.36000001430511475)
			r53 = (r31 and 1.0 or 0.0)
			r31 = fma(r47, r7, r50)
			r50 = fma(r48, r6, r45)
			r45 = (0.0 + r46)
			r46 = (r40 * 1)
			r40 = (0.0 - r53)
			r47 = fma(r25, r40, r25)
			r40 = (r37 * 0)
			r37 = fma(r48, r8, r31)
			r48 = (0.0 + r50)
			r50 = (r45 * r45)
			r31 = (r1 * r46)
			r25 = (r3 >= 1)
			r3 = (r25 and 1.0 or 0.0)
			r25 = A.InitRotateAttr[1]
			r34 = A.InitRotateAttr[2]
			r49 = A.InitRotateAttr[3]
			r35 = fma(r36, r47, r51)
			r36 = fma(r38, r47, r33)
			r38 = fma(r39, r47, r41)
			r47 = A.ScaleAttr[2]
			r41 = (0.0 + r37)
			r37 = fma(r48, r48, r50)
			r50 = (0.0 - r3)
			r39 = fma(r53, r50, r53)
			r53 = (r27 * 1)
			r27 = A.ScaleAttr[3]
			r50 = (r30 * r40)
			r33 = fma(r31, (-2.0), r1)
			r1 = fma(r41, r41, r37)
			r37 = fma(r29, r39, r35)
			r29 = sqrt(r1)
			r1 = fma(r42, r39, r36)
			r36 = A.ScaleAttr[4]
			r42 = (r26 * r53)
			r35 = A.LocalPosAttr[1]
			r31 = A.LocalPosAttr[2]
			r51 = A.LocalPosAttr[3]
			r54 = fma(r43, r39, r38)
			r39 = fma(r3, 2.2699999809265137, r37)
			r37 = fma(r3, 1.1499999761581421, r1)
			r1 = fma(r50, (-2.0), r30)
			r50 = (r40 * r25)
			r40 = (r46 * r34)
			r46 = (r53 * r49)
			r53 = (r29 < 0.0010000000474974513)
			r29 = fma(r42, (-2.0), r26)
			r42 = fma(r3, 2.2699999809265137, r54)
			r54 = fma(r50, (-2.0), r25)
			r50 = fma(r40, (-2.0), r34)
			r34 = fma(r46, (-2.0), r49)
			r46 = (r16 + (-0.5))
			r16 = (r10 + (-0.5))
			r10 = (r9 + (-0.5))
			r9 = fma(r46, 6.2831854820251465, r50)
			r46 = fma(r16, 0, r54)
			r16 = fma(r10, 0, r34)
			r10 = r45
			r45 = r48
			r48 = r41
			if r53 then
				r53 = (r32 * r22)
				r41 = (r32 * r24)
				r34 = (r32 * r23)
				r54 = fma(r28, r5, r53)
				r53 = fma(r28, r7, r41)
				r41 = fma(r28, r4, r34)
				r34 = fma(r44, r6, r54)
				r54 = fma(r44, r8, r53)
				r53 = fma(r44, r2, r41)
				r41 = (0.0 + r34)
				r34 = (0.0 + r54)
				r54 = (0.0 + r53)
				r10 = r54
				r45 = r41
				r48 = r34
			end
			r34 = (r10 * r10)
			r41 = (r12 * r45)
			r54 = (r17 * r39)
			r17 = fma(r32, r36, r35)
			r32 = fma(r28, r36, r31)
			r28 = fma(r44, r36, r51)
			r51 = fma(r45, r45, r34)
			r34 = (r48 * r19)
			K[19] = (r54 * D[3][2])
			r54 = (r17 * r22)
			r22 = (r17 * r24)
			r24 = (r17 * r23)
			r23 = fma(r48, r48, r51)
			r51 = (r34 == r41)
			r41 = rsq(r23)
			r23 = fma(r32, r5, r54)
			r5 = A.EmtMat1Attr[4]
			r54 = (r37 * r47)
			r47 = fma(r32, r7, r22)
			r7 = fma(r32, r4, r24)
			r4 = fma(r33, r52, r9)
			r9 = fma(r1, r52, r46)
			r46 = fma(r28, r6, r23)
			K[15] = (r54 * D[3][3])
			r54 = fma(r29, r52, r16)
			r29 = (r42 * r27)
			if r51 then
				r27 = fma(r20, 0.0010000000474974513, r12)
				r14 = r27
			end
			r27 = A.EmtMat0Attr[4]
			r12 = (r41 * r45)
			if r51 then
				r45 = fma(r13, 0.0010000000474974513, r11)
				r15 = r45
			end
			r45 = A.EmtMat2Attr[4]
			r11 = (r41 * r48)
			if r51 then
				r51 = fma(r21, 0.0010000000474974513, r19)
				r18 = r51
			end
			r51 = (0.0 - r14)
			r19 = (r12 * r51)
			r51 = (r41 * r10)
			r10 = fma(r28, r2, r7)
			r7 = (0.0 - r15)
			r2 = (r11 * r7)
			r7 = (0.0 - r18)
			r41 = (0.0 - r19)
			r19 = fma(r11, r7, r41)
			r7 = cos(r4)
			r41 = (0.0 - r18)
			r18 = (r51 * r41)
			r41 = sin(r4)
			r4 = (0.0 - r14)
			r14 = (0.0 - r2)
			r2 = fma(r51, r4, r14)
			r14 = sin(r9)
			r4 = cos(r9)
			r9 = (r19 * r19)
			r21 = cos(r54)
			r48 = (0.0 - r15)
			r15 = (0.0 - r18)
			r18 = fma(r12, r48, r15)
			r15 = sin(r54)
			K[12] = (r46 + r5)
			K[8] = (r10 + r27)
			r10 = fma(r28, r8, r47)
			K[9] = (r29 * D[3][4])
			r29 = fma(r2, r2, r9)
			r9 = (0.0 - W[17][2])
			r28 = (K[12] + r9)
			r9 = (0.0 - W[17][1])
			r8 = (K[8] + r9)
			r9 = (r14 * r41)
			r47 = (r7 * r4)
			r27 = fma(r18, r18, r29)
			r29 = (r4 * r21)
			r46 = rsq(r27)
			r27 = (r7 * r14)
			r5 = (r41 * r4)
			r4 = (r8 * r8)
			K[10] = (r10 + r45)
			r10 = (r7 * r21)
			r7 = (r41 * r21)
			r41 = (r14 * r21)
			r21 = fma(r15, r47, r9)
			r14 = fma(r15, r9, r47)
			r47 = (r29 * r51)
			r9 = fma(r28, r28, r4)
			r4 = (0.0 - r5)
			r28 = fma(r15, r27, r4)
			r4 = (r18 * r46)
			r18 = (r19 * r46)
			r19 = (r2 * r46)
			r46 = (r29 * r12)
			r2 = (r29 * r11)
			r29 = (0.0 - r27)
			r27 = fma(r15, r5, r29)
			r5 = (0.0 - W[17][3])
			r29 = (K[10] + r5)
			r5 = (r12 * r4)
			r45 = (0.0 - r18)
			r8 = fma(r15, r45, r47)
			r47 = (0.0 - r19)
			r45 = fma(r15, r47, r46)
			r46 = (r11 * r18)
			r47 = (r51 * r19)
			r54 = fma(r29, r29, r9)
			r29 = (r21 * r51)
			r9 = sqrt(r54)
			r54 = (0.0 - r5)
			r5 = fma(r11, r19, r54)
			r54 = (0.0 - r4)
			r48 = fma(r15, r54, r2)
			r2 = (r21 * r12)
			r54 = (r21 * r11)
			r21 = (r27 * r11)
			r11 = (r27 * r12)
			r15 = (r27 * r51)
			r27 = (0.0 - r47)
			r47 = fma(r12, r18, r27)
			r27 = (0.0 - r46)
			r46 = fma(r51, r4, r27)
			r27 = fma(r10, r18, r29)
			K[7] = fma(r41, r5, r8)
			r8 = fma(r10, r19, r2)
			r2 = fma(r7, r18, r15)
			r15 = fma(r10, r4, r54)
			K[22] = fma(r41, r46, r45)
			K[21] = fma(r41, r47, r48)
			K[20] = fma(r28, r5, r27)
			r27 = fma(r7, r19, r11)
			r19 = fma(r7, r4, r21)
			K[18] = fma(r28, r46, r8)
			K[17] = fma(r28, r47, r15)
			K[16] = fma(r14, r5, r2)
			K[14] = fma(r14, r46, r27)
			K[13] = fma(r14, r47, r19)
			r14 = mn(r9, 5)
			K[11] = (r14 * 0.20000000000000001)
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
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[19] * r8)
			r8 = (K[15] * r5)
			r5 = (r8 * K[7])
			r9 = (K[9] * r7)
			r7 = (r8 * K[22])
			r10 = fma(r6, K[20], r5)
			r5 = (r8 * K[21])
			r8 = fma(r6, K[18], r7)
			r7 = fma(r9, K[16], r10)
			r10 = fma(r6, K[17], r5)
			r5 = fma(r9, K[14], r8)
			r8 = (0.0 + r7)
			r7 = fma(r9, K[13], r10)
			r9 = (0.0 + r5)
			r5 = fma(K[11], r8, K[8])
			r8 = (0.0 + r7)
			r7 = fma(K[11], r9, K[12])
			r9 = (r5 * W[0][1])
			r10 = fma(K[11], r8, K[10])
			r8 = (r5 * W[1][1])
			r6 = (r5 * W[2][1])
			r11 = fma(r7, W[0][2], r9)
			r9 = (r5 * W[8][1])
			r12 = fma(r7, W[1][2], r8)
			r8 = fma(r7, W[2][2], r6)
			r6 = fma(r10, W[0][3], r11)
			r11 = (r5 * W[3][1])
			r13 = fma(r10, W[1][3], r12)
			r12 = fma(r10, W[2][3], r8)
			r8 = (r6 + W[0][4])
			r6 = fma(r7, W[3][2], r11)
			r11 = (r13 + W[1][4])
			r13 = (r12 + W[2][4])
			r12 = (r8 * W[7][1])
			r14 = fma(r10, W[3][3], r6)
			r6 = (r8 * W[6][1])
			r8 = (r13 + 0)
			r13 = fma(r11, W[7][2], r12)
			r12 = (r14 + W[3][4])
			r14 = fma(r11, W[6][2], r6)
			r6 = (r5 * W[11][1])
			r11 = fma(r8, W[7][3], r13)
			r13 = (r5 * W[9][1])
			r5 = fma(r8, W[6][3], r14)
			r14 = fma(r7, W[11][2], r6)
			r6 = fma(r12, W[7][4], r11)
			r11 = fma(r7, W[9][2], r13)
			r13 = (1.0 / r6)
			r6 = fma(r7, W[8][2], r9)
			r9 = fma(r12, W[6][4], r5)
			r5 = fma(r10, W[11][3], r14)
			r14 = fma(r10, W[9][3], r11)
			r11 = fma(r10, W[8][3], r6)
			r10 = (r5 + W[11][4])
			r5 = (r14 + W[9][4])
			r14 = (r9 * r13)
			r9 = (r11 + W[8][4])
			r11 = (r10 * r14)
			r2 = r9
			r4 = r5
			r1 = r11
			r3 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

