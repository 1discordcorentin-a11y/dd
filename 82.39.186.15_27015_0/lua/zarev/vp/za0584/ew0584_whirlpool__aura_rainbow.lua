-- oink.industries
-- lua source: lua/zarev/vp/za0584/ew0584_whirlpool__aura_rainbow.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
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
			r13 = A.ScaleAttr[1]
			r14 = (r2 * r2)
			r15 = (r5 * r5)
			r16 = (r4 * r4)
			r17 = fma(r7, r7, r14)
			r14 = fma(r8, r8, r15)
			r15 = fma(r6, r6, r16)
			r16 = fma(r10, r10, r17)
			r17 = fma(r11, r11, r14)
			r14 = sqrt(r16)
			r18 = fma(r9, r9, r15)
			r15 = sqrt(r17)
			r19 = mn(0.0, r12)
			r20 = sqrt(r18)
			r21 = (r19 + (-0.0))
			r19 = clamp(r21, 0.0, 1.0)
			r21 = (r14 > 0.0)
			r14 = (r15 > 0.0)
			r15 = (r19 + r13)
			r19 = (r20 > 0.0)
			r13 = r18
			r22 = r20
			if r21 then
				r20 = rsq(r16)
				r16 = r20
			else
				r16 = 0
			end
			r20 = r16
			if (not r21) then
				r20 = 0
			end
			K[9] = r20
			if r14 then
				r16 = rsq(r17)
				r17 = r16
			else
				r17 = 0
			end
			r16 = r17
			if r19 then
				r17 = rsq(r18)
				r13 = r17
			end
			if (not r19) then
				r22 = 0
			end
			K[18] = r22
			if (not r14) then
				r16 = 0
			end
			K[12] = r16
			if r21 then
				r22 = (r20 * r2)
				K[24] = r22
			else
				K[24] = 0
			end
			if r21 then
				r22 = (r20 * r7)
				K[29] = r22
			else
				K[29] = 0
			end
			if r14 then
				r22 = (r16 * r5)
				K[23] = r22
			else
				K[23] = 0
			end
			if r14 then
				r22 = (r16 * r8)
				K[16] = r22
			else
				K[16] = 0
			end
			if r19 then
				r22 = (r13 * r4)
				K[18] = r22
			end
			if r19 then
				r22 = (r13 * r6)
				K[14] = r22
			else
				K[14] = 0
			end
			if r19 then
				r19 = (r13 * r9)
				K[7] = r19
			else
				K[7] = 0
			end
			if r21 then
				r21 = (r20 * r10)
				K[9] = r21
			end
			if r14 then
				r14 = (r16 * r11)
				K[12] = r14
			end
			r14 = (1.0 / r3)
			r3 = (r1 * r14)
			r14 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r21 = A.LocalPosAttr[3]
			r20 = A.RandomAttr[2]
			r19 = A.RandomAttr[3]
			r13 = (r12 * 2.0)
			r22 = floor(r13)
			r13 = (r9 * r14)
			r9 = (r6 * r14)
			r6 = (r4 * r14)
			r14 = (r12 + r20)
			r4 = fma(r10, r16, r13)
			r13 = fma(r7, r16, r9)
			r9 = (r20 + r19)
			r7 = (r12 + r19)
			r10 = fma(r2, r16, r6)
			r16 = fma(r8, r21, r13)
			r13 = fma(r9, 0.5, (-0.5))
			r9 = fma(r7, 0.5, (-0.5))
			r7 = fma(r11, r21, r4)
			r11 = fma(r5, r21, r10)
			r21 = fma(r14, 0.5, (-0.5))
			r14 = (r19 * 2.0)
			r5 = floor(r14)
			r14 = (r20 * 2.0)
			r10 = (r22 < 0.0)
			r4 = (r10 and 1.0 or 0.0)
			r10 = (r13 * 0)
			r13 = (r3 + (-0.05000000074505806))
			r8 = (r21 * 0)
			r21 = (r22 > 0.0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = floor(r14)
			r14 = (r3 + 0)
			r6 = fma(4.5714286930707102, r13, 0.61000001430511475)
			r2 = fma(4.5714286930707102, r13, 0.61000001430511475)
			r17 = fma(4.5714286930707102, r13, 0.61000001430511475)
			r13 = (r5 < 0.0)
			r18 = (r13 and 1.0 or 0.0)
			r13 = (0.0 - r4)
			r4 = (r13 + r22)
			r22 = (r5 > 0.0)
			r5 = (r22 and 1.0 or 0.0)
			r22 = A.EmtMat0Attr[4]
			r13 = fma(12.000000111758707, r14, 0.0099999997764825821)
			r23 = fma(12.000000111758707, r14, 0.0099999997764825821)
			r24 = fma(12.000000111758707, r14, 0.0099999997764825821)
			r14 = (r3 + (-0.30000001192092896))
			r25 = (r3 + (-0.5))
			r26 = (r3 + (-0.11999999731779099))
			r27 = (r9 * 0)
			r9 = (r21 < 0.0)
			r28 = (r9 and 1.0 or 0.0)
			r9 = (r21 > 0.0)
			r21 = (r9 and 1.0 or 0.0)
			r9 = fma(0.74999992549418959, r14, 1.2000000476837158)
			r29 = fma(0.74999992549418959, r14, 1.2000000476837158)
			r30 = fma(0.74999992549418959, r14, 1.2000000476837158)
			r14 = fma(r25, 0.27999997138977051, 1.3500000238418579)
			r31 = fma(r25, 0.27999997138977051, 1.3500000238418579)
			r32 = fma(r25, 0.27999997138977051, 1.3500000238418579)
			r25 = fma(r10, 2.0, 0)
			r10 = (r3 >= 0)
			r33 = (r10 and 1.0 or 0.0)
			r10 = fma(1.5000001034802777, r26, 0.93000000715255737)
			r34 = fma(1.5000001034802777, r26, 0.93000000715255737)
			r35 = fma(1.5000001034802777, r26, 0.93000000715255737)
			r26 = (0.0 - r28)
			r28 = (r26 + r21)
			r26 = fma(r8, 2.0, 0)
			r8 = fma(r33, (-0.0099999997764825821), 0.0099999997764825821)
			r21 = fma(r27, 2.0, 0)
			K[11] = (r11 + r22)
			r11 = A.InitRotateAttr[1]
			r22 = A.InitRotateAttr[2]
			r27 = A.InitRotateAttr[3]
			r36 = (0.0 - r18)
			r18 = (r36 + r5)
			r5 = (r3 >= 0.05000000074505806)
			r36 = (r5 and 1.0 or 0.0)
			r5 = (r28 * 0)
			r28 = (r18 * 0)
			r18 = fma(r33, (-0.0099999997764825821), 0.0099999997764825821)
			r37 = fma(r33, (-0.0099999997764825821), 0.0099999997764825821)
			r38 = (0.0 - r36)
			r39 = fma(r33, r38, r33)
			r33 = (r3 >= 0.11999999731779099)
			r38 = (r33 and 1.0 or 0.0)
			r33 = fma(r23, r39, r8)
			r23 = fma(r13, r39, r18)
			r13 = (0.0 - r38)
			r18 = fma(r36, r13, r36)
			r13 = fma(r24, r39, r37)
			r24 = (r3 >= 0.30000001192092896)
			r37 = (r24 and 1.0 or 0.0)
			r24 = fma(r2, r18, r33)
			r2 = (r4 * 0)
			r4 = (r26 * r5)
			r33 = fma(r17, r18, r13)
			r17 = (r5 * r11)
			r5 = (0.0 - r37)
			r13 = fma(r38, r5, r38)
			r5 = (r3 >= 0.5)
			r38 = (r5 and 1.0 or 0.0)
			r5 = fma(r6, r18, r23)
			r23 = (r3 >= 1)
			r3 = (r23 and 1.0 or 0.0)
			r23 = (r25 * r28)
			r18 = fma(r17, (-2.0), r11)
			r17 = A.ScaleAttr[2]
			r11 = fma(r34, r13, r24)
			r34 = (0.0 - r38)
			r24 = fma(r37, r34, r37)
			r34 = (r28 * r22)
			r28 = (0.0 - r3)
			r37 = fma(r38, r28, r38)
			r38 = fma(r10, r13, r5)
			r5 = (r21 * r2)
			r10 = (r2 * r27)
			r2 = fma(r29, r24, r11)
			r29 = fma(r35, r13, r33)
			r35 = fma(r34, (-2.0), r22)
			r34 = A.ScaleAttr[3]
			r22 = fma(r23, (-2.0), r25)
			r23 = fma(r4, (-2.0), r26)
			r26 = (r12 + (-0.5))
			r12 = fma(r31, r37, r2)
			r2 = (r20 + (-0.5))
			r20 = fma(r10, (-2.0), r27)
			r10 = A.EmtMat2Attr[4]
			r27 = (r19 + (-0.5))
			r19 = fma(r9, r24, r38)
			r9 = fma(r30, r24, r29)
			r30 = fma(r3, 1.4900000095367432, r12)
			r12 = fma(r26, 0, r18)
			r18 = fma(r2, 0, r35)
			r2 = fma(r27, 0, r20)
			r27 = A.EmtMat1Attr[4]
			r20 = fma(r5, (-2.0), r21)
			r5 = fma(r14, r37, r19)
			r14 = (r30 * r17)
			r17 = fma(r32, r37, r9)
			r9 = fma(r23, r1, r12)
			r12 = fma(r22, r1, r18)
			r18 = fma(r20, r1, r2)
			r20 = fma(r3, 1.4900000095367432, r5)
			K[31] = (r14 * D[3][3])
			r14 = fma(r3, 1.4900000095367432, r17)
			r3 = sin(r9)
			r17 = cos(r9)
			r9 = cos(r12)
			r5 = (r14 * r34)
			r14 = sin(r12)
			r12 = (r15 * r20)
			r20 = cos(r18)
			K[17] = (r7 + r10)
			r7 = sin(r18)
			r18 = (K[11] * W[11][1])
			K[13] = (r5 * D[3][4])
			K[28] = (r12 * D[3][2])
			K[15] = (r16 + r27)
			r16 = (r3 * r9)
			r27 = (r17 * r14)
			r12 = (r17 * r9)
			K[25] = (r20 * r17)
			r17 = (r3 * r14)
			K[20] = (r20 * r9)
			K[22] = (0.0 - r7)
			K[32] = (r20 * r3)
			r3 = (K[11] * W[10][1])
			r9 = (0.0 - r27)
			K[27] = fma(r7, r16, r9)
			r9 = fma(K[15], W[11][2], r18)
			r18 = (0.0 - r16)
			K[30] = fma(r7, r27, r18)
			K[8] = fma(r7, r12, r17)
			K[26] = (r20 * r14)
			r20 = fma(K[15], W[10][2], r3)
			r3 = fma(K[17], W[11][3], r9)
			K[10] = fma(r7, r17, r12)
			r17 = fma(K[17], W[10][3], r20)
			r20 = (r3 + W[11][4])
			r3 = (r17 + W[10][4])
			r17 = fma(0.0, r3, r20)
			r12 = fma(0.0, r20, r3)
			r3 = (1.0 / r17)
			r17 = (r12 * 0)
			r20 = (0.0 - r3)
			r7 = fma(r17, r20, 0)
			r20 = (0.0 - r7)
			r7 = (r12 + r20)
			r12 = (r3 * r7)
			r3 = (0.0 - W[18][2])
			r7 = fma(r12, W[18][4], r3)
			r12 = (1.0 / r7)
			r7 = (0.0 - W[18][3])
			r3 = fma(r12, r7, (-1))
			r7 = (r3 * 0.5)
			r3 = clamp(r7, 0.0, 1.0)
			K[21] = (r3 <= 0.0)
			if (not K[21]) then
			else
				K[19] = (W[18][2] * 5.0)
			end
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
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[31] * r5)
			r5 = (K[13] * r7)
			r7 = (K[28] * r8)
			r8 = (r6 * K[22])
			r9 = (r6 * K[25])
			r10 = fma(r7, K[20], r8)
			r8 = fma(r7, K[8], r9)
			r9 = (r6 * K[32])
			r11 = fma(K[26], r5, r10)
			r10 = (0.0 * r6)
			r6 = fma(K[30], r5, r8)
			r8 = fma(r7, K[27], r9)
			r9 = (0.0 + r11)
			r11 = fma(0.0, r7, r10)
			r10 = (0.0 + r6)
			r6 = fma(K[10], r5, r8)
			r8 = (r9 * K[18])
			r7 = fma(0.0, r5, r11)
			r11 = (r9 * K[14])
			r5 = (0.0 + r6)
			r6 = fma(r10, K[24], r8)
			r8 = (r9 * K[7])
			r9 = (r7 + 1.0)
			r7 = fma(r10, K[29], r11)
			r11 = fma(r5, K[23], r6)
			r6 = fma(r10, K[9], r8)
			r8 = fma(r5, K[16], r7)
			r7 = fma(K[11], r9, r11)
			r11 = fma(r5, K[12], r6)
			r6 = fma(K[15], r9, r8)
			r8 = (r7 * W[0][1])
			r5 = fma(K[17], r9, r11)
			r9 = (r7 * W[1][1])
			r11 = (r7 * W[2][1])
			r10 = fma(r6, W[0][2], r8)
			r8 = fma(r6, W[1][2], r9)
			r9 = fma(r6, W[2][2], r11)
			r11 = fma(r5, W[0][3], r10)
			r10 = (r7 * W[3][1])
			r12 = fma(r5, W[1][3], r8)
			r8 = fma(r5, W[2][3], r9)
			r9 = (r11 + W[0][4])
			r11 = fma(r6, W[3][2], r10)
			r10 = (r12 + W[1][4])
			r12 = (r8 + W[2][4])
			r8 = (r9 * W[7][1])
			r13 = fma(r5, W[3][3], r11)
			r11 = (r12 + 0)
			r12 = fma(r10, W[7][2], r8)
			r8 = (r9 * W[6][1])
			r9 = (r7 * W[9][1])
			r14 = (r13 + W[3][4])
			r13 = fma(r11, W[7][3], r12)
			r12 = fma(r10, W[6][2], r8)
			r8 = (r7 * W[8][1])
			r10 = fma(r6, W[9][2], r9)
			r9 = (r7 * W[11][1])
			r7 = fma(r14, W[7][4], r13)
			r13 = fma(r11, W[6][3], r12)
			r11 = (1.0 / r7)
			r7 = fma(r6, W[8][2], r8)
			r8 = fma(r5, W[9][3], r10)
			r10 = fma(r6, W[11][2], r9)
			r6 = fma(r14, W[6][4], r13)
			r13 = fma(r5, W[8][3], r7)
			r7 = (r8 + W[9][4])
			r8 = fma(r5, W[11][3], r10)
			r10 = (r6 * r11)
			r11 = (r13 + W[8][4])
			r13 = (r8 + W[11][4])
			r8 = (r10 * r13)
			r4 = r11
			r2 = r7
			r1 = r8
			r3 = r13
			if (not K[21]) then
			else
				r1 = K[19]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

