-- oink.industries
-- lua source: lua/zarev/vp/za0523/ew0523_bullet__smoke_m.lua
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
			r13 = (r4 * r4)
			r14 = (r2 * r2)
			r15 = (r5 * r5)
			r16 = fma(r6, r6, r13)
			r13 = fma(r7, r7, r14)
			r14 = fma(r8, r8, r15)
			r15 = fma(r9, r9, r16)
			r16 = fma(r10, r10, r13)
			r13 = sqrt(r15)
			r17 = fma(r11, r11, r14)
			r14 = sqrt(r16)
			r18 = mn(0.0, r12)
			r19 = sqrt(r17)
			r20 = (r18 + (-0.0))
			r18 = clamp(r20, 0.0, 1.0)
			r20 = (r13 > 0.0)
			r13 = A.ScaleAttr[1]
			r21 = (r14 > 0.0)
			r22 = (r19 > 0.0)
			r23 = r15
			r24 = r19
			r19 = r14
			if r20 then
				r14 = rsq(r15)
				r23 = r14
			end
			r14 = r23
			if r21 then
				r15 = rsq(r16)
				r16 = r15
			else
				r16 = 0
			end
			r15 = r16
			if r22 then
				r16 = rsq(r17)
				r24 = r16
			end
			if (not r21) then
				r15 = 0
			end
			r16 = r15
			if (not r22) then
				r19 = 0
			end
			r17 = r19
			r19 = (r18 + r13)
			if r20 then
				r13 = (r23 * r4)
				r18 = r13
			else
				r18 = 0
			end
			if r20 then
				r13 = (r23 * r6)
				r25 = r13
			else
				r25 = 0
			end
			if r20 then
				r20 = (r23 * r9)
				r23 = r20
			else
				r23 = 0
			end
			if r21 then
				r20 = (r15 * r2)
				r13 = r20
			else
				r13 = 0
			end
			r20 = r13
			if r21 then
				r26 = (r15 * r7)
				r27 = r26
			else
				r27 = 0
			end
			r26 = r27
			if r21 then
				r21 = (r15 * r10)
				r16 = r21
			end
			r21 = r16
			if r22 then
				r15 = (r24 * r5)
				r28 = r15
			else
				r28 = 0
			end
			if r22 then
				r15 = (r24 * r8)
				r17 = r15
			end
			if r22 then
				r15 = (r24 * r11)
				r14 = r15
			end
			r15 = r14
			if (not r22) then
				r15 = 0
			end
			r22 = (1.0 / r3)
			r3 = (r1 * r22)
			r22 = A.RandomAttr[2]
			r14 = A.RandomAttr[3]
			r24 = (r12 + r22)
			r29 = (r22 + r14)
			r30 = (r12 + r14)
			r31 = fma(r24, 0.5, (-0.5))
			r24 = fma(r29, 0.5, (-0.5))
			r29 = fma(r30, 0.5, (-0.5))
			r30 = (r12 * 2.0)
			r32 = floor(r30)
			r30 = (r22 * 2.0)
			r33 = floor(r30)
			r30 = (r3 + 0)
			r34 = (r14 * 2.0)
			r35 = floor(r34)
			r34 = fma(r30, 6.4285712309029641, 0)
			r36 = fma(r30, 6.4285712309029641, 0)
			r37 = fma(r30, 6.4285712309029641, 0)
			r30 = (r32 < 0.0)
			r38 = (r30 and 1.0 or 0.0)
			r30 = (r3 + (-0.18000000715255737))
			r39 = (r32 > 0.0)
			r32 = (r39 and 1.0 or 0.0)
			r39 = (r33 < 0.0)
			r40 = (r39 and 1.0 or 0.0)
			r39 = (r33 > 0.0)
			r33 = (r39 and 1.0 or 0.0)
			r39 = (r3 + (-0.47999998927116394))
			r41 = (r3 + (-0.070000000298023224))
			r42 = (0.0 - r38)
			r38 = (r42 + r32)
			r32 = fma(r30, 0.9393334948619303, 0.81819999217987061)
			r42 = fma(r30, 0.9393334948619303, 0.81819999217987061)
			r43 = fma(r30, 0.9393334948619303, 0.81819999217987061)
			r30 = (r35 < 0.0)
			r44 = (r30 and 1.0 or 0.0)
			r30 = fma(r39, 0.28846148666016558, 1.1000000238418579)
			r45 = fma(r39, 0.28846148666016558, 1.1000000238418579)
			r46 = fma(r39, 0.28846148666016558, 1.1000000238418579)
			r39 = (r35 > 0.0)
			r35 = (r39 and 1.0 or 0.0)
			r39 = fma(3.3472725559709593, r41, 0.44999998807907104)
			r47 = fma(3.3472725559709593, r41, 0.44999998807907104)
			r48 = fma(3.3472725559709593, r41, 0.44999998807907104)
			r41 = (0.0 - r40)
			r40 = (r41 + r33)
			r33 = A.LocalVecAttr[1]
			r41 = A.LocalVecAttr[2]
			r49 = A.LocalVecAttr[3]
			r50 = (r1 + D[2][4])
			r51 = (0.0 - r44)
			r44 = (r51 + r35)
			r51 = (r3 >= 0)
			r35 = (r51 and 1.0 or 0.0)
			r51 = (r31 * 0.01745329238474369)
			r31 = (r24 * 0)
			r24 = (r29 * 0)
			r29 = fma(r51, 2.0, 0.052359879016876221)
			r51 = (r3 >= 0.070000000298023224)
			r52 = (r51 and 1.0 or 0.0)
			r51 = fma(r31, 2.0, 0)
			r31 = fma(r24, 2.0, 0)
			r24 = fma(r35, 0, 0)
			r53 = fma(r35, 0, 0)
			r54 = fma(r35, 0, 0)
			r55 = (0.0 - r52)
			r56 = fma(r35, r55, r35)
			r55 = (r50 * (-0.089267341756292667))
			r35 = exp2(r55)
			r55 = fma((-16.161509815523335), r35, 16.161509815523335)
			r35 = (0.0 - r55)
			r55 = (r50 + r35)
			r35 = (r55 * 16.666666004392862)
			r55 = (r35 * 0.001500000013038516)
			r35 = (r55 * 0)
			r57 = (r55 * (-0.10000000149011612))
			r58 = (r55 * 0)
			r55 = (r57 * r27)
			r59 = (r57 * r17)
			r60 = (r57 * r25)
			r57 = fma(r34, r56, r24)
			r24 = fma(r36, r56, r53)
			r36 = fma(r35, r13, r55)
			r55 = fma(r35, r28, r59)
			r59 = fma(r35, r18, r60)
			r60 = (r50 * (-0.089267341756292667))
			r50 = exp2(r60)
			r60 = fma(r50, (-16.666666004392862), 16.666666004392862)
			r50 = (r1 * (-0.089267341756292667))
			r35 = exp2(r50)
			r50 = fma((-16.161509815523335), r35, 16.161509815523335)
			r35 = (0.0 - r50)
			r50 = (r1 + r35)
			r35 = (r50 * 16.666666004392862)
			r50 = (r35 * 0.001500000013038516)
			r35 = (r50 * 0)
			r53 = (r50 * (-0.10000000149011612))
			r34 = (r50 * 0)
			r50 = (r53 * r25)
			r25 = fma(r37, r56, r54)
			r37 = fma(r58, r23, r59)
			r59 = fma(r58, r16, r36)
			r36 = fma(r35, r18, r50)
			r18 = (r53 * r27)
			r50 = (r53 * r17)
			r53 = fma(r58, r15, r55)
			r55 = (r1 < 0.0010000000474974513)
			r58 = fma(r35, r13, r18)
			r18 = fma(r35, r28, r50)
			r50 = fma(r60, r33, r37)
			r37 = fma(r60, r41, r59)
			r59 = fma(r34, r23, r36)
			r36 = fma(r60, r49, r53)
			r53 = fma(r34, r16, r58)
			r58 = fma(r34, r15, r18)
			r18 = (r1 * (-0.089267341756292667))
			r34 = exp2(r18)
			r18 = fma(r34, (-16.666666004392862), 16.666666004392862)
			r34 = fma(r18, r49, r58)
			r58 = r34
			r34 = fma(r18, r41, r53)
			r53 = fma(r18, r33, r59)
			r59 = r53
			r53 = r34
			if r55 then
				r55 = (r33 * r33)
				r34 = fma(r41, r41, r55)
				r55 = fma(r49, r49, r34)
				r34 = rsq(r55)
				r55 = (r34 * r33)
				r33 = (r34 * r41)
				r41 = (r34 * r49)
				r34 = fma(r55, (-0.0010000000474974513), r50)
				r55 = fma(r33, (-0.0010000000474974513), r37)
				r33 = fma(r41, (-0.0010000000474974513), r36)
				r59 = r34
				r53 = r55
				r58 = r33
			end
			r33 = (0.0 - r59)
			r59 = (r50 + r33)
			r33 = A.InitRotateAttr[1]
			r55 = A.InitRotateAttr[2]
			r34 = A.InitRotateAttr[3]
			r41 = (0.0 - r53)
			r53 = (r37 + r41)
			r41 = (r3 >= 0.18000000715255737)
			r49 = (r41 and 1.0 or 0.0)
			r41 = (r40 * 0)
			r40 = (0.0 - r58)
			r58 = (r36 + r40)
			r40 = (r59 * r4)
			r18 = (r3 >= 0.47999998927116394)
			r60 = (r18 and 1.0 or 0.0)
			r18 = (r59 * r6)
			r23 = (0.0 - r49)
			r35 = fma(r52, r23, r52)
			r52 = (r59 * r9)
			r59 = (r44 * 0)
			r44 = fma(r53, r2, r40)
			r40 = (r38 * 0)
			r38 = fma(r53, r7, r18)
			r18 = fma(r39, r35, r57)
			r57 = (0.0 - r60)
			r39 = fma(r49, r57, r49)
			r49 = fma(r47, r35, r24)
			r24 = fma(r58, r5, r44)
			r44 = fma(r48, r35, r25)
			r35 = fma(r53, r10, r52)
			r53 = fma(r58, r8, r38)
			r38 = fma(r32, r39, r18)
			r32 = fma(r42, r39, r49)
			r42 = (0.0 + r24)
			r24 = (r29 * r41)
			r49 = fma(r43, r39, r44)
			r39 = fma(r58, r11, r35)
			r58 = (0.0 + r53)
			r53 = (r41 * r33)
			r41 = (r42 * r42)
			r35 = fma(r24, (-2.0), r29)
			r29 = A.ScaleAttr[2]
			r24 = (r59 * r55)
			r44 = (0.0 + r39)
			r39 = (r40 * r34)
			r43 = fma(r53, (-2.0), r33)
			r33 = fma(r58, r58, r41)
			r41 = A.ScaleAttr[3]
			r53 = (r3 >= 1)
			r3 = (r53 and 1.0 or 0.0)
			r53 = A.ScaleAttr[4]
			r18 = fma(r24, (-2.0), r55)
			r55 = fma(r44, r44, r33)
			r33 = fma(r39, (-2.0), r34)
			r34 = sqrt(r55)
			r55 = (r51 * r59)
			r59 = A.LocalPosAttr[1]
			r39 = A.LocalPosAttr[2]
			r24 = A.LocalPosAttr[3]
			r52 = (0.0 - r3)
			r25 = fma(r60, r52, r60)
			r60 = (r31 * r40)
			r40 = (r12 + (-0.5))
			r12 = (r22 + (-0.5))
			r22 = (r14 + (-0.5))
			r14 = fma(r55, (-2.0), r51)
			r51 = fma(r30, r25, r38)
			r30 = fma(r60, (-2.0), r31)
			r31 = fma(r40, 6.2831854820251465, r43)
			r40 = fma(r12, 0, r18)
			r12 = fma(r22, 0, r33)
			r22 = fma(r45, r25, r32)
			r45 = (r34 < 0.0010000000474974513)
			r34 = fma(r46, r25, r49)
			r46 = fma(r35, r1, r31)
			r31 = fma(r14, r1, r40)
			r14 = fma(r30, r1, r12)
			r12 = fma(r3, 1.25, r51)
			r51 = fma(r3, 1.25, r22)
			r22 = fma(r3, 1.25, r34)
			r3 = r42
			r42 = r58
			r58 = r44
			if r45 then
				r45 = (r50 * r9)
				r44 = (r50 * r6)
				r34 = (r50 * r4)
				r30 = fma(r37, r10, r45)
				r45 = fma(r37, r7, r44)
				r44 = fma(r37, r2, r34)
				r34 = fma(r36, r11, r30)
				r30 = fma(r36, r8, r45)
				r45 = fma(r36, r5, r44)
				r44 = (0.0 + r34)
				r34 = (0.0 + r30)
				r30 = (0.0 + r45)
				r3 = r30
				r42 = r34
				r58 = r44
			end
			r44 = (r3 * r3)
			r34 = (r16 * r42)
			r30 = (r27 * r58)
			r45 = fma(r36, r53, r24)
			r24 = A.EmtMat0Attr[4]
			r36 = fma(r50, r53, r59)
			r50 = A.EmtMat1Attr[4]
			r59 = fma(r42, r42, r44)
			r44 = (r30 == r34)
			r34 = fma(r37, r53, r39)
			r39 = A.EmtMat2Attr[4]
			r37 = (r36 * r4)
			r4 = fma(r58, r58, r59)
			r59 = (r36 * r6)
			r6 = rsq(r4)
			r4 = (r36 * r9)
			r36 = fma(r34, r2, r37)
			r37 = (r22 * r41)
			if r44 then
				r22 = fma(r15, 0.0010000000474974513, r16)
				r21 = r22
			end
			r22 = fma(r34, r7, r59)
			if r44 then
				r59 = fma(r28, 0.0010000000474974513, r13)
				r20 = r59
			end
			r59 = fma(r45, r5, r36)
			r36 = cos(r31)
			if r44 then
				r44 = fma(r17, 0.0010000000474974513, r27)
				r26 = r44
			end
			r44 = fma(r34, r10, r4)
			r34 = cos(r14)
			K[20] = (r37 * D[3][4])
			r37 = (r6 * r42)
			r42 = (r6 * r58)
			r58 = fma(r45, r8, r22)
			r22 = (r6 * r3)
			K[9] = (r59 + r24)
			r59 = sin(r31)
			r31 = fma(r45, r11, r44)
			r11 = (0.0 - r21)
			r45 = (r37 * r11)
			r11 = (0.0 - r20)
			r44 = (r42 * r11)
			K[14] = (r58 + r50)
			r50 = (0.0 - W[17][1])
			r58 = (K[9] + r50)
			r50 = (r19 * r12)
			r19 = (0.0 - r26)
			r12 = (0.0 - r45)
			r45 = fma(r42, r19, r12)
			r19 = cos(r46)
			r12 = (0.0 - r21)
			r21 = (0.0 - r44)
			r44 = fma(r22, r12, r21)
			r12 = sin(r46)
			r46 = (0.0 - r26)
			r26 = (r22 * r46)
			r46 = (0.0 - W[17][2])
			r21 = (K[14] + r46)
			r46 = (r58 * r58)
			r58 = (r51 * r29)
			r51 = (r45 * r45)
			K[7] = (r50 * D[3][2])
			r50 = (0.0 - r20)
			r20 = (0.0 - r26)
			r26 = fma(r37, r50, r20)
			r20 = (r36 * r34)
			r50 = fma(r21, r21, r46)
			r46 = (r59 * r34)
			r21 = fma(r44, r44, r51)
			K[16] = (r31 + r39)
			r39 = sin(r14)
			r14 = (r12 * r36)
			r31 = (r19 * r34)
			r51 = (r12 * r34)
			K[13] = (r58 * D[3][3])
			r58 = fma(r26, r26, r21)
			r21 = (r36 * r19)
			r36 = rsq(r58)
			r58 = (r59 * r19)
			r19 = (r59 * r12)
			r59 = (0.0 - W[17][3])
			r12 = (K[16] + r59)
			r59 = (r31 * r37)
			r34 = (0.0 - r58)
			r29 = fma(r39, r14, r34)
			r34 = fma(r39, r21, r19)
			r11 = (0.0 - r14)
			r14 = fma(r39, r58, r11)
			r11 = fma(r39, r19, r21)
			r19 = fma(r12, r12, r50)
			r50 = (r31 * r22)
			r12 = sqrt(r19)
			r19 = (r45 * r36)
			r45 = (r34 * r22)
			r21 = (r26 * r36)
			r26 = (r44 * r36)
			r44 = (r31 * r42)
			r31 = (r34 * r37)
			r36 = (0.0 - r19)
			r58 = fma(r39, r36, r50)
			r50 = fma(r20, r19, r45)
			r45 = (r37 * r21)
			r36 = (r34 * r42)
			r34 = (0.0 - r21)
			r24 = fma(r39, r34, r44)
			r44 = fma(r20, r26, r31)
			r31 = (r42 * r19)
			r34 = (r22 * r26)
			r6 = (0.0 - r45)
			r45 = fma(r42, r26, r6)
			r6 = (0.0 - r26)
			r3 = fma(r39, r6, r59)
			r6 = (r14 * r22)
			r39 = (r14 * r37)
			r59 = (0.0 - r31)
			r31 = fma(r22, r21, r59)
			r22 = (0.0 - r34)
			r34 = fma(r37, r19, r22)
			K[21] = fma(r51, r45, r58)
			r58 = fma(r20, r21, r36)
			r36 = (r14 * r42)
			r14 = fma(r46, r19, r6)
			r19 = fma(r46, r26, r39)
			K[18] = fma(r51, r31, r3)
			K[11] = fma(r51, r34, r24)
			K[19] = fma(r29, r45, r50)
			r50 = fma(r46, r21, r36)
			K[17] = fma(r29, r31, r44)
			K[15] = fma(r11, r45, r14)
			K[12] = fma(r29, r34, r58)
			K[8] = fma(r11, r31, r19)
			r31 = mn(r12, 1)
			K[10] = fma(r11, r34, r50)
			K[22] = (r31 * 1)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[20] * r7)
			r7 = (K[7] * r8)
			r8 = (K[13] * r5)
			r5 = (r8 * K[21])
			r9 = (r8 * K[18])
			r10 = (r8 * K[11])
			r8 = fma(r7, K[19], r5)
			r5 = fma(r7, K[17], r9)
			r9 = fma(r6, K[15], r8)
			r8 = fma(r7, K[12], r10)
			r10 = fma(r6, K[8], r5)
			r5 = (0.0 + r9)
			r9 = fma(r6, K[10], r8)
			r8 = (0.0 + r10)
			r10 = fma(K[22], r5, K[9])
			r5 = (0.0 + r9)
			r9 = fma(K[22], r8, K[14])
			r8 = (r10 * W[0][1])
			r6 = fma(K[22], r5, K[16])
			r5 = (r10 * W[1][1])
			r7 = (r10 * W[2][1])
			r11 = fma(r9, W[0][2], r8)
			r8 = fma(r9, W[1][2], r5)
			r5 = fma(r9, W[2][2], r7)
			r7 = fma(r6, W[0][3], r11)
			r11 = (r10 * W[3][1])
			r12 = fma(r6, W[1][3], r8)
			r8 = fma(r6, W[2][3], r5)
			r5 = (r7 + W[0][4])
			r7 = fma(r9, W[3][2], r11)
			r11 = (r12 + W[1][4])
			r12 = (r8 + W[2][4])
			r8 = (r5 * W[7][1])
			r13 = fma(r6, W[3][3], r7)
			r7 = (r12 + 0)
			r12 = fma(r11, W[7][2], r8)
			r8 = (r5 * W[6][1])
			r5 = (r10 * W[11][1])
			r14 = (r13 + W[3][4])
			r13 = (r10 * W[9][1])
			r15 = fma(r7, W[7][3], r12)
			r12 = fma(r11, W[6][2], r8)
			r8 = (r10 * W[8][1])
			r10 = fma(r9, W[11][2], r5)
			r5 = fma(r9, W[9][2], r13)
			r13 = fma(r14, W[7][4], r15)
			r15 = fma(r7, W[6][3], r12)
			r12 = (1.0 / r13)
			r13 = fma(r9, W[8][2], r8)
			r9 = fma(r6, W[11][3], r10)
			r10 = fma(r6, W[9][3], r5)
			r5 = fma(r14, W[6][4], r15)
			r14 = fma(r6, W[8][3], r13)
			r6 = (r9 + W[11][4])
			r9 = (r10 + W[9][4])
			r2 = r6
			r10 = (r5 * r12)
			r4 = r9
			r9 = (r14 + W[8][4])
			r3 = r9
			r9 = (r10 * r6)
			r1 = r9
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

