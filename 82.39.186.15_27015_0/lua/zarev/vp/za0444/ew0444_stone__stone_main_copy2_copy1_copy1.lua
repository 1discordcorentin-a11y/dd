-- oink.industries
-- lua source: lua/zarev/vp/za0444/ew0444_stone__stone_main_copy2_copy1_copy1.lua
local H = ...
local abs = H.abs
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48, r49, r50, r51, r52, r53, r54, r55, r56, r57, r58, r59, r60, r61, r62, r63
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
			r2 = (r1 + 0)
			r5 = A.EmtMat0Attr[2]
			r6 = A.EmtMat0Attr[3]
			r7 = A.EmtMat1Attr[2]
			r8 = A.EmtMat1Attr[3]
			r9 = A.EmtMat2Attr[2]
			r10 = A.EmtMat2Attr[3]
			r11 = (r4 * 1)
			r12 = A.ScaleAttr[1]
			r13 = (r5 * r5)
			r14 = fma(r2, 0.25, r11)
			r11 = (r6 * r6)
			r2 = fma(r7, r7, r13)
			r13 = floor(r14)
			r15 = (r14 * 6.28318548)
			r16 = fma(r8, r8, r11)
			r11 = fma(r9, r9, r2)
			r2 = sqrt(r11)
			r17 = fma(r10, r10, r16)
			r16 = cos(r15)
			r15 = (0.0 - r13)
			r13 = (r14 + r15)
			r15 = sqrt(r17)
			r14 = (r2 > 0.0)
			r2 = (r13 >= 0.5)
			r18 = (r2 and 1.0 or 0.0)
			r2 = fma(r13, (-0.004999999888241291), 1.0)
			r13 = fma(r16, 0.5, 0.5)
			r16 = (r15 > 0.0)
			r15 = r17
			if r14 then
				r19 = rsq(r11)
				r11 = r19
			else
				r11 = 0
			end
			r19 = fma(r13, (-0.004999999888241291), 1.0)
			r13 = fma(r18, (-0.004999999888241291), 0.004999999888241291)
			r18 = abs(r2)
			r2 = (r18 + (-0.0))
			r18 = r11
			r20 = mn(0.0, r4)
			if r16 then
				r21 = rsq(r17)
				r15 = r21
			end
			r21 = (r19 * 0)
			r19 = (0.0 - r13)
			r13 = (r19 + 1.0)
			if r14 then
				r19 = (r11 * r9)
				r17 = r19
			else
				r17 = 0
			end
			r19 = r17
			if r14 then
				r22 = (r11 * r7)
				r23 = r22
			else
				r23 = 0
			end
			r22 = r23
			if r14 then
				r23 = (r11 * r5)
				r18 = r23
			end
			r23 = (r20 + (-0.0))
			r20 = clamp(r23, 0.0, 1.0)
			r23 = fma(1, r2, r21)
			r2 = abs(r13)
			r13 = (r2 + (-0.0))
			r2 = r18
			if (not r14) then
				r22 = 0
			end
			r18 = r22
			if (not r14) then
				r2 = 0
			end
			if (not r16) then
				r14 = 0
			else
				r14 = 1
			end
			r21 = (r20 + r12)
			r20 = r14
			if r16 then
				r14 = (r15 * r10)
				r20 = r14
			end
			r14 = fma(0, r13, r23)
			if r16 then
				r23 = (r15 * r8)
				r13 = r23
			else
				r13 = 0
			end
			r23 = r13
			if r16 then
				r13 = (r15 * r6)
				r15 = r13
			else
				r15 = 0.004999999888241291
			end
			r13 = r15
			if (not r16) then
				r23 = 0
			end
			if (not r16) then
				r13 = 0
			end
			r16 = (1.0 / r3)
			r3 = (r1 * r16)
			r16 = A.RandomAttr[2]
			r15 = A.RandomAttr[3]
			r12 = A.EmtMat1Attr[1]
			r11 = (r4 + r16)
			r24 = (r16 + r15)
			r25 = (r4 + r15)
			r26 = fma(r11, 0.5, (-0.5))
			r11 = fma(r24, 0.5, (-0.5))
			r24 = fma(r25, 0.5, (-0.5))
			r25 = (r4 * 2.0)
			r27 = floor(r25)
			r25 = (r27 < 0.0)
			r28 = (r25 and 1.0 or 0.0)
			r25 = (r27 > 0.0)
			r27 = (r25 and 1.0 or 0.0)
			r25 = (0.0 - r28)
			r28 = (r25 + r27)
			r27 = A.EmtMat0Attr[1]
			r25 = (r16 * 2.0)
			r29 = (r15 * 2.0)
			r30 = floor(r25)
			r25 = floor(r29)
			r29 = (r3 + (-0.20000000298023224))
			r31 = (r28 * 0)
			r28 = (r3 + 0)
			r32 = (r3 + (-0.019999999552965164))
			r33 = fma(r29, 0, 1.2200000286102295)
			r34 = fma(r29, 0.075000222586083715, 1.0399999618530273)
			r35 = fma(r29, 0, 1.2200000286102295)
			r29 = fma(r28, 0, 1.2200000286102295)
			r36 = fma(r28, 17.500000093132261, 0.40000000596046448)
			r37 = fma(r28, 0, 1.2200000286102295)
			r28 = fma(0, r32, 1.2200000286102295)
			r38 = fma(8.5000010244548552, r32, 0.75)
			r39 = fma(0, r32, 1.2200000286102295)
			r32 = (r30 < 0.0)
			r40 = (r32 and 1.0 or 0.0)
			r32 = (r3 + (-0.039999999105930328))
			r41 = (r30 > 0.0)
			r30 = (r41 and 1.0 or 0.0)
			r41 = (r3 + (-0.079999998211860657))
			r42 = (r25 < 0.0)
			r43 = (r42 and 1.0 or 0.0)
			r42 = (r1 * (-0.058893721300315914))
			r44 = (r25 > 0.0)
			r25 = (r44 and 1.0 or 0.0)
			r44 = fma(0, r32, 1.2200000286102295)
			r45 = fma(1.7499998603016107, r32, 0.92000001668930054)
			r46 = fma(0, r32, 1.2200000286102295)
			r32 = A.EmtMat2Attr[1]
			r47 = fma(0, r41, 1.2200000286102295)
			r48 = fma(0.41666625274553887, r41, 0.99000000953674316)
			r49 = fma(0, r41, 1.2200000286102295)
			r41 = (0.0 - r40)
			r40 = (r41 + r30)
			r30 = (0.0 - r43)
			r43 = (r30 + r25)
			r30 = A.LocalVecAttr[1]
			r25 = A.LocalVecAttr[2]
			r41 = A.LocalVecAttr[3]
			r50 = (r26 * 0.001745329238474369)
			r26 = A.InitRotateAttr[1]
			r51 = A.InitRotateAttr[2]
			r52 = A.InitRotateAttr[3]
			r53 = (r1 + D[2][4])
			r54 = exp2(r42)
			r42 = (r3 >= 0)
			r55 = (r42 and 1.0 or 0.0)
			r42 = (r3 >= 0.019999999552965164)
			r56 = (r42 and 1.0 or 0.0)
			r42 = (r11 * 0.001745329238474369)
			r11 = fma(r55, (-1.2200000286102295), 1.2200000286102295)
			r57 = fma(r55, (-0.40000000596046448), 0.40000000596046448)
			r58 = fma(r55, (-1.2200000286102295), 1.2200000286102295)
			r59 = (0.0 - r56)
			r60 = fma(r55, r59, r55)
			r55 = (r24 * 0.001745329238474369)
			r24 = fma(r50, 2.0, 0)
			r50 = fma(r42, 2.0, 0.0087266461923718452)
			r42 = fma(r54, (-24.99998658896212), 24.99998658896212)
			r54 = fma(r29, r60, r11)
			r11 = fma(r36, r60, r57)
			r36 = fma(r37, r60, r58)
			r37 = (r40 * 0)
			r40 = fma(r55, 2.0, 0)
			r55 = (r53 * (-1))
			r58 = exp2(r55)
			r55 = fma((-1.4426950199999999), r58, 1.4426950199999999)
			r58 = (0.0 - r55)
			r55 = (r53 + r58)
			r58 = (r55 * 2)
			r55 = (r58 * 0)
			r58 = (r55 * 0)
			r60 = (r55 * (-1))
			r57 = (r55 * 0)
			r55 = (r53 * (-1))
			r53 = exp2(r55)
			r55 = fma(r53, (-2), 2)
			r53 = (r1 < 0.0010000000474974513)
			r29 = fma(r55, r30, r58)
			r58 = fma(r55, r25, r60)
			r60 = fma(r55, r41, r57)
			r55 = (r3 >= 0.039999999105930328)
			r57 = (r55 and 1.0 or 0.0)
			r55 = (r1 * (-1))
			r59 = exp2(r55)
			r55 = fma((-1.4426950199999999), r59, 1.4426950199999999)
			r59 = (0.0 - r55)
			r55 = (r1 + r59)
			r59 = (r55 * 2)
			r55 = (r59 * 0)
			r59 = (r55 * 0)
			r61 = (r55 * (-1))
			r62 = (r55 * 0)
			r55 = (r1 * (-1))
			r1 = exp2(r55)
			r55 = fma(r1, (-2), 2)
			r1 = fma(r55, r25, r61)
			r61 = (0.0 - r57)
			r63 = fma(r56, r61, r56)
			r61 = fma(r55, r41, r62)
			r62 = fma(r55, r30, r59)
			r55 = r62
			r62 = r1
			r1 = r61
			if r53 then
				r53 = (r30 * r30)
				r61 = fma(r25, r25, r53)
				r53 = fma(r41, r41, r61)
				r61 = rsq(r53)
				r53 = (r61 * r30)
				r30 = (r61 * r25)
				r25 = (r61 * r41)
				r41 = fma(r53, (-0.0010000000474974513), r29)
				r53 = fma(r30, (-0.0010000000474974513), r58)
				r30 = fma(r25, (-0.0010000000474974513), r60)
				r55 = r41
				r62 = r53
				r1 = r30
			end
			r30 = (0.0 - r55)
			r55 = (r29 + r30)
			r30 = fma(r28, r63, r54)
			r54 = fma(r38, r63, r11)
			r11 = fma(r39, r63, r36)
			r63 = (0.0 - r62)
			r62 = (r58 + r63)
			r63 = (r43 * 1)
			r43 = (r55 * r27)
			r36 = (0.0 - r1)
			r1 = (r60 + r36)
			r36 = (r55 * r12)
			r39 = (r40 * r31)
			r38 = (r31 * r52)
			r31 = (r3 >= 0.079999998211860657)
			r28 = (r31 and 1.0 or 0.0)
			r31 = fma(r62, r5, r43)
			r43 = (r55 * r32)
			r55 = fma(r62, r7, r36)
			r36 = fma(r39, (-2.0), r40)
			r40 = fma(r38, (-2.0), r52)
			r52 = (0.0 - r28)
			r38 = fma(r57, r52, r57)
			r52 = fma(r1, r6, r31)
			r31 = fma(r62, r9, r43)
			r43 = fma(r1, r8, r55)
			r55 = (r50 * r63)
			r62 = fma(r44, r38, r30)
			r30 = (0.0 + r52)
			r52 = fma(r45, r38, r54)
			r45 = fma(r46, r38, r11)
			r11 = fma(r1, r10, r31)
			r31 = A.ScaleAttr[4]
			r1 = (0.0 + r43)
			r43 = (r24 * r37)
			r38 = (r30 * r30)
			r46 = (r37 * r26)
			r37 = fma(r55, (-2.0), r50)
			r55 = (0.0 + r11)
			r11 = (r15 + (-0.5))
			r15 = fma(r43, (-2.0), r24)
			r43 = fma(r1, r1, r38)
			r38 = A.LocalPosAttr[1]
			r24 = A.LocalPosAttr[2]
			r50 = A.LocalPosAttr[3]
			r54 = fma(r46, (-2.0), r26)
			r46 = (r63 * r51)
			r63 = (r3 >= 0.20000000298023224)
			r26 = (r63 and 1.0 or 0.0)
			r63 = fma(r11, 0, r40)
			r11 = fma(r55, r55, r43)
			r43 = (r16 + (-0.5))
			r16 = sqrt(r11)
			r11 = fma(r46, (-2.0), r51)
			r46 = A.ScaleAttr[2]
			r51 = (0.0 - r26)
			r40 = fma(r28, r51, r28)
			r28 = A.ScaleAttr[3]
			r51 = (r3 >= 0.60000002384185791)
			r3 = (r51 and 1.0 or 0.0)
			r51 = (r4 + (-0.5))
			r4 = fma(r43, 6.2831854820251465, r11)
			r11 = fma(r36, r42, r63)
			r63 = fma(r47, r40, r62)
			r62 = (0.0 - r3)
			r47 = fma(r26, r62, r26)
			r62 = fma(r48, r40, r52)
			r52 = (r16 < 0.0010000000474974513)
			r16 = fma(r49, r40, r45)
			r40 = fma(r51, 0, r54)
			r51 = fma(r37, r42, r4)
			r4 = fma(r33, r47, r63)
			r63 = fma(r34, r47, r62)
			r62 = fma(r29, r31, r38)
			r38 = fma(r35, r47, r16)
			r16 = fma(r15, r42, r40)
			r15 = fma(r58, r31, r24)
			r24 = fma(r60, r31, r50)
			r31 = r30
			r30 = r55
			r55 = r1
			if r52 then
				r52 = (r29 * r32)
				r1 = (r29 * r12)
				r50 = (r29 * r27)
				r29 = fma(r58, r9, r52)
				r52 = fma(r58, r7, r1)
				r1 = fma(r58, r5, r50)
				r58 = fma(r60, r10, r29)
				r29 = fma(r60, r8, r52)
				r52 = fma(r60, r6, r1)
				r1 = (0.0 + r58)
				r58 = (0.0 + r29)
				r29 = (0.0 + r52)
				r31 = r29
				r30 = r1
				r55 = r58
			end
			r58 = (r31 * r31)
			r1 = A.EmtMat0Attr[4]
			r29 = fma(r3, 1.2200000286102295, r4)
			r4 = A.EmtMat1Attr[4]
			r52 = fma(r3, 1.0700000524520874, r63)
			r63 = fma(r3, 1.2200000286102295, r38)
			r3 = (r30 * r22)
			r38 = (r17 * r55)
			r60 = fma(r55, r55, r58)
			r58 = (r62 * r27)
			r27 = (r62 * r12)
			r12 = (r21 * r29)
			r29 = (r3 == r38)
			r3 = fma(r30, r30, r60)
			r60 = fma(r15, r5, r58)
			r5 = rsq(r3)
			r3 = fma(r15, r7, r27)
			r27 = (r63 * r28)
			r28 = (r62 * r32)
			r62 = (r52 * r46)
			r46 = (r14 * r12)
			r12 = fma(r24, r6, r60)
			r6 = fma(r24, r8, r3)
			r8 = A.EmtMat2Attr[4]
			r3 = fma(r15, r9, r28)
			r15 = r2
			if r29 then
				r9 = fma(r20, 0.0010000000474974513, r17)
				r19 = r9
			end
			if r29 then
				r9 = fma(r13, 0.0010000000474974513, r2)
				r15 = r9
			end
			if r29 then
				r29 = fma(r23, 0.0010000000474974513, r22)
				r18 = r29
			end
			r29 = (r5 * r55)
			r55 = (r5 * r30)
			r30 = (r5 * r31)
			K[10] = (r12 + r1)
			K[9] = (r6 + r4)
			r4 = fma(r24, r10, r3)
			r24 = (0.0 - r19)
			r10 = (r29 * r24)
			r24 = (0.0 - r15)
			r3 = (r55 * r24)
			K[8] = (r46 * D[3][2])
			r46 = (0.0 - W[17][1])
			r24 = (K[10] + r46)
			r46 = (0.0 - W[17][2])
			r6 = (K[9] + r46)
			r46 = (0.0 - r18)
			r1 = (0.0 - r10)
			r10 = fma(r55, r46, r1)
			r46 = sin(r16)
			r1 = (0.0 - r19)
			r19 = (0.0 - r3)
			r3 = fma(r30, r1, r19)
			r19 = cos(r11)
			r1 = (r14 * r62)
			r62 = cos(r16)
			r16 = (0.0 - r18)
			r18 = (r30 * r16)
			r16 = (r24 * r24)
			r24 = cos(r51)
			r12 = (r10 * r10)
			r31 = sin(r51)
			r51 = (r14 * r27)
			K[19] = (r4 + r8)
			r8 = (0.0 - r15)
			r15 = (0.0 - r18)
			r18 = fma(r29, r8, r15)
			r15 = fma(r6, r6, r16)
			r16 = sin(r11)
			r11 = fma(r3, r3, r12)
			r12 = (r46 * r19)
			r6 = (0.0 - W[17][3])
			r8 = (K[19] + r6)
			K[16] = (r51 * D[3][4])
			r51 = (r19 * r62)
			r6 = fma(r18, r18, r11)
			r11 = (r46 * r24)
			r4 = rsq(r6)
			r6 = (r62 * r24)
			r14 = (r19 * r24)
			r24 = (r46 * r31)
			r46 = (r31 * r62)
			r62 = fma(r8, r8, r15)
			r8 = (r31 * r19)
			r19 = sqrt(r62)
			r62 = fma(r16, r6, r24)
			r31 = (0.0 - r46)
			r15 = fma(r16, r11, r31)
			r31 = (0.0 - r11)
			r11 = fma(r16, r46, r31)
			K[11] = (r1 * D[3][3])
			r1 = fma(r16, r24, r6)
			r24 = (r18 * r4)
			r18 = (r10 * r4)
			r10 = (r62 * r30)
			r6 = (r62 * r55)
			r46 = mn(r19, 1)
			r19 = (r3 * r4)
			r4 = (r62 * r29)
			r62 = (r29 * r24)
			r3 = fma(r14, r18, r10)
			r10 = (r51 * r30)
			K[7] = (r46 * 1)
			r46 = fma(r14, r24, r6)
			r6 = fma(r14, r19, r4)
			r14 = (r51 * r29)
			r4 = (0.0 - r62)
			r62 = fma(r55, r19, r4)
			r4 = (r55 * r18)
			r31 = (r30 * r19)
			r27 = (0.0 - r18)
			r5 = fma(r16, r27, r10)
			r27 = (r51 * r55)
			r51 = (r11 * r30)
			r10 = (r11 * r55)
			r55 = (r11 * r29)
			r11 = (0.0 - r19)
			r22 = fma(r16, r11, r14)
			r11 = (0.0 - r4)
			r4 = fma(r30, r24, r11)
			r11 = (0.0 - r31)
			r31 = fma(r29, r18, r11)
			K[20] = fma(r12, r62, r5)
			r5 = (0.0 - r24)
			r11 = fma(r16, r5, r27)
			r5 = fma(r8, r18, r51)
			r51 = fma(r8, r19, r55)
			r55 = fma(r8, r24, r10)
			K[15] = fma(r15, r62, r3)
			K[24] = fma(r15, r4, r6)
			K[18] = fma(r15, r31, r46)
			r15 = (K[10] * W[11][1])
			K[17] = fma(r12, r4, r22)
			K[13] = fma(r12, r31, r11)
			K[23] = fma(r1, r62, r5)
			r62 = (K[10] * W[10][1])
			r5 = fma(K[9], W[11][2], r15)
			K[14] = fma(r1, r4, r51)
			r51 = fma(K[9], W[10][2], r62)
			r62 = fma(K[19], W[11][3], r5)
			K[12] = fma(r1, r31, r55)
			r31 = fma(K[19], W[10][3], r51)
			r51 = (r62 + W[11][4])
			r62 = (r31 + W[10][4])
			r31 = fma(0.0, r62, r51)
			r55 = fma(0.0, r51, r62)
			r62 = (1.0 / r31)
			r31 = (r55 * (-0.05000000074505806))
			r51 = (0.0 - r62)
			r1 = fma(r31, r51, (-0.05000000074505806))
			r31 = (0.0 - r1)
			r1 = (r55 + r31)
			r55 = (r62 * r1)
			r1 = (0.0 - W[18][2])
			r62 = fma(r55, W[18][4], r1)
			r55 = (1.0 / r62)
			r62 = (0.0 - W[18][3])
			r1 = fma(r55, r62, (-0.5))
			r55 = (r1 * 2)
			r1 = clamp(r55, 0.0, 1.0)
			K[22] = (r1 <= 0.0)
			if (not K[22]) then
			else
				K[21] = (W[18][2] * 5.0)
			end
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0.10000000149011612, r6)
			r6 = (K[8] * r8)
			r8 = (K[11] * r5)
			r5 = (K[16] * r7)
			r7 = (r8 * K[20])
			r9 = fma(r6, K[15], r7)
			r7 = (r8 * K[17])
			r10 = (r8 * K[13])
			r8 = fma(r5, K[23], r9)
			r9 = fma(r6, K[24], r7)
			r7 = fma(r6, K[18], r10)
			r6 = (0.0 + r8)
			r8 = fma(r5, K[14], r9)
			r9 = fma(r5, K[12], r7)
			r5 = fma(K[7], r6, K[10])
			r6 = (0.0 + r8)
			r8 = (0.0 + r9)
			r9 = fma(K[7], r6, K[9])
			r6 = (r5 * W[0][1])
			r7 = fma(K[7], r8, K[19])
			r8 = (r5 * W[1][1])
			r10 = fma(r9, W[0][2], r6)
			r6 = (r5 * W[2][1])
			r11 = fma(r9, W[1][2], r8)
			r8 = fma(r7, W[0][3], r10)
			r10 = fma(r9, W[2][2], r6)
			r6 = fma(r7, W[1][3], r11)
			r11 = (r8 + W[0][4])
			r8 = fma(r7, W[2][3], r10)
			r10 = (r5 * W[3][1])
			r12 = (r6 + W[1][4])
			r6 = (r11 * W[6][1])
			r13 = (r8 + W[2][4])
			r8 = (r11 * W[7][1])
			r11 = fma(r9, W[3][2], r10)
			r10 = fma(r12, W[6][2], r6)
			r6 = (r5 * W[11][1])
			r14 = (r13 + (-0.05000000074505806))
			r13 = fma(r12, W[7][2], r8)
			r8 = fma(r7, W[3][3], r11)
			r11 = (r5 * W[8][1])
			r12 = fma(r9, W[11][2], r6)
			r6 = fma(r14, W[6][3], r10)
			r10 = fma(r14, W[7][3], r13)
			r13 = (r8 + W[3][4])
			r8 = (r5 * W[9][1])
			r5 = fma(r9, W[8][2], r11)
			r11 = fma(r7, W[11][3], r12)
			r12 = fma(r13, W[7][4], r10)
			r10 = fma(r9, W[9][2], r8)
			r9 = (1.0 / r12)
			r12 = fma(r13, W[6][4], r6)
			r6 = fma(r7, W[9][3], r10)
			r10 = fma(r7, W[8][3], r5)
			r5 = (r11 + W[11][4])
			r11 = (r12 * r9)
			r4 = r5
			r12 = (r6 + W[9][4])
			r6 = (r10 + W[8][4])
			r3 = r12
			r2 = r6
			r6 = (r11 * r5)
			r1 = r6
			if (not K[22]) then
			else
				r1 = K[21]
				r2 = 0
				r3 = 0
			end
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

