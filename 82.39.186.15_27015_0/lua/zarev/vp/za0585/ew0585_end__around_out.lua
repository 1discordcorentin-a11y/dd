-- oink.industries
-- lua source: lua/zarev/vp/za0585/ew0585_end__around_out.lua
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
			r7 = A.ScaleAttr[4]
			r8 = (r4 + r5)
			r9 = (r5 + r2)
			r10 = (r4 + r2)
			r11 = fma(r8, 0.5, (-0.5))
			r8 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = (r4 * 2.0)
			r12 = floor(r10)
			r10 = (r12 < 0.0)
			r13 = (r10 and 1.0 or 0.0)
			r10 = (r12 > 0.0)
			r12 = (r10 and 1.0 or 0.0)
			r10 = (r3 + (-0.10000000149011612))
			r14 = fma(1.0625005500624334, r10, 1.2899999618530273)
			r15 = fma(1.0625005500624334, r10, 1.2899999618530273)
			r16 = fma(1.0625005500624334, r10, 1.2899999618530273)
			r10 = (r2 * 2.0)
			r17 = (r5 * 2.0)
			r18 = floor(r10)
			r10 = floor(r17)
			r17 = (r3 + 0)
			r19 = (r3 + (-0.25999999046325684))
			r20 = (0.0 - r13)
			r13 = (r20 + r12)
			r20 = (r1 + D[2][4])
			r12 = (r3 + (-0.44999998807907104))
			r21 = fma(r17, 2.8999995753169121, 1)
			r22 = fma(r17, 2.8999995753169121, 1)
			r23 = fma(r17, 2.8999995753169121, 1)
			r17 = fma(0.47368376472979806, r19, 1.4600000381469727)
			r24 = fma(0.47368376472979806, r19, 1.4600000381469727)
			r25 = fma(0.47368376472979806, r19, 1.4600000381469727)
			r19 = (r18 < 0.0)
			r26 = (r19 and 1.0 or 0.0)
			r19 = (r3 >= 0)
			r27 = (r19 and 1.0 or 0.0)
			r19 = (r10 < 0.0)
			r28 = (r19 and 1.0 or 0.0)
			r19 = (r20 * r20)
			r29 = (r10 > 0.0)
			r10 = (r29 and 1.0 or 0.0)
			r29 = fma(0.20000002167441583, r12, 1.5499999523162842)
			r30 = (r3 >= 0.10000000149011612)
			r31 = (r30 and 1.0 or 0.0)
			r30 = fma(0.20000002167441583, r12, 1.5499999523162842)
			r32 = (r18 > 0.0)
			r18 = (r32 and 1.0 or 0.0)
			r32 = fma(0.20000002167441583, r12, 1.5499999523162842)
			r12 = (0.0 - r28)
			r28 = (r12 + r10)
			r10 = fma(r27, (-1), 1)
			r12 = fma(r27, (-1), 1)
			r33 = fma(r27, (-1), 1)
			r34 = (0.0 - r26)
			r26 = (r34 + r18)
			r34 = A.LocalVecAttr[1]
			r18 = A.LocalVecAttr[2]
			r35 = A.LocalVecAttr[3]
			r36 = (0.0 - r31)
			r37 = fma(r27, r36, r27)
			r36 = A.LocalPosAttr[1]
			r27 = A.LocalPosAttr[2]
			r38 = A.LocalPosAttr[3]
			r39 = (r19 * 0)
			r19 = (r11 * 0)
			r11 = (r8 * 0)
			r8 = (r9 * 0)
			r9 = fma(r22, r37, r12)
			r22 = fma(r21, r37, r10)
			r21 = fma(r19, 2.0, 0)
			r19 = fma(r11, 2.0, 0)
			r11 = (r39 * 0.5)
			r10 = (r11 * 0)
			r11 = (r39 * 0.5)
			r12 = (r11 * (-1))
			r11 = fma(r8, 2.0, 0)
			r8 = (r39 * 0.5)
			r39 = (r8 * 0)
			r8 = fma(r20, r34, r10)
			r34 = (r26 * 0)
			r26 = fma(r20, r18, r12)
			r18 = fma(r23, r37, r33)
			r33 = fma(r20, r35, r39)
			r35 = A.InitRotateAttr[1]
			r20 = A.InitRotateAttr[2]
			r39 = A.InitRotateAttr[3]
			r37 = (r3 >= 0.25999999046325684)
			r23 = (r37 and 1.0 or 0.0)
			r37 = fma(r8, r7, r36)
			r8 = (r3 >= 0.44999998807907104)
			r36 = (r8 and 1.0 or 0.0)
			r8 = fma(r26, r7, r27)
			r26 = (r28 * 0)
			r28 = fma(r33, r7, r38)
			r38 = (0.0 - r23)
			r7 = fma(r31, r38, r31)
			r38 = (r37 * D[4][1])
			r31 = (r37 * D[5][1])
			r33 = (r37 * D[6][1])
			r37 = (0.0 - r36)
			r27 = fma(r23, r37, r23)
			r37 = (r21 * r26)
			r23 = fma(r15, r7, r9)
			r15 = fma(r8, D[4][2], r38)
			r38 = fma(r8, D[5][2], r31)
			r31 = fma(r8, D[6][2], r33)
			r8 = fma(r14, r7, r22)
			r22 = fma(r16, r7, r18)
			r18 = fma(r24, r27, r23)
			r24 = fma(r28, D[4][3], r15)
			r15 = fma(r28, D[5][3], r38)
			r38 = fma(r28, D[6][3], r31)
			r28 = fma(r37, (-2.0), r21)
			r37 = fma(r17, r27, r8)
			r17 = (r19 * r34)
			K[21] = (r24 + D[4][4])
			K[22] = (r15 + D[5][4])
			r15 = fma(r25, r27, r22)
			r25 = (r3 >= 1)
			r3 = (r25 and 1.0 or 0.0)
			r25 = (r13 * 0)
			r13 = (r34 * r20)
			r34 = (0.0 - K[21])
			r22 = (r34 + W[17][1])
			K[18] = (r38 + D[6][4])
			r38 = (0.0 - K[22])
			r34 = (r38 + W[17][2])
			r38 = (r26 * r35)
			r26 = (r11 * r25)
			r27 = fma(r13, (-2.0), r20)
			r13 = A.ScaleAttr[2]
			r20 = (r22 * r22)
			r24 = (0.0 - K[18])
			r8 = (r24 + W[17][3])
			r24 = (r25 * r39)
			r25 = fma(r38, (-2.0), r35)
			r35 = (0.0 - r3)
			r38 = fma(r36, r35, r36)
			r36 = A.ScaleAttr[3]
			r35 = fma(r34, r34, r20)
			r20 = (r2 + (-0.5))
			r2 = fma(r24, (-2.0), r39)
			r24 = (r4 + (-0.5))
			r4 = fma(r29, r38, r37)
			r37 = fma(r30, r38, r18)
			r30 = fma(r8, r8, r35)
			r35 = fma(r32, r38, r15)
			r32 = rsq(r30)
			r30 = fma(r24, 0, r25)
			r24 = fma(r3, 1.6599999666213989, r4)
			r4 = fma(r3, 1.6599999666213989, r37)
			r37 = (r5 + (-0.5))
			r5 = fma(r26, (-2.0), r11)
			r11 = fma(r3, 1.6599999666213989, r35)
			r3 = fma(r28, r1, r30)
			r28 = (r6 * r24)
			r6 = (r4 * r13)
			r13 = fma(r20, 0, r2)
			r2 = fma(r17, (-2.0), r19)
			r19 = fma(r37, 0, r27)
			K[19] = (r8 * r32)
			K[10] = (r22 * r32)
			K[9] = (r34 * r32)
			r34 = (r11 * r36)
			r11 = sin(r3)
			r36 = (0.0 - W[1][2])
			r32 = (K[19] * r36)
			K[17] = (r28 * D[3][2])
			r28 = (0.0 - W[1][3])
			r36 = (K[10] * r28)
			r28 = fma(r5, r1, r13)
			r5 = fma(r2, r1, r19)
			K[27] = (r6 * D[3][3])
			r6 = cos(r3)
			r3 = (0.0 - W[1][3])
			r1 = (0.0 - r32)
			r32 = fma(K[9], r3, r1)
			r1 = (0.0 - W[1][1])
			r3 = (K[9] * r1)
			r1 = (0.0 - W[1][1])
			r19 = (0.0 - r36)
			r36 = fma(K[19], r1, r19)
			r1 = cos(r28)
			r19 = (r32 * r32)
			r2 = sin(r28)
			r28 = (0.0 - W[1][2])
			r13 = (0.0 - r3)
			r3 = fma(K[10], r28, r13)
			r13 = cos(r5)
			r28 = sin(r5)
			K[11] = (r34 * D[3][4])
			r34 = fma(r36, r36, r19)
			r19 = fma(r3, r3, r34)
			K[15] = (r1 * r11)
			r34 = rsq(r19)
			K[16] = (r1 * r6)
			r19 = (r11 * r13)
			r5 = (r11 * r28)
			r11 = (r6 * r13)
			K[13] = (r1 * r13)
			K[28] = (0.0 - r2)
			r13 = (r6 * r28)
			K[23] = (r1 * r28)
			K[29] = fma(r2, r11, r5)
			K[20] = (r36 * r34)
			r36 = (0.0 - r13)
			K[30] = fma(r2, r19, r36)
			K[7] = (r32 * r34)
			r32 = (0.0 - r19)
			K[25] = fma(r2, r13, r32)
			K[26] = (r3 * r34)
			r3 = (K[19] * K[20])
			r34 = (K[9] * K[7])
			K[8] = fma(r2, r5, r11)
			r2 = (K[10] * K[26])
			r11 = (0.0 - r3)
			K[14] = fma(K[9], K[26], r11)
			r11 = (0.0 - r34)
			K[12] = fma(K[10], K[20], r11)
			r11 = (0.0 - r2)
			K[24] = fma(K[19], K[7], r11)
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
			r6 = (K[17] * r8)
			r8 = (K[27] * r5)
			r5 = (K[11] * r7)
			r7 = (r8 * K[28])
			r9 = (r8 * K[16])
			r10 = (r8 * K[15])
			r8 = fma(r6, K[13], r7)
			r7 = fma(r6, K[29], r9)
			r9 = fma(K[23], r5, r8)
			r8 = fma(r6, K[30], r10)
			r6 = fma(K[25], r5, r7)
			r7 = (K[7] * r9)
			r10 = (K[26] * r9)
			r11 = (K[20] * r9)
			r9 = fma(K[8], r5, r8)
			r5 = fma(K[14], r6, r7)
			r7 = fma(K[24], r6, r11)
			r11 = fma(K[12], r6, r10)
			r10 = fma(K[10], r9, r5)
			r5 = fma(K[9], r9, r7)
			r7 = (0.0 + r10)
			r10 = fma(K[19], r9, r11)
			r9 = (0.0 + r5)
			r5 = (K[21] + r7)
			r7 = (0.0 + r10)
			r10 = (K[22] + r9)
			r9 = (r5 * W[0][1])
			r11 = (K[18] + r7)
			r7 = (r5 * W[1][1])
			r6 = (r5 * W[2][1])
			r8 = fma(r10, W[0][2], r9)
			r9 = fma(r10, W[1][2], r7)
			r7 = fma(r10, W[2][2], r6)
			r6 = fma(r11, W[0][3], r8)
			r8 = (r5 * W[3][1])
			r12 = fma(r11, W[1][3], r9)
			r9 = fma(r11, W[2][3], r7)
			r7 = (r6 + W[0][4])
			r6 = fma(r10, W[3][2], r8)
			r8 = (r12 + W[1][4])
			r12 = (r9 + W[2][4])
			r9 = (r7 * W[7][1])
			r13 = fma(r11, W[3][3], r6)
			r6 = (r12 + 0.05000000074505806)
			r12 = fma(r8, W[7][2], r9)
			r9 = (r7 * W[6][1])
			r7 = (r13 + W[3][4])
			r13 = fma(r6, W[7][3], r12)
			r12 = fma(r8, W[6][2], r9)
			r8 = (r5 * W[11][1])
			r9 = (r5 * W[9][1])
			r14 = (r5 * W[8][1])
			r5 = fma(r7, W[7][4], r13)
			r13 = (1.0 / r5)
			r5 = fma(r6, W[6][3], r12)
			r6 = fma(r10, W[11][2], r8)
			r8 = fma(r10, W[9][2], r9)
			r9 = fma(r10, W[8][2], r14)
			r14 = fma(r7, W[6][4], r5)
			r5 = fma(r11, W[11][3], r6)
			r6 = fma(r11, W[9][3], r8)
			r8 = fma(r11, W[8][3], r9)
			r11 = (r14 * r13)
			r13 = (r5 + W[11][4])
			r5 = (r8 + W[8][4])
			r8 = (r6 + W[9][4])
			r6 = (r11 * r13)
			r3 = r5
			r2 = r8
			r1 = r6
			r4 = r13
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

