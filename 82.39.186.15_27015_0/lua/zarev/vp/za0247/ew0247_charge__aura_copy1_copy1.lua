-- oink.industries
-- lua source: lua/zarev/vp/za0247/ew0247_charge__aura_copy1_copy1.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33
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
			r8 = A.EmtMat2Attr[1]
			r9 = A.EmtMat2Attr[2]
			r10 = A.EmtMat2Attr[3]
			r11 = A.EmtMat2Attr[4]
			r12 = A.EmtMat1Attr[1]
			r13 = A.EmtMat1Attr[2]
			r14 = A.EmtMat1Attr[3]
			r15 = A.EmtMat1Attr[4]
			r16 = (r4 * 2.0)
			r17 = A.EmtMat0Attr[1]
			r18 = A.EmtMat0Attr[2]
			r19 = A.EmtMat0Attr[3]
			r20 = A.EmtMat0Attr[4]
			r21 = floor(r16)
			r16 = A.RandomAttr[2]
			r22 = A.RandomAttr[3]
			r23 = (r3 >= 0.28999999165534973)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (r5 * r8)
			r8 = (r5 * r12)
			r12 = fma(r2, r9, r23)
			r23 = (r5 * r17)
			r17 = fma(r2, r13, r8)
			r8 = fma(r7, r10, r12)
			r12 = fma(r2, r18, r23)
			r23 = (r4 + r16)
			r18 = (r16 + r22)
			r2 = (r4 + r22)
			r10 = fma(r7, r14, r17)
			r17 = fma(r7, r19, r12)
			r7 = fma(r23, 0.5, (-0.5))
			r23 = fma(r18, 0.5, (-0.5))
			r18 = fma(r2, 0.5, (-0.5))
			K[14] = (r8 + r11)
			r11 = (r22 * 2.0)
			r8 = floor(r11)
			r11 = (r21 > 0.0)
			r2 = (r11 and 1.0 or 0.0)
			r11 = (r21 < 0.0)
			r21 = (r11 and 1.0 or 0.0)
			r11 = (r16 * 2.0)
			r19 = floor(r11)
			r11 = (0.0 - r21)
			r21 = (r2 + r11)
			r11 = (r3 + (-0.15000000596046448))
			r2 = (r3 + 0)
			r12 = (r3 + (-0.43999999761581421))
			r14 = (r3 + (-0.28999999165534973))
			r13 = fma(4.0714293621025117, r11, 1.6699999570846558)
			r5 = fma(4.0714293621025117, r11, 1.6699999570846558)
			r9 = fma(4.0714293621025117, r11, 1.6699999570846558)
			r11 = fma(r12, 0.8928571390558262, 2.5)
			r25 = fma(r12, 0.8928571390558262, 2.5)
			r26 = fma(r12, 0.8928571390558262, 2.5)
			K[20] = (r17 + r20)
			r17 = (r8 > 0.0)
			r20 = (r17 and 1.0 or 0.0)
			r17 = fma(r2, 6.5999994039535759, 0.68000000715255737)
			r12 = (r8 < 0.0)
			r8 = (r12 and 1.0 or 0.0)
			r12 = fma(r2, 6.5999994039535759, 0.68000000715255737)
			r27 = fma(r2, 6.5999994039535759, 0.68000000715255737)
			r2 = fma(1.7333332008785725, r14, 2.2400000095367432)
			r28 = fma(1.7333332008785725, r14, 2.2400000095367432)
			r29 = fma(1.7333332008785725, r14, 2.2400000095367432)
			r14 = (r19 > 0.0)
			r30 = (r14 and 1.0 or 0.0)
			r14 = (0.0 - r8)
			r8 = (r20 + r14)
			r20 = (r19 < 0.0)
			r19 = (r20 and 1.0 or 0.0)
			r20 = (r7 * 0)
			r7 = (r23 * 0)
			r23 = (r18 * 0)
			r18 = (r3 >= 0)
			r14 = (r18 and 1.0 or 0.0)
			r18 = (r3 >= 0.15000000596046448)
			r31 = (r18 and 1.0 or 0.0)
			K[19] = (r10 + r15)
			r10 = (0.0 - r19)
			r19 = (r30 + r10)
			r30 = fma(r20, 2.0, 0)
			r20 = fma(r7, 2.0, 0)
			r7 = fma(r23, 2.0, 0)
			r23 = fma(r14, (-0.68000000715255737), 0.68000000715255737)
			r10 = fma(r14, (-0.68000000715255737), 0.68000000715255737)
			r15 = fma(r14, (-0.68000000715255737), 0.68000000715255737)
			r18 = (0.0 - r31)
			r32 = fma(r14, r18, r14)
			r18 = (0.0 - r24)
			r14 = fma(r31, r18, r31)
			r18 = (r19 * 0)
			r19 = fma(r12, r32, r10)
			r10 = A.InitRotateAttr[1]
			r12 = A.InitRotateAttr[2]
			r31 = A.InitRotateAttr[3]
			r33 = fma(r17, r32, r23)
			r17 = (r3 >= 0.43999999761581421)
			r23 = (r17 and 1.0 or 0.0)
			r17 = fma(r27, r32, r15)
			r32 = fma(r5, r14, r19)
			r5 = (r21 * 0)
			r21 = (r8 * 0)
			r8 = (r30 * r18)
			r19 = (0.0 - r23)
			r15 = fma(r24, r19, r24)
			r19 = fma(r9, r14, r17)
			r9 = A.ScaleAttr[3]
			r17 = fma(r13, r14, r33)
			r13 = (r7 * r5)
			r33 = (r20 * r21)
			r14 = fma(r8, (-2.0), r30)
			r8 = (0.0 - K[20])
			r30 = (r8 + W[17][1])
			r8 = fma(r29, r15, r19)
			r19 = (r3 >= 1)
			r3 = (r19 and 1.0 or 0.0)
			r19 = fma(r13, (-2.0), r7)
			r7 = fma(r33, (-2.0), r20)
			r20 = (0.0 - K[19])
			r33 = (r20 + W[17][2])
			r20 = (r30 * r30)
			r13 = (0.0 - K[14])
			r29 = (r13 + W[17][3])
			r13 = (r18 * r10)
			r18 = (r5 * r31)
			r5 = fma(r33, r33, r20)
			r20 = fma(r2, r15, r17)
			r2 = fma(r28, r15, r32)
			r15 = (r21 * r12)
			r21 = fma(r13, (-2.0), r10)
			r10 = (0.0 - r3)
			r13 = fma(r23, r10, r23)
			r10 = fma(r29, r29, r5)
			r5 = fma(r18, (-2.0), r31)
			r18 = rsq(r10)
			r10 = (r22 + (-0.5))
			r22 = (r4 + (-0.5))
			r4 = fma(r11, r13, r20)
			r20 = fma(r25, r13, r2)
			r2 = fma(r26, r13, r8)
			r8 = fma(r15, (-2.0), r12)
			r15 = A.ScaleAttr[2]
			r12 = fma(r10, 6.2831854820251465, r5)
			r10 = fma(r3, 3, r4)
			r4 = fma(r3, 3, r20)
			r20 = fma(r3, 3, r2)
			r2 = (r16 + (-0.5))
			r16 = fma(r22, 0.52359879016876221, r21)
			K[17] = (r29 * r18)
			K[24] = (r30 * r18)
			K[22] = (r33 * r18)
			r33 = fma(r19, r1, r12)
			r12 = fma(r2, 0, r8)
			r8 = fma(r14, r1, r16)
			r16 = (0.0 - W[1][2])
			r14 = (K[17] * r16)
			r16 = (0.0 - W[1][3])
			r2 = (K[24] * r16)
			r16 = (0.0 - W[1][1])
			r19 = (K[22] * r16)
			r16 = fma(r7, r1, r12)
			r7 = cos(r33)
			r12 = sin(r33)
			r33 = (0.0 - W[1][3])
			r1 = (0.0 - r14)
			r14 = fma(K[22], r33, r1)
			r33 = sin(r8)
			r1 = (0.0 - W[1][1])
			r18 = (0.0 - r2)
			r2 = fma(K[17], r1, r18)
			r1 = cos(r8)
			r8 = (r4 * r15)
			r15 = (0.0 - W[1][2])
			r4 = (0.0 - r19)
			r19 = fma(K[24], r15, r4)
			r15 = (r6 * r10)
			r10 = sin(r16)
			r6 = (r14 * r14)
			r4 = cos(r16)
			K[16] = (r8 * D[3][3])
			r8 = (r20 * r9)
			K[15] = (r15 * D[3][2])
			r15 = fma(r2, r2, r6)
			r6 = (r33 * r7)
			r20 = (r1 * r12)
			r9 = (r7 * r1)
			r16 = (r33 * r12)
			r18 = fma(r19, r19, r15)
			K[23] = (r8 * D[3][4])
			r8 = rsq(r18)
			r18 = (0.0 - r20)
			K[18] = fma(r10, r6, r18)
			K[7] = fma(r10, r16, r9)
			K[8] = (r7 * r4)
			K[30] = (r33 * r4)
			K[29] = (r12 * r4)
			K[27] = fma(r10, r9, r16)
			r9 = (0.0 - r6)
			K[12] = fma(r10, r20, r9)
			K[9] = (r2 * r8)
			K[11] = (r19 * r8)
			K[10] = (r14 * r8)
			K[28] = (0.0 - r10)
			r10 = (K[17] * K[9])
			K[13] = (r1 * r4)
			r1 = (K[24] * K[11])
			r4 = (K[22] * K[10])
			r8 = (0.0 - r10)
			K[25] = fma(K[22], K[11], r8)
			r8 = (0.0 - r1)
			K[21] = fma(K[17], K[10], r8)
			r8 = (0.0 - r4)
			K[26] = fma(K[24], K[9], r8)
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
			r6 = (K[16] * r5)
			r5 = (K[15] * r8)
			r8 = (K[23] * r7)
			r7 = (r6 * K[18])
			r9 = (r6 * K[7])
			r10 = (r6 * K[30])
			r6 = fma(r5, K[8], r7)
			r7 = fma(r5, K[29], r9)
			r9 = fma(r5, K[28], r10)
			r10 = fma(K[27], r8, r6)
			r6 = fma(K[12], r8, r7)
			r7 = (K[10] * r10)
			r5 = fma(K[13], r8, r9)
			r9 = (K[9] * r10)
			r8 = (K[11] * r10)
			r10 = fma(K[25], r6, r7)
			r7 = fma(K[21], r6, r9)
			r9 = fma(K[26], r6, r8)
			r6 = fma(K[24], r5, r10)
			r10 = fma(K[22], r5, r7)
			r7 = fma(K[17], r5, r9)
			r9 = (0.0 + r6)
			r6 = (0.0 + r10)
			r10 = (0.0 + r7)
			r7 = (K[20] + r9)
			r9 = (K[19] + r6)
			r6 = (K[14] + r10)
			r10 = (r7 * W[0][1])
			r5 = (r7 * W[1][1])
			r8 = (r7 * W[2][1])
			r11 = (r7 * W[8][1])
			r12 = fma(r9, W[0][2], r10)
			r10 = fma(r9, W[1][2], r5)
			r5 = fma(r9, W[2][2], r8)
			r8 = (r7 * W[3][1])
			r13 = fma(r9, W[8][2], r11)
			r11 = fma(r6, W[0][3], r12)
			r12 = fma(r6, W[1][3], r10)
			r10 = fma(r6, W[2][3], r5)
			r5 = fma(r9, W[3][2], r8)
			r8 = fma(r6, W[8][3], r13)
			r13 = (r11 + W[0][4])
			r11 = (r12 + W[1][4])
			r12 = (r10 + W[2][4])
			r10 = fma(r6, W[3][3], r5)
			r5 = (r8 + W[8][4])
			r8 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r12 + 0)
			r12 = (r10 + W[3][4])
			r10 = fma(r11, W[7][2], r8)
			r8 = fma(r11, W[6][2], r14)
			r11 = (r7 * W[11][1])
			r14 = (r7 * W[9][1])
			r7 = fma(r13, W[7][3], r10)
			r10 = fma(r13, W[6][3], r8)
			r8 = fma(r9, W[11][2], r11)
			r11 = fma(r9, W[9][2], r14)
			r14 = fma(r12, W[7][4], r7)
			r7 = fma(r12, W[6][4], r10)
			r12 = (1.0 / r14)
			r14 = fma(r6, W[11][3], r8)
			r8 = fma(r6, W[9][3], r11)
			r11 = (r14 + W[11][4])
			r14 = (r8 + W[9][4])
			r8 = (r7 * r12)
			r7 = (r8 * r11)
			r2 = r5
			r3 = r14
			r1 = r7
			r4 = r11
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

