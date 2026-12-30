-- oink.industries
-- lua source: lua/zarev/vp/za0408/ew0408_end__core_glow.lua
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
			K[29] = r12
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
			K[21] = r7
			if (not r2) then
				r5 = 0
			end
			K[9] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[31] = r6
			else
				K[31] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[20] = r6
			else
				K[20] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[25] = r6
			else
				K[25] = 0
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
			K[22] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[18] = r9
			else
				K[18] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[29] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[21] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[9] = r11
			end
			if (not r2) then
				K[22] = 0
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
			r13 = fma(r12, 2.0, 0)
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
			r6 = (r2 + (-0.5))
			r2 = (r11 + (-0.5))
			r11 = (r16 * 0.5)
			r4 = (r11 * (-1))
			r11 = (r16 * 0.5)
			r23 = (r11 * 0)
			r11 = (r16 * 0.5)
			r16 = (r11 * 0)
			r11 = (r3 >= 1)
			r3 = (r11 and 1.0 or 0.0)
			r11 = fma(r6, 0, r29)
			r6 = A.ScaleAttr[2]
			r29 = fma(r25, 0, r14)
			r25 = fma(r2, 0, r37)
			r2 = fma(r30, r41, r39)
			r39 = fma(r20, r41, r17)
			r20 = (0.0 - r3)
			r17 = fma(r12, r20, r12)
			r20 = A.ScaleAttr[3]
			r12 = fma(r34, r24, r16)
			r24 = fma(r19, r1, r11)
			r19 = fma(r40, r1, r25)
			r40 = fma(r27, r1, r29)
			r27 = fma(r31, r41, r21)
			r41 = fma(r32, r17, r2)
			r32 = fma(r5, r17, r39)
			r5 = fma(r12, r9, r28)
			r28 = fma(r34, r7, r4)
			r4 = fma(r33, r17, r27)
			r33 = fma(r3, 1.0099999904632568, r41)
			r41 = cos(r19)
			r27 = sin(r40)
			r17 = fma(r3, 0, r32)
			r32 = cos(r40)
			r40 = fma(r28, r9, r13)
			r13 = cos(r24)
			r28 = fma(r3, 0, r4)
			r4 = sin(r24)
			r24 = (r5 * D[6][1])
			r3 = (r5 * D[4][1])
			r7 = (r5 * D[5][1])
			r5 = (r8 * r17)
			r8 = sin(r19)
			r19 = (r33 * r6)
			r33 = fma(r34, r18, r23)
			r34 = fma(r40, D[6][2], r24)
			r24 = fma(r40, D[4][2], r3)
			r3 = fma(r40, D[5][2], r7)
			r7 = (r28 * r20)
			K[19] = (r19 * D[3][3])
			r19 = (r27 * r13)
			K[24] = (r41 * r13)
			r28 = (r32 * r13)
			r13 = (r27 * r4)
			K[28] = (r41 * r32)
			r20 = (r32 * r4)
			K[26] = (r41 * r27)
			K[27] = (r41 * r4)
			K[32] = (r5 * D[3][2])
			K[30] = fma(r8, r28, r13)
			K[23] = fma(r8, r13, r28)
			r28 = (0.0 - r20)
			K[8] = fma(r8, r19, r28)
			r28 = fma(r33, r9, r26)
			r9 = (0.0 - r19)
			K[12] = fma(r8, r20, r9)
			K[11] = (r7 * D[3][4])
			K[13] = (0.0 - r8)
			r8 = fma(r28, D[6][3], r34)
			r34 = fma(r28, D[4][3], r24)
			r24 = fma(r28, D[5][3], r3)
			K[14] = (r34 + D[4][4])
			K[10] = (r24 + D[5][4])
			r24 = (K[14] * W[10][1])
			K[16] = (r8 + D[6][4])
			r8 = fma(K[10], W[10][2], r24)
			r24 = (K[14] * W[11][1])
			r34 = fma(K[16], W[10][3], r8)
			r8 = fma(K[10], W[11][2], r24)
			r24 = fma(K[16], W[11][3], r8)
			r8 = (r34 + W[10][4])
			r34 = (r24 + W[11][4])
			r24 = fma(0.0, r8, r34)
			r3 = fma(0.0, r34, r8)
			r34 = (1.0 / r24)
			r24 = (r3 * 0.019999999552965164)
			r8 = (0.0 - r34)
			r28 = fma(r24, r8, 0.019999999552965164)
			r8 = (0.0 - r28)
			r28 = (r3 + r8)
			r3 = (r34 * r28)
			r28 = (0.0 - W[18][2])
			r34 = fma(r3, W[18][4], r28)
			r28 = (1.0 / r34)
			r34 = (0.0 - W[18][3])
			r3 = fma(r28, r34, 0)
			r34 = (r3 * 0.20000000000000001)
			r3 = clamp(r34, 0.0, 1.0)
			K[15] = (r3 <= 0.0)
			if (not K[15]) then
			else
				K[17] = (W[18][2] * 5.0)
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
			r5 = (K[32] * r8)
			r8 = (r6 * K[13])
			r9 = (K[11] * r7)
			r7 = (r6 * K[28])
			r10 = fma(r5, K[24], r8)
			r8 = (r6 * K[26])
			r11 = (0.0 * r6)
			r6 = fma(r5, K[30], r7)
			r7 = fma(K[27], r9, r10)
			r10 = fma(r5, K[8], r8)
			r8 = fma(0.0, r5, r11)
			r11 = fma(K[12], r9, r6)
			r6 = (0.0 + r7)
			r7 = fma(K[23], r9, r10)
			r10 = (0.0 + r11)
			r11 = (r6 * K[31])
			r5 = fma(0.0, r9, r8)
			r9 = (r6 * K[20])
			r8 = (0.0 + r7)
			r7 = (r6 * K[29])
			r6 = fma(r10, K[25], r11)
			r11 = fma(r10, K[7], r9)
			r9 = (r5 + 1.0)
			r5 = fma(r10, K[21], r7)
			r7 = fma(r8, K[22], r6)
			r6 = fma(r8, K[18], r11)
			r11 = fma(r8, K[9], r5)
			r8 = fma(K[14], r9, r7)
			r7 = fma(K[10], r9, r6)
			r6 = (r8 * W[0][1])
			r5 = fma(K[16], r9, r11)
			r11 = (r8 * W[1][1])
			r9 = (r8 * W[2][1])
			r10 = fma(r7, W[0][2], r6)
			r6 = fma(r7, W[1][2], r11)
			r11 = fma(r7, W[2][2], r9)
			r9 = fma(r5, W[0][3], r10)
			r10 = (r8 * W[3][1])
			r12 = fma(r5, W[1][3], r6)
			r6 = fma(r5, W[2][3], r11)
			r11 = (r9 + W[0][4])
			r9 = fma(r7, W[3][2], r10)
			r10 = (r6 + W[2][4])
			r6 = (r12 + W[1][4])
			r12 = (r11 * W[7][1])
			r13 = (r11 * W[6][1])
			r11 = fma(r5, W[3][3], r9)
			r9 = (r10 + 0.019999999552965164)
			r10 = fma(r6, W[7][2], r12)
			r12 = fma(r6, W[6][2], r13)
			r13 = (r8 * W[9][1])
			r6 = (r11 + W[3][4])
			r11 = (r8 * W[11][1])
			r14 = fma(r9, W[7][3], r10)
			r10 = (r8 * W[8][1])
			r8 = fma(r9, W[6][3], r12)
			r9 = fma(r7, W[9][2], r13)
			r13 = fma(r7, W[11][2], r11)
			r11 = fma(r6, W[7][4], r14)
			r14 = fma(r7, W[8][2], r10)
			r10 = (1.0 / r11)
			r11 = fma(r5, W[9][3], r9)
			r9 = fma(r5, W[11][3], r13)
			r13 = fma(r6, W[6][4], r8)
			r6 = fma(r5, W[8][3], r14)
			r14 = (r9 + W[11][4])
			r9 = (r13 * r10)
			r2 = r14
			r13 = (r11 + W[9][4])
			r11 = (r6 + W[8][4])
			r3 = r13
			r13 = (r9 * r14)
			r4 = r11
			r1 = r13
			if (not K[15]) then
			else
				r1 = K[17]
				r3 = 0
				r4 = 0
			end
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

