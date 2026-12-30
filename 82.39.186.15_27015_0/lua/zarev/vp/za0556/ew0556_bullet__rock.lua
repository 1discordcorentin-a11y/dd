-- oink.industries
-- lua source: lua/zarev/vp/za0556/ew0556_bullet__rock.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38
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
			r14 = (r5 * r5)
			r15 = (r4 * r4)
			r16 = fma(r7, r7, r13)
			r13 = fma(r8, r8, r14)
			r14 = fma(r6, r6, r15)
			r15 = fma(r10, r10, r16)
			r16 = fma(r11, r11, r13)
			r13 = A.ScaleAttr[1]
			r17 = fma(r9, r9, r14)
			r14 = sqrt(r15)
			r18 = mn(0.0, r12)
			r19 = sqrt(r16)
			r20 = (r18 + (-0.0))
			r18 = clamp(r20, 0.0, 1.0)
			r20 = sqrt(r17)
			r21 = (r14 > 0.0)
			r22 = (r19 > 0.0)
			r23 = (r20 > 0.0)
			r20 = r17
			r24 = r13
			r25 = r19
			r19 = r14
			if r21 then
				r14 = rsq(r15)
				r15 = r14
			else
				r15 = 0
			end
			r14 = (r18 + r13)
			r18 = r15
			if r22 then
				r15 = rsq(r16)
				r16 = r15
			else
				r16 = 0
			end
			r15 = r16
			if (not r21) then
				r18 = 0
			end
			K[20] = r18
			if r23 then
				r13 = rsq(r17)
				r20 = r13
			end
			if r21 then
				r13 = (r18 * r2)
				K[19] = r13
			else
				K[19] = 0
			end
			if r21 then
				r13 = (r18 * r7)
				K[14] = r13
			else
				K[14] = 0
			end
			if r22 then
				r13 = (r16 * r5)
				r17 = r13
			else
				r17 = 0
			end
			K[12] = r17
			if r22 then
				r17 = (r16 * r8)
				r13 = r17
			else
				r13 = 0
			end
			K[7] = r13
			if r21 then
				r21 = (r18 * r10)
				K[20] = r21
			end
			if r22 then
				r21 = (r16 * r11)
				r15 = r21
			end
			K[11] = r15
			if (not r23) then
				r24 = 0
			end
			K[10] = r24
			if (not r23) then
				r25 = 0
			end
			K[27] = r25
			if (not r23) then
				r19 = 0
			end
			K[34] = r19
			if (not r22) then
				K[11] = 0
			end
			if (not r22) then
				K[7] = 0
			end
			if (not r22) then
				K[12] = 0
			end
			if r23 then
				r22 = (r20 * r4)
				K[34] = r22
			end
			if r23 then
				r22 = (r20 * r6)
				K[27] = r22
			end
			if r23 then
				r23 = (r20 * r9)
				K[10] = r23
			end
			r23 = (1.0 / r3)
			r3 = (r1 * r23)
			r23 = A.RandomAttr[3]
			r20 = A.RandomAttr[2]
			r22 = (r12 + r23)
			r19 = (r12 + r20)
			r25 = (r20 + r23)
			r24 = fma(r19, 0.5, (-0.5))
			r19 = fma(r25, 0.5, (-0.5))
			r25 = fma(r22, 0.5, (-0.5))
			r22 = (r12 * 2.0)
			r15 = floor(r22)
			r22 = (r20 * 2.0)
			r21 = floor(r22)
			r22 = (r23 * 2.0)
			r16 = floor(r22)
			r22 = (r15 < 0.0)
			r18 = (r22 and 1.0 or 0.0)
			r22 = (r15 > 0.0)
			r15 = (r22 and 1.0 or 0.0)
			r22 = (r3 + (-0.10999999940395355))
			r13 = (r3 + 0)
			r17 = (r21 < 0.0)
			r26 = (r17 and 1.0 or 0.0)
			r17 = (r21 > 0.0)
			r21 = (r17 and 1.0 or 0.0)
			r17 = (0.0 - r18)
			r18 = (r17 + r15)
			r15 = (r3 + (-0.60000002384185791))
			r17 = fma(0, r22, 1)
			r27 = fma(0, r22, 1)
			r28 = fma(0, r22, 1)
			r22 = fma(r13, 9.0909091401691278, 0)
			r29 = (r16 < 0.0)
			r30 = (r29 and 1.0 or 0.0)
			r29 = fma(r13, 9.0909091401691278, 0)
			r31 = (r16 > 0.0)
			r16 = (r31 and 1.0 or 0.0)
			r31 = fma(r13, 9.0909091401691278, 0)
			r13 = fma((-2.5000001490116208), r15, 1)
			r32 = fma((-2.5000001490116208), r15, 1)
			r33 = fma((-2.5000001490116208), r15, 1)
			r15 = (r24 * 0.01745329238474369)
			r24 = (0.0 - r30)
			r30 = (r24 + r16)
			r16 = (r19 * 0.01745329238474369)
			r19 = (0.0 - r26)
			r26 = (r19 + r21)
			r19 = (r3 >= 0)
			r21 = (r19 and 1.0 or 0.0)
			r19 = (r1 * (-0.014499555797527194))
			r24 = (r3 >= 0.10999999940395355)
			r34 = (r24 and 1.0 or 0.0)
			r24 = fma(r15, 2.0, 0.087266460061073303)
			r15 = fma(r16, 2.0, 0.087266460061073303)
			r16 = fma(r21, 0, 0)
			r35 = fma(r21, 0, 0)
			r36 = fma(r21, 0, 0)
			r37 = (0.0 - r34)
			r38 = fma(r21, r37, r21)
			r21 = (r25 * 0.01745329238474369)
			r25 = (r3 >= 0.60000002384185791)
			r37 = (r25 and 1.0 or 0.0)
			r25 = fma(r29, r38, r35)
			r29 = exp2(r19)
			r19 = (r26 * 1)
			r26 = fma(r21, 2.0, 0.087266460061073303)
			r21 = fma(r31, r38, r36)
			r31 = fma(r22, r38, r16)
			r16 = (0.0 - r37)
			r22 = fma(r34, r16, r34)
			r34 = (r18 * 1)
			r18 = (r3 >= 1)
			r3 = (r18 and 1.0 or 0.0)
			r18 = fma(r17, r22, r31)
			r31 = A.InitRotateAttr[1]
			r17 = A.InitRotateAttr[2]
			r16 = A.InitRotateAttr[3]
			r38 = fma(r27, r22, r25)
			r25 = fma(r28, r22, r21)
			r21 = (r30 * 1)
			r30 = (0.0 - r3)
			r22 = fma(r37, r30, r37)
			r37 = fma(r29, (-100.00009536752259), 100.00009536752259)
			r29 = fma(r13, r22, r18)
			r18 = (r24 * r19)
			r13 = fma(r32, r22, r38)
			r38 = fma(r33, r22, r25)
			r22 = (r15 * r21)
			r25 = (r26 * r34)
			r33 = fma(r18, (-2.0), r24)
			r24 = fma(r22, (-2.0), r15)
			r15 = (r34 * r16)
			r34 = (r21 * r17)
			r21 = (r1 + D[2][4])
			r1 = fma(r25, (-2.0), r26)
			r26 = (r19 * r31)
			r19 = fma(r15, (-2.0), r16)
			r16 = fma(r34, (-2.0), r17)
			r17 = fma(r26, (-2.0), r31)
			r31 = (r21 * (-0.089267341756292667))
			r26 = exp2(r31)
			r31 = fma((-16.161509815523335), r26, 16.161509815523335)
			r26 = (0.0 - r31)
			r31 = (r21 + r26)
			r26 = (r31 * 16.666666004392862)
			r31 = (r26 * 0.0080000003799796104)
			r26 = (r31 * 0)
			r34 = (r31 * (-1))
			r15 = (r31 * 0)
			r31 = (r21 * (-0.089267341756292667))
			r21 = exp2(r31)
			r31 = fma(r21, (-16.666666004392862), 16.666666004392862)
			r21 = fma(r3, 0, r29)
			r29 = A.ScaleAttr[2]
			r25 = fma(r3, 0, r13)
			r13 = fma(r3, 0, r38)
			r3 = A.ScaleAttr[3]
			r38 = (r34 * K[14])
			r22 = (r12 + (-0.5))
			r12 = (r20 + (-0.5))
			r20 = (r23 + (-0.5))
			r23 = (r34 * K[27])
			r18 = (r34 * K[7])
			r34 = fma(r26, K[19], r38)
			r38 = fma(r22, 6.2831854820251465, r17)
			r17 = fma(r12, 6.2831854820251465, r16)
			r16 = fma(r20, 6.2831854820251465, r19)
			r20 = fma(r24, r37, r17)
			r24 = A.ScaleAttr[4]
			r17 = fma(r1, r37, r16)
			r1 = fma(r33, r37, r38)
			r33 = (r14 * r21)
			r21 = (r25 * r29)
			r25 = A.LocalVecAttr[1]
			r29 = A.LocalVecAttr[2]
			r14 = A.LocalVecAttr[3]
			r38 = fma(r26, K[12], r18)
			r18 = (r13 * r3)
			r3 = A.LocalPosAttr[1]
			r13 = A.LocalPosAttr[2]
			r37 = A.LocalPosAttr[3]
			r16 = fma(r15, K[11], r38)
			r38 = fma(r26, K[34], r23)
			r26 = fma(r15, K[20], r34)
			r34 = fma(r15, K[10], r38)
			r15 = fma(r31, r25, r34)
			r25 = fma(r31, r29, r26)
			r29 = fma(r31, r14, r16)
			r14 = fma(r15, r24, r3)
			r3 = fma(r25, r24, r13)
			r25 = cos(r1)
			r13 = fma(r29, r24, r37)
			r24 = cos(r17)
			r29 = sin(r17)
			K[16] = (r33 * D[3][2])
			r33 = sin(r20)
			K[17] = (r18 * D[3][4])
			r18 = cos(r20)
			r20 = (r14 * r9)
			r9 = (r14 * r6)
			r6 = (r14 * r4)
			r14 = (r24 * r33)
			r4 = (r24 * r18)
			K[28] = (r25 * r24)
			K[29] = sin(r1)
			r1 = (r29 * r33)
			r24 = (r18 * r29)
			K[9] = (r25 * r29)
			r29 = fma(r3, r10, r20)
			r20 = A.EmtMat0Attr[4]
			r10 = fma(r3, r7, r9)
			r7 = fma(r3, r2, r6)
			r6 = A.EmtMat1Attr[4]
			K[22] = (r25 * r33)
			K[33] = (r25 * r18)
			r18 = (0.0 - r14)
			K[32] = fma(K[29], r24, r18)
			r18 = (0.0 - r24)
			K[31] = fma(K[29], r14, r18)
			r14 = A.EmtMat2Attr[4]
			K[30] = fma(K[29], r1, r4)
			K[13] = fma(K[29], r4, r1)
			r1 = fma(r13, r11, r29)
			r29 = fma(r13, r5, r7)
			r7 = fma(r13, r8, r10)
			K[26] = (r21 * D[3][3])
			K[24] = (r29 + r20)
			K[21] = (r7 + r6)
			r7 = (0.0 - W[17][1])
			r6 = (K[24] + r7)
			r7 = (0.0 - W[17][2])
			r20 = (K[21] + r7)
			r7 = (r6 * r6)
			K[15] = (r1 + r14)
			r14 = fma(r20, r20, r7)
			r20 = (0.0 - W[17][3])
			r7 = (K[15] + r20)
			r20 = fma(r7, r7, r14)
			r14 = sqrt(r20)
			r20 = mn(r14, 2)
			K[8] = (r20 * 0.5)
			K[25] = (0.0 - K[24])
			K[23] = (0.0 - K[21])
			K[18] = (0.0 - K[15])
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
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[16] * r6)
			r6 = (K[17] * r7)
			r7 = (K[28] * r6)
			r9 = (K[31] * r6)
			r10 = (K[26] * r8)
			r8 = fma(K[30], r5, r9)
			r9 = (K[13] * r6)
			r11 = (0.0 * r6)
			r6 = fma(K[9], r5, r7)
			r7 = (0.0 - r10)
			r12 = fma(K[22], r7, r8)
			r7 = fma(0.0, r5, r11)
			r11 = fma(K[32], r5, r9)
			r5 = fma(K[29], r10, r6)
			r6 = (0.0 + r12)
			r12 = (0.0 - r10)
			r9 = fma(K[33], r12, r11)
			r11 = (0.0 + r5)
			r5 = (r6 * K[34])
			r12 = (r6 * K[27])
			r8 = (0.0 - r10)
			r10 = fma(0.0, r8, r7)
			r7 = (0.0 + r9)
			r9 = fma(r11, K[19], r5)
			r5 = (r6 * K[10])
			r6 = fma(r11, K[14], r12)
			r12 = (r10 + 1.0)
			r10 = fma(r7, K[12], r9)
			r9 = fma(r11, K[20], r5)
			r5 = fma(r7, K[7], r6)
			r6 = fma(K[24], r12, r10)
			r10 = fma(r7, K[11], r9)
			r9 = fma(K[21], r12, r5)
			r5 = (K[25] + r6)
			r6 = fma(K[15], r12, r10)
			r10 = (K[23] + r9)
			r9 = fma(K[8], r5, K[24])
			r5 = (K[18] + r6)
			r6 = fma(K[8], r10, K[21])
			r10 = fma(K[8], r5, K[15])
			r5 = (r9 * W[10][1])
			r12 = (r9 * W[8][1])
			r7 = fma(r6, W[8][2], r12)
			r12 = fma(r6, W[10][2], r5)
			r5 = (r9 * W[11][1])
			r11 = (r9 * W[9][1])
			r9 = fma(r10, W[8][3], r7)
			r7 = fma(r10, W[10][3], r12)
			r12 = fma(r6, W[11][2], r5)
			r5 = fma(r6, W[9][2], r11)
			r11 = (r7 + W[10][4])
			r7 = (r9 + W[8][4])
			r1 = r11
			r11 = fma(r10, W[11][3], r12)
			r2 = r7
			r7 = fma(r10, W[9][3], r5)
			r10 = (r11 + W[11][4])
			r11 = (r7 + W[9][4])
			r3 = r10
			r4 = r11
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

