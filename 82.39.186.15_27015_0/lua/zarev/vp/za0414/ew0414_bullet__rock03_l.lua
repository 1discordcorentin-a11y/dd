-- oink.industries
-- lua source: lua/zarev/vp/za0414/ew0414_bullet__rock03_l.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39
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
			r13 = (r2 * r2)
			r14 = (r4 * r4)
			r15 = (r5 * r5)
			r16 = fma(r7, r7, r13)
			r13 = fma(r6, r6, r14)
			r14 = fma(r8, r8, r15)
			r15 = fma(r10, r10, r16)
			r16 = fma(r9, r9, r13)
			r13 = sqrt(r15)
			r17 = fma(r11, r11, r14)
			r14 = sqrt(r16)
			r18 = mn(0.0, r12)
			r19 = sqrt(r17)
			r20 = (r18 + (-0.0))
			r18 = clamp(r20, 0.0, 1.0)
			r20 = (r13 > 0.0)
			r21 = (r14 > 0.0)
			r14 = A.ScaleAttr[1]
			r22 = (r19 > 0.0)
			r23 = r16
			r24 = r19
			r19 = r13
			r13 = r14
			if r20 then
				r25 = rsq(r15)
				r15 = r25
			else
				r15 = 0
			end
			r25 = r15
			if (not r20) then
				r25 = 0
			end
			K[12] = r25
			if r21 then
				r15 = rsq(r16)
				r23 = r15
			end
			if (not r21) then
				r24 = 0
			end
			K[14] = r24
			if r22 then
				r24 = rsq(r17)
				r17 = r24
			else
				r17 = 0
			end
			if (not r21) then
				r19 = 0
			end
			K[17] = r19
			r19 = (r18 + r14)
			if r20 then
				r14 = (r25 * r2)
				K[22] = r14
			else
				K[22] = 0
			end
			if r20 then
				r14 = (r25 * r7)
				K[31] = r14
			else
				K[31] = 0
			end
			if r21 then
				r14 = (r23 * r4)
				K[17] = r14
			end
			if r21 then
				r14 = (r23 * r6)
				K[14] = r14
			end
			if r21 then
				r14 = (r23 * r9)
				r13 = r14
			end
			K[34] = r13
			if r20 then
				r20 = (r25 * r10)
				K[12] = r20
			end
			if r22 then
				r20 = (r17 * r5)
				K[18] = r20
			else
				K[18] = 0
			end
			if r22 then
				r20 = (r17 * r8)
				K[30] = r20
			else
				K[30] = 0
			end
			if r22 then
				r22 = (r17 * r11)
				K[26] = r22
			else
				K[26] = 0
			end
			if (not r21) then
				K[34] = 0
			end
			r21 = (1.0 / r3)
			r3 = (r1 * r21)
			r21 = A.RandomAttr[2]
			r22 = A.RandomAttr[3]
			r17 = (r12 + r21)
			r20 = (r21 + r22)
			r25 = (r12 + r22)
			r13 = fma(r17, 0.5, (-0.5))
			r17 = fma(r20, 0.5, (-0.5))
			r20 = fma(r25, 0.5, (-0.5))
			r25 = (r21 * 2.0)
			r14 = floor(r25)
			r25 = (r12 * 2.0)
			r23 = floor(r25)
			r25 = (r23 < 0.0)
			r18 = (r25 and 1.0 or 0.0)
			r25 = (r23 > 0.0)
			r23 = (r25 and 1.0 or 0.0)
			r25 = (r22 * 2.0)
			r24 = floor(r25)
			r25 = (r3 + (-0.50999999046325684))
			r15 = (r3 + (-0.64999997615814209))
			r16 = (r3 + 0)
			r26 = fma(0, r25, 1)
			r27 = fma(0, r25, 1)
			r28 = fma(0, r25, 1)
			r25 = fma((-2.857142662515459), r15, 1)
			r29 = fma((-2.857142662515459), r15, 1)
			r30 = fma((-2.857142662515459), r15, 1)
			r15 = (0.0 - r18)
			r18 = (r15 + r23)
			r23 = (r24 < 0.0)
			r15 = (r23 and 1.0 or 0.0)
			r23 = (r24 > 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (r13 * 0.01745329238474369)
			r13 = (r14 < 0.0)
			r31 = (r13 and 1.0 or 0.0)
			r13 = fma(r16, 0, 1)
			r32 = (r14 > 0.0)
			r14 = (r32 and 1.0 or 0.0)
			r32 = fma(r16, 0, 1)
			r33 = fma(r16, 0, 1)
			r16 = (r17 * 0.01745329238474369)
			r17 = (r20 * 0.01745329238474369)
			r20 = (0.0 - r15)
			r15 = (r20 + r24)
			r20 = fma(r23, 2.0, 0.087266460061073303)
			r23 = (r3 >= 0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (0.0 - r31)
			r31 = (r23 + r14)
			r14 = (r3 >= 0.50999999046325684)
			r23 = (r14 and 1.0 or 0.0)
			r14 = fma(r16, 2.0, 0.087266460061073303)
			r16 = fma(r17, 2.0, 0.087266460061073303)
			r17 = (r1 * (-0.014499555797527194))
			r34 = fma(r24, (-1), 1)
			r35 = fma(r24, (-1), 1)
			r36 = fma(r24, (-1), 1)
			r37 = (0.0 - r23)
			r38 = fma(r24, r37, r24)
			r37 = (r3 >= 0.64999997615814209)
			r24 = (r37 and 1.0 or 0.0)
			r37 = exp2(r17)
			r17 = fma(r13, r38, r35)
			r13 = fma(r32, r38, r34)
			r32 = (0.0 - r24)
			r34 = fma(r23, r32, r23)
			r32 = (r3 >= 1)
			r3 = (r32 and 1.0 or 0.0)
			r32 = fma(r33, r38, r36)
			r38 = (r15 * 1)
			r15 = fma(r26, r34, r17)
			r17 = (0.0 - r3)
			r26 = fma(r24, r17, r24)
			r24 = fma(r27, r34, r13)
			r13 = (r31 * 1)
			r31 = (r18 * 1)
			r18 = A.InitRotateAttr[1]
			r27 = A.InitRotateAttr[2]
			r17 = A.InitRotateAttr[3]
			r36 = fma(r25, r26, r15)
			r25 = A.ScaleAttr[2]
			r15 = fma(r29, r26, r24)
			r24 = fma(r28, r34, r32)
			r28 = fma(r37, (-100.00009536752259), 100.00009536752259)
			r37 = fma(r30, r26, r24)
			r26 = (r20 * r13)
			r24 = (r14 * r38)
			r30 = (r16 * r31)
			r32 = (r1 + D[2][4])
			r1 = fma(r26, (-2.0), r20)
			r20 = A.ScaleAttr[3]
			r26 = fma(r24, (-2.0), r14)
			r24 = fma(r30, (-2.0), r16)
			r30 = (r13 * r18)
			r13 = (r38 * r27)
			r38 = (r31 * r17)
			r31 = fma(r30, (-2.0), r18)
			r18 = fma(r13, (-2.0), r27)
			r13 = fma(r38, (-2.0), r17)
			r38 = (r32 * (-0.043943305035189187))
			r17 = exp2(r38)
			r38 = fma((-32.830826421560914), r17, 32.830826421560914)
			r17 = (0.0 - r38)
			r38 = (r32 + r17)
			r17 = (r38 * 33.33336512250753)
			r38 = (r17 * 0.0024999999441206455)
			r17 = (r38 * 0)
			r27 = (r38 * (-1))
			r30 = (r38 * 0)
			r38 = (r32 * (-0.043943305035189187))
			r32 = exp2(r38)
			r38 = fma(r32, (-33.33336512250753), 33.33336512250753)
			r32 = fma(r3, 0, r36)
			r36 = A.LocalVecAttr[1]
			r16 = A.LocalVecAttr[2]
			r14 = A.LocalVecAttr[3]
			r34 = fma(r3, 0, r15)
			r15 = fma(r3, 0, r37)
			r37 = A.ScaleAttr[4]
			r3 = (r12 + (-0.5))
			r12 = (r22 + (-0.5))
			r22 = (r21 + (-0.5))
			r21 = A.LocalPosAttr[1]
			r29 = A.LocalPosAttr[2]
			r33 = A.LocalPosAttr[3]
			r23 = (r27 * K[31])
			r35 = (r27 * K[14])
			r39 = (r27 * K[30])
			r27 = (r19 * r32)
			r32 = fma(r17, K[22], r23)
			r23 = fma(r17, K[17], r35)
			r35 = fma(r17, K[18], r39)
			r39 = fma(r12, 6.2831854820251465, r13)
			r12 = fma(r22, 6.2831854820251465, r18)
			r18 = fma(r3, 6.2831854820251465, r31)
			r3 = fma(r30, K[12], r32)
			r32 = fma(r30, K[34], r23)
			r23 = fma(r30, K[26], r35)
			r35 = fma(r24, r28, r39)
			r24 = fma(r26, r28, r12)
			r26 = fma(r38, r16, r3)
			r16 = fma(r38, r36, r32)
			r32 = fma(r38, r14, r23)
			r14 = (r15 * r20)
			r15 = fma(r1, r28, r18)
			r28 = (r34 * r25)
			r34 = fma(r26, r37, r29)
			r26 = fma(r16, r37, r21)
			r21 = fma(r32, r37, r33)
			K[33] = (r14 * D[3][4])
			r14 = sin(r24)
			r33 = cos(r24)
			K[10] = (r28 * D[3][3])
			r28 = cos(r35)
			r24 = sin(r35)
			K[11] = (r27 * D[3][2])
			r27 = sin(r15)
			r35 = cos(r15)
			r15 = (r26 * r6)
			r6 = (r26 * r9)
			r9 = (r26 * r4)
			K[24] = (r28 * r14)
			K[27] = (r28 * r33)
			r26 = (r14 * r27)
			K[28] = (r28 * r27)
			r4 = (r27 * r33)
			r27 = (r14 * r35)
			r14 = A.EmtMat1Attr[4]
			K[32] = (r28 * r35)
			K[7] = (0.0 - r24)
			r28 = fma(r34, r7, r15)
			r7 = fma(r34, r10, r6)
			r6 = A.EmtMat2Attr[4]
			r10 = fma(r34, r2, r9)
			r9 = (0.0 - r27)
			K[8] = fma(r24, r4, r9)
			r9 = (0.0 - r4)
			K[9] = fma(r24, r27, r9)
			r27 = (r35 * r33)
			r35 = A.EmtMat0Attr[4]
			K[15] = fma(r24, r27, r26)
			r33 = fma(r21, r11, r7)
			K[16] = fma(r24, r26, r27)
			r26 = fma(r21, r8, r28)
			r28 = fma(r21, r5, r10)
			K[21] = (r33 + r6)
			K[23] = (r26 + r14)
			K[25] = (r28 + r35)
			r28 = (0.0 - W[17][1])
			r35 = (K[25] + r28)
			r28 = (0.0 - W[17][2])
			r14 = (K[23] + r28)
			r28 = (r35 * r35)
			r35 = fma(r14, r14, r28)
			r14 = (0.0 - W[17][3])
			r28 = (K[21] + r14)
			r14 = fma(r28, r28, r35)
			r35 = sqrt(r14)
			r14 = mn(r35, 3)
			K[19] = (r14 * 0.33333333333333331)
			K[29] = (0.0 - K[25])
			K[13] = (0.0 - K[23])
			K[20] = (0.0 - K[21])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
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
			r6 = (K[33] * r7)
			r7 = (K[10] * r5)
			r5 = (K[11] * r8)
			r8 = (r7 * K[7])
			r9 = fma(r5, K[27], r8)
			r8 = (r7 * K[32])
			r10 = (r7 * K[28])
			r11 = (0.0 * r7)
			r7 = fma(0.0, r5, r11)
			r11 = fma(r5, K[15], r8)
			r8 = fma(r5, K[8], r10)
			r5 = fma(K[24], r6, r9)
			r9 = fma(0.0, r6, r7)
			r7 = fma(K[9], r6, r11)
			r11 = fma(K[16], r6, r8)
			r8 = (0.0 + r5)
			r5 = (r8 * K[34])
			r6 = (0.0 + r7)
			r7 = (r8 * K[14])
			r10 = (r8 * K[17])
			r8 = fma(r6, K[12], r5)
			r5 = fma(r6, K[31], r7)
			r7 = fma(r6, K[22], r10)
			r6 = (0.0 + r11)
			r11 = fma(r6, K[26], r8)
			r8 = fma(r6, K[18], r7)
			r7 = (r9 + 1.0)
			r9 = fma(r6, K[30], r5)
			r5 = fma(K[25], r7, r8)
			r8 = fma(K[21], r7, r11)
			r11 = fma(K[23], r7, r9)
			r7 = (K[29] + r5)
			r5 = (K[13] + r11)
			r11 = (K[20] + r8)
			r8 = fma(K[19], r7, K[25])
			r7 = fma(K[19], r5, K[23])
			r5 = fma(K[19], r11, K[21])
			r11 = (r8 * W[10][1])
			r9 = (r8 * W[8][1])
			r6 = (r8 * W[9][1])
			r10 = (r8 * W[11][1])
			r8 = fma(r7, W[9][2], r6)
			r6 = fma(r7, W[10][2], r11)
			r11 = fma(r7, W[8][2], r9)
			r9 = fma(r7, W[11][2], r10)
			r10 = fma(r5, W[9][3], r8)
			r8 = fma(r5, W[11][3], r9)
			r9 = fma(r5, W[10][3], r6)
			r6 = fma(r5, W[8][3], r11)
			r11 = (r10 + W[9][4])
			r10 = (r8 + W[11][4])
			r8 = (r9 + W[10][4])
			r9 = (r6 + W[8][4])
			r2 = r9
			r4 = r11
			r1 = r8
			r3 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

