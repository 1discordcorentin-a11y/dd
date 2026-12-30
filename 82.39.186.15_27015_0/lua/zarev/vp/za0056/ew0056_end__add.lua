-- oink.industries
-- lua source: lua/zarev/vp/za0056/ew0056_end__add.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42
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
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = (r4 * 0)
			r8 = (r4 * 0)
			r9 = fma(0.016666666666666666, r2, r7)
			r7 = fma(r5, 0.050000000000000003, r8)
			r5 = (D[8][1] * D[8][1])
			r8 = (D[10][1] * D[10][1])
			r2 = fma(D[8][2], D[8][2], r5)
			r5 = fma(D[10][2], D[10][2], r8)
			r8 = floor(r9)
			r10 = floor(r7)
			r11 = fma(D[8][3], D[8][3], r2)
			r2 = (r9 * 6.28318548)
			r12 = (r7 * 6.28318548)
			r13 = sqrt(r11)
			r14 = sqrt(r6)
			r15 = fma(D[10][3], D[10][3], r5)
			r5 = cos(r2)
			r16 = (0.0 - r8)
			r8 = (r9 + r16)
			r9 = sqrt(r15)
			r16 = cos(r12)
			r12 = (0.0 - r10)
			r10 = (r7 + r12)
			r12 = A.ScaleAttr[1]
			r7 = (r13 > 0.0)
			r13 = (r8 >= 0.5)
			r17 = (r13 and 1.0 or 0.0)
			r13 = fma(r8, (-0.20000000298023224), 1.0)
			r8 = (r14 > 0.0)
			r14 = (r10 >= 0.5)
			r18 = (r14 and 1.0 or 0.0)
			r14 = r11
			r19 = r6
			r20 = r15
			r21 = r12
			r22 = r2
			r2 = D[10][3]
			if r7 then
				r23 = rsq(r11)
				r14 = r23
			end
			r23 = fma(r5, 0.5, 0.5)
			if r8 then
				r5 = rsq(r6)
				r19 = r5
			end
			r5 = fma(r16, 0.5, 0.5)
			r16 = (r9 > 0.0)
			r9 = fma(r17, (-0.20000000298023224), 0.20000000298023224)
			r17 = fma(r10, 0, 1.0)
			r10 = fma(r18, 0, 0)
			r18 = fma(r23, (-0.20000000298023224), 1.0)
			r23 = fma(r5, 0, 1.0)
			if r16 then
				r5 = rsq(r15)
				r20 = r5
			end
			r5 = (r18 * 1)
			r18 = abs(r13)
			r13 = (r18 + (-0.0))
			r18 = (0.0 - r9)
			r9 = (r18 + 1.0)
			r18 = mn(0.0, r4)
			r15 = (0.0 - r10)
			r10 = (r15 + 1.0)
			r15 = (1 * r23)
			r23 = abs(r17)
			r17 = (r23 + (-0.0))
			r23 = fma(0, r13, r5)
			r13 = abs(r9)
			r9 = (r13 + (-0.0))
			r13 = (r18 + (-0.0))
			r18 = clamp(r13, 0.0, 1.0)
			r13 = abs(r10)
			r10 = (r13 + (-0.0))
			r13 = r17
			r5 = r15
			if r7 then
				r6 = (r14 * D[10][1])
				r11 = r6
			else
				r11 = 0.20000000298023224
			end
			r6 = fma(0, r17, r15)
			K[15] = r11
			if r8 then
				r11 = (r19 * D[8][2])
				r17 = r11
			else
				r17 = 0
			end
			r11 = fma(0, r9, r23)
			r23 = (r18 + r12)
			K[20] = r17
			if r7 then
				r17 = (r14 * D[8][1])
				r21 = r17
			end
			K[14] = r21
			if r8 then
				r21 = (r19 * D[9][2])
				r13 = r21
			end
			r21 = fma(0, r10, r6)
			K[9] = r13
			if r7 then
				r13 = (r14 * D[9][1])
				r14 = r13
			else
				r14 = 0
			end
			K[7] = r14
			if r8 then
				r14 = (r19 * D[10][2])
				r22 = r14
			end
			K[26] = r22
			if r16 then
				r22 = (r20 * D[8][3])
				r5 = r22
			end
			K[18] = r5
			if r16 then
				r5 = (r20 * D[9][3])
				r2 = r5
			end
			K[11] = r2
			if r16 then
				r2 = (r20 * D[10][3])
				r20 = r2
			else
				r20 = 0
			end
			K[8] = r20
			if (not r7) then
				K[15] = 0
			end
			if (not r7) then
				K[7] = 0
			end
			if (not r7) then
				K[14] = 0
			end
			if (not r8) then
				K[26] = 0
			end
			if (not r8) then
				K[9] = 0
			end
			if (not r8) then
				K[20] = 0
			end
			if (not r16) then
				K[8] = 0
			end
			if (not r16) then
				K[11] = 0
			end
			if (not r16) then
				K[18] = 0
			end
			r16 = (1.0 / r3)
			r3 = (r1 * r16)
			r16 = A.RandomAttr[2]
			r8 = A.RandomAttr[3]
			r7 = (r4 * 2.0)
			r20 = floor(r7)
			r7 = (r3 + (-0.15000000596046448))
			r2 = (r20 < 0.0)
			r5 = (r2 and 1.0 or 0.0)
			r2 = (r20 > 0.0)
			r20 = (r2 and 1.0 or 0.0)
			r2 = (r8 * 2.0)
			r22 = floor(r2)
			r2 = (r16 * 2.0)
			r14 = (0.0 - r5)
			r5 = (r14 + r20)
			r14 = floor(r2)
			r2 = (r3 + (-0.34000000357627869))
			r20 = (r3 + 0)
			r19 = fma((-2.7894735686336514), r7, 1.3799999952316284)
			r13 = fma(0, r7, 1.0099999904632568)
			r10 = fma((-2.7894735686336514), r7, 1.3799999952316284)
			r7 = (r3 + (-0.51999998092651367))
			r6 = fma((-1.8333338024440224), r2, 0.85000002384185791)
			r17 = fma(0, r2, 1.0099999904632568)
			r12 = fma((-1.8333338024440224), r2, 0.85000002384185791)
			r2 = (r3 + (-0.68999999761581421))
			r18 = fma(r20, (-4.1333332008785728), 2)
			r9 = fma(r20, 0, 1.0099999904632568)
			r15 = fma(r20, (-4.1333332008785728), 2)
			r20 = (r14 < 0.0)
			r24 = (r20 and 1.0 or 0.0)
			r20 = fma((-1.1764704026153114), r7, 0.51999998092651367)
			r25 = (r14 > 0.0)
			r14 = (r25 and 1.0 or 0.0)
			r25 = (r3 + (-0.86000001430511475))
			r26 = (r22 < 0.0)
			r27 = (r26 and 1.0 or 0.0)
			r26 = fma(0, r7, 1.0099999904632568)
			r28 = (r22 > 0.0)
			r22 = (r28 and 1.0 or 0.0)
			r28 = fma((-1.1764704026153114), r7, 0.51999998092651367)
			r7 = fma(r2, (-0.76470577923072858), 0.31999999284744263)
			r29 = fma(r2, 0, 1.0099999904632568)
			r30 = fma(r2, (-0.76470577923072858), 0.31999999284744263)
			r2 = (r5 * 0)
			r5 = (r4 + r16)
			r31 = (r16 + r8)
			r32 = (r4 + r8)
			r33 = fma(r25, (-0.57142861704437564), 0.18999999761581421)
			r34 = fma(r25, 0, 1.0099999904632568)
			r35 = fma(r25, (-0.57142861704437564), 0.18999999761581421)
			r25 = (0.0 - r24)
			r24 = (r25 + r14)
			r14 = (0.0 - r27)
			r27 = (r14 + r22)
			r22 = fma(r5, 0.5, (-0.5))
			r5 = fma(r31, 0.5, (-0.5))
			r31 = fma(r32, 0.5, (-0.5))
			r32 = A.InitRotateAttr[1]
			r14 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r36 = (r3 >= 0)
			r37 = (r36 and 1.0 or 0.0)
			r36 = (r3 >= 0.15000000596046448)
			r38 = (r36 and 1.0 or 0.0)
			r36 = (r5 * 0.034906584769487381)
			r5 = (r22 * 0)
			r22 = fma(r37, (-2), 2)
			r39 = fma(r37, (-1.0099999904632568), 1.0099999904632568)
			r40 = fma(r37, (-2), 2)
			r41 = (0.0 - r38)
			r42 = fma(r37, r41, r37)
			r41 = (r31 * 0)
			r31 = fma(r36, 2.0, 0.052359879016876221)
			r36 = (r3 >= 0.34000000357627869)
			r37 = (r36 and 1.0 or 0.0)
			r36 = fma(r5, 2.0, 0)
			r5 = fma(r41, 2.0, 0)
			r41 = fma(r9, r42, r39)
			r9 = fma(r18, r42, r22)
			r18 = (r3 >= 0.51999998092651367)
			r22 = (r18 and 1.0 or 0.0)
			r18 = (0.0 - r37)
			r39 = fma(r38, r18, r38)
			r18 = fma(r15, r42, r40)
			r15 = (r5 * r2)
			r42 = (r2 * r25)
			r2 = (0.0 - r22)
			r40 = fma(r37, r2, r37)
			r37 = fma(r19, r39, r9)
			r9 = (r24 * 0)
			r24 = (r27 * 0)
			r27 = fma(r10, r39, r18)
			r18 = fma(r13, r39, r41)
			r41 = (r3 >= 0.68999999761581421)
			r39 = (r41 and 1.0 or 0.0)
			r41 = fma(r42, (-2.0), r25)
			r42 = fma(r6, r40, r37)
			r37 = (r36 * r9)
			r6 = (r31 * r24)
			r25 = fma(r15, (-2.0), r5)
			r15 = (r9 * r32)
			r9 = (r24 * r14)
			r24 = fma(r17, r40, r18)
			r17 = (r3 >= 0.86000001430511475)
			r18 = (r17 and 1.0 or 0.0)
			r17 = (0.0 - r39)
			r5 = fma(r22, r17, r22)
			r17 = fma(r12, r40, r27)
			r27 = fma(r15, (-2.0), r32)
			r15 = fma(r9, (-2.0), r14)
			r9 = A.ScaleAttr[2]
			r14 = fma(r20, r5, r42)
			r42 = (0.0 - r18)
			r20 = fma(r39, r42, r39)
			r39 = (r3 >= 1)
			r3 = (r39 and 1.0 or 0.0)
			r39 = fma(r26, r5, r24)
			r24 = (r8 + (-0.5))
			r8 = fma(r37, (-2.0), r36)
			r37 = (r4 + (-0.5))
			r4 = fma(r7, r20, r14)
			r7 = (0.0 - r3)
			r14 = fma(r18, r7, r18)
			r18 = fma(r29, r20, r39)
			r29 = fma(r24, 0, r41)
			r41 = fma(r28, r5, r17)
			r5 = A.ScaleAttr[4]
			r28 = fma(r33, r14, r4)
			r33 = A.ScaleAttr[3]
			r4 = fma(r34, r14, r18)
			r34 = fma(r37, 0, r27)
			r37 = (r16 + (-0.5))
			r16 = fma(r25, r1, r29)
			r25 = fma(r30, r20, r41)
			r30 = fma(r3, 0.10999999940395355, r28)
			r28 = fma(r3, 1.0099999904632568, r4)
			r4 = fma(r6, (-2.0), r31)
			r6 = fma(r37, 6.2831854820251465, r15)
			r37 = fma(r35, r14, r25)
			r25 = (r23 * r30)
			r30 = (r28 * r9)
			r28 = (r1 + D[2][4])
			r9 = fma(r8, r1, r34)
			r34 = fma(r4, r1, r6)
			r4 = fma(r3, 0.10999999940395355, r37)
			r37 = A.LocalVecAttr[1]
			r3 = A.LocalVecAttr[2]
			r6 = A.LocalVecAttr[3]
			r1 = (r11 * r25)
			r25 = (r21 * r30)
			r21 = A.LocalPosAttr[1]
			r30 = A.LocalPosAttr[2]
			r11 = A.LocalPosAttr[3]
			r8 = (r28 * r28)
			r23 = (r4 * r33)
			r4 = cos(r16)
			r33 = cos(r9)
			r14 = sin(r9)
			r9 = (r8 * 0)
			r8 = sin(r16)
			K[10] = (r25 * D[3][3])
			r25 = cos(r34)
			r16 = sin(r34)
			K[12] = (r1 * D[3][2])
			r1 = (r9 * 0.5)
			r34 = (r1 * (-1))
			r1 = (r9 * 0.5)
			r35 = (r1 * 0)
			r1 = (r9 * 0.5)
			r9 = (r1 * 0)
			r1 = fma(r28, r37, r9)
			K[13] = (r4 * r25)
			K[27] = (r23 * D[3][4])
			K[24] = (0.0 - r8)
			r23 = (r33 * r25)
			r37 = (r14 * r16)
			K[16] = (r4 * r33)
			r9 = (r33 * r16)
			r33 = (r14 * r25)
			K[19] = fma(r8, r23, r37)
			K[30] = (r4 * r16)
			K[29] = (r4 * r14)
			r14 = fma(r28, r3, r34)
			r3 = fma(r28, r6, r35)
			r6 = (0.0 - r33)
			K[22] = fma(r8, r9, r6)
			r6 = fma(r1, r5, r21)
			r21 = (0.0 - r9)
			K[25] = fma(r8, r33, r21)
			r33 = fma(r3, r5, r11)
			r11 = fma(r14, r5, r30)
			K[28] = fma(r8, r37, r23)
			r37 = (r6 * D[4][1])
			r23 = (r6 * D[6][1])
			r8 = (r6 * D[5][1])
			r6 = fma(r11, D[4][2], r37)
			r37 = fma(r11, D[5][2], r8)
			r8 = fma(r11, D[6][2], r23)
			r23 = fma(r33, D[4][3], r6)
			r6 = fma(r33, D[5][3], r37)
			r37 = fma(r33, D[6][3], r8)
			K[21] = (r23 + D[4][4])
			K[23] = (r6 + D[5][4])
			K[17] = (r37 + D[6][4])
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
			r5 = (K[10] * r8)
			r8 = (K[12] * r6)
			r6 = (r5 * K[24])
			r9 = (K[27] * r7)
			r7 = fma(r8, K[13], r6)
			r6 = (r5 * K[16])
			r10 = fma(r8, K[19], r6)
			r6 = fma(K[30], r9, r7)
			r7 = (r5 * K[29])
			r11 = fma(K[22], r9, r10)
			r10 = (0.0 + r6)
			r6 = (0.0 * r5)
			r5 = fma(r8, K[25], r7)
			r7 = (0.0 + r11)
			r11 = (r10 * K[14])
			r12 = fma(0.0, r8, r6)
			r6 = fma(K[28], r9, r5)
			r5 = (r10 * K[7])
			r8 = fma(r7, K[20], r11)
			r11 = (r10 * K[15])
			r10 = (0.0 + r6)
			r6 = fma(0.0, r9, r12)
			r12 = fma(r7, K[9], r5)
			r5 = fma(r7, K[26], r11)
			r7 = fma(r10, K[18], r8)
			r8 = (r6 + 1.0)
			r6 = fma(r10, K[11], r12)
			r12 = fma(r10, K[8], r5)
			r10 = fma(K[21], r8, r7)
			r7 = fma(K[23], r8, r6)
			r6 = fma(K[17], r8, r12)
			r8 = (r10 * W[10][1])
			r12 = (r10 * W[9][1])
			r5 = (r10 * W[8][1])
			r11 = (r10 * W[11][1])
			r10 = fma(r7, W[10][2], r8)
			r8 = fma(r7, W[9][2], r12)
			r12 = fma(r7, W[8][2], r5)
			r5 = fma(r7, W[11][2], r11)
			r11 = fma(r6, W[10][3], r10)
			r10 = fma(r6, W[9][3], r8)
			r8 = fma(r6, W[8][3], r12)
			r12 = fma(r6, W[11][3], r5)
			r6 = (r11 + W[10][4])
			r11 = (r10 + W[9][4])
			r10 = (r8 + W[8][4])
			r8 = (r12 + W[11][4])
			r2 = r10
			r3 = r11
			r1 = r6
			r4 = r8
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

