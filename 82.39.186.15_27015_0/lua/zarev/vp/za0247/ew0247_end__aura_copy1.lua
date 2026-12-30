-- oink.industries
-- lua source: lua/zarev/vp/za0247/ew0247_end__aura_copy1.lua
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
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r7 = A.LocalPosAttr[3]
			r8 = A.RandomAttr[2]
			r9 = A.RandomAttr[3]
			r10 = (r5 * D[6][1])
			r11 = (r5 * D[4][1])
			r12 = (r5 * D[5][1])
			r5 = (r4 + r8)
			r13 = fma(r2, D[6][2], r10)
			r10 = fma(r2, D[4][2], r11)
			r11 = fma(r2, D[5][2], r12)
			r2 = (r8 + r9)
			r12 = (r4 + r9)
			r14 = fma(r5, 0.5, (-0.5))
			r5 = fma(r2, 0.5, (-0.5))
			r2 = fma(r12, 0.5, (-0.5))
			r12 = (r4 * 2.0)
			r15 = floor(r12)
			r12 = (r15 > 0.0)
			r16 = (r12 and 1.0 or 0.0)
			r12 = fma(r7, D[4][3], r10)
			r10 = (r15 < 0.0)
			r15 = (r10 and 1.0 or 0.0)
			r10 = fma(r7, D[5][3], r11)
			r11 = (r3 + 0)
			r17 = fma(r7, D[6][3], r13)
			r7 = (r3 + (-0.25999999046325684))
			r13 = fma(r11, 2.8999995753169121, 1)
			r18 = fma(r11, 2.8999995753169121, 1)
			r19 = fma(r11, 2.8999995753169121, 1)
			r11 = (r8 * 2.0)
			r20 = (r9 * 2.0)
			r21 = floor(r11)
			r11 = floor(r20)
			r20 = (0.0 - r15)
			r15 = (r16 + r20)
			r16 = (r3 + (-0.10000000149011612))
			r20 = fma(0.47368376472979806, r7, 1.4600000381469727)
			r22 = fma(0.47368376472979806, r7, 1.4600000381469727)
			r23 = fma(0.47368376472979806, r7, 1.4600000381469727)
			r7 = (r3 >= 0)
			r24 = (r7 and 1.0 or 0.0)
			r7 = fma(1.0625005500624334, r16, 1.2899999618530273)
			r25 = fma(1.0625005500624334, r16, 1.2899999618530273)
			r26 = fma(1.0625005500624334, r16, 1.2899999618530273)
			r16 = (r3 >= 0.10000000149011612)
			r27 = (r16 and 1.0 or 0.0)
			r16 = fma(r24, (-1), 1)
			r28 = (r3 + (-0.44999998807907104))
			r29 = (r21 > 0.0)
			r30 = (r29 and 1.0 or 0.0)
			r29 = fma(r24, (-1), 1)
			r31 = (r21 < 0.0)
			r21 = (r31 and 1.0 or 0.0)
			r31 = fma(r24, (-1), 1)
			r32 = (r11 > 0.0)
			r33 = (r32 and 1.0 or 0.0)
			r32 = (0.0 - r27)
			r34 = fma(r24, r32, r24)
			r24 = (r11 < 0.0)
			r11 = (r24 and 1.0 or 0.0)
			r24 = fma(0.20000002167441583, r28, 1.5499999523162842)
			r32 = fma(0.20000002167441583, r28, 1.5499999523162842)
			r35 = fma(0.20000002167441583, r28, 1.5499999523162842)
			r28 = (0.0 - r21)
			r21 = (r30 + r28)
			r28 = (0.0 - r11)
			r11 = (r33 + r28)
			r28 = fma(r13, r34, r29)
			r13 = (r3 >= 0.25999999046325684)
			r29 = (r13 and 1.0 or 0.0)
			r13 = (r2 * 0)
			r2 = A.InitRotateAttr[1]
			r33 = A.InitRotateAttr[2]
			r30 = A.InitRotateAttr[3]
			r36 = (r14 * 0)
			r14 = (r3 >= 0.44999998807907104)
			r37 = (r14 and 1.0 or 0.0)
			r14 = fma(r18, r34, r16)
			r16 = (0.0 - r29)
			r18 = fma(r27, r16, r27)
			r27 = fma(r19, r34, r31)
			r31 = (r5 * 0)
			r5 = fma(r36, 2.0, 0)
			r36 = (r21 * 0)
			r21 = (0.0 - r37)
			r34 = fma(r29, r21, r29)
			r29 = fma(r25, r18, r14)
			r25 = (r15 * 0)
			r15 = fma(r26, r18, r27)
			r27 = fma(r31, 2.0, 0)
			r31 = fma(r13, 2.0, 0)
			r13 = (r11 * 0)
			r11 = (r5 * r36)
			K[19] = (r12 + D[4][4])
			r12 = fma(r22, r34, r29)
			r22 = fma(r23, r34, r15)
			r23 = (r31 * r25)
			r15 = (r27 * r13)
			r29 = fma(r11, (-2.0), r5)
			K[16] = (r10 + D[5][4])
			r10 = (0.0 - K[19])
			r5 = (r10 + W[17][1])
			r10 = (r36 * r2)
			r36 = fma(r23, (-2.0), r31)
			r31 = fma(r15, (-2.0), r27)
			K[17] = (r17 + D[6][4])
			r17 = (0.0 - K[16])
			r27 = (r17 + W[17][2])
			r17 = (r5 * r5)
			r15 = (r25 * r30)
			r25 = fma(r10, (-2.0), r2)
			r10 = (r3 >= 1)
			r3 = (r10 and 1.0 or 0.0)
			r10 = (0.0 - K[17])
			r2 = (r10 + W[17][3])
			r10 = fma(r27, r27, r17)
			r17 = fma(r15, (-2.0), r30)
			r30 = (r9 + (-0.5))
			r9 = fma(r7, r18, r28)
			r28 = (0.0 - r3)
			r7 = fma(r37, r28, r37)
			r28 = fma(r2, r2, r10)
			r10 = fma(r30, 6.2831854820251465, r17)
			r30 = rsq(r28)
			r28 = fma(r20, r34, r9)
			r34 = (r4 + (-0.5))
			r4 = (r13 * r33)
			r13 = fma(r32, r7, r12)
			r32 = fma(r35, r7, r22)
			r22 = fma(r24, r7, r28)
			r24 = A.ScaleAttr[3]
			r7 = fma(r34, 0.52359879016876221, r25)
			r25 = A.ScaleAttr[2]
			r34 = fma(r4, (-2.0), r33)
			r33 = fma(r3, 1.6599999666213989, r22)
			r22 = fma(r3, 1.6599999666213989, r13)
			r13 = fma(r3, 1.6599999666213989, r32)
			r32 = (r8 + (-0.5))
			K[24] = (r2 * r30)
			r2 = fma(r36, r1, r10)
			r36 = fma(r29, r1, r7)
			K[21] = (r5 * r30)
			K[11] = (r27 * r30)
			r27 = fma(r32, 0, r34)
			r32 = (0.0 - W[1][2])
			r34 = (K[24] * r32)
			r32 = (r6 * r33)
			r6 = (0.0 - W[1][3])
			r33 = (K[21] * r6)
			r6 = cos(r2)
			r30 = fma(r31, r1, r27)
			r31 = sin(r2)
			r2 = (0.0 - W[1][3])
			r27 = (0.0 - r34)
			r34 = fma(K[11], r2, r27)
			r2 = sin(r36)
			r27 = (0.0 - W[1][1])
			r1 = (K[11] * r27)
			r27 = cos(r36)
			r36 = (0.0 - W[1][1])
			r5 = (0.0 - r33)
			r33 = fma(K[24], r36, r5)
			r36 = (r22 * r25)
			r25 = (r13 * r24)
			r24 = sin(r30)
			r13 = (r34 * r34)
			r22 = cos(r30)
			r30 = (0.0 - W[1][2])
			r5 = (0.0 - r1)
			r1 = fma(K[21], r30, r5)
			K[29] = (r36 * D[3][3])
			K[26] = (r32 * D[3][2])
			r32 = fma(r33, r33, r13)
			r13 = (r2 * r6)
			r36 = (r31 * r27)
			r30 = (r27 * r6)
			r5 = (r2 * r31)
			r7 = fma(r1, r1, r32)
			K[9] = (r25 * D[3][4])
			r25 = rsq(r7)
			r7 = (0.0 - r36)
			K[15] = fma(r24, r13, r7)
			K[13] = (r6 * r22)
			K[14] = fma(r24, r5, r30)
			K[12] = (r2 * r22)
			K[25] = fma(r24, r30, r5)
			K[22] = (r31 * r22)
			r31 = (0.0 - r13)
			K[18] = fma(r24, r36, r31)
			K[7] = (r33 * r25)
			K[8] = (r1 * r25)
			K[30] = (r34 * r25)
			K[28] = (r27 * r22)
			r27 = (K[24] * K[7])
			K[27] = (0.0 - r24)
			r24 = (K[21] * K[8])
			r22 = (K[11] * K[30])
			r34 = (0.0 - r27)
			K[10] = fma(K[11], K[8], r34)
			r34 = (0.0 - r24)
			K[20] = fma(K[24], K[30], r34)
			r34 = (0.0 - r22)
			K[23] = fma(K[21], K[7], r34)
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
			r6 = (K[29] * r5)
			r5 = (K[26] * r8)
			r8 = (K[9] * r7)
			r7 = (r6 * K[15])
			r9 = (r6 * K[14])
			r10 = (r6 * K[12])
			r6 = fma(r5, K[13], r7)
			r7 = fma(r5, K[22], r9)
			r9 = fma(K[25], r8, r6)
			r6 = fma(r5, K[27], r10)
			r10 = fma(K[18], r8, r7)
			r7 = (K[30] * r9)
			r5 = fma(K[28], r8, r6)
			r8 = (K[7] * r9)
			r6 = (K[8] * r9)
			r9 = fma(K[10], r10, r7)
			r7 = fma(K[20], r10, r8)
			r8 = fma(K[23], r10, r6)
			r10 = fma(K[21], r5, r9)
			r9 = fma(K[11], r5, r7)
			r7 = fma(K[24], r5, r8)
			r8 = (0.0 + r10)
			r10 = (0.0 + r9)
			r9 = (0.0 + r7)
			r7 = (K[19] + r8)
			r8 = (K[16] + r10)
			r10 = (K[17] + r9)
			r9 = (r7 * W[0][1])
			r5 = (r7 * W[1][1])
			r6 = (r7 * W[2][1])
			r11 = (r7 * W[8][1])
			r12 = fma(r8, W[0][2], r9)
			r9 = fma(r8, W[1][2], r5)
			r5 = fma(r8, W[2][2], r6)
			r6 = (r7 * W[3][1])
			r13 = fma(r8, W[8][2], r11)
			r11 = fma(r10, W[0][3], r12)
			r12 = fma(r10, W[1][3], r9)
			r9 = fma(r10, W[2][3], r5)
			r5 = fma(r8, W[3][2], r6)
			r6 = fma(r10, W[8][3], r13)
			r13 = (r11 + W[0][4])
			r11 = (r12 + W[1][4])
			r12 = (r9 + W[2][4])
			r9 = fma(r10, W[3][3], r5)
			r5 = (r6 + W[8][4])
			r6 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r12 + 0.05000000074505806)
			r12 = (r9 + W[3][4])
			r9 = fma(r11, W[7][2], r6)
			r6 = fma(r11, W[6][2], r14)
			r14 = (r7 * W[11][1])
			r11 = (r7 * W[9][1])
			r7 = fma(r13, W[7][3], r9)
			r9 = fma(r13, W[6][3], r6)
			r13 = fma(r8, W[11][2], r14)
			r14 = fma(r8, W[9][2], r11)
			r11 = fma(r12, W[7][4], r7)
			r7 = fma(r12, W[6][4], r9)
			r12 = (1.0 / r11)
			r11 = fma(r10, W[11][3], r13)
			r13 = fma(r10, W[9][3], r14)
			r10 = (r11 + W[11][4])
			r11 = (r13 + W[9][4])
			r13 = (r7 * r12)
			r12 = (r13 * r10)
			r2 = r5
			r3 = r11
			r1 = r12
			r4 = r10
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

