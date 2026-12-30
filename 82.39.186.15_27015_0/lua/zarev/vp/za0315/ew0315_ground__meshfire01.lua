-- oink.industries
-- lua source: lua/zarev/vp/za0315/ew0315_ground__meshfire01.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48, r49, r50, r51, r52, r53, r54, r55, r56, r57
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
		r4 = i2f(K[4])
		if (not K[6]) then
		else
			r2 = A.EmtMat0Attr[2]
			r5 = A.EmtMat0Attr[3]
			r6 = A.EmtMat1Attr[2]
			r7 = A.EmtMat1Attr[3]
			r8 = A.EmtMat2Attr[2]
			r9 = A.EmtMat2Attr[3]
			r10 = (r2 * r2)
			r11 = A.RandomAttr[1]
			r12 = (r5 * r5)
			r13 = fma(r6, r6, r10)
			r10 = fma(r7, r7, r12)
			r12 = fma(r8, r8, r13)
			r13 = sqrt(r12)
			r14 = fma(r9, r9, r10)
			r10 = sqrt(r14)
			r15 = mn(0.0, r11)
			r16 = (r15 + (-0.0))
			r15 = clamp(r16, 0.0, 1.0)
			r16 = (r13 > 0.0)
			r13 = A.ScaleAttr[1]
			r17 = (r10 > 0.0)
			if r16 then
				r10 = rsq(r12)
				r12 = r10
			else
				r12 = 0
			end
			r10 = r12
			if r17 then
				r12 = rsq(r14)
				r4 = r12
			end
			if (not r16) then
				r10 = 0
			end
			r12 = r10
			r14 = (r15 + r13)
			if r16 then
				r15 = (r10 * r8)
				r13 = r15
			else
				r13 = 0
			end
			r15 = r13
			if r16 then
				r18 = (r10 * r6)
				r19 = r18
			else
				r19 = 0
			end
			r18 = r19
			if r16 then
				r16 = (r10 * r2)
				r12 = r16
			end
			r16 = r12
			if r17 then
				r10 = (r4 * r9)
				r20 = r10
			else
				r20 = 0
			end
			if r17 then
				r10 = (r4 * r7)
				r21 = r10
			else
				r21 = 0
			end
			if r17 then
				r17 = (r4 * r5)
				r4 = r17
			else
				r4 = 0
			end
			r17 = (1.0 / r3)
			r3 = (r1 * r17)
			r17 = A.RandomAttr[2]
			r10 = A.RandomAttr[3]
			r22 = (r11 * 2.0)
			r23 = (r11 + r17)
			r24 = (r17 + r10)
			r25 = (r11 + r10)
			r26 = fma(r23, 0.5, (-0.5))
			r23 = fma(r24, 0.5, (-0.5))
			r24 = fma(r25, 0.5, (-0.5))
			r25 = floor(r22)
			r22 = A.EmtMat2Attr[1]
			r27 = (r25 < 0.0)
			r28 = (r27 and 1.0 or 0.0)
			r27 = (r25 > 0.0)
			r25 = (r27 and 1.0 or 0.0)
			r27 = (r17 * 2.0)
			r29 = (0.0 - r28)
			r28 = (r29 + r25)
			r29 = floor(r27)
			r27 = (r10 * 2.0)
			r25 = (r3 + 0)
			r30 = floor(r27)
			r27 = (r3 + (-0.18000000715255737))
			r31 = (r3 + (-0.34999999403953552))
			r32 = (r1 + D[2][4])
			r33 = fma(r25, 4.7222221670327382, 0.37000000476837158)
			r34 = fma(r25, 4.7222221670327382, 0.37000000476837158)
			r35 = fma(r25, 4.7222221670327382, 0.37000000476837158)
			r25 = fma(1.3529413930272729, r27, 1.2200000286102295)
			r36 = fma(1.3529413930272729, r27, 1.2200000286102295)
			r37 = fma(1.3529413930272729, r27, 1.2200000286102295)
			r27 = (r3 + (-0.5899999737739563))
			r38 = (r29 < 0.0)
			r39 = (r38 and 1.0 or 0.0)
			r38 = fma(0.58333332298530383, r31, 1.4500000476837158)
			r40 = fma(0.58333332298530383, r31, 1.4500000476837158)
			r41 = fma(0.58333332298530383, r31, 1.4500000476837158)
			r31 = (r29 > 0.0)
			r29 = (r31 and 1.0 or 0.0)
			r31 = fma(0.26829270065575284, r27, 1.5900000333786011)
			r42 = (r30 < 0.0)
			r43 = (r42 and 1.0 or 0.0)
			r42 = fma(0.26829270065575284, r27, 1.5900000333786011)
			r44 = (r30 > 0.0)
			r30 = (r44 and 1.0 or 0.0)
			r44 = A.EmtMat0Attr[1]
			r45 = fma(0.26829270065575284, r27, 1.5900000333786011)
			r27 = (0.0 - r39)
			r39 = (r27 + r29)
			r27 = A.EmtMat1Attr[1]
			r29 = (0.0 - r43)
			r43 = (r29 + r30)
			r29 = A.LocalVecAttr[1]
			r30 = A.LocalVecAttr[2]
			r46 = A.LocalVecAttr[3]
			r47 = (r3 >= 0)
			r48 = (r47 and 1.0 or 0.0)
			r47 = (r26 * 0)
			r26 = (r3 >= 0.18000000715255737)
			r49 = (r26 and 1.0 or 0.0)
			r26 = (r23 * 0)
			r23 = fma(r48, (-0.37000000476837158), 0.37000000476837158)
			r50 = fma(r48, (-0.37000000476837158), 0.37000000476837158)
			r51 = fma(r48, (-0.37000000476837158), 0.37000000476837158)
			r52 = fma(r47, 2.0, 0)
			r47 = (0.0 - r49)
			r53 = fma(r48, r47, r48)
			r48 = (r1 < 0.0010000000474974513)
			r47 = (r24 * 0)
			r24 = fma(r26, 2.0, 0.0087266461923718452)
			r26 = fma(r34, r53, r50)
			r34 = fma(r33, r53, r23)
			r23 = fma(r47, 2.0, 0)
			r47 = (r32 * (-0.15200313166341733))
			r33 = exp2(r47)
			r47 = fma((-9.4912190572137671), r33, 9.4912190572137671)
			r33 = (0.0 - r47)
			r47 = (r32 + r33)
			r33 = (r47 * 9.9999976158147774)
			r47 = (r33 * 0)
			r33 = (r47 * 0)
			r50 = (r47 * (-1))
			r54 = (r47 * 0)
			r47 = (r32 * (-0.15200313166341733))
			r32 = exp2(r47)
			r47 = fma(r32, (-9.9999976158147774), 9.9999976158147774)
			r32 = fma(r47, r29, r33)
			r33 = fma(r47, r30, r50)
			r50 = fma(r47, r46, r54)
			r47 = (r1 * (-0.15200313166341733))
			r54 = exp2(r47)
			r47 = fma((-9.4912190572137671), r54, 9.4912190572137671)
			r54 = (0.0 - r47)
			r47 = (r1 + r54)
			r54 = (r47 * 9.9999976158147774)
			r47 = (r54 * 0)
			r54 = (r47 * 0)
			r55 = (r47 * (-1))
			r56 = (r47 * 0)
			r47 = (r1 * (-0.15200313166341733))
			r57 = exp2(r47)
			r47 = fma(r57, (-9.9999976158147774), 9.9999976158147774)
			r57 = fma(r47, r30, r55)
			r55 = fma(r47, r46, r56)
			r56 = fma(r47, r29, r54)
			r47 = r56
			r56 = r57
			r57 = r55
			if r48 then
				r48 = (r29 * r29)
				r55 = fma(r30, r30, r48)
				r48 = fma(r46, r46, r55)
				r55 = rsq(r48)
				r48 = (r55 * r29)
				r29 = (r55 * r30)
				r30 = (r55 * r46)
				r55 = fma(r48, (-0.0010000000474974513), r32)
				r48 = fma(r29, (-0.0010000000474974513), r33)
				r29 = fma(r30, (-0.0010000000474974513), r50)
				r47 = r55
				r56 = r48
				r57 = r29
			end
			r29 = (0.0 - r47)
			r47 = (r32 + r29)
			r29 = (0.0 - r56)
			r56 = (r33 + r29)
			r29 = fma(r35, r53, r51)
			r51 = (r3 >= 0.34999999403953552)
			r53 = (r51 and 1.0 or 0.0)
			r51 = (r39 * 0)
			r39 = (r43 * 0)
			r43 = A.InitRotateAttr[1]
			r35 = A.InitRotateAttr[2]
			r48 = A.InitRotateAttr[3]
			r55 = (r47 * r44)
			r30 = (0.0 - r57)
			r57 = (r50 + r30)
			r30 = (r47 * r27)
			r46 = (0.0 - r53)
			r54 = fma(r49, r46, r49)
			r46 = (r3 >= 0.5899999737739563)
			r49 = (r46 and 1.0 or 0.0)
			r46 = fma(r56, r2, r55)
			r55 = (r47 * r22)
			r47 = (r28 * 0)
			r28 = fma(r56, r6, r30)
			r30 = fma(r25, r54, r34)
			r25 = (0.0 - r49)
			r34 = fma(r53, r25, r53)
			r53 = fma(r57, r5, r46)
			r46 = fma(r36, r54, r26)
			r36 = fma(r56, r8, r55)
			r55 = fma(r57, r7, r28)
			r28 = fma(r37, r54, r29)
			r29 = fma(r38, r34, r30)
			r30 = (0.0 + r53)
			r53 = fma(r40, r34, r46)
			r46 = fma(r57, r9, r36)
			r36 = (0.0 + r55)
			r55 = fma(r41, r34, r28)
			r41 = A.ScaleAttr[2]
			r28 = (r24 * r39)
			r34 = A.ScaleAttr[3]
			r57 = (r30 * r30)
			r40 = (r39 * r35)
			r39 = (0.0 + r46)
			r46 = (r52 * r51)
			r38 = (r47 * r48)
			r37 = fma(r28, (-2.0), r24)
			r28 = fma(r36, r36, r57)
			r57 = A.ScaleAttr[4]
			r24 = fma(r40, (-2.0), r35)
			r40 = (r23 * r47)
			r47 = fma(r46, (-2.0), r52)
			r46 = (r51 * r43)
			r51 = fma(r38, (-2.0), r48)
			r38 = fma(r39, r39, r28)
			r28 = A.LocalPosAttr[1]
			r48 = A.LocalPosAttr[2]
			r52 = A.LocalPosAttr[3]
			r35 = (r3 >= 1)
			r3 = (r35 and 1.0 or 0.0)
			r35 = sqrt(r38)
			r38 = (r10 + (-0.5))
			r10 = (r17 + (-0.5))
			r17 = fma(r46, (-2.0), r43)
			r46 = (r11 + (-0.5))
			r11 = r30
			r30 = r36
			r36 = r39
			r39 = (0.0 - r3)
			r43 = fma(r49, r39, r49)
			r49 = fma(r40, (-2.0), r23)
			r23 = fma(r38, 0, r51)
			r51 = fma(r10, 6.2831854820251465, r24)
			r24 = fma(r46, 0, r17)
			r46 = fma(r31, r43, r29)
			r29 = (r35 < 0.0010000000474974513)
			r35 = fma(r42, r43, r53)
			r53 = fma(r45, r43, r55)
			r45 = fma(r49, r1, r23)
			r23 = fma(r37, r1, r51)
			r37 = fma(r47, r1, r24)
			if r29 then
				r29 = (r32 * r22)
				r47 = (r32 * r27)
				r1 = (r32 * r44)
				r24 = fma(r33, r8, r29)
				r29 = fma(r33, r6, r47)
				r47 = fma(r33, r2, r1)
				r1 = fma(r50, r9, r24)
				r24 = fma(r50, r7, r29)
				r29 = fma(r50, r5, r47)
				r47 = (0.0 + r1)
				r1 = (0.0 + r24)
				r24 = (0.0 + r29)
				r11 = r24
				r30 = r1
				r36 = r47
			end
			r47 = (r11 * r11)
			r1 = fma(r3, 1.7000000476837158, r46)
			r46 = fma(r3, 1.7000000476837158, r35)
			r35 = fma(r3, 1.7000000476837158, r53)
			r3 = (r30 * r13)
			r53 = (r36 * r19)
			r24 = fma(r30, r30, r47)
			r47 = fma(r32, r57, r28)
			r32 = fma(r33, r57, r48)
			r48 = (r14 * r1)
			r14 = fma(r50, r57, r52)
			r52 = (r53 == r3)
			r53 = fma(r36, r36, r24)
			r24 = (r47 * r22)
			r22 = rsq(r53)
			K[13] = (r48 * D[3][2])
			r48 = (r47 * r44)
			r44 = (r47 * r27)
			r47 = (r46 * r41)
			r46 = sin(r37)
			r41 = fma(r32, r8, r24)
			r8 = fma(r32, r2, r48)
			if r52 then
				r48 = fma(r20, 0.0010000000474974513, r13)
				r15 = r48
			end
			if r52 then
				r48 = fma(r4, 0.0010000000474974513, r12)
				r16 = r48
			end
			if r52 then
				r52 = fma(r21, 0.0010000000474974513, r19)
				r18 = r52
			end
			r52 = (r22 * r30)
			r30 = (r22 * r36)
			r36 = (r22 * r11)
			r11 = fma(r32, r6, r44)
			r6 = fma(r14, r5, r8)
			r8 = (0.0 - r15)
			r5 = (r52 * r8)
			r8 = cos(r45)
			r32 = (0.0 - r16)
			r44 = (r30 * r32)
			r32 = sin(r45)
			r45 = fma(r14, r7, r11)
			K[10] = (r6 + D[4][4])
			K[11] = (r47 * D[3][3])
			r47 = sin(r23)
			r6 = (0.0 - r18)
			r7 = (0.0 - r5)
			r5 = fma(r30, r6, r7)
			r6 = cos(r23)
			r23 = (0.0 - r15)
			r15 = (0.0 - r44)
			r44 = fma(r36, r23, r15)
			r23 = cos(r37)
			r37 = (0.0 - r18)
			r18 = (r36 * r37)
			r37 = (r35 * r34)
			r34 = (0.0 - r30)
			r35 = (r46 * r34)
			r34 = (r5 * r5)
			r15 = (0.0 - r16)
			r16 = (0.0 - r18)
			r18 = fma(r52, r15, r16)
			r15 = (0.0 - W[17][1])
			r16 = (K[10] + r15)
			K[18] = (r37 * D[3][4])
			r37 = fma(r44, r44, r34)
			r34 = fma(r14, r9, r41)
			K[14] = (r45 + D[5][4])
			r45 = (r8 * r6)
			r9 = (r8 * r23)
			r41 = (r16 * r16)
			r16 = fma(r18, r18, r37)
			r37 = (r8 * r47)
			r8 = rsq(r16)
			r16 = (0.0 - W[17][2])
			r14 = (K[14] + r16)
			K[17] = (r34 + D[6][4])
			r34 = (r32 * r6)
			r16 = (r32 * r47)
			r15 = (r47 * r23)
			r47 = (r32 * r23)
			r32 = fma(r14, r14, r41)
			r14 = (r6 * r23)
			r23 = (r9 * r52)
			r6 = (r9 * r30)
			r41 = (r9 * r36)
			r9 = (0.0 - r37)
			r7 = fma(r46, r34, r9)
			r9 = (r18 * r8)
			r18 = (r5 * r8)
			r5 = (r44 * r8)
			r8 = (0.0 - W[17][3])
			r44 = (K[17] + r8)
			r8 = (0.0 - r34)
			r34 = fma(r46, r37, r8)
			r37 = (r52 * r9)
			r8 = fma(r46, r16, r45)
			r11 = fma(r46, r45, r16)
			r16 = fma(r44, r44, r32)
			r32 = fma(r34, r5, r23)
			r23 = sqrt(r16)
			r16 = fma(r34, r9, r6)
			r6 = fma(r34, r18, r41)
			r41 = (r30 * r18)
			r34 = (r47 * r36)
			r44 = (0.0 - r37)
			r37 = fma(r30, r5, r44)
			r44 = (0.0 - r36)
			r45 = (r46 * r44)
			r44 = (r47 * r52)
			r22 = (r47 * r30)
			r30 = (r36 * r5)
			r47 = (0.0 - r41)
			r41 = fma(r36, r9, r47)
			r36 = fma(r8, r18, r34)
			K[9] = fma(r11, r37, r6)
			r6 = fma(r15, r18, r45)
			r45 = (0.0 - r52)
			r34 = (r46 * r45)
			r46 = fma(r8, r5, r44)
			r44 = fma(r8, r9, r22)
			r8 = (0.0 - r30)
			r30 = fma(r52, r18, r8)
			r52 = fma(r15, r9, r35)
			K[8] = fma(r11, r41, r32)
			K[20] = fma(r7, r37, r36)
			K[7] = fma(r14, r37, r6)
			r37 = fma(r15, r5, r34)
			K[22] = fma(r11, r30, r16)
			K[21] = fma(r7, r41, r46)
			K[19] = fma(r7, r30, r44)
			K[15] = fma(r14, r41, r37)
			K[16] = fma(r14, r30, r52)
			r52 = mn(r23, 3)
			K[12] = (r52 * 0.33333333333333331)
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[13] * r6)
			r6 = (K[11] * r8)
			r8 = (K[18] * r7)
			r7 = (r6 * K[9])
			r9 = (r6 * K[8])
			r10 = fma(r5, K[20], r7)
			r7 = (r6 * K[22])
			r6 = fma(r5, K[21], r9)
			r9 = fma(r8, K[7], r10)
			r10 = fma(r5, K[19], r7)
			r7 = fma(r8, K[15], r6)
			r6 = (0.0 + r9)
			r9 = fma(r8, K[16], r10)
			r8 = (0.0 + r7)
			r7 = fma(K[12], r6, K[10])
			r6 = (0.0 + r9)
			r9 = fma(K[12], r8, K[14])
			r8 = (r7 * W[0][1])
			r10 = (r7 * W[1][1])
			r5 = fma(K[12], r6, K[17])
			r6 = (r7 * W[2][1])
			r11 = fma(r9, W[0][2], r8)
			r8 = fma(r9, W[1][2], r10)
			r10 = (r7 * W[3][1])
			r12 = fma(r9, W[2][2], r6)
			r6 = fma(r5, W[0][3], r11)
			r11 = fma(r5, W[1][3], r8)
			r8 = fma(r9, W[3][2], r10)
			r10 = fma(r5, W[2][3], r12)
			r12 = (r6 + W[0][4])
			r6 = (r11 + W[1][4])
			r11 = fma(r5, W[3][3], r8)
			r8 = (r10 + W[2][4])
			r10 = (r12 * W[7][1])
			r13 = (r12 * W[6][1])
			r12 = (r11 + W[3][4])
			r11 = (r8 + 0.20000000298023224)
			r8 = fma(r6, W[7][2], r10)
			r10 = fma(r6, W[6][2], r13)
			r6 = (r7 * W[11][1])
			r13 = fma(r11, W[7][3], r8)
			r8 = (r7 * W[9][1])
			r14 = (r7 * W[8][1])
			r7 = fma(r11, W[6][3], r10)
			r10 = fma(r9, W[11][2], r6)
			r6 = fma(r12, W[7][4], r13)
			r13 = fma(r9, W[9][2], r8)
			r8 = (1.0 / r6)
			r6 = fma(r9, W[8][2], r14)
			r14 = fma(r12, W[6][4], r7)
			r7 = fma(r5, W[11][3], r10)
			r10 = fma(r5, W[9][3], r13)
			r13 = fma(r5, W[8][3], r6)
			r6 = (r7 + W[11][4])
			r7 = (r10 + W[9][4])
			r10 = (r14 * r8)
			r8 = (r13 + W[8][4])
			r13 = (r10 * r6)
			r2 = r8
			r3 = r7
			r1 = r13
			r4 = r6
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

