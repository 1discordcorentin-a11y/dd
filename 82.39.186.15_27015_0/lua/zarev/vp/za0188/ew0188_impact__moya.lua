-- oink.industries
-- lua source: lua/zarev/vp/za0188/ew0188_impact__moya.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48, r49, r50, r51, r52, r53, r54, r55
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
			r12 = (r9 > 0.0)
			r9 = A.ScaleAttr[1]
			if r15 then
				r16 = rsq(r11)
				r11 = r16
			else
				r11 = 0
			end
			r16 = r11
			if r12 then
				r11 = rsq(r13)
				r13 = r11
			else
				r13 = 0
			end
			if (not r15) then
				r16 = 0
			end
			r11 = r16
			if r15 then
				r17 = (r16 * r7)
				r18 = r17
			else
				r18 = 0
			end
			if r15 then
				r17 = (r16 * r5)
				r19 = r17
			else
				r19 = 0
			end
			r17 = (r14 + r9)
			if r15 then
				r15 = (r16 * r4)
				r11 = r15
			end
			if r12 then
				r15 = (r13 * r8)
				r16 = r15
			else
				r16 = 0
			end
			r15 = r16
			if r12 then
				r9 = (r13 * r6)
				r14 = r9
			else
				r14 = 0
			end
			r9 = r14
			if r12 then
				r12 = (r13 * r2)
				r13 = r12
			else
				r13 = 0
			end
			r12 = r13
			r20 = (1.0 / r3)
			r3 = (r1 * r20)
			r20 = A.RandomAttr[2]
			r21 = A.RandomAttr[3]
			r22 = (r10 * 2.0)
			r23 = (r10 + r20)
			r24 = (r20 + r21)
			r25 = (r10 + r21)
			r26 = fma(r23, 0.5, (-0.5))
			r23 = fma(r24, 0.5, (-0.5))
			r24 = fma(r25, 0.5, (-0.5))
			r25 = floor(r22)
			r22 = A.EmtMat2Attr[1]
			r27 = (r3 + 0)
			r28 = (r20 * 2.0)
			r29 = (r21 * 2.0)
			r30 = floor(r28)
			r28 = floor(r29)
			r29 = (r25 < 0.0)
			r31 = (r29 and 1.0 or 0.0)
			r29 = A.EmtMat1Attr[1]
			r32 = (r25 > 0.0)
			r25 = (r32 and 1.0 or 0.0)
			r32 = A.EmtMat0Attr[1]
			r33 = fma(r27, 1.6296297768015862, 0.75)
			r34 = fma(r27, 1.6296297768015862, 0.75)
			r35 = A.LocalVecAttr[1]
			r36 = A.LocalVecAttr[2]
			r37 = A.LocalVecAttr[3]
			r38 = (r1 + D[2][4])
			r39 = fma(r27, 1.6296297768015862, 0.75)
			r27 = (0.0 - r31)
			r31 = (r27 + r25)
			r27 = (r3 + (-0.27000001072883606))
			r25 = (r30 < 0.0)
			r40 = (r25 and 1.0 or 0.0)
			r25 = (r3 + (-0.61000001430511475))
			r41 = (r30 > 0.0)
			r30 = (r41 and 1.0 or 0.0)
			r41 = fma(1.0588232097328774, r27, 1.190000057220459)
			r42 = (r28 < 0.0)
			r43 = (r42 and 1.0 or 0.0)
			r42 = fma(1.0588232097328774, r27, 1.190000057220459)
			r44 = (r28 > 0.0)
			r28 = (r44 and 1.0 or 0.0)
			r44 = fma(1.0588232097328774, r27, 1.190000057220459)
			r27 = fma(r25, 0.20512832269161138, 1.5499999523162842)
			r45 = fma(r25, 0.20512832269161138, 1.5499999523162842)
			r46 = fma(r25, 0.20512832269161138, 1.5499999523162842)
			r25 = (0.0 - r40)
			r40 = (r25 + r30)
			r30 = (0.0 - r43)
			r43 = (r30 + r28)
			r28 = (r38 * (-0.23446521317051744))
			r30 = exp2(r28)
			r28 = fma((-6.1531303535027346), r30, 6.1531303535027346)
			r30 = (0.0 - r28)
			r28 = (r38 + r30)
			r30 = (r28 * 6.6666677263049641)
			r28 = (r30 * 0)
			r30 = (r28 * 0)
			r25 = (r28 * (-1))
			r47 = (r28 * 0)
			r28 = (r38 * (-0.23446521317051744))
			r38 = exp2(r28)
			r28 = fma(r38, (-6.6666677263049641), 6.6666677263049641)
			r38 = (r1 < 0.0010000000474974513)
			r48 = fma(r28, r35, r30)
			r30 = fma(r28, r36, r25)
			r25 = fma(r28, r37, r47)
			r47 = (r1 * (-0.23446521317051744))
			r28 = exp2(r47)
			r47 = fma((-6.1531303535027346), r28, 6.1531303535027346)
			r28 = (0.0 - r47)
			r47 = (r1 + r28)
			r28 = (r47 * 6.6666677263049641)
			r47 = (r28 * 0)
			r28 = (r47 * 0)
			r49 = (r47 * (-1))
			r50 = (r47 * 0)
			r47 = (r1 * (-0.23446521317051744))
			r51 = exp2(r47)
			r47 = fma(r51, (-6.6666677263049641), 6.6666677263049641)
			r51 = (r3 >= 0)
			r52 = (r51 and 1.0 or 0.0)
			r51 = (r3 >= 0.27000001072883606)
			r53 = (r51 and 1.0 or 0.0)
			r51 = fma(r47, r36, r49)
			r49 = fma(r47, r37, r50)
			r50 = fma(r47, r35, r28)
			r47 = r50
			r50 = r51
			r51 = r49
			if r38 then
				r38 = (r35 * r35)
				r49 = fma(r36, r36, r38)
				r38 = fma(r37, r37, r49)
				r49 = rsq(r38)
				r38 = (r49 * r35)
				r35 = (r49 * r36)
				r36 = (r49 * r37)
				r49 = fma(r38, (-0.0010000000474974513), r48)
				r38 = fma(r35, (-0.0010000000474974513), r30)
				r35 = fma(r36, (-0.0010000000474974513), r25)
				r47 = r49
				r50 = r38
				r51 = r35
			end
			r35 = (0.0 - r47)
			r47 = (r48 + r35)
			r35 = fma(r52, (-0.75), 0.75)
			r38 = (r23 * 0)
			r23 = (0.0 - r50)
			r50 = (r30 + r23)
			r23 = fma(r52, (-0.75), 0.75)
			r49 = (r47 * r32)
			r36 = (r26 * 0)
			r26 = fma(r52, (-0.75), 0.75)
			r37 = (r24 * 0)
			r24 = (0.0 - r53)
			r28 = fma(r52, r24, r52)
			r52 = (0.0 - r51)
			r51 = (r25 + r52)
			r52 = (r47 * r29)
			r24 = fma(r50, r2, r49)
			r49 = fma(r36, 2.0, 0)
			r36 = fma(r38, 2.0, 0)
			r38 = fma(r37, 2.0, 0)
			r37 = fma(r33, r28, r23)
			r33 = (r47 * r22)
			r47 = fma(r50, r6, r52)
			r52 = fma(r51, r4, r24)
			r24 = fma(r34, r28, r26)
			r34 = fma(r50, r8, r33)
			r33 = fma(r39, r28, r35)
			r39 = A.InitRotateAttr[1]
			r28 = A.InitRotateAttr[2]
			r35 = A.InitRotateAttr[3]
			r50 = (r43 * 0)
			r43 = A.ScaleAttr[3]
			r26 = fma(r51, r5, r47)
			r47 = (0.0 + r52)
			r52 = fma(r51, r7, r34)
			r51 = r47
			r34 = (r40 * 0)
			r40 = (0.0 + r26)
			r26 = (r47 * r47)
			r47 = (r31 * 0)
			r31 = (r3 >= 0.61000001430511475)
			r23 = (r31 and 1.0 or 0.0)
			r31 = (r36 * r50)
			r54 = (r3 >= 1)
			r3 = (r54 and 1.0 or 0.0)
			r54 = (0.0 + r52)
			r52 = fma(r40, r40, r26)
			r26 = (0.0 - r23)
			r55 = fma(r53, r26, r53)
			r53 = A.ScaleAttr[2]
			r26 = fma(r31, (-2.0), r36)
			r36 = (0.0 - r3)
			r31 = fma(r23, r36, r23)
			r36 = fma(r54, r54, r52)
			r52 = (r50 * r28)
			r50 = sqrt(r36)
			r36 = fma(r41, r55, r37)
			r41 = fma(r42, r55, r24)
			r24 = A.ScaleAttr[4]
			r42 = fma(r44, r55, r33)
			r33 = A.LocalPosAttr[1]
			r44 = A.LocalPosAttr[2]
			r55 = A.LocalPosAttr[3]
			r37 = fma(r27, r31, r36)
			r27 = (r49 * r34)
			r36 = (r34 * r39)
			r34 = fma(r45, r31, r41)
			r45 = fma(r52, (-2.0), r28)
			r28 = fma(r46, r31, r42)
			r46 = (r47 * r35)
			r42 = (r50 < 0.0010000000474974513)
			r50 = fma(r36, (-2.0), r39)
			r39 = fma(r27, (-2.0), r49)
			r49 = (r21 + (-0.5))
			r21 = (r20 + (-0.5))
			r20 = fma(r46, (-2.0), r35)
			r35 = (r10 + (-0.5))
			r10 = (r38 * r47)
			r47 = r40
			r40 = r54
			if r42 then
				r42 = (r48 * r22)
				r54 = (r48 * r29)
				r46 = (r48 * r32)
				r27 = fma(r30, r8, r42)
				r42 = fma(r30, r6, r54)
				r54 = fma(r30, r2, r46)
				r46 = fma(r25, r7, r27)
				r27 = fma(r25, r5, r42)
				r42 = fma(r25, r4, r54)
				r54 = (0.0 + r46)
				r46 = (0.0 + r27)
				r27 = (0.0 + r42)
				r51 = r27
				r47 = r46
				r40 = r54
			end
			r54 = (r51 * r51)
			r46 = (r47 * r16)
			r27 = (r40 * r14)
			r42 = fma(r3, 1.6299999952316284, r37)
			r37 = fma(r35, 0, r50)
			r35 = fma(r48, r24, r33)
			r48 = fma(r47, r47, r54)
			r54 = fma(r25, r24, r55)
			r25 = fma(r10, (-2.0), r38)
			r10 = (r27 == r46)
			r46 = (r17 * r42)
			r17 = fma(r3, 1.6299999952316284, r34)
			r34 = fma(r40, r40, r48)
			r48 = fma(r49, 0, r20)
			r49 = rsq(r34)
			r34 = fma(r21, 0, r45)
			K[21] = (r46 * D[3][2])
			r46 = fma(r39, r1, r37)
			r39 = (r17 * r53)
			r53 = fma(r30, r24, r44)
			r30 = (r35 * r22)
			r22 = fma(r25, r1, r48)
			if r10 then
				r48 = fma(r18, 0.0010000000474974513, r16)
				r15 = r48
			end
			if r10 then
				r48 = fma(r11, 0.0010000000474974513, r13)
				r12 = r48
			end
			if r10 then
				r10 = fma(r19, 0.0010000000474974513, r14)
				r9 = r10
			end
			r10 = fma(r26, r1, r34)
			r1 = (r49 * r47)
			r47 = sin(r46)
			r26 = (r49 * r40)
			r40 = (r49 * r51)
			r51 = fma(r3, 1.6299999952316284, r28)
			r3 = (0.0 - r15)
			r28 = (r1 * r3)
			r3 = (0.0 - r12)
			r49 = (r26 * r3)
			r3 = (r35 * r32)
			r32 = sin(r10)
			r34 = (r51 * r43)
			r51 = cos(r10)
			r10 = (0.0 - r9)
			r43 = (0.0 - r28)
			r28 = fma(r26, r10, r43)
			r10 = cos(r22)
			r43 = (0.0 - r15)
			r15 = (0.0 - r49)
			r49 = fma(r40, r43, r15)
			K[14] = (r39 * D[3][3])
			r39 = sin(r22)
			r22 = (0.0 - r9)
			r9 = (r40 * r22)
			r22 = cos(r46)
			r46 = (r35 * r29)
			K[17] = (r34 * D[3][4])
			r34 = (r28 * r28)
			r29 = fma(r53, r8, r30)
			r8 = (0.0 - r12)
			r12 = (0.0 - r9)
			r9 = fma(r1, r8, r12)
			r12 = fma(r53, r6, r46)
			r6 = fma(r49, r49, r34)
			r34 = fma(r53, r2, r3)
			r3 = (r10 * r32)
			r2 = (r39 * r51)
			r53 = (r10 * r51)
			r46 = (r39 * r22)
			r8 = fma(r9, r9, r6)
			r6 = (r39 * r32)
			r39 = rsq(r8)
			r8 = fma(r54, r4, r34)
			r34 = (0.0 - r3)
			r4 = fma(r47, r2, r34)
			r34 = (0.0 - r2)
			r2 = fma(r47, r3, r34)
			r34 = (r10 * r22)
			r10 = (r46 * r1)
			r3 = fma(r47, r6, r53)
			r30 = (r32 * r22)
			r32 = (r51 * r22)
			r22 = fma(r47, r53, r6)
			r6 = (r46 * r26)
			r53 = (r34 * r40)
			r51 = (r34 * r1)
			r35 = (r49 * r39)
			r49 = (r9 * r39)
			r9 = (r28 * r39)
			r39 = (r46 * r40)
			r46 = fma(r54, r5, r12)
			r12 = (r34 * r26)
			r34 = fma(r3, r35, r10)
			r10 = (r1 * r49)
			r5 = fma(r3, r49, r6)
			r6 = fma(r2, r9, r53)
			r53 = fma(r2, r35, r51)
			r51 = (r26 * r9)
			r28 = (0.0 - r40)
			r43 = (r47 * r28)
			r28 = (0.0 - r10)
			r10 = fma(r26, r35, r28)
			r28 = (r40 * r35)
			r15 = fma(r3, r9, r39)
			r39 = fma(r2, r49, r12)
			r2 = (0.0 - r51)
			r51 = fma(r40, r49, r2)
			r40 = fma(r30, r9, r43)
			K[15] = fma(r22, r10, r6)
			r6 = (0.0 - r28)
			r28 = fma(r1, r9, r6)
			r9 = (0.0 - r1)
			r1 = (r47 * r9)
			K[12] = fma(r4, r10, r15)
			K[18] = fma(r22, r51, r53)
			r53 = (0.0 - r26)
			r26 = (r47 * r53)
			K[10] = fma(r32, r10, r40)
			r40 = fma(r30, r35, r1)
			K[9] = fma(r22, r28, r39)
			K[8] = fma(r4, r51, r34)
			r34 = fma(r30, r49, r26)
			K[7] = fma(r4, r28, r5)
			K[16] = fma(r32, r51, r40)
			K[20] = (r8 + D[4][4])
			K[19] = fma(r32, r28, r34)
			r28 = fma(r54, r7, r29)
			K[13] = (r46 + D[5][4])
			K[11] = (r28 + D[6][4])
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
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0.5, r6)
			r6 = (K[21] * r8)
			r8 = (K[14] * r5)
			r5 = (K[17] * r7)
			r7 = (r8 * K[15])
			r9 = (r8 * K[18])
			r10 = fma(r6, K[12], r7)
			r7 = (r8 * K[9])
			r8 = fma(r6, K[8], r9)
			r9 = fma(r5, K[10], r10)
			r10 = fma(r6, K[7], r7)
			r6 = fma(r5, K[16], r8)
			r8 = (K[20] + r9)
			r9 = fma(r5, K[19], r10)
			r10 = (K[13] + r6)
			r6 = (0.0 + r8)
			r8 = (K[11] + r9)
			r9 = (0.0 + r10)
			r10 = (r6 * W[0][1])
			r5 = (r6 * W[1][1])
			r7 = (r6 * W[2][1])
			r11 = (0.0 + r8)
			r8 = (r6 * W[9][1])
			r12 = fma(r9, W[0][2], r10)
			r10 = fma(r9, W[1][2], r5)
			r5 = fma(r9, W[2][2], r7)
			r7 = (r6 * W[3][1])
			r13 = fma(r11, W[0][3], r12)
			r12 = fma(r11, W[1][3], r10)
			r10 = fma(r11, W[2][3], r5)
			r5 = fma(r9, W[3][2], r7)
			r7 = (r13 + W[0][4])
			r13 = (r12 + W[1][4])
			r12 = (r10 + W[2][4])
			r10 = fma(r11, W[3][3], r5)
			r5 = (r7 * W[7][1])
			r14 = (r7 * W[6][1])
			r7 = (r12 + (-0.019999999552965164))
			r12 = (r10 + W[3][4])
			r10 = fma(r13, W[7][2], r5)
			r5 = fma(r13, W[6][2], r14)
			r14 = (r6 * W[11][1])
			r13 = (r6 * W[8][1])
			r6 = fma(r7, W[7][3], r10)
			r10 = fma(r7, W[6][3], r5)
			r5 = fma(r9, W[11][2], r14)
			r14 = fma(r9, W[9][2], r8)
			r8 = fma(r9, W[8][2], r13)
			r13 = fma(r12, W[7][4], r6)
			r6 = fma(r12, W[6][4], r10)
			r12 = (1.0 / r13)
			r13 = fma(r11, W[11][3], r5)
			r5 = fma(r11, W[9][3], r14)
			r14 = fma(r11, W[8][3], r8)
			r11 = (r13 + W[11][4])
			r13 = (r5 + W[9][4])
			r5 = (r14 + W[8][4])
			r14 = (r6 * r12)
			r12 = (r14 * r11)
			r4 = r5
			r2 = r13
			r1 = r12
			r3 = r11
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

