-- oink.industries
-- lua source: lua/zarev/vp/za0416/ew0416_bullet__wind.lua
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
			r12 = A.ScaleAttr[1]
			r13 = (r4 * r4)
			r14 = (r2 * r2)
			r15 = (r5 * r5)
			r16 = fma(r6, r6, r13)
			r13 = fma(r7, r7, r14)
			r14 = A.RandomAttr[1]
			r17 = fma(r8, r8, r15)
			r15 = fma(r9, r9, r16)
			r16 = fma(r10, r10, r13)
			r13 = sqrt(r15)
			r18 = fma(r11, r11, r17)
			r17 = sqrt(r16)
			r19 = sqrt(r18)
			r20 = (r13 > 0.0)
			r21 = (r17 > 0.0)
			r17 = (r19 > 0.0)
			r22 = mn(0.0, r14)
			r23 = r15
			r24 = r13
			r13 = r19
			if r20 then
				r19 = rsq(r15)
				r23 = r19
			end
			if r21 then
				r19 = rsq(r16)
				r16 = r19
			else
				r16 = 0
			end
			r19 = r16
			if r17 then
				r16 = rsq(r18)
				r24 = r16
			end
			if (not r20) then
				r13 = 0
			end
			r16 = (r22 + (-0.0))
			r22 = clamp(r16, 0.0, 1.0)
			K[23] = r13
			if (not r21) then
				r19 = 0
			end
			K[9] = r19
			r13 = (r22 + r12)
			if r20 then
				r22 = (r23 * r4)
				K[23] = r22
			end
			if r20 then
				r22 = (r23 * r6)
				K[15] = r22
			else
				K[15] = 0
			end
			if r21 then
				r22 = (r19 * r2)
				K[26] = r22
			else
				K[26] = 0
			end
			if r21 then
				r22 = (r19 * r7)
				K[12] = r22
			else
				K[12] = 0
			end
			if r20 then
				r20 = (r23 * r9)
				K[30] = r20
			else
				K[30] = 0
			end
			if r21 then
				r21 = (r19 * r10)
				K[9] = r21
			end
			if r17 then
				r21 = (r24 * r5)
				r19 = r21
			else
				r19 = 0
			end
			K[27] = r19
			if r17 then
				r19 = (r24 * r8)
				K[24] = r19
			else
				K[24] = 0
			end
			if r17 then
				r19 = (r24 * r11)
				K[28] = r19
			else
				K[28] = 0
			end
			if (not r17) then
				K[27] = 0
			end
			r17 = (1.0 / r3)
			r3 = (r1 * r17)
			r17 = A.RandomAttr[2]
			r19 = A.RandomAttr[3]
			r24 = (r14 + r17)
			r21 = (r17 + r19)
			r20 = (r14 + r19)
			r23 = fma(r24, 0.5, (-0.5))
			r24 = fma(r21, 0.5, (-0.5))
			r21 = fma(r20, 0.5, (-0.5))
			r20 = (r14 * 2.0)
			r22 = floor(r20)
			r20 = (r3 + 0)
			r12 = (r3 + (-0.18999999761581421))
			r16 = fma(r20, 14.027105839969057, 0.34999999403953552)
			r18 = fma(r20, 14.027105839969057, 0.34999999403953552)
			r15 = fma(r20, 14.027105839969057, 0.34999999403953552)
			r20 = (r17 * 2.0)
			r25 = floor(r20)
			r20 = fma(6.1615989144007797, r12, 3.0151500701904297)
			r26 = fma(6.1615989144007797, r12, 3.0151500701904297)
			r27 = fma(6.1615989144007797, r12, 3.0151500701904297)
			r12 = (r22 < 0.0)
			r28 = (r12 and 1.0 or 0.0)
			r12 = (r22 > 0.0)
			r22 = (r12 and 1.0 or 0.0)
			r12 = (r3 + (-0.34000000357627869))
			r29 = (0.0 - r28)
			r28 = (r29 + r22)
			r22 = (r3 >= 0)
			r29 = (r22 and 1.0 or 0.0)
			r22 = fma(r12, 1.9331381794993929, 3.9393899440765381)
			r30 = fma(r12, 1.9331381794993929, 3.9393899440765381)
			r31 = (r3 >= 0.18999999761581421)
			r32 = (r31 and 1.0 or 0.0)
			r31 = fma(r12, 1.9331381794993929, 3.9393899440765381)
			r12 = (r19 * 2.0)
			r33 = floor(r12)
			r12 = (r25 < 0.0)
			r34 = (r12 and 1.0 or 0.0)
			r12 = fma(r29, (-0.34999999403953552), 0.34999999403953552)
			r35 = (r25 > 0.0)
			r25 = (r35 and 1.0 or 0.0)
			r35 = fma(r29, (-0.34999999403953552), 0.34999999403953552)
			r36 = (r3 + (-0.62999999523162842))
			r37 = (r21 * 0)
			r21 = fma(r29, (-0.34999999403953552), 0.34999999403953552)
			r38 = (0.0 - r32)
			r39 = fma(r29, r38, r29)
			r29 = (r1 * (-1/0))
			r38 = fma(r36, 1.3513513339358236, 4.5)
			r40 = fma(r36, 1.3513513339358236, 4.5)
			r41 = (r33 < 0.0)
			r42 = (r41 and 1.0 or 0.0)
			r41 = fma(r36, 1.3513513339358236, 4.5)
			r36 = fma(r16, r39, r12)
			r12 = fma(r18, r39, r35)
			r18 = A.InitRotateAttr[1]
			r35 = A.InitRotateAttr[2]
			r16 = A.InitRotateAttr[3]
			r43 = (r33 > 0.0)
			r33 = (r43 and 1.0 or 0.0)
			r43 = (0.0 - r34)
			r34 = (r43 + r25)
			r43 = (r3 >= 0.34000000357627869)
			r25 = (r43 and 1.0 or 0.0)
			r43 = (r24 * 0)
			r24 = fma(r15, r39, r21)
			r15 = exp2(r29)
			r29 = (0.0 - r42)
			r42 = (r29 + r33)
			r33 = (0.0 - r25)
			r29 = fma(r32, r33, r32)
			r32 = (r3 >= 0.62999999523162842)
			r33 = (r32 and 1.0 or 0.0)
			r32 = (r28 * 0)
			r28 = (r34 * 0)
			r34 = (r42 * 0)
			r42 = fma(r37, 2.0, 0)
			r37 = fma(r43, 2.0, 0.01745329238474369)
			r43 = (0.0 - r33)
			r39 = fma(r25, r43, r25)
			r25 = fma(r26, r29, r12)
			r12 = fma(r20, r29, r36)
			r36 = fma(r27, r29, r24)
			r29 = fma(r15, (-1), 1)
			r15 = (r42 * r32)
			r24 = (r37 * r34)
			r27 = fma(r30, r39, r25)
			r30 = (r32 * r16)
			r32 = (r34 * r35)
			r34 = fma(r22, r39, r12)
			r22 = fma(r31, r39, r36)
			r31 = (r23 * 0)
			r23 = fma(r30, (-2.0), r16)
			r16 = (r19 + (-0.5))
			r19 = fma(r32, (-2.0), r35)
			r35 = A.ScaleAttr[3]
			r32 = (r17 + (-0.5))
			r17 = (r28 * r18)
			r30 = fma(r31, 2.0, 0)
			r31 = fma(r16, 0, r23)
			r23 = fma(r24, (-2.0), r37)
			r24 = A.ScaleAttr[2]
			r37 = fma(r15, (-2.0), r42)
			r15 = fma(r32, 6.2831854820251465, r19)
			r19 = (r3 >= 1)
			r3 = (r19 and 1.0 or 0.0)
			r19 = A.ScaleAttr[4]
			r32 = (r1 + D[2][4])
			r1 = fma(r17, (-2.0), r18)
			r18 = A.LocalVecAttr[1]
			r17 = A.LocalVecAttr[2]
			r42 = A.LocalVecAttr[3]
			r16 = fma(r37, r29, r31)
			r31 = (0.0 - r3)
			r37 = fma(r33, r31, r33)
			r33 = fma(r23, r29, r15)
			r23 = (r14 + (-0.5))
			r14 = (r32 * r32)
			r15 = (r30 * r28)
			r28 = fma(r38, r37, r34)
			r34 = fma(r23, 0, r1)
			r1 = cos(r16)
			r23 = sin(r16)
			r16 = (r14 * 0)
			r14 = cos(r33)
			r38 = fma(r15, (-2.0), r30)
			r30 = sin(r33)
			r33 = fma(r40, r37, r27)
			r27 = fma(r41, r37, r22)
			r37 = (r16 * 0.5)
			r22 = (r37 * (-1))
			r37 = fma(r38, r29, r34)
			r29 = (r16 * 0.5)
			r38 = (r29 * 0)
			r29 = fma(r3, 5, r33)
			r33 = (r16 * 0.5)
			r16 = (r33 * 0)
			r33 = fma(r3, 5, r28)
			r28 = A.LocalPosAttr[1]
			r34 = A.LocalPosAttr[2]
			r41 = A.LocalPosAttr[3]
			r40 = (r29 * r24)
			K[22] = sin(r37)
			r24 = fma(r3, 5, r27)
			r3 = fma(r32, r18, r16)
			r16 = (r13 * r33)
			r13 = cos(r37)
			r37 = (r1 * r30)
			r33 = (r14 * r23)
			K[11] = (r40 * D[3][3])
			r40 = fma(r32, r17, r22)
			r17 = (r24 * r35)
			K[8] = (r16 * D[3][2])
			r16 = (r1 * r14)
			r35 = (r23 * r30)
			r24 = (0.0 - r33)
			K[14] = fma(K[22], r37, r24)
			r24 = fma(r32, r42, r38)
			K[13] = (r17 * D[3][4])
			K[17] = (r13 * r1)
			K[16] = fma(K[22], r35, r16)
			K[29] = (r13 * r23)
			K[20] = (r13 * r30)
			K[18] = fma(K[22], r16, r35)
			r16 = fma(r3, r19, r28)
			r28 = fma(r40, r19, r34)
			r34 = A.EmtMat1Attr[4]
			r40 = fma(r24, r19, r41)
			r41 = A.EmtMat0Attr[4]
			r19 = (0.0 - r37)
			K[25] = fma(K[22], r33, r19)
			r33 = (r16 * r4)
			K[10] = (r13 * r14)
			r13 = fma(r28, r2, r33)
			r33 = A.EmtMat2Attr[4]
			r2 = (r16 * r6)
			r6 = (r16 * r9)
			r16 = fma(r28, r7, r2)
			r2 = fma(r40, r5, r13)
			r13 = fma(r28, r10, r6)
			r28 = fma(r40, r8, r16)
			K[21] = (r2 + r41)
			r2 = fma(r40, r11, r13)
			K[7] = (r28 + r34)
			K[19] = (r2 + r33)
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
			r5 = fma(0.5, 0, r6)
			r6 = (K[11] * r5)
			r5 = (K[8] * r8)
			r8 = (r6 * K[14])
			r9 = (K[13] * r7)
			r7 = (r6 * K[17])
			r10 = fma(r5, K[16], r8)
			r8 = fma(r5, K[29], r7)
			r7 = fma(K[20], r9, r10)
			r10 = (r6 * K[18])
			r11 = (0.0 * r6)
			r6 = (0.0 - r9)
			r12 = fma(K[22], r6, r8)
			r6 = (0.0 + r7)
			r7 = fma(r5, K[25], r10)
			r10 = fma(0.0, r5, r11)
			r5 = (0.0 + r12)
			r12 = (r6 * K[23])
			r11 = fma(K[10], r9, r7)
			r7 = (r6 * K[15])
			r8 = fma(r5, K[26], r12)
			r12 = (0.0 + r11)
			r11 = fma(0.0, r9, r10)
			r9 = (r6 * K[30])
			r6 = fma(r5, K[12], r7)
			r7 = fma(r12, K[27], r8)
			r8 = (r11 + 1.0)
			r11 = fma(r5, K[9], r9)
			r5 = fma(r12, K[24], r6)
			r6 = fma(K[21], r8, r7)
			r7 = fma(r12, K[28], r11)
			r11 = fma(K[7], r8, r5)
			r5 = (r6 * W[11][1])
			r12 = (r6 * W[10][1])
			r9 = (r6 * W[8][1])
			r10 = (r6 * W[9][1])
			r6 = fma(K[19], r8, r7)
			r7 = fma(r11, W[11][2], r5)
			r5 = fma(r11, W[10][2], r12)
			r12 = fma(r11, W[8][2], r9)
			r9 = fma(r11, W[9][2], r10)
			r10 = fma(r6, W[11][3], r7)
			r7 = fma(r6, W[10][3], r5)
			r5 = fma(r6, W[8][3], r12)
			r12 = fma(r6, W[9][3], r9)
			r9 = (r10 + W[11][4])
			r10 = (r7 + W[10][4])
			r7 = (r5 + W[8][4])
			r5 = (r12 + W[9][4])
			r3 = r7
			r2 = r5
			r1 = r10
			r4 = r9
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

