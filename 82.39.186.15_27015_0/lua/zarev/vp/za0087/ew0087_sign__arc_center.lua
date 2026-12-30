-- oink.industries
-- lua source: lua/zarev/vp/za0087/ew0087_sign__arc_center.lua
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
			r16 = (r9 > 0.0)
			r9 = A.ScaleAttr[1]
			r17 = r12
			if r15 then
				r12 = rsq(r11)
				r11 = r12
			else
				r11 = 0
			end
			r12 = r11
			if r16 then
				r11 = rsq(r13)
				r17 = r11
			end
			if (not r15) then
				r12 = 0
			end
			r11 = r12
			if r15 then
				r13 = (r12 * r7)
				r18 = r13
			else
				r18 = 0
			end
			if r15 then
				r13 = (r12 * r5)
				r19 = r13
			else
				r19 = 0
			end
			r13 = (r14 + r9)
			if r15 then
				r15 = (r12 * r4)
				r11 = r15
			end
			if r16 then
				r15 = (r17 * r8)
				r12 = r15
			else
				r12 = 0
			end
			r15 = r12
			if r16 then
				r9 = (r17 * r6)
				r14 = r9
			else
				r14 = 0
			end
			r9 = r14
			if r16 then
				r16 = (r17 * r2)
				r17 = r16
			else
				r17 = 0
			end
			r16 = r17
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
			r24 = (r3 + 0)
			r27 = A.EmtMat0Attr[1]
			r28 = (r20 * 2.0)
			r29 = floor(r28)
			r28 = fma(r24, 0.73333320087857246, 0.37000000476837158)
			r30 = (r26 > 0.0)
			r31 = (r30 and 1.0 or 0.0)
			r30 = (r3 + (-0.15000000596046448))
			r32 = fma(r24, 0.73333320087857246, 0.37000000476837158)
			r33 = (r26 < 0.0)
			r26 = (r33 and 1.0 or 0.0)
			r33 = fma(r24, 0.73333320087857246, 0.37000000476837158)
			r24 = (r3 + (-0.81999999284744263))
			r34 = A.EmtMat2Attr[1]
			r35 = (r3 + (-0.34000000357627869))
			r36 = fma(0.15789474509759635, r30, 0.47999998927116394)
			r37 = fma(0.15789474509759635, r30, 0.47999998927116394)
			r38 = fma(0.15789474509759635, r30, 0.47999998927116394)
			r30 = (r21 * 2.0)
			r39 = (0.0 - r26)
			r26 = (r31 + r39)
			r39 = floor(r30)
			r30 = fma(r24, 0, 0.54000002145767212)
			r31 = fma(r24, 0, 0.54000002145767212)
			r40 = fma(r35, 0.062500065968683849, 0.50999999046325684)
			r41 = (r29 > 0.0)
			r42 = (r41 and 1.0 or 0.0)
			r41 = fma(r35, 0.062500065968683849, 0.50999999046325684)
			r43 = (r29 < 0.0)
			r29 = (r43 and 1.0 or 0.0)
			r43 = fma(r35, 0.062500065968683849, 0.50999999046325684)
			r35 = A.LocalVecAttr[1]
			r44 = A.LocalVecAttr[2]
			r45 = A.LocalVecAttr[3]
			r46 = fma(r24, 0, 0.54000002145767212)
			r24 = (r1 + D[2][4])
			r47 = (0.0 - r29)
			r29 = (r42 + r47)
			r47 = (r39 > 0.0)
			r42 = (r47 and 1.0 or 0.0)
			r47 = (r25 * 0)
			r25 = (r22 * 0)
			r22 = (r39 < 0.0)
			r39 = (r22 and 1.0 or 0.0)
			r22 = (r23 * 0)
			r23 = fma(r47, 2.0, 0)
			r47 = fma(r25, 2.0, 0)
			r25 = (0.0 - r39)
			r39 = (r42 + r25)
			r25 = fma(r22, 2.0, 0)
			r22 = (r24 * (-0.15200313166341733))
			r42 = exp2(r22)
			r22 = fma((-9.4912190572137671), r42, 9.4912190572137671)
			r42 = (0.0 - r22)
			r22 = (r24 + r42)
			r42 = (r22 * 9.9999976158147774)
			r22 = (r42 * 0)
			r42 = (r22 * 0)
			r48 = (r22 * (-1))
			r49 = (r22 * 0)
			r22 = (r24 * (-0.15200313166341733))
			r24 = exp2(r22)
			r22 = fma(r24, (-9.9999976158147774), 9.9999976158147774)
			r24 = A.EmtMat1Attr[1]
			r50 = (r1 < 0.0010000000474974513)
			r51 = fma(r22, r35, r42)
			r42 = fma(r22, r44, r48)
			r48 = fma(r22, r45, r49)
			r49 = (r3 >= 0)
			r22 = (r49 and 1.0 or 0.0)
			r49 = (r3 >= 0.15000000596046448)
			r52 = (r49 and 1.0 or 0.0)
			r49 = (r1 * (-0.15200313166341733))
			r53 = exp2(r49)
			r49 = fma((-9.4912190572137671), r53, 9.4912190572137671)
			r53 = (0.0 - r49)
			r49 = (r1 + r53)
			r53 = (r49 * 9.9999976158147774)
			r49 = (r53 * 0)
			r53 = (r49 * 0)
			r54 = (r49 * (-1))
			r55 = (r49 * 0)
			r49 = (r1 * (-0.15200313166341733))
			r56 = exp2(r49)
			r49 = fma(r56, (-9.9999976158147774), 9.9999976158147774)
			r56 = fma(r22, (-0.37000000476837158), 0.37000000476837158)
			r57 = fma(r22, (-0.37000000476837158), 0.37000000476837158)
			r58 = fma(r22, (-0.37000000476837158), 0.37000000476837158)
			r59 = fma(r49, r44, r54)
			r54 = (0.0 - r52)
			r60 = fma(r22, r54, r22)
			r22 = fma(r49, r45, r55)
			r55 = fma(r49, r35, r53)
			r53 = r55
			r55 = r59
			r59 = r22
			if r50 then
				r50 = (r35 * r35)
				r22 = fma(r44, r44, r50)
				r50 = fma(r45, r45, r22)
				r22 = rsq(r50)
				r50 = (r22 * r35)
				r35 = (r22 * r44)
				r44 = (r22 * r45)
				r45 = fma(r50, (-0.0010000000474974513), r51)
				r50 = fma(r35, (-0.0010000000474974513), r42)
				r35 = fma(r44, (-0.0010000000474974513), r48)
				r53 = r45
				r55 = r50
				r59 = r35
			end
			r35 = (0.0 - r53)
			r53 = (r51 + r35)
			r35 = (0.0 - r55)
			r55 = (r42 + r35)
			r35 = fma(r28, r60, r57)
			r57 = fma(r32, r60, r56)
			r56 = (0.0 - r59)
			r59 = (r48 + r56)
			r56 = (r53 * r27)
			r32 = (r53 * r24)
			r28 = fma(r33, r60, r58)
			r58 = (r3 >= 0.34000000357627869)
			r33 = (r58 and 1.0 or 0.0)
			r58 = (r3 >= 0.81999999284744263)
			r60 = (r58 and 1.0 or 0.0)
			r58 = fma(r55, r2, r56)
			r56 = (r29 * 0)
			r29 = fma(r55, r6, r32)
			r32 = (r53 * r34)
			r53 = (0.0 - r33)
			r50 = fma(r52, r53, r52)
			r52 = (0.0 - r60)
			r53 = fma(r33, r52, r33)
			r33 = fma(r59, r4, r58)
			r58 = (r39 * 1)
			r39 = fma(r59, r5, r29)
			r29 = fma(r55, r8, r32)
			r32 = A.InitRotateAttr[1]
			r55 = A.InitRotateAttr[2]
			r52 = A.InitRotateAttr[3]
			r45 = fma(r36, r50, r35)
			r35 = fma(r37, r50, r57)
			r37 = A.ScaleAttr[2]
			r57 = (0.0 + r33)
			r33 = (r26 * 0)
			r26 = (0.0 + r39)
			r39 = fma(r59, r7, r29)
			r59 = fma(r38, r50, r28)
			r50 = fma(r40, r53, r45)
			r45 = A.ScaleAttr[3]
			r40 = (r57 * r57)
			r38 = fma(r41, r53, r35)
			r41 = A.ScaleAttr[4]
			r35 = (0.0 + r39)
			r39 = A.LocalPosAttr[1]
			r28 = A.LocalPosAttr[2]
			r29 = A.LocalPosAttr[3]
			r36 = fma(r26, r26, r40)
			r40 = (r47 * r58)
			r44 = fma(r43, r53, r59)
			r59 = (r3 >= 1)
			r3 = (r59 and 1.0 or 0.0)
			r59 = (r23 * r56)
			r53 = (r58 * r55)
			r58 = fma(r35, r35, r36)
			r36 = (r25 * r33)
			r43 = sqrt(r58)
			r58 = (r56 * r32)
			r56 = (r33 * r52)
			r33 = fma(r53, (-2.0), r55)
			r53 = (0.0 - r3)
			r55 = fma(r60, r53, r60)
			r60 = (r20 + (-0.5))
			r20 = fma(r59, (-2.0), r23)
			r23 = fma(r40, (-2.0), r47)
			r47 = fma(r58, (-2.0), r32)
			r58 = fma(r36, (-2.0), r25)
			r36 = fma(r56, (-2.0), r52)
			r56 = fma(r30, r55, r50)
			r30 = fma(r31, r55, r38)
			r38 = fma(r60, 0.2617993950843811, r33)
			r60 = (r43 < 0.0010000000474974513)
			r43 = (r10 + (-0.5))
			r10 = (r21 + (-0.5))
			r21 = r57
			r57 = r26
			r26 = r35
			if r60 then
				r60 = (r51 * r34)
				r35 = (r51 * r24)
				r33 = (r51 * r27)
				r31 = fma(r42, r8, r60)
				r60 = fma(r42, r6, r35)
				r35 = fma(r42, r2, r33)
				r33 = fma(r48, r7, r31)
				r31 = fma(r48, r5, r60)
				r60 = fma(r48, r4, r35)
				r35 = (0.0 + r33)
				r33 = (0.0 + r31)
				r31 = (0.0 + r60)
				r21 = r31
				r57 = r33
				r26 = r35
			end
			r35 = (r21 * r21)
			r33 = (r12 * r57)
			r31 = (r26 * r14)
			r60 = fma(r51, r41, r39)
			r39 = fma(r43, 0, r47)
			r47 = fma(r46, r55, r44)
			r55 = fma(r57, r57, r35)
			r35 = fma(r3, 0.54000002145767212, r56)
			r56 = fma(r42, r41, r28)
			r28 = (r31 == r33)
			r31 = (r60 * r34)
			r34 = (r60 * r24)
			r24 = fma(r26, r26, r55)
			r55 = (r60 * r27)
			r60 = rsq(r24)
			r24 = fma(r20, r1, r39)
			r20 = fma(r3, 0.54000002145767212, r47)
			r47 = (r13 * r35)
			r13 = fma(r10, 0, r36)
			r10 = fma(r3, 0.54000002145767212, r30)
			r30 = fma(r23, r1, r38)
			r23 = fma(r56, r6, r34)
			if r28 then
				r6 = fma(r18, 0.0010000000474974513, r12)
				r15 = r6
			end
			if r28 then
				r6 = fma(r11, 0.0010000000474974513, r17)
				r16 = r6
			end
			r6 = A.EmtMat0Attr[4]
			if r28 then
				r28 = fma(r19, 0.0010000000474974513, r14)
				r9 = r28
			end
			r28 = (r20 * r45)
			r20 = fma(r56, r8, r31)
			r31 = (r60 * r57)
			r57 = (r60 * r26)
			r26 = (r60 * r21)
			r60 = fma(r58, r1, r13)
			r58 = (r10 * r37)
			r10 = (0.0 - r15)
			r37 = (r31 * r10)
			r10 = cos(r24)
			r13 = (0.0 - r16)
			r1 = (r57 * r13)
			K[21] = (r58 * D[3][3])
			r58 = sin(r24)
			r24 = cos(r60)
			r13 = fma(r56, r2, r55)
			r55 = sin(r60)
			r60 = (0.0 - r9)
			r56 = (0.0 - r37)
			r37 = fma(r57, r60, r56)
			r60 = cos(r30)
			r56 = (0.0 - r15)
			r15 = (0.0 - r1)
			r1 = fma(r26, r56, r15)
			r56 = sin(r30)
			K[12] = (r47 * D[3][2])
			r47 = (0.0 - r9)
			r9 = (r26 * r47)
			r47 = fma(r48, r41, r29)
			r29 = A.EmtMat1Attr[4]
			r41 = (r37 * r37)
			K[15] = (r28 * D[3][4])
			r28 = (0.0 - r16)
			r16 = (0.0 - r9)
			r9 = fma(r31, r28, r16)
			r16 = (r10 * r24)
			r28 = fma(r1, r1, r41)
			r41 = (r60 * r10)
			r48 = (r56 * r10)
			r10 = (r60 * r58)
			r30 = (r60 * r24)
			r60 = (r16 * r26)
			r15 = fma(r9, r9, r28)
			r28 = (r58 * r56)
			r2 = rsq(r15)
			r15 = (r56 * r24)
			r56 = fma(r47, r4, r13)
			r13 = (r16 * r31)
			r4 = (0.0 - r48)
			r21 = fma(r55, r10, r4)
			r4 = fma(r55, r41, r28)
			r8 = fma(r55, r28, r41)
			r41 = (0.0 - r10)
			r10 = fma(r55, r48, r41)
			r48 = (r16 * r57)
			r16 = (r58 * r24)
			K[10] = (r56 + r6)
			r56 = (r4 * r26)
			r6 = (r37 * r2)
			r37 = (r9 * r2)
			r9 = (r1 * r2)
			r2 = fma(r47, r5, r23)
			r5 = (r4 * r31)
			r23 = (r4 * r57)
			r4 = A.EmtMat2Attr[4]
			r1 = (0.0 - r6)
			r24 = fma(r55, r1, r60)
			r1 = (r31 * r37)
			r60 = (0.0 - r9)
			r58 = fma(r55, r60, r13)
			r13 = (r57 * r6)
			r60 = (0.0 - r37)
			r41 = fma(r55, r60, r48)
			r48 = fma(r30, r6, r56)
			r56 = (r10 * r26)
			r60 = (0.0 - r1)
			r1 = fma(r57, r9, r60)
			r60 = (r26 * r9)
			r55 = (0.0 - r13)
			r13 = fma(r26, r37, r55)
			r26 = fma(r30, r9, r5)
			r5 = (r10 * r31)
			r55 = fma(r30, r37, r23)
			K[16] = fma(r16, r1, r24)
			r24 = fma(r15, r6, r56)
			r56 = (0.0 - r60)
			r60 = fma(r31, r6, r56)
			K[19] = fma(r21, r1, r48)
			K[14] = fma(r16, r13, r58)
			r58 = (r10 * r57)
			r10 = fma(r15, r9, r5)
			K[18] = fma(r8, r1, r24)
			K[20] = fma(r16, r60, r41)
			K[11] = fma(r21, r13, r26)
			r26 = fma(r15, r37, r58)
			K[9] = fma(r21, r60, r55)
			K[8] = fma(r8, r13, r10)
			r13 = fma(r47, r7, r20)
			K[7] = fma(r8, r60, r26)
			K[13] = (r2 + r29)
			K[17] = (r13 + r4)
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
			r8 = fma(0.5, (-2), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[21] * r8)
			r8 = (K[12] * r6)
			r6 = (K[15] * r7)
			r7 = (r5 * K[16])
			r9 = (r5 * K[14])
			r10 = fma(r8, K[19], r7)
			r7 = (r5 * K[20])
			r5 = fma(r8, K[11], r9)
			r9 = fma(r6, K[18], r10)
			r10 = fma(r8, K[9], r7)
			r8 = fma(r6, K[8], r5)
			r5 = (K[10] + r9)
			r9 = fma(r6, K[7], r10)
			r10 = (K[13] + r8)
			r8 = (0.0 + r5)
			r5 = (K[17] + r9)
			r9 = (0.0 + r10)
			r10 = (r8 * W[0][1])
			r6 = (r8 * W[1][1])
			r7 = (0.0 + r5)
			r5 = (r8 * W[2][1])
			r11 = (r8 * W[9][1])
			r12 = fma(r9, W[0][2], r10)
			r10 = fma(r9, W[1][2], r6)
			r6 = fma(r9, W[2][2], r5)
			r5 = (r8 * W[3][1])
			r13 = fma(r7, W[0][3], r12)
			r12 = fma(r7, W[1][3], r10)
			r10 = fma(r7, W[2][3], r6)
			r6 = fma(r9, W[3][2], r5)
			r5 = (r13 + W[0][4])
			r13 = (r12 + W[1][4])
			r12 = (r10 + W[2][4])
			r10 = fma(r7, W[3][3], r6)
			r6 = (r5 * W[7][1])
			r14 = (r5 * W[6][1])
			r5 = (r12 + 0)
			r12 = (r10 + W[3][4])
			r10 = fma(r13, W[7][2], r6)
			r6 = fma(r13, W[6][2], r14)
			r13 = (r8 * W[11][1])
			r14 = (r8 * W[8][1])
			r8 = fma(r5, W[7][3], r10)
			r10 = fma(r5, W[6][3], r6)
			r6 = fma(r9, W[11][2], r13)
			r13 = fma(r9, W[9][2], r11)
			r11 = fma(r9, W[8][2], r14)
			r9 = fma(r12, W[7][4], r8)
			r8 = fma(r12, W[6][4], r10)
			r12 = (1.0 / r9)
			r9 = fma(r7, W[11][3], r6)
			r6 = fma(r7, W[9][3], r13)
			r13 = fma(r7, W[8][3], r11)
			r11 = (r9 + W[11][4])
			r9 = (r6 + W[9][4])
			r6 = (r13 + W[8][4])
			r13 = (r8 * r12)
			r12 = (r13 * r11)
			r2 = r6
			r4 = r9
			r1 = r12
			r3 = r11
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

