-- oink.industries
-- lua source: lua/zarev/vp/za0056/ew0056_end__core_ura.lua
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
			r13 = r7
			if r11 then
				r14 = rsq(r2)
				r2 = r14
			else
				r2 = 0
			end
			r14 = r2
			if (not r11) then
				r14 = 0
			end
			K[26] = r14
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
			K[16] = r5
			if (not r12) then
				r2 = 0
			end
			K[22] = r2
			if r9 then
				r5 = rsq(r10)
				r10 = r5
			else
				r10 = 0
			end
			r5 = (r8 + r7)
			r7 = r10
			if r11 then
				r10 = (r14 * D[8][1])
				K[16] = r10
			end
			if r11 then
				r10 = (r14 * D[9][1])
				r13 = r10
			end
			K[30] = r13
			if r12 then
				r13 = (r2 * D[8][2])
				r10 = r13
			else
				r10 = 0
			end
			K[13] = r10
			if r12 then
				r10 = (r2 * D[9][2])
				K[23] = r10
			else
				K[23] = 0
			end
			if r11 then
				r10 = (r14 * D[10][1])
				K[26] = r10
			end
			if r12 then
				r10 = (r2 * D[10][2])
				K[22] = r10
			end
			if (not r11) then
				K[30] = 0
			end
			if (not r12) then
				K[13] = 0
			end
			if (not r9) then
				r7 = 0
			end
			K[14] = r7
			if r9 then
				r12 = (r7 * D[8][3])
				K[11] = r12
			else
				K[11] = 0
			end
			if r9 then
				r12 = (r7 * D[9][3])
				K[7] = r12
			else
				K[7] = 0
			end
			if r9 then
				r9 = (r7 * D[10][3])
				K[14] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r7 = A.RandomAttr[3]
			r12 = (r4 + r9)
			r11 = (r9 + r7)
			r10 = (r4 + r7)
			r2 = fma(r12, 0.5, (-0.5))
			r12 = fma(r11, 0.5, (-0.5))
			r11 = fma(r10, 0.5, (-0.5))
			r10 = (r4 * 2.0)
			r14 = floor(r10)
			r10 = (r14 < 0.0)
			r13 = (r10 and 1.0 or 0.0)
			r10 = (r3 + 0)
			r8 = (r14 > 0.0)
			r14 = (r8 and 1.0 or 0.0)
			r8 = (r3 + (-0.34000000357627869))
			r6 = fma(r10, (-4.1333332008785728), 2)
			r15 = fma(r10, 0, 1.0099999904632568)
			r16 = fma(r10, (-4.1333332008785728), 2)
			r10 = fma((-2.0555560062697471), r8, 0.85000002384185791)
			r17 = fma(0, r8, 1.0099999904632568)
			r18 = fma((-2.0555560062697471), r8, 0.85000002384185791)
			r8 = (r3 + (-0.68999999761581421))
			r19 = (r3 + (-0.86000001430511475))
			r20 = (r7 * 2.0)
			r21 = fma((-0.99999991234611929), r8, 0.25)
			r22 = floor(r20)
			r20 = fma(0, r8, 1.0099999904632568)
			r23 = fma((-0.99999991234611929), r8, 0.25)
			r8 = fma((-0.57142861704437564), r19, 0.079999998211860657)
			r24 = fma(0, r19, 1.0099999904632568)
			r25 = fma((-0.57142861704437564), r19, 0.079999998211860657)
			r19 = (r3 + (-0.15000000596046448))
			r26 = (r3 + (-0.51999998092651367))
			r27 = (0.0 - r13)
			r13 = (r27 + r14)
			r14 = (r3 >= 0)
			r27 = (r14 and 1.0 or 0.0)
			r14 = fma((-2.7894735686336514), r19, 1.3799999952316284)
			r28 = fma(0, r19, 1.0099999904632568)
			r29 = fma((-2.7894735686336514), r19, 1.3799999952316284)
			r19 = fma((-1.3529409805383843), r26, 0.47999998927116394)
			r30 = fma(0, r26, 1.0099999904632568)
			r31 = fma((-1.3529409805383843), r26, 0.47999998927116394)
			r26 = (r9 * 2.0)
			r32 = (r3 >= 0.15000000596046448)
			r33 = (r32 and 1.0 or 0.0)
			r32 = floor(r26)
			r26 = (r22 < 0.0)
			r34 = (r26 and 1.0 or 0.0)
			r26 = fma(r27, (-2), 2)
			r35 = (r22 > 0.0)
			r22 = (r35 and 1.0 or 0.0)
			r35 = fma(r27, (-1.0099999904632568), 1.0099999904632568)
			r36 = fma(r27, (-2), 2)
			r37 = (0.0 - r33)
			r38 = fma(r27, r37, r27)
			r37 = (r2 * 0)
			r2 = (0.0 - r34)
			r34 = (r2 + r22)
			r22 = (r12 * 0)
			r12 = (r11 * 0)
			r11 = fma(r6, r38, r26)
			r6 = (r32 < 0.0)
			r26 = (r6 and 1.0 or 0.0)
			r6 = (r32 > 0.0)
			r32 = (r6 and 1.0 or 0.0)
			r6 = fma(r37, 2.0, 0)
			r37 = (r3 >= 0.34000000357627869)
			r2 = (r37 and 1.0 or 0.0)
			r37 = fma(r22, 2.0, 0.087266460061073303)
			r22 = fma(r12, 2.0, 0)
			r12 = fma(r15, r38, r35)
			r35 = fma(r16, r38, r36)
			r16 = (0.0 - r26)
			r26 = (r16 + r32)
			r16 = A.InitRotateAttr[1]
			r32 = A.InitRotateAttr[2]
			r36 = A.InitRotateAttr[3]
			r38 = (0.0 - r2)
			r15 = fma(r33, r38, r33)
			r38 = (r3 >= 0.51999998092651367)
			r33 = (r38 and 1.0 or 0.0)
			r38 = (r34 * 0)
			r34 = (r26 * 0)
			r26 = fma(r14, r15, r11)
			r11 = fma(r28, r15, r12)
			r28 = (0.0 - r33)
			r12 = fma(r2, r28, r2)
			r28 = (r13 * 0)
			r13 = fma(r29, r15, r35)
			r35 = (r6 * r34)
			r15 = fma(r17, r12, r11)
			r17 = fma(r10, r12, r26)
			r10 = (r37 * r38)
			r26 = (r22 * r28)
			r11 = fma(r18, r12, r13)
			r18 = (r34 * r16)
			r34 = fma(r10, (-2.0), r37)
			r10 = fma(r26, (-2.0), r22)
			r22 = (r38 * r32)
			r38 = (r28 * r36)
			r28 = fma(r35, (-2.0), r6)
			r35 = fma(r18, (-2.0), r16)
			r16 = (r1 + D[2][4])
			r18 = fma(r22, (-2.0), r32)
			r32 = fma(r38, (-2.0), r36)
			r36 = A.LocalVecAttr[1]
			r38 = A.LocalVecAttr[2]
			r22 = A.LocalVecAttr[3]
			r6 = (r3 >= 0.68999999761581421)
			r26 = (r6 and 1.0 or 0.0)
			r6 = (r16 * r16)
			r37 = (0.0 - r26)
			r12 = fma(r33, r37, r33)
			r33 = (r6 * 0)
			r6 = fma(r19, r12, r17)
			r17 = fma(r31, r12, r11)
			r31 = fma(r30, r12, r15)
			r30 = (r33 * 0.5)
			r15 = (r30 * (-1))
			r30 = (r33 * 0.5)
			r12 = (r30 * 0)
			r30 = (r9 + (-0.5))
			r9 = (r33 * 0.5)
			r33 = (r9 * 0)
			r9 = (r3 >= 0.86000001430511475)
			r11 = (r9 and 1.0 or 0.0)
			r9 = fma(r30, 0, r18)
			r30 = (r4 + (-0.5))
			r4 = (r7 + (-0.5))
			r7 = fma(r16, r38, r15)
			r38 = fma(r16, r22, r12)
			r12 = (0.0 - r11)
			r22 = fma(r26, r12, r26)
			r26 = fma(r30, 0, r35)
			r35 = fma(r4, 0, r32)
			r4 = fma(r21, r22, r6)
			r6 = fma(r20, r22, r31)
			r31 = fma(r23, r22, r17)
			r22 = A.ScaleAttr[4]
			r17 = fma(r16, r36, r33)
			r33 = A.LocalPosAttr[1]
			r36 = A.LocalPosAttr[2]
			r16 = A.LocalPosAttr[3]
			r23 = fma(r34, r1, r9)
			r34 = fma(r10, r1, r35)
			r35 = (r3 >= 1)
			r3 = (r35 and 1.0 or 0.0)
			r35 = fma(r28, r1, r26)
			r28 = (0.0 - r3)
			r1 = fma(r11, r28, r11)
			r28 = A.ScaleAttr[2]
			r11 = fma(r8, r1, r4)
			r8 = fma(r25, r1, r31)
			r31 = A.ScaleAttr[3]
			r25 = fma(r38, r22, r16)
			r16 = fma(r17, r22, r33)
			r17 = fma(r24, r1, r6)
			r1 = fma(r7, r22, r36)
			r36 = cos(r23)
			r22 = fma(r3, 0, r11)
			r11 = sin(r35)
			r7 = cos(r35)
			r35 = fma(r3, 1.0099999904632568, r17)
			r17 = cos(r34)
			r24 = sin(r23)
			r23 = (r16 * D[6][1])
			r6 = (r16 * D[4][1])
			r33 = (r16 * D[5][1])
			r16 = (r5 * r22)
			r22 = (r35 * r28)
			r35 = fma(r1, D[6][2], r23)
			r23 = fma(r1, D[4][2], r6)
			r6 = sin(r34)
			r34 = (r11 * r36)
			r28 = fma(r1, D[5][2], r33)
			r1 = (r24 * r11)
			K[12] = (r17 * r11)
			r11 = fma(r3, 0, r8)
			r8 = (r7 * r36)
			r3 = (r24 * r7)
			r33 = (r11 * r31)
			K[28] = (r17 * r24)
			K[8] = (r17 * r7)
			K[29] = (r16 * D[3][2])
			K[24] = fma(r6, r8, r1)
			K[25] = fma(r6, r1, r8)
			r1 = fma(r25, D[6][3], r35)
			r35 = fma(r25, D[4][3], r23)
			r23 = fma(r25, D[5][3], r28)
			r25 = (0.0 - r3)
			K[21] = fma(r6, r34, r25)
			r25 = (0.0 - r34)
			K[18] = fma(r6, r3, r25)
			K[19] = (r33 * D[3][4])
			K[27] = (r17 * r36)
			K[15] = (r22 * D[3][3])
			K[10] = (0.0 - r6)
			K[20] = (r35 + D[4][4])
			K[17] = (r23 + D[5][4])
			K[9] = (r1 + D[6][4])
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[29] * r6)
			r6 = (K[19] * r7)
			r7 = (K[15] * r8)
			r8 = (r7 * K[10])
			r9 = (r7 * K[8])
			r10 = (r7 * K[12])
			r11 = (0.0 * r7)
			r7 = fma(r5, K[27], r8)
			r8 = fma(r5, K[24], r9)
			r9 = fma(r5, K[21], r10)
			r10 = fma(0.0, r5, r11)
			r5 = fma(K[28], r6, r7)
			r7 = fma(K[18], r6, r8)
			r8 = (0.0 + r5)
			r5 = (r8 * K[16])
			r11 = (0.0 + r7)
			r7 = (r8 * K[26])
			r12 = fma(K[25], r6, r9)
			r9 = (r8 * K[30])
			r8 = fma(r11, K[22], r7)
			r7 = fma(r11, K[23], r9)
			r9 = (0.0 + r12)
			r12 = fma(r11, K[13], r5)
			r11 = fma(r9, K[7], r7)
			r7 = fma(r9, K[11], r12)
			r12 = fma(r9, K[14], r8)
			r8 = fma(0.0, r6, r10)
			r6 = (r8 + 1.0)
			r8 = fma(K[20], r6, r7)
			r7 = fma(K[17], r6, r11)
			r11 = (r8 * W[9][1])
			r10 = (r8 * W[11][1])
			r9 = (r8 * W[10][1])
			r5 = (r8 * W[8][1])
			r8 = fma(K[9], r6, r12)
			r6 = fma(r7, W[9][2], r11)
			r11 = fma(r7, W[11][2], r10)
			r10 = fma(r7, W[10][2], r9)
			r9 = fma(r7, W[8][2], r5)
			r7 = fma(r8, W[9][3], r6)
			r6 = fma(r8, W[11][3], r11)
			r11 = fma(r8, W[10][3], r10)
			r10 = fma(r8, W[8][3], r9)
			r8 = (r7 + W[9][4])
			r7 = (r6 + W[11][4])
			r6 = (r11 + W[10][4])
			r11 = (r10 + W[8][4])
			r2 = r11
			r3 = r8
			r1 = r6
			r4 = r7
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

