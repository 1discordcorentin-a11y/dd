-- oink.industries
-- lua source: lua/zarev/vp/za0585/ew0585_end__around_in_line.lua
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
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40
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
			r10 = (r4 * 2.0)
			r11 = fma(r7, 0.5, (-0.5))
			r7 = fma(r8, 0.5, (-0.5))
			r8 = fma(r9, 0.5, (-0.5))
			r9 = floor(r10)
			r10 = (r1 + D[2][4])
			r12 = A.ScaleAttr[4]
			r13 = (r5 * 2.0)
			r14 = floor(r13)
			r13 = (r3 + (-0.10000000149011612))
			r15 = (r9 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = (r3 + 0)
			r17 = (r9 > 0.0)
			r9 = (r17 and 1.0 or 0.0)
			r17 = fma(1.0625005500624334, r13, 1.2899999618530273)
			r18 = fma(1.0625005500624334, r13, 1.2899999618530273)
			r19 = fma(1.0625005500624334, r13, 1.2899999618530273)
			r13 = (r2 * 2.0)
			r20 = fma(r15, 2.8999995753169121, 1)
			r21 = floor(r13)
			r13 = (0.0 - r16)
			r16 = (r13 + r9)
			r9 = (r3 + (-0.25999999046325684))
			r13 = fma(r15, 2.8999995753169121, 1)
			r22 = fma(r15, 2.8999995753169121, 1)
			r15 = (r3 + (-0.44999998807907104))
			r23 = (r14 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = fma(0.47368376472979806, r9, 1.4600000381469727)
			r25 = fma(0.47368376472979806, r9, 1.4600000381469727)
			r26 = (r14 > 0.0)
			r14 = (r26 and 1.0 or 0.0)
			r26 = fma(0.47368376472979806, r9, 1.4600000381469727)
			r9 = fma(0.20000002167441583, r15, 1.5499999523162842)
			r27 = (r21 < 0.0)
			r28 = (r27 and 1.0 or 0.0)
			r27 = fma(0.20000002167441583, r15, 1.5499999523162842)
			r29 = (r21 > 0.0)
			r21 = (r29 and 1.0 or 0.0)
			r29 = fma(0.20000002167441583, r15, 1.5499999523162842)
			r15 = (0.0 - r24)
			r24 = (r15 + r14)
			r14 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r30 = A.LocalPosAttr[3]
			r31 = (r3 >= 0)
			r32 = (r31 and 1.0 or 0.0)
			r31 = (0.0 - r28)
			r28 = (r31 + r21)
			r21 = A.LocalVecAttr[1]
			r31 = A.LocalVecAttr[2]
			r33 = A.LocalVecAttr[3]
			r34 = (r7 * 0)
			r7 = (r10 * r10)
			r35 = (r3 >= 0.10000000149011612)
			r36 = (r35 and 1.0 or 0.0)
			r35 = (r8 * 0)
			r8 = fma(r32, (-1), 1)
			r37 = fma(r32, (-1), 1)
			r38 = fma(r32, (-1), 1)
			r39 = fma(r34, 2.0, 0)
			r34 = (0.0 - r36)
			r40 = fma(r32, r34, r32)
			r32 = (r11 * 0)
			r11 = (r7 * 0)
			r7 = fma(r35, 2.0, 0)
			r35 = fma(r20, r40, r8)
			r20 = fma(r32, 2.0, 0)
			r32 = fma(r13, r40, r37)
			r37 = (r11 * 0.5)
			r13 = (r37 * 0)
			r37 = (r11 * 0.5)
			r8 = (r37 * (-1))
			r37 = (r11 * 0.5)
			r11 = (r37 * 0)
			r37 = fma(r10, r21, r13)
			r13 = (r3 >= 0.25999999046325684)
			r21 = (r13 and 1.0 or 0.0)
			r13 = fma(r10, r31, r8)
			r8 = fma(r22, r40, r38)
			r38 = fma(r10, r33, r11)
			r11 = (r28 * 0)
			r28 = fma(r37, r12, r14)
			r37 = (0.0 - r21)
			r14 = fma(r36, r37, r36)
			r36 = fma(r13, r12, r15)
			r13 = A.InitRotateAttr[1]
			r15 = A.InitRotateAttr[2]
			r37 = A.InitRotateAttr[3]
			r33 = (r3 >= 0.44999998807907104)
			r10 = (r33 and 1.0 or 0.0)
			r33 = fma(r38, r12, r30)
			r38 = (r24 * 0)
			r24 = (r28 * D[4][1])
			r12 = fma(r17, r14, r35)
			r17 = A.ScaleAttr[3]
			r35 = (r28 * D[5][1])
			r30 = (0.0 - r10)
			r22 = fma(r21, r30, r21)
			r21 = fma(r18, r14, r32)
			r32 = fma(r19, r14, r8)
			r8 = fma(r36, D[4][2], r24)
			r24 = (r28 * D[6][1])
			r28 = (r39 * r11)
			r19 = fma(r25, r22, r12)
			r25 = fma(r36, D[5][2], r35)
			r35 = fma(r26, r22, r32)
			r26 = fma(r33, D[4][3], r8)
			r8 = fma(r36, D[6][2], r24)
			r36 = (r20 * r38)
			r24 = (r16 * 0)
			r16 = fma(r33, D[5][3], r25)
			r25 = fma(r28, (-2.0), r39)
			r39 = A.ScaleAttr[2]
			K[24] = (r26 + D[4][4])
			r26 = fma(r33, D[6][3], r8)
			r33 = fma(r36, (-2.0), r20)
			r20 = (r3 >= 1)
			r3 = (r20 and 1.0 or 0.0)
			K[22] = (r16 + D[5][4])
			r16 = (r7 * r24)
			r20 = (0.0 - K[24])
			r36 = (r20 + W[17][1])
			K[28] = (r26 + D[6][4])
			r26 = (r38 * r13)
			r38 = (0.0 - r3)
			r20 = fma(r10, r38, r10)
			r10 = (0.0 - K[22])
			r38 = (r10 + W[17][2])
			r10 = fma(r16, (-2.0), r7)
			r16 = (r36 * r36)
			r7 = (0.0 - K[28])
			r8 = (r7 + W[17][3])
			r7 = (r11 * r15)
			r11 = fma(r9, r20, r19)
			r9 = (r24 * r37)
			r24 = fma(r26, (-2.0), r13)
			r13 = fma(r38, r38, r16)
			r16 = fma(r23, r22, r21)
			r21 = (r4 + (-0.5))
			r4 = fma(r7, (-2.0), r15)
			r15 = fma(r9, (-2.0), r37)
			r9 = (r2 + (-0.5))
			r2 = fma(r8, r8, r13)
			r13 = (r5 + (-0.5))
			r5 = rsq(r2)
			r2 = fma(r21, 0, r24)
			r24 = fma(r27, r20, r16)
			r16 = fma(r3, 1.6599999666213989, r11)
			r11 = fma(r9, 0.52359879016876221, r15)
			r9 = fma(r13, 0, r4)
			r13 = fma(r29, r20, r35)
			r29 = fma(r3, 1.6599999666213989, r24)
			r24 = (r6 * r16)
			r16 = fma(r33, r1, r2)
			r2 = fma(r10, r1, r11)
			r10 = fma(r25, r1, r9)
			K[13] = (r8 * r5)
			K[27] = (r36 * r5)
			K[9] = (r38 * r5)
			r5 = (r29 * r39)
			K[11] = (r24 * D[3][2])
			r24 = fma(r3, 1.6599999666213989, r13)
			r13 = (0.0 - W[1][2])
			r3 = (K[13] * r13)
			r13 = (0.0 - W[1][3])
			r29 = (K[27] * r13)
			K[14] = (r5 * D[3][3])
			r5 = (r24 * r17)
			r24 = cos(r2)
			r17 = (0.0 - W[1][3])
			r13 = (0.0 - r3)
			r3 = fma(K[9], r17, r13)
			r17 = (0.0 - W[1][1])
			r13 = (K[9] * r17)
			r17 = (0.0 - W[1][1])
			r39 = (0.0 - r29)
			r29 = fma(K[13], r17, r39)
			r39 = cos(r16)
			r17 = (r3 * r3)
			r38 = sin(r16)
			K[8] = (r5 * D[3][4])
			r5 = sin(r10)
			r16 = (0.0 - W[1][2])
			r36 = (0.0 - r13)
			r13 = fma(K[27], r16, r36)
			r36 = cos(r10)
			r10 = sin(r2)
			r2 = fma(r29, r29, r17)
			r17 = fma(r13, r13, r2)
			K[16] = (r24 * r39)
			r2 = rsq(r17)
			r17 = (r39 * r5)
			r16 = (r39 * r36)
			r39 = (r38 * r5)
			K[29] = (r24 * r36)
			K[15] = (0.0 - r10)
			K[21] = (r38 * r24)
			r8 = (r38 * r36)
			K[23] = (r24 * r5)
			K[18] = fma(r10, r16, r39)
			K[20] = (r29 * r2)
			r29 = (0.0 - r17)
			K[30] = fma(r10, r8, r29)
			K[7] = (r3 * r2)
			K[19] = (r13 * r2)
			r13 = (0.0 - r8)
			K[26] = fma(r10, r17, r13)
			r13 = (K[13] * K[20])
			K[10] = fma(r10, r39, r16)
			r16 = (K[27] * K[19])
			r39 = (0.0 - r13)
			K[12] = fma(K[9], K[19], r39)
			r39 = (K[9] * K[7])
			r13 = (0.0 - r16)
			K[17] = fma(K[13], K[7], r13)
			r13 = (0.0 - r39)
			K[25] = fma(K[27], K[20], r13)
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
		r2 = 0
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 1
			r3 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[11] * r8)
			r8 = (K[14] * r5)
			r5 = (K[8] * r7)
			r7 = (r8 * K[15])
			r9 = (r8 * K[16])
			r10 = fma(r6, K[29], r7)
			r7 = (r8 * K[21])
			r8 = fma(r6, K[18], r9)
			r9 = fma(K[23], r5, r10)
			r10 = fma(r6, K[30], r7)
			r7 = fma(K[26], r5, r8)
			r8 = (K[7] * r9)
			r6 = (K[19] * r9)
			r11 = (K[20] * r9)
			r9 = fma(K[10], r5, r10)
			r10 = fma(K[12], r7, r8)
			r8 = fma(K[17], r7, r11)
			r11 = fma(K[27], r9, r10)
			r10 = fma(K[25], r7, r6)
			r6 = fma(K[9], r9, r8)
			r8 = (0.0 + r11)
			r11 = fma(K[13], r9, r10)
			r10 = (0.0 + r6)
			r6 = (K[24] + r8)
			r8 = (0.0 + r11)
			r11 = (K[22] + r10)
			r10 = (r6 * W[0][1])
			r9 = (K[28] + r8)
			r8 = (r6 * W[1][1])
			r7 = (r6 * W[2][1])
			r5 = fma(r11, W[0][2], r10)
			r10 = fma(r11, W[1][2], r8)
			r8 = fma(r11, W[2][2], r7)
			r7 = fma(r9, W[0][3], r5)
			r5 = (r6 * W[3][1])
			r12 = fma(r9, W[1][3], r10)
			r10 = fma(r9, W[2][3], r8)
			r8 = (r7 + W[0][4])
			r7 = fma(r11, W[3][2], r5)
			r5 = (r12 + W[1][4])
			r12 = (r10 + W[2][4])
			r10 = (r8 * W[7][1])
			r13 = fma(r9, W[3][3], r7)
			r7 = (r12 + 0.05000000074505806)
			r12 = fma(r5, W[7][2], r10)
			r10 = (r8 * W[6][1])
			r8 = (r6 * W[11][1])
			r14 = (r13 + W[3][4])
			r13 = fma(r7, W[7][3], r12)
			r12 = fma(r5, W[6][2], r10)
			r5 = (r6 * W[9][1])
			r10 = (r6 * W[8][1])
			r6 = fma(r11, W[11][2], r8)
			r8 = fma(r14, W[7][4], r13)
			r13 = fma(r7, W[6][3], r12)
			r12 = (1.0 / r8)
			r8 = fma(r11, W[9][2], r5)
			r5 = fma(r11, W[8][2], r10)
			r11 = fma(r9, W[11][3], r6)
			r6 = fma(r14, W[6][4], r13)
			r13 = fma(r9, W[9][3], r8)
			r8 = fma(r9, W[8][3], r5)
			r5 = (r11 + W[11][4])
			r11 = (r6 * r12)
			r6 = (r13 + W[9][4])
			r13 = (r8 + W[8][4])
			r8 = (r11 * r5)
			r3 = r13
			r2 = r6
			r1 = r8
			r4 = r5
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

