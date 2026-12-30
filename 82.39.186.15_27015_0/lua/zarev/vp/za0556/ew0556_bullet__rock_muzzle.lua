-- oink.industries
-- lua source: lua/zarev/vp/za0556/ew0556_bullet__rock_muzzle.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35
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
			K[25] = r15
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
			K[11] = r22
			if r20 then
				r16 = (r15 * r2)
				K[7] = r16
			else
				K[7] = 0
			end
			if r20 then
				r16 = (r15 * r7)
				K[29] = r16
			else
				K[29] = 0
			end
			if r13 then
				r16 = (r22 * r5)
				K[19] = r16
			else
				K[19] = 0
			end
			if r13 then
				r16 = (r22 * r8)
				K[14] = r16
			else
				K[14] = 0
			end
			r16 = (r18 + r19)
			if r14 then
				r19 = (r21 * r4)
				K[26] = r19
			else
				K[26] = 0
			end
			if r14 then
				r19 = (r21 * r6)
				K[21] = r19
			else
				K[21] = 0
			end
			if r14 then
				r14 = (r21 * r9)
				K[30] = r14
			else
				K[30] = 0
			end
			if r20 then
				r20 = (r15 * r10)
				K[25] = r20
			end
			if r13 then
				r13 = (r22 * r11)
				K[11] = r13
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[2]
			r22 = A.RandomAttr[3]
			r20 = (r12 + r13)
			r15 = (r13 + r22)
			r14 = (r12 + r22)
			r21 = (r12 * 2.0)
			r19 = fma(r20, 0.5, (-0.5))
			r20 = fma(r15, 0.5, (-0.5))
			r15 = fma(r14, 0.5, (-0.5))
			r14 = floor(r21)
			r21 = (r13 * 2.0)
			r18 = floor(r21)
			r21 = (r22 * 2.0)
			r17 = floor(r21)
			r21 = (r14 < 0.0)
			r23 = (r21 and 1.0 or 0.0)
			r21 = (r14 > 0.0)
			r14 = (r21 and 1.0 or 0.0)
			r21 = (r3 + 0)
			r24 = fma(r21, 0, 1)
			r25 = fma(r21, 0, 1)
			r26 = (r18 < 0.0)
			r27 = (r26 and 1.0 or 0.0)
			r26 = (r3 + (-0.5))
			r28 = (r18 > 0.0)
			r18 = (r28 and 1.0 or 0.0)
			r28 = fma(r21, 0, 1)
			r21 = (r17 < 0.0)
			r29 = (r21 and 1.0 or 0.0)
			r21 = (0.0 - r23)
			r23 = (r21 + r14)
			r14 = (r17 > 0.0)
			r17 = (r14 and 1.0 or 0.0)
			r14 = fma((-2), r26, 1)
			r21 = (0.0 - r27)
			r27 = (r21 + r18)
			r18 = fma((-2), r26, 1)
			r21 = (0.0 - r29)
			r29 = (r21 + r17)
			r21 = fma((-2), r26, 1)
			r26 = (r19 * 0.01745329238474369)
			r19 = (r20 * 0.034906584769487381)
			r20 = (r15 * 0.052359879016876221)
			r15 = (r3 >= 0)
			r17 = (r15 and 1.0 or 0.0)
			r15 = (r3 >= 0.5)
			r30 = (r15 and 1.0 or 0.0)
			r15 = (r1 * (-0.014499555797527194))
			r31 = fma(r26, 2.0, 0.052359879016876221)
			r26 = fma(r19, 2.0, 0.069813169538974762)
			r19 = fma(r20, 2.0, 0.069813169538974762)
			r20 = fma(r17, (-1), 1)
			r32 = fma(r17, (-1), 1)
			r33 = fma(r17, (-1), 1)
			r34 = (0.0 - r30)
			r35 = fma(r17, r34, r17)
			r34 = (r3 >= 1)
			r3 = (r34 and 1.0 or 0.0)
			r34 = fma(r24, r35, r20)
			r24 = exp2(r15)
			r15 = fma(r25, r35, r32)
			r25 = fma(r28, r35, r33)
			r28 = (r27 * 1)
			r27 = A.InitRotateAttr[1]
			r35 = A.InitRotateAttr[2]
			r33 = A.InitRotateAttr[3]
			r32 = (0.0 - r3)
			r20 = fma(r30, r32, r30)
			r30 = (r29 * 1)
			r29 = fma(r24, (-100.00009536752259), 100.00009536752259)
			r24 = (r23 * 1)
			r23 = A.ScaleAttr[2]
			r32 = fma(r14, r20, r34)
			r14 = fma(r21, r20, r15)
			r15 = (r26 * r30)
			r21 = fma(r18, r20, r25)
			r25 = (r1 + D[2][4])
			r1 = fma(r15, (-2.0), r26)
			r26 = A.ScaleAttr[3]
			r15 = (r31 * r28)
			r20 = (r19 * r24)
			r18 = fma(r3, 0, r32)
			r32 = fma(r3, 0, r14)
			r14 = fma(r3, 0, r21)
			r21 = (r24 * r33)
			r24 = fma(r15, (-2.0), r31)
			r31 = fma(r20, (-2.0), r19)
			r19 = (r28 * r27)
			r28 = fma(r21, (-2.0), r33)
			r33 = (r30 * r35)
			r30 = fma(r19, (-2.0), r27)
			r27 = fma(r33, (-2.0), r35)
			r35 = (r25 * (-0.074000599547213899))
			r33 = exp2(r35)
			r35 = fma((-19.495720694526682), r33, 19.495720694526682)
			r33 = (0.0 - r35)
			r35 = (r25 + r33)
			r33 = (r35 * 19.999995231629555)
			r35 = (r33 * 0.012000000104308128)
			r33 = (r35 * 0)
			r19 = (r35 * (-1))
			r21 = (r35 * 0)
			r35 = (r25 * (-0.074000599547213899))
			r25 = exp2(r35)
			r35 = fma(r25, (-19.999995231629555), 19.999995231629555)
			r25 = (r19 * K[29])
			r20 = (r19 * K[14])
			r15 = (r19 * K[21])
			r19 = (r32 * r23)
			r32 = (r14 * r26)
			r14 = (r13 + (-0.5))
			r13 = fma(r33, K[7], r25)
			r25 = (r12 + (-0.5))
			r12 = (r22 + (-0.5))
			r22 = (r16 * r18)
			r16 = fma(r33, K[26], r15)
			r15 = fma(r33, K[19], r20)
			r20 = fma(r14, 6.2831854820251465, r27)
			r14 = fma(r12, 6.2831854820251465, r28)
			r12 = A.ScaleAttr[4]
			r28 = fma(r25, 6.2831854820251465, r30)
			r25 = fma(r1, r29, r20)
			r20 = fma(r31, r29, r14)
			r14 = A.LocalVecAttr[1]
			r31 = A.LocalVecAttr[2]
			r1 = A.LocalVecAttr[3]
			r30 = fma(r24, r29, r28)
			r29 = A.LocalPosAttr[1]
			r24 = A.LocalPosAttr[2]
			r28 = A.LocalPosAttr[3]
			r27 = fma(r21, K[25], r13)
			r13 = fma(r21, K[30], r16)
			r16 = fma(r21, K[11], r15)
			r21 = fma(r35, r14, r13)
			r13 = fma(r35, r31, r27)
			K[22] = (r32 * D[3][4])
			r32 = fma(r13, r12, r24)
			r24 = fma(r35, r1, r16)
			r16 = cos(r20)
			r35 = sin(r20)
			r20 = fma(r21, r12, r29)
			r29 = cos(r25)
			r21 = fma(r24, r12, r28)
			r28 = sin(r25)
			K[8] = (r22 * D[3][2])
			r22 = cos(r30)
			r25 = (r20 * r9)
			K[9] = sin(r30)
			r30 = (r20 * r4)
			r4 = (r20 * r6)
			K[12] = (r19 * D[3][3])
			r19 = fma(r32, r10, r25)
			r25 = (r29 * r35)
			r10 = (r16 * r28)
			r6 = (r16 * r29)
			r20 = (r28 * r35)
			r9 = fma(r32, r7, r4)
			K[16] = (r22 * r16)
			r16 = fma(r32, r2, r30)
			K[17] = (r22 * r35)
			r35 = (r22 * r28)
			r28 = (0.0 - r25)
			K[18] = fma(K[9], r10, r28)
			r28 = (r22 * r29)
			r29 = fma(r21, r11, r19)
			K[20] = fma(K[9], r6, r20)
			r11 = fma(r21, r8, r9)
			r9 = fma(r21, r5, r16)
			K[23] = fma(K[9], r20, r6)
			r6 = (0.0 - r10)
			K[28] = fma(K[9], r25, r6)
			r6 = A.EmtMat0Attr[4]
			r25 = A.EmtMat2Attr[4]
			K[27] = (0.0 - r35)
			r35 = A.EmtMat1Attr[4]
			K[24] = (0.0 - r28)
			K[15] = (r9 + r6)
			K[13] = (r11 + r35)
			K[10] = (r29 + r25)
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
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[22] * r7)
			r7 = (K[8] * r8)
			r8 = (K[16] * r6)
			r9 = (K[18] * r6)
			r10 = fma(r7, K[17], r8)
			r8 = (K[12] * r5)
			r5 = fma(K[23], r7, r9)
			r9 = (K[20] * r6)
			r11 = (0.0 * r6)
			r6 = fma(K[9], r8, r10)
			r10 = fma(r8, K[27], r5)
			r5 = fma(0.0, r7, r11)
			r11 = fma(K[28], r7, r9)
			r7 = (0.0 + r10)
			r10 = (0.0 - r8)
			r9 = fma(0.0, r10, r5)
			r5 = (0.0 + r6)
			r6 = fma(r8, K[24], r11)
			r11 = (r7 * K[26])
			r8 = (r7 * K[21])
			r10 = (r7 * K[30])
			r7 = fma(r5, K[7], r11)
			r11 = (0.0 + r6)
			r6 = fma(r5, K[25], r10)
			r10 = fma(r5, K[29], r8)
			r5 = fma(r11, K[19], r7)
			r7 = (r9 + 1.0)
			r9 = fma(r11, K[14], r10)
			r10 = fma(K[15], r7, r5)
			r5 = fma(r11, K[11], r6)
			r11 = fma(K[13], r7, r9)
			r9 = fma(K[10], r7, r5)
			r7 = (r10 * W[10][1])
			r5 = (r10 * W[11][1])
			r6 = (r10 * W[8][1])
			r8 = (r10 * W[9][1])
			r10 = fma(r11, W[10][2], r7)
			r7 = fma(r11, W[11][2], r5)
			r5 = fma(r11, W[8][2], r6)
			r6 = fma(r11, W[9][2], r8)
			r8 = fma(r9, W[10][3], r10)
			r10 = fma(r9, W[11][3], r7)
			r7 = fma(r9, W[8][3], r5)
			r5 = fma(r9, W[9][3], r6)
			r9 = (r8 + W[10][4])
			r8 = (r10 + W[11][4])
			r10 = (r7 + W[8][4])
			r7 = (r5 + W[9][4])
			r2 = r10
			r4 = r7
			r1 = r9
			r3 = r8
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

