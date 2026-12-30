-- oink.industries
-- lua source: lua/zarev/vp/za0172/cmn_impact_tp09_01__fire02.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48, r49, r50, r51, r52, r53, r54, r55, r56, r57, r58, r59, r60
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
			r22 = (r10 + r20)
			r23 = (r20 + r21)
			r24 = (r10 + r21)
			r25 = fma(r22, 0.5, (-0.5))
			r22 = fma(r23, 0.5, (-0.5))
			r23 = fma(r24, 0.5, (-0.5))
			r24 = (r10 * 2.0)
			r26 = floor(r24)
			r24 = (r21 * 2.0)
			r27 = floor(r24)
			r24 = A.EmtMat2Attr[1]
			r28 = (r3 + 0)
			r29 = (r20 * 2.0)
			r30 = floor(r29)
			r29 = (r26 < 0.0)
			r31 = (r29 and 1.0 or 0.0)
			r29 = (r26 > 0.0)
			r26 = (r29 and 1.0 or 0.0)
			r29 = fma(r28, 3.5714285562233048, 0.37000000476837158)
			r32 = fma(r28, 3.5714285562233048, 0.37000000476837158)
			r33 = fma(r28, 3.5714285562233048, 0.37000000476837158)
			r28 = (r3 + (-0.14000000059604645))
			r34 = (r3 + (-0.34000000357627869))
			r35 = (r3 + (-0.5899999737739563))
			r36 = (0.0 - r31)
			r31 = (r36 + r26)
			r36 = (r30 < 0.0)
			r26 = (r36 and 1.0 or 0.0)
			r36 = fma(2.3000001564621901, r28, 0.87000000476837158)
			r37 = fma(2.3000001564621901, r28, 0.87000000476837158)
			r38 = fma(2.3000001564621901, r28, 0.87000000476837158)
			r28 = A.EmtMat0Attr[1]
			r39 = (r30 > 0.0)
			r30 = (r39 and 1.0 or 0.0)
			r39 = fma(r34, 1.0400000858306988, 1.3300000429153442)
			r40 = fma(r34, 1.0400000858306988, 1.3300000429153442)
			r41 = fma(r34, 1.0400000858306988, 1.3300000429153442)
			r34 = fma(r35, 0.26829270065575284, 1.5900000333786011)
			r42 = A.LocalVecAttr[1]
			r43 = A.LocalVecAttr[2]
			r44 = A.LocalVecAttr[3]
			r45 = (r1 + D[2][4])
			r46 = fma(r35, 0.26829270065575284, 1.5900000333786011)
			r47 = fma(r35, 0.26829270065575284, 1.5900000333786011)
			r35 = (0.0 - r26)
			r26 = (r35 + r30)
			r35 = (r27 < 0.0)
			r30 = (r35 and 1.0 or 0.0)
			r35 = (r27 > 0.0)
			r27 = (r35 and 1.0 or 0.0)
			r35 = (r25 * 0)
			r25 = (r22 * 0)
			r22 = (r23 * 0)
			r23 = (0.0 - r30)
			r30 = (r23 + r27)
			r27 = fma(r35, 2.0, 0)
			r35 = fma(r25, 2.0, 0.01745329238474369)
			r25 = fma(r22, 2.0, 0)
			r22 = (r45 * (-0.014499555797527194))
			r23 = exp2(r22)
			r22 = fma((-99.499256401085219), r23, 99.499256401085219)
			r23 = (0.0 - r22)
			r22 = (r45 + r23)
			r23 = (r22 * 100.00009536752259)
			r22 = (r23 * 0)
			r23 = (r22 * 0)
			r48 = (r22 * (-1))
			r49 = (r22 * 0)
			r22 = (r45 * (-0.014499555797527194))
			r45 = exp2(r22)
			r22 = fma(r45, (-100.00009536752259), 100.00009536752259)
			r45 = A.EmtMat1Attr[1]
			r50 = (r1 < 0.0010000000474974513)
			r51 = fma(r22, r42, r23)
			r23 = fma(r22, r43, r48)
			r48 = fma(r22, r44, r49)
			r49 = (r3 >= 0)
			r22 = (r49 and 1.0 or 0.0)
			r49 = (r3 >= 0.14000000059604645)
			r52 = (r49 and 1.0 or 0.0)
			r49 = (r1 * (-0.014499555797527194))
			r53 = exp2(r49)
			r49 = fma((-99.499256401085219), r53, 99.499256401085219)
			r53 = (0.0 - r49)
			r49 = (r1 + r53)
			r53 = (r49 * 100.00009536752259)
			r49 = (r53 * 0)
			r53 = (r49 * 0)
			r54 = (r49 * (-1))
			r55 = (r49 * 0)
			r49 = (r1 * (-0.014499555797527194))
			r56 = exp2(r49)
			r49 = fma(r56, (-100.00009536752259), 100.00009536752259)
			r56 = fma(r22, (-0.37000000476837158), 0.37000000476837158)
			r57 = fma(r49, r43, r54)
			r54 = fma(r49, r44, r55)
			r55 = fma(r22, (-0.37000000476837158), 0.37000000476837158)
			r58 = fma(r22, (-0.37000000476837158), 0.37000000476837158)
			r59 = (0.0 - r52)
			r60 = fma(r22, r59, r22)
			r59 = fma(r49, r42, r53)
			r49 = r59
			r59 = r57
			r57 = r54
			if r50 then
				r50 = (r42 * r42)
				r54 = fma(r43, r43, r50)
				r50 = fma(r44, r44, r54)
				r54 = rsq(r50)
				r50 = (r54 * r42)
				r42 = (r54 * r43)
				r43 = (r54 * r44)
				r54 = fma(r50, (-0.0010000000474974513), r51)
				r50 = fma(r42, (-0.0010000000474974513), r23)
				r42 = fma(r43, (-0.0010000000474974513), r48)
				r49 = r54
				r59 = r50
				r57 = r42
			end
			r42 = (0.0 - r49)
			r49 = (r51 + r42)
			r42 = fma(r32, r60, r55)
			r32 = (0.0 - r59)
			r59 = (r23 + r32)
			r32 = fma(r29, r60, r56)
			r29 = (0.0 - r57)
			r57 = (r48 + r29)
			r29 = (r49 * r28)
			r56 = (r49 * r45)
			r55 = (r49 * r24)
			r49 = (r3 >= 0.34000000357627869)
			r50 = (r49 and 1.0 or 0.0)
			r49 = fma(r33, r60, r58)
			r33 = (r3 >= 0.5899999737739563)
			r60 = (r33 and 1.0 or 0.0)
			r33 = fma(r59, r2, r29)
			r29 = fma(r59, r6, r56)
			r56 = fma(r59, r8, r55)
			r59 = (0.0 - r50)
			r55 = fma(r52, r59, r52)
			r52 = (r26 * 0)
			r26 = (r30 * 0)
			r30 = A.InitRotateAttr[1]
			r59 = A.InitRotateAttr[2]
			r58 = A.InitRotateAttr[3]
			r54 = fma(r57, r4, r33)
			r33 = fma(r57, r5, r29)
			r29 = fma(r57, r7, r56)
			r57 = fma(r38, r55, r49)
			r49 = (r31 * 0)
			r31 = (0.0 - r60)
			r38 = fma(r50, r31, r50)
			r31 = (0.0 + r54)
			r54 = fma(r36, r55, r32)
			r32 = (0.0 + r33)
			r33 = (0.0 + r29)
			r29 = fma(r37, r55, r42)
			r37 = A.ScaleAttr[2]
			r42 = (r35 * r26)
			r55 = (r31 * r31)
			r36 = fma(r39, r38, r54)
			r54 = A.ScaleAttr[3]
			r39 = (r25 * r49)
			r50 = fma(r40, r38, r29)
			r40 = fma(r41, r38, r57)
			r38 = A.ScaleAttr[4]
			r41 = fma(r32, r32, r55)
			r55 = (r27 * r52)
			r57 = r31
			r31 = r32
			r32 = r33
			r29 = (r3 >= 1)
			r3 = (r29 and 1.0 or 0.0)
			r29 = (r52 * r30)
			r52 = (r26 * r59)
			r26 = fma(r33, r33, r41)
			r41 = A.LocalPosAttr[1]
			r33 = A.LocalPosAttr[2]
			r56 = A.LocalPosAttr[3]
			r43 = fma(r55, (-2.0), r27)
			r55 = sqrt(r26)
			r26 = (r49 * r58)
			r49 = (0.0 - r3)
			r27 = fma(r60, r49, r60)
			r49 = fma(r29, (-2.0), r30)
			r29 = fma(r42, (-2.0), r35)
			r35 = fma(r39, (-2.0), r25)
			r25 = fma(r52, (-2.0), r59)
			r52 = fma(r26, (-2.0), r58)
			r58 = (r21 + (-0.5))
			r21 = fma(r46, r27, r36)
			r46 = fma(r34, r27, r50)
			r50 = (r10 + (-0.5))
			r10 = (r20 + (-0.5))
			r20 = (r55 < 0.0010000000474974513)
			r55 = fma(r58, 0, r52)
			if r20 then
				r20 = (r51 * r45)
				r58 = (r51 * r24)
				r52 = (r51 * r28)
				r34 = fma(r23, r6, r20)
				r20 = fma(r23, r8, r58)
				r58 = fma(r23, r2, r52)
				r52 = fma(r48, r5, r34)
				r34 = fma(r48, r7, r20)
				r20 = fma(r48, r4, r58)
				r58 = (0.0 + r52)
				r52 = (0.0 + r34)
				r34 = (0.0 + r20)
				r57 = r34
				r31 = r58
				r32 = r52
			end
			r52 = (r57 * r57)
			r58 = fma(r50, 0, r49)
			r49 = (r16 * r31)
			r50 = (r32 * r14)
			r34 = fma(r10, 6.2831854820251465, r25)
			r25 = fma(r3, 1.7000000476837158, r21)
			r21 = fma(r31, r31, r52)
			r52 = fma(r51, r38, r41)
			r41 = fma(r47, r27, r40)
			r27 = (r50 == r49)
			r49 = fma(r3, 1.7000000476837158, r46)
			r46 = A.EmtMat0Attr[4]
			r50 = fma(r35, r1, r55)
			r35 = fma(r32, r32, r21)
			r21 = fma(r29, r1, r34)
			r29 = rsq(r35)
			r35 = fma(r43, r1, r58)
			r43 = fma(r48, r38, r56)
			r48 = fma(r23, r38, r33)
			r33 = (r17 * r25)
			r17 = (r49 * r37)
			r37 = (r52 * r24)
			r24 = (r52 * r45)
			if r27 then
				r45 = fma(r18, 0.0010000000474974513, r16)
				r15 = r45
			end
			if r27 then
				r45 = fma(r11, 0.0010000000474974513, r13)
				r12 = r45
			end
			if r27 then
				r27 = fma(r19, 0.0010000000474974513, r14)
				r9 = r27
			end
			r27 = (r52 * r28)
			r28 = fma(r3, 1.7000000476837158, r41)
			r3 = (r29 * r31)
			r31 = (r29 * r32)
			r32 = (r29 * r57)
			r57 = fma(r48, r8, r37)
			r37 = (0.0 - r15)
			r8 = (r3 * r37)
			r37 = (0.0 - r12)
			r29 = (r31 * r37)
			r37 = (0.0 - r9)
			r41 = (r32 * r37)
			r37 = fma(r48, r6, r24)
			r6 = cos(r50)
			K[21] = (r33 * D[3][2])
			r33 = (0.0 - r9)
			r9 = (0.0 - r8)
			r8 = fma(r31, r33, r9)
			r33 = sin(r21)
			r9 = (0.0 - r15)
			r15 = (0.0 - r29)
			r29 = fma(r32, r9, r15)
			r9 = cos(r35)
			K[11] = (r17 * D[3][3])
			r17 = sin(r50)
			r50 = fma(r48, r2, r27)
			r27 = cos(r21)
			r21 = (0.0 - r12)
			r12 = (0.0 - r41)
			r41 = fma(r3, r21, r12)
			r21 = sin(r35)
			r35 = (r8 * r8)
			r12 = fma(r43, r5, r37)
			r37 = fma(r43, r4, r50)
			r50 = (r28 * r54)
			r28 = fma(r43, r7, r57)
			r57 = fma(r29, r29, r35)
			r35 = (r6 * r33)
			r7 = (r6 * r9)
			r43 = (r17 * r33)
			r54 = (r6 * r27)
			r6 = (r27 * r9)
			r4 = fma(r41, r41, r57)
			r57 = (r33 * r9)
			r33 = rsq(r4)
			r4 = (r17 * r27)
			r27 = fma(r21, r43, r54)
			r5 = fma(r21, r54, r43)
			r54 = (r17 * r9)
			r17 = (r7 * r32)
			r9 = (0.0 - r32)
			r43 = (r21 * r9)
			r9 = (0.0 - r35)
			r2 = fma(r21, r4, r9)
			r9 = (0.0 - r4)
			r4 = fma(r21, r35, r9)
			r35 = (r7 * r3)
			r9 = (r54 * r32)
			r48 = (r54 * r3)
			K[15] = (r50 * D[3][4])
			r50 = (r8 * r33)
			r8 = (r29 * r33)
			r29 = (r41 * r33)
			r41 = (r7 * r31)
			r7 = A.EmtMat2Attr[4]
			r33 = (r54 * r31)
			r54 = fma(r4, r50, r17)
			r17 = fma(r4, r8, r35)
			r35 = (r3 * r29)
			r15 = (r31 * r50)
			r24 = fma(r4, r29, r41)
			r41 = fma(r27, r50, r9)
			r9 = fma(r27, r8, r48)
			r48 = fma(r27, r29, r33)
			r27 = A.EmtMat1Attr[4]
			r33 = (0.0 - r35)
			r35 = fma(r31, r8, r33)
			r33 = (0.0 - r15)
			r15 = fma(r32, r29, r33)
			r33 = (r32 * r8)
			r32 = (0.0 - r31)
			r31 = (r21 * r32)
			r32 = (0.0 - r3)
			r4 = (r21 * r32)
			r21 = fma(r57, r50, r43)
			K[18] = fma(r5, r35, r54)
			K[17] = fma(r2, r35, r41)
			r41 = (0.0 - r33)
			r33 = fma(r3, r50, r41)
			K[16] = fma(r5, r15, r17)
			r17 = fma(r57, r8, r4)
			K[20] = fma(r6, r35, r21)
			K[14] = fma(r2, r15, r9)
			K[13] = fma(r5, r33, r24)
			K[12] = (r37 + r46)
			r37 = fma(r57, r29, r31)
			K[19] = fma(r2, r33, r48)
			K[10] = fma(r6, r15, r17)
			K[9] = fma(r6, r33, r37)
			K[8] = (r12 + r27)
			K[7] = (r28 + r7)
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
			r5 = (K[21] * r6)
			r6 = (K[11] * r8)
			r8 = (K[15] * r7)
			r7 = (r6 * K[18])
			r9 = (r6 * K[16])
			r10 = fma(r5, K[17], r7)
			r7 = (r6 * K[13])
			r6 = fma(r5, K[14], r9)
			r9 = fma(r8, K[20], r10)
			r10 = fma(r5, K[19], r7)
			r5 = fma(r8, K[10], r6)
			r6 = (K[12] + r9)
			r9 = fma(r8, K[9], r10)
			r8 = (K[8] + r5)
			r5 = (0.0 + r6)
			r6 = (K[7] + r9)
			r9 = (0.0 + r8)
			r8 = (r5 * W[0][1])
			r10 = (r5 * W[1][1])
			r7 = (0.0 + r6)
			r6 = (r5 * W[2][1])
			r11 = (r5 * W[11][1])
			r12 = (r5 * W[9][1])
			r13 = fma(r9, W[0][2], r8)
			r8 = fma(r9, W[1][2], r10)
			r10 = fma(r9, W[2][2], r6)
			r6 = (r5 * W[3][1])
			r14 = (r5 * W[8][1])
			r5 = fma(r7, W[0][3], r13)
			r13 = fma(r7, W[1][3], r8)
			r8 = fma(r9, W[11][2], r11)
			r11 = fma(r7, W[2][3], r10)
			r10 = fma(r9, W[3][2], r6)
			r6 = fma(r9, W[9][2], r12)
			r12 = (r5 + W[0][4])
			r5 = (r13 + W[1][4])
			r13 = fma(r9, W[8][2], r14)
			r9 = (r11 + W[2][4])
			r11 = fma(r7, W[3][3], r10)
			r10 = fma(r7, W[11][3], r8)
			r8 = (r12 * W[7][1])
			r14 = (r12 * W[6][1])
			r12 = fma(r7, W[9][3], r6)
			r6 = (r9 + 0.20000000298023224)
			r9 = (r11 + W[3][4])
			r11 = fma(r7, W[8][3], r13)
			r13 = fma(r5, W[7][2], r8)
			r8 = fma(r5, W[6][2], r14)
			r14 = (r10 + W[11][4])
			r10 = (r12 + W[9][4])
			r12 = (r11 + W[8][4])
			r11 = fma(r6, W[7][3], r13)
			r13 = fma(r6, W[6][3], r8)
			r8 = fma(r9, W[7][4], r11)
			r11 = fma(r9, W[6][4], r13)
			r9 = (1.0 / r8)
			r8 = (r11 * r9)
			r9 = (r8 * r14)
			r2 = r12
			r4 = r10
			r1 = r9
			r3 = r14
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

