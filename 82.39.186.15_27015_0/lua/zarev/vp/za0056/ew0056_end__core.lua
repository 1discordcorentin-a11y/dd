-- oink.industries
-- lua source: lua/zarev/vp/za0056/ew0056_end__core.lua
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
			r4 = A.RandomAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = mn(0.0, r4)
			r9 = sqrt(r6)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			r5 = D[10][3]
			if r11 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = r2
			if (not r11) then
				r13 = 0
			end
			K[8] = r13
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r11) then
				r5 = 0
			end
			K[30] = r5
			if (not r12) then
				r2 = 0
			end
			K[12] = r2
			if r9 then
				r5 = rsq(r10)
				r10 = r5
			else
				r10 = 0
			end
			r5 = r10
			if r11 then
				r10 = (r13 * D[8][1])
				K[30] = r10
			end
			if r11 then
				r10 = (r13 * D[9][1])
				K[17] = r10
			else
				K[17] = 0
			end
			if r12 then
				r10 = (r2 * D[8][2])
				r6 = r10
			else
				r6 = 0
			end
			K[27] = r6
			if r12 then
				r6 = (r2 * D[9][2])
				r10 = r6
			else
				r10 = 0
			end
			r6 = (r8 + r7)
			K[18] = r10
			if r11 then
				r11 = (r13 * D[10][1])
				K[8] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[12] = r11
			end
			if (not r12) then
				K[18] = 0
			end
			if (not r12) then
				K[27] = 0
			end
			if (not r9) then
				r5 = 0
			end
			K[26] = r5
			if r9 then
				r12 = (r5 * D[8][3])
				K[13] = r12
			else
				K[13] = 0
			end
			if r9 then
				r12 = (r5 * D[9][3])
				K[7] = r12
			else
				K[7] = 0
			end
			if r9 then
				r9 = (r5 * D[10][3])
				K[26] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r5 = A.RandomAttr[3]
			r12 = (r4 + r9)
			r11 = (r9 + r5)
			r2 = (r4 + r5)
			r13 = fma(r12, 0.5, (-0.5))
			r12 = fma(r11, 0.5, (-0.5))
			r11 = fma(r2, 0.5, (-0.5))
			r2 = (r4 * 2.0)
			r10 = floor(r2)
			r2 = (r3 + (-0.15000000596046448))
			r7 = (r3 + 0)
			r8 = (r10 < 0.0)
			r14 = (r8 and 1.0 or 0.0)
			r8 = fma((-2.7894735686336514), r2, 1.3799999952316284)
			r15 = fma(0, r2, 1.0099999904632568)
			r16 = fma((-2.7894735686336514), r2, 1.3799999952316284)
			r2 = (r10 > 0.0)
			r10 = (r2 and 1.0 or 0.0)
			r2 = (r9 * 2.0)
			r17 = fma(r7, (-4.1333332008785728), 2)
			r18 = floor(r2)
			r2 = fma(r7, 0, 1.0099999904632568)
			r19 = fma(r7, (-4.1333332008785728), 2)
			r7 = (0.0 - r14)
			r14 = (r7 + r10)
			r10 = (r5 * 2.0)
			r7 = (r3 + (-0.34000000357627869))
			r20 = floor(r10)
			r10 = fma((-2.0555560062697471), r7, 0.85000002384185791)
			r21 = (r18 < 0.0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = fma(0, r7, 1.0099999904632568)
			r23 = (r18 > 0.0)
			r18 = (r23 and 1.0 or 0.0)
			r23 = (r3 + (-0.68999999761581421))
			r24 = fma((-2.0555560062697471), r7, 0.85000002384185791)
			r7 = (r3 + (-0.51999998092651367))
			r25 = fma((-0.99999991234611929), r23, 0.25)
			r26 = fma(0, r23, 1.0099999904632568)
			r27 = fma((-0.99999991234611929), r23, 0.25)
			r23 = fma((-1.3529409805383843), r7, 0.47999998927116394)
			r28 = fma(0, r7, 1.0099999904632568)
			r29 = fma((-1.3529409805383843), r7, 0.47999998927116394)
			r7 = (r13 * 0)
			r13 = (r3 + (-0.86000001430511475))
			r30 = (r12 * 0)
			r12 = (r20 < 0.0)
			r31 = (r12 and 1.0 or 0.0)
			r12 = (r11 * 0)
			r11 = (r20 > 0.0)
			r20 = (r11 and 1.0 or 0.0)
			r11 = fma(r7, 2.0, 0)
			r7 = (0.0 - r22)
			r22 = (r7 + r18)
			r7 = fma((-0.57142861704437564), r13, 0.079999998211860657)
			r18 = fma(0, r13, 1.0099999904632568)
			r32 = fma((-0.57142861704437564), r13, 0.079999998211860657)
			r13 = (r3 >= 0)
			r33 = (r13 and 1.0 or 0.0)
			r13 = (0.0 - r31)
			r31 = (r13 + r20)
			r13 = (r3 >= 0.15000000596046448)
			r20 = (r13 and 1.0 or 0.0)
			r13 = fma(r30, 2.0, 0.087266460061073303)
			r30 = fma(r12, 2.0, 0)
			r12 = fma(r33, (-1.0099999904632568), 1.0099999904632568)
			r34 = fma(r33, (-2), 2)
			r35 = fma(r33, (-2), 2)
			r36 = (0.0 - r20)
			r37 = fma(r33, r36, r33)
			r33 = (r22 * 0)
			r22 = (r3 >= 0.34000000357627869)
			r36 = (r22 and 1.0 or 0.0)
			r22 = (r31 * 0)
			r31 = (r3 >= 0.51999998092651367)
			r38 = (r31 and 1.0 or 0.0)
			r31 = (r1 + D[2][4])
			r39 = fma(r17, r37, r35)
			r17 = fma(r2, r37, r12)
			r12 = fma(r19, r37, r34)
			r37 = (0.0 - r36)
			r34 = fma(r20, r37, r20)
			r37 = (r14 * 0)
			r14 = A.InitRotateAttr[1]
			r20 = A.InitRotateAttr[2]
			r19 = A.InitRotateAttr[3]
			r2 = (0.0 - r38)
			r35 = fma(r36, r2, r36)
			r36 = fma(r8, r34, r39)
			r8 = fma(r16, r34, r12)
			r16 = fma(r15, r34, r17)
			r34 = (r11 * r33)
			r17 = (r13 * r22)
			r15 = fma(r10, r35, r36)
			r36 = fma(r24, r35, r8)
			r24 = fma(r21, r35, r16)
			r16 = fma(r34, (-2.0), r11)
			r11 = fma(r17, (-2.0), r13)
			r13 = (r33 * r14)
			r33 = (r30 * r37)
			r17 = (r22 * r20)
			r22 = (r37 * r19)
			r37 = fma(r13, (-2.0), r14)
			r13 = fma(r33, (-2.0), r30)
			r33 = fma(r17, (-2.0), r20)
			r20 = fma(r22, (-2.0), r19)
			r19 = (r3 >= 0.68999999761581421)
			r22 = (r19 and 1.0 or 0.0)
			r19 = A.LocalVecAttr[1]
			r17 = A.LocalVecAttr[2]
			r30 = A.LocalVecAttr[3]
			r14 = (r31 * r31)
			r34 = (0.0 - r22)
			r35 = fma(r38, r34, r38)
			r34 = (r14 * 0)
			r14 = (r4 + (-0.5))
			r4 = fma(r23, r35, r15)
			r15 = fma(r28, r35, r24)
			r28 = fma(r29, r35, r36)
			r35 = (r9 + (-0.5))
			r9 = (r34 * 0.5)
			r29 = (r9 * (-1))
			r9 = (r34 * 0.5)
			r36 = (r9 * 0)
			r9 = (r34 * 0.5)
			r34 = (r9 * 0)
			r9 = fma(r35, 0, r33)
			r33 = A.ScaleAttr[4]
			r35 = (r3 >= 0.86000001430511475)
			r24 = (r35 and 1.0 or 0.0)
			r35 = fma(r14, 0, r37)
			r14 = A.LocalPosAttr[1]
			r37 = A.LocalPosAttr[2]
			r23 = A.LocalPosAttr[3]
			r38 = fma(r31, r17, r29)
			r17 = (r5 + (-0.5))
			r5 = fma(r11, r1, r9)
			r9 = (0.0 - r24)
			r11 = fma(r22, r9, r22)
			r9 = fma(r16, r1, r35)
			r35 = (r3 >= 1)
			r3 = (r35 and 1.0 or 0.0)
			r35 = fma(r17, 0, r20)
			r17 = fma(r25, r11, r4)
			r25 = fma(r27, r11, r28)
			r28 = (0.0 - r3)
			r27 = fma(r24, r28, r24)
			r24 = fma(r13, r1, r35)
			r35 = fma(r7, r27, r17)
			r7 = fma(r26, r11, r15)
			r11 = fma(r31, r19, r34)
			r19 = fma(r31, r30, r36)
			r30 = fma(r32, r27, r25)
			r32 = fma(r18, r27, r7)
			r7 = fma(r11, r33, r14)
			r11 = fma(r38, r33, r37)
			r37 = fma(r19, r33, r23)
			r19 = A.ScaleAttr[2]
			r33 = A.ScaleAttr[3]
			r23 = fma(r3, 0, r35)
			r35 = fma(r3, 1.0099999904632568, r32)
			r32 = fma(r3, 0, r30)
			r30 = (r6 * r23)
			r23 = (r35 * r19)
			r35 = cos(r24)
			r19 = (r32 * r33)
			r33 = sin(r24)
			r24 = sin(r5)
			r32 = (r7 * D[6][1])
			r6 = cos(r5)
			r5 = (r7 * D[4][1])
			r3 = cos(r9)
			r38 = (r7 * D[5][1])
			r7 = sin(r9)
			r9 = fma(r11, D[6][2], r32)
			r32 = fma(r11, D[4][2], r5)
			r5 = fma(r11, D[5][2], r38)
			K[28] = (r35 * r24)
			K[9] = (r35 * r6)
			K[10] = (r35 * r3)
			K[29] = (r35 * r7)
			r35 = (r24 * r3)
			r38 = (r24 * r7)
			r24 = (r7 * r6)
			r7 = (r3 * r6)
			r3 = fma(r37, D[6][3], r9)
			r9 = fma(r37, D[4][3], r32)
			r32 = fma(r37, D[5][3], r5)
			r37 = (0.0 - r35)
			K[22] = fma(r33, r24, r37)
			r37 = (0.0 - r24)
			K[25] = fma(r33, r35, r37)
			K[24] = fma(r33, r7, r38)
			K[19] = fma(r33, r38, r7)
			K[20] = (r30 * D[3][2])
			K[16] = (r19 * D[3][4])
			K[15] = (r23 * D[3][3])
			K[11] = (0.0 - r33)
			K[23] = (r9 + D[4][4])
			K[14] = (r32 + D[5][4])
			K[21] = (r3 + D[6][4])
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
			r6 = (K[20] * r8)
			r8 = (K[16] * r7)
			r7 = (K[15] * r5)
			r5 = (r7 * K[11])
			r9 = (r7 * K[29])
			r10 = (r7 * K[10])
			r11 = fma(r6, K[22], r9)
			r9 = (0.0 * r7)
			r7 = fma(K[19], r8, r11)
			r11 = fma(r6, K[9], r5)
			r5 = fma(r6, K[24], r10)
			r10 = fma(0.0, r6, r9)
			r9 = fma(K[28], r8, r11)
			r11 = fma(K[25], r8, r5)
			r5 = (0.0 + r9)
			r9 = (r5 * K[17])
			r6 = (0.0 + r11)
			r11 = (r5 * K[30])
			r12 = (r5 * K[8])
			r5 = fma(r6, K[18], r9)
			r9 = fma(r6, K[27], r11)
			r11 = fma(r6, K[12], r12)
			r12 = (0.0 + r7)
			r7 = fma(r12, K[13], r9)
			r9 = fma(r12, K[26], r11)
			r11 = fma(r12, K[7], r5)
			r5 = fma(0.0, r8, r10)
			r8 = (r5 + 1.0)
			r5 = fma(K[23], r8, r7)
			r7 = fma(K[14], r8, r11)
			r11 = (r5 * W[9][1])
			r10 = (r5 * W[11][1])
			r12 = (r5 * W[10][1])
			r6 = (r5 * W[8][1])
			r5 = fma(K[21], r8, r9)
			r8 = fma(r7, W[9][2], r11)
			r11 = fma(r7, W[11][2], r10)
			r10 = fma(r7, W[10][2], r12)
			r12 = fma(r7, W[8][2], r6)
			r6 = fma(r5, W[9][3], r8)
			r8 = fma(r5, W[11][3], r11)
			r11 = fma(r5, W[10][3], r10)
			r10 = fma(r5, W[8][3], r12)
			r5 = (r6 + W[9][4])
			r6 = (r8 + W[11][4])
			r8 = (r11 + W[10][4])
			r11 = (r10 + W[8][4])
			r2 = r11
			r3 = r5
			r1 = r8
			r4 = r6
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

