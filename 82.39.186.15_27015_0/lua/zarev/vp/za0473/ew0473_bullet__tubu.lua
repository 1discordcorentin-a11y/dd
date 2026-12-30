-- oink.industries
-- lua source: lua/zarev/vp/za0473/ew0473_bullet__tubu.lua
local H = ...
local abs = H.abs
local arshift = H.arshift
local band = H.band
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local imul = H.imul
local lshift = H.lshift
local mn = H.mn
local mx = H.mx
local rshift = H.rshift
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local tobit = H.tobit
local toint = H.toint
local touint = H.touint
local trunc = H.trunc
local u32 = H.u32
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45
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
			r5 = (r4 * 0)
			r6 = mn(0.0, r4)
			r7 = fma(0.050000000000000003, r2, r5)
			r5 = (r6 + (-0.0))
			r6 = clamp(r5, 0.0, 1.0)
			r5 = (r7 * 6.28318548)
			r2 = floor(r7)
			r8 = cos(r5)
			r5 = A.ScaleAttr[1]
			r9 = (0.0 - r2)
			r2 = (r7 + r9)
			r7 = fma(r8, 0.5, 0.5)
			r8 = (r2 >= 0.5)
			r9 = (r8 and 1.0 or 0.0)
			r8 = fma(r2, (-0.30000001192092896), 1.0)
			r2 = fma(r7, (-0.30000001192092896), 1.0)
			r7 = fma(r9, (-0.30000001192092896), 0.30000001192092896)
			r9 = (r2 * 1)
			r2 = abs(r8)
			r8 = (r2 + (-0.0))
			r2 = (0.0 - r7)
			r7 = (r2 + 1.0)
			r2 = (r6 + r5)
			r5 = fma(0, r8, r9)
			r9 = abs(r7)
			r7 = (r9 + (-0.0))
			r9 = fma(0, r7, r5)
			r7 = (1.0 / r3)
			r5 = (r1 * r7)
			r7 = A.LocalDiffAttr[1]
			r8 = A.LocalDiffAttr[2]
			r6 = A.LocalDiffAttr[3]
			r10 = A.EmtMat2Attr[1]
			r11 = A.EmtMat2Attr[2]
			r12 = A.EmtMat2Attr[3]
			r13 = A.EmtMat1Attr[1]
			r14 = A.EmtMat1Attr[2]
			r15 = A.EmtMat1Attr[3]
			r16 = A.EmtMat0Attr[1]
			r17 = A.EmtMat0Attr[2]
			r18 = A.EmtMat0Attr[3]
			r19 = (r7 * r10)
			r20 = A.RandomAttr[3]
			r21 = (r7 * r13)
			r22 = (r7 * r16)
			r7 = fma(r8, r11, r19)
			r19 = fma(r8, r14, r21)
			r21 = fma(r8, r17, r22)
			r8 = A.RandomAttr[2]
			r22 = (r4 * 2.0)
			r23 = floor(r22)
			r22 = (r5 + (-0.30000001192092896))
			r24 = (r20 * 2.0)
			r25 = fma(r6, r12, r7)
			r7 = floor(r24)
			r24 = fma(0, r22, 1)
			r26 = fma(0, r22, 1)
			r22 = (r5 + (-0.89999997615814209))
			r27 = (r23 < 0.0)
			r28 = (r27 and 1.0 or 0.0)
			r27 = (r8 * 2.0)
			r29 = (r23 > 0.0)
			r23 = (r29 and 1.0 or 0.0)
			r29 = floor(r27)
			r27 = fma((-6.0999986886981272), r22, 0.61000001430511475)
			r30 = fma((-6.0999986886981272), r22, 0.61000001430511475)
			r22 = (r5 + 0)
			r31 = fma(r6, r15, r19)
			r19 = (0.0 - r28)
			r28 = (r19 + r23)
			r19 = fma(r6, r18, r21)
			r21 = (r5 + (-0.76999998092651367))
			r6 = fma(2.533333250549108, r22, 0.23999999463558197)
			r23 = fma(2.533333250549108, r22, 0.23999999463558197)
			r22 = (r5 + (-0.60000002384185791))
			r32 = (r29 < 0.0)
			r33 = (r32 and 1.0 or 0.0)
			r32 = (r4 + r8)
			r34 = (r29 > 0.0)
			r29 = (r34 and 1.0 or 0.0)
			r34 = (r8 + r20)
			r35 = (r7 < 0.0)
			r36 = (r35 and 1.0 or 0.0)
			r35 = (r7 > 0.0)
			r7 = (r35 and 1.0 or 0.0)
			r35 = fma((-1.8461539872299335), r21, 0.85000002384185791)
			r37 = (0.0 - r33)
			r33 = (r37 + r29)
			r29 = (r5 >= 0)
			r37 = (r29 and 1.0 or 0.0)
			r29 = fma((-1.8461539872299335), r21, 0.85000002384185791)
			r21 = (r5 >= 0.30000001192092896)
			r38 = (r21 and 1.0 or 0.0)
			r21 = (0.0 - r36)
			r36 = (r21 + r7)
			r21 = (1 * r28)
			r28 = A.InitRotateAttr[1]
			r7 = A.InitRotateAttr[2]
			r39 = A.InitRotateAttr[3]
			r40 = (r4 + r20)
			r41 = fma(r37, (-0.23999999463558197), 0.23999999463558197)
			r42 = fma(r37, (-0.23999999463558197), 0.23999999463558197)
			r43 = fma((-0.88235302367426971), r22, 1)
			r44 = fma((-0.88235302367426971), r22, 1)
			r22 = fma(r32, 0.5, (-0.5))
			r32 = fma(r34, 0.5, (-0.5))
			r34 = (0.0 - r38)
			r45 = fma(r37, r34, r37)
			r37 = fma(r40, 0.5, (-0.5))
			r40 = (r5 >= 0.60000002384185791)
			r34 = (r40 and 1.0 or 0.0)
			r40 = (r22 * 0)
			r22 = (r32 * 0)
			r32 = fma(r23, r45, r42)
			r23 = (r37 * 0)
			r37 = fma(r6, r45, r41)
			r6 = (0.0 - r34)
			r41 = fma(r38, r6, r38)
			r38 = fma(r40, 2.0, 0)
			r40 = (r5 >= 0.76999998092651367)
			r6 = (r40 and 1.0 or 0.0)
			r40 = fma(r22, 2.0, 0)
			r22 = (r36 * 0)
			r36 = fma(r23, 2.0, 0)
			r23 = fma(r24, r41, r37)
			r24 = fma(r26, r41, r32)
			r26 = (0.0 - r6)
			r32 = fma(r34, r26, r34)
			K[14] = (0.0 + r19)
			r19 = (r33 * 1)
			r33 = (r36 * r21)
			r34 = (r21 * r39)
			r21 = (0.0 + r25)
			r25 = fma(r43, r32, r23)
			r43 = fma(r44, r32, r24)
			K[20] = (0.0 + r31)
			r31 = (K[14] * K[14])
			r44 = (r38 * r19)
			r24 = (r19 * r28)
			r19 = fma(r34, (-2.0), r39)
			K[7] = (r21 + 9.99999997E-07)
			r21 = (r5 >= 0.89999997615814209)
			r39 = (r21 and 1.0 or 0.0)
			r21 = fma(K[20], K[20], r31)
			r31 = (r20 + (-0.5))
			r20 = fma(r24, (-2.0), r28)
			r28 = (r5 >= 1)
			r5 = (r28 and 1.0 or 0.0)
			r28 = (r22 * r7)
			r24 = (0.0 - r39)
			r34 = fma(r6, r24, r6)
			K[8] = fma(K[7], K[7], r21)
			r21 = fma(r31, 6.2831840515136719, r19)
			r19 = rsq(K[8])
			r31 = (r8 + (-0.5))
			r8 = fma(r28, (-2.0), r7)
			r28 = fma(r35, r34, r25)
			r25 = (0.0 - r5)
			r35 = fma(r39, r25, r39)
			r25 = (r4 + (-0.5))
			r39 = fma(r29, r34, r43)
			r29 = fma(r31, 0, r8)
			r31 = A.ScaleAttr[2]
			r8 = fma(r33, (-2.0), r36)
			r33 = fma(r27, r35, r28)
			r28 = fma(r25, 0, r20)
			r20 = fma(r30, r35, r39)
			K[25] = (K[20] * r19)
			r30 = (r9 * D[3][2])
			K[24] = (K[7] * r19)
			r35 = fma(r5, 0, r33)
			r33 = (r40 * r22)
			r22 = fma(r8, r1, r21)
			r8 = (0.0 - W[16][3])
			r21 = (K[25] * r8)
			r8 = fma(r5, 0, r20)
			K[9] = (K[14] * r19)
			r19 = fma(r44, (-2.0), r38)
			r44 = (r35 * r30)
			r30 = (r9 * D[3][3])
			r9 = (0.0 - W[16][1])
			r35 = (K[24] * r9)
			r9 = (0.0 - W[16][2])
			r38 = (0.0 - r21)
			r21 = fma(K[24], r9, r38)
			r9 = fma(r33, (-2.0), r40)
			r33 = fma(r19, r1, r28)
			r19 = (0.0 - W[16][2])
			r28 = (K[9] * r19)
			r19 = (0.0 - W[16][3])
			r40 = (0.0 - r35)
			r35 = fma(K[9], r19, r40)
			r19 = (r21 * r21)
			r40 = fma(r9, r1, r29)
			r29 = (0.0 - W[16][1])
			r9 = (0.0 - r28)
			r28 = fma(K[25], r29, r9)
			r29 = sin(r33)
			r9 = (r8 * r30)
			r8 = cos(r33)
			r33 = fma(r35, r35, r19)
			r19 = cos(r22)
			K[29] = (r2 * r44)
			r2 = sin(r40)
			K[11] = (r9 * r31)
			r31 = cos(r40)
			r40 = fma(r28, r28, r33)
			r33 = sin(r22)
			r22 = rsq(r40)
			r40 = (r19 * r29)
			r9 = (r2 * r29)
			r44 = (r2 * r8)
			r2 = (r8 * r31)
			r30 = (r19 * r8)
			r8 = (r28 * r22)
			r28 = (r19 * r31)
			r19 = (r29 * r31)
			r29 = (r21 * r22)
			r21 = fma(r33, r2, r9)
			r9 = (r35 * r22)
			r35 = (K[25] * r30)
			r22 = (K[9] * r30)
			r2 = (K[25] * r8)
			r31 = (0.0 - r44)
			r44 = fma(r33, r19, r31)
			r19 = (K[24] * r30)
			r30 = (K[9] * r21)
			r31 = (0.0 - r33)
			r38 = fma(r9, r31, r35)
			r31 = (0.0 - r33)
			r35 = fma(r29, r31, r22)
			r22 = (K[24] * r29)
			r31 = (0.0 - r2)
			r2 = fma(K[24], r9, r31)
			r31 = (0.0 - r33)
			r33 = fma(r8, r31, r19)
			r19 = (K[9] * r9)
			r31 = (K[25] * r21)
			r20 = fma(r29, r28, r30)
			r30 = (0.0 - r22)
			r22 = fma(K[9], r8, r30)
			K[28] = fma(r40, r2, r35)
			r35 = (K[24] * r21)
			r21 = (0.0 - r19)
			r19 = fma(K[25], r29, r21)
			r29 = fma(r9, r28, r31)
			K[17] = fma(r2, r44, r20)
			K[26] = fma(r40, r22, r38)
			r38 = fma(r8, r28, r35)
			K[30] = fma(r40, r19, r33)
			r40 = A.LocalPosAttr[1]
			r33 = A.LocalPosAttr[2]
			r35 = A.LocalPosAttr[3]
			K[22] = fma(r22, r44, r29)
			K[27] = fma(r19, r44, r38)
			r44 = (r10 * r40)
			r10 = (r16 * r40)
			r16 = (r13 * r40)
			r13 = fma(r17, r33, r10)
			r17 = fma(r14, r33, r16)
			r16 = fma(r11, r33, r44)
			r11 = fma(r18, r35, r13)
			r18 = fma(r15, r35, r17)
			r17 = fma(r12, r35, r16)
			K[15] = (r11 + D[4][4])
			K[16] = (r18 + D[5][4])
			K[19] = (r17 + D[6][4])
			K[23] = (0.0 - K[19])
			r17 = (1.0 / r3)
			r3 = (r1 * 1)
			r18 = trunc(r3)
			r3 = toint(r18)
			r18 = u32(r3)
			r11 = (i2f(1048575998) * r18)
			r18 = trunc(r11)
			r11 = mx(r18, 0.0)
			r18 = touint(r11)
			r11 = imul(4, tobit(r18))
			r12 = tobit(0 - r11)
			r11 = tobit(r3 + r12)
			r12 = u32(r11)
			r11 = (i2f(1048575998) * r12)
			r12 = trunc(r11)
			r11 = mx(r12, 0.0)
			r12 = touint(r11)
			r11 = tobit(tobit(r18) + tobit(r12))
			r18 = imul(4, r11)
			r12 = tobit(0 - r18)
			r18 = tobit(r3 + r12)
			r12 = (u32(r18) >= u32(4))
			r18 = tobit(0 - r11)
			r11 = tobit(r18 + ((r12 and tobit(-1) or 0)))
			r18 = (r3 >= 4)
			r12 = abs(((r18 and tobit(-1) or 0)))
			r18 = imul(4, r11)
			r11 = tobit(r3 + r18)
			r18 = tobit(0 - r12)
			r16 = tobit(r18 + 1)
			r18 = (true and r11 or tobit(-1))
			r11 = (7.34548998 * r4)
			r4 = floor(r11)
			r35 = imul(r16, r18)
			r18 = (r1 * 4)
			r1 = (0.0 - r4)
			r4 = (r11 + r1)
			r11 = (r18 * r17)
			r18 = imul(r12, 3)
			r12 = tobit(r18 + r35)
			r35 = (4 * r4)
			r4 = trunc(r11)
			r11 = toint(r4)
			r4 = trunc(r35)
			r35 = toint(r4)
			r4 = imul(0, r12)
			r12 = imul(0, r35)
			r18 = tobit(r12 + r3)
			r12 = imul(0, r11)
			r11 = tobit(r12 + r4)
			r12 = imul(0, r18)
			r18 = tobit(r12 + r11)
			r11 = imul(1, r35)
			r35 = tobit(r11 + r18)
			r18 = u32(r35)
			r11 = (i2f(1048575998) * r18)
			r18 = trunc(r11)
			r11 = mx(r18, 0.0)
			r18 = touint(r11)
			r11 = imul(4, tobit(r18))
			r12 = tobit(0 - r11)
			r11 = tobit(r35 + r12)
			r12 = u32(r11)
			r11 = (i2f(1048575998) * r12)
			r12 = trunc(r11)
			r11 = mx(r12, 0.0)
			r12 = touint(r11)
			r11 = tobit(tobit(r18) + tobit(r12))
			r18 = imul(4, r11)
			r12 = tobit(0 - r18)
			r18 = tobit(r35 + r12)
			r12 = (u32(r18) >= u32(4))
			r18 = tobit(0 - r11)
			r11 = tobit(r18 + ((r12 and tobit(-1) or 0)))
			r18 = imul(4, r11)
			r11 = tobit(r35 + r18)
			r18 = (true and r11 or tobit(-1))
			r11 = arshift(r18, 31)
			r35 = band(r18, 3)
			r12 = band(r11, 3)
			r11 = (r35 >= 0)
			r4 = (r11 and 0 or 1)
			r11 = tobit(r35 + tobit(-2))
			r3 = (r35 > 0)
			r17 = tobit(r18 + r12)
			r18 = tobit(r35 + tobit(-1))
			r12 = tobit(0 - ((r3 and tobit(-1) or 0)))
			r3 = tobit(0 - r4)
			r4 = tobit(r12 + r3)
			r3 = tobit(r35 + tobit(-3))
			r35 = abs(r4)
			r4 = arshift(r17, 2)
			r17 = (r18 >= 0)
			r12 = (r17 and 0 or 1)
			r17 = (r18 > 0)
			r18 = lshift(r4, 4)
			r4 = (r11 >= 0)
			r1 = (r4 and 0 or 1)
			r4 = tobit(r18 + 288)
			r16 = rshift(u32(r4), 2)
			r4 = rshift(r16, 2)
			r15 = band(tobit(r16), 3)
			r13 = S[tobit(r4)][r15 + 1]
			r4 = tobit(tobit(r16) + 1)
			r16 = rshift(u32(r4), 2)
			r15 = band(r4, 3)
			r4 = S[tobit(r16)][r15 + 1]
			r16 = tobit(0 - ((r17 and tobit(-1) or 0)))
			r17 = tobit(0 - r12)
			r12 = tobit(r16 + r17)
			r16 = tobit(r18 + 296)
			r18 = rshift(u32(r16), 2)
			r16 = rshift(r18, 2)
			r17 = band(tobit(r18), 3)
			r15 = S[tobit(r16)][r17 + 1]
			r16 = tobit(tobit(r18) + 1)
			r18 = rshift(u32(r16), 2)
			r17 = band(r16, 3)
			r16 = S[tobit(r18)][r17 + 1]
			r17 = (r11 > 0)
			r11 = abs(r12)
			r12 = tobit(0 - ((r17 and tobit(-1) or 0)))
			r17 = tobit(0 - r1)
			r1 = tobit(r12 + r17)
			r17 = abs(r1)
			r1 = tobit(0 - r11)
			r11 = tobit(r1 + 1)
			r1 = (r3 >= 0)
			r12 = (r1 and 0 or 1)
			r1 = (r3 > 0)
			r3 = tobit(0 - ((r1 and tobit(-1) or 0)))
			r1 = tobit(0 - r12)
			r12 = tobit(r3 + r1)
			r1 = abs(r12)
			r12 = imul(f2i(r4), r11)
			r4 = tobit(0 - r35)
			r35 = tobit(r4 + 1)
			r4 = tobit(0 - r17)
			r17 = tobit(r4 + 1)
			r4 = imul(f2i(r13), r35)
			r35 = tobit(r4 + r12)
			r4 = tobit(0 - r1)
			r1 = tobit(r4 + 1)
			r4 = imul(f2i(r15), r17)
			r15 = tobit(r4 + r35)
			r35 = imul(r1, f2i(r16))
			r1 = tobit(r35 + r15)
			r35 = abs(r1)
			r1 = (0.0 - W[17][2])
			r15 = (K[16] + r1)
			r1 = (0.0 - W[17][1])
			r16 = (K[15] + r1)
			r1 = (r16 * r16)
			r16 = fma(r15, r15, r1)
			r1 = (0.0 - W[17][3])
			r15 = (K[19] + r1)
			r1 = fma(r15, r15, r16)
			r15 = sqrt(r1)
			K[18] = (r15 > 1)
			r1 = mn(r15, 1)
			K[13] = (r1 * 1)
			r1 = i2f(r35)
			if K[18] then
				r35 = mx(r15, 10)
				r15 = r35
			else
				r15 = 1
			end
			K[10] = (0.0 - K[15])
			K[12] = r15
			if K[18] then
				r1 = 10
			end
			r35 = r1
			if K[18] then
				r16 = (1.0 / r1)
				r35 = r16
			end
			if K[18] then
				r16 = (r15 * r35)
				K[12] = r16
			end
			K[21] = (0.0 - K[16])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21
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
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = K[14]
			r7 = K[20]
			r6 = K[7]
			r10 = fma(0.5, 0, r9)
			r9 = fma(0.5, 0, r8)
			r8 = (K[29] * r9)
			r9 = (K[11] * r10)
			r10 = (K[28] * r9)
			r11 = (K[26] * r9)
			r12 = fma(r8, K[17], r10)
			r10 = (K[30] * r9)
			r9 = fma(r8, K[22], r11)
			r11 = (0.0 + r12)
			r12 = fma(r8, K[27], r10)
			r8 = (0.0 + r9)
			r9 = (r11 * r11)
			r10 = (0.0 + r12)
			r12 = fma(r8, r8, r9)
			r9 = fma(r10, r10, r12)
			r12 = sqrt(r9)
			r13 = (r12 > 0.0)
			r12 = (K[15] + r11)
			r14 = (K[16] + r8)
			r15 = (K[19] + r10)
			r16 = r15
			r17 = r12
			r18 = r14
			if r13 then
				r13 = (0.0 < D[2][4])
				r19 = sqrt(K[8])
				r20 = rsq(r9)
				r9 = (r19 > 0.0)
				r19 = (r11 * r20)
				r11 = (r8 * r20)
				r8 = (r10 * r20)
				if (not r13) then
					r13 = A.LocalVecAttr[1]
					r20 = A.LocalVecAttr[2]
					r10 = A.LocalVecAttr[3]
					r21 = (r13 * r13)
					r13 = fma(r20, r20, r21)
					r20 = fma(r10, r10, r13)
					r13 = sqrt(r20)
					r20 = (K[9] * r13)
					r10 = (K[25] * r13)
					r21 = (K[24] * r13)
					r5 = r20
					r7 = r10
					r6 = r21
				end
				if r9 then
					r9 = (K[9] * r19)
					r19 = (r5 * 2)
					r5 = (r7 * 2)
					r7 = (r6 * 2)
					r6 = fma(K[25], r11, r9)
					r11 = fma(K[24], r8, r6)
					r8 = fma(r11, r19, r12)
					r12 = fma(r11, r5, r14)
					r14 = fma(r11, r7, r15)
					r16 = r14
					r17 = r8
					r18 = r12
				end
			end
			r12 = (K[23] + r16)
			r16 = (K[10] + r17)
			r17 = fma(K[13], r16, K[15])
			r8 = r17
			if K[18] then
				r17 = fma(r16, K[12], K[15])
				r8 = r17
			end
			r17 = (K[21] + r18)
			r18 = (r8 * W[11][1])
			r16 = fma(K[13], r17, K[16])
			r14 = fma(K[13], r12, K[19])
			r15 = r16
			r16 = r14
			if K[18] then
				r14 = fma(r17, K[12], K[16])
				r15 = r14
			end
			if K[18] then
				r14 = fma(r12, K[12], K[19])
				r16 = r14
			end
			r14 = (r8 * W[10][1])
			r12 = (r8 * W[9][1])
			r17 = (r8 * W[8][1])
			r8 = fma(r15, W[11][2], r18)
			r18 = fma(r15, W[10][2], r14)
			r14 = fma(r15, W[9][2], r12)
			r12 = fma(r15, W[8][2], r17)
			r15 = fma(r16, W[11][3], r8)
			r8 = fma(r16, W[10][3], r18)
			r18 = fma(r16, W[9][3], r14)
			r14 = fma(r16, W[8][3], r12)
			r16 = (r15 + W[11][4])
			r15 = (r8 + W[10][4])
			r8 = (r18 + W[9][4])
			r18 = (r14 + W[8][4])
			r3 = r18
			r2 = r8
			r1 = r15
			r4 = r16
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

