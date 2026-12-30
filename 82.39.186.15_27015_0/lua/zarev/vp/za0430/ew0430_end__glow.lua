-- oink.industries
-- lua source: lua/zarev/vp/za0430/ew0430_end__glow.lua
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r9 > 0.0)
			r9 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r10) then
				r12 = 0
			end
			K[27] = r12
			if r11 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r9 + (-0.0))
			r9 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[24] = r7
			if (not r2) then
				r5 = 0
			end
			K[10] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[29] = r6
			else
				K[29] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[8] = r6
			else
				K[8] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[23] = r6
			else
				K[23] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[7] = r6
			else
				K[7] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[20] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[22] = r9
			else
				K[22] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[24] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[10] = r11
			end
			if (not r2) then
				K[20] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.LocalPosAttr[1]
			r11 = A.LocalPosAttr[2]
			r5 = A.LocalPosAttr[3]
			r7 = A.RandomAttr[2]
			r10 = A.RandomAttr[3]
			r12 = (r2 * D[6][1])
			r9 = (r2 * D[4][1])
			r6 = (r2 * D[5][1])
			r2 = (r4 + r7)
			r13 = fma(r11, D[6][2], r12)
			r12 = fma(r11, D[4][2], r9)
			r9 = fma(r11, D[5][2], r6)
			r6 = (r7 + r10)
			r11 = (r4 + r10)
			r14 = fma(r2, 0.5, (-0.5))
			r2 = fma(r6, 0.5, (-0.5))
			r6 = fma(r11, 0.5, (-0.5))
			r11 = (r4 * 2.0)
			r15 = floor(r11)
			r11 = (r3 + (-0.44999998807907104))
			r16 = (r15 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = (r15 > 0.0)
			r15 = (r16 and 1.0 or 0.0)
			r16 = (r3 + 0)
			r18 = (r3 + (-0.23000000417232513))
			r19 = (r3 + (-0.11999999731779099))
			r20 = (0.0 - r17)
			r17 = (r20 + r15)
			r15 = (r7 * 2.0)
			r20 = fma(2.0000001241763461, r16, 1)
			r21 = floor(r15)
			r15 = fma(2.0000001241763461, r16, 1)
			r22 = fma(2.0000001241763461, r16, 1)
			r16 = fma(0.31818207987578395, r18, 1.3799999952316284)
			r23 = fma(1.2727270633721286, r19, 1.2400000095367432)
			r24 = fma(1.2727270633721286, r19, 1.2400000095367432)
			r25 = fma(1.2727270633721286, r19, 1.2400000095367432)
			r19 = (r10 * 2.0)
			r26 = fma(0.31818207987578395, r18, 1.3799999952316284)
			r27 = floor(r19)
			r19 = fma(0.31818207987578395, r18, 1.3799999952316284)
			r18 = (r3 >= 0)
			r28 = (r18 and 1.0 or 0.0)
			r18 = (r3 >= 0.11999999731779099)
			r29 = (r18 and 1.0 or 0.0)
			r18 = fma(0.090909002241026229, r11, 1.4500000476837158)
			r30 = fma(0.090909002241026229, r11, 1.4500000476837158)
			r31 = fma(0.090909002241026229, r11, 1.4500000476837158)
			r11 = fma(r28, (-1), 1)
			r32 = (r27 < 0.0)
			r33 = (r32 and 1.0 or 0.0)
			r32 = fma(r28, (-1), 1)
			r34 = (r27 > 0.0)
			r27 = (r34 and 1.0 or 0.0)
			r34 = fma(r28, (-1), 1)
			r35 = (r21 < 0.0)
			r36 = (r35 and 1.0 or 0.0)
			r35 = (0.0 - r29)
			r37 = fma(r28, r35, r28)
			r28 = (r21 > 0.0)
			r21 = (r28 and 1.0 or 0.0)
			r28 = (r6 * 0)
			r6 = (r3 >= 0.23000000417232513)
			r35 = (r6 and 1.0 or 0.0)
			r6 = fma(r20, r37, r11)
			r20 = (0.0 - r36)
			r36 = (r20 + r21)
			r21 = (0.0 - r33)
			r33 = (r21 + r27)
			r21 = (r14 * 0)
			r14 = (r2 * 0)
			r2 = A.InitRotateAttr[1]
			r27 = A.InitRotateAttr[2]
			r20 = A.InitRotateAttr[3]
			r11 = (r36 * 0)
			r36 = (0.0 - r35)
			r38 = fma(r29, r36, r29)
			r36 = (r3 >= 0.44999998807907104)
			r29 = (r36 and 1.0 or 0.0)
			r36 = fma(r15, r37, r32)
			r15 = fma(r21, 2.0, 0)
			r21 = fma(r22, r37, r34)
			r22 = fma(r14, 2.0, 0)
			r14 = fma(r23, r38, r6)
			r23 = (0.0 - r29)
			r6 = fma(r35, r23, r35)
			r35 = (r33 * 0)
			r33 = (r15 * r11)
			r23 = fma(r28, 2.0, 0)
			r28 = (r17 * 0)
			r17 = A.ScaleAttr[2]
			r37 = fma(r24, r38, r36)
			r24 = fma(r26, r6, r14)
			r14 = (r22 * r35)
			r26 = fma(r33, (-2.0), r15)
			r33 = fma(r25, r38, r21)
			r38 = (r3 >= 1)
			r3 = (r38 and 1.0 or 0.0)
			r38 = A.ScaleAttr[3]
			r25 = (r23 * r28)
			r21 = (r10 + (-0.5))
			r10 = fma(r16, r6, r37)
			r16 = (r11 * r2)
			r11 = (r35 * r27)
			r35 = (r28 * r20)
			r28 = fma(r19, r6, r33)
			r33 = (0.0 - r3)
			r6 = fma(r29, r33, r29)
			r33 = fma(r16, (-2.0), r2)
			r2 = fma(r11, (-2.0), r27)
			r27 = fma(r35, (-2.0), r20)
			r20 = (r4 + (-0.5))
			r4 = (r7 + (-0.5))
			r7 = fma(r31, r6, r28)
			r28 = fma(r14, (-2.0), r22)
			r14 = fma(r25, (-2.0), r23)
			r25 = fma(r21, 6.2831840515136719, r27)
			r27 = fma(r20, 0, r33)
			r33 = fma(r4, 0, r2)
			r2 = fma(r30, r6, r10)
			r10 = fma(r18, r6, r24)
			r6 = fma(r3, 1.5, r7)
			r7 = fma(r14, r1, r25)
			r25 = fma(r26, r1, r27)
			r27 = fma(r28, r1, r33)
			r28 = fma(r3, 1.5, r2)
			r2 = fma(r3, 1.5, r10)
			r10 = (r6 * r38)
			r6 = fma(r5, D[6][3], r13)
			r13 = fma(r5, D[4][3], r12)
			r12 = sin(r7)
			r38 = (r28 * r17)
			r28 = cos(r7)
			r7 = sin(r25)
			r17 = (r8 * r2)
			r8 = cos(r25)
			K[14] = (r10 * D[3][4])
			r10 = cos(r27)
			r25 = fma(r5, D[5][3], r9)
			r5 = sin(r27)
			K[12] = (r6 + D[6][4])
			K[11] = (r38 * D[3][3])
			K[16] = (r17 * D[3][2])
			K[15] = (r28 * r7)
			r17 = (r7 * r10)
			r38 = (r7 * r5)
			K[30] = (r28 * r5)
			r7 = (r5 * r8)
			K[25] = (r28 * r8)
			r5 = (r10 * r8)
			K[19] = (r28 * r10)
			K[18] = (0.0 - r12)
			r28 = (0.0 - r7)
			K[9] = fma(r12, r17, r28)
			r28 = (0.0 - r17)
			K[28] = fma(r12, r7, r28)
			K[26] = fma(r12, r5, r38)
			K[13] = fma(r12, r38, r5)
			K[21] = (r13 + D[4][4])
			K[17] = (r25 + D[5][4])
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
			r6 = (K[14] * r7)
			r7 = (K[11] * r5)
			r5 = (K[16] * r8)
			r8 = (r7 * K[18])
			r9 = (r7 * K[25])
			r10 = fma(r5, K[19], r8)
			r8 = (r7 * K[15])
			r11 = fma(r5, K[26], r9)
			r9 = fma(K[30], r6, r10)
			r10 = (0.0 * r7)
			r7 = fma(r5, K[9], r8)
			r8 = fma(K[28], r6, r11)
			r11 = (0.0 + r9)
			r9 = fma(0.0, r5, r10)
			r10 = fma(K[13], r6, r7)
			r7 = (0.0 + r8)
			r8 = (r11 * K[29])
			r5 = fma(0.0, r6, r9)
			r9 = (0.0 + r10)
			r10 = (r11 * K[8])
			r6 = fma(r7, K[23], r8)
			r8 = (r11 * K[27])
			r11 = (r5 + 1.0)
			r5 = fma(r7, K[7], r10)
			r10 = fma(r9, K[20], r6)
			r6 = fma(r7, K[24], r8)
			r7 = fma(r9, K[22], r5)
			r5 = fma(K[21], r11, r10)
			r10 = fma(r9, K[10], r6)
			r9 = fma(K[17], r11, r7)
			r7 = (r5 * W[9][1])
			r6 = fma(K[12], r11, r10)
			r11 = (r5 * W[8][1])
			r10 = (r5 * W[10][1])
			r8 = fma(r9, W[9][2], r7)
			r7 = fma(r9, W[8][2], r11)
			r11 = (r5 * W[11][1])
			r5 = fma(r9, W[10][2], r10)
			r10 = fma(r6, W[9][3], r8)
			r8 = fma(r6, W[8][3], r7)
			r7 = fma(r9, W[11][2], r11)
			r9 = fma(r6, W[10][3], r5)
			r5 = (r10 + W[9][4])
			r10 = (r8 + W[8][4])
			r8 = fma(r6, W[11][3], r7)
			r6 = (r9 + W[10][4])
			r9 = (r8 + W[11][4])
			r3 = r10
			r2 = r5
			r1 = r6
			r4 = r9
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

