-- oink.industries
-- lua source: lua/zarev/vp/za0076/ew0076_end__core_ura.lua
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
			r5 = A.ScaleAttr[1]
			r6 = (r1 + 0)
			r7 = (D[9][1] * D[9][1])
			r8 = fma(D[9][2], D[9][2], r7)
			r7 = (r4 * 0)
			r9 = (r4 * 0)
			r10 = mn(0.0, r4)
			r11 = fma(0.20000000000000001, r2, r7)
			r7 = fma(r6, 0.050000000000000003, r9)
			r9 = (D[8][1] * D[8][1])
			r6 = (r10 + (-0.0))
			r10 = clamp(r6, 0.0, 1.0)
			r6 = (r7 * 6.28318548)
			r2 = fma(D[8][2], D[8][2], r9)
			r9 = (D[10][1] * D[10][1])
			r12 = floor(r7)
			r13 = fma(D[8][3], D[8][3], r2)
			r2 = fma(D[10][2], D[10][2], r9)
			r9 = sqrt(r13)
			r14 = floor(r11)
			r15 = (r11 * 6.28318548)
			r16 = fma(D[9][3], D[9][3], r8)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = cos(r6)
			r6 = sqrt(r16)
			r17 = (0.0 - r12)
			r12 = (r7 + r17)
			r17 = (r10 + r5)
			r10 = cos(r15)
			r15 = (r9 > 0.0)
			r9 = sqrt(r8)
			r5 = (0.0 - r14)
			r14 = (r11 + r5)
			r11 = fma(r14, (-0.10000000149011612), 1.0)
			r5 = r13
			r7 = r16
			r18 = r8
			if r15 then
				r19 = rsq(r13)
				r5 = r19
			end
			r19 = (r6 > 0.0)
			r6 = fma(r10, 0.5, 0.5)
			r10 = (r14 >= 0.5)
			r14 = (r10 and 1.0 or 0.0)
			r10 = fma(r2, 0.5, 0.5)
			r2 = (r12 >= 0.5)
			r13 = (r2 and 1.0 or 0.0)
			r2 = fma(r12, 0, 1.0)
			r12 = r5
			if r19 then
				r20 = rsq(r16)
				r7 = r20
			end
			r20 = (r9 > 0.0)
			r9 = fma(r6, (-0.10000000149011612), 1.0)
			r6 = fma(r10, 0, 1.0)
			r10 = fma(r13, 0, 0)
			r13 = fma(r14, (-0.10000000149011612), 0.10000000149011612)
			r14 = abs(r11)
			r11 = (r14 + (-0.0))
			if r20 then
				r14 = rsq(r8)
				r18 = r14
			end
			r14 = (r9 * 1)
			r9 = (1 * r6)
			r6 = abs(r2)
			r2 = (r6 + (-0.0))
			r6 = (0.0 - r10)
			r10 = (r6 + 1.0)
			r6 = (0.0 - r13)
			r13 = (r6 + 1.0)
			r6 = r2
			r8 = r13
			if r15 then
				r16 = (r5 * D[8][1])
				r21 = r16
			else
				r21 = 1
			end
			r16 = fma(0, r11, r14)
			r11 = r16
			K[10] = r21
			if r15 then
				r21 = (r5 * D[9][1])
				r14 = r21
			else
				r14 = 1
			end
			r21 = fma(0, r2, r9)
			r2 = abs(r10)
			r10 = (r2 + (-0.0))
			r2 = abs(r13)
			r13 = (r2 + (-0.0))
			K[22] = r14
			r14 = r21
			if r19 then
				r2 = (r7 * D[8][2])
				r9 = r2
			else
				r9 = 0
			end
			K[24] = r9
			if r19 then
				r9 = (r7 * D[9][2])
				r6 = r9
			end
			K[11] = r6
			if r20 then
				r6 = (r18 * D[9][3])
				r8 = r6
			end
			K[8] = r8
			if (not r15) then
				K[22] = 0
			end
			r8 = fma(0, r10, r21)
			r21 = fma(0, r13, r16)
			if r15 then
				r13 = (r5 * D[10][1])
				r14 = r13
			end
			K[21] = r14
			if r19 then
				r14 = (r7 * D[10][2])
				r7 = r14
			else
				r7 = 0
			end
			K[15] = r7
			if r20 then
				r7 = (r18 * D[8][3])
				r11 = r7
			end
			K[23] = r11
			if r20 then
				r11 = (r18 * D[10][3])
				r12 = r11
			end
			K[20] = r12
			if (not r15) then
				K[21] = 0
			end
			if (not r15) then
				K[10] = 0
			end
			if (not r19) then
				K[15] = 0
			end
			if (not r19) then
				K[11] = 0
			end
			if (not r19) then
				K[24] = 0
			end
			if (not r20) then
				K[20] = 0
			end
			if (not r20) then
				K[8] = 0
			end
			if (not r20) then
				K[23] = 0
			end
			r20 = (1.0 / r3)
			r3 = (r1 * r20)
			r20 = A.RandomAttr[2]
			r19 = A.RandomAttr[3]
			r15 = (r20 + r19)
			r12 = fma(r15, 0.5, (-0.5))
			r15 = (r4 + r20)
			r11 = (r4 + r19)
			r18 = fma(r15, 0.5, (-0.5))
			r15 = fma(r11, 0.5, (-0.5))
			r11 = (r4 * 2.0)
			r7 = floor(r11)
			r11 = (r19 * 2.0)
			r14 = (r7 < 0.0)
			r13 = (r14 and 1.0 or 0.0)
			r14 = (r7 > 0.0)
			r7 = (r14 and 1.0 or 0.0)
			r14 = (r20 * 2.0)
			r5 = (0.0 - r13)
			r13 = (r5 + r7)
			r7 = floor(r14)
			r14 = (r3 + 0)
			r5 = (r3 + (-0.15000000596046448))
			r16 = (r3 + (-0.34000000357627869))
			r10 = (r3 >= 0)
			r6 = (r10 and 1.0 or 0.0)
			r10 = fma(r14, (-4.1333332008785728), 2)
			r9 = floor(r11)
			r11 = fma((-2.7894735686336514), r5, 1.3799999952316284)
			r2 = fma((-2.7894735686336514), r5, 1.3799999952316284)
			r22 = fma((-2.0555560062697471), r16, 0.85000002384185791)
			r23 = fma(0, r16, 1.0099999904632568)
			r24 = fma((-2.0555560062697471), r16, 0.85000002384185791)
			r16 = (r3 + (-0.51999998092651367))
			r25 = (r7 < 0.0)
			r26 = (r25 and 1.0 or 0.0)
			r25 = (r3 + (-0.68999999761581421))
			r27 = (r7 > 0.0)
			r7 = (r27 and 1.0 or 0.0)
			r27 = fma(r14, 0, 1.0099999904632568)
			r28 = fma(0, r5, 1.0099999904632568)
			r5 = fma(r14, (-4.1333332008785728), 2)
			r14 = (r9 < 0.0)
			r29 = (r14 and 1.0 or 0.0)
			r14 = fma((-1.3529409805383843), r16, 0.47999998927116394)
			r30 = (r9 > 0.0)
			r9 = (r30 and 1.0 or 0.0)
			r30 = (0.0 - r26)
			r26 = (r30 + r7)
			r7 = fma(0, r16, 1.0099999904632568)
			r30 = fma((-1.3529409805383843), r16, 0.47999998927116394)
			r16 = fma((-0.99999991234611929), r25, 0.25)
			r31 = fma(0, r25, 1.0099999904632568)
			r32 = (r3 + (-0.86000001430511475))
			r33 = fma((-0.99999991234611929), r25, 0.25)
			r25 = (r13 * 0)
			r13 = (r3 >= 0.15000000596046448)
			r34 = (r13 and 1.0 or 0.0)
			r13 = fma(r32, (-0.57142861704437564), 0.079999998211860657)
			r35 = fma(r6, (-2), 2)
			r36 = fma(r32, (-0.57142861704437564), 0.079999998211860657)
			r37 = fma(r6, (-2), 2)
			r38 = (0.0 - r34)
			r39 = fma(r6, r38, r6)
			r38 = fma(r6, (-1.0099999904632568), 1.0099999904632568)
			r6 = fma(r32, 0, 1.0099999904632568)
			r32 = (0.0 - r29)
			r29 = (r32 + r9)
			r9 = (r18 * 0)
			r18 = (r12 * 0)
			r12 = (r15 * 0)
			r15 = fma(r9, 2.0, 0)
			r9 = fma(r18, 2.0, 0.087266460061073303)
			r18 = fma(r12, 2.0, 0)
			r12 = fma(r27, r39, r38)
			r27 = fma(r10, r39, r37)
			r37 = A.InitRotateAttr[1]
			r10 = A.InitRotateAttr[2]
			r38 = A.InitRotateAttr[3]
			r32 = (r3 >= 0.34000000357627869)
			r40 = (r32 and 1.0 or 0.0)
			r32 = fma(r5, r39, r35)
			r39 = (r29 * 0)
			r29 = (r3 >= 0.51999998092651367)
			r5 = (r29 and 1.0 or 0.0)
			r29 = (r26 * 0)
			r26 = (0.0 - r40)
			r35 = fma(r34, r26, r34)
			r34 = (r18 * r25)
			r26 = (0.0 - r5)
			r41 = fma(r40, r26, r40)
			r26 = fma(r2, r35, r32)
			r2 = fma(r11, r35, r27)
			r27 = fma(r28, r35, r12)
			r35 = (r25 * r38)
			r25 = fma(r34, (-2.0), r18)
			r18 = (r29 * r37)
			r34 = fma(r22, r41, r2)
			r2 = fma(r23, r41, r27)
			r23 = fma(r24, r41, r26)
			r41 = fma(r35, (-2.0), r38)
			r38 = (r15 * r29)
			r29 = fma(r38, (-2.0), r15)
			r15 = (r9 * r39)
			r38 = fma(r18, (-2.0), r37)
			r37 = fma(r15, (-2.0), r9)
			r15 = (r39 * r10)
			r39 = (r19 + (-0.5))
			r19 = (r1 + D[2][4])
			r9 = fma(r15, (-2.0), r10)
			r10 = fma(r39, 0, r41)
			r39 = A.LocalVecAttr[1]
			r41 = A.LocalVecAttr[2]
			r15 = A.LocalVecAttr[3]
			r18 = (r3 >= 0.68999999761581421)
			r35 = (r18 and 1.0 or 0.0)
			r18 = (r19 * r19)
			r24 = (r18 * 0)
			r18 = (0.0 - r35)
			r26 = fma(r5, r18, r5)
			r18 = fma(r14, r26, r34)
			r14 = fma(r7, r26, r2)
			r7 = fma(r30, r26, r23)
			r30 = (r24 * 0.5)
			r23 = (r30 * (-1))
			r30 = (r24 * 0.5)
			r26 = (r30 * 0)
			r30 = (r4 + (-0.5))
			r4 = (r20 + (-0.5))
			r20 = (r24 * 0.5)
			r24 = (r20 * 0)
			r20 = fma(r4, 0, r9)
			r9 = A.ScaleAttr[4]
			r4 = (r3 >= 0.86000001430511475)
			r2 = (r4 and 1.0 or 0.0)
			r4 = A.LocalPosAttr[1]
			r34 = A.LocalPosAttr[2]
			r5 = A.LocalPosAttr[3]
			r27 = fma(r30, 0, r38)
			r30 = fma(r19, r39, r24)
			r24 = fma(r25, r1, r10)
			r10 = (0.0 - r2)
			r25 = fma(r35, r10, r35)
			r35 = fma(r37, r1, r20)
			r20 = fma(r29, r1, r27)
			r1 = fma(r19, r41, r23)
			r23 = fma(r19, r15, r26)
			r26 = fma(r16, r25, r18)
			r18 = (r3 >= 1)
			r3 = (r18 and 1.0 or 0.0)
			r18 = fma(r31, r25, r14)
			r14 = fma(r33, r25, r7)
			r7 = (0.0 - r3)
			r33 = fma(r2, r7, r2)
			r2 = fma(r30, r9, r4)
			r4 = fma(r1, r9, r34)
			r34 = fma(r36, r33, r26)
			r26 = fma(r6, r33, r18)
			r18 = fma(r13, r33, r14)
			r13 = fma(r23, r9, r5)
			r5 = A.ScaleAttr[2]
			r9 = A.ScaleAttr[3]
			r23 = fma(r3, 0, r34)
			r34 = fma(r3, 1.0099999904632568, r26)
			r26 = fma(r3, 0, r18)
			r3 = (r17 * r23)
			r17 = (r26 * r9)
			r9 = cos(r24)
			r26 = sin(r35)
			r23 = (r2 * D[6][1])
			r18 = (r2 * D[4][1])
			r14 = cos(r20)
			r33 = (r2 * D[5][1])
			r2 = sin(r20)
			r20 = cos(r35)
			r35 = (r34 * r5)
			r34 = fma(r4, D[6][2], r23)
			r23 = fma(r4, D[4][2], r18)
			r18 = fma(r4, D[5][2], r33)
			K[7] = (r9 * r26)
			r4 = (r26 * r14)
			r33 = (r26 * r2)
			K[26] = (r9 * r2)
			K[27] = (r9 * r14)
			r26 = (r14 * r20)
			K[18] = (r9 * r20)
			r9 = fma(r13, D[4][3], r23)
			r23 = (r2 * r20)
			r2 = sin(r24)
			r24 = (r21 * r3)
			r3 = (r8 * r35)
			r35 = fma(r13, D[6][3], r34)
			r34 = fma(r13, D[5][3], r18)
			K[16] = (r24 * D[3][2])
			r24 = (0.0 - r4)
			K[12] = fma(r2, r23, r24)
			r24 = (0.0 - r23)
			K[13] = fma(r2, r4, r24)
			K[9] = (r17 * D[3][4])
			K[30] = fma(r2, r26, r33)
			K[29] = fma(r2, r33, r26)
			K[25] = (r3 * D[3][3])
			K[14] = (0.0 - r2)
			K[19] = (r9 + D[4][4])
			K[28] = (r35 + D[6][4])
			K[17] = (r34 + D[5][4])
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[9] * r7)
			r7 = (K[16] * r6)
			r6 = (K[25] * r8)
			r8 = (r6 * K[14])
			r9 = fma(r7, K[18], r8)
			r8 = (r6 * K[27])
			r10 = (r6 * K[26])
			r11 = (0.0 * r6)
			r6 = fma(r7, K[30], r8)
			r8 = fma(r7, K[12], r10)
			r10 = fma(0.0, r7, r11)
			r11 = fma(K[13], r5, r6)
			r6 = fma(K[7], r5, r9)
			r9 = (0.0 + r6)
			r6 = (0.0 + r11)
			r11 = (r9 * K[22])
			r7 = (r9 * K[10])
			r12 = (r9 * K[21])
			r9 = fma(K[29], r5, r8)
			r8 = fma(r6, K[11], r11)
			r11 = fma(r6, K[15], r12)
			r12 = (0.0 + r9)
			r9 = fma(r6, K[24], r7)
			r7 = fma(r12, K[8], r8)
			r8 = fma(r12, K[23], r9)
			r9 = fma(r12, K[20], r11)
			r12 = fma(0.0, r5, r10)
			r10 = (r12 + 1.0)
			r12 = fma(K[19], r10, r8)
			r8 = fma(K[28], r10, r9)
			r9 = fma(K[17], r10, r7)
			r10 = (r12 * W[9][1])
			r7 = (r12 * W[11][1])
			r5 = (r12 * W[10][1])
			r11 = (r12 * W[8][1])
			r12 = fma(r9, W[9][2], r10)
			r10 = fma(r9, W[11][2], r7)
			r7 = fma(r9, W[10][2], r5)
			r5 = fma(r9, W[8][2], r11)
			r11 = fma(r8, W[9][3], r12)
			r12 = fma(r8, W[11][3], r10)
			r10 = fma(r8, W[10][3], r7)
			r7 = fma(r8, W[8][3], r5)
			r5 = (r11 + W[9][4])
			r11 = (r12 + W[11][4])
			r12 = (r10 + W[10][4])
			r10 = (r7 + W[8][4])
			r2 = r10
			r4 = r5
			r1 = r12
			r3 = r11
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

