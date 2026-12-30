-- oink.industries
-- lua source: lua/zarev/vp/za0087/ew0087_hit__thunder03.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48, r49, r50, r51, r52, r53, r54, r55, r56, r57, r58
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
			r25 = A.EmtMat1Attr[1]
			r27 = (r23 < 0.0)
			r28 = (r27 and 1.0 or 0.0)
			r27 = (r23 > 0.0)
			r23 = (r27 and 1.0 or 0.0)
			r27 = A.EmtMat0Attr[1]
			r29 = (0.0 - r28)
			r28 = (r29 + r23)
			r23 = (r3 + (-0.18999999761581421))
			r29 = (r16 * 2.0)
			r30 = floor(r29)
			r29 = (r9 * 2.0)
			r31 = (r3 + 0)
			r32 = floor(r29)
			r29 = fma(4.6363634393234872, r23, 0.28999999165534973)
			r33 = fma(0.041227449293718819, r23, 1.1200000047683716)
			r34 = fma(4.6363634393234872, r23, 0.28999999165534973)
			r23 = A.LocalVecAttr[1]
			r35 = A.LocalVecAttr[2]
			r36 = A.LocalVecAttr[3]
			r37 = (r1 + D[2][4])
			r38 = (r3 + (-0.6600000262260437))
			r39 = fma(r31, 0.73684203921922942, 0.15000000596046448)
			r40 = fma(r31, 0.6315789803903854, 1)
			r41 = fma(r31, 0.73684203921922942, 0.15000000596046448)
			r31 = (r3 + (-0.40999999642372131))
			r42 = fma(0.5588233901967532, r38, 1.8500000238418579)
			r43 = (r30 < 0.0)
			r44 = (r43 and 1.0 or 0.0)
			r43 = fma(0.034352964358348066, r38, 1.1383199691772461)
			r45 = (r30 > 0.0)
			r30 = (r45 and 1.0 or 0.0)
			r45 = fma(2.1600000667571941, r31, 1.309999942779541)
			r46 = fma(0.036999698042905566, r31, 1.1290700435638428)
			r47 = fma(2.1600000667571941, r31, 1.309999942779541)
			r31 = (r32 < 0.0)
			r48 = (r31 and 1.0 or 0.0)
			r31 = (r32 > 0.0)
			r32 = (r31 and 1.0 or 0.0)
			r31 = (0.0 - r44)
			r44 = (r31 + r30)
			r30 = fma(0.5588233901967532, r38, 1.8500000238418579)
			r38 = (0.0 - r48)
			r48 = (r38 + r32)
			r38 = (r37 * (-0.029146317580716615))
			r32 = exp2(r38)
			r38 = fma((-49.498363421199251), r32, 49.498363421199251)
			r32 = (0.0 - r38)
			r38 = (r37 + r32)
			r32 = (r38 * 50.000047683761295)
			r38 = (r32 * 0)
			r32 = (r38 * 0)
			r31 = (r38 * (-1))
			r49 = (r38 * 0)
			r38 = (r37 * (-0.029146317580716615))
			r37 = exp2(r38)
			r38 = fma(r37, (-50.000047683761295), 50.000047683761295)
			r37 = (r1 < 0.0010000000474974513)
			r50 = fma(r38, r35, r31)
			r31 = fma(r38, r23, r32)
			r32 = fma(r38, r36, r49)
			r49 = (r1 * (-0.029146317580716615))
			r38 = exp2(r49)
			r49 = fma((-49.498363421199251), r38, 49.498363421199251)
			r38 = (0.0 - r49)
			r49 = (r1 + r38)
			r38 = (r49 * 50.000047683761295)
			r49 = (r38 * 0)
			r38 = (r49 * 0)
			r51 = (r49 * (-1))
			r52 = (r49 * 0)
			r49 = (r1 * (-0.029146317580716615))
			r53 = exp2(r49)
			r49 = fma(r53, (-50.000047683761295), 50.000047683761295)
			r53 = (r3 >= 0)
			r54 = (r53 and 1.0 or 0.0)
			r53 = (r3 >= 0.18999999761581421)
			r55 = (r53 and 1.0 or 0.0)
			r53 = fma(r49, r35, r51)
			r51 = fma(r49, r36, r52)
			r52 = fma(r49, r23, r38)
			r49 = r52
			r52 = r53
			r53 = r51
			if r37 then
				r37 = (r23 * r23)
				r51 = fma(r35, r35, r37)
				r37 = fma(r36, r36, r51)
				r51 = rsq(r37)
				r37 = (r51 * r23)
				r23 = (r51 * r35)
				r35 = (r51 * r36)
				r51 = fma(r37, (-0.0010000000474974513), r31)
				r37 = fma(r23, (-0.0010000000474974513), r50)
				r23 = fma(r35, (-0.0010000000474974513), r32)
				r49 = r51
				r52 = r37
				r53 = r23
			end
			r23 = (r1 * (-0.074000599547213899))
			r1 = A.EmtMat2Attr[1]
			r37 = fma(r54, (-0.15000000596046448), 0.15000000596046448)
			r51 = (r26 * 0)
			r26 = (r22 * 0)
			r22 = (r24 * 0)
			r24 = (0.0 - r49)
			r49 = (r31 + r24)
			r24 = (0.0 - r52)
			r52 = (r50 + r24)
			r24 = fma(r51, 2.0, 0)
			r51 = exp2(r23)
			r23 = fma(r26, 2.0, 0.052359879016876221)
			r26 = fma(r22, 2.0, 0)
			r22 = (r49 * r27)
			r35 = fma(r54, (-1), 1)
			r36 = fma(r54, (-0.15000000596046448), 0.15000000596046448)
			r38 = (0.0 - r55)
			r56 = fma(r54, r38, r54)
			r38 = (0.0 - r53)
			r53 = (r32 + r38)
			r38 = (r49 * r25)
			r54 = fma(r52, r4, r22)
			r22 = (r28 * 1)
			r28 = (r48 * 1)
			r48 = fma(r40, r56, r35)
			r35 = fma(r51, (-19.999995231629555), 19.999995231629555)
			r51 = (r49 * r1)
			r49 = fma(r52, r5, r38)
			r38 = fma(r53, r2, r54)
			r54 = fma(r39, r56, r37)
			r37 = fma(r41, r56, r36)
			r56 = (r3 >= 0.40999999642372131)
			r36 = (r56 and 1.0 or 0.0)
			r56 = fma(r52, r7, r51)
			r52 = A.InitRotateAttr[1]
			r51 = A.InitRotateAttr[2]
			r41 = A.InitRotateAttr[3]
			r39 = fma(r53, r6, r49)
			r49 = (0.0 + r38)
			r38 = (r3 >= 0.6600000262260437)
			r40 = (r38 and 1.0 or 0.0)
			r38 = (0.0 - r36)
			r57 = fma(r55, r38, r55)
			r38 = (r44 * 0)
			r44 = A.ScaleAttr[2]
			r55 = fma(r53, r8, r56)
			r53 = (0.0 + r39)
			r39 = (r49 * r49)
			r56 = (0.0 - r40)
			r58 = fma(r36, r56, r36)
			r56 = fma(r29, r57, r54)
			r29 = fma(r34, r57, r37)
			r34 = (0.0 + r55)
			r55 = fma(r33, r57, r48)
			r48 = fma(r53, r53, r39)
			r39 = (r23 * r28)
			r33 = fma(r45, r58, r56)
			r45 = A.ScaleAttr[3]
			r56 = fma(r47, r58, r29)
			r47 = A.ScaleAttr[4]
			r29 = fma(r34, r34, r48)
			r48 = fma(r46, r58, r55)
			r46 = sqrt(r29)
			r29 = (r24 * r38)
			r55 = A.LocalPosAttr[1]
			r58 = A.LocalPosAttr[2]
			r57 = A.LocalPosAttr[3]
			r37 = (r28 * r51)
			r28 = (r38 * r52)
			r38 = (r3 >= 1)
			r3 = (r38 and 1.0 or 0.0)
			r38 = fma(r39, (-2.0), r23)
			r39 = fma(r29, (-2.0), r24)
			r24 = fma(r37, (-2.0), r51)
			r37 = fma(r28, (-2.0), r52)
			r28 = (r26 * r22)
			r52 = (r22 * r41)
			r22 = (0.0 - r3)
			r51 = fma(r40, r22, r40)
			r22 = (r10 + (-0.5))
			r10 = (r46 < 0.0010000000474974513)
			r46 = (r16 + (-0.5))
			r16 = fma(r28, (-2.0), r26)
			r28 = fma(r52, (-2.0), r41)
			r52 = fma(r43, r51, r48)
			r48 = fma(r42, r51, r33)
			r33 = (r9 + (-0.5))
			r9 = fma(r46, 6.2831854820251465, r24)
			r24 = fma(r22, 0, r37)
			r37 = r49
			r49 = r53
			r53 = r34
			if r10 then
				r10 = (r31 * r1)
				r34 = (r31 * r25)
				r22 = (r31 * r27)
				r46 = fma(r50, r7, r10)
				r10 = fma(r50, r5, r34)
				r34 = fma(r50, r4, r22)
				r22 = fma(r32, r8, r46)
				r46 = fma(r32, r6, r10)
				r10 = fma(r32, r2, r34)
				r34 = (0.0 + r22)
				r22 = (0.0 + r46)
				r46 = (0.0 + r10)
				r37 = r46
				r49 = r22
				r53 = r34
			end
			r34 = (r37 * r37)
			r22 = fma(r38, r35, r9)
			r38 = (r12 * r49)
			r9 = (r53 * r19)
			r46 = fma(r33, 0, r28)
			r28 = fma(r3, 2.0399999618530273, r48)
			r48 = fma(r49, r49, r34)
			r34 = fma(r31, r47, r55)
			r55 = fma(r39, r35, r24)
			r39 = (r9 == r38)
			r9 = fma(r16, r35, r46)
			r16 = A.EmtMat2Attr[4]
			r46 = fma(r30, r51, r56)
			r51 = fma(r53, r53, r48)
			r48 = fma(r50, r47, r58)
			r58 = rsq(r51)
			r51 = fma(r32, r47, r57)
			r57 = A.EmtMat0Attr[4]
			r47 = (r17 * r28)
			r17 = (r34 * r25)
			r25 = (r34 * r27)
			r27 = (r34 * r1)
			r34 = fma(r3, 1.1499999761581421, r52)
			if r39 then
				r52 = fma(r20, 0.0010000000474974513, r12)
				r14 = r52
			end
			if r39 then
				r52 = fma(r13, 0.0010000000474974513, r11)
				r15 = r52
			end
			r52 = cos(r9)
			if r39 then
				r39 = fma(r21, 0.0010000000474974513, r19)
				r18 = r39
			end
			r39 = sin(r9)
			r9 = fma(r3, 2.0399999618530273, r46)
			r3 = (r58 * r49)
			r49 = (r58 * r53)
			r53 = (r58 * r37)
			r37 = fma(r48, r5, r17)
			r5 = cos(r22)
			K[20] = (r47 * D[3][2])
			r47 = sin(r55)
			r17 = (0.0 - r14)
			r58 = (r3 * r17)
			r17 = cos(r55)
			r55 = (0.0 - r15)
			r46 = (r49 * r55)
			r55 = fma(r48, r7, r27)
			r27 = sin(r22)
			r22 = (r9 * r45)
			r9 = fma(r51, r6, r37)
			r6 = (0.0 - r18)
			r37 = (0.0 - r58)
			r58 = fma(r49, r6, r37)
			r6 = (0.0 - r14)
			r14 = (0.0 - r46)
			r46 = fma(r53, r6, r14)
			r14 = (0.0 - r18)
			r18 = (r53 * r14)
			r14 = fma(r48, r4, r25)
			K[14] = (r22 * D[3][4])
			r22 = (r5 * r52)
			r25 = (r58 * r58)
			r4 = (r34 * r44)
			r44 = (0.0 - r15)
			r15 = (0.0 - r18)
			r18 = fma(r3, r44, r15)
			r15 = (r5 * r47)
			r44 = (r5 * r17)
			r5 = (r47 * r27)
			r34 = fma(r46, r46, r25)
			r25 = (r27 * r17)
			r48 = (r27 * r52)
			r27 = (r17 * r52)
			r17 = fma(r51, r2, r14)
			r14 = fma(r18, r18, r34)
			r34 = (r47 * r52)
			r47 = rsq(r14)
			r14 = (0.0 - r25)
			r52 = fma(r39, r15, r14)
			r14 = (0.0 - r15)
			r15 = fma(r39, r25, r14)
			r25 = fma(r39, r44, r5)
			r14 = (r27 * r3)
			r2 = (r27 * r53)
			r6 = (r27 * r49)
			K[15] = (r4 * D[3][3])
			r4 = fma(r51, r8, r55)
			r55 = (r25 * r3)
			r8 = fma(r39, r5, r44)
			r5 = (r25 * r49)
			r44 = (r58 * r47)
			r58 = (r46 * r47)
			r46 = (r18 * r47)
			r47 = (r25 * r53)
			r25 = (r15 * r3)
			r18 = (0.0 - r44)
			r51 = fma(r39, r18, r2)
			r18 = (0.0 - r58)
			r2 = fma(r39, r18, r14)
			r14 = (r3 * r46)
			r18 = fma(r22, r44, r47)
			r47 = (0.0 - r46)
			r27 = fma(r39, r47, r6)
			r6 = (r49 * r44)
			r47 = fma(r22, r58, r55)
			r55 = (r53 * r58)
			r39 = (0.0 - r14)
			r14 = fma(r49, r58, r39)
			r39 = (r15 * r53)
			K[17] = (r17 + r57)
			r17 = A.EmtMat1Attr[4]
			r57 = (0.0 - r6)
			r6 = fma(r53, r46, r57)
			r53 = fma(r48, r58, r25)
			r25 = (r15 * r49)
			K[21] = fma(r34, r14, r51)
			r51 = fma(r48, r44, r39)
			r39 = (0.0 - r55)
			r55 = fma(r3, r44, r39)
			K[12] = fma(r52, r14, r18)
			K[11] = fma(r34, r6, r2)
			r2 = fma(r22, r46, r5)
			K[10] = fma(r8, r14, r51)
			K[9] = fma(r34, r55, r27)
			K[19] = fma(r52, r6, r47)
			r47 = fma(r48, r46, r25)
			K[7] = fma(r52, r55, r2)
			K[18] = fma(r8, r6, r53)
			K[13] = (r9 + r17)
			K[16] = fma(r8, r55, r47)
			K[8] = (r4 + r16)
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
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[20] * r8)
			r8 = (K[14] * r7)
			r7 = (K[15] * r5)
			r5 = (r7 * K[21])
			r9 = (r7 * K[11])
			r10 = fma(r6, K[12], r5)
			r5 = (r7 * K[9])
			r7 = fma(r8, K[10], r10)
			r10 = fma(r6, K[19], r9)
			r9 = fma(r6, K[7], r5)
			r6 = (K[17] + r7)
			r7 = fma(r8, K[18], r10)
			r10 = fma(r8, K[16], r9)
			r8 = (0.0 + r6)
			r6 = (K[13] + r7)
			r7 = (K[8] + r10)
			r10 = (r8 * W[11][1])
			r9 = (r8 * W[10][1])
			r5 = (r8 * W[9][1])
			r11 = (0.0 + r6)
			r6 = (r8 * W[8][1])
			r8 = (0.0 + r7)
			r7 = fma(r11, W[11][2], r10)
			r10 = fma(r11, W[10][2], r9)
			r9 = fma(r11, W[9][2], r5)
			r5 = fma(r11, W[8][2], r6)
			r6 = fma(r8, W[11][3], r7)
			r7 = fma(r8, W[10][3], r10)
			r10 = fma(r8, W[9][3], r9)
			r9 = fma(r8, W[8][3], r5)
			r8 = (r6 + W[11][4])
			r6 = (r7 + W[10][4])
			r7 = (r10 + W[9][4])
			r10 = (r9 + W[8][4])
			r2 = r10
			r4 = r7
			r1 = r6
			r3 = r8
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

