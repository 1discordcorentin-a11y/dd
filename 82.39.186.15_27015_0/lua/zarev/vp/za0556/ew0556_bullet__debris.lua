-- oink.industries
-- lua source: lua/zarev/vp/za0556/ew0556_bullet__debris.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32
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
			r13 = sqrt(r15)
			r17 = fma(r9, r9, r14)
			r14 = sqrt(r16)
			r18 = mn(0.0, r12)
			r19 = sqrt(r17)
			r20 = (r18 + (-0.0))
			r18 = clamp(r20, 0.0, 1.0)
			r20 = (r13 > 0.0)
			r13 = (r14 > 0.0)
			r14 = (r19 > 0.0)
			r19 = A.ScaleAttr[1]
			r21 = r17
			if r20 then
				r22 = rsq(r15)
				r15 = r22
			else
				r15 = 0
			end
			K[26] = r15
			if r13 then
				r22 = rsq(r16)
				r16 = r22
			else
				r16 = 0
			end
			r22 = r16
			if r14 then
				r16 = rsq(r17)
				r21 = r16
			end
			if (not r13) then
				r22 = 0
			end
			K[32] = r22
			if r20 then
				r16 = (r15 * r2)
				K[7] = r16
			else
				K[7] = 0
			end
			if r20 then
				r16 = (r15 * r7)
				K[33] = r16
			else
				K[33] = 0
			end
			if r13 then
				r16 = (r22 * r5)
				K[28] = r16
			else
				K[28] = 0
			end
			if r13 then
				r16 = (r22 * r8)
				K[19] = r16
			else
				K[19] = 0
			end
			r16 = (r18 + r19)
			if r14 then
				r19 = (r21 * r4)
				K[30] = r19
			else
				K[30] = 0
			end
			if r14 then
				r19 = (r21 * r6)
				K[27] = r19
			else
				K[27] = 0
			end
			if r14 then
				r14 = (r21 * r9)
				K[34] = r14
			else
				K[34] = 0
			end
			if r20 then
				r20 = (r15 * r10)
				K[26] = r20
			end
			if r13 then
				r13 = (r22 * r11)
				K[32] = r13
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[2]
			r22 = A.RandomAttr[3]
			r20 = A.ScaleAttr[3]
			r15 = (r13 + r22)
			r14 = (r12 + r22)
			r21 = (r12 * 2.0)
			r19 = floor(r21)
			r21 = (r12 + r13)
			r18 = (r13 * 2.0)
			r17 = floor(r18)
			r18 = fma(r21, 0.5, (-0.5))
			r21 = fma(r15, 0.5, (-0.5))
			r15 = fma(r14, 0.5, (-0.5))
			r14 = (r19 < 0.0)
			r23 = (r14 and 1.0 or 0.0)
			r14 = (r19 > 0.0)
			r19 = (r14 and 1.0 or 0.0)
			r14 = (r22 * 2.0)
			r24 = floor(r14)
			r14 = (r3 + (-0.60000002384185791))
			r25 = (r17 < 0.0)
			r26 = (r25 and 1.0 or 0.0)
			r25 = (r17 > 0.0)
			r17 = (r25 and 1.0 or 0.0)
			r25 = (0.0 - r23)
			r23 = (r25 + r19)
			r19 = (r18 * 0.01745329238474369)
			r18 = (r21 * 0.01745329238474369)
			r21 = fma(r14, (-2.5000001490116208), 1)
			r25 = (r24 < 0.0)
			r27 = (r25 and 1.0 or 0.0)
			r25 = (0.0 - r26)
			r26 = (r25 + r17)
			r25 = (r24 > 0.0)
			r24 = (r25 and 1.0 or 0.0)
			r25 = fma(r14, (-2.5000001490116208), 1)
			r17 = fma(r14, (-2.5000001490116208), 1)
			r14 = fma(r19, 2.0, 0.087266460061073303)
			r19 = (r3 >= 0.60000002384185791)
			r28 = (r19 and 1.0 or 0.0)
			r19 = fma(r18, 2.0, 0.087266460061073303)
			r18 = (r3 >= 1)
			r3 = (r18 and 1.0 or 0.0)
			r18 = (r15 * 0.01745329238474369)
			r15 = (0.0 - r27)
			r27 = (r15 + r24)
			r24 = (r1 * (-0.014499555797527194))
			r15 = fma(r28, (-1), 1)
			r29 = fma(r28, (-1), 1)
			r30 = (0.0 - r3)
			r31 = fma(r28, r30, r28)
			r30 = fma(r18, 2.0, 0.087266460061073303)
			r18 = A.ScaleAttr[2]
			r32 = exp2(r24)
			r24 = fma(r21, r31, r15)
			r21 = fma(r28, (-1), 1)
			r28 = (r26 * 1)
			r26 = (r27 * 1)
			r27 = fma(r25, r31, r29)
			r25 = fma(r17, r31, r21)
			r21 = A.InitRotateAttr[1]
			r17 = A.InitRotateAttr[2]
			r31 = A.InitRotateAttr[3]
			r29 = fma(r32, (-100.00009536752259), 100.00009536752259)
			r32 = fma(r3, 0, r24)
			r24 = (r23 * 1)
			r23 = fma(r3, 0, r25)
			r25 = (r16 * r32)
			r16 = fma(r3, 0, r27)
			r3 = (r14 * r28)
			r27 = (r23 * r20)
			r23 = (r1 + D[2][4])
			r1 = (r16 * r18)
			r18 = fma(r3, (-2.0), r14)
			r14 = (r19 * r26)
			r3 = (r28 * r21)
			r28 = (r26 * r17)
			r26 = (r30 * r24)
			r16 = (r24 * r31)
			r24 = fma(r14, (-2.0), r19)
			r19 = fma(r3, (-2.0), r21)
			r21 = fma(r28, (-2.0), r17)
			r17 = fma(r26, (-2.0), r30)
			r26 = fma(r16, (-2.0), r31)
			r16 = (r22 + (-0.5))
			r22 = (r13 + (-0.5))
			r13 = (r23 * (-0.089267341756292667))
			r31 = exp2(r13)
			r13 = fma((-16.161509815523335), r31, 16.161509815523335)
			r31 = (0.0 - r13)
			r13 = (r23 + r31)
			r31 = (r13 * 16.666666004392862)
			r13 = (r31 * 0.0019799999427050352)
			r31 = (r13 * 0)
			r30 = (r13 * (-1))
			r28 = (r13 * 0)
			r13 = (r23 * (-0.089267341756292667))
			r23 = exp2(r13)
			r13 = fma(r23, (-16.666666004392862), 16.666666004392862)
			r23 = fma(r22, 6.2831854820251465, r21)
			r22 = fma(r16, 6.2831854820251465, r26)
			r26 = (r30 * K[33])
			r16 = (r30 * K[19])
			r21 = (r12 + (-0.5))
			r12 = (r30 * K[27])
			r30 = fma(r31, K[7], r26)
			r26 = fma(r31, K[28], r16)
			r16 = fma(r31, K[30], r12)
			r12 = fma(r21, 6.2831854820251465, r19)
			r21 = fma(r17, r29, r22)
			r17 = fma(r24, r29, r23)
			r24 = fma(r18, r29, r12)
			r18 = A.ScaleAttr[4]
			r29 = fma(r28, K[26], r30)
			r30 = fma(r28, K[34], r16)
			r16 = fma(r28, K[32], r26)
			r28 = A.LocalVecAttr[1]
			r26 = A.LocalVecAttr[2]
			r12 = A.LocalVecAttr[3]
			K[29] = (r1 * D[3][3])
			K[22] = (r27 * D[3][4])
			r27 = A.LocalPosAttr[1]
			r1 = A.LocalPosAttr[2]
			r23 = A.LocalPosAttr[3]
			K[23] = (r25 * D[3][2])
			r25 = fma(r13, r28, r30)
			r28 = fma(r13, r26, r29)
			r26 = fma(r13, r12, r16)
			r13 = fma(r25, r18, r27)
			r25 = cos(r24)
			r27 = sin(r21)
			r12 = cos(r21)
			r21 = fma(r28, r18, r1)
			r1 = sin(r17)
			r28 = (r13 * r9)
			r9 = cos(r17)
			r17 = (r13 * r6)
			r6 = (r13 * r4)
			r13 = fma(r21, r10, r28)
			r28 = fma(r21, r7, r17)
			K[31] = (r25 * r27)
			r7 = (r27 * r1)
			r17 = (r12 * r1)
			K[8] = (r25 * r1)
			r1 = (r9 * r27)
			r27 = fma(r21, r2, r6)
			r6 = A.EmtMat0Attr[4]
			r21 = (r12 * r9)
			K[9] = (r25 * r9)
			r9 = fma(r26, r18, r23)
			K[10] = sin(r24)
			K[11] = (r25 * r12)
			r25 = A.EmtMat1Attr[4]
			r12 = fma(r9, r5, r27)
			r27 = fma(r9, r11, r13)
			r13 = fma(r9, r8, r28)
			r28 = A.EmtMat2Attr[4]
			K[25] = fma(K[10], r7, r21)
			K[17] = fma(K[10], r21, r7)
			r21 = (0.0 - r1)
			K[18] = fma(K[10], r17, r21)
			r21 = (0.0 - r17)
			K[20] = fma(K[10], r1, r21)
			K[21] = (r12 + r6)
			K[24] = (r13 + r25)
			r13 = (0.0 - W[17][1])
			r25 = (K[21] + r13)
			r13 = (0.0 - W[17][2])
			r12 = (K[24] + r13)
			r13 = (r25 * r25)
			K[14] = (r27 + r28)
			r27 = fma(r12, r12, r13)
			r13 = (0.0 - W[17][3])
			r12 = (K[14] + r13)
			r13 = fma(r12, r12, r27)
			r27 = sqrt(r13)
			r13 = mn(r27, 2)
			K[12] = (r13 * 0.5)
			K[16] = (0.0 - K[21])
			K[15] = (0.0 - K[24])
			K[13] = (0.0 - K[14])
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[29] * r8)
			r8 = (K[22] * r7)
			r7 = (K[23] * r6)
			r6 = (K[11] * r8)
			r9 = (K[17] * r8)
			r10 = fma(K[31], r7, r6)
			r6 = (K[18] * r8)
			r11 = (0.0 * r8)
			r8 = fma(K[25], r7, r6)
			r6 = fma(0.0, r7, r11)
			r11 = fma(K[20], r7, r9)
			r7 = (0.0 - r5)
			r9 = fma(K[8], r7, r8)
			r8 = fma(K[10], r5, r10)
			r10 = (0.0 + r9)
			r9 = (0.0 - r5)
			r7 = fma(K[9], r9, r11)
			r11 = (0.0 + r8)
			r8 = (r10 * K[30])
			r9 = (r10 * K[27])
			r12 = (r10 * K[34])
			r10 = (0.0 - r5)
			r5 = fma(0.0, r10, r6)
			r6 = (0.0 + r7)
			r7 = fma(r11, K[7], r8)
			r8 = fma(r11, K[33], r9)
			r9 = fma(r11, K[26], r12)
			r11 = (r5 + 1.0)
			r5 = fma(r6, K[28], r7)
			r7 = fma(r6, K[19], r8)
			r8 = fma(r6, K[32], r9)
			r6 = fma(K[21], r11, r5)
			r5 = fma(K[24], r11, r7)
			r7 = fma(K[14], r11, r8)
			r11 = (K[16] + r6)
			r6 = (K[15] + r5)
			r5 = (K[13] + r7)
			r7 = fma(K[12], r11, K[21])
			r11 = fma(K[12], r6, K[24])
			r6 = fma(K[12], r5, K[14])
			r5 = (r7 * W[10][1])
			r8 = (r7 * W[8][1])
			r9 = fma(r11, W[10][2], r5)
			r5 = fma(r11, W[8][2], r8)
			r8 = (r7 * W[11][1])
			r12 = (r7 * W[9][1])
			r7 = fma(r6, W[10][3], r9)
			r9 = fma(r6, W[8][3], r5)
			r5 = fma(r11, W[11][2], r8)
			r8 = fma(r11, W[9][2], r12)
			r11 = fma(r6, W[11][3], r5)
			r5 = fma(r6, W[9][3], r8)
			r6 = (r7 + W[10][4])
			r7 = (r9 + W[8][4])
			r1 = r6
			r6 = (r11 + W[11][4])
			r2 = r7
			r7 = (r5 + W[9][4])
			r4 = r6
			r3 = r7
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

