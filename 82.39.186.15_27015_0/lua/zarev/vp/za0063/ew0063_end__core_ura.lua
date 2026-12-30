-- oink.industries
-- lua source: lua/zarev/vp/za0063/ew0063_end__core_ura.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41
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
			r5 = (r1 + 0)
			r6 = (D[9][1] * D[9][1])
			r7 = fma(D[9][2], D[9][2], r6)
			r6 = (r4 * 0)
			r8 = (r4 * 0)
			r9 = fma(D[9][3], D[9][3], r7)
			r7 = mn(0.0, r4)
			r10 = fma(0.10000000000000001, r2, r6)
			r6 = (D[8][1] * D[8][1])
			r2 = fma(r5, 0.050000000000000003, r8)
			r5 = (r7 + (-0.0))
			r7 = clamp(r5, 0.0, 1.0)
			r5 = fma(D[8][2], D[8][2], r6)
			r6 = (r2 * 6.28318548)
			r8 = (D[10][1] * D[10][1])
			r11 = fma(D[10][2], D[10][2], r8)
			r8 = (r10 * 6.28318548)
			r12 = sqrt(r9)
			r13 = fma(D[10][3], D[10][3], r11)
			r11 = floor(r10)
			r14 = fma(D[8][3], D[8][3], r5)
			r5 = floor(r2)
			r15 = sqrt(r14)
			r16 = cos(r6)
			r6 = cos(r8)
			r8 = (r12 > 0.0)
			r12 = sqrt(r13)
			r17 = (0.0 - r11)
			r11 = (r10 + r17)
			r17 = A.ScaleAttr[1]
			r10 = (0.0 - r5)
			r5 = (r2 + r10)
			r2 = (r15 > 0.0)
			r15 = r9
			r10 = r14
			r18 = r13
			if r8 then
				r19 = rsq(r9)
				r15 = r19
			end
			r19 = (r12 > 0.0)
			r12 = fma(r11, (-0.20000000298023224), 1.0)
			r9 = (r11 >= 0.5)
			r11 = (r9 and 1.0 or 0.0)
			if r2 then
				r9 = rsq(r14)
				r10 = r9
			end
			r9 = fma(r6, 0.5, 0.5)
			if r19 then
				r6 = rsq(r13)
				r18 = r6
			end
			r6 = fma(r16, 0.5, 0.5)
			r16 = (r5 >= 0.5)
			r13 = (r16 and 1.0 or 0.0)
			r16 = fma(r5, 0, 1.0)
			r5 = fma(r11, (-0.20000000298023224), 0.20000000298023224)
			r11 = abs(r12)
			r12 = (r11 + (-0.0))
			r11 = fma(r9, (-0.20000000298023224), 1.0)
			r9 = fma(r6, 0, 1.0)
			r6 = fma(r13, 0, 0)
			r13 = (r7 + r17)
			r7 = (0.0 - r5)
			r5 = (r7 + 1.0)
			if r2 then
				r7 = (r10 * D[8][1])
				r17 = r7
			else
				r17 = 0
			end
			r7 = (r11 * 1)
			r11 = (1 * r9)
			r9 = abs(r16)
			r16 = (r9 + (-0.0))
			r9 = (0.0 - r6)
			r6 = (r9 + 1.0)
			r9 = abs(r5)
			r5 = (r9 + (-0.0))
			K[12] = r17
			if r2 then
				r17 = (r10 * D[9][1])
				r9 = r17
			else
				r9 = 0
			end
			r17 = fma(0, r12, r7)
			K[20] = r9
			if r2 then
				r9 = (r10 * D[10][1])
				r10 = r9
			else
				r10 = 1
			end
			r9 = fma(0, r16, r11)
			r16 = abs(r6)
			r6 = (r16 + (-0.0))
			K[23] = r10
			if r8 then
				r10 = (r15 * D[8][2])
				r16 = r10
			else
				r16 = 0
			end
			K[17] = r16
			if r8 then
				r16 = (r15 * D[9][2])
				r10 = r16
			else
				r10 = 0
			end
			r16 = fma(0, r5, r17)
			K[9] = r10
			if r8 then
				r10 = (r15 * D[10][2])
				K[8] = r10
			else
				K[8] = 0
			end
			if r19 then
				r10 = (r18 * D[8][3])
				r15 = r10
			else
				r15 = 0
			end
			r10 = fma(0, r6, r9)
			K[22] = r15
			if r19 then
				r15 = (r18 * D[9][3])
				r6 = r15
			else
				r6 = 0
			end
			K[15] = r6
			if r19 then
				r6 = (r18 * D[10][3])
				r18 = r6
			else
				r18 = 0
			end
			K[26] = r18
			if (not r2) then
				K[23] = 0
			end
			if (not r2) then
				K[20] = 0
			end
			if (not r2) then
				K[12] = 0
			end
			if (not r8) then
				K[9] = 0
			end
			if (not r8) then
				K[17] = 0
			end
			if (not r19) then
				K[26] = 0
			end
			if (not r19) then
				K[15] = 0
			end
			if (not r19) then
				K[22] = 0
			end
			r19 = (1.0 / r3)
			r3 = (r1 * r19)
			r19 = A.RandomAttr[2]
			r8 = A.RandomAttr[3]
			r2 = (r4 + r19)
			r18 = (r4 + r8)
			r6 = fma(r2, 0.5, (-0.5))
			r2 = (r19 + r8)
			r15 = fma(r2, 0.5, (-0.5))
			r2 = fma(r18, 0.5, (-0.5))
			r18 = (r4 * 2.0)
			r9 = floor(r18)
			r18 = (r9 < 0.0)
			r17 = (r18 and 1.0 or 0.0)
			r18 = (r9 > 0.0)
			r9 = (r18 and 1.0 or 0.0)
			r18 = (r19 * 2.0)
			r5 = floor(r18)
			r18 = (r3 + (-0.15000000596046448))
			r11 = (r3 + 0)
			r12 = (0.0 - r17)
			r17 = (r12 + r9)
			r12 = (r8 * 2.0)
			r9 = (r3 + (-0.68999999761581421))
			r7 = floor(r12)
			r12 = fma((-2.7894735686336514), r18, 1.3799999952316284)
			r14 = fma(0, r18, 1.0099999904632568)
			r20 = fma((-2.7894735686336514), r18, 1.3799999952316284)
			r18 = (r3 + (-0.51999998092651367))
			r21 = fma(r11, (-4.1333332008785728), 2)
			r22 = fma(r11, 0, 1.0099999904632568)
			r23 = fma(r11, (-4.1333332008785728), 2)
			r11 = (r3 + (-0.34000000357627869))
			r24 = fma((-1.3529409805383843), r18, 0.47999998927116394)
			r25 = fma(0, r18, 1.0099999904632568)
			r26 = fma((-1.3529409805383843), r18, 0.47999998927116394)
			r18 = fma((-2.0555560062697471), r11, 0.85000002384185791)
			r27 = (r5 < 0.0)
			r28 = (r27 and 1.0 or 0.0)
			r27 = fma(0, r11, 1.0099999904632568)
			r29 = (r5 > 0.0)
			r5 = (r29 and 1.0 or 0.0)
			r29 = fma((-2.0555560062697471), r11, 0.85000002384185791)
			r11 = fma((-0.99999991234611929), r9, 0.25)
			r30 = (r3 + (-0.86000001430511475))
			r31 = (r7 < 0.0)
			r32 = (r31 and 1.0 or 0.0)
			r31 = (0.0 - r28)
			r28 = (r31 + r5)
			r5 = fma((-0.99999991234611929), r9, 0.25)
			r31 = (r7 > 0.0)
			r7 = (r31 and 1.0 or 0.0)
			r31 = fma((-0.57142861704437564), r30, 0.079999998211860657)
			r33 = fma(0, r30, 1.0099999904632568)
			r34 = fma((-0.57142861704437564), r30, 0.079999998211860657)
			r30 = (r3 >= 0)
			r35 = (r30 and 1.0 or 0.0)
			r30 = fma(0, r9, 1.0099999904632568)
			r9 = (r3 >= 0.15000000596046448)
			r36 = (r9 and 1.0 or 0.0)
			r9 = (0.0 - r32)
			r32 = (r9 + r7)
			r7 = (r17 * 0)
			r17 = (r15 * 0)
			r15 = fma(r35, (-2), 2)
			r9 = (0.0 - r36)
			r37 = fma(r35, r9, r35)
			r9 = fma(r35, (-1.0099999904632568), 1.0099999904632568)
			r38 = (r6 * 0)
			r6 = (r2 * 0)
			r2 = A.InitRotateAttr[1]
			r39 = A.InitRotateAttr[2]
			r40 = A.InitRotateAttr[3]
			r41 = fma(r17, 2.0, 0.2617993950843811)
			r17 = fma(r35, (-2), 2)
			r35 = fma(r21, r37, r15)
			r15 = fma(r38, 2.0, 0)
			r38 = (r3 >= 0.34000000357627869)
			r21 = (r38 and 1.0 or 0.0)
			r38 = fma(r6, 2.0, 0)
			r6 = fma(r22, r37, r9)
			r22 = fma(r23, r37, r17)
			r23 = (r28 * 0)
			r28 = (0.0 - r21)
			r37 = fma(r36, r28, r36)
			r36 = (r32 * 0)
			r32 = fma(r14, r37, r6)
			r14 = (r38 * r7)
			r6 = fma(r20, r37, r22)
			r22 = (r3 >= 0.51999998092651367)
			r20 = (r22 and 1.0 or 0.0)
			r22 = fma(r12, r37, r35)
			r37 = fma(r14, (-2.0), r38)
			r14 = (r7 * r40)
			r7 = (0.0 - r20)
			r38 = fma(r21, r7, r21)
			r21 = (r41 * r36)
			r7 = fma(r14, (-2.0), r40)
			r40 = (r15 * r23)
			r14 = fma(r18, r38, r22)
			r18 = fma(r27, r38, r32)
			r32 = fma(r21, (-2.0), r41)
			r41 = fma(r40, (-2.0), r15)
			r15 = (r23 * r2)
			r23 = (r36 * r39)
			r36 = fma(r29, r38, r6)
			r6 = (r8 + (-0.5))
			r8 = fma(r15, (-2.0), r2)
			r2 = (r1 + D[2][4])
			r15 = fma(r23, (-2.0), r39)
			r23 = A.LocalVecAttr[1]
			r39 = A.LocalVecAttr[2]
			r29 = A.LocalVecAttr[3]
			r38 = (r3 >= 0.68999999761581421)
			r40 = (r38 and 1.0 or 0.0)
			r38 = fma(r6, 0, r7)
			r6 = (r2 * r2)
			r7 = (0.0 - r40)
			r21 = fma(r20, r7, r20)
			r20 = (r6 * 0)
			r6 = fma(r24, r21, r14)
			r24 = fma(r25, r21, r18)
			r25 = fma(r26, r21, r36)
			r21 = (r20 * 0.5)
			r26 = (r21 * (-1))
			r21 = (r20 * 0.5)
			r36 = (r21 * 0)
			r21 = (r20 * 0.5)
			r20 = (r21 * 0)
			r21 = (r3 >= 0.86000001430511475)
			r18 = (r21 and 1.0 or 0.0)
			r21 = (r4 + (-0.5))
			r4 = A.ScaleAttr[4]
			r14 = A.LocalPosAttr[1]
			r7 = A.LocalPosAttr[2]
			r27 = A.LocalPosAttr[3]
			r22 = (0.0 - r18)
			r35 = fma(r40, r22, r40)
			r40 = fma(r21, 0, r8)
			r21 = fma(r2, r23, r20)
			r23 = A.ScaleAttr[2]
			r20 = fma(r5, r35, r6)
			r5 = fma(r2, r39, r26)
			r26 = A.ScaleAttr[3]
			r39 = (r3 >= 1)
			r3 = (r39 and 1.0 or 0.0)
			r39 = fma(r2, r29, r36)
			r36 = fma(r30, r35, r24)
			r30 = (0.0 - r3)
			r24 = fma(r18, r30, r18)
			r18 = fma(r11, r35, r25)
			r11 = (r19 + (-0.5))
			r19 = fma(r37, r1, r38)
			r38 = fma(r33, r24, r36)
			r33 = fma(r31, r24, r20)
			r31 = fma(r34, r24, r18)
			r34 = fma(r21, r4, r14)
			r21 = fma(r11, 0, r15)
			r15 = fma(r5, r4, r7)
			r7 = fma(r3, 1.0099999904632568, r38)
			r38 = fma(r3, 0, r33)
			r33 = fma(r3, 0, r31)
			r3 = (r34 * D[6][1])
			r31 = (r34 * D[4][1])
			r5 = (r34 * D[5][1])
			r34 = fma(r32, r1, r21)
			r32 = fma(r41, r1, r40)
			r40 = (r7 * r23)
			r23 = (r33 * r26)
			r26 = fma(r15, D[6][2], r3)
			r3 = (r13 * r38)
			r38 = fma(r15, D[5][2], r5)
			r5 = (r10 * r40)
			r10 = cos(r19)
			r40 = (r16 * r3)
			r3 = sin(r32)
			r16 = cos(r32)
			r32 = fma(r39, r4, r27)
			r4 = cos(r34)
			K[21] = (r5 * D[3][3])
			r5 = sin(r34)
			r34 = fma(r15, D[4][2], r31)
			r31 = sin(r19)
			K[19] = (r40 * D[3][2])
			r40 = fma(r32, D[6][3], r26)
			r26 = fma(r32, D[4][3], r34)
			K[27] = (r10 * r3)
			r34 = fma(r32, D[5][3], r38)
			K[24] = (r40 + D[6][4])
			r40 = (r3 * r4)
			r38 = (r3 * r5)
			r3 = (r16 * r4)
			K[16] = (r10 * r16)
			K[13] = (r10 * r4)
			r4 = (r16 * r5)
			K[30] = (r10 * r5)
			K[14] = (r23 * D[3][4])
			K[11] = (0.0 - r31)
			r23 = (0.0 - r4)
			K[10] = fma(r31, r40, r23)
			r23 = (0.0 - r40)
			K[28] = fma(r31, r4, r23)
			K[7] = fma(r31, r3, r38)
			K[29] = fma(r31, r38, r3)
			K[18] = (r26 + D[4][4])
			K[25] = (r34 + D[5][4])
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
			r6 = (K[21] * r5)
			r5 = (K[19] * r8)
			r8 = (r6 * K[11])
			r9 = (r6 * K[16])
			r10 = (K[14] * r7)
			r7 = fma(r5, K[13], r8)
			r8 = (r6 * K[27])
			r11 = (0.0 * r6)
			r6 = fma(r5, K[7], r9)
			r9 = fma(K[30], r10, r7)
			r7 = fma(r5, K[10], r8)
			r8 = fma(0.0, r5, r11)
			r11 = fma(K[28], r10, r6)
			r6 = (0.0 + r9)
			r9 = fma(K[29], r10, r7)
			r7 = (0.0 + r11)
			r11 = (r6 * K[12])
			r5 = (r6 * K[20])
			r12 = (r6 * K[23])
			r6 = fma(0.0, r10, r8)
			r8 = fma(r7, K[17], r11)
			r11 = (0.0 + r9)
			r9 = fma(r7, K[9], r5)
			r5 = fma(r7, K[8], r12)
			r12 = fma(r11, K[22], r8)
			r8 = (r6 + 1.0)
			r6 = fma(r11, K[15], r9)
			r9 = fma(r11, K[26], r5)
			r11 = fma(K[18], r8, r12)
			r12 = fma(K[25], r8, r6)
			r6 = fma(K[24], r8, r9)
			r8 = (r11 * W[10][1])
			r9 = (r11 * W[8][1])
			r5 = (r11 * W[11][1])
			r7 = (r11 * W[9][1])
			r11 = fma(r12, W[10][2], r8)
			r8 = fma(r12, W[8][2], r9)
			r9 = fma(r12, W[11][2], r5)
			r5 = fma(r12, W[9][2], r7)
			r7 = fma(r6, W[10][3], r11)
			r11 = fma(r6, W[8][3], r8)
			r8 = fma(r6, W[11][3], r9)
			r9 = fma(r6, W[9][3], r5)
			r6 = (r7 + W[10][4])
			r7 = (r11 + W[8][4])
			r11 = (r8 + W[11][4])
			r8 = (r9 + W[9][4])
			r2 = r7
			r4 = r8
			r1 = r6
			r3 = r11
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

