-- oink.industries
-- lua source: lua/zarev/vp/za0414/ew0414_bullet__rock01_m.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33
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
			r24 = r14
			r14 = r19
			r19 = r13
			if r20 then
				r25 = rsq(r15)
				r23 = r25
			end
			if (not r20) then
				r24 = 0
			end
			K[13] = r24
			if r21 then
				r24 = rsq(r16)
				r16 = r24
			else
				r16 = 0
			end
			r24 = r16
			if r22 then
				r16 = rsq(r17)
				r17 = r16
			else
				r17 = 0
			end
			r16 = r17
			if (not r20) then
				r14 = 0
			end
			K[10] = r14
			if (not r21) then
				r24 = 0
			end
			K[14] = r24
			if (not r22) then
				r16 = 0
			end
			K[9] = r16
			r14 = (r18 + r13)
			if (not r21) then
				r19 = 0
			end
			K[31] = r19
			if r20 then
				r19 = (r23 * r4)
				K[10] = r19
			end
			if r20 then
				r19 = (r23 * r6)
				K[26] = r19
			else
				K[26] = 0
			end
			if r21 then
				r19 = (r24 * r2)
				K[31] = r19
			end
			if r21 then
				r19 = (r24 * r7)
				K[21] = r19
			else
				K[21] = 0
			end
			if r22 then
				r19 = (r16 * r5)
				K[28] = r19
			else
				K[28] = 0
			end
			if r22 then
				r19 = (r16 * r8)
				K[30] = r19
			else
				K[30] = 0
			end
			if r20 then
				r20 = (r23 * r9)
				K[13] = r20
			end
			if r21 then
				r21 = (r24 * r10)
				K[14] = r21
			end
			if r22 then
				r22 = (r16 * r11)
				K[9] = r22
			end
			r22 = (1.0 / r3)
			r3 = (r1 * r22)
			r22 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r21 = A.LocalPosAttr[3]
			r24 = A.RandomAttr[2]
			r20 = A.RandomAttr[3]
			r23 = A.EmtMat2Attr[4]
			r19 = (r6 * r22)
			r6 = (r9 * r22)
			r9 = (r4 * r22)
			r22 = fma(r7, r16, r19)
			r19 = fma(r10, r16, r6)
			r6 = fma(r8, r21, r22)
			r22 = fma(r2, r16, r9)
			r16 = (r12 + r24)
			r9 = (r24 + r20)
			r2 = (r12 + r20)
			r8 = fma(r11, r21, r19)
			r19 = fma(r16, 0.5, (-0.5))
			r16 = fma(r9, 0.5, (-0.5))
			r9 = fma(r2, 0.5, (-0.5))
			r2 = fma(r5, r21, r22)
			r21 = (r12 * 2.0)
			r22 = (r9 * 0.01745329238474369)
			r9 = floor(r21)
			r21 = (r16 * 0.01745329238474369)
			r16 = (r3 >= 0)
			r5 = (r16 and 1.0 or 0.0)
			r16 = (r20 * 2.0)
			r11 = (r9 < 0.0)
			r10 = (r11 and 1.0 or 0.0)
			r11 = floor(r16)
			r16 = (r9 > 0.0)
			r9 = (r16 and 1.0 or 0.0)
			r16 = (r24 * 2.0)
			r7 = A.EmtMat1Attr[4]
			r4 = (r3 + 0)
			r13 = floor(r16)
			r16 = fma(r5, (-1), 1)
			r18 = fma(r5, (-1), 1)
			r17 = (0.0 - r10)
			r10 = (r17 + r9)
			r9 = (r3 + (-0.50999999046325684))
			r17 = (r3 + (-0.64999997615814209))
			r25 = fma(0, r4, 1)
			r15 = fma(0, r4, 1)
			r26 = (r11 < 0.0)
			r27 = (r26 and 1.0 or 0.0)
			r26 = fma(0, r9, 1)
			r28 = (r11 > 0.0)
			r11 = (r28 and 1.0 or 0.0)
			r28 = (r19 * 0.01745329238474369)
			r19 = A.EmtMat0Attr[4]
			r29 = fma(0, r9, 1)
			r30 = fma(0, r9, 1)
			r9 = (r13 < 0.0)
			r31 = (r9 and 1.0 or 0.0)
			r9 = fma((-2.857142662515459), r17, 1)
			r32 = (r13 > 0.0)
			r13 = (r32 and 1.0 or 0.0)
			r32 = fma((-2.857142662515459), r17, 1)
			r33 = fma((-2.857142662515459), r17, 1)
			K[32] = (r8 + r23)
			r23 = fma(r28, 2.0, 0.087266460061073303)
			K[34] = (r6 + r7)
			r7 = (0.0 - r31)
			r31 = (r7 + r13)
			r13 = (0.0 - r27)
			r27 = (r13 + r11)
			r13 = fma(r22, 2.0, 0.087266460061073303)
			r22 = (r3 >= 0.50999999046325684)
			r11 = (r22 and 1.0 or 0.0)
			r22 = fma(r21, 2.0, 0.087266460061073303)
			r21 = fma(r5, (-1), 1)
			K[27] = (r2 + r19)
			r19 = (0.0 - r11)
			r2 = fma(r5, r19, r5)
			r5 = fma(0, r4, 1)
			r4 = (r31 * 1)
			r31 = (r10 * 1)
			r10 = fma(r25, r2, r21)
			r25 = (r1 * (-0.014499555797527194))
			r1 = fma(r15, r2, r16)
			r15 = (r3 >= 0.64999997615814209)
			r16 = (r15 and 1.0 or 0.0)
			r15 = fma(r5, r2, r18)
			r5 = (0.0 - r16)
			r18 = fma(r11, r5, r11)
			r11 = exp2(r25)
			r25 = (r3 >= 1)
			r3 = (r25 and 1.0 or 0.0)
			r25 = A.InitRotateAttr[1]
			r5 = A.InitRotateAttr[2]
			r2 = A.InitRotateAttr[3]
			r21 = (r27 * 1)
			r27 = (r23 * r4)
			r19 = fma(r26, r18, r10)
			r26 = fma(r29, r18, r1)
			r29 = (0.0 - r3)
			r1 = fma(r16, r29, r16)
			r29 = fma(r30, r18, r15)
			r30 = fma(r27, (-2.0), r23)
			r23 = (0.0 - W[17][1])
			r27 = (K[27] + r23)
			r23 = (r24 + (-0.5))
			r24 = fma(r9, r1, r19)
			r19 = (r22 * r21)
			r9 = fma(r33, r1, r29)
			r33 = fma(r32, r1, r26)
			r1 = (r12 + (-0.5))
			r12 = fma(r19, (-2.0), r22)
			r19 = (r27 * r27)
			r27 = (0.0 - W[17][2])
			r22 = (K[34] + r27)
			r27 = (r31 * r2)
			r32 = (r21 * r5)
			r21 = (r4 * r25)
			r4 = (r20 + (-0.5))
			r20 = fma(r27, (-2.0), r2)
			r2 = A.ScaleAttr[3]
			r27 = fma(r32, (-2.0), r5)
			r32 = A.ScaleAttr[2]
			r5 = fma(r21, (-2.0), r25)
			r25 = fma(r22, r22, r19)
			r22 = fma(r4, 6.2831854820251465, r20)
			r20 = (0.0 - W[17][3])
			r4 = (K[32] + r20)
			r20 = fma(r23, 6.2831854820251465, r27)
			r23 = (r13 * r31)
			r31 = fma(r4, r4, r25)
			r4 = fma(r3, 0, r9)
			r9 = sqrt(r31)
			r31 = fma(r11, (-100.00009536752259), 100.00009536752259)
			r11 = fma(r23, (-2.0), r13)
			r23 = fma(r1, 6.2831854820251465, r5)
			r5 = fma(r3, 0, r33)
			r33 = fma(r3, 0, r24)
			r3 = (r4 * r2)
			r2 = fma(r12, r31, r20)
			r20 = fma(r30, r31, r23)
			r23 = fma(r11, r31, r22)
			r22 = (r5 * r32)
			r32 = (r14 * r33)
			K[24] = (r3 * D[3][4])
			r3 = cos(r2)
			K[7] = (r22 * D[3][3])
			r22 = cos(r23)
			K[33] = (r32 * D[3][2])
			r32 = sin(r2)
			r2 = cos(r20)
			r14 = sin(r20)
			r20 = mn(r9, 3)
			r9 = sin(r23)
			K[25] = (r20 * 0.33333333333333331)
			K[29] = (r22 * r32)
			r20 = (r32 * r2)
			r23 = (r32 * r14)
			r32 = (r2 * r3)
			r33 = (r14 * r3)
			K[11] = (r22 * r14)
			K[23] = (r22 * r2)
			K[8] = (r22 * r3)
			K[15] = fma(r9, r32, r23)
			K[12] = fma(r9, r23, r32)
			r32 = (0.0 - r20)
			K[18] = fma(r9, r33, r32)
			r32 = (0.0 - r33)
			K[16] = fma(r9, r20, r32)
			K[17] = (0.0 - r9)
			K[22] = (0.0 - K[27])
			K[19] = (0.0 - K[34])
			K[20] = (0.0 - K[32])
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
			r6 = (K[24] * r7)
			r7 = (K[7] * r5)
			r5 = (K[33] * r8)
			r8 = (r7 * K[17])
			r9 = (r7 * K[23])
			r10 = (r7 * K[11])
			r11 = (0.0 * r7)
			r7 = fma(r5, K[8], r8)
			r8 = fma(0.0, r5, r11)
			r11 = fma(r5, K[15], r9)
			r9 = fma(K[29], r6, r7)
			r7 = fma(r5, K[18], r10)
			r5 = (0.0 + r9)
			r9 = fma(0.0, r6, r8)
			r8 = fma(K[16], r6, r11)
			r11 = fma(K[12], r6, r7)
			r7 = (r5 * K[13])
			r6 = (r5 * K[26])
			r10 = (r5 * K[10])
			r5 = (0.0 + r8)
			r8 = fma(r5, K[14], r7)
			r7 = fma(r5, K[21], r6)
			r6 = (0.0 + r11)
			r11 = fma(r5, K[31], r10)
			r5 = fma(r6, K[28], r11)
			r11 = (r9 + 1.0)
			r9 = fma(r6, K[9], r8)
			r8 = fma(r6, K[30], r7)
			r6 = fma(K[27], r11, r5)
			r5 = fma(K[34], r11, r8)
			r8 = (K[22] + r6)
			r6 = fma(K[32], r11, r9)
			r9 = (K[19] + r5)
			r5 = fma(K[25], r8, K[27])
			r8 = (K[20] + r6)
			r6 = fma(K[25], r9, K[34])
			r9 = (r5 * W[9][1])
			r11 = (r5 * W[11][1])
			r7 = (r5 * W[10][1])
			r10 = (r5 * W[8][1])
			r5 = fma(K[25], r8, K[32])
			r8 = fma(r6, W[9][2], r9)
			r9 = fma(r6, W[11][2], r11)
			r11 = fma(r6, W[10][2], r7)
			r7 = fma(r6, W[8][2], r10)
			r10 = fma(r5, W[9][3], r8)
			r8 = fma(r5, W[11][3], r9)
			r9 = fma(r5, W[10][3], r11)
			r11 = fma(r5, W[8][3], r7)
			r7 = (r10 + W[9][4])
			r10 = (r8 + W[11][4])
			r8 = (r9 + W[10][4])
			r9 = (r11 + W[8][4])
			r2 = r9
			r4 = r7
			r1 = r8
			r3 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

