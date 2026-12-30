-- oink.industries
-- lua source: lua/zarev/vp/za0058/ew0058_end__main_ice.lua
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
			K[29] = r5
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
				K[22] = r10
			else
				K[22] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[17] = r10
			else
				K[17] = 0
			end
			if r12 then
				r10 = (r8 * D[8][2])
				r14 = r10
			else
				r14 = 0
			end
			K[12] = r14
			if r12 then
				r14 = (r8 * D[9][2])
				r10 = r14
			else
				r10 = 0
			end
			r14 = (r7 + r6)
			K[11] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[29] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[25] = r2
			if (not r12) then
				K[25] = 0
			end
			if (not r12) then
				K[11] = 0
			end
			if (not r12) then
				K[12] = 0
			end
			if (not r9) then
				r13 = 0
			end
			K[23] = r13
			if r9 then
				r12 = (r13 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[27] = r2
			if r9 then
				r2 = (r13 * D[9][3])
				K[7] = r2
			else
				K[7] = 0
			end
			if r9 then
				r2 = (r13 * D[10][3])
				K[23] = r2
			end
			if (not r9) then
				K[27] = 0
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
			r5 = (r3 + 0)
			r10 = floor(r11)
			r11 = (r3 + (-0.34000000357627869))
			r7 = (r9 * 2.0)
			r6 = fma(r5, (-4.1333332008785728), 2)
			r15 = fma(r5, 0, 1.0099999904632568)
			r16 = fma(r5, (-4.1333332008785728), 2)
			r5 = floor(r7)
			r7 = (r3 + (-0.51999998092651367))
			r17 = fma((-2.0555560062697471), r11, 0.85000002384185791)
			r18 = fma(0, r11, 1.0099999904632568)
			r19 = fma((-2.0555560062697471), r11, 0.85000002384185791)
			r11 = (r2 * 2.0)
			r20 = floor(r11)
			r11 = (r10 < 0.0)
			r21 = (r11 and 1.0 or 0.0)
			r11 = fma((-1.3529409805383843), r7, 0.47999998927116394)
			r22 = (r10 > 0.0)
			r10 = (r22 and 1.0 or 0.0)
			r22 = fma(0, r7, 1.0099999904632568)
			r23 = fma((-1.3529409805383843), r7, 0.47999998927116394)
			r7 = (r5 < 0.0)
			r24 = (r7 and 1.0 or 0.0)
			r7 = (0.0 - r21)
			r21 = (r7 + r10)
			r7 = (r3 + (-0.15000000596046448))
			r10 = (r5 > 0.0)
			r5 = (r10 and 1.0 or 0.0)
			r10 = (r3 + (-0.68999999761581421))
			r25 = (r20 < 0.0)
			r26 = (r25 and 1.0 or 0.0)
			r25 = (r8 * 0)
			r8 = (r20 > 0.0)
			r20 = (r8 and 1.0 or 0.0)
			r8 = fma((-2.7894735686336514), r7, 1.3799999952316284)
			r27 = fma(0, r7, 1.0099999904632568)
			r28 = (r3 >= 0)
			r29 = (r28 and 1.0 or 0.0)
			r28 = fma((-2.7894735686336514), r7, 1.3799999952316284)
			r7 = (r3 + (-0.86000001430511475))
			r30 = (0.0 - r26)
			r26 = (r30 + r20)
			r20 = (0.0 - r24)
			r24 = (r20 + r5)
			r20 = fma((-0.99999991234611929), r10, 0.25)
			r5 = fma(r29, (-2), 2)
			r30 = fma(0, r10, 1.0099999904632568)
			r31 = fma((-0.99999991234611929), r10, 0.25)
			r10 = (r13 * 0)
			r13 = fma((-0.57142861704437564), r7, 0.079999998211860657)
			r32 = fma(0, r7, 1.0099999904632568)
			r33 = fma((-0.57142861704437564), r7, 0.079999998211860657)
			r7 = (r12 * 0)
			r12 = (r3 >= 0.15000000596046448)
			r34 = (r12 and 1.0 or 0.0)
			r12 = fma(r29, (-1.0099999904632568), 1.0099999904632568)
			r35 = fma(r25, 2.0, 0)
			r25 = fma(r10, 2.0, 0.052359879016876221)
			r10 = fma(r29, (-2), 2)
			r36 = fma(r7, 2.0, 0)
			r7 = (0.0 - r34)
			r37 = fma(r29, r7, r29)
			r29 = (r3 >= 0.34000000357627869)
			r7 = (r29 and 1.0 or 0.0)
			r29 = (r26 * 0)
			r26 = fma(r6, r37, r10)
			r6 = A.InitRotateAttr[1]
			r10 = A.InitRotateAttr[2]
			r38 = A.InitRotateAttr[3]
			r39 = (0.0 - r7)
			r40 = fma(r34, r39, r34)
			r34 = fma(r15, r37, r12)
			r15 = (r3 >= 0.51999998092651367)
			r12 = (r15 and 1.0 or 0.0)
			r15 = fma(r16, r37, r5)
			r5 = A.ScaleAttr[4]
			r16 = (r24 * 0)
			r24 = fma(r8, r40, r26)
			r8 = fma(r27, r40, r34)
			r27 = (0.0 - r12)
			r34 = fma(r7, r27, r7)
			r27 = fma(r28, r40, r15)
			r28 = (r25 * r29)
			r40 = (r21 * 0)
			r21 = fma(r17, r34, r24)
			r24 = (r35 * r16)
			r17 = fma(r18, r34, r8)
			r8 = fma(r19, r34, r27)
			r19 = fma(r28, (-2.0), r25)
			r28 = A.LocalPosAttr[1]
			r25 = A.LocalPosAttr[2]
			r27 = A.LocalPosAttr[3]
			r34 = (r1 + D[2][4])
			r18 = fma(r24, (-2.0), r35)
			r24 = A.LocalVecAttr[1]
			r35 = A.LocalVecAttr[2]
			r15 = A.LocalVecAttr[3]
			r7 = (r3 >= 0.68999999761581421)
			r26 = (r7 and 1.0 or 0.0)
			r7 = (r36 * r40)
			r37 = (r16 * r6)
			r16 = (r40 * r38)
			r40 = (r29 * r10)
			r29 = (r34 * r34)
			r39 = (0.0 - r26)
			r41 = fma(r12, r39, r12)
			r39 = fma(r7, (-2.0), r36)
			r7 = fma(r37, (-2.0), r6)
			r37 = fma(r16, (-2.0), r38)
			r16 = (r3 >= 0.86000001430511475)
			r38 = (r16 and 1.0 or 0.0)
			r16 = (r29 * 0)
			r29 = fma(r40, (-2.0), r10)
			r10 = fma(r11, r41, r21)
			r21 = fma(r22, r41, r17)
			r17 = fma(r23, r41, r8)
			r8 = (r4 + (-0.5))
			r4 = (0.0 - r38)
			r41 = fma(r26, r4, r26)
			r26 = (r2 + (-0.5))
			r2 = (r9 + (-0.5))
			r9 = (r16 * 0.5)
			r4 = (r9 * (-1))
			r9 = (r16 * 0.5)
			r23 = (r9 * 0)
			r9 = (r16 * 0.5)
			r16 = (r9 * 0)
			r9 = fma(r34, r24, r16)
			r16 = A.ScaleAttr[2]
			r24 = (r3 >= 1)
			r3 = (r24 and 1.0 or 0.0)
			r24 = fma(r34, r35, r4)
			r35 = A.ScaleAttr[3]
			r4 = fma(r26, 0, r37)
			r26 = fma(r30, r41, r21)
			r21 = (0.0 - r3)
			r30 = fma(r38, r21, r38)
			r38 = fma(r31, r41, r17)
			r17 = fma(r8, 0, r7)
			r7 = fma(r20, r41, r10)
			r20 = fma(r2, 0, r29)
			r2 = fma(r9, r5, r28)
			r28 = fma(r32, r30, r26)
			r32 = fma(r33, r30, r38)
			r33 = fma(r39, r1, r4)
			r39 = fma(r13, r30, r7)
			r13 = fma(r18, r1, r17)
			r18 = fma(r19, r1, r20)
			r19 = fma(r3, 1.0099999904632568, r28)
			r28 = fma(r3, 0, r32)
			r32 = fma(r24, r5, r25)
			r25 = fma(r3, 0, r39)
			r39 = (r2 * D[4][1])
			r3 = (r2 * D[6][1])
			r24 = cos(r33)
			r1 = (r2 * D[5][1])
			r2 = sin(r13)
			r20 = cos(r13)
			r13 = (r19 * r16)
			r16 = sin(r18)
			r19 = fma(r34, r15, r23)
			r23 = cos(r18)
			r18 = (r28 * r35)
			r28 = fma(r32, D[4][2], r39)
			r39 = sin(r33)
			r33 = (r14 * r25)
			r14 = fma(r32, D[5][2], r1)
			K[18] = (r13 * D[3][3])
			r13 = fma(r19, r5, r27)
			r5 = fma(r32, D[6][2], r3)
			K[20] = (r18 * D[3][4])
			K[21] = (r33 * D[3][2])
			K[26] = (r24 * r2)
			r33 = (r2 * r16)
			r18 = (r2 * r23)
			K[30] = (r24 * r16)
			r2 = (r16 * r20)
			K[28] = (r24 * r20)
			r16 = (r20 * r23)
			K[8] = (r24 * r23)
			K[9] = (0.0 - r39)
			r23 = fma(r13, D[6][3], r5)
			r5 = fma(r13, D[4][3], r28)
			r28 = fma(r13, D[5][3], r14)
			K[10] = fma(r39, r16, r33)
			r13 = (0.0 - r2)
			K[14] = fma(r39, r18, r13)
			K[13] = fma(r39, r33, r16)
			r16 = (0.0 - r18)
			K[15] = fma(r39, r2, r16)
			K[24] = (r5 + D[4][4])
			K[16] = (r28 + D[5][4])
			K[19] = (r23 + D[6][4])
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
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[18] * r5)
			r5 = (K[21] * r8)
			r8 = (r6 * K[9])
			r9 = (K[20] * r7)
			r7 = (r6 * K[28])
			r10 = fma(r5, K[8], r8)
			r8 = (r6 * K[26])
			r11 = fma(r5, K[10], r7)
			r7 = fma(K[30], r9, r10)
			r10 = (0.0 * r6)
			r6 = fma(K[15], r9, r11)
			r11 = (0.0 + r7)
			r7 = fma(0.0, r5, r10)
			r10 = fma(r5, K[14], r8)
			r8 = (0.0 + r6)
			r6 = (r11 * K[22])
			r5 = (r11 * K[17])
			r12 = fma(0.0, r9, r7)
			r7 = fma(K[13], r9, r10)
			r9 = fma(r8, K[12], r6)
			r6 = fma(r8, K[11], r5)
			r5 = (r12 + 1.0)
			r12 = (0.0 + r7)
			r7 = (r11 * K[29])
			r11 = fma(r12, K[27], r9)
			r9 = fma(r8, K[25], r7)
			r7 = fma(r12, K[7], r6)
			r6 = fma(K[24], r5, r11)
			r11 = fma(r12, K[23], r9)
			r12 = fma(K[16], r5, r7)
			r7 = (r6 * W[9][1])
			r9 = (r6 * W[11][1])
			r8 = (r6 * W[10][1])
			r10 = (r6 * W[8][1])
			r6 = fma(K[19], r5, r11)
			r5 = fma(r12, W[9][2], r7)
			r7 = fma(r12, W[11][2], r9)
			r9 = fma(r12, W[10][2], r8)
			r8 = fma(r12, W[8][2], r10)
			r10 = fma(r6, W[9][3], r5)
			r5 = fma(r6, W[11][3], r7)
			r7 = fma(r6, W[10][3], r9)
			r9 = fma(r6, W[8][3], r8)
			r6 = (r10 + W[9][4])
			r10 = (r5 + W[11][4])
			r5 = (r7 + W[10][4])
			r7 = (r9 + W[8][4])
			r2 = r7
			r4 = r6
			r1 = r5
			r3 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

