-- oink.industries
-- lua source: lua/zarev/vp/za0403/ew0403_bullet__wing_main_yoin2.lua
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
			r13 = A.ScaleAttr[1]
			r14 = (r4 * r4)
			r15 = (r2 * r2)
			r16 = (r5 * r5)
			r17 = fma(r6, r6, r14)
			r14 = fma(r7, r7, r15)
			r15 = fma(r8, r8, r16)
			r16 = fma(r9, r9, r17)
			r17 = fma(r10, r10, r14)
			r14 = sqrt(r16)
			r18 = fma(r11, r11, r15)
			r15 = sqrt(r17)
			r19 = mn(0.0, r12)
			r20 = sqrt(r18)
			r21 = (r19 + (-0.0))
			r19 = clamp(r21, 0.0, 1.0)
			r21 = (r14 > 0.0)
			r22 = (r15 > 0.0)
			r23 = (r19 + r13)
			r19 = (r20 > 0.0)
			r20 = r14
			r14 = r15
			if r21 then
				r15 = rsq(r16)
				r16 = r15
			else
				r16 = 0
			end
			r15 = r16
			if (not r21) then
				r15 = 0
			end
			K[11] = r15
			if r22 then
				r16 = rsq(r17)
				r17 = r16
			else
				r17 = 0
			end
			r16 = r17
			if (not r21) then
				r20 = 0
			end
			K[27] = r20
			if r19 then
				r20 = rsq(r18)
				r18 = r20
			else
				r18 = 0
			end
			if (not r21) then
				r14 = 0
			end
			K[16] = r14
			if (not r22) then
				r16 = 0
			end
			K[30] = r16
			if r21 then
				r14 = (r15 * r4)
				K[16] = r14
			end
			if r21 then
				r14 = (r15 * r6)
				K[27] = r14
			end
			if r22 then
				r14 = (r16 * r2)
				K[22] = r14
			else
				K[22] = 0
			end
			if r22 then
				r14 = (r16 * r7)
				K[28] = r14
			else
				K[28] = 0
			end
			if r21 then
				r21 = (r15 * r9)
				K[11] = r21
			end
			if r22 then
				r22 = (r16 * r10)
				K[30] = r22
			end
			if r19 then
				r22 = (r18 * r5)
				K[26] = r22
			else
				K[26] = 0
			end
			if r19 then
				r22 = (r18 * r8)
				K[24] = r22
			else
				K[24] = 0
			end
			if r19 then
				r19 = (r18 * r11)
				K[14] = r19
			else
				K[14] = 0
			end
			r19 = (1.0 / r3)
			r3 = (r1 * r19)
			r19 = A.RandomAttr[2]
			r18 = A.RandomAttr[3]
			r22 = (r12 * 2.0)
			r16 = floor(r22)
			r22 = (r12 + r19)
			r21 = (r19 + r18)
			r15 = (r12 + r18)
			r14 = fma(r22, 0.5, (-0.5))
			r22 = fma(r21, 0.5, (-0.5))
			r21 = fma(r15, 0.5, (-0.5))
			r15 = (r16 < 0.0)
			r20 = (r15 and 1.0 or 0.0)
			r15 = (r16 > 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = (r3 + 0)
			r17 = (r19 * 2.0)
			r13 = floor(r17)
			r17 = fma(r15, 1.6842101960961469, 1.3300000429153442)
			r24 = fma(r15, 1.5789471372673027, 0.86000001430511475)
			r25 = fma(r15, 1.6842101960961469, 1.3300000429153442)
			r15 = (r18 * 2.0)
			r26 = floor(r15)
			r15 = (r3 + (-0.18999999761581421))
			r27 = (0.0 - r20)
			r20 = (r27 + r16)
			r27 = (r3 + (-0.40000000596046448))
			r16 = fma(0.95238114160203946, r15, 1.6499999761581421)
			r28 = fma(0.80952414066071177, r15, 1.1599999666213989)
			r29 = fma(0.95238114160203946, r15, 1.6499999761581421)
			r15 = (r1 * (-0.074000599547213899))
			r30 = (r13 < 0.0)
			r31 = (r30 and 1.0 or 0.0)
			r30 = (r13 > 0.0)
			r13 = (r30 and 1.0 or 0.0)
			r30 = (r3 >= 0)
			r32 = (r30 and 1.0 or 0.0)
			r30 = (r3 >= 0.18999999761581421)
			r33 = (r30 and 1.0 or 0.0)
			r30 = fma(r27, 0.24999996274709665, 1.8500000238418579)
			r34 = (r26 < 0.0)
			r35 = (r34 and 1.0 or 0.0)
			r34 = fma(r27, 0.31666656649774877, 1.3300000429153442)
			r36 = (r26 > 0.0)
			r26 = (r36 and 1.0 or 0.0)
			r36 = fma(r27, 0.24999996274709665, 1.8500000238418579)
			r27 = (0.0 - r31)
			r31 = (r27 + r13)
			r27 = fma(r32, (-1.3300000429153442), 1.3300000429153442)
			r13 = exp2(r15)
			r15 = fma(r32, (-0.86000001430511475), 0.86000001430511475)
			r37 = fma(r32, (-1.3300000429153442), 1.3300000429153442)
			r38 = (0.0 - r33)
			r39 = fma(r32, r38, r32)
			r38 = (r14 * 0)
			r14 = (r21 * 0)
			r21 = (r22 * 0.13962633907794952)
			r22 = (0.0 - r35)
			r35 = (r22 + r26)
			r22 = (r31 * 1)
			r31 = A.ScaleAttr[3]
			r26 = (r3 >= 0.40000000596046448)
			r32 = (r26 and 1.0 or 0.0)
			r26 = fma(r38, 2.0, 0)
			r38 = fma(r14, 2.0, 0)
			r14 = fma(r17, r39, r27)
			r17 = fma(r24, r39, r15)
			r24 = fma(r21, 2.0, 0)
			r21 = A.InitRotateAttr[1]
			r15 = A.InitRotateAttr[2]
			r27 = A.InitRotateAttr[3]
			r40 = fma(r25, r39, r37)
			r39 = A.ScaleAttr[2]
			r25 = (r3 >= 1)
			r3 = (r25 and 1.0 or 0.0)
			r25 = (0.0 - r32)
			r37 = fma(r33, r25, r33)
			r33 = fma(r13, (-19.999995231629555), 19.999995231629555)
			r13 = (r35 * 0)
			r35 = A.ScaleAttr[4]
			r25 = (r20 * 1)
			r20 = fma(r16, r37, r14)
			r14 = (0.0 - r3)
			r16 = fma(r32, r14, r32)
			r14 = fma(r28, r37, r17)
			r17 = fma(r29, r37, r40)
			r29 = A.LocalVecAttr[1]
			r37 = A.LocalVecAttr[2]
			r40 = A.LocalVecAttr[3]
			r28 = (r1 + D[2][4])
			r1 = (r26 * r22)
			r32 = fma(r30, r16, r20)
			r20 = A.LocalPosAttr[1]
			r30 = A.LocalPosAttr[2]
			r41 = A.LocalPosAttr[3]
			r42 = fma(r34, r16, r14)
			r34 = fma(r36, r16, r17)
			r36 = (r24 * r13)
			r16 = (r38 * r25)
			r17 = (r28 * r28)
			r14 = (r25 * r27)
			r25 = (r22 * r21)
			r22 = (r13 * r15)
			r13 = fma(r36, (-2.0), r24)
			r36 = fma(r1, (-2.0), r26)
			r1 = (r17 * 0)
			r17 = fma(r16, (-2.0), r38)
			r16 = fma(r25, (-2.0), r21)
			r21 = fma(r22, (-2.0), r15)
			r15 = fma(r14, (-2.0), r27)
			r27 = (r1 * 0.5)
			r14 = (r27 * (-1))
			r27 = (r1 * 0.5)
			r22 = (r27 * 0)
			r27 = (r1 * 0.5)
			r1 = (r27 * 0)
			r27 = (r12 + (-0.5))
			r12 = (r18 + (-0.5))
			r18 = (r19 + (-0.5))
			r19 = fma(r3, 1.5199999809265137, r42)
			r42 = fma(r28, r29, r1)
			r1 = fma(r28, r37, r14)
			r37 = fma(r27, 0.52359879016876221, r16)
			r27 = fma(r12, 6.2831854820251465, r15)
			r12 = fma(r18, 0, r21)
			r18 = fma(r28, r40, r22)
			r28 = (r19 * r39)
			r39 = fma(r3, 2, r32)
			r32 = fma(r36, r33, r37)
			r36 = fma(r17, r33, r27)
			r27 = fma(r13, r33, r12)
			r12 = fma(r3, 2, r34)
			r34 = fma(r1, r35, r30)
			r1 = fma(r42, r35, r20)
			r42 = fma(r18, r35, r41)
			K[29] = (r28 * D[3][3])
			r28 = cos(r36)
			r35 = sin(r36)
			r36 = (r23 * r39)
			r39 = sin(r27)
			r23 = cos(r27)
			r27 = (r12 * r31)
			r12 = cos(r32)
			r31 = sin(r32)
			r32 = (r1 * r6)
			K[25] = (r36 * D[3][2])
			r36 = (r1 * r9)
			r9 = (r1 * r4)
			K[23] = (r27 * D[3][4])
			K[19] = (0.0 - r35)
			K[20] = (r28 * r23)
			r27 = (r39 * r12)
			K[7] = (r28 * r12)
			r1 = (r23 * r12)
			r12 = (r39 * r31)
			r4 = fma(r34, r10, r36)
			r36 = (r23 * r31)
			r23 = A.EmtMat0Attr[4]
			K[10] = (r28 * r39)
			K[9] = (r28 * r31)
			K[8] = fma(r35, r1, r12)
			r28 = (0.0 - r27)
			K[12] = fma(r35, r36, r28)
			r28 = (0.0 - r36)
			K[17] = fma(r35, r27, r28)
			K[15] = fma(r35, r12, r1)
			r12 = A.EmtMat2Attr[4]
			r35 = fma(r34, r7, r32)
			r7 = A.EmtMat1Attr[4]
			r32 = fma(r34, r2, r9)
			r9 = fma(r42, r8, r35)
			r35 = fma(r42, r5, r32)
			r32 = fma(r42, r11, r4)
			K[13] = (r35 + r23)
			K[21] = (r32 + r12)
			K[18] = (r9 + r7)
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[29] * r8)
			r8 = (K[25] * r6)
			r6 = (r5 * K[19])
			r9 = (K[23] * r7)
			r7 = (r5 * K[7])
			r10 = fma(r8, K[20], r6)
			r6 = (r5 * K[9])
			r11 = fma(r8, K[8], r7)
			r7 = fma(K[10], r9, r10)
			r10 = (0.0 * r5)
			r5 = fma(r8, K[12], r6)
			r6 = fma(K[17], r9, r11)
			r11 = (0.0 + r7)
			r7 = fma(0.0, r8, r10)
			r10 = fma(K[15], r9, r5)
			r5 = (0.0 + r6)
			r6 = (r11 * K[16])
			r8 = fma(0.0, r9, r7)
			r9 = (r11 * K[27])
			r7 = (0.0 + r10)
			r10 = fma(r5, K[22], r6)
			r6 = (r11 * K[11])
			r11 = fma(r5, K[28], r9)
			r9 = (r8 + 1.0)
			r8 = fma(r7, K[26], r10)
			r10 = fma(r5, K[30], r6)
			r5 = fma(r7, K[24], r11)
			r11 = fma(K[13], r9, r8)
			r8 = fma(r7, K[14], r10)
			r10 = fma(K[18], r9, r5)
			r5 = (r11 * W[0][1])
			r7 = (r11 * W[1][1])
			r6 = fma(K[21], r9, r8)
			r8 = (r11 * W[2][1])
			r9 = fma(r10, W[0][2], r5)
			r5 = fma(r10, W[1][2], r7)
			r7 = fma(r10, W[2][2], r8)
			r8 = (r11 * W[3][1])
			r12 = fma(r6, W[0][3], r9)
			r9 = fma(r6, W[1][3], r5)
			r5 = fma(r6, W[2][3], r7)
			r7 = (r12 + W[0][4])
			r12 = fma(r10, W[3][2], r8)
			r8 = (r5 + W[2][4])
			r5 = (r9 + W[1][4])
			r9 = (r7 * W[7][1])
			r13 = fma(r6, W[3][3], r12)
			r12 = (r8 + 0)
			r8 = (r7 * W[6][1])
			r7 = fma(r5, W[7][2], r9)
			r9 = (r13 + W[3][4])
			r13 = fma(r5, W[6][2], r8)
			r8 = (r11 * W[11][1])
			r5 = fma(r12, W[7][3], r7)
			r7 = (r11 * W[9][1])
			r14 = fma(r12, W[6][3], r13)
			r12 = fma(r9, W[7][4], r5)
			r5 = fma(r10, W[11][2], r8)
			r8 = (1.0 / r12)
			r12 = (r11 * W[8][1])
			r11 = fma(r10, W[9][2], r7)
			r7 = fma(r9, W[6][4], r14)
			r9 = fma(r6, W[11][3], r5)
			r5 = fma(r10, W[8][2], r12)
			r12 = fma(r6, W[9][3], r11)
			r11 = (r9 + W[11][4])
			r9 = (r7 * r8)
			r2 = r11
			r8 = fma(r6, W[8][3], r5)
			r5 = (r12 + W[9][4])
			r12 = (r9 * r11)
			r9 = (r8 + W[8][4])
			r3 = r9
			r4 = r5
			r1 = r12
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

