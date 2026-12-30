-- oink.industries
-- lua source: lua/zarev/vp/za0157/ew0157_fall__rockdebris_large.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43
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
			r14 = (r19 > 0.0)
			r19 = r15
			r22 = r13
			if r20 then
				r23 = rsq(r15)
				r19 = r23
			end
			r23 = r19
			if r21 then
				r15 = rsq(r16)
				r16 = r15
			else
				r16 = 0
			end
			r15 = r16
			if r14 then
				r16 = rsq(r17)
				r17 = r16
			else
				r17 = 0
			end
			r16 = r17
			if (not r21) then
				r15 = 0
			end
			K[12] = r15
			if (not r14) then
				r16 = 0
			end
			r17 = (r18 + r13)
			K[10] = r16
			if (not r14) then
				r22 = 0
			end
			K[24] = r22
			if r20 then
				r22 = (r19 * r4)
				K[9] = r22
			else
				K[9] = 0
			end
			if r20 then
				r22 = (r19 * r6)
				K[27] = r22
			else
				K[27] = 0
			end
			if r20 then
				r20 = (r19 * r9)
				K[16] = r20
			else
				K[16] = 0
			end
			if r21 then
				r20 = (r15 * r2)
				K[8] = r20
			else
				K[8] = 0
			end
			if r21 then
				r20 = (r15 * r7)
				K[26] = r20
			else
				K[26] = 0
			end
			if r14 then
				r20 = (r16 * r5)
				r23 = r20
			end
			K[28] = r23
			if r14 then
				r23 = (r16 * r8)
				K[24] = r23
			end
			if r21 then
				r21 = (r15 * r10)
				K[12] = r21
			end
			if r14 then
				r21 = (r16 * r11)
				K[10] = r21
			end
			if (not r14) then
				K[28] = 0
			end
			r14 = (1.0 / r3)
			r3 = (r1 * r14)
			r14 = A.RandomAttr[2]
			r21 = A.RandomAttr[3]
			r16 = (r12 + r14)
			r15 = (r12 * 2.0)
			r23 = (r14 + r21)
			r20 = (r12 + r21)
			r19 = fma(r16, 0.5, (-0.5))
			r16 = fma(r23, 0.5, (-0.5))
			r23 = fma(r20, 0.5, (-0.5))
			r20 = floor(r15)
			r15 = (r20 < 0.0)
			r22 = (r15 and 1.0 or 0.0)
			r15 = (r14 * 2.0)
			r13 = (r20 > 0.0)
			r20 = (r13 and 1.0 or 0.0)
			r13 = floor(r15)
			r15 = (0.0 - r22)
			r22 = (r15 + r20)
			r15 = (r3 + (-0.56999999284744263))
			r20 = (r3 + (-0.80000001192092896))
			r18 = (r3 + (-0.69999998807907104))
			r24 = fma(r15, (-1.3076929425347013), 1.2000000476837158)
			r25 = fma(r15, (-1.3076929425347013), 1.2000000476837158)
			r26 = fma(r15, (-1.3076929425347013), 1.2000000476837158)
			r15 = (r21 * 2.0)
			r27 = fma((-4.1636013973717922), r20, 0.83635997772216797)
			r28 = floor(r15)
			r15 = fma((-4.1636013973717922), r20, 0.83635997772216797)
			r29 = fma((-4.1636013973717922), r20, 0.83635997772216797)
			r20 = (r3 + (-0.89999997615814209))
			r30 = fma((-1.9363994750024141), r18, 1.0299999713897705)
			r31 = fma((-1.9363994750024141), r18, 1.0299999713897705)
			r32 = fma((-1.9363994750024141), r18, 1.0299999713897705)
			r18 = fma((-4.1999988675120195), r20, 0.41999998688697815)
			r33 = (r13 < 0.0)
			r34 = (r33 and 1.0 or 0.0)
			r33 = fma((-4.1999988675120195), r20, 0.41999998688697815)
			r35 = (r13 > 0.0)
			r13 = (r35 and 1.0 or 0.0)
			r35 = fma((-4.1999988675120195), r20, 0.41999998688697815)
			r20 = (r28 < 0.0)
			r36 = (r20 and 1.0 or 0.0)
			r20 = (r28 > 0.0)
			r28 = (r20 and 1.0 or 0.0)
			r20 = (0.0 - r34)
			r34 = (r20 + r13)
			r13 = (r3 >= 0.56999999284744263)
			r20 = (r13 and 1.0 or 0.0)
			r13 = (r3 >= 0.69999998807907104)
			r37 = (r13 and 1.0 or 0.0)
			r13 = (0.0 - r36)
			r36 = (r13 + r28)
			r28 = (r19 * 0.12217304855585098)
			r19 = fma(r20, (-1.2000000476837158), 1.2000000476837158)
			r13 = (r16 * 0.12217304855585098)
			r16 = (r23 * 0.0052359877154231071)
			r23 = fma(r20, (-1.2000000476837158), 1.2000000476837158)
			r38 = (r1 * (-0.014499555797527194))
			r39 = fma(r20, (-1.2000000476837158), 1.2000000476837158)
			r40 = (0.0 - r37)
			r41 = fma(r20, r40, r20)
			r20 = fma(r28, 2.0, 0.01745329238474369)
			r28 = fma(r13, 2.0, 0.01745329238474369)
			r13 = fma(r16, 2.0, 0.0052359877154231071)
			r16 = fma(r24, r41, r39)
			r39 = (r3 >= 0.80000001192092896)
			r24 = (r39 and 1.0 or 0.0)
			r39 = fma(r25, r41, r23)
			r25 = (r34 * 1)
			r34 = exp2(r38)
			r38 = (r3 >= 0.89999997615814209)
			r23 = (r38 and 1.0 or 0.0)
			r38 = (0.0 - r24)
			r40 = fma(r37, r38, r37)
			r37 = A.InitRotateAttr[1]
			r38 = A.InitRotateAttr[2]
			r42 = A.InitRotateAttr[3]
			r43 = fma(r26, r41, r19)
			r19 = (r36 * 1)
			r36 = (r22 * 1)
			r22 = fma(r30, r40, r16)
			r30 = fma(r31, r40, r39)
			r39 = A.ScaleAttr[2]
			r31 = fma(r32, r40, r43)
			r32 = A.ScaleAttr[3]
			r40 = fma(r34, (-100.00009536752259), 100.00009536752259)
			r34 = (0.0 - r23)
			r43 = fma(r24, r34, r24)
			r24 = (r28 * r19)
			r34 = fma(r27, r43, r22)
			r27 = fma(r15, r43, r30)
			r15 = (r20 * r25)
			r30 = fma(r29, r43, r31)
			r29 = (r1 + D[2][4])
			r1 = (r3 >= 1)
			r3 = (r1 and 1.0 or 0.0)
			r1 = A.LocalVecAttr[1]
			r43 = A.LocalVecAttr[2]
			r31 = A.LocalVecAttr[3]
			r22 = (r25 * r37)
			r25 = fma(r24, (-2.0), r28)
			r28 = fma(r15, (-2.0), r20)
			r20 = (r19 * r38)
			r19 = (r13 * r36)
			r15 = (0.0 - r3)
			r24 = fma(r23, r15, r23)
			r15 = fma(r22, (-2.0), r37)
			r22 = (r36 * r42)
			r36 = fma(r20, (-2.0), r38)
			r38 = fma(r19, (-2.0), r13)
			r13 = fma(r18, r24, r34)
			r18 = fma(r33, r24, r27)
			r33 = fma(r35, r24, r30)
			r35 = fma(r22, (-2.0), r42)
			r42 = (r29 * (-0.074000599547213899))
			r22 = exp2(r42)
			r42 = fma((-19.495720694526682), r22, 19.495720694526682)
			r22 = (0.0 - r42)
			r42 = (r29 + r22)
			r22 = (r42 * 19.999995231629555)
			r42 = (r22 * 0.0064999996684491634)
			r22 = (r42 * 0)
			r24 = (r42 * (-1))
			r30 = (r42 * 0)
			r42 = (r29 * (-0.074000599547213899))
			r29 = exp2(r42)
			r42 = fma(r29, (-19.999995231629555), 19.999995231629555)
			r29 = (r12 + (-0.5))
			r12 = A.ScaleAttr[4]
			r27 = (r24 * K[27])
			r34 = A.LocalPosAttr[1]
			r19 = A.LocalPosAttr[2]
			r20 = A.LocalPosAttr[3]
			r37 = (r24 * K[26])
			r23 = (r21 + (-0.5))
			r21 = (r14 + (-0.5))
			r14 = (r24 * K[24])
			r24 = fma(r29, 0.2617993950843811, r15)
			r15 = fma(r22, K[9], r27)
			r27 = fma(r22, K[8], r37)
			r37 = fma(r23, 1.0471975803375244, r35)
			r23 = fma(r21, 6.2831854820251465, r36)
			r36 = fma(r22, K[28], r14)
			r22 = fma(r3, 0, r13)
			r13 = fma(r30, K[16], r15)
			r15 = fma(r30, K[12], r27)
			r27 = fma(r38, r40, r37)
			r37 = fma(r25, r40, r23)
			r23 = fma(r28, r40, r24)
			r40 = fma(r3, 0, r18)
			r18 = fma(r30, K[10], r36)
			r30 = fma(r3, 0, r33)
			r3 = fma(r42, r1, r13)
			r1 = fma(r42, r43, r15)
			r15 = (r17 * r22)
			r22 = (r40 * r39)
			r39 = fma(r42, r31, r18)
			r18 = (r30 * r32)
			r30 = fma(r3, r12, r34)
			r34 = fma(r1, r12, r19)
			r1 = cos(r23)
			r19 = sin(r27)
			K[15] = (r15 * D[3][2])
			r15 = cos(r27)
			r27 = fma(r39, r12, r20)
			r20 = cos(r37)
			K[17] = (r18 * D[3][4])
			r18 = sin(r37)
			r37 = (r30 * r9)
			r9 = (r30 * r6)
			K[18] = sin(r23)
			r23 = (r30 * r4)
			K[23] = (r22 * D[3][3])
			r22 = fma(r34, r10, r37)
			r37 = fma(r34, r7, r9)
			r9 = fma(r34, r2, r23)
			K[25] = (r1 * r19)
			r34 = (r15 * r20)
			r23 = (r20 * r19)
			K[29] = (r1 * r20)
			r20 = (r15 * r18)
			r2 = (r18 * r19)
			K[7] = (r1 * r15)
			K[30] = (r1 * r18)
			r18 = fma(r27, r11, r22)
			r22 = fma(r27, r8, r37)
			r37 = (0.0 - r23)
			K[11] = fma(K[18], r20, r37)
			K[14] = fma(K[18], r34, r2)
			r37 = fma(r27, r5, r9)
			K[13] = fma(K[18], r2, r34)
			r2 = A.EmtMat1Attr[4]
			r34 = (0.0 - r20)
			K[22] = fma(K[18], r23, r34)
			r23 = A.EmtMat0Attr[4]
			r34 = A.EmtMat2Attr[4]
			K[21] = (r37 + r23)
			K[20] = (r22 + r2)
			K[19] = (r18 + r34)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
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
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[15] * r8)
			r8 = (K[17] * r7)
			r7 = (K[23] * r5)
			r5 = (K[7] * r8)
			r9 = (K[11] * r8)
			r10 = fma(K[25], r6, r5)
			r5 = (0.0 * r8)
			r11 = fma(K[13], r6, r9)
			r9 = (K[14] * r8)
			r8 = fma(K[18], r7, r10)
			r10 = (0.0 - r7)
			r12 = fma(K[30], r10, r11)
			r11 = fma(K[22], r6, r9)
			r9 = fma(0.0, r6, r5)
			r5 = (0.0 + r8)
			r8 = (0.0 + r12)
			r12 = (0.0 - r7)
			r6 = fma(K[29], r12, r11)
			r11 = (0.0 - r7)
			r7 = fma(0.0, r11, r9)
			r11 = (r8 * K[9])
			r9 = (r8 * K[27])
			r12 = (0.0 + r6)
			r6 = (r8 * K[16])
			r8 = fma(r5, K[8], r11)
			r11 = fma(r5, K[26], r9)
			r9 = (r7 + 1.0)
			r7 = fma(r5, K[12], r6)
			r6 = fma(r12, K[28], r8)
			r8 = fma(r12, K[24], r11)
			r11 = fma(K[21], r9, r6)
			r6 = fma(r12, K[10], r7)
			r7 = fma(K[20], r9, r8)
			r8 = (r11 * W[11][1])
			r12 = (r11 * W[10][1])
			r5 = (r11 * W[8][1])
			r10 = (r11 * W[9][1])
			r11 = fma(K[19], r9, r6)
			r6 = fma(r7, W[11][2], r8)
			r8 = fma(r7, W[10][2], r12)
			r12 = fma(r7, W[8][2], r5)
			r5 = fma(r7, W[9][2], r10)
			r7 = fma(r11, W[11][3], r6)
			r6 = fma(r11, W[10][3], r8)
			r8 = fma(r11, W[8][3], r12)
			r12 = fma(r11, W[9][3], r5)
			r5 = (r7 + W[11][4])
			r7 = (r6 + W[10][4])
			r6 = (r8 + W[8][4])
			r8 = (r12 + W[9][4])
			r2 = r6
			r4 = r8
			r1 = r7
			r3 = r5
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

