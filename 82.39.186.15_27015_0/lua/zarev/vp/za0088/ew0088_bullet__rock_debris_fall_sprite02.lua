-- oink.industries
-- lua source: lua/zarev/vp/za0088/ew0088_bullet__rock_debris_fall_sprite02.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42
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
			r3 = W[18][2]
		else
			r3 = 0
		end
		if K[5] then
			r2 = (r3 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[6]) then
		else
			r2 = A.RandomAttr[2]
			r3 = A.ScaleAttr[1]
			r4 = A.ScaleAttr[2]
			r5 = A.ScaleAttr[3]
			r6 = A.RandomAttr[3]
			r7 = A.EmtMat0Attr[1]
			r8 = A.EmtMat0Attr[2]
			r9 = A.EmtMat0Attr[3]
			r10 = A.RandomAttr[1]
			r11 = A.EmtMat1Attr[1]
			r12 = A.EmtMat1Attr[2]
			r13 = A.EmtMat1Attr[3]
			r14 = (r2 * 2.0)
			r15 = floor(r14)
			r14 = (r5 * 1.0800000429153442)
			r5 = A.EmtMat2Attr[1]
			r16 = A.EmtMat2Attr[2]
			r17 = A.EmtMat2Attr[3]
			r18 = (r2 + r6)
			r19 = (r8 * r8)
			r20 = (r7 * r7)
			r21 = (r6 * 2.0)
			r22 = (r10 + r2)
			r23 = floor(r21)
			r21 = (r10 + r6)
			r24 = (r10 * 2.0)
			r25 = fma(r18, 0.5, (-0.5))
			r18 = floor(r24)
			r24 = mn(0.0, r10)
			r26 = fma(r22, 0.5, (-0.5))
			r22 = fma(r21, 0.5, (-0.5))
			r21 = fma(r12, r12, r19)
			K[30] = (r14 * D[3][4])
			r14 = fma(r11, r11, r20)
			r20 = (r24 + (-0.0))
			r24 = clamp(r20, 0.0, 1.0)
			r20 = (r26 * 0.01745329238474369)
			r26 = (r15 < 0.0)
			r19 = (r26 and 1.0 or 0.0)
			r26 = fma(r16, r16, r21)
			r21 = (r15 > 0.0)
			r15 = (r21 and 1.0 or 0.0)
			r21 = sqrt(r26)
			r27 = fma(r5, r5, r14)
			r14 = (r9 * r9)
			r28 = sqrt(r27)
			r29 = (r23 < 0.0)
			r30 = (r29 and 1.0 or 0.0)
			r29 = (r24 + r3)
			r24 = (r23 > 0.0)
			r23 = (r24 and 1.0 or 0.0)
			r24 = (0.0 - r19)
			r19 = (r24 + r15)
			r15 = (r18 < 0.0)
			r24 = (r15 and 1.0 or 0.0)
			r15 = fma(r13, r13, r14)
			r14 = (r18 > 0.0)
			r18 = (r14 and 1.0 or 0.0)
			r14 = (r25 * 0.01745329238474369)
			r25 = (0.0 - r30)
			r30 = (r25 + r23)
			r25 = fma(r20, 2.0, 0.087266460061073303)
			r20 = fma(r17, r17, r15)
			r15 = (0.0 - r24)
			r24 = (r15 + r18)
			r18 = (r22 * 0.01745329238474369)
			r22 = sqrt(r20)
			r15 = (r21 > 0.0)
			r21 = (r1 * (-0.014499555797527194))
			r23 = A.InitRotateAttr[1]
			r3 = A.InitRotateAttr[2]
			r31 = A.InitRotateAttr[3]
			r32 = (r28 > 0.0)
			r28 = (r4 * 1.0800000429153442)
			r4 = (r1 + D[2][4])
			r1 = r26
			r33 = r20
			r34 = r24
			if r15 then
				r35 = rsq(r26)
				r1 = r35
			end
			r35 = r1
			r26 = (r22 > 0.0)
			r22 = exp2(r21)
			K[11] = (r28 * D[3][3])
			r28 = fma(r14, 2.0, 0.087266460061073303)
			r14 = fma(r18, 2.0, 0.087266460061073303)
			r18 = (r19 * 1)
			r19 = (r30 * 1)
			r30 = K[11]
			r21 = r19
			r36 = r18
			if r26 then
				r37 = rsq(r20)
				r33 = r37
			end
			r37 = (r24 * 1)
			r24 = r33
			if r32 then
				r20 = rsq(r27)
				r30 = r20
			end
			r20 = fma(r22, (-100.00009536752259), 100.00009536752259)
			r22 = (r25 * r18)
			r27 = (r28 * r19)
			r38 = (r14 * r37)
			r39 = r38
			r40 = (r18 * r23)
			r18 = (r19 * r3)
			r19 = (r37 * r31)
			r37 = fma(r27, (-2.0), r28)
			r27 = fma(r22, (-2.0), r25)
			r25 = fma(r38, (-2.0), r14)
			r14 = fma(r40, (-2.0), r23)
			r23 = fma(r18, (-2.0), r3)
			r18 = fma(r19, (-2.0), r31)
			r31 = (r6 + (-0.5))
			r6 = r18
			r19 = (r4 * (-0.089267341756292667))
			r3 = exp2(r19)
			r19 = fma((-16.161509815523335), r3, 16.161509815523335)
			r3 = (0.0 - r19)
			r19 = (r4 + r3)
			r3 = (r19 * 16.666666004392862)
			r19 = (r3 * 0.0099999997764825821)
			r3 = (r19 * 0)
			r40 = (r19 * (-1))
			r38 = (r19 * 0)
			r19 = (r4 * (-0.089267341756292667))
			r4 = exp2(r19)
			r19 = fma(r4, (-16.666666004392862), 16.666666004392862)
			if r32 then
				r4 = (r30 * r11)
				r22 = r4
			else
				r22 = 16.666666004392862
			end
			r4 = A.LocalVecAttr[1]
			r28 = A.LocalVecAttr[2]
			r41 = A.LocalVecAttr[3]
			K[15] = r22
			if (not r32) then
				K[15] = 0
			end
			r22 = A.ScaleAttr[4]
			if r15 then
				r42 = (r1 * r12)
				r39 = r42
			end
			K[27] = r39
			if (not r15) then
				K[27] = 0
			end
			r39 = fma(r31, 6.2831854820251465, r18)
			if r32 then
				r31 = (r30 * r7)
				r18 = r31
			else
				r18 = 0.93999999761581421
			end
			K[17] = r18
			if r32 then
				r18 = (r30 * r5)
				r6 = r18
			end
			r18 = A.LocalPosAttr[1]
			r30 = A.LocalPosAttr[2]
			r31 = A.LocalPosAttr[3]
			K[22] = r6
			if r26 then
				r6 = (r33 * r13)
				r21 = r6
			end
			K[12] = r21
			if (not r26) then
				K[12] = 0
			end
			if (not r32) then
				K[17] = 0
			end
			r21 = (r40 * K[15])
			if r15 then
				r6 = (r1 * r8)
				r34 = r6
			end
			K[31] = r34
			if (not r15) then
				K[31] = 0
			end
			r34 = (r40 * K[27])
			if r26 then
				r6 = (r33 * r9)
				r36 = r6
			end
			K[8] = r36
			if (not r26) then
				K[8] = 0
			end
			r36 = (r40 * K[12])
			r40 = (r10 + (-0.5))
			if (not r32) then
				K[22] = 0
			end
			r32 = fma(r3, K[17], r21)
			r21 = (r2 + (-0.5))
			if r15 then
				r2 = (r1 * r16)
				r35 = r2
			end
			K[29] = r35
			if (not r15) then
				K[29] = 0
			end
			r15 = fma(r3, K[31], r34)
			r34 = fma(r3, K[8], r36)
			r3 = fma(r38, K[22], r32)
			r32 = fma(r40, 6.2831854820251465, r14)
			r40 = fma(r21, 6.2831854820251465, r23)
			if r26 then
				r21 = (r33 * r17)
				r24 = r21
			end
			r21 = fma(r38, K[29], r15)
			K[24] = r24
			if (not r26) then
				K[24] = 0
			end
			r26 = fma(r25, r20, r39)
			r39 = fma(r19, r4, r3)
			r3 = fma(r27, r20, r32)
			r32 = fma(r37, r20, r40)
			r20 = fma(r19, r28, r21)
			r28 = fma(r38, K[24], r34)
			r38 = (r29 * 1.0800000429153442)
			r29 = fma(r39, r22, r18)
			r18 = fma(r20, r22, r30)
			r20 = cos(r3)
			r30 = cos(r32)
			r39 = fma(r19, r41, r28)
			r19 = sin(r32)
			K[23] = (r38 * D[3][2])
			r38 = cos(r26)
			r32 = (r29 * r11)
			r11 = sin(r26)
			r26 = (r29 * r7)
			r7 = A.EmtMat0Attr[4]
			r28 = (r29 * r5)
			K[32] = sin(r3)
			r3 = A.EmtMat1Attr[4]
			r5 = fma(r39, r22, r31)
			r39 = fma(r18, r12, r32)
			r12 = A.EmtMat2Attr[4]
			r32 = (r30 * r38)
			r31 = (r19 * r38)
			K[18] = (r20 * r38)
			r38 = (r30 * r11)
			r22 = fma(r18, r8, r26)
			r8 = (r11 * r19)
			K[14] = (r20 * r30)
			K[33] = (r20 * r11)
			K[28] = (r20 * r19)
			r20 = (0.0 - r38)
			K[26] = fma(K[32], r31, r20)
			r20 = fma(r5, r9, r22)
			r9 = fma(r18, r16, r28)
			K[25] = fma(K[32], r8, r32)
			K[34] = fma(K[32], r32, r8)
			r8 = fma(r5, r13, r39)
			K[9] = (r20 + r7)
			r7 = fma(r5, r17, r9)
			K[16] = (r8 + r3)
			r8 = (0.0 - W[17][1])
			r3 = (K[9] + r8)
			r8 = (0.0 - r31)
			K[10] = fma(K[32], r38, r8)
			r38 = (0.0 - W[17][2])
			r8 = (K[16] + r38)
			r38 = (r3 * r3)
			K[19] = (r7 + r12)
			r7 = fma(r8, r8, r38)
			r8 = (0.0 - W[17][3])
			r38 = (K[19] + r8)
			r8 = fma(r38, r38, r7)
			r7 = sqrt(r8)
			r8 = mx(r7, 16)
			K[21] = (r8 * 0.0625)
			K[20] = (0.0 - K[9])
			K[7] = (0.0 - K[16])
			K[13] = (0.0 - K[19])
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[30] * r7)
			r7 = (K[11] * r8)
			r8 = (K[23] * r6)
			r6 = (K[26] * r5)
			r9 = (K[18] * r5)
			r10 = (K[34] * r5)
			r11 = fma(K[25], r8, r6)
			r6 = (0.0 * r5)
			r5 = fma(K[33], r8, r9)
			r9 = (0.0 - r7)
			r12 = fma(K[28], r9, r11)
			r11 = fma(0.0, r8, r6)
			r6 = fma(K[10], r8, r10)
			r10 = fma(K[32], r7, r5)
			r5 = (0.0 + r12)
			r12 = (0.0 - r7)
			r8 = fma(0.0, r12, r11)
			r11 = (0.0 - r7)
			r7 = fma(K[14], r11, r6)
			r6 = (0.0 + r10)
			r10 = (r5 * K[17])
			r11 = (r5 * K[15])
			r12 = (0.0 + r7)
			r7 = fma(r6, K[31], r10)
			r10 = (r5 * K[22])
			r5 = fma(r6, K[27], r11)
			r11 = (r8 + 1.0)
			r8 = fma(r12, K[8], r7)
			r7 = fma(r6, K[29], r10)
			r6 = fma(r12, K[12], r5)
			r5 = fma(K[9], r11, r8)
			r8 = fma(r12, K[24], r7)
			r12 = fma(K[16], r11, r6)
			r6 = (K[20] + r5)
			r5 = fma(K[19], r11, r8)
			r8 = (K[7] + r12)
			r12 = fma(K[21], r6, K[9])
			r6 = (K[13] + r5)
			r5 = fma(K[21], r8, K[16])
			r8 = (r12 * W[9][1])
			r11 = (r12 * W[11][1])
			r7 = (r12 * W[10][1])
			r10 = (r12 * W[8][1])
			r12 = fma(K[21], r6, K[19])
			r6 = fma(r5, W[9][2], r8)
			r8 = fma(r5, W[11][2], r11)
			r11 = fma(r5, W[10][2], r7)
			r7 = fma(r5, W[8][2], r10)
			r10 = fma(r12, W[9][3], r6)
			r6 = fma(r12, W[11][3], r8)
			r8 = fma(r12, W[10][3], r11)
			r11 = fma(r12, W[8][3], r7)
			r12 = (r10 + W[9][4])
			r10 = (r6 + W[11][4])
			r6 = (r8 + W[10][4])
			r8 = (r11 + W[8][4])
			r2 = r8
			r4 = r12
			r1 = r6
			r3 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

