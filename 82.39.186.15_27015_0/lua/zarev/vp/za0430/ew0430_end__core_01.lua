-- oink.industries
-- lua source: lua/zarev/vp/za0430/ew0430_end__core_01.lua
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
			r4 = A.RandomAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = mn(0.0, r4)
			r9 = sqrt(r8)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r7 + (-0.0))
			r7 = clamp(r11, 0.0, 1.0)
			r11 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			if r11 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = r2
			if (not r11) then
				r5 = 0
			end
			K[14] = r5
			if r12 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if r9 then
				r13 = rsq(r10)
				r10 = r13
			else
				r10 = 0
			end
			r13 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[29] = r10
			else
				K[29] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[26] = r10
			else
				K[26] = 0
			end
			if r12 then
				r10 = (r8 * D[8][2])
				r14 = r10
			else
				r14 = 0
			end
			K[15] = r14
			if r12 then
				r14 = (r8 * D[9][2])
				r10 = r14
			else
				r10 = 0
			end
			r14 = (r7 + r6)
			K[25] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[14] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[24] = r2
			if (not r12) then
				K[24] = 0
			end
			if (not r12) then
				K[25] = 0
			end
			if (not r12) then
				K[15] = 0
			end
			if (not r9) then
				r13 = 0
			end
			K[20] = r13
			if r9 then
				r12 = (r13 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[9] = r2
			if r9 then
				r2 = (r13 * D[9][3])
				K[21] = r2
			else
				K[21] = 0
			end
			if r9 then
				r2 = (r13 * D[10][3])
				K[20] = r2
			end
			if (not r9) then
				K[9] = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r13 = (r4 + r9)
			r12 = (r9 + r2)
			r11 = (r4 + r2)
			r8 = fma(r13, 0.5, (-0.5))
			r13 = fma(r12, 0.5, (-0.5))
			r12 = fma(r11, 0.5, (-0.5))
			r11 = (r4 * 2.0)
			r5 = floor(r11)
			r11 = (r5 < 0.0)
			r10 = (r11 and 1.0 or 0.0)
			r11 = (r5 > 0.0)
			r5 = (r11 and 1.0 or 0.0)
			r11 = (r3 + (-0.23000000417232513))
			r7 = (r3 + 0)
			r6 = (r3 + (-0.11999999731779099))
			r15 = (0.0 - r10)
			r10 = (r15 + r5)
			r5 = fma(r11, 0.31818207987578395, 1.3799999952316284)
			r15 = (r9 * 2.0)
			r16 = (r2 * 2.0)
			r17 = floor(r15)
			r15 = fma(1.2727270633721286, r6, 1.2400000095367432)
			r18 = floor(r16)
			r16 = fma(1.2727270633721286, r6, 1.2400000095367432)
			r19 = fma(1.2727270633721286, r6, 1.2400000095367432)
			r6 = fma(r7, 2.0000001241763461, 1)
			r20 = fma(r7, 2.0000001241763461, 1)
			r21 = fma(r7, 2.0000001241763461, 1)
			r7 = fma(r11, 0.31818207987578395, 1.3799999952316284)
			r22 = fma(r11, 0.31818207987578395, 1.3799999952316284)
			r11 = (r3 + (-0.44999998807907104))
			r23 = (r17 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (r17 > 0.0)
			r17 = (r23 and 1.0 or 0.0)
			r23 = fma(r11, 0.090909002241026229, 1.4500000476837158)
			r25 = (r18 < 0.0)
			r26 = (r25 and 1.0 or 0.0)
			r25 = fma(r11, 0.090909002241026229, 1.4500000476837158)
			r27 = (r3 >= 0)
			r28 = (r27 and 1.0 or 0.0)
			r27 = fma(r11, 0.090909002241026229, 1.4500000476837158)
			r11 = (r18 > 0.0)
			r18 = (r11 and 1.0 or 0.0)
			r11 = (r3 >= 0.11999999731779099)
			r29 = (r11 and 1.0 or 0.0)
			r11 = (r8 * 0)
			r8 = (0.0 - r24)
			r24 = (r8 + r17)
			r8 = fma(r28, (-1), 1)
			r17 = fma(r28, (-1), 1)
			r30 = fma(r28, (-1), 1)
			r31 = (0.0 - r26)
			r26 = (r31 + r18)
			r31 = (0.0 - r29)
			r18 = fma(r28, r31, r28)
			r28 = (r13 * 0)
			r13 = (r12 * 0)
			r12 = fma(r11, 2.0, 0)
			r11 = A.InitRotateAttr[1]
			r31 = A.InitRotateAttr[2]
			r32 = A.InitRotateAttr[3]
			r33 = (r3 >= 0.23000000417232513)
			r34 = (r33 and 1.0 or 0.0)
			r33 = fma(r6, r18, r8)
			r8 = (r3 >= 0.44999998807907104)
			r6 = (r8 and 1.0 or 0.0)
			r8 = (0.0 - r34)
			r35 = fma(r29, r8, r29)
			r29 = fma(r20, r18, r17)
			r17 = fma(r21, r18, r30)
			r18 = (r24 * 0)
			r24 = fma(r28, 2.0, 0)
			r28 = (0.0 - r6)
			r30 = fma(r34, r28, r34)
			r28 = fma(r15, r35, r33)
			r33 = fma(r16, r35, r29)
			r29 = fma(r13, 2.0, 0)
			r13 = (r26 * 0)
			r26 = A.ScaleAttr[2]
			r16 = (r10 * 0)
			r10 = fma(r19, r35, r17)
			r17 = fma(r5, r30, r28)
			r28 = fma(r7, r30, r33)
			r33 = A.ScaleAttr[3]
			r7 = (r12 * r18)
			r5 = (r24 * r13)
			r35 = (r29 * r16)
			r19 = fma(r22, r30, r10)
			r30 = A.ScaleAttr[4]
			r22 = (r13 * r31)
			r13 = (r3 >= 1)
			r3 = (r13 and 1.0 or 0.0)
			r13 = fma(r7, (-2.0), r12)
			r12 = fma(r5, (-2.0), r24)
			r24 = A.LocalVecAttr[1]
			r5 = A.LocalVecAttr[2]
			r7 = A.LocalVecAttr[3]
			r10 = (r18 * r11)
			r18 = fma(r35, (-2.0), r29)
			r35 = A.LocalPosAttr[1]
			r29 = A.LocalPosAttr[2]
			r15 = A.LocalPosAttr[3]
			r34 = (r1 + D[2][4])
			r21 = (r16 * r32)
			r16 = (0.0 - r3)
			r20 = fma(r6, r16, r6)
			r16 = fma(r22, (-2.0), r31)
			r31 = fma(r10, (-2.0), r11)
			r11 = (r4 + (-0.5))
			r4 = (r34 * r34)
			r10 = fma(r21, (-2.0), r32)
			r32 = fma(r23, r20, r17)
			r23 = (r2 + (-0.5))
			r2 = (r9 + (-0.5))
			r9 = fma(r11, 0, r31)
			r11 = (r4 * 0)
			r4 = fma(r27, r20, r19)
			r19 = fma(r25, r20, r28)
			r25 = fma(r23, 0, r10)
			r10 = fma(r2, 0, r16)
			r2 = fma(r13, r1, r9)
			r9 = (r11 * 0.5)
			r13 = (r9 * (-1))
			r9 = (r11 * 0.5)
			r16 = (r9 * 0)
			r9 = (r11 * 0.5)
			r11 = (r9 * 0)
			r9 = fma(r18, r1, r25)
			r18 = fma(r12, r1, r10)
			r10 = fma(r3, 1.5, r19)
			r19 = fma(r34, r24, r11)
			r11 = sin(r2)
			r24 = cos(r2)
			r2 = fma(r3, 1.5, r32)
			r32 = cos(r9)
			r1 = sin(r9)
			r9 = fma(r3, 1.5, r4)
			K[22] = sin(r18)
			r3 = (r10 * r26)
			r10 = fma(r34, r5, r13)
			r13 = fma(r34, r7, r16)
			r16 = cos(r18)
			r18 = (r14 * r2)
			r14 = fma(r19, r30, r35)
			r19 = (r9 * r33)
			K[30] = (r3 * D[3][3])
			r3 = fma(r10, r30, r29)
			r29 = fma(r13, r30, r15)
			r30 = (r11 * r32)
			r13 = (r1 * r24)
			K[27] = (r18 * D[3][2])
			r18 = (r11 * r1)
			r15 = (r24 * r32)
			K[8] = (r19 * D[3][4])
			r19 = (0.0 - r13)
			K[12] = fma(K[22], r30, r19)
			K[11] = (r32 * r16)
			K[16] = (r11 * r16)
			K[28] = fma(K[22], r18, r15)
			K[19] = fma(K[22], r15, r18)
			K[18] = (r1 * r16)
			K[17] = (r24 * r16)
			r16 = (0.0 - r30)
			K[23] = fma(K[22], r13, r16)
			r13 = (r14 * D[6][1])
			r16 = (r14 * D[5][1])
			r30 = (r14 * D[4][1])
			r14 = fma(r3, D[6][2], r13)
			r13 = fma(r3, D[5][2], r16)
			r16 = fma(r3, D[4][2], r30)
			r30 = fma(r29, D[4][3], r16)
			K[7] = (r30 + D[4][4])
			r30 = fma(r29, D[5][3], r13)
			r13 = fma(r29, D[6][3], r14)
			K[10] = (r30 + D[5][4])
			K[13] = (r13 + D[6][4])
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
			r6 = (K[30] * r5)
			r5 = (K[27] * r8)
			r8 = (K[8] * r7)
			r7 = (r6 * K[12])
			r9 = (r6 * K[28])
			r10 = (r6 * K[16])
			r11 = fma(r5, K[11], r7)
			r7 = (0.0 * r6)
			r6 = fma(r5, K[18], r9)
			r9 = fma(K[19], r8, r11)
			r11 = (0.0 - r5)
			r12 = fma(K[22], r11, r10)
			r10 = fma(0.0, r5, r7)
			r5 = fma(K[23], r8, r6)
			r6 = (0.0 + r9)
			r9 = fma(K[17], r8, r12)
			r12 = (0.0 + r5)
			r5 = (r6 * K[29])
			r7 = fma(0.0, r8, r10)
			r10 = fma(r12, K[15], r5)
			r5 = (0.0 + r9)
			r9 = (r6 * K[26])
			r8 = (r6 * K[14])
			r6 = (r7 + 1.0)
			r7 = fma(r5, K[9], r10)
			r10 = fma(r12, K[25], r9)
			r9 = fma(r12, K[24], r8)
			r8 = fma(K[7], r6, r7)
			r7 = fma(r5, K[21], r10)
			r10 = fma(r5, K[20], r9)
			r5 = (r8 * W[11][1])
			r9 = (r8 * W[9][1])
			r12 = (r8 * W[8][1])
			r11 = fma(K[10], r6, r7)
			r7 = (r8 * W[10][1])
			r8 = fma(K[13], r6, r10)
			r10 = fma(r11, W[11][2], r5)
			r5 = fma(r11, W[9][2], r9)
			r9 = fma(r11, W[8][2], r12)
			r12 = fma(r11, W[10][2], r7)
			r11 = fma(r8, W[11][3], r10)
			r10 = fma(r8, W[9][3], r5)
			r5 = fma(r8, W[8][3], r9)
			r9 = fma(r8, W[10][3], r12)
			r8 = (r11 + W[11][4])
			r11 = (r10 + W[9][4])
			r10 = (r5 + W[8][4])
			r5 = (r9 + W[10][4])
			r3 = r10
			r2 = r11
			r1 = r5
			r4 = r8
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

