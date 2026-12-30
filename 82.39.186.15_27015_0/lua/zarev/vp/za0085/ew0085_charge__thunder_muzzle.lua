-- oink.industries
-- lua source: lua/zarev/vp/za0085/ew0085_charge__thunder_muzzle.lua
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
			r4 = A.RandomAttr[1]
			r2 = A.EmtMat0Attr[2]
			r5 = A.EmtMat0Attr[3]
			r6 = A.EmtMat1Attr[2]
			r7 = A.EmtMat1Attr[3]
			r8 = A.EmtMat2Attr[2]
			r9 = A.EmtMat2Attr[3]
			r10 = A.ScaleAttr[1]
			r11 = (r2 * r2)
			r12 = (r5 * r5)
			r13 = fma(r6, r6, r11)
			r11 = fma(r7, r7, r12)
			r12 = fma(r8, r8, r13)
			r13 = sqrt(r12)
			r14 = fma(r9, r9, r11)
			r11 = mn(0.0, r4)
			r15 = sqrt(r14)
			r16 = (r11 + (-0.0))
			r11 = clamp(r16, 0.0, 1.0)
			r16 = (r13 > 0.0)
			r13 = (r15 > 0.0)
			r15 = r12
			r17 = r14
			r18 = r10
			if r16 then
				r19 = rsq(r12)
				r15 = r19
			end
			if r13 then
				r19 = rsq(r14)
				r17 = r19
			end
			r19 = (r11 + r10)
			if r16 then
				r11 = (r15 * r8)
				r10 = r11
			else
				r10 = 0
			end
			r11 = r10
			if r16 then
				r10 = (r15 * r6)
				r14 = r10
			else
				r14 = 0
			end
			r10 = r14
			if r16 then
				r14 = (r15 * r2)
				r18 = r14
			end
			r14 = r18
			if (not r16) then
				r11 = 0
			end
			r18 = r11
			if r13 then
				r15 = (r17 * r9)
				r12 = r15
			else
				r12 = 0
			end
			r15 = r12
			if r13 then
				r12 = (r17 * r7)
				r20 = r12
			else
				r20 = 0
			end
			r12 = r20
			if r13 then
				r20 = (r17 * r5)
				r17 = r20
			else
				r17 = 0
			end
			r20 = r17
			if (not r16) then
				r10 = 0
			end
			r17 = r10
			if (not r16) then
				r14 = 0
			end
			r16 = r14
			if (not r13) then
				r15 = 0
			end
			if (not r13) then
				r12 = 0
			end
			if (not r13) then
				r20 = 0
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[2]
			r21 = A.RandomAttr[3]
			r22 = (r4 + r13)
			r23 = (r13 + r21)
			r24 = (r4 + r21)
			r25 = fma(r22, 0.5, (-0.5))
			r22 = fma(r23, 0.5, (-0.5))
			r23 = fma(r24, 0.5, (-0.5))
			r24 = (r4 * 2.0)
			r26 = floor(r24)
			r24 = (r26 < 0.0)
			r27 = (r24 and 1.0 or 0.0)
			r24 = (r26 > 0.0)
			r26 = (r24 and 1.0 or 0.0)
			r24 = (r21 * 2.0)
			r28 = floor(r24)
			r24 = (0.0 - r27)
			r27 = (r24 + r26)
			r26 = (r13 * 2.0)
			r24 = (r3 + 0)
			r29 = floor(r26)
			r26 = (r3 + (-0.090000003576278687))
			r30 = (r3 + (-0.46000000834465027))
			r31 = fma(r24, 1.111111331869046, 1)
			r32 = fma(r24, 1.0000003311369023, 1)
			r33 = fma(r24, 1.111111331869046, 1)
			r24 = fma(1.1333331147829562, r26, 1.1000000238418579)
			r34 = fma(0.19999982118605503, r26, 1.0900000333786011)
			r35 = fma(1.1333331147829562, r26, 1.1000000238418579)
			r26 = A.LocalVecAttr[1]
			r36 = A.LocalVecAttr[2]
			r37 = A.LocalVecAttr[3]
			r38 = (r1 + D[2][4])
			r39 = (r3 + (-0.23999999463558197))
			r40 = (r29 < 0.0)
			r41 = (r40 and 1.0 or 0.0)
			r40 = fma(r30, 0.49999997240525662, 1.440000057220459)
			r42 = (r29 > 0.0)
			r29 = (r42 and 1.0 or 0.0)
			r42 = fma(r30, 0.038759135032834707, 1.1290700435638428)
			r43 = fma(r30, 0.49999997240525662, 1.440000057220459)
			r30 = (r1 < 0.0010000000474974513)
			r44 = fma(r39, 0.77272757136622849, 1.2699999809265137)
			r45 = fma(r39, 0.041227446501278693, 1.1200000047683716)
			r46 = fma(r39, 0.77272757136622849, 1.2699999809265137)
			r39 = (r28 < 0.0)
			r47 = (r39 and 1.0 or 0.0)
			r39 = (0.0 - r41)
			r41 = (r39 + r29)
			r29 = (r28 > 0.0)
			r28 = (r29 and 1.0 or 0.0)
			r29 = (r27 * 1)
			r27 = (0.0 - r47)
			r47 = (r27 + r28)
			r27 = (r38 * (-0.029146317580716615))
			r28 = exp2(r27)
			r27 = fma((-49.498363421199251), r28, 49.498363421199251)
			r28 = (0.0 - r27)
			r27 = (r38 + r28)
			r28 = (r27 * 50.000047683761295)
			r27 = (r28 * 0)
			r28 = (r27 * 0)
			r39 = (r27 * (-1))
			r48 = (r27 * 0)
			r27 = (r38 * (-0.029146317580716615))
			r38 = exp2(r27)
			r27 = fma(r38, (-50.000047683761295), 50.000047683761295)
			r38 = fma(r27, r26, r28)
			r28 = fma(r27, r36, r39)
			r39 = fma(r27, r37, r48)
			r27 = (r1 * (-0.029146317580716615))
			r48 = exp2(r27)
			r27 = fma((-49.498363421199251), r48, 49.498363421199251)
			r48 = (0.0 - r27)
			r27 = (r1 + r48)
			r48 = (r27 * 50.000047683761295)
			r27 = (r48 * 0)
			r48 = (r27 * 0)
			r49 = (r27 * (-1))
			r50 = (r27 * 0)
			r27 = (r1 * (-0.029146317580716615))
			r51 = exp2(r27)
			r27 = fma(r51, (-50.000047683761295), 50.000047683761295)
			r51 = fma(r27, r36, r49)
			r49 = fma(r27, r37, r50)
			r50 = fma(r27, r26, r48)
			r27 = r50
			r50 = r51
			r51 = r49
			if r30 then
				r30 = (r26 * r26)
				r49 = fma(r36, r36, r30)
				r30 = fma(r37, r37, r49)
				r49 = rsq(r30)
				r30 = (r49 * r26)
				r26 = (r49 * r36)
				r36 = (r49 * r37)
				r49 = fma(r30, (-0.0010000000474974513), r38)
				r30 = fma(r26, (-0.0010000000474974513), r28)
				r26 = fma(r36, (-0.0010000000474974513), r39)
				r27 = r49
				r50 = r30
				r51 = r26
			end
			r26 = A.EmtMat0Attr[1]
			r30 = (r3 >= 0)
			r49 = (r30 and 1.0 or 0.0)
			r30 = A.EmtMat1Attr[1]
			r36 = (r3 >= 0.090000003576278687)
			r37 = (r36 and 1.0 or 0.0)
			r36 = (0.0 - r27)
			r27 = (r38 + r36)
			r36 = A.EmtMat2Attr[1]
			r48 = fma(r49, (-1), 1)
			r52 = fma(r49, (-1), 1)
			r53 = fma(r49, (-1), 1)
			r54 = (r25 * 0)
			r25 = (r22 * 0)
			r22 = (0.0 - r37)
			r55 = fma(r49, r22, r49)
			r22 = (r23 * 0)
			r23 = (r1 * (-0.074000599547213899))
			r1 = (0.0 - r50)
			r50 = (r28 + r1)
			r1 = fma(r54, 2.0, 0)
			r54 = fma(r25, 2.0, 0.052359879016876221)
			r25 = fma(r31, r55, r48)
			r31 = fma(r22, 2.0, 0)
			r22 = (r27 * r26)
			r48 = fma(r32, r55, r52)
			r52 = A.InitRotateAttr[1]
			r32 = A.InitRotateAttr[2]
			r49 = A.InitRotateAttr[3]
			r56 = (0.0 - r51)
			r51 = (r39 + r56)
			r56 = exp2(r23)
			r23 = (r27 * r30)
			r57 = fma(r50, r2, r22)
			r22 = (r27 * r36)
			r27 = (r3 >= 0.23999999463558197)
			r58 = (r27 and 1.0 or 0.0)
			r27 = fma(r33, r55, r53)
			r33 = (r47 * 1)
			r47 = fma(r50, r6, r23)
			r23 = fma(r51, r5, r57)
			r57 = fma(r50, r8, r22)
			r22 = (0.0 - r58)
			r50 = fma(r37, r22, r37)
			r37 = (r41 * 0)
			r41 = (r3 >= 0.46000000834465027)
			r22 = (r41 and 1.0 or 0.0)
			r41 = fma(r51, r7, r47)
			r47 = (0.0 + r23)
			r23 = fma(r51, r9, r57)
			r51 = r47
			r57 = fma(r56, (-19.999995231629555), 19.999995231629555)
			r56 = fma(r24, r50, r25)
			r25 = A.ScaleAttr[2]
			r24 = fma(r34, r50, r48)
			r34 = (0.0 + r41)
			r41 = (r47 * r47)
			r47 = (r31 * r29)
			r48 = (0.0 + r23)
			r23 = fma(r35, r50, r27)
			r50 = (r29 * r49)
			r29 = A.ScaleAttr[3]
			r35 = r34
			r27 = r48
			r53 = fma(r34, r34, r41)
			r41 = fma(r47, (-2.0), r31)
			r31 = (0.0 - r22)
			r47 = fma(r58, r31, r58)
			r58 = (r1 * r37)
			r31 = fma(r50, (-2.0), r49)
			r50 = A.ScaleAttr[4]
			r49 = (r37 * r52)
			r37 = fma(r48, r48, r53)
			r53 = A.LocalPosAttr[1]
			r48 = A.LocalPosAttr[2]
			r34 = A.LocalPosAttr[3]
			r55 = fma(r44, r47, r56)
			r44 = sqrt(r37)
			r37 = fma(r46, r47, r23)
			r46 = (r3 >= 1)
			r3 = (r46 and 1.0 or 0.0)
			r46 = fma(r45, r47, r24)
			r45 = (r54 * r33)
			r47 = (r33 * r32)
			r33 = (r21 + (-0.5))
			r21 = fma(r49, (-2.0), r52)
			r52 = (0.0 - r3)
			r49 = fma(r22, r52, r22)
			r52 = fma(r58, (-2.0), r1)
			r58 = fma(r45, (-2.0), r54)
			r45 = fma(r47, (-2.0), r32)
			r32 = fma(r33, 0, r31)
			r33 = (r4 + (-0.5))
			r4 = (r44 < 0.0010000000474974513)
			r44 = fma(r40, r49, r55)
			r40 = fma(r42, r49, r46)
			r42 = (r13 + (-0.5))
			if r4 then
				r4 = (r38 * r36)
				r13 = (r38 * r30)
				r46 = (r38 * r26)
				r55 = fma(r28, r8, r4)
				r4 = fma(r28, r6, r13)
				r13 = fma(r28, r2, r46)
				r46 = fma(r39, r9, r55)
				r55 = fma(r39, r7, r4)
				r4 = fma(r39, r5, r13)
				r13 = (0.0 + r46)
				r46 = (0.0 + r55)
				r55 = (0.0 + r4)
				r51 = r55
				r35 = r46
				r27 = r13
			end
			r13 = (r51 * r51)
			r46 = fma(r33, 0, r21)
			r21 = (r11 * r35)
			r33 = (r27 * r10)
			r55 = fma(r38, r50, r53)
			r38 = fma(r28, r50, r48)
			r48 = fma(r35, r35, r13)
			r13 = fma(r39, r50, r34)
			r34 = fma(r42, 6.2831854820251465, r45)
			r42 = (r33 == r21)
			r33 = (r55 * r30)
			r30 = (r55 * r26)
			r26 = fma(r27, r27, r48)
			r48 = fma(r41, r57, r32)
			r32 = rsq(r26)
			r26 = fma(r52, r57, r46)
			r46 = fma(r38, r6, r33)
			r33 = fma(r3, 1.1499999761581421, r40)
			r40 = fma(r58, r57, r34)
			r34 = fma(r3, 1.7100000381469727, r44)
			r44 = (r55 * r36)
			r55 = A.EmtMat0Attr[4]
			if r42 then
				r36 = fma(r15, 0.0010000000474974513, r11)
				r18 = r36
			end
			if r42 then
				r36 = fma(r20, 0.0010000000474974513, r14)
				r16 = r36
			end
			if r42 then
				r42 = fma(r12, 0.0010000000474974513, r10)
				r17 = r42
			end
			r42 = (r33 * r25)
			r33 = (r32 * r35)
			r35 = cos(r26)
			r25 = (r32 * r27)
			r27 = sin(r26)
			r26 = (r32 * r51)
			r32 = (r19 * r34)
			K[14] = (r42 * D[3][3])
			r42 = sin(r40)
			r19 = (0.0 - r18)
			r34 = (r33 * r19)
			r19 = (0.0 - r16)
			r51 = (r25 * r19)
			r19 = (0.0 - r17)
			r10 = (r26 * r19)
			r19 = fma(r38, r8, r44)
			K[9] = (r32 * D[3][2])
			r32 = fma(r43, r49, r37)
			r49 = (0.0 - r17)
			r17 = (0.0 - r34)
			r34 = fma(r25, r49, r17)
			r17 = cos(r48)
			r49 = (0.0 - r18)
			r18 = (0.0 - r51)
			r51 = fma(r26, r49, r18)
			r49 = cos(r40)
			r40 = fma(r38, r2, r30)
			r30 = sin(r48)
			r48 = (0.0 - r16)
			r16 = (0.0 - r10)
			r10 = fma(r33, r48, r16)
			r48 = fma(r3, 1.7100000381469727, r32)
			r32 = (r34 * r34)
			r3 = (r27 * r42)
			r16 = (r42 * r35)
			r38 = fma(r13, r7, r46)
			r46 = (r48 * r29)
			r29 = fma(r51, r51, r32)
			r32 = (r35 * r17)
			r48 = (r49 * r27)
			r7 = (r27 * r17)
			r27 = (r49 * r35)
			r35 = (r49 * r17)
			r49 = fma(r10, r10, r29)
			r29 = (r32 * r26)
			r2 = rsq(r49)
			r49 = fma(r13, r5, r40)
			r5 = (r32 * r33)
			r40 = fma(r30, r27, r3)
			r18 = (r42 * r17)
			r17 = (0.0 - r48)
			r42 = fma(r30, r16, r17)
			K[7] = (r46 * D[3][4])
			r46 = fma(r30, r3, r27)
			r3 = (0.0 - r16)
			r16 = fma(r30, r48, r3)
			r3 = (r40 * r26)
			r48 = (r40 * r33)
			r27 = (r40 * r25)
			r40 = (r42 * r26)
			r17 = (r34 * r2)
			r34 = (r10 * r2)
			r10 = (r51 * r2)
			r2 = A.EmtMat1Attr[4]
			r51 = (r32 * r25)
			K[13] = (r49 + r55)
			r49 = (0.0 - r17)
			r55 = fma(r30, r49, r29)
			r49 = (r33 * r34)
			r29 = (0.0 - r10)
			r32 = fma(r30, r29, r5)
			r29 = (r25 * r17)
			r5 = fma(r35, r17, r3)
			r3 = fma(r18, r17, r40)
			r40 = (0.0 - r34)
			r37 = fma(r30, r40, r51)
			r51 = (0.0 - r49)
			r49 = fma(r25, r10, r51)
			r51 = fma(r35, r10, r48)
			r48 = (0.0 - r29)
			r29 = fma(r26, r34, r48)
			r48 = (r26 * r10)
			r26 = fma(r35, r34, r27)
			r27 = A.EmtMat2Attr[4]
			r35 = (r42 * r33)
			K[19] = fma(r7, r49, r55)
			r55 = (r42 * r25)
			K[20] = fma(r7, r29, r32)
			r32 = (0.0 - r48)
			r48 = fma(r33, r17, r32)
			K[17] = fma(r16, r49, r5)
			r5 = fma(r18, r10, r35)
			K[21] = fma(r46, r49, r3)
			K[15] = fma(r16, r29, r51)
			K[16] = fma(r7, r48, r37)
			r37 = fma(r18, r34, r55)
			K[18] = fma(r16, r48, r26)
			K[12] = fma(r46, r29, r5)
			r29 = fma(r13, r9, r19)
			K[11] = fma(r46, r48, r37)
			K[10] = (r38 + r2)
			K[8] = (r29 + r27)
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[9] * r8)
			r8 = (K[14] * r5)
			r5 = (K[7] * r7)
			r7 = (r8 * K[19])
			r9 = (r8 * K[20])
			r10 = fma(r6, K[17], r7)
			r7 = (r8 * K[16])
			r8 = fma(r6, K[15], r9)
			r9 = fma(r5, K[21], r10)
			r10 = fma(r6, K[18], r7)
			r6 = fma(r5, K[12], r8)
			r8 = (K[13] + r9)
			r9 = fma(r5, K[11], r10)
			r5 = (K[10] + r6)
			r6 = (0.0 + r8)
			r8 = (K[8] + r9)
			r9 = (0.0 + r5)
			r5 = (r6 * W[0][1])
			r10 = (r6 * W[1][1])
			r7 = (0.0 + r8)
			r8 = (r6 * W[2][1])
			r11 = (r6 * W[8][1])
			r12 = fma(r9, W[0][2], r5)
			r5 = fma(r9, W[1][2], r10)
			r10 = (r6 * W[3][1])
			r13 = fma(r9, W[2][2], r8)
			r8 = fma(r9, W[8][2], r11)
			r11 = fma(r7, W[0][3], r12)
			r12 = fma(r7, W[1][3], r5)
			r5 = fma(r9, W[3][2], r10)
			r10 = fma(r7, W[2][3], r13)
			r13 = fma(r7, W[8][3], r8)
			r8 = (r11 + W[0][4])
			r11 = (r12 + W[1][4])
			r12 = fma(r7, W[3][3], r5)
			r5 = (r10 + W[2][4])
			r10 = (r8 * W[7][1])
			r14 = (r8 * W[6][1])
			r8 = (r12 + W[3][4])
			r12 = (r5 + 0)
			r5 = fma(r11, W[7][2], r10)
			r10 = fma(r11, W[6][2], r14)
			r14 = (r6 * W[11][1])
			r11 = (r6 * W[9][1])
			r6 = fma(r12, W[7][3], r5)
			r5 = fma(r12, W[6][3], r10)
			r12 = fma(r9, W[11][2], r14)
			r14 = fma(r9, W[9][2], r11)
			r9 = fma(r8, W[7][4], r6)
			r6 = fma(r8, W[6][4], r5)
			r5 = (1.0 / r9)
			r9 = fma(r7, W[11][3], r12)
			r12 = fma(r7, W[9][3], r14)
			r7 = (r9 + W[11][4])
			r9 = (r12 + W[9][4])
			r12 = (r13 + W[8][4])
			r13 = (r6 * r5)
			r5 = (r13 * r7)
			r4 = r12
			r3 = r9
			r1 = r5
			r2 = r7
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

