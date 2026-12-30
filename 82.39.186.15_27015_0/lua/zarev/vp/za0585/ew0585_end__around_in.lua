-- oink.industries
-- lua source: lua/zarev/vp/za0585/ew0585_end__around_in.lua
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
			r7 = A.ScaleAttr[4]
			r8 = (r4 * 2.0)
			r9 = (r4 + r5)
			r10 = (r5 + r2)
			r11 = (r4 + r2)
			r12 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = fma(r11, 0.5, (-0.5))
			r11 = floor(r8)
			r8 = (r11 < 0.0)
			r13 = (r8 and 1.0 or 0.0)
			r8 = (r11 > 0.0)
			r11 = (r8 and 1.0 or 0.0)
			r8 = (r5 * 2.0)
			r14 = floor(r8)
			r8 = (0.0 - r13)
			r13 = (r8 + r11)
			r8 = (r2 * 2.0)
			r11 = floor(r8)
			r8 = (r3 + 0)
			r15 = (r3 + (-0.10000000149011612))
			r16 = fma(r8, 2.8999995753169121, 1)
			r17 = fma(r8, 2.8999995753169121, 1)
			r18 = fma(r8, 2.8999995753169121, 1)
			r8 = (r3 + (-0.25999999046325684))
			r19 = fma(1.0625005500624334, r15, 1.2899999618530273)
			r20 = fma(1.0625005500624334, r15, 1.2899999618530273)
			r21 = fma(1.0625005500624334, r15, 1.2899999618530273)
			r15 = (r3 + (-0.44999998807907104))
			r22 = (r14 < 0.0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = fma(0.47368376472979806, r8, 1.4600000381469727)
			r24 = (r11 < 0.0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = fma(0.47368376472979806, r8, 1.4600000381469727)
			r26 = (r14 > 0.0)
			r14 = (r26 and 1.0 or 0.0)
			r26 = fma(0.47368376472979806, r8, 1.4600000381469727)
			r8 = fma(0.20000002167441583, r15, 1.5499999523162842)
			r27 = (r11 > 0.0)
			r11 = (r27 and 1.0 or 0.0)
			r27 = fma(0.20000002167441583, r15, 1.5499999523162842)
			r28 = fma(0.20000002167441583, r15, 1.5499999523162842)
			r15 = A.LocalPosAttr[1]
			r29 = A.LocalPosAttr[2]
			r30 = A.LocalPosAttr[3]
			r31 = (0.0 - r23)
			r23 = (r31 + r14)
			r14 = (r1 + D[2][4])
			r31 = (0.0 - r25)
			r25 = (r31 + r11)
			r31 = A.LocalVecAttr[1]
			r11 = A.LocalVecAttr[2]
			r32 = A.LocalVecAttr[3]
			r33 = (r3 >= 0)
			r34 = (r33 and 1.0 or 0.0)
			r33 = (r9 * 0)
			r9 = (r3 >= 0.10000000149011612)
			r35 = (r9 and 1.0 or 0.0)
			r9 = (r14 * r14)
			r36 = (r10 * 0)
			r10 = fma(r34, (-1), 1)
			r37 = fma(r34, (-1), 1)
			r38 = fma(r34, (-1), 1)
			r39 = fma(r33, 2.0, 0)
			r33 = (0.0 - r35)
			r40 = fma(r34, r33, r34)
			r34 = (r12 * 0)
			r12 = (r9 * 0)
			r9 = fma(r36, 2.0, 0)
			r36 = fma(r16, r40, r10)
			r10 = fma(r34, 2.0, 0)
			r34 = fma(r17, r40, r37)
			r37 = (r12 * 0.5)
			r17 = (r37 * 0)
			r37 = (r12 * 0.5)
			r16 = (r37 * (-1))
			r37 = (r12 * 0.5)
			r12 = (r37 * 0)
			r37 = fma(r14, r31, r17)
			r17 = (r3 >= 0.25999999046325684)
			r31 = (r17 and 1.0 or 0.0)
			r17 = fma(r14, r11, r16)
			r16 = fma(r18, r40, r38)
			r38 = fma(r14, r32, r12)
			r12 = (r25 * 0)
			r25 = fma(r37, r7, r15)
			r15 = (0.0 - r31)
			r37 = fma(r35, r15, r35)
			r35 = fma(r17, r7, r29)
			r29 = A.InitRotateAttr[1]
			r17 = A.InitRotateAttr[2]
			r15 = A.InitRotateAttr[3]
			r14 = (r3 >= 0.44999998807907104)
			r32 = (r14 and 1.0 or 0.0)
			r14 = fma(r38, r7, r30)
			r38 = (r23 * 0)
			r23 = (r25 * D[4][1])
			r30 = fma(r20, r37, r34)
			r20 = (r25 * D[5][1])
			r34 = (0.0 - r32)
			r7 = fma(r31, r34, r31)
			r31 = (r25 * D[6][1])
			r25 = fma(r21, r37, r16)
			r16 = fma(r35, D[4][2], r23)
			r23 = fma(r19, r37, r36)
			r19 = (r13 * 0)
			r13 = fma(r24, r7, r30)
			r24 = fma(r35, D[5][2], r20)
			r20 = A.ScaleAttr[3]
			r30 = fma(r35, D[6][2], r31)
			r35 = fma(r14, D[4][3], r16)
			r16 = fma(r26, r7, r25)
			r26 = fma(r22, r7, r23)
			r23 = (r10 * r38)
			r22 = fma(r14, D[5][3], r24)
			r24 = fma(r14, D[6][3], r30)
			K[24] = (r35 + D[4][4])
			r35 = (r3 >= 1)
			r3 = (r35 and 1.0 or 0.0)
			r35 = (r39 * r12)
			r14 = fma(r23, (-2.0), r10)
			K[8] = (r22 + D[5][4])
			r22 = (r9 * r19)
			r10 = (0.0 - K[24])
			r23 = (r10 + W[17][1])
			K[23] = (r24 + D[6][4])
			r24 = fma(r35, (-2.0), r39)
			r35 = A.ScaleAttr[2]
			r39 = (0.0 - r3)
			r10 = fma(r32, r39, r32)
			r32 = (0.0 - K[8])
			r39 = (r32 + W[17][2])
			r32 = fma(r22, (-2.0), r9)
			r9 = (r23 * r23)
			r22 = (0.0 - K[23])
			r30 = (r22 + W[17][3])
			r22 = (r38 * r29)
			r38 = fma(r27, r10, r26)
			r26 = (r12 * r17)
			r12 = (r19 * r15)
			r19 = fma(r39, r39, r9)
			r9 = fma(r8, r10, r13)
			r13 = fma(r22, (-2.0), r29)
			r22 = fma(r3, 1.6599999666213989, r38)
			r38 = fma(r26, (-2.0), r17)
			r17 = fma(r12, (-2.0), r15)
			r15 = fma(r30, r30, r19)
			r19 = (r2 + (-0.5))
			r2 = rsq(r15)
			r15 = (r4 + (-0.5))
			r4 = (r5 + (-0.5))
			r5 = (r6 * r22)
			r6 = fma(r28, r10, r16)
			r28 = fma(r19, 0.52359879016876221, r17)
			r17 = fma(r15, 0, r13)
			r13 = fma(r4, 0, r38)
			r38 = fma(r3, 1.6599999666213989, r9)
			r9 = fma(r3, 1.6599999666213989, r6)
			r3 = fma(r32, r1, r28)
			K[13] = (r30 * r2)
			K[25] = (r23 * r2)
			K[9] = (r39 * r2)
			r2 = fma(r24, r1, r13)
			K[11] = (r5 * D[3][2])
			r5 = (r38 * r35)
			r35 = (0.0 - W[1][2])
			r38 = (K[13] * r35)
			r35 = (0.0 - W[1][3])
			r24 = (K[25] * r35)
			r35 = fma(r14, r1, r17)
			r17 = (0.0 - W[1][1])
			r1 = (K[9] * r17)
			r17 = sin(r2)
			r14 = (0.0 - W[1][3])
			r13 = (0.0 - r38)
			r38 = fma(K[9], r14, r13)
			r13 = cos(r2)
			r2 = (0.0 - W[1][1])
			r14 = (0.0 - r24)
			r24 = fma(K[13], r2, r14)
			K[7] = (r5 * D[3][3])
			r5 = (r9 * r20)
			r20 = cos(r3)
			r9 = (r38 * r38)
			r14 = (0.0 - W[1][2])
			r2 = (0.0 - r1)
			r1 = fma(K[25], r14, r2)
			r14 = cos(r35)
			r2 = sin(r35)
			K[12] = (r5 * D[3][4])
			r5 = sin(r3)
			r3 = fma(r24, r24, r9)
			r9 = fma(r1, r1, r3)
			K[16] = (r20 * r13)
			r3 = rsq(r9)
			K[18] = (r20 * r17)
			K[19] = (r20 * r14)
			r9 = (r14 * r17)
			r35 = (r14 * r13)
			K[14] = (r2 * r20)
			r20 = (r2 * r17)
			r17 = (r2 * r13)
			K[22] = (0.0 - r5)
			K[20] = fma(r5, r35, r20)
			r2 = (0.0 - r9)
			K[21] = fma(r5, r17, r2)
			r2 = (0.0 - r17)
			K[29] = fma(r5, r9, r2)
			K[30] = (r24 * r3)
			K[26] = (r38 * r3)
			K[27] = (r1 * r3)
			r3 = (K[13] * K[30])
			K[10] = fma(r5, r20, r35)
			r20 = (K[9] * K[26])
			r35 = (K[25] * K[27])
			r5 = (0.0 - r3)
			K[15] = fma(K[9], K[27], r5)
			r5 = (0.0 - r20)
			K[28] = fma(K[25], K[30], r5)
			r5 = (0.0 - r35)
			K[17] = fma(K[13], K[26], r5)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r6 = (K[7] * r5)
			r5 = (K[11] * r8)
			r8 = (K[12] * r7)
			r7 = (r6 * K[22])
			r9 = (r6 * K[19])
			r10 = fma(r5, K[16], r7)
			r7 = (r6 * K[14])
			r6 = fma(r5, K[20], r9)
			r9 = fma(K[18], r8, r10)
			r10 = fma(r5, K[21], r7)
			r5 = fma(K[29], r8, r6)
			r6 = (K[26] * r9)
			r7 = (K[27] * r9)
			r11 = (K[30] * r9)
			r9 = fma(K[10], r8, r10)
			r10 = fma(K[15], r5, r6)
			r6 = fma(K[28], r5, r7)
			r7 = fma(K[17], r5, r11)
			r11 = fma(K[25], r9, r10)
			r10 = fma(K[9], r9, r7)
			r7 = fma(K[13], r9, r6)
			r9 = (0.0 + r11)
			r11 = (0.0 + r10)
			r10 = (0.0 + r7)
			r7 = (K[24] + r9)
			r9 = (K[8] + r11)
			r11 = (r7 * W[0][1])
			r6 = (K[23] + r10)
			r10 = (r7 * W[1][1])
			r5 = (r7 * W[2][1])
			r8 = fma(r9, W[0][2], r11)
			r11 = fma(r9, W[1][2], r10)
			r10 = fma(r9, W[2][2], r5)
			r5 = fma(r6, W[0][3], r8)
			r8 = (r7 * W[3][1])
			r12 = fma(r6, W[1][3], r11)
			r11 = fma(r6, W[2][3], r10)
			r10 = (r5 + W[0][4])
			r5 = fma(r9, W[3][2], r8)
			r8 = (r12 + W[1][4])
			r12 = (r11 + W[2][4])
			r11 = (r10 * W[7][1])
			r13 = fma(r6, W[3][3], r5)
			r5 = (r12 + 0.05000000074505806)
			r12 = fma(r8, W[7][2], r11)
			r11 = (r10 * W[6][1])
			r10 = (r13 + W[3][4])
			r13 = (r7 * W[11][1])
			r14 = fma(r5, W[7][3], r12)
			r12 = (r7 * W[9][1])
			r15 = fma(r8, W[6][2], r11)
			r8 = (r7 * W[8][1])
			r7 = fma(r10, W[7][4], r14)
			r14 = (1.0 / r7)
			r7 = fma(r5, W[6][3], r15)
			r5 = fma(r9, W[11][2], r13)
			r13 = fma(r9, W[9][2], r12)
			r12 = fma(r9, W[8][2], r8)
			r9 = fma(r10, W[6][4], r7)
			r7 = fma(r6, W[11][3], r5)
			r5 = fma(r6, W[9][3], r13)
			r13 = fma(r6, W[8][3], r12)
			r12 = (r9 * r14)
			r9 = (r7 + W[11][4])
			r7 = (r5 + W[9][4])
			r5 = (r13 + W[8][4])
			r13 = (r12 * r9)
			r3 = r5
			r2 = r7
			r1 = r13
			r4 = r9
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

