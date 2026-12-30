-- oink.industries
-- lua source: lua/zarev/vp/za0403/ew0403_bullet__wing_main_yoin1.lua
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
				K[25] = r22
			else
				K[25] = 0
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
			K[22] = r19
			if r17 then
				r19 = (r24 * r8)
				K[21] = r19
			else
				K[21] = 0
			end
			if r17 then
				r19 = (r24 * r11)
				K[18] = r19
			else
				K[18] = 0
			end
			if (not r17) then
				K[22] = 0
			end
			r17 = (1.0 / r3)
			r3 = (r1 * r17)
			r17 = A.RandomAttr[2]
			r19 = A.RandomAttr[3]
			r24 = (r3 + (-0.18999999761581421))
			r21 = (r3 + 0)
			r20 = (r14 + r17)
			r23 = (r17 + r19)
			r22 = (r14 + r19)
			r12 = fma(r20, 0.5, (-0.5))
			r20 = fma(r23, 0.5, (-0.5))
			r23 = fma(r22, 0.5, (-0.5))
			r22 = (r14 * 2.0)
			r16 = floor(r22)
			r22 = (r17 * 2.0)
			r18 = floor(r22)
			r22 = (r19 * 2.0)
			r15 = fma(r24, 0.95238114160203946, 1.6499999761581421)
			r25 = floor(r22)
			r22 = fma(r24, 0.80952414066071177, 1.1599999666213989)
			r26 = fma(r24, 0.95238114160203946, 1.6499999761581421)
			r24 = (r16 < 0.0)
			r27 = (r24 and 1.0 or 0.0)
			r24 = (r16 > 0.0)
			r16 = (r24 and 1.0 or 0.0)
			r24 = (r3 + (-0.40000000596046448))
			r28 = (0.0 - r27)
			r27 = (r28 + r16)
			r16 = (r18 < 0.0)
			r28 = (r16 and 1.0 or 0.0)
			r16 = (r18 > 0.0)
			r18 = (r16 and 1.0 or 0.0)
			r16 = fma(0.24999996274709665, r24, 1.8500000238418579)
			r29 = (r25 < 0.0)
			r30 = (r29 and 1.0 or 0.0)
			r29 = fma(0.31666656649774877, r24, 1.3300000429153442)
			r31 = (r25 > 0.0)
			r25 = (r31 and 1.0 or 0.0)
			r31 = fma(0.24999996274709665, r24, 1.8500000238418579)
			r24 = (0.0 - r28)
			r28 = (r24 + r18)
			r18 = (r1 * (-0.074000599547213899))
			r24 = (r3 >= 0)
			r32 = (r24 and 1.0 or 0.0)
			r24 = (r3 >= 0.18999999761581421)
			r33 = (r24 and 1.0 or 0.0)
			r24 = (0.0 - r30)
			r30 = (r24 + r25)
			r24 = fma(r32, (-1.3300000429153442), 1.3300000429153442)
			r25 = exp2(r18)
			r18 = fma(r32, (-0.86000001430511475), 0.86000001430511475)
			r34 = fma(r32, (-1.3300000429153442), 1.3300000429153442)
			r35 = (r12 * 0)
			r12 = (r20 * 0.13962633907794952)
			r20 = fma(r21, 1.6842101960961469, 1.3300000429153442)
			r36 = (0.0 - r33)
			r37 = fma(r32, r36, r32)
			r36 = (r23 * 0)
			r23 = fma(r21, 1.5789471372673027, 0.86000001430511475)
			r32 = fma(r21, 1.6842101960961469, 1.3300000429153442)
			r21 = fma(r35, 2.0, 0)
			r35 = fma(r12, 2.0, 0)
			r12 = fma(r20, r37, r24)
			r20 = fma(r36, 2.0, 0)
			r36 = (r3 >= 0.40000000596046448)
			r24 = (r36 and 1.0 or 0.0)
			r36 = fma(r23, r37, r18)
			r23 = fma(r32, r37, r34)
			r32 = A.InitRotateAttr[1]
			r37 = A.InitRotateAttr[2]
			r34 = A.InitRotateAttr[3]
			r18 = fma(r25, (-19.999995231629555), 19.999995231629555)
			r25 = (r3 >= 1)
			r3 = (r25 and 1.0 or 0.0)
			r25 = (0.0 - r24)
			r38 = fma(r33, r25, r33)
			r25 = (r28 * 1)
			r28 = (r30 * 0)
			r30 = (0.0 - r3)
			r33 = fma(r24, r30, r24)
			r24 = (r27 * 1)
			r27 = fma(r15, r38, r12)
			r15 = fma(r22, r38, r36)
			r36 = fma(r26, r38, r23)
			r26 = A.ScaleAttr[2]
			r23 = (r21 * r25)
			r38 = (r35 * r28)
			r22 = fma(r16, r33, r27)
			r16 = fma(r29, r33, r15)
			r29 = A.ScaleAttr[3]
			r15 = (r20 * r24)
			r27 = fma(r31, r33, r36)
			r33 = fma(r23, (-2.0), r21)
			r23 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r36 = A.LocalVecAttr[3]
			r31 = (r1 + D[2][4])
			r1 = fma(r38, (-2.0), r35)
			r35 = (r25 * r32)
			r25 = (r28 * r37)
			r28 = (r24 * r34)
			r24 = fma(r15, (-2.0), r20)
			r20 = (r14 + (-0.5))
			r14 = fma(r35, (-2.0), r32)
			r35 = fma(r25, (-2.0), r37)
			r25 = fma(r28, (-2.0), r34)
			r28 = (r19 + (-0.5))
			r19 = (r17 + (-0.5))
			r17 = (r31 * (-0.51457319739870866))
			r34 = exp2(r17)
			r17 = fma((-2.8036730775974545), r34, 2.8036730775974545)
			r34 = (0.0 - r17)
			r17 = (r31 + r34)
			r34 = (r17 * 3.3333332008785725)
			r17 = (r34 * 0)
			r34 = (r17 * 0)
			r37 = (r17 * (-1))
			r32 = (r17 * 0)
			r17 = (r31 * (-0.51457319739870866))
			r31 = exp2(r17)
			r17 = fma(r31, (-3.3333332008785725), 3.3333332008785725)
			r31 = fma(r3, 1.5199999809265137, r16)
			r16 = A.ScaleAttr[4]
			r15 = fma(r28, 6.2831854820251465, r25)
			r28 = fma(r19, 0, r35)
			r35 = fma(r20, 0.52359879016876221, r14)
			r14 = A.LocalPosAttr[1]
			r20 = A.LocalPosAttr[2]
			r19 = A.LocalPosAttr[3]
			r25 = fma(r3, 2, r22)
			r22 = (r31 * r26)
			r31 = fma(r24, r18, r15)
			r15 = fma(r1, r18, r28)
			r1 = fma(r3, 2, r27)
			r27 = fma(r33, r18, r35)
			r18 = (r13 * r25)
			r25 = fma(r17, r23, r34)
			K[29] = (r22 * D[3][3])
			r22 = (r1 * r29)
			r1 = sin(r31)
			r29 = cos(r31)
			K[8] = (r18 * D[3][2])
			r18 = cos(r15)
			r31 = sin(r15)
			r15 = cos(r27)
			r23 = fma(r17, r21, r37)
			r21 = sin(r27)
			K[16] = (r22 * D[3][4])
			r22 = fma(r17, r36, r32)
			r17 = fma(r25, r16, r14)
			K[14] = (0.0 - r1)
			r25 = fma(r23, r16, r20)
			K[24] = (r29 * r18)
			r20 = fma(r22, r16, r19)
			r22 = (r17 * r6)
			K[19] = (r29 * r15)
			r6 = (r15 * r18)
			r16 = (r21 * r31)
			r19 = (r15 * r31)
			K[7] = (r29 * r31)
			r31 = (r21 * r18)
			K[27] = fma(r1, r6, r16)
			K[28] = (r29 * r21)
			r21 = A.EmtMat0Attr[4]
			r29 = (r17 * r4)
			r4 = (0.0 - r31)
			K[11] = fma(r1, r19, r4)
			r4 = (0.0 - r19)
			K[10] = fma(r1, r31, r4)
			r31 = (r17 * r9)
			r17 = A.EmtMat1Attr[4]
			K[12] = fma(r1, r16, r6)
			r16 = A.EmtMat2Attr[4]
			r6 = fma(r25, r2, r29)
			r29 = fma(r25, r7, r22)
			r22 = fma(r20, r5, r6)
			r6 = fma(r25, r10, r31)
			r25 = fma(r20, r8, r29)
			K[20] = (r22 + r21)
			r22 = fma(r20, r11, r6)
			K[17] = (r25 + r17)
			K[13] = (r22 + r16)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[29] * r5)
			r5 = (K[8] * r8)
			r8 = (r6 * K[14])
			r9 = (K[16] * r7)
			r7 = fma(r5, K[24], r8)
			r8 = (r6 * K[19])
			r10 = fma(K[7], r9, r7)
			r7 = fma(r5, K[27], r8)
			r8 = (r6 * K[28])
			r11 = (0.0 + r10)
			r10 = (0.0 * r6)
			r6 = fma(K[11], r9, r7)
			r7 = fma(r5, K[10], r8)
			r8 = (r11 * K[23])
			r12 = fma(0.0, r5, r10)
			r5 = (0.0 + r6)
			r6 = fma(K[12], r9, r7)
			r7 = (r11 * K[15])
			r10 = fma(0.0, r9, r12)
			r12 = fma(r5, K[26], r8)
			r8 = (0.0 + r6)
			r6 = (r11 * K[30])
			r11 = fma(r5, K[25], r7)
			r7 = (r10 + 1.0)
			r10 = fma(r8, K[22], r12)
			r12 = fma(r5, K[9], r6)
			r6 = fma(r8, K[21], r11)
			r11 = fma(K[20], r7, r10)
			r10 = fma(r8, K[18], r12)
			r12 = fma(K[17], r7, r6)
			r6 = (r11 * W[0][1])
			r8 = (r11 * W[1][1])
			r5 = (r11 * W[2][1])
			r9 = fma(K[13], r7, r10)
			r10 = (r11 * W[9][1])
			r7 = fma(r12, W[0][2], r6)
			r6 = fma(r12, W[1][2], r8)
			r8 = fma(r12, W[2][2], r5)
			r5 = (r11 * W[3][1])
			r13 = fma(r12, W[9][2], r10)
			r10 = fma(r9, W[0][3], r7)
			r7 = fma(r9, W[1][3], r6)
			r6 = fma(r9, W[2][3], r8)
			r8 = fma(r12, W[3][2], r5)
			r5 = fma(r9, W[9][3], r13)
			r13 = (r10 + W[0][4])
			r10 = (r7 + W[1][4])
			r7 = (r6 + W[2][4])
			r6 = fma(r9, W[3][3], r8)
			r8 = (r5 + W[9][4])
			r5 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r7 + 0)
			r7 = (r6 + W[3][4])
			r6 = fma(r10, W[7][2], r5)
			r5 = fma(r10, W[6][2], r14)
			r10 = (r11 * W[11][1])
			r14 = (r11 * W[8][1])
			r11 = fma(r13, W[7][3], r6)
			r6 = fma(r13, W[6][3], r5)
			r13 = fma(r12, W[11][2], r10)
			r10 = fma(r12, W[8][2], r14)
			r12 = fma(r7, W[7][4], r11)
			r11 = fma(r7, W[6][4], r6)
			r6 = (1.0 / r12)
			r12 = fma(r9, W[11][3], r13)
			r13 = fma(r9, W[8][3], r10)
			r9 = (r12 + W[11][4])
			r12 = (r13 + W[8][4])
			r13 = (r11 * r6)
			r11 = (r13 * r9)
			r3 = r12
			r4 = r8
			r1 = r11
			r2 = r9
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

