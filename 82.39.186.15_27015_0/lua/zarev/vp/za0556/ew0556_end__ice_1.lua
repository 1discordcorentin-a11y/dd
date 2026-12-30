-- oink.industries
-- lua source: lua/zarev/vp/za0556/ew0556_end__ice_1.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48, r49, r50, r51, r52, r53, r54, r55, r56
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
			r4 = A.EmtMat0Attr[1]
			r2 = A.EmtMat0Attr[2]
			r5 = A.EmtMat0Attr[3]
			r6 = A.EmtMat1Attr[1]
			r7 = A.EmtMat1Attr[2]
			r8 = A.EmtMat1Attr[3]
			r9 = A.EmtMat2Attr[1]
			r10 = A.EmtMat2Attr[2]
			r11 = A.EmtMat2Attr[3]
			r12 = A.RandomAttr[1]
			r13 = (r2 * r2)
			r14 = (r4 * r4)
			r15 = (r5 * r5)
			r16 = fma(r7, r7, r13)
			r13 = fma(r6, r6, r14)
			r14 = fma(r8, r8, r15)
			r15 = fma(r10, r10, r16)
			r16 = fma(r9, r9, r13)
			r13 = sqrt(r15)
			r17 = fma(r11, r11, r14)
			r14 = sqrt(r16)
			r18 = mn(0.0, r12)
			r19 = sqrt(r17)
			r20 = (r18 + (-0.0))
			r18 = clamp(r20, 0.0, 1.0)
			r20 = (r13 > 0.0)
			r21 = (r14 > 0.0)
			r14 = A.ScaleAttr[1]
			r22 = (r19 > 0.0)
			r23 = r16
			r24 = r13
			r13 = r17
			r25 = r19
			r19 = r14
			if r20 then
				r26 = rsq(r15)
				r15 = r26
			else
				r15 = 0
			end
			r26 = r15
			if (not r20) then
				r26 = 0
			end
			r15 = r26
			if r21 then
				r27 = rsq(r16)
				r23 = r27
			end
			if r22 then
				r27 = rsq(r17)
				r24 = r27
			end
			if (not r22) then
				r13 = 0
			end
			r27 = r13
			if (not r22) then
				r25 = 0
			end
			r13 = (r18 + r14)
			r14 = r25
			if r20 then
				r25 = (r26 * r2)
				r18 = r25
			else
				r18 = 0
			end
			if r20 then
				r25 = (r26 * r7)
				r17 = r25
			else
				r17 = 0
			end
			if r21 then
				r25 = (r23 * r4)
				r16 = r25
			else
				r16 = 0
			end
			if r21 then
				r25 = (r23 * r6)
				r28 = r25
			else
				r28 = 0
			end
			if r21 then
				r21 = (r23 * r9)
				r23 = r21
			else
				r23 = 0
			end
			if r20 then
				r20 = (r26 * r10)
				r15 = r20
			end
			if r22 then
				r20 = (r24 * r5)
				r19 = r20
			end
			r20 = r19
			if r22 then
				r19 = (r24 * r8)
				r14 = r19
			end
			if r22 then
				r19 = (r24 * r11)
				r27 = r19
			end
			if (not r22) then
				r20 = 0
			end
			r22 = (1.0 / r3)
			r3 = (r1 * r22)
			r22 = A.RandomAttr[2]
			r19 = A.RandomAttr[3]
			r24 = (r12 + r22)
			r26 = (r22 + r19)
			r21 = (r12 + r19)
			r25 = fma(r24, 0.5, (-0.5))
			r24 = fma(r26, 0.5, (-0.5))
			r26 = fma(r21, 0.5, (-0.5))
			r21 = (r12 * 2.0)
			r29 = floor(r21)
			r21 = (r29 < 0.0)
			r30 = (r21 and 1.0 or 0.0)
			r21 = (r3 + (-0.12999999523162842))
			r31 = (r29 > 0.0)
			r29 = (r31 and 1.0 or 0.0)
			r31 = fma(0, r21, 0.9943699836730957)
			r32 = (0.0 - r30)
			r30 = (r32 + r29)
			r29 = (r3 + (-0.31000000238418579))
			r32 = (r22 * 2.0)
			r33 = floor(r32)
			r32 = fma(0, r21, 0.9943699836730957)
			r34 = fma(0, r21, 0.9943699836730957)
			r21 = fma((-0.58703577556294462), r29, 0.9943699836730957)
			r35 = fma((-0.58703577556294462), r29, 0.9943699836730957)
			r36 = fma((-0.58703577556294462), r29, 0.9943699836730957)
			r29 = (r19 * 2.0)
			r37 = floor(r29)
			r29 = (r3 + (-0.5899999737739563))
			r38 = (r3 + (-0.9100000262260437))
			r39 = (r33 < 0.0)
			r40 = (r39 and 1.0 or 0.0)
			r39 = (r24 * 0.087266460061073303)
			r24 = (r33 > 0.0)
			r33 = (r24 and 1.0 or 0.0)
			r24 = (r26 * 0.087266460061073303)
			r26 = fma((-1.1111110007321436), r29, 0.82999998331069946)
			r41 = fma((-1.1111110007321436), r29, 0.82999998331069946)
			r42 = fma((-1.1111110007321436), r29, 0.82999998331069946)
			r29 = fma((-3.8888899558859276), r38, 0.34999999403953552)
			r43 = (r37 < 0.0)
			r44 = (r43 and 1.0 or 0.0)
			r43 = (0.0 - r40)
			r40 = (r43 + r33)
			r43 = (r37 > 0.0)
			r37 = (r43 and 1.0 or 0.0)
			r43 = fma((-3.8888899558859276), r38, 0.34999999403953552)
			r33 = fma((-3.8888899558859276), r38, 0.34999999403953552)
			r38 = (r3 + 0)
			r45 = (r25 * 0.087266460061073303)
			r25 = fma(r39, 2.0, 0.17453292012214661)
			r39 = (0.0 - r44)
			r44 = (r39 + r37)
			r39 = fma(r24, 2.0, 0.17453292012214661)
			r24 = fma(r38, 0, 0.9943699836730957)
			r37 = fma(r38, 0, 0.9943699836730957)
			r46 = fma(r38, 0, 0.9943699836730957)
			r38 = fma(r45, 2.0, 0.17453292012214661)
			r45 = (r3 + (-0.76999998092651367))
			r47 = (r3 >= 0)
			r48 = (r47 and 1.0 or 0.0)
			r47 = (r1 * (-0.014499555797527194))
			r49 = fma((-1.9999993613790126), r45, 0.62999999523162842)
			r50 = fma((-1.9999993613790126), r45, 0.62999999523162842)
			r51 = fma((-1.9999993613790126), r45, 0.62999999523162842)
			r45 = fma(r48, (-0.9943699836730957), 0.9943699836730957)
			r52 = exp2(r47)
			r47 = (r3 >= 0.12999999523162842)
			r53 = (r47 and 1.0 or 0.0)
			r47 = fma(r48, (-0.9943699836730957), 0.9943699836730957)
			r54 = fma(r48, (-0.9943699836730957), 0.9943699836730957)
			r55 = (0.0 - r53)
			r56 = fma(r48, r55, r48)
			r48 = (r3 >= 0.31000000238418579)
			r55 = (r48 and 1.0 or 0.0)
			r48 = fma(r24, r56, r47)
			r24 = fma(r37, r56, r54)
			r37 = fma(r46, r56, r45)
			r45 = A.InitRotateAttr[1]
			r46 = A.InitRotateAttr[2]
			r56 = A.InitRotateAttr[3]
			r54 = fma(r52, (-100.00009536752259), 100.00009536752259)
			r52 = (0.0 - r55)
			r47 = fma(r53, r52, r53)
			r52 = (r40 * 1)
			r40 = (r3 >= 0.5899999737739563)
			r53 = (r40 and 1.0 or 0.0)
			r40 = (r44 * 1)
			r44 = (r30 * 1)
			r30 = fma(r31, r47, r48)
			r31 = fma(r32, r47, r24)
			r24 = (0.0 - r53)
			r32 = fma(r55, r24, r55)
			r24 = fma(r34, r47, r37)
			r34 = fma(r21, r32, r30)
			r21 = (r38 * r52)
			r30 = fma(r35, r32, r31)
			r35 = fma(r36, r32, r24)
			r36 = fma(r21, (-2.0), r38)
			r21 = A.LocalVecAttr[1]
			r38 = A.LocalVecAttr[2]
			r32 = A.LocalVecAttr[3]
			r24 = (r1 + D[2][4])
			r31 = (r25 * r40)
			r47 = (r52 * r45)
			r52 = (r39 * r44)
			r37 = (r40 * r46)
			r40 = (r44 * r56)
			r44 = fma(r31, (-2.0), r25)
			r25 = fma(r47, (-2.0), r45)
			r47 = fma(r52, (-2.0), r39)
			r39 = (r3 >= 0.76999998092651367)
			r52 = (r39 and 1.0 or 0.0)
			r39 = fma(r37, (-2.0), r46)
			r46 = fma(r40, (-2.0), r56)
			r56 = (0.0 - r52)
			r40 = fma(r53, r56, r53)
			r53 = (r24 * (-0.074000599547213899))
			r56 = exp2(r53)
			r53 = fma((-19.495720694526682), r56, 19.495720694526682)
			r56 = (0.0 - r53)
			r53 = (r24 + r56)
			r56 = (r53 * 19.999995231629555)
			r53 = (r56 * 0.008500000461935997)
			r56 = (r53 * 0)
			r37 = (r53 * (-1))
			r45 = (r53 * 0)
			r53 = (r37 * r17)
			r31 = (r37 * r14)
			r55 = (r37 * r28)
			r37 = fma(r26, r40, r34)
			r34 = fma(r41, r40, r30)
			r30 = fma(r56, r18, r53)
			r53 = fma(r56, r20, r31)
			r31 = fma(r56, r16, r55)
			r56 = (r24 * (-0.074000599547213899))
			r24 = exp2(r56)
			r56 = fma(r24, (-19.999995231629555), 19.999995231629555)
			r24 = (r1 * (-0.074000599547213899))
			r55 = exp2(r24)
			r24 = fma((-19.495720694526682), r55, 19.495720694526682)
			r55 = (0.0 - r24)
			r24 = (r1 + r55)
			r55 = (r24 * 19.999995231629555)
			r24 = (r55 * 0.008500000461935997)
			r55 = (r24 * 0)
			r41 = (r24 * (-1))
			r26 = (r24 * 0)
			r24 = (r41 * r28)
			r28 = (r41 * r17)
			r48 = (r41 * r14)
			r41 = fma(r45, r15, r30)
			r30 = fma(r45, r23, r31)
			r31 = fma(r45, r27, r53)
			r45 = fma(r55, r16, r24)
			r24 = fma(r55, r18, r28)
			r28 = fma(r55, r20, r48)
			r48 = (r1 < 0.0010000000474974513)
			r55 = fma(r56, r21, r30)
			r30 = fma(r56, r38, r41)
			r41 = fma(r26, r23, r45)
			r45 = fma(r26, r15, r24)
			r24 = fma(r26, r27, r28)
			r28 = fma(r56, r32, r31)
			r31 = (r1 * (-0.074000599547213899))
			r1 = exp2(r31)
			r31 = fma(r1, (-19.999995231629555), 19.999995231629555)
			r1 = fma(r31, r38, r45)
			r45 = fma(r31, r32, r24)
			r24 = fma(r31, r21, r41)
			r41 = r24
			r24 = r1
			r1 = r45
			if r48 then
				r48 = (r21 * r21)
				r45 = fma(r38, r38, r48)
				r48 = fma(r32, r32, r45)
				r45 = rsq(r48)
				r48 = (r45 * r21)
				r21 = (r45 * r38)
				r38 = (r45 * r32)
				r45 = fma(r48, (-0.0010000000474974513), r55)
				r48 = fma(r21, (-0.0010000000474974513), r30)
				r21 = fma(r38, (-0.0010000000474974513), r28)
				r41 = r45
				r24 = r48
				r1 = r21
			end
			r21 = (0.0 - r41)
			r41 = (r55 + r21)
			r21 = (r22 + (-0.5))
			r22 = (r12 + (-0.5))
			r12 = fma(r42, r40, r35)
			r35 = (0.0 - r24)
			r24 = (r30 + r35)
			r35 = (r41 * r4)
			r40 = (r19 + (-0.5))
			r19 = fma(r21, 6.2831854820251465, r39)
			r21 = fma(r22, 6.2831854820251465, r25)
			r22 = (r41 * r6)
			r25 = (0.0 - r1)
			r1 = (r28 + r25)
			r25 = fma(r24, r2, r35)
			r35 = fma(r40, 6.2831854820251465, r46)
			r40 = (r41 * r9)
			r41 = fma(r24, r7, r22)
			r22 = fma(r1, r5, r25)
			r25 = (r3 >= 0.9100000262260437)
			r46 = (r25 and 1.0 or 0.0)
			r25 = fma(r24, r10, r40)
			r24 = fma(r1, r8, r41)
			r41 = (0.0 + r22)
			r22 = (0.0 - r46)
			r40 = fma(r52, r22, r52)
			r22 = fma(r44, r54, r19)
			r19 = (r3 >= 1)
			r3 = (r19 and 1.0 or 0.0)
			r19 = (0.0 + r24)
			r24 = fma(r1, r11, r25)
			r25 = (r41 * r41)
			r1 = fma(r51, r40, r12)
			r12 = fma(r49, r40, r37)
			r37 = A.ScaleAttr[4]
			r49 = fma(r50, r40, r34)
			r50 = A.LocalPosAttr[1]
			r34 = A.LocalPosAttr[2]
			r40 = A.LocalPosAttr[3]
			r51 = (0.0 + r24)
			r24 = fma(r19, r19, r25)
			r25 = (0.0 - r3)
			r44 = fma(r46, r25, r46)
			r46 = A.ScaleAttr[2]
			r25 = A.ScaleAttr[3]
			r52 = fma(r51, r51, r24)
			r24 = fma(r36, r54, r21)
			r36 = sqrt(r52)
			r52 = fma(r29, r44, r12)
			r12 = fma(r43, r44, r49)
			r49 = fma(r33, r44, r1)
			r1 = fma(r47, r54, r35)
			r54 = fma(r3, 0, r52)
			r52 = fma(r3, 0, r12)
			r12 = fma(r3, 0, r49)
			r3 = (r36 < 0.0010000000474974513)
			r36 = fma(r30, r37, r34)
			r34 = fma(r55, r37, r50)
			r50 = fma(r28, r37, r40)
			r37 = (r13 * r54)
			r13 = (r52 * r46)
			r46 = r19
			r19 = r51
			r51 = r41
			if r3 then
				r3 = (r55 * r9)
				r41 = (r55 * r6)
				r52 = (r55 * r4)
				r55 = fma(r30, r10, r3)
				r3 = fma(r30, r7, r41)
				r41 = fma(r30, r2, r52)
				r30 = fma(r28, r11, r55)
				r55 = fma(r28, r8, r3)
				r3 = fma(r28, r5, r41)
				r28 = (0.0 + r30)
				r30 = (0.0 + r55)
				r55 = (0.0 + r3)
				r46 = r30
				r19 = r28
				r51 = r55
			end
			r55 = (r46 * r15)
			r28 = cos(r22)
			r30 = (r19 * r17)
			r3 = sin(r22)
			r22 = (r34 * r9)
			r9 = (r51 * r51)
			r41 = (r12 * r25)
			r12 = (r34 * r6)
			r6 = sin(r24)
			r25 = (r34 * r4)
			r34 = cos(r24)
			r24 = (r30 == r55)
			r55 = cos(r1)
			r30 = fma(r46, r46, r9)
			r9 = fma(r36, r10, r22)
			r22 = sin(r1)
			K[21] = (r41 * D[3][4])
			K[8] = (r13 * D[3][3])
			K[17] = (r37 * D[3][2])
			r37 = fma(r19, r19, r30)
			r30 = rsq(r37)
			r37 = (r28 * r6)
			r13 = (r6 * r3)
			r41 = (r6 * r55)
			r6 = r18
			r1 = r17
			r10 = r15
			if r24 then
				r4 = fma(r20, 0.0010000000474974513, r18)
				r6 = r4
			end
			if r24 then
				r4 = fma(r14, 0.0010000000474974513, r17)
				r1 = r4
			end
			r4 = fma(r36, r7, r12)
			if r24 then
				r24 = fma(r27, 0.0010000000474974513, r15)
				r10 = r24
			end
			r24 = fma(r36, r2, r25)
			r25 = (r30 * r46)
			r46 = (r30 * r19)
			r19 = (r30 * r51)
			r51 = (r34 * r3)
			r30 = (0.0 - r10)
			r36 = (r25 * r30)
			r30 = (0.0 - r6)
			r2 = (r46 * r30)
			r30 = (r28 * r34)
			r15 = (r28 * r55)
			r28 = (r34 * r55)
			r34 = (0.0 - r1)
			r27 = (0.0 - r36)
			r36 = fma(r46, r34, r27)
			r27 = (0.0 - r10)
			r10 = (0.0 - r2)
			r2 = fma(r19, r27, r10)
			r27 = (0.0 - r1)
			r1 = (r19 * r27)
			r27 = (0.0 - r51)
			r10 = fma(r22, r37, r27)
			r27 = (r36 * r36)
			r34 = (0.0 - r37)
			r37 = fma(r22, r51, r34)
			r51 = (0.0 - r6)
			r6 = (0.0 - r1)
			r1 = fma(r25, r51, r6)
			r6 = fma(r22, r30, r13)
			r51 = fma(r22, r13, r30)
			r13 = fma(r2, r2, r27)
			r27 = fma(r50, r11, r9)
			r11 = fma(r50, r8, r4)
			r4 = fma(r1, r1, r13)
			r13 = rsq(r4)
			r4 = (r3 * r55)
			r3 = (r28 * r25)
			r55 = (r6 * r46)
			r8 = fma(r50, r5, r24)
			r24 = (r2 * r13)
			r2 = (r36 * r13)
			r36 = (r1 * r13)
			r13 = (r6 * r19)
			r1 = (r28 * r19)
			r5 = (r28 * r46)
			r28 = (r6 * r25)
			r6 = (0.0 - r24)
			r50 = fma(r22, r6, r3)
			r3 = (0.0 - r2)
			r6 = fma(r22, r3, r1)
			r1 = (0.0 - r36)
			r3 = fma(r22, r1, r5)
			r22 = fma(r15, r2, r13)
			r13 = fma(r15, r36, r55)
			r55 = fma(r15, r24, r28)
			r15 = (r25 * r36)
			r28 = (r46 * r2)
			r5 = (r19 * r24)
			r1 = (r37 * r19)
			r9 = (r37 * r25)
			r30 = (r37 * r46)
			r37 = (0.0 - r15)
			r15 = fma(r46, r24, r37)
			r46 = (0.0 - r28)
			r28 = fma(r19, r36, r46)
			r19 = (0.0 - r5)
			r5 = fma(r25, r2, r19)
			r19 = fma(r4, r2, r1)
			r1 = fma(r4, r24, r9)
			r24 = fma(r4, r36, r30)
			K[12] = fma(r10, r15, r22)
			r22 = A.EmtMat0Attr[4]
			K[19] = fma(r41, r15, r6)
			K[15] = fma(r41, r28, r50)
			K[18] = fma(r41, r5, r3)
			r41 = A.EmtMat1Attr[4]
			K[16] = fma(r10, r28, r55)
			K[14] = fma(r51, r28, r1)
			K[7] = fma(r51, r15, r19)
			K[11] = fma(r51, r5, r24)
			r51 = A.EmtMat2Attr[4]
			K[20] = fma(r10, r5, r13)
			K[13] = (r8 + r22)
			K[10] = (r11 + r41)
			K[9] = (r27 + r51)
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[21] * r7)
			r7 = (K[8] * r8)
			r8 = (K[17] * r6)
			r6 = (r7 * K[19])
			r9 = (r7 * K[15])
			r10 = (r7 * K[18])
			r7 = fma(r8, K[12], r6)
			r6 = fma(r8, K[16], r9)
			r9 = fma(r8, K[20], r10)
			r10 = fma(r5, K[7], r7)
			r7 = fma(r5, K[14], r6)
			r6 = fma(r5, K[11], r9)
			r5 = (K[13] + r10)
			r10 = (K[10] + r7)
			r7 = (0.0 + r5)
			r5 = (K[9] + r6)
			r6 = (0.0 + r10)
			r10 = (r7 * W[0][1])
			r9 = (r7 * W[1][1])
			r8 = (0.0 + r5)
			r5 = fma(r6, W[0][2], r10)
			r10 = (r7 * W[2][1])
			r11 = fma(r6, W[1][2], r9)
			r9 = fma(r8, W[0][3], r5)
			r5 = fma(r6, W[2][2], r10)
			r10 = fma(r8, W[1][3], r11)
			r11 = (r9 + W[0][4])
			r9 = fma(r8, W[2][3], r5)
			r5 = (r10 + W[1][4])
			r10 = (r9 + W[2][4])
			r9 = (r7 * W[3][1])
			r12 = (r11 * W[6][1])
			r13 = (r11 * W[7][1])
			r11 = fma(r6, W[3][2], r9)
			r9 = fma(r5, W[6][2], r12)
			r12 = fma(r5, W[7][2], r13)
			r13 = fma(r8, W[3][3], r11)
			r11 = (r10 + 0)
			r10 = (r7 * W[9][1])
			r5 = (r13 + W[3][4])
			r13 = fma(r11, W[7][3], r12)
			r12 = (r7 * W[11][1])
			r14 = fma(r6, W[9][2], r10)
			r10 = fma(r5, W[7][4], r13)
			r13 = (1.0 / r10)
			r10 = (r7 * W[8][1])
			r7 = fma(r11, W[6][3], r9)
			r11 = fma(r6, W[11][2], r12)
			r12 = fma(r6, W[8][2], r10)
			r6 = fma(r5, W[6][4], r7)
			r7 = fma(r8, W[11][3], r11)
			r11 = fma(r8, W[9][3], r14)
			r14 = fma(r8, W[8][3], r12)
			r12 = (r6 * r13)
			r13 = (r7 + W[11][4])
			r3 = r13
			r7 = (r11 + W[9][4])
			r11 = (r14 + W[8][4])
			r14 = (r12 * r13)
			r2 = r11
			r4 = r7
			r1 = r14
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

