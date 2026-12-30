-- oink.industries
-- lua source: lua/zarev/vp/za0412/ew0412_charge__edge_aura.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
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
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r7 = (r4 + r5)
			r8 = (r5 + r2)
			r9 = (r4 + r2)
			r10 = fma(r7, 0.5, (-0.5))
			r7 = fma(r8, 0.5, (-0.5))
			r8 = fma(r9, 0.5, (-0.5))
			r9 = (r4 * 2.0)
			r11 = floor(r9)
			r9 = (r3 + (-0.69999998807907104))
			r12 = (r11 < 0.0)
			r13 = (r12 and 1.0 or 0.0)
			r12 = (r11 > 0.0)
			r11 = (r12 and 1.0 or 0.0)
			r12 = (r3 + 0)
			r14 = (r3 + (-0.33000001311302185))
			r15 = (0.0 - r13)
			r13 = (r15 + r11)
			r11 = (r3 + (-0.40999999642372131))
			r15 = fma(r12, 0.94117643965156883, 0)
			r16 = fma(r12, 0.94117643965156883, 0)
			r17 = fma(r12, 0.94117643965156883, 0)
			r12 = fma(3.6250006519259381, r14, 0.41999998688697815)
			r18 = fma(3.6250006519259381, r14, 0.41999998688697815)
			r19 = fma(3.6250006519259381, r14, 0.41999998688697815)
			r14 = fma(1.8571429787850018, r11, 0.70999997854232788)
			r20 = fma(1.8571429787850018, r11, 0.70999997854232788)
			r21 = fma(1.8571429787850018, r11, 0.70999997854232788)
			r11 = (r5 * 2.0)
			r22 = (r2 * 2.0)
			r23 = floor(r11)
			r11 = floor(r22)
			r22 = (r3 + (-0.17000000178813934))
			r24 = (r3 + (-0.57999998331069946))
			r25 = (r3 >= 0.17000000178813934)
			r26 = (r25 and 1.0 or 0.0)
			r25 = fma(1.6249998253770295, r22, 0.15999999642372131)
			r27 = fma(1.6249998253770295, r22, 0.15999999642372131)
			r28 = fma(1.6249998253770295, r22, 0.15999999642372131)
			r22 = (r3 + (-0.47999998927116394))
			r29 = fma(r9, 0.16666669978035689, 0.94999998807907104)
			r30 = fma(r9, 0.16666669978035689, 0.94999998807907104)
			r31 = fma(r9, 0.16666669978035689, 0.94999998807907104)
			r9 = (r11 < 0.0)
			r32 = (r9 and 1.0 or 0.0)
			r9 = fma(0.2499997516473233, r24, 0.92000001668930054)
			r33 = fma(0.80000047683718667, r22, 0.8399999737739563)
			r34 = fma(0.80000047683718667, r22, 0.8399999737739563)
			r35 = fma(0.80000047683718667, r22, 0.8399999737739563)
			r22 = fma(0.2499997516473233, r24, 0.92000001668930054)
			r36 = (r23 < 0.0)
			r37 = (r36 and 1.0 or 0.0)
			r36 = fma(0.2499997516473233, r24, 0.92000001668930054)
			r24 = (r23 > 0.0)
			r23 = (r24 and 1.0 or 0.0)
			r24 = (r11 > 0.0)
			r11 = (r24 and 1.0 or 0.0)
			r24 = (r3 >= 0)
			r38 = (r24 and 1.0 or 0.0)
			r24 = (r7 * 0)
			r7 = (0.0 - r37)
			r37 = (r7 + r23)
			r23 = (0.0 - r32)
			r32 = (r23 + r11)
			r23 = fma(r38, 0, 0)
			r11 = (0.0 - r26)
			r7 = fma(r38, r11, r38)
			r11 = fma(r24, 2.0, 0)
			r24 = fma(r38, 0, 0)
			r39 = fma(r15, r7, r23)
			r15 = (r8 * 0)
			r8 = fma(r38, 0, 0)
			r38 = fma(r16, r7, r24)
			r16 = fma(r15, 2.0, 0)
			r15 = fma(r17, r7, r8)
			r17 = (r37 * 0)
			r37 = (r3 >= 0.33000001311302185)
			r8 = (r37 and 1.0 or 0.0)
			r37 = (r10 * 0)
			r10 = (0.0 - r8)
			r7 = fma(r26, r10, r26)
			r26 = fma(r37, 2.0, 0)
			r37 = (r3 >= 0.40999999642372131)
			r10 = (r37 and 1.0 or 0.0)
			r37 = fma(r25, r7, r39)
			r25 = (0.0 - r10)
			r39 = fma(r8, r25, r8)
			r8 = (r32 * 0)
			r32 = fma(r28, r7, r15)
			r15 = fma(r27, r7, r38)
			r7 = A.InitRotateAttr[1]
			r27 = A.InitRotateAttr[2]
			r38 = A.InitRotateAttr[3]
			r28 = (r13 * 0)
			r13 = fma(r12, r39, r37)
			r12 = fma(r19, r39, r32)
			r32 = (r26 * r17)
			r19 = fma(r18, r39, r15)
			r39 = (r11 * r8)
			r18 = fma(r32, (-2.0), r26)
			r26 = (r16 * r28)
			r32 = fma(r39, (-2.0), r11)
			r39 = fma(r26, (-2.0), r16)
			r26 = (r17 * r7)
			r17 = (r8 * r27)
			r8 = (r28 * r38)
			r28 = (r1 + D[2][4])
			r16 = fma(r26, (-2.0), r7)
			r26 = fma(r17, (-2.0), r27)
			r17 = fma(r8, (-2.0), r38)
			r8 = (r3 >= 0.47999998927116394)
			r38 = (r8 and 1.0 or 0.0)
			r8 = A.LocalVecAttr[1]
			r27 = A.LocalVecAttr[2]
			r7 = A.LocalVecAttr[3]
			r11 = (r28 * r28)
			r15 = (0.0 - r38)
			r37 = fma(r10, r15, r10)
			r10 = (r11 * 0)
			r11 = fma(r14, r37, r13)
			r13 = fma(r20, r37, r19)
			r20 = fma(r21, r37, r12)
			r21 = (r4 + (-0.5))
			r4 = (r10 * 0.5)
			r37 = (r4 * 0)
			r4 = (r10 * 0.5)
			r12 = (r4 * (-1))
			r4 = (r10 * 0.5)
			r10 = (r4 * 0)
			r4 = (r3 >= 0.57999998331069946)
			r19 = (r4 and 1.0 or 0.0)
			r4 = A.ScaleAttr[4]
			r14 = fma(r21, 0, r16)
			r16 = A.LocalPosAttr[1]
			r21 = A.LocalPosAttr[2]
			r15 = A.LocalPosAttr[3]
			r25 = (r5 + (-0.5))
			r5 = (0.0 - r19)
			r24 = fma(r38, r5, r38)
			r5 = fma(r28, r8, r37)
			r37 = fma(r25, 0, r26)
			r26 = fma(r33, r24, r11)
			r33 = fma(r34, r24, r13)
			r13 = (r3 >= 0.69999998807907104)
			r34 = (r13 and 1.0 or 0.0)
			r13 = fma(r35, r24, r20)
			r24 = fma(r28, r27, r12)
			r12 = fma(r28, r7, r10)
			r28 = (0.0 - r34)
			r10 = fma(r19, r28, r19)
			r28 = (r2 + (-0.5))
			r2 = fma(r22, r10, r33)
			r22 = fma(r36, r10, r13)
			r36 = fma(r5, r4, r16)
			r16 = fma(r24, r4, r21)
			r21 = fma(r12, r4, r15)
			r12 = fma(r28, 0, r17)
			r17 = fma(r18, r1, r14)
			r18 = fma(r32, r1, r37)
			r32 = fma(r9, r10, r26)
			r9 = fma(r39, r1, r12)
			r1 = (r3 >= 1)
			r3 = (r1 and 1.0 or 0.0)
			r1 = (0.0 - r3)
			r39 = fma(r34, r1, r34)
			r1 = fma(r29, r39, r32)
			r29 = fma(r30, r39, r2)
			r2 = fma(r31, r39, r22)
			r39 = (r36 * D[6][1])
			r31 = A.ScaleAttr[3]
			r22 = (r36 * D[5][1])
			r30 = fma(r3, 1, r29)
			r29 = (r36 * D[4][1])
			r36 = fma(r3, 1, r2)
			r2 = cos(r9)
			r32 = A.ScaleAttr[2]
			r34 = fma(r3, 1, r1)
			r1 = sin(r18)
			r3 = cos(r18)
			r18 = fma(r16, D[4][2], r29)
			r29 = cos(r17)
			r12 = sin(r17)
			r17 = fma(r16, D[5][2], r22)
			r22 = fma(r21, D[4][3], r18)
			r18 = fma(r16, D[6][2], r39)
			r16 = fma(r21, D[5][3], r17)
			r17 = (r3 * r29)
			K[13] = (r2 * r29)
			r39 = (r29 * r1)
			r29 = (r6 * r34)
			r34 = (r12 * r1)
			K[11] = (r2 * r12)
			K[16] = (r22 + D[4][4])
			r22 = (r3 * r12)
			K[9] = (r2 * r3)
			K[32] = (r2 * r1)
			K[10] = sin(r9)
			r9 = fma(r21, D[6][3], r18)
			K[8] = (r16 + D[5][4])
			r16 = (0.0 - K[16])
			r18 = (r16 + W[17][1])
			r16 = (r36 * r31)
			r31 = (r30 * r32)
			K[7] = (r9 + D[6][4])
			r9 = (0.0 - K[8])
			r32 = (r9 + W[17][2])
			r9 = (r18 * r18)
			r30 = (0.0 - r39)
			K[31] = fma(K[10], r22, r30)
			r30 = (0.0 - r22)
			K[26] = fma(K[10], r39, r30)
			r30 = (0.0 - K[7])
			r39 = (r30 + W[17][3])
			r30 = fma(r32, r32, r9)
			K[28] = fma(K[10], r17, r34)
			K[24] = fma(K[10], r34, r17)
			r17 = fma(r39, r39, r30)
			r30 = rsq(r17)
			r34 = sqrt(r17)
			K[23] = (r39 * r30)
			K[19] = (r18 * r30)
			K[17] = (r32 * r30)
			r30 = (0.0 - W[1][2])
			r32 = (K[23] * r30)
			K[15] = (r29 * D[3][2])
			r29 = (0.0 - W[1][3])
			r30 = (K[19] * r29)
			r29 = (0.0 - W[1][3])
			r18 = (0.0 - r32)
			r32 = fma(K[17], r29, r18)
			r29 = (0.0 - W[1][1])
			r18 = (K[17] * r29)
			r29 = (0.0 - W[1][1])
			r39 = (0.0 - r30)
			r30 = fma(K[23], r29, r39)
			r39 = (r32 * r32)
			K[30] = (r31 * D[3][3])
			K[12] = (r16 * D[3][4])
			r16 = (0.0 - W[1][2])
			r31 = (0.0 - r18)
			r18 = fma(K[19], r16, r31)
			r16 = fma(r30, r30, r39)
			K[33] = (r34 > 0)
			r39 = fma(r18, r18, r16)
			r16 = rsq(r39)
			r39 = mn(r34, 0)
			K[25] = (r32 * r16)
			K[29] = (r18 * r16)
			if K[33] then
				K[27] = mx(r34, 100)
			end
			K[20] = (r30 * r16)
			r30 = (K[17] * K[25])
			r16 = (0.0 - r30)
			K[18] = fma(K[19], K[20], r16)
			r16 = (K[23] * K[20])
			r30 = (K[19] * K[29])
			K[14] = (r39 * (1/0))
			r39 = (0.0 - r16)
			K[21] = fma(K[17], K[29], r39)
			r39 = (0.0 - r30)
			K[22] = fma(K[23], K[25], r39)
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
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[15] * r8)
			r8 = (K[30] * r5)
			r5 = (K[12] * r7)
			r7 = (0.0 - r8)
			r9 = (K[10] * r7)
			r7 = (K[13] * r8)
			r10 = (K[11] * r8)
			r8 = fma(K[9], r6, r9)
			r9 = fma(K[28], r6, r7)
			r7 = fma(K[31], r6, r10)
			r6 = r10
			r10 = r9
			if K[33] then
				r6 = K[27]
			end
			r11 = fma(K[32], r5, r8)
			r8 = fma(K[26], r5, r9)
			r9 = r6
			if K[33] then
				r10 = 100
			end
			r12 = r10
			if K[33] then
				r13 = (1.0 / r10)
				r12 = r13
			end
			r13 = (K[29] * r11)
			r10 = (K[20] * r11)
			r14 = (K[25] * r11)
			r11 = fma(K[24], r5, r7)
			r5 = fma(K[18], r8, r13)
			if K[33] then
				r13 = (r6 * r12)
				r9 = r13
			end
			r13 = fma(K[23], r11, r5)
			r5 = fma(K[22], r8, r10)
			r10 = fma(K[21], r8, r14)
			r14 = fma(K[17], r11, r5)
			r5 = fma(K[19], r11, r10)
			r11 = (0.0 + r5)
			r5 = (0.0 + r14)
			r14 = fma(K[14], r11, K[16])
			r10 = r14
			if K[33] then
				r14 = fma(r11, r9, K[16])
				r10 = r14
			end
			r14 = (0.0 + r13)
			r13 = fma(r5, K[14], K[8])
			r11 = r13
			if K[33] then
				r13 = fma(r5, r9, K[8])
				r11 = r13
			end
			r13 = (r10 * W[0][1])
			r5 = fma(r14, K[14], K[7])
			r8 = (r10 * W[1][1])
			r6 = r5
			if K[33] then
				r5 = fma(r14, r9, K[7])
				r6 = r5
			end
			r5 = fma(r11, W[0][2], r13)
			r13 = fma(r11, W[1][2], r8)
			r8 = (r10 * W[2][1])
			r14 = fma(r6, W[0][3], r5)
			r5 = fma(r6, W[1][3], r13)
			r13 = fma(r11, W[2][2], r8)
			r8 = (r14 + W[0][4])
			r14 = (r5 + W[1][4])
			r5 = fma(r6, W[2][3], r13)
			r13 = (r5 + W[2][4])
			r5 = (r13 + 0.57999998331069946)
			r13 = (r10 * W[3][1])
			r9 = (r8 * W[6][1])
			r12 = (r8 * W[7][1])
			r8 = fma(r11, W[3][2], r13)
			r13 = fma(r14, W[7][2], r12)
			r12 = fma(r6, W[3][3], r8)
			r8 = fma(r14, W[6][2], r9)
			r9 = fma(r5, W[7][3], r13)
			r13 = (r12 + W[3][4])
			r12 = (r10 * W[11][1])
			r14 = (r10 * W[9][1])
			r7 = (r10 * W[8][1])
			r10 = fma(r5, W[6][3], r8)
			r8 = fma(r13, W[7][4], r9)
			r9 = (1.0 / r8)
			r8 = fma(r11, W[11][2], r12)
			r12 = fma(r11, W[9][2], r14)
			r14 = fma(r11, W[8][2], r7)
			r11 = fma(r13, W[6][4], r10)
			r13 = fma(r6, W[11][3], r8)
			r8 = fma(r6, W[9][3], r12)
			r12 = fma(r6, W[8][3], r14)
			r6 = (r11 * r9)
			r11 = (r13 + W[11][4])
			r13 = (r8 + W[9][4])
			r8 = (r12 + W[8][4])
			r12 = (r11 * r6)
			r3 = r8
			r4 = r13
			r1 = r12
			r2 = r11
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

