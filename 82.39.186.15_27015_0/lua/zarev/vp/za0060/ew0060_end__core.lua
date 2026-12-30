-- oink.industries
-- lua source: lua/zarev/vp/za0060/ew0060_end__core.lua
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
			K[11] = r7
			if (not r2) then
				r5 = 0
			end
			K[9] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[29] = r6
			else
				K[29] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[24] = r6
			else
				K[24] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[23] = r6
			else
				K[23] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[30] = r6
			else
				K[30] = 0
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
				K[18] = r9
			else
				K[18] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[11] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[9] = r11
			end
			if (not r2) then
				K[20] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r4 + r2)
			r7 = (r2 + r11)
			r10 = (r4 + r11)
			r12 = fma(r5, 0.5, (-0.5))
			r5 = fma(r7, 0.5, (-0.5))
			r7 = fma(r10, 0.5, (-0.5))
			r10 = (r4 * 2.0)
			r9 = (r3 + 0)
			r6 = floor(r10)
			r10 = (r3 + (-0.34000000357627869))
			r13 = (r2 * 2.0)
			r14 = fma(r9, (-4.1333332008785728), 2)
			r15 = fma(r9, 0, 1.0099999904632568)
			r16 = fma(r9, (-4.1333332008785728), 2)
			r9 = floor(r13)
			r13 = (r3 + (-0.51999998092651367))
			r17 = fma((-2.0555560062697471), r10, 0.85000002384185791)
			r18 = fma(0, r10, 1.0099999904632568)
			r19 = fma((-2.0555560062697471), r10, 0.85000002384185791)
			r10 = (r11 * 2.0)
			r20 = floor(r10)
			r10 = (r6 < 0.0)
			r21 = (r10 and 1.0 or 0.0)
			r10 = fma((-1.3529409805383843), r13, 0.47999998927116394)
			r22 = (r6 > 0.0)
			r6 = (r22 and 1.0 or 0.0)
			r22 = fma(0, r13, 1.0099999904632568)
			r23 = fma((-1.3529409805383843), r13, 0.47999998927116394)
			r13 = (r12 * 0)
			r12 = (r9 < 0.0)
			r24 = (r12 and 1.0 or 0.0)
			r12 = (0.0 - r21)
			r21 = (r12 + r6)
			r6 = (r3 + (-0.15000000596046448))
			r12 = (r9 > 0.0)
			r9 = (r12 and 1.0 or 0.0)
			r12 = (r3 + (-0.68999999761581421))
			r25 = (r20 < 0.0)
			r26 = (r25 and 1.0 or 0.0)
			r25 = (r20 > 0.0)
			r20 = (r25 and 1.0 or 0.0)
			r25 = fma((-2.7894735686336514), r6, 1.3799999952316284)
			r27 = fma(0, r6, 1.0099999904632568)
			r28 = (r3 >= 0)
			r29 = (r28 and 1.0 or 0.0)
			r28 = fma((-2.7894735686336514), r6, 1.3799999952316284)
			r6 = (r3 + (-0.86000001430511475))
			r30 = (0.0 - r26)
			r26 = (r30 + r20)
			r20 = (0.0 - r24)
			r24 = (r20 + r9)
			r20 = fma((-0.99999991234611929), r12, 0.25)
			r9 = fma(r29, (-2), 2)
			r30 = fma(0, r12, 1.0099999904632568)
			r31 = fma((-0.99999991234611929), r12, 0.25)
			r12 = (r5 * 0)
			r5 = fma((-0.57142861704437564), r6, 0.079999998211860657)
			r32 = fma(0, r6, 1.0099999904632568)
			r33 = fma((-0.57142861704437564), r6, 0.079999998211860657)
			r6 = (r7 * 0)
			r7 = (r3 >= 0.15000000596046448)
			r34 = (r7 and 1.0 or 0.0)
			r7 = fma(r13, 2.0, 0)
			r13 = fma(r12, 2.0, 0.087266460061073303)
			r12 = fma(r29, (-2), 2)
			r35 = fma(r29, (-1.0099999904632568), 1.0099999904632568)
			r36 = fma(r6, 2.0, 0)
			r6 = (0.0 - r34)
			r37 = fma(r29, r6, r29)
			r29 = (r26 * 0)
			r26 = (r3 >= 0.34000000357627869)
			r6 = (r26 and 1.0 or 0.0)
			r26 = fma(r14, r37, r12)
			r14 = fma(r15, r37, r35)
			r15 = A.InitRotateAttr[1]
			r35 = A.InitRotateAttr[2]
			r12 = A.InitRotateAttr[3]
			r38 = (0.0 - r6)
			r39 = fma(r34, r38, r34)
			r34 = (r3 >= 0.51999998092651367)
			r38 = (r34 and 1.0 or 0.0)
			r34 = fma(r16, r37, r9)
			r9 = A.ScaleAttr[4]
			r16 = (r24 * 0)
			r24 = fma(r25, r39, r26)
			r25 = (0.0 - r38)
			r26 = fma(r6, r25, r6)
			r25 = fma(r27, r39, r14)
			r27 = fma(r28, r39, r34)
			r28 = (r13 * r29)
			r39 = fma(r17, r26, r24)
			r24 = (r7 * r16)
			r17 = (r21 * 0)
			r21 = fma(r18, r26, r25)
			r25 = fma(r19, r26, r27)
			r19 = fma(r28, (-2.0), r13)
			r28 = A.LocalPosAttr[1]
			r13 = A.LocalPosAttr[2]
			r26 = A.LocalPosAttr[3]
			r27 = fma(r24, (-2.0), r7)
			r24 = A.LocalVecAttr[1]
			r7 = A.LocalVecAttr[2]
			r18 = A.LocalVecAttr[3]
			r34 = (r1 + D[2][4])
			r14 = (r3 >= 0.68999999761581421)
			r6 = (r14 and 1.0 or 0.0)
			r14 = (r36 * r17)
			r37 = (r16 * r15)
			r16 = (r17 * r12)
			r17 = (r29 * r35)
			r29 = (r34 * r34)
			r40 = (0.0 - r6)
			r41 = fma(r38, r40, r38)
			r40 = fma(r14, (-2.0), r36)
			r14 = fma(r37, (-2.0), r15)
			r37 = fma(r16, (-2.0), r12)
			r16 = (r3 >= 0.86000001430511475)
			r12 = (r16 and 1.0 or 0.0)
			r16 = (r29 * 0)
			r29 = fma(r17, (-2.0), r35)
			r17 = fma(r10, r41, r39)
			r39 = fma(r22, r41, r21)
			r21 = fma(r23, r41, r25)
			r25 = (r4 + (-0.5))
			r4 = (0.0 - r12)
			r41 = fma(r6, r4, r6)
			r6 = (r11 + (-0.5))
			r11 = (r2 + (-0.5))
			r2 = (r16 * 0.5)
			r4 = (r2 * (-1))
			r2 = (r16 * 0.5)
			r23 = (r2 * 0)
			r2 = (r16 * 0.5)
			r16 = (r2 * 0)
			r2 = (r3 >= 1)
			r3 = (r2 and 1.0 or 0.0)
			r2 = fma(r25, 0, r14)
			r25 = fma(r11, 0, r29)
			r11 = A.ScaleAttr[2]
			r29 = fma(r6, 0, r37)
			r6 = fma(r30, r41, r39)
			r39 = fma(r20, r41, r17)
			r20 = (0.0 - r3)
			r17 = fma(r12, r20, r12)
			r20 = A.ScaleAttr[3]
			r12 = fma(r31, r41, r21)
			r41 = fma(r34, r24, r16)
			r24 = fma(r40, r1, r29)
			r40 = fma(r27, r1, r2)
			r27 = fma(r19, r1, r25)
			r19 = fma(r32, r17, r6)
			r32 = fma(r5, r17, r39)
			r5 = fma(r33, r17, r12)
			r33 = fma(r41, r9, r28)
			r28 = fma(r34, r7, r4)
			r4 = fma(r3, 1.0099999904632568, r19)
			r19 = cos(r24)
			r7 = fma(r3, 0, r32)
			r32 = fma(r34, r18, r23)
			r34 = sin(r40)
			r18 = fma(r3, 0, r5)
			r5 = cos(r40)
			r40 = fma(r28, r9, r13)
			r13 = sin(r27)
			r28 = (r33 * D[6][1])
			r3 = cos(r27)
			r27 = (r4 * r11)
			r4 = (r33 * D[4][1])
			r11 = (r33 * D[5][1])
			r33 = (r8 * r7)
			r8 = (r18 * r20)
			r18 = sin(r24)
			r24 = fma(r40, D[6][2], r28)
			K[19] = (r27 * D[3][3])
			r27 = fma(r40, D[4][2], r4)
			r4 = fma(r40, D[5][2], r11)
			K[22] = (r33 * D[3][2])
			K[26] = (r19 * r34)
			r33 = (r34 * r13)
			K[21] = (r19 * r13)
			r11 = (r34 * r3)
			r34 = (r13 * r5)
			r13 = (r5 * r3)
			r40 = fma(r32, r9, r26)
			K[7] = (r19 * r5)
			K[28] = (r8 * D[3][4])
			K[25] = (r19 * r3)
			K[8] = (0.0 - r18)
			r3 = (0.0 - r34)
			K[12] = fma(r18, r11, r3)
			r3 = (0.0 - r11)
			K[14] = fma(r18, r34, r3)
			K[13] = fma(r18, r13, r33)
			K[15] = fma(r18, r33, r13)
			r13 = fma(r40, D[6][3], r24)
			r24 = fma(r40, D[4][3], r27)
			r27 = fma(r40, D[5][3], r4)
			K[10] = (r24 + D[4][4])
			K[17] = (r27 + D[5][4])
			K[16] = (r13 + D[6][4])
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[19] * r5)
			r5 = (K[22] * r8)
			r8 = (r6 * K[8])
			r9 = (K[28] * r7)
			r7 = (r6 * K[7])
			r10 = fma(r5, K[25], r8)
			r8 = (r6 * K[26])
			r11 = fma(r5, K[13], r7)
			r7 = fma(K[21], r9, r10)
			r10 = (0.0 * r6)
			r6 = fma(r5, K[12], r8)
			r8 = fma(K[14], r9, r11)
			r11 = (0.0 + r7)
			r7 = fma(0.0, r5, r10)
			r10 = fma(K[15], r9, r6)
			r6 = (0.0 + r8)
			r8 = (r11 * K[29])
			r5 = (r11 * K[24])
			r12 = fma(0.0, r9, r7)
			r7 = (0.0 + r10)
			r10 = fma(r6, K[23], r8)
			r8 = fma(r6, K[30], r5)
			r5 = (r11 * K[27])
			r11 = (r12 + 1.0)
			r12 = fma(r7, K[20], r10)
			r10 = fma(r7, K[18], r8)
			r8 = fma(r6, K[11], r5)
			r5 = fma(K[10], r11, r12)
			r12 = fma(K[17], r11, r10)
			r10 = fma(r7, K[9], r8)
			r8 = (r5 * W[11][1])
			r7 = (r5 * W[10][1])
			r6 = (r5 * W[8][1])
			r9 = (r5 * W[9][1])
			r5 = fma(K[16], r11, r10)
			r11 = fma(r12, W[11][2], r8)
			r8 = fma(r12, W[10][2], r7)
			r7 = fma(r12, W[8][2], r6)
			r6 = fma(r12, W[9][2], r9)
			r9 = fma(r5, W[11][3], r11)
			r11 = fma(r5, W[10][3], r8)
			r8 = fma(r5, W[8][3], r7)
			r7 = fma(r5, W[9][3], r6)
			r6 = (r9 + W[11][4])
			r9 = (r11 + W[10][4])
			r11 = (r8 + W[8][4])
			r8 = (r7 + W[9][4])
			r4 = r11
			r3 = r8
			r1 = r9
			r2 = r6
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

