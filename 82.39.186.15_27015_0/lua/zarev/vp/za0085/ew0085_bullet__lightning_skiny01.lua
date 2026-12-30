-- oink.industries
-- lua source: lua/zarev/vp/za0085/ew0085_bullet__lightning_skiny01.lua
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
			r4 = A.EmtMat0Attr[3]
			r2 = A.EmtMat0Attr[2]
			r5 = A.EmtMat1Attr[3]
			r6 = A.EmtMat1Attr[2]
			r7 = A.EmtMat2Attr[3]
			r8 = A.EmtMat2Attr[2]
			r9 = (r4 * r4)
			r10 = A.RandomAttr[1]
			r11 = (r2 * r2)
			r12 = A.ScaleAttr[1]
			r13 = fma(r5, r5, r9)
			r9 = fma(r6, r6, r11)
			r11 = fma(r7, r7, r13)
			r13 = sqrt(r11)
			r14 = fma(r8, r8, r9)
			r9 = sqrt(r14)
			r15 = mn(0.0, r10)
			r16 = (r15 + (-0.0))
			r15 = clamp(r16, 0.0, 1.0)
			r16 = (r13 > 0.0)
			r17 = (r9 > 0.0)
			r9 = (r15 + r12)
			r15 = r13
			if r16 then
				r13 = rsq(r11)
				r11 = r13
			else
				r11 = 0
			end
			r13 = r11
			if r17 then
				r11 = rsq(r14)
				r15 = r11
			end
			if (not r16) then
				r13 = 0
			end
			r11 = r13
			if r16 then
				r14 = (r13 * r7)
				r12 = r14
			else
				r12 = 0
			end
			if r16 then
				r14 = (r13 * r5)
				r18 = r14
			else
				r18 = 0
			end
			if r16 then
				r16 = (r13 * r4)
				r11 = r16
			end
			if r17 then
				r16 = (r15 * r8)
				r13 = r16
			else
				r13 = 0
			end
			r16 = r13
			if r17 then
				r14 = (r15 * r6)
				r19 = r14
			else
				r19 = 0
			end
			r14 = r19
			if r17 then
				r17 = (r15 * r2)
				r15 = r17
			else
				r15 = 0
			end
			r17 = r15
			r20 = (1.0 / r3)
			r3 = (r1 * r20)
			r20 = A.RandomAttr[2]
			r21 = (r10 * 2.0)
			r22 = A.RandomAttr[3]
			r23 = floor(r21)
			r21 = (r10 + r20)
			r24 = (r20 + r22)
			r25 = (r10 + r22)
			r26 = fma(r21, 0.5, (-0.5))
			r21 = (r22 * 2.0)
			r27 = floor(r21)
			r21 = fma(r24, 0.5, (-0.5))
			r24 = fma(r25, 0.5, (-0.5))
			r25 = (r23 < 0.0)
			r28 = (r25 and 1.0 or 0.0)
			r25 = (r20 * 2.0)
			r29 = (r23 > 0.0)
			r23 = (r29 and 1.0 or 0.0)
			r29 = floor(r25)
			r25 = (r3 + 0)
			r30 = A.EmtMat0Attr[1]
			r31 = (0.0 - r28)
			r28 = (r31 + r23)
			r23 = fma(r25, (-0.43750033760444085), 1.8799999952316284)
			r31 = fma(r25, 0.75000004656612984, 1)
			r32 = fma(r25, (-0.43750033760444085), 1.8799999952316284)
			r25 = A.LocalVecAttr[1]
			r33 = A.LocalVecAttr[2]
			r34 = A.LocalVecAttr[3]
			r35 = (r1 + D[2][4])
			r36 = (r3 + (-0.15999999642372131))
			r37 = (r3 + (-0.34000000357627869))
			r38 = (r29 < 0.0)
			r39 = (r38 and 1.0 or 0.0)
			r38 = (r1 < 0.0010000000474974513)
			r40 = fma((-1.0555551692291696), r36, 1.809999942779541)
			r41 = fma(0.050389102417001362, r36, 1.1200000047683716)
			r42 = fma((-1.0555551692291696), r36, 1.809999942779541)
			r36 = (r29 > 0.0)
			r29 = (r36 and 1.0 or 0.0)
			r36 = (r27 < 0.0)
			r43 = (r36 and 1.0 or 0.0)
			r36 = fma(r37, (-1.5151515233615214), 1.6200000047683716)
			r44 = (r27 > 0.0)
			r27 = (r44 and 1.0 or 0.0)
			r44 = fma(r37, 0.03171201925410657, 1.1290700435638428)
			r45 = fma(r37, (-1.5151515233615214), 1.6200000047683716)
			r37 = (0.0 - r39)
			r39 = (r37 + r29)
			r37 = (0.0 - r43)
			r43 = (r37 + r27)
			r37 = (r35 * (-3.3219280733895316))
			r27 = exp2(r37)
			r37 = fma((-0.43429447842558044), r27, 0.43429447842558044)
			r27 = (0.0 - r37)
			r37 = (r35 + r27)
			r27 = (r37 * 1.1111111129507607)
			r37 = (r27 * 0)
			r27 = (r37 * 0)
			r29 = (r37 * (-1))
			r46 = (r37 * 0)
			r37 = (r35 * (-3.3219280733895316))
			r35 = exp2(r37)
			r37 = fma(r35, (-1.1111111129507607), 1.1111111129507607)
			r35 = fma(r37, r25, r27)
			r27 = fma(r37, r33, r29)
			r29 = fma(r37, r34, r46)
			r37 = (r1 * (-3.3219280733895316))
			r46 = exp2(r37)
			r37 = fma((-0.43429447842558044), r46, 0.43429447842558044)
			r46 = (0.0 - r37)
			r37 = (r1 + r46)
			r46 = (r37 * 1.1111111129507607)
			r37 = (r46 * 0)
			r46 = (r37 * 0)
			r47 = (r37 * (-1))
			r48 = (r37 * 0)
			r37 = (r1 * (-3.3219280733895316))
			r49 = exp2(r37)
			r37 = fma(r49, (-1.1111111129507607), 1.1111111129507607)
			r49 = fma(r37, r33, r47)
			r47 = fma(r37, r34, r48)
			r48 = fma(r37, r25, r46)
			r46 = r48
			r48 = r49
			r49 = r47
			if r38 then
				r38 = (r25 * r25)
				r47 = fma(r33, r33, r38)
				r38 = fma(r34, r34, r47)
				r47 = rsq(r38)
				r38 = (r47 * r25)
				r25 = (r47 * r33)
				r33 = (r47 * r34)
				r47 = fma(r38, (-0.0010000000474974513), r35)
				r38 = fma(r25, (-0.0010000000474974513), r27)
				r25 = fma(r33, (-0.0010000000474974513), r29)
				r46 = r47
				r48 = r38
				r49 = r25
			end
			r25 = A.EmtMat1Attr[1]
			r38 = (r21 * 0)
			r21 = (0.0 - r46)
			r46 = (r35 + r21)
			r21 = A.EmtMat2Attr[1]
			r47 = (r3 >= 0)
			r33 = (r47 and 1.0 or 0.0)
			r47 = fma(r38, 2.0, 0.052359879016876221)
			r38 = (0.0 - r48)
			r48 = (r27 + r38)
			r38 = (r46 * r30)
			r34 = (0.0 - r49)
			r49 = (r29 + r34)
			r34 = (r3 >= 0.15999999642372131)
			r37 = (r34 and 1.0 or 0.0)
			r34 = (r26 * 0)
			r26 = (r24 * 0)
			r24 = fma(r48, r2, r38)
			r38 = (r1 * (-0.074000599547213899))
			r1 = fma(r33, (-1.8799999952316284), 1.8799999952316284)
			r50 = fma(r33, (-1), 1)
			r51 = fma(r33, (-1.8799999952316284), 1.8799999952316284)
			r52 = (0.0 - r37)
			r53 = fma(r33, r52, r33)
			r52 = fma(r49, r4, r24)
			r24 = fma(r34, 2.0, 0)
			r34 = (r46 * r25)
			r33 = fma(r26, 2.0, 0)
			r26 = (r46 * r21)
			r46 = exp2(r38)
			r38 = fma(r48, r6, r34)
			r34 = fma(r23, r53, r1)
			r1 = fma(r31, r53, r50)
			r50 = (0.0 + r52)
			r52 = fma(r32, r53, r51)
			r53 = fma(r48, r8, r26)
			r26 = fma(r49, r5, r38)
			r38 = (r3 >= 0.34000000357627869)
			r48 = (r38 and 1.0 or 0.0)
			r38 = (r43 * 1)
			r43 = A.ScaleAttr[4]
			r51 = (r50 * r50)
			r32 = r50
			r50 = fma(r49, r7, r53)
			r53 = A.InitRotateAttr[1]
			r49 = A.InitRotateAttr[2]
			r31 = A.InitRotateAttr[3]
			r23 = (0.0 + r26)
			r26 = r23
			r54 = fma(r46, (-19.999995231629555), 19.999995231629555)
			r46 = A.ScaleAttr[2]
			r55 = (0.0 - r48)
			r56 = fma(r37, r55, r37)
			r37 = (0.0 + r50)
			r50 = fma(r23, r23, r51)
			r23 = (r39 * 0)
			r39 = A.ScaleAttr[3]
			r51 = (r3 >= 1)
			r3 = (r51 and 1.0 or 0.0)
			r51 = fma(r40, r56, r34)
			r34 = fma(r41, r56, r1)
			r41 = fma(r37, r37, r50)
			r50 = fma(r42, r56, r52)
			r56 = A.LocalPosAttr[1]
			r42 = A.LocalPosAttr[2]
			r52 = A.LocalPosAttr[3]
			r1 = (r28 * 1)
			r28 = sqrt(r41)
			r41 = (0.0 - r3)
			r40 = fma(r48, r41, r48)
			r48 = fma(r36, r40, r51)
			r51 = fma(r45, r40, r50)
			r45 = (r24 * r23)
			r50 = (r47 * r38)
			r36 = (r1 * r31)
			r41 = (r23 * r53)
			r23 = (r38 * r49)
			r38 = (r28 < 0.0010000000474974513)
			r28 = fma(r45, (-2.0), r24)
			r24 = fma(r44, r40, r34)
			r44 = fma(r36, (-2.0), r31)
			r31 = fma(r50, (-2.0), r47)
			r47 = fma(r41, (-2.0), r53)
			r53 = fma(r23, (-2.0), r49)
			r49 = (r10 + (-0.5))
			r10 = (r20 + (-0.5))
			r20 = (r33 * r1)
			r1 = r37
			if r38 then
				r38 = (r35 * r21)
				r37 = (r35 * r25)
				r23 = (r35 * r30)
				r41 = fma(r27, r8, r38)
				r38 = fma(r27, r6, r37)
				r37 = fma(r27, r2, r23)
				r23 = fma(r29, r7, r41)
				r41 = fma(r29, r5, r38)
				r38 = fma(r29, r4, r37)
				r37 = (0.0 + r23)
				r23 = (0.0 + r41)
				r41 = (0.0 + r38)
				r32 = r41
				r26 = r23
				r1 = r37
			end
			r37 = (r32 * r32)
			r23 = (r13 * r26)
			r41 = (r1 * r19)
			r38 = fma(r49, 0, r47)
			r49 = fma(r3, 1.1499999761581421, r24)
			r24 = fma(r3, 0.62000000476837158, r48)
			r48 = fma(r26, r26, r37)
			r37 = fma(r29, r43, r52)
			r52 = (r22 + (-0.5))
			r22 = (r41 == r23)
			r23 = fma(r20, (-2.0), r33)
			r20 = (r9 * r24)
			r9 = fma(r1, r1, r48)
			r48 = fma(r35, r43, r56)
			r35 = rsq(r9)
			r9 = fma(r52, 0, r44)
			r44 = fma(r10, 6.2831854820251465, r53)
			K[15] = (r20 * D[3][2])
			r20 = fma(r3, 0.62000000476837158, r51)
			r51 = (r49 * r46)
			r49 = fma(r28, r54, r38)
			r38 = fma(r23, r54, r9)
			if r22 then
				r23 = fma(r12, 0.0010000000474974513, r13)
				r16 = r23
			end
			if r22 then
				r23 = fma(r11, 0.0010000000474974513, r15)
				r17 = r23
			end
			if r22 then
				r22 = fma(r18, 0.0010000000474974513, r19)
				r14 = r22
			end
			r22 = fma(r31, r54, r44)
			r31 = (r35 * r26)
			r26 = (r35 * r1)
			r1 = (r35 * r32)
			r32 = (r20 * r39)
			K[18] = (r51 * D[3][3])
			r51 = fma(r27, r43, r42)
			r42 = (0.0 - r16)
			r43 = (r31 * r42)
			r42 = (0.0 - r17)
			r27 = (r26 * r42)
			r42 = (0.0 - r14)
			r20 = (r1 * r42)
			K[9] = (r32 * D[3][4])
			r32 = (0.0 - r14)
			r14 = (0.0 - r43)
			r43 = fma(r26, r32, r14)
			r32 = cos(r22)
			r14 = (0.0 - r16)
			r16 = (0.0 - r27)
			r27 = fma(r1, r14, r16)
			r16 = sin(r22)
			r22 = (0.0 - r17)
			r17 = (0.0 - r20)
			r20 = fma(r31, r22, r17)
			r22 = sin(r49)
			r17 = cos(r49)
			r49 = (r43 * r43)
			r14 = cos(r38)
			r42 = (r48 * r21)
			r21 = sin(r38)
			r38 = (r48 * r25)
			r25 = (r48 * r30)
			r30 = A.EmtMat0Attr[4]
			r48 = fma(r27, r27, r49)
			r49 = fma(r51, r8, r42)
			r8 = fma(r51, r6, r38)
			r6 = fma(r51, r2, r25)
			r2 = A.EmtMat1Attr[4]
			r51 = (r32 * r22)
			r25 = (r32 * r17)
			r38 = fma(r20, r20, r48)
			r48 = (r16 * r17)
			r42 = rsq(r38)
			r38 = (r17 * r14)
			r17 = (r32 * r14)
			r32 = (r22 * r16)
			r39 = (r22 * r14)
			r22 = fma(r37, r4, r6)
			r4 = (0.0 - r48)
			r6 = fma(r21, r51, r4)
			r4 = (0.0 - r51)
			r51 = fma(r21, r48, r4)
			r48 = fma(r37, r5, r8)
			r5 = (r16 * r14)
			r14 = fma(r21, r25, r32)
			r16 = fma(r21, r32, r25)
			r32 = (r38 * r26)
			r25 = (r27 * r42)
			r27 = (r43 * r42)
			r43 = (r38 * r1)
			r8 = (r20 * r42)
			r42 = A.EmtMat2Attr[4]
			K[17] = (r22 + r30)
			r22 = (r14 * r1)
			r30 = (r14 * r31)
			r20 = (r14 * r26)
			r14 = (0.0 - r27)
			r4 = fma(r21, r14, r43)
			r14 = (r31 * r8)
			r43 = (0.0 - r8)
			r35 = fma(r21, r43, r32)
			r32 = (r26 * r27)
			r43 = (r38 * r31)
			r38 = (r51 * r1)
			r44 = fma(r17, r27, r22)
			r22 = (0.0 - r14)
			r14 = fma(r26, r25, r22)
			r22 = fma(r17, r25, r30)
			r30 = (0.0 - r32)
			r32 = fma(r1, r8, r30)
			r30 = (r1 * r25)
			r1 = (0.0 - r25)
			r54 = fma(r21, r1, r43)
			r21 = (r51 * r31)
			K[21] = fma(r39, r14, r4)
			r4 = fma(r5, r27, r38)
			r38 = (r51 * r26)
			r26 = (0.0 - r30)
			r30 = fma(r31, r27, r26)
			K[13] = fma(r6, r14, r44)
			K[12] = fma(r39, r32, r54)
			r54 = fma(r5, r25, r21)
			r25 = fma(r17, r8, r20)
			K[16] = fma(r16, r14, r4)
			K[11] = fma(r39, r30, r35)
			K[10] = fma(r6, r32, r22)
			r22 = fma(r5, r8, r38)
			K[8] = fma(r6, r30, r25)
			K[7] = fma(r16, r32, r54)
			r32 = fma(r37, r7, r49)
			K[20] = fma(r16, r30, r22)
			K[19] = (r48 + r2)
			K[14] = (r32 + r42)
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[15] * r6)
			r6 = (K[18] * r8)
			r8 = (K[9] * r7)
			r7 = (r6 * K[21])
			r9 = (r6 * K[12])
			r10 = fma(r5, K[13], r7)
			r7 = (r6 * K[11])
			r6 = fma(r5, K[10], r9)
			r9 = fma(r8, K[16], r10)
			r10 = fma(r5, K[8], r7)
			r7 = fma(r8, K[7], r6)
			r6 = (K[17] + r9)
			r9 = fma(r8, K[20], r10)
			r10 = (K[19] + r7)
			r7 = (0.0 + r6)
			r6 = (K[14] + r9)
			r9 = (0.0 + r10)
			r10 = (r7 * W[0][1])
			r8 = (r7 * W[1][1])
			r5 = (0.0 + r6)
			r6 = (r7 * W[2][1])
			r11 = (r7 * W[9][1])
			r12 = fma(r9, W[0][2], r10)
			r10 = fma(r9, W[1][2], r8)
			r8 = (r7 * W[3][1])
			r13 = fma(r9, W[2][2], r6)
			r6 = fma(r9, W[9][2], r11)
			r11 = fma(r5, W[0][3], r12)
			r12 = fma(r5, W[1][3], r10)
			r10 = fma(r5, W[2][3], r13)
			r13 = fma(r5, W[9][3], r6)
			r6 = (r11 + W[0][4])
			r11 = (r12 + W[1][4])
			r12 = fma(r9, W[3][2], r8)
			r8 = (r10 + W[2][4])
			r10 = (r13 + W[9][4])
			r13 = (r6 * W[7][1])
			r14 = (r6 * W[6][1])
			r6 = fma(r5, W[3][3], r12)
			r12 = (r8 + (-0.10000000149011612))
			r8 = fma(r11, W[7][2], r13)
			r13 = fma(r11, W[6][2], r14)
			r11 = (r6 + W[3][4])
			r6 = (r7 * W[11][1])
			r14 = (r7 * W[8][1])
			r7 = fma(r12, W[7][3], r8)
			r8 = fma(r12, W[6][3], r13)
			r12 = fma(r9, W[11][2], r6)
			r6 = fma(r9, W[8][2], r14)
			r14 = fma(r11, W[7][4], r7)
			r7 = fma(r11, W[6][4], r8)
			r11 = (1.0 / r14)
			r14 = fma(r5, W[11][3], r12)
			r12 = fma(r5, W[8][3], r6)
			r6 = (r14 + W[11][4])
			r14 = (r12 + W[8][4])
			r12 = (r7 * r11)
			r11 = (r12 * r6)
			r4 = r14
			r3 = r10
			r1 = r11
			r2 = r6
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

