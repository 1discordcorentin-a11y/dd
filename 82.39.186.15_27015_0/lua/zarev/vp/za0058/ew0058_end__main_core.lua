-- oink.industries
-- lua source: lua/zarev/vp/za0058/ew0058_end__main_core.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37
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
			K[11] = r2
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
				K[29] = r10
			else
				K[29] = 0
			end
			if r12 then
				r10 = (r2 * D[8][2])
				r6 = r10
			else
				r6 = 0
			end
			K[9] = r6
			if r12 then
				r6 = (r2 * D[9][2])
				r10 = r6
			else
				r10 = 0
			end
			r6 = (r8 + r7)
			K[23] = r10
			if r11 then
				r11 = (r13 * D[10][1])
				K[8] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[11] = r11
			end
			if (not r12) then
				K[23] = 0
			end
			if (not r12) then
				K[9] = 0
			end
			if (not r9) then
				r5 = 0
			end
			K[15] = r5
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
				K[15] = r9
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
			r2 = (r10 < 0.0)
			r7 = (r2 and 1.0 or 0.0)
			r2 = (r10 > 0.0)
			r10 = (r2 and 1.0 or 0.0)
			r2 = (0.0 - r7)
			r7 = (r2 + r10)
			r2 = (r5 * 2.0)
			r10 = (r3 + (-0.15000000596046448))
			r8 = floor(r2)
			r2 = (r3 + 0)
			r14 = fma((-2.7894735686336514), r10, 1.3799999952316284)
			r15 = fma(0, r10, 1.0099999904632568)
			r16 = fma((-2.7894735686336514), r10, 1.3799999952316284)
			r10 = (r3 + (-0.86000001430511475))
			r17 = fma(r2, (-4.1333332008785728), 2)
			r18 = fma(r2, 0, 1.0099999904632568)
			r19 = fma(r2, (-4.1333332008785728), 2)
			r2 = (r3 + (-0.51999998092651367))
			r20 = (r8 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = fma((-0.57142861704437564), r10, 0.079999998211860657)
			r22 = (r8 > 0.0)
			r8 = (r22 and 1.0 or 0.0)
			r22 = fma(0, r10, 1.0099999904632568)
			r23 = fma((-0.57142861704437564), r10, 0.079999998211860657)
			r10 = (r9 * 2.0)
			r24 = (r3 >= 0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = floor(r10)
			r10 = (r3 >= 0.15000000596046448)
			r26 = (r10 and 1.0 or 0.0)
			r10 = fma((-1.3529409805383843), r2, 0.47999998927116394)
			r27 = fma(0, r2, 1.0099999904632568)
			r28 = fma((-1.3529409805383843), r2, 0.47999998927116394)
			r2 = (r3 + (-0.68999999761581421))
			r29 = (0.0 - r21)
			r21 = (r29 + r8)
			r8 = fma(r25, (-2), 2)
			r29 = fma(r25, (-1.0099999904632568), 1.0099999904632568)
			r30 = fma(r25, (-2), 2)
			r31 = (0.0 - r26)
			r32 = fma(r25, r31, r25)
			r25 = (r3 + (-0.34000000357627869))
			r31 = (r13 * 0)
			r13 = fma((-0.99999991234611929), r2, 0.25)
			r33 = fma(0, r2, 1.0099999904632568)
			r34 = fma((-0.99999991234611929), r2, 0.25)
			r2 = (r11 * 0)
			r11 = fma((-2.0555560062697471), r25, 0.85000002384185791)
			r35 = fma(0, r25, 1.0099999904632568)
			r36 = fma((-2.0555560062697471), r25, 0.85000002384185791)
			r25 = fma(r31, 2.0, 0)
			r31 = (r24 < 0.0)
			r37 = (r31 and 1.0 or 0.0)
			r31 = fma(r2, 2.0, 0)
			r2 = (r24 > 0.0)
			r24 = (r2 and 1.0 or 0.0)
			r2 = (r12 * 0)
			r12 = (0.0 - r37)
			r37 = (r12 + r24)
			r12 = (r3 >= 0.34000000357627869)
			r24 = (r12 and 1.0 or 0.0)
			r12 = fma(r2, 2.0, 0)
			r2 = fma(r17, r32, r8)
			r8 = (0.0 - r24)
			r17 = fma(r26, r8, r26)
			r8 = fma(r19, r32, r30)
			r30 = (r37 * 0)
			r37 = (r3 >= 0.51999998092651367)
			r19 = (r37 and 1.0 or 0.0)
			r37 = fma(r18, r32, r29)
			r32 = fma(r14, r17, r2)
			r14 = A.InitRotateAttr[1]
			r2 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r18 = (r21 * 0)
			r21 = (r7 * 0)
			r7 = fma(r16, r17, r8)
			r8 = (0.0 - r19)
			r16 = fma(r24, r8, r24)
			r8 = (r25 * r30)
			r24 = fma(r15, r17, r37)
			r15 = fma(r36, r16, r7)
			r36 = fma(r8, (-2.0), r25)
			r8 = fma(r11, r16, r32)
			r32 = (r12 * r18)
			r11 = fma(r35, r16, r24)
			r24 = (r30 * r14)
			r30 = (r18 * r2)
			r18 = fma(r32, (-2.0), r12)
			r32 = fma(r24, (-2.0), r14)
			r14 = (r21 * r29)
			r24 = (r31 * r21)
			r21 = (r1 + D[2][4])
			r12 = fma(r30, (-2.0), r2)
			r2 = fma(r14, (-2.0), r29)
			r29 = A.LocalVecAttr[1]
			r14 = A.LocalVecAttr[2]
			r30 = A.LocalVecAttr[3]
			r16 = fma(r24, (-2.0), r31)
			r24 = (r3 >= 0.68999999761581421)
			r31 = (r24 and 1.0 or 0.0)
			r24 = (r21 * r21)
			r35 = (0.0 - r31)
			r25 = fma(r19, r35, r19)
			r35 = (r24 * 0)
			r24 = fma(r10, r25, r8)
			r10 = fma(r27, r25, r11)
			r27 = (r35 * 0.5)
			r11 = (r27 * (-1))
			r27 = (r35 * 0.5)
			r8 = (r27 * 0)
			r27 = fma(r28, r25, r15)
			r15 = (r9 + (-0.5))
			r9 = (r35 * 0.5)
			r35 = (r9 * 0)
			r9 = A.ScaleAttr[4]
			r25 = fma(r15, 0, r12)
			r12 = (r3 >= 0.86000001430511475)
			r15 = (r12 and 1.0 or 0.0)
			r12 = (r4 + (-0.5))
			r4 = (r5 + (-0.5))
			r5 = fma(r21, r29, r35)
			r29 = fma(r21, r14, r11)
			r14 = (0.0 - r15)
			r11 = fma(r31, r14, r31)
			r14 = fma(r12, 0, r32)
			r12 = A.LocalPosAttr[1]
			r32 = A.LocalPosAttr[2]
			r31 = A.LocalPosAttr[3]
			r35 = (r3 >= 1)
			r3 = (r35 and 1.0 or 0.0)
			r35 = fma(r21, r30, r8)
			r8 = fma(r33, r11, r10)
			r33 = fma(r13, r11, r24)
			r13 = (0.0 - r3)
			r24 = fma(r15, r13, r15)
			r13 = fma(r34, r11, r27)
			r11 = fma(r4, 0, r2)
			r2 = fma(r22, r24, r8)
			r8 = fma(r23, r24, r13)
			r13 = fma(r20, r24, r33)
			r20 = fma(r5, r9, r12)
			r12 = fma(r29, r9, r32)
			r29 = fma(r16, r1, r11)
			r11 = fma(r18, r1, r25)
			r25 = fma(r36, r1, r14)
			r14 = fma(r35, r9, r31)
			r35 = A.ScaleAttr[2]
			r31 = A.ScaleAttr[3]
			r9 = fma(r3, 0, r13)
			r13 = fma(r3, 1.0099999904632568, r2)
			r2 = fma(r3, 0, r8)
			r8 = (r6 * r9)
			r9 = (r13 * r35)
			r35 = (r20 * D[6][1])
			r13 = (r20 * D[4][1])
			r6 = sin(r11)
			r3 = (r20 * D[5][1])
			r20 = cos(r29)
			r1 = fma(r12, D[6][2], r35)
			r35 = cos(r25)
			r36 = fma(r12, D[4][2], r13)
			r13 = sin(r25)
			r25 = cos(r11)
			r11 = (r2 * r31)
			r31 = fma(r12, D[5][2], r3)
			r12 = fma(r14, D[6][3], r1)
			K[28] = (r20 * r6)
			r1 = (r6 * r35)
			r3 = (r6 * r13)
			r6 = sin(r29)
			K[24] = (r20 * r13)
			r29 = (r13 * r25)
			r13 = fma(r14, D[4][3], r36)
			K[20] = (r20 * r35)
			r36 = fma(r14, D[5][3], r31)
			r31 = (r35 * r25)
			K[25] = (r20 * r25)
			K[17] = (r8 * D[3][2])
			r8 = (0.0 - r1)
			K[16] = fma(r6, r29, r8)
			r8 = (0.0 - r29)
			K[19] = fma(r6, r1, r8)
			K[18] = fma(r6, r31, r3)
			K[27] = fma(r6, r3, r31)
			K[14] = (r11 * D[3][4])
			K[10] = (r9 * D[3][3])
			K[26] = (0.0 - r6)
			K[22] = (r13 + D[4][4])
			K[21] = (r36 + D[5][4])
			K[12] = (r12 + D[6][4])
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
			r5 = (K[17] * r6)
			r6 = (K[14] * r7)
			r7 = (K[10] * r8)
			r8 = (r7 * K[26])
			r9 = (r7 * K[24])
			r10 = (r7 * K[20])
			r11 = fma(r5, K[25], r8)
			r8 = (0.0 * r7)
			r7 = fma(r5, K[16], r9)
			r9 = fma(r5, K[18], r10)
			r10 = fma(0.0, r5, r8)
			r5 = fma(K[28], r6, r11)
			r11 = fma(K[27], r6, r7)
			r7 = fma(K[19], r6, r9)
			r9 = (0.0 + r5)
			r5 = (r9 * K[30])
			r8 = (0.0 + r7)
			r7 = (r9 * K[8])
			r12 = (r9 * K[29])
			r9 = fma(r8, K[9], r5)
			r5 = fma(r8, K[11], r7)
			r7 = fma(r8, K[23], r12)
			r12 = (0.0 + r11)
			r11 = fma(r12, K[13], r9)
			r9 = fma(r12, K[15], r5)
			r5 = fma(r12, K[7], r7)
			r7 = fma(0.0, r6, r10)
			r10 = (r7 + 1.0)
			r7 = fma(K[22], r10, r11)
			r11 = fma(K[21], r10, r5)
			r5 = (r7 * W[9][1])
			r6 = (r7 * W[11][1])
			r12 = (r7 * W[10][1])
			r8 = (r7 * W[8][1])
			r7 = fma(K[12], r10, r9)
			r10 = fma(r11, W[9][2], r5)
			r5 = fma(r11, W[11][2], r6)
			r6 = fma(r11, W[10][2], r12)
			r12 = fma(r11, W[8][2], r8)
			r8 = fma(r7, W[9][3], r10)
			r10 = fma(r7, W[11][3], r5)
			r5 = fma(r7, W[10][3], r6)
			r6 = fma(r7, W[8][3], r12)
			r7 = (r8 + W[9][4])
			r8 = (r10 + W[11][4])
			r10 = (r5 + W[10][4])
			r5 = (r6 + W[8][4])
			r2 = r5
			r4 = r7
			r1 = r10
			r3 = r8
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

