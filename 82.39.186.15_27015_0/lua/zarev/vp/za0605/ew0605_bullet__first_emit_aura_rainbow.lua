-- oink.industries
-- lua source: lua/zarev/vp/za0605/ew0605_bullet__first_emit_aura_rainbow.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local sin = H.sin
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
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r7 = A.LocalPosAttr[3]
			r8 = A.EmtMat1Attr[1]
			r9 = A.EmtMat1Attr[2]
			r10 = A.EmtMat1Attr[3]
			r11 = A.EmtMat2Attr[1]
			r12 = A.EmtMat2Attr[2]
			r13 = A.EmtMat2Attr[3]
			r14 = A.EmtMat0Attr[1]
			r15 = A.EmtMat0Attr[2]
			r16 = A.EmtMat0Attr[3]
			r17 = (r5 * r8)
			r8 = (r5 * r11)
			r11 = fma(r2, r9, r17)
			r17 = (r5 * r14)
			r14 = fma(r2, r12, r8)
			r12 = fma(r7, r10, r11)
			r11 = fma(r2, r15, r17)
			r17 = fma(r7, r13, r14)
			r14 = fma(r7, r16, r11)
			r7 = (r4 * 2.0)
			r11 = floor(r7)
			r7 = A.RandomAttr[2]
			r16 = A.RandomAttr[3]
			r13 = (r11 < 0.0)
			r15 = (r13 and 1.0 or 0.0)
			r13 = (r11 > 0.0)
			r11 = (r13 and 1.0 or 0.0)
			K[11] = (r14 + D[4][4])
			r14 = (r7 * 2.0)
			r13 = floor(r14)
			r14 = (r16 * 2.0)
			r2 = (r3 + 0)
			r10 = floor(r14)
			r14 = (r3 + (-0.05000000074505806))
			r8 = (r3 + (-0.11999999731779099))
			r5 = (0.0 - r15)
			r15 = (r5 + r11)
			r5 = fma(12.000000111758707, r2, 0.0099999997764825821)
			r11 = fma(12.000000111758707, r2, 0.0099999997764825821)
			r9 = fma(12.000000111758707, r2, 0.0099999997764825821)
			r2 = fma(4.5714286930707102, r14, 0.61000001430511475)
			r18 = fma(4.5714286930707102, r14, 0.61000001430511475)
			r19 = fma(4.5714286930707102, r14, 0.61000001430511475)
			r14 = (r13 < 0.0)
			r20 = (r14 and 1.0 or 0.0)
			r14 = (r3 + (-0.5))
			r21 = (r13 > 0.0)
			r13 = (r21 and 1.0 or 0.0)
			r21 = (r3 + (-0.30000001192092896))
			r22 = (r10 < 0.0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = fma(1.5000001034802777, r8, 0.93000000715255737)
			r24 = (r10 > 0.0)
			r10 = (r24 and 1.0 or 0.0)
			r24 = fma(1.5000001034802777, r8, 0.93000000715255737)
			r25 = fma(1.5000001034802777, r8, 0.93000000715255737)
			r8 = fma(r21, 0.74999992549418959, 1.2000000476837158)
			r26 = fma(r21, 0.74999992549418959, 1.2000000476837158)
			r27 = fma(r21, 0.74999992549418959, 1.2000000476837158)
			r21 = (0.0 - r23)
			r23 = (r21 + r10)
			r21 = fma(0.27999997138977051, r14, 1.3500000238418579)
			r10 = (0.0 - r20)
			r20 = (r10 + r13)
			r13 = (r4 + r7)
			r10 = (r7 + r16)
			r28 = (r3 >= 0)
			r29 = (r28 and 1.0 or 0.0)
			r28 = (r3 >= 0.05000000074505806)
			r30 = (r28 and 1.0 or 0.0)
			r28 = fma(0.27999997138977051, r14, 1.3500000238418579)
			r31 = fma(r13, 0.5, (-0.5))
			r13 = fma(r10, 0.5, (-0.5))
			r10 = fma(0.27999997138977051, r14, 1.3500000238418579)
			r14 = (r4 + r16)
			r32 = fma(r29, (-0.0099999997764825821), 0.0099999997764825821)
			r33 = (r31 * 0)
			r31 = (r13 * 0)
			r13 = fma(r29, (-0.0099999997764825821), 0.0099999997764825821)
			r34 = fma(r29, (-0.0099999997764825821), 0.0099999997764825821)
			r35 = (0.0 - r30)
			r36 = fma(r29, r35, r29)
			r35 = fma(r33, 2.0, 0)
			r33 = fma(r31, 2.0, 0)
			r31 = A.InitRotateAttr[1]
			r29 = A.InitRotateAttr[2]
			r37 = A.InitRotateAttr[3]
			r38 = fma(r14, 0.5, (-0.5))
			r14 = (r3 >= 0.11999999731779099)
			r39 = (r14 and 1.0 or 0.0)
			r14 = (r20 * 0)
			r20 = fma(r11, r36, r13)
			r13 = (r23 * 0)
			r23 = fma(r5, r36, r32)
			r32 = (0.0 - r39)
			r5 = fma(r30, r32, r30)
			r30 = (r38 * 0)
			r38 = (r3 >= 0.30000001192092896)
			r32 = (r38 and 1.0 or 0.0)
			r38 = fma(r9, r36, r34)
			r9 = (r35 * r14)
			K[23] = (r12 + D[5][4])
			r12 = fma(r18, r5, r20)
			r18 = (r15 * 0)
			r15 = (r33 * r13)
			r20 = fma(r30, 2.0, 0)
			r30 = (0.0 - r32)
			r34 = fma(r39, r30, r39)
			r39 = fma(r2, r5, r23)
			r2 = (r3 >= 0.5)
			r23 = (r2 and 1.0 or 0.0)
			r2 = fma(r19, r5, r38)
			r19 = fma(r15, (-2.0), r33)
			r33 = (r14 * r31)
			r14 = (r13 * r29)
			r13 = fma(r24, r34, r12)
			r24 = (r20 * r18)
			r12 = (0.0 - r23)
			r15 = fma(r32, r12, r32)
			r12 = fma(r22, r34, r39)
			r22 = A.ScaleAttr[2]
			r39 = fma(r33, (-2.0), r31)
			r33 = fma(r14, (-2.0), r29)
			r14 = (K[11] * W[11][1])
			r29 = (K[11] * W[10][1])
			r31 = (r18 * r37)
			r18 = fma(r25, r34, r2)
			K[7] = (r17 + D[6][4])
			r17 = (r3 >= 1)
			r3 = (r17 and 1.0 or 0.0)
			r17 = fma(K[23], W[11][2], r14)
			r14 = fma(K[23], W[10][2], r29)
			r29 = fma(r26, r15, r13)
			r13 = fma(r31, (-2.0), r37)
			r31 = (r16 + (-0.5))
			r16 = fma(r8, r15, r12)
			r12 = fma(r27, r15, r18)
			r27 = (0.0 - r3)
			r15 = fma(r23, r27, r23)
			r23 = (r4 + (-0.5))
			r4 = (r7 + (-0.5))
			r7 = fma(K[7], W[11][3], r17)
			r17 = fma(K[7], W[10][3], r14)
			r14 = fma(r24, (-2.0), r20)
			r24 = fma(r31, 0, r13)
			r31 = fma(r10, r15, r29)
			r29 = fma(r9, (-2.0), r35)
			r35 = fma(r23, 0, r39)
			r39 = A.ScaleAttr[3]
			r23 = fma(r4, 6.2831854820251465, r33)
			r33 = (r7 + W[11][4])
			r7 = (r17 + W[10][4])
			r17 = fma(r14, r1, r24)
			r14 = fma(r3, 1.4900000095367432, r31)
			r31 = fma(r29, r1, r35)
			r35 = fma(r19, r1, r23)
			r19 = fma(r28, r15, r16)
			r28 = fma(0.0, r33, r7)
			r16 = fma(0.0, r7, r33)
			r33 = (1.0 / r16)
			r16 = (r14 * r22)
			r22 = fma(r21, r15, r12)
			r21 = cos(r31)
			r12 = cos(r17)
			r15 = fma(r3, 1.4900000095367432, r19)
			r19 = sin(r31)
			r31 = cos(r35)
			K[9] = (r16 * D[3][3])
			r16 = sin(r35)
			r35 = (r28 * 0)
			r14 = sin(r17)
			r17 = fma(r3, 1.4900000095367432, r22)
			r22 = (r6 * r15)
			r15 = (0.0 - r33)
			r6 = fma(r35, r15, 0)
			r35 = (r17 * r39)
			K[16] = (r22 * D[3][2])
			K[17] = (r12 * r21)
			r22 = (r21 * r31)
			r17 = (r21 * r16)
			K[13] = (r12 * r19)
			K[14] = (r12 * r16)
			r21 = (r19 * r31)
			K[8] = (r12 * r31)
			r12 = (0.0 - r6)
			r6 = (r28 + r12)
			r12 = (r19 * r16)
			K[22] = (r35 * D[3][4])
			K[20] = (0.0 - r14)
			K[10] = fma(r14, r22, r12)
			r35 = (0.0 - r17)
			K[21] = fma(r14, r21, r35)
			r35 = (0.0 - r21)
			K[18] = fma(r14, r17, r35)
			K[12] = fma(r14, r12, r22)
			r12 = (r33 * r6)
			r33 = (0.0 - W[18][2])
			r6 = fma(r12, W[18][4], r33)
			r33 = (1.0 / r6)
			r6 = (0.0 - W[18][3])
			r12 = fma(r33, r6, 0)
			r33 = (r12 * 0.125)
			r12 = clamp(r33, 0.0, 1.0)
			K[19] = (r12 <= 0.0)
			if (not K[19]) then
			else
				K[15] = (W[18][2] * 5.0)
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
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[9] * r8)
			r8 = (K[16] * r6)
			r6 = (r5 * K[20])
			r9 = (r5 * K[17])
			r10 = (r5 * K[13])
			r5 = (K[22] * r7)
			r7 = fma(r8, K[8], r6)
			r6 = fma(r8, K[10], r9)
			r9 = fma(r8, K[21], r10)
			r8 = fma(K[14], r5, r7)
			r7 = fma(r5, K[18], r6)
			r6 = fma(r5, K[12], r9)
			r9 = (r8 * W[12][1])
			r5 = (r8 * W[13][1])
			r10 = (r8 * W[14][1])
			r8 = fma(r7, W[12][2], r9)
			r9 = fma(r7, W[13][2], r5)
			r5 = fma(r7, W[14][2], r10)
			r7 = fma(r6, W[12][3], r8)
			r8 = fma(r6, W[13][3], r9)
			r9 = fma(r6, W[14][3], r5)
			r5 = (r7 + W[12][4])
			r7 = (r8 + W[13][4])
			r8 = (r9 + W[14][4])
			r9 = (K[11] + r5)
			r5 = (K[23] + r7)
			r7 = (K[7] + r8)
			r8 = (r9 * W[0][1])
			r6 = (r9 * W[1][1])
			r10 = (r9 * W[2][1])
			r11 = fma(r5, W[0][2], r8)
			r8 = fma(r5, W[1][2], r6)
			r6 = fma(r5, W[2][2], r10)
			r10 = (r9 * W[3][1])
			r12 = fma(r7, W[0][3], r11)
			r11 = fma(r7, W[1][3], r8)
			r8 = fma(r7, W[2][3], r6)
			r6 = (r12 + W[0][4])
			r12 = fma(r5, W[3][2], r10)
			r10 = (r11 + W[1][4])
			r11 = (r8 + W[2][4])
			r8 = (r6 * W[7][1])
			r13 = fma(r7, W[3][3], r12)
			r12 = (r6 * W[6][1])
			r6 = (r11 + 0)
			r11 = (r9 * W[9][1])
			r14 = fma(r10, W[7][2], r8)
			r8 = (r13 + W[3][4])
			r13 = fma(r10, W[6][2], r12)
			r10 = fma(r6, W[7][3], r14)
			r14 = (r9 * W[8][1])
			r12 = (r9 * W[11][1])
			r9 = fma(r5, W[9][2], r11)
			r11 = fma(r6, W[6][3], r13)
			r6 = fma(r8, W[7][4], r10)
			r10 = fma(r5, W[8][2], r14)
			r14 = (1.0 / r6)
			r6 = fma(r7, W[9][3], r9)
			r9 = fma(r5, W[11][2], r12)
			r12 = fma(r8, W[6][4], r11)
			r8 = fma(r7, W[8][3], r10)
			r10 = (r6 + W[9][4])
			r6 = fma(r7, W[11][3], r9)
			r7 = (r8 + W[8][4])
			r8 = (r12 * r14)
			r12 = (r6 + W[11][4])
			r6 = (r8 * r12)
			r2 = r7
			r4 = r10
			r1 = r6
			r3 = r12
			if (not K[19]) then
			else
				r1 = K[15]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

