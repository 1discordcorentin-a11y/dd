-- oink.industries
-- lua source: lua/zarev/vp/za0088/ew0088_impact__rockdebris_large_copy1_copy1.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41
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
			r12 = (r4 * r4)
			r13 = (r2 * r2)
			r14 = (r5 * r5)
			r15 = fma(r6, r6, r12)
			r12 = fma(r7, r7, r13)
			r13 = fma(r8, r8, r14)
			r14 = A.RandomAttr[1]
			r16 = fma(r9, r9, r15)
			r15 = fma(r10, r10, r12)
			r12 = sqrt(r16)
			r17 = fma(r11, r11, r13)
			r13 = sqrt(r15)
			r18 = sqrt(r17)
			r19 = (r12 > 0.0)
			r12 = A.ScaleAttr[1]
			r20 = (r13 > 0.0)
			r13 = (r18 > 0.0)
			r21 = mn(0.0, r14)
			r22 = r16
			r23 = r18
			r18 = r12
			if r19 then
				r24 = rsq(r16)
				r22 = r24
			end
			if r20 then
				r24 = rsq(r15)
				r15 = r24
			else
				r15 = 0
			end
			r24 = r15
			if (not r19) then
				r23 = 0
			end
			K[17] = r23
			if r13 then
				r23 = rsq(r17)
				r17 = r23
			else
				r17 = 0
			end
			r23 = r17
			r17 = (r21 + (-0.0))
			r21 = clamp(r17, 0.0, 1.0)
			if (not r20) then
				r24 = 0
			end
			K[14] = r24
			if (not r13) then
				r23 = 0
			end
			K[12] = r23
			r17 = (r21 + r12)
			if r19 then
				r21 = (r22 * r4)
				K[19] = r21
			else
				K[19] = 0
			end
			if r19 then
				r21 = (r22 * r6)
				K[17] = r21
			end
			if r20 then
				r21 = (r24 * r2)
				K[23] = r21
			else
				K[23] = 0
			end
			if r20 then
				r21 = (r24 * r7)
				K[18] = r21
			else
				K[18] = 0
			end
			if r13 then
				r21 = (r23 * r5)
				r18 = r21
			end
			K[26] = r18
			if r13 then
				r18 = (r23 * r8)
				K[16] = r18
			else
				K[16] = 0
			end
			if r19 then
				r19 = (r22 * r9)
				K[30] = r19
			else
				K[30] = 0
			end
			if r20 then
				r20 = (r24 * r10)
				K[14] = r20
			end
			if r13 then
				r20 = (r23 * r11)
				K[12] = r20
			end
			if (not r13) then
				K[26] = 0
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.LocalPosAttr[1]
			r20 = A.LocalPosAttr[2]
			r23 = A.LocalPosAttr[3]
			r24 = A.RandomAttr[2]
			r19 = A.RandomAttr[3]
			r22 = A.EmtMat1Attr[4]
			r18 = (r3 + (-0.93000000715255737))
			r21 = (r3 >= 0.74000000953674316)
			r12 = (r21 and 1.0 or 0.0)
			r21 = (r9 * r13)
			r9 = (r6 * r13)
			r6 = (r4 * r13)
			r13 = (r14 + r24)
			r4 = fma(r10, r20, r21)
			r21 = fma(r7, r20, r9)
			r7 = fma(r2, r20, r6)
			r6 = fma(r11, r23, r4)
			r4 = fma(r8, r23, r21)
			r21 = fma(r5, r23, r7)
			r23 = (r24 + r19)
			r5 = (r14 + r19)
			r7 = fma(r13, 0.5, (-0.5))
			r13 = fma(r23, 0.5, (-0.5))
			r23 = fma(r5, 0.5, (-0.5))
			r5 = (r14 * 2.0)
			r8 = floor(r5)
			r5 = (r24 * 2.0)
			r11 = floor(r5)
			r5 = (r19 * 2.0)
			r20 = floor(r5)
			r5 = (r8 > 0.0)
			r2 = (r5 and 1.0 or 0.0)
			r5 = (r3 + (-0.74000000953674316))
			r9 = (r8 < 0.0)
			r8 = (r9 and 1.0 or 0.0)
			r9 = (r3 + (-0.80000001192092896))
			r10 = fma((-2.3333330021964311), r5, 1)
			r15 = fma((-2.3333330021964311), r5, 1)
			r16 = fma((-2.3333330021964311), r5, 1)
			r5 = (r3 + (-0.87000000476837158))
			r25 = (r11 > 0.0)
			r26 = (r25 and 1.0 or 0.0)
			r25 = fma((-2.7142859575700036), r9, 0.86000001430511475)
			r27 = fma((-2.7142859575700036), r9, 0.86000001430511475)
			r28 = fma((-2.7142859575700036), r9, 0.86000001430511475)
			r9 = (r11 < 0.0)
			r11 = (r9 and 1.0 or 0.0)
			r9 = (r20 < 0.0)
			r29 = (r9 and 1.0 or 0.0)
			r9 = fma((-3.3333334989017844), r5, 0.67000001668930054)
			r30 = (r20 > 0.0)
			r20 = (r30 and 1.0 or 0.0)
			r30 = fma((-3.3333334989017844), r5, 0.67000001668930054)
			r31 = fma((-3.3333334989017844), r5, 0.67000001668930054)
			r5 = (0.0 - r8)
			r8 = (r5 + r2)
			r2 = (0.0 - r29)
			r29 = (r2 + r20)
			r20 = (r3 + (-0.97000002861022949))
			r2 = (r7 * 0.12217304855585098)
			r7 = (r13 * 0.12217304855585098)
			r13 = fma((-4.99999701976936), r18, 0.4699999988079071)
			r5 = fma((-4.99999701976936), r18, 0.4699999988079071)
			r32 = fma((-4.99999701976936), r18, 0.4699999988079071)
			r18 = fma((-9.0000089407052428), r20, 0.27000001072883606)
			r33 = fma((-9.0000089407052428), r20, 0.27000001072883606)
			r34 = fma((-9.0000089407052428), r20, 0.27000001072883606)
			r20 = (r23 * 0.0052359877154231071)
			r23 = (0.0 - r11)
			r11 = (r23 + r26)
			r23 = (r8 * 1)
			r8 = (r3 >= 0.80000001192092896)
			r26 = (r8 and 1.0 or 0.0)
			r8 = fma(r2, 2.0, 0.01745329238474369)
			r2 = fma(r7, 2.0, 0.01745329238474369)
			r7 = fma(r20, 2.0, 0.0052359877154231071)
			r20 = (r1 * (-0.014499555797527194))
			r1 = fma(r12, (-1), 1)
			r35 = fma(r12, (-1), 1)
			r36 = fma(r12, (-1), 1)
			r37 = (0.0 - r26)
			r38 = fma(r12, r37, r12)
			r12 = (r11 * 1)
			r11 = (r3 >= 0.87000000476837158)
			r37 = (r11 and 1.0 or 0.0)
			r11 = (r3 >= 0.93000000715255737)
			r39 = (r11 and 1.0 or 0.0)
			r11 = (r29 * 1)
			r29 = fma(r10, r38, r1)
			r1 = A.InitRotateAttr[1]
			r10 = A.InitRotateAttr[2]
			r40 = A.InitRotateAttr[3]
			r41 = fma(r15, r38, r35)
			r35 = (0.0 - r37)
			r15 = fma(r26, r35, r26)
			r35 = fma(r16, r38, r36)
			r36 = (0.0 - r39)
			r38 = fma(r37, r36, r37)
			r36 = (r7 * r23)
			r37 = exp2(r20)
			r20 = fma(r25, r15, r29)
			r25 = fma(r27, r15, r41)
			r41 = fma(r28, r15, r35)
			r15 = (r8 * r12)
			r35 = (r19 + (-0.5))
			r19 = fma(r36, (-2.0), r7)
			r36 = fma(r9, r38, r20)
			r20 = fma(r30, r38, r25)
			r30 = (r2 * r11)
			r25 = (r3 >= 0.97000002861022949)
			r9 = (r25 and 1.0 or 0.0)
			r25 = fma(r31, r38, r41)
			r41 = fma(r15, (-2.0), r8)
			r15 = fma(r37, (-100.00009536752259), 100.00009536752259)
			r37 = (r3 >= 1)
			r3 = (r37 and 1.0 or 0.0)
			r37 = fma(r30, (-2.0), r2)
			r30 = (r23 * r40)
			r23 = (r12 * r1)
			r12 = (r11 * r10)
			r11 = (0.0 - r9)
			r2 = fma(r39, r11, r39)
			r39 = (0.0 - r3)
			r11 = fma(r9, r39, r9)
			K[24] = (r4 + r22)
			r22 = fma(r30, (-2.0), r40)
			r30 = fma(r23, (-2.0), r1)
			r23 = A.ScaleAttr[3]
			r1 = fma(r12, (-2.0), r10)
			r10 = (r24 + (-0.5))
			r24 = fma(r32, r2, r25)
			r32 = A.EmtMat2Attr[4]
			r25 = (r14 + (-0.5))
			r14 = fma(r35, 1.0471975803375244, r22)
			r35 = fma(r13, r2, r36)
			r36 = fma(r10, 6.2831854820251465, r1)
			r10 = fma(r5, r2, r20)
			r20 = fma(r34, r11, r24)
			r34 = fma(r25, 0.2617993950843811, r30)
			r25 = fma(r19, r15, r14)
			r19 = fma(r18, r11, r35)
			r18 = A.EmtMat0Attr[4]
			r35 = fma(r37, r15, r36)
			r37 = A.ScaleAttr[2]
			r36 = fma(r41, r15, r34)
			r41 = fma(r3, 0, r20)
			r20 = cos(r25)
			r15 = fma(r3, 0, r19)
			r19 = sin(r25)
			r25 = fma(r33, r11, r10)
			r33 = cos(r35)
			r10 = sin(r35)
			r35 = (r41 * r23)
			r41 = (r17 * r15)
			K[9] = sin(r36)
			K[10] = (r6 + r32)
			r32 = cos(r36)
			r36 = fma(r3, 0, r25)
			K[20] = (r35 * D[3][4])
			K[13] = (r41 * D[3][2])
			K[25] = (r21 + r18)
			r18 = (r33 * r19)
			r21 = (r10 * r20)
			r41 = (r36 * r37)
			r36 = (r33 * r20)
			r37 = (r19 * r10)
			r35 = (0.0 - r18)
			K[21] = fma(K[9], r21, r35)
			K[22] = (r32 * r20)
			K[29] = (r41 * D[3][3])
			K[27] = (r32 * r19)
			r19 = (r32 * r10)
			K[7] = fma(K[9], r37, r36)
			K[28] = fma(K[9], r36, r37)
			r36 = (0.0 - r21)
			K[8] = fma(K[9], r18, r36)
			K[11] = (r32 * r33)
			K[15] = (0.0 - r19)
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
			r6 = (K[20] * r7)
			r7 = (K[13] * r8)
			r8 = (K[21] * r6)
			r9 = (K[29] * r5)
			r5 = (K[22] * r6)
			r10 = fma(K[7], r7, r8)
			r8 = (K[28] * r6)
			r11 = fma(r7, K[27], r5)
			r5 = fma(r9, K[15], r10)
			r10 = (0.0 * r6)
			r6 = fma(K[8], r7, r8)
			r8 = fma(K[9], r9, r11)
			r11 = (0.0 + r5)
			r5 = fma(0.0, r7, r10)
			r10 = (0.0 - r9)
			r7 = fma(K[11], r10, r6)
			r10 = (0.0 + r8)
			r8 = (r11 * K[19])
			r6 = (0.0 - r9)
			r9 = fma(0.0, r6, r5)
			r6 = (r11 * K[17])
			r5 = (0.0 + r7)
			r7 = fma(r10, K[23], r8)
			r8 = (r11 * K[30])
			r11 = (r9 + 1.0)
			r9 = fma(r10, K[18], r6)
			r6 = fma(r5, K[26], r7)
			r7 = fma(r10, K[14], r8)
			r8 = fma(r5, K[16], r9)
			r9 = fma(K[25], r11, r6)
			r6 = fma(r5, K[12], r7)
			r7 = fma(K[24], r11, r8)
			r8 = (r9 * W[9][1])
			r5 = (r9 * W[11][1])
			r10 = (r9 * W[10][1])
			r12 = (r9 * W[8][1])
			r9 = fma(K[10], r11, r6)
			r11 = fma(r7, W[9][2], r8)
			r8 = fma(r7, W[11][2], r5)
			r5 = fma(r7, W[10][2], r10)
			r10 = fma(r7, W[8][2], r12)
			r12 = fma(r9, W[9][3], r11)
			r11 = fma(r9, W[11][3], r8)
			r8 = fma(r9, W[10][3], r5)
			r5 = fma(r9, W[8][3], r10)
			r9 = (r12 + W[9][4])
			r12 = (r11 + W[11][4])
			r11 = (r8 + W[10][4])
			r8 = (r5 + W[8][4])
			r2 = r8
			r4 = r9
			r1 = r11
			r3 = r12
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

