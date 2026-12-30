-- oink.industries
-- lua source: lua/zarev/vp/za0063/ew0063_end__core.lua
local H = ...
local abs = H.abs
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36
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
			r2 = (r1 + 0)
			r5 = A.ScaleAttr[1]
			r6 = (r1 + 0)
			r7 = (D[9][1] * D[9][1])
			r8 = fma(D[9][2], D[9][2], r7)
			r7 = fma(D[9][3], D[9][3], r8)
			r8 = (r4 * 0)
			r9 = (r4 * 0)
			r10 = mn(0.0, r4)
			r11 = fma(0.25, r2, r8)
			r8 = (D[8][1] * D[8][1])
			r2 = fma(r6, 0.050000000000000003, r9)
			r9 = (r10 + (-0.0))
			r10 = clamp(r9, 0.0, 1.0)
			r9 = fma(D[8][2], D[8][2], r8)
			r8 = (r10 + r5)
			r10 = (D[10][1] * D[10][1])
			r6 = fma(D[8][3], D[8][3], r9)
			r9 = (r2 * 6.28318548)
			r12 = sqrt(r7)
			r13 = fma(D[10][2], D[10][2], r10)
			r10 = floor(r2)
			r14 = (r11 * 6.28318548)
			r15 = fma(D[10][3], D[10][3], r13)
			r13 = cos(r9)
			r9 = sqrt(r6)
			r16 = floor(r11)
			r17 = (r12 > 0.0)
			r12 = sqrt(r15)
			r18 = cos(r14)
			r14 = (0.0 - r10)
			r10 = (r2 + r14)
			r2 = r7
			r14 = r6
			r19 = r15
			r20 = r5
			if r17 then
				r5 = rsq(r7)
				r2 = r5
			end
			r5 = (r9 > 0.0)
			r9 = (0.0 - r16)
			r16 = (r11 + r9)
			r9 = (r12 > 0.0)
			r12 = (r16 >= 0.5)
			r11 = (r12 and 1.0 or 0.0)
			if r5 then
				r12 = rsq(r6)
				r14 = r12
			end
			r12 = fma(r13, 0.5, 0.5)
			if r9 then
				r13 = rsq(r15)
				r19 = r13
			end
			r13 = fma(r16, (-0.40000000596046448), 1.0)
			r16 = fma(r18, 0.5, 0.5)
			r18 = fma(r11, (-0.40000000596046448), 0.40000000596046448)
			r11 = (r10 >= 0.5)
			r15 = (r11 and 1.0 or 0.0)
			r11 = fma(r10, 0, 1.0)
			r10 = fma(r12, 0, 1.0)
			r12 = abs(r13)
			r13 = (r12 + (-0.0))
			r12 = fma(r16, (-0.40000000596046448), 1.0)
			r16 = (0.0 - r18)
			r18 = (r16 + 1.0)
			r16 = fma(r15, 0, 0)
			r15 = abs(r11)
			r11 = (r15 + (-0.0))
			r15 = (1 * r10)
			r10 = r15
			r6 = r13
			if r9 then
				r7 = (r19 * D[8][3])
				r21 = r7
			else
				r21 = 0
			end
			r7 = (r12 * 1)
			r12 = abs(r18)
			r18 = (r12 + (-0.0))
			r12 = (0.0 - r16)
			r16 = (r12 + 1.0)
			r12 = r7
			K[23] = r21
			if r17 then
				r21 = (r2 * D[10][2])
				r22 = r21
			else
				r22 = 1
			end
			r21 = fma(0, r11, r15)
			K[17] = r22
			if r17 then
				r22 = (r2 * D[9][2])
				r10 = r22
			end
			r22 = fma(0, r13, r7)
			K[24] = r10
			if r5 then
				r10 = (r14 * D[8][1])
				r12 = r10
			end
			r10 = abs(r16)
			r16 = (r10 + (-0.0))
			K[12] = r12
			if r5 then
				r12 = (r14 * D[10][1])
				r6 = r12
			end
			K[9] = r6
			if r17 then
				r6 = (r2 * D[8][2])
				r2 = r6
			else
				r2 = 0
			end
			K[30] = r2
			if r9 then
				r2 = (r19 * D[9][3])
				r20 = r2
			end
			r2 = fma(0, r18, r22)
			K[22] = r20
			if r9 then
				r20 = (r19 * D[10][3])
				r19 = r20
			else
				r19 = 0
			end
			r20 = fma(0, r16, r21)
			K[21] = r19
			if r5 then
				r19 = (r14 * D[9][1])
				r14 = r19
			else
				r14 = 0
			end
			K[29] = r14
			if (not r5) then
				K[9] = 0
			end
			if (not r5) then
				K[29] = 0
			end
			if (not r5) then
				K[12] = 0
			end
			if (not r17) then
				K[17] = 0
			end
			if (not r17) then
				K[24] = 0
			end
			if (not r17) then
				K[30] = 0
			end
			if (not r9) then
				K[21] = 0
			end
			if (not r9) then
				K[22] = 0
			end
			if (not r9) then
				K[23] = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r17 = A.RandomAttr[3]
			r5 = (r4 + r9)
			r14 = (r9 + r17)
			r19 = (r4 + r17)
			r16 = fma(r5, 0.5, (-0.5))
			r5 = fma(r14, 0.5, (-0.5))
			r14 = fma(r19, 0.5, (-0.5))
			r19 = (r4 * 2.0)
			r21 = floor(r19)
			r19 = (r21 < 0.0)
			r22 = (r19 and 1.0 or 0.0)
			r19 = (r21 > 0.0)
			r21 = (r19 and 1.0 or 0.0)
			r19 = (r9 * 2.0)
			r18 = (r3 + 0)
			r6 = floor(r19)
			r19 = (r17 * 2.0)
			r12 = (r3 + (-0.15000000596046448))
			r10 = floor(r19)
			r19 = fma(r18, (-4.1333332008785728), 2)
			r7 = fma(r18, 0, 1.0099999904632568)
			r13 = fma(r18, (-4.1333332008785728), 2)
			r18 = (r3 + (-0.51999998092651367))
			r15 = fma((-2.7894735686336514), r12, 1.3799999952316284)
			r11 = fma(0, r12, 1.0099999904632568)
			r23 = fma((-2.7894735686336514), r12, 1.3799999952316284)
			r12 = fma((-1.3529409805383843), r18, 0.47999998927116394)
			r24 = fma(0, r18, 1.0099999904632568)
			r25 = fma((-1.3529409805383843), r18, 0.47999998927116394)
			r18 = (r6 < 0.0)
			r26 = (r18 and 1.0 or 0.0)
			r18 = (0.0 - r22)
			r22 = (r18 + r21)
			r18 = (r6 > 0.0)
			r6 = (r18 and 1.0 or 0.0)
			r18 = (r3 + (-0.86000001430511475))
			r21 = (r10 < 0.0)
			r27 = (r21 and 1.0 or 0.0)
			r21 = (r16 * 0)
			r16 = (r10 > 0.0)
			r10 = (r16 and 1.0 or 0.0)
			r16 = (r5 * 0)
			r5 = (r14 * 0)
			r14 = fma((-0.57142861704437564), r18, 0.079999998211860657)
			r28 = fma(0, r18, 1.0099999904632568)
			r29 = fma((-0.57142861704437564), r18, 0.079999998211860657)
			r18 = (0.0 - r26)
			r26 = (r18 + r6)
			r18 = (r22 * 0)
			r22 = (r3 >= 0)
			r6 = (r22 and 1.0 or 0.0)
			r22 = (r3 >= 0.15000000596046448)
			r30 = (r22 and 1.0 or 0.0)
			r22 = (0.0 - r27)
			r27 = (r22 + r10)
			r10 = fma(r21, 2.0, 0)
			r21 = fma(r16, 2.0, 0.2617993950843811)
			r16 = fma(r5, 2.0, 0)
			r5 = A.InitRotateAttr[1]
			r22 = A.InitRotateAttr[2]
			r31 = A.InitRotateAttr[3]
			r32 = fma(r6, (-2), 2)
			r33 = fma(r6, (-1.0099999904632568), 1.0099999904632568)
			r34 = fma(r6, (-2), 2)
			r35 = (0.0 - r30)
			r36 = fma(r6, r35, r6)
			r6 = (r3 + (-0.34000000357627869))
			r35 = fma(r13, r36, r34)
			r13 = (r3 >= 0.34000000357627869)
			r34 = (r13 and 1.0 or 0.0)
			r13 = fma(r19, r36, r32)
			r19 = (0.0 - r34)
			r32 = fma(r30, r19, r30)
			r30 = (r26 * 0)
			r26 = fma(r7, r36, r33)
			r7 = (r16 * r18)
			r36 = (r27 * 0)
			r27 = (r18 * r31)
			r18 = fma(r23, r32, r35)
			r23 = fma(r15, r32, r13)
			r13 = fma(r11, r32, r26)
			r26 = (r3 >= 0.51999998092651367)
			r11 = (r26 and 1.0 or 0.0)
			r26 = fma(r7, (-2.0), r16)
			r7 = fma((-2.0555560062697471), r6, 0.85000002384185791)
			r16 = fma(0, r6, 1.0099999904632568)
			r32 = fma((-2.0555560062697471), r6, 0.85000002384185791)
			r6 = (r3 + (-0.68999999761581421))
			r15 = (0.0 - r11)
			r35 = fma(r34, r15, r34)
			r15 = fma(r27, (-2.0), r31)
			r31 = (r10 * r30)
			r27 = fma((-0.99999991234611929), r6, 0.25)
			r34 = fma(0, r6, 1.0099999904632568)
			r33 = fma((-0.99999991234611929), r6, 0.25)
			r6 = fma(r7, r35, r23)
			r23 = fma(r16, r35, r13)
			r16 = fma(r32, r35, r18)
			r32 = fma(r31, (-2.0), r10)
			r10 = (r30 * r5)
			r30 = (r21 * r36)
			r31 = fma(r10, (-2.0), r5)
			r10 = (r36 * r22)
			r36 = (r17 + (-0.5))
			r17 = fma(r30, (-2.0), r21)
			r21 = fma(r10, (-2.0), r22)
			r22 = fma(r36, 0, r15)
			r36 = (r1 + D[2][4])
			r15 = A.LocalVecAttr[1]
			r10 = A.LocalVecAttr[2]
			r30 = A.LocalVecAttr[3]
			r5 = (r3 >= 0.68999999761581421)
			r18 = (r5 and 1.0 or 0.0)
			r5 = (r36 * r36)
			r35 = (0.0 - r18)
			r13 = fma(r11, r35, r11)
			r35 = (r5 * 0)
			r5 = fma(r12, r13, r6)
			r12 = fma(r24, r13, r23)
			r24 = fma(r25, r13, r16)
			r13 = (r4 + (-0.5))
			r4 = (r9 + (-0.5))
			r9 = (r35 * 0.5)
			r25 = (r9 * (-1))
			r9 = (r35 * 0.5)
			r16 = (r9 * 0)
			r9 = (r35 * 0.5)
			r35 = (r9 * 0)
			r9 = fma(r4, 0, r21)
			r4 = A.ScaleAttr[4]
			r21 = fma(r13, 0, r31)
			r13 = A.LocalPosAttr[1]
			r31 = A.LocalPosAttr[2]
			r23 = A.LocalPosAttr[3]
			r6 = (r3 >= 0.86000001430511475)
			r11 = (r6 and 1.0 or 0.0)
			r6 = fma(r26, r1, r22)
			r26 = fma(r36, r10, r25)
			r25 = fma(r17, r1, r9)
			r17 = (r3 >= 1)
			r3 = (r17 and 1.0 or 0.0)
			r17 = fma(r32, r1, r21)
			r21 = (0.0 - r11)
			r1 = fma(r18, r21, r18)
			r18 = fma(r36, r30, r16)
			r30 = fma(r34, r1, r12)
			r34 = fma(r33, r1, r24)
			r33 = fma(r27, r1, r5)
			r5 = fma(r36, r15, r35)
			r15 = fma(r26, r4, r31)
			r31 = (0.0 - r3)
			r26 = fma(r11, r31, r11)
			r11 = fma(r5, r4, r13)
			r5 = fma(r14, r26, r33)
			r14 = fma(r28, r26, r30)
			r28 = fma(r29, r26, r34)
			r26 = fma(r18, r4, r23)
			r4 = A.ScaleAttr[2]
			r23 = fma(r3, 0, r5)
			r5 = fma(r3, 1.0099999904632568, r14)
			r14 = fma(r3, 0, r28)
			r3 = A.ScaleAttr[3]
			r28 = (r8 * r23)
			r8 = cos(r6)
			r23 = (r5 * r4)
			r5 = sin(r6)
			r6 = sin(r17)
			r4 = (r11 * D[6][1])
			r18 = cos(r17)
			r17 = (r11 * D[4][1])
			r34 = cos(r25)
			r29 = (r11 * D[5][1])
			r11 = sin(r25)
			r25 = (r14 * r3)
			r14 = fma(r15, D[6][2], r4)
			r4 = fma(r15, D[4][2], r17)
			r17 = fma(r15, D[5][2], r29)
			K[25] = (r8 * r6)
			K[7] = (r8 * r18)
			K[27] = (r8 * r34)
			K[26] = (r8 * r11)
			r8 = (r6 * r34)
			r15 = (r18 * r34)
			r34 = (r6 * r11)
			r6 = (r18 * r11)
			r11 = (r2 * r28)
			r2 = fma(r26, D[6][3], r14)
			r14 = fma(r26, D[4][3], r4)
			r4 = fma(r26, D[5][3], r17)
			r17 = (r20 * r23)
			K[18] = fma(r5, r15, r34)
			K[28] = fma(r5, r34, r15)
			r15 = (0.0 - r6)
			K[19] = fma(r5, r8, r15)
			r15 = (0.0 - r8)
			K[20] = fma(r5, r6, r15)
			K[14] = (r25 * D[3][4])
			K[11] = (r11 * D[3][2])
			K[13] = (r17 * D[3][3])
			K[8] = (0.0 - r5)
			K[15] = (r14 + D[4][4])
			K[16] = (r4 + D[5][4])
			K[10] = (r2 + D[6][4])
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[14] * r7)
			r7 = (K[13] * r5)
			r5 = (K[11] * r8)
			r8 = (r7 * K[8])
			r9 = (r7 * K[7])
			r10 = fma(r5, K[27], r8)
			r8 = (r7 * K[25])
			r11 = fma(r5, K[18], r9)
			r9 = fma(K[26], r6, r10)
			r10 = fma(r5, K[19], r8)
			r8 = (0.0 * r7)
			r7 = fma(K[20], r6, r11)
			r11 = (0.0 + r9)
			r9 = fma(K[28], r6, r10)
			r10 = fma(0.0, r5, r8)
			r8 = (0.0 + r7)
			r7 = (r11 * K[12])
			r5 = (r11 * K[29])
			r12 = (0.0 + r9)
			r9 = fma(0.0, r6, r10)
			r6 = (r11 * K[9])
			r11 = fma(r8, K[30], r7)
			r7 = fma(r8, K[24], r5)
			r5 = (r9 + 1.0)
			r9 = fma(r12, K[23], r11)
			r11 = fma(r8, K[17], r6)
			r8 = fma(r12, K[22], r7)
			r7 = fma(K[15], r5, r9)
			r9 = fma(r12, K[21], r11)
			r12 = fma(K[16], r5, r8)
			r8 = fma(K[10], r5, r9)
			r5 = (r7 * W[11][1])
			r9 = (r7 * W[10][1])
			r11 = (r7 * W[8][1])
			r6 = (r7 * W[9][1])
			r7 = fma(r12, W[11][2], r5)
			r5 = fma(r12, W[10][2], r9)
			r9 = fma(r12, W[8][2], r11)
			r11 = fma(r12, W[9][2], r6)
			r6 = fma(r8, W[11][3], r7)
			r7 = fma(r8, W[10][3], r5)
			r5 = fma(r8, W[8][3], r9)
			r9 = fma(r8, W[9][3], r11)
			r11 = (r6 + W[11][4])
			r6 = (r7 + W[10][4])
			r7 = (r5 + W[8][4])
			r5 = (r9 + W[9][4])
			r2 = r7
			r4 = r5
			r1 = r6
			r3 = r11
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

