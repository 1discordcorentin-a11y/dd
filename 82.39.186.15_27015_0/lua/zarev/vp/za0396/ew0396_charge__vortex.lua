-- oink.industries
-- lua source: lua/zarev/vp/za0396/ew0396_charge__vortex.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36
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
			r8 = A.EmtMat1Attr[1]
			r9 = A.EmtMat1Attr[2]
			r10 = A.EmtMat1Attr[3]
			r11 = A.EmtMat1Attr[4]
			r12 = A.EmtMat2Attr[1]
			r13 = A.EmtMat2Attr[2]
			r14 = A.EmtMat2Attr[3]
			r15 = A.EmtMat2Attr[4]
			r16 = A.EmtMat0Attr[1]
			r17 = A.EmtMat0Attr[2]
			r18 = A.EmtMat0Attr[3]
			r19 = A.EmtMat0Attr[4]
			r20 = (r4 * 2.0)
			r21 = A.RandomAttr[2]
			r22 = floor(r20)
			r20 = A.RandomAttr[3]
			r23 = (r5 * r8)
			r8 = (r22 > 0.0)
			r24 = (r8 and 1.0 or 0.0)
			r8 = (r5 * r12)
			r12 = fma(r2, r9, r23)
			r23 = (r5 * r16)
			r16 = fma(r2, r13, r8)
			r8 = (r4 + r21)
			r13 = fma(r2, r17, r23)
			r23 = (r21 + r20)
			r17 = (r4 + r20)
			r2 = fma(r8, 0.5, (-0.5))
			r8 = fma(r23, 0.5, (-0.5))
			r23 = fma(r17, 0.5, (-0.5))
			r17 = fma(r7, r18, r13)
			r13 = fma(r7, r10, r12)
			r12 = fma(r7, r14, r16)
			r7 = (r3 + (-0.15000000596046448))
			r16 = (r3 + 0)
			r14 = fma(4.733334194289279, r7, 1.6699999570846558)
			r10 = fma(4.733334194289279, r7, 1.6699999570846558)
			r18 = fma(4.733334194289279, r7, 1.6699999570846558)
			r7 = (r21 * 2.0)
			r5 = floor(r7)
			r7 = (r3 + (-0.30000001192092896))
			r9 = fma(6.5999994039535759, r16, 0.68000000715255737)
			r25 = fma(6.5999994039535759, r16, 0.68000000715255737)
			r26 = fma(6.5999994039535759, r16, 0.68000000715255737)
			r16 = (r20 * 2.0)
			r27 = (r3 + (-0.49000000953674316))
			r28 = fma(2.8947366274624957, r7, 2.380000114440918)
			r29 = fma(2.8947366274624957, r7, 2.380000114440918)
			r30 = fma(2.8947366274624957, r7, 2.380000114440918)
			r7 = floor(r16)
			K[29] = (r17 + r19)
			r19 = (r22 < 0.0)
			r22 = (r19 and 1.0 or 0.0)
			r19 = fma(1.2962960346572336, r27, 2.9300000667572021)
			r17 = fma(1.2962960346572336, r27, 2.9300000667572021)
			r16 = fma(1.2962960346572336, r27, 2.9300000667572021)
			K[17] = (r12 + r15)
			r12 = (0.0 - r22)
			r22 = (r12 + r24)
			r24 = (r3 + (-0.75999999046325684))
			r12 = (r5 < 0.0)
			r15 = (r12 and 1.0 or 0.0)
			K[19] = (r13 + r11)
			r11 = (r5 > 0.0)
			r5 = (r11 and 1.0 or 0.0)
			r11 = (r7 < 0.0)
			r13 = (r11 and 1.0 or 0.0)
			r11 = fma(0.83333349890178443, r24, 3.2799999713897705)
			r12 = (r7 > 0.0)
			r7 = (r12 and 1.0 or 0.0)
			r12 = fma(0.83333349890178443, r24, 3.2799999713897705)
			r27 = fma(0.83333349890178443, r24, 3.2799999713897705)
			r24 = (0.0 - r15)
			r15 = (r24 + r5)
			r5 = (r3 >= 0)
			r24 = (r5 and 1.0 or 0.0)
			r5 = (r3 >= 0.15000000596046448)
			r31 = (r5 and 1.0 or 0.0)
			r5 = (0.0 - r13)
			r13 = (r5 + r7)
			r5 = (r2 * 0)
			r2 = fma(r24, (-0.68000000715255737), 0.68000000715255737)
			r7 = (r8 * 0)
			r8 = fma(r24, (-0.68000000715255737), 0.68000000715255737)
			r32 = (0.0 - r24)
			r33 = fma(r31, r32, r24)
			r32 = (r23 * 0)
			r23 = fma(r24, (-0.68000000715255737), 0.68000000715255737)
			r24 = (r15 * 0)
			r15 = fma(r5, 2.0, 0)
			r5 = fma(r7, 2.0, 0)
			r7 = fma(r32, 2.0, 0)
			r32 = fma(r9, r33, r8)
			r8 = A.InitRotateAttr[1]
			r9 = A.InitRotateAttr[2]
			r34 = A.InitRotateAttr[3]
			r35 = (r3 >= 0.30000001192092896)
			r36 = (r35 and 1.0 or 0.0)
			r35 = fma(r25, r33, r2)
			r2 = fma(r26, r33, r23)
			r23 = (r22 * 0)
			r22 = (r13 * 0)
			r13 = (0.0 - r36)
			r33 = fma(r31, r13, r31)
			r13 = (r3 >= 0.49000000953674316)
			r31 = (r13 and 1.0 or 0.0)
			r13 = (r5 * r22)
			r26 = fma(r18, r33, r35)
			r18 = (0.0 - r31)
			r35 = fma(r36, r18, r36)
			r18 = fma(r10, r33, r2)
			r10 = (r15 * r24)
			r2 = fma(r14, r33, r32)
			r32 = fma(r13, (-2.0), r5)
			r5 = fma(r30, r35, r26)
			r30 = fma(r29, r35, r18)
			r18 = (r7 * r23)
			r29 = (r3 >= 0.75999999046325684)
			r26 = (r29 and 1.0 or 0.0)
			r29 = (r24 * r8)
			r24 = (r22 * r9)
			r22 = (r23 * r34)
			r23 = (0.0 - K[29])
			r13 = (r23 + W[17][1])
			r23 = fma(r10, (-2.0), r15)
			r10 = fma(r28, r35, r2)
			r2 = (0.0 - r26)
			r28 = fma(r31, r2, r31)
			r2 = fma(r29, (-2.0), r8)
			r29 = fma(r22, (-2.0), r34)
			r22 = (0.0 - K[19])
			r34 = (r22 + W[17][2])
			r22 = (r13 * r13)
			r8 = fma(r24, (-2.0), r9)
			r24 = fma(r19, r28, r10)
			r10 = fma(r17, r28, r30)
			r17 = (r20 + (-0.5))
			r20 = (0.0 - K[17])
			r30 = (r20 + W[17][3])
			r20 = fma(r34, r34, r22)
			r22 = (r3 >= 1)
			r3 = (r22 and 1.0 or 0.0)
			r22 = (r4 + (-0.5))
			r4 = fma(r16, r28, r5)
			r28 = A.ScaleAttr[2]
			r5 = fma(r17, 6.2831854820251465, r29)
			r17 = fma(r18, (-2.0), r7)
			r7 = fma(r30, r30, r20)
			r20 = (0.0 - r3)
			r18 = fma(r26, r20, r26)
			r20 = rsq(r7)
			r7 = (r21 + (-0.5))
			r21 = fma(r22, 0.52359879016876221, r2)
			r22 = fma(r11, r18, r24)
			r24 = fma(r12, r18, r10)
			r12 = fma(r27, r18, r4)
			r18 = A.ScaleAttr[3]
			r4 = fma(r7, 0, r8)
			r7 = fma(r23, r1, r21)
			r23 = fma(r17, r1, r5)
			r5 = fma(r3, 3.4800000190734863, r22)
			r22 = fma(r3, 3.4800000190734863, r24)
			r24 = fma(r3, 3.4800000190734863, r12)
			K[24] = (r30 * r20)
			K[11] = (r13 * r20)
			K[9] = (r34 * r20)
			r20 = sin(r7)
			r34 = (r6 * r5)
			r6 = cos(r7)
			r7 = (0.0 - W[1][2])
			r5 = (K[24] * r7)
			r7 = fma(r32, r1, r4)
			r4 = (0.0 - W[1][3])
			r32 = (K[11] * r4)
			r4 = sin(r23)
			r1 = (r22 * r28)
			r28 = cos(r23)
			r23 = (0.0 - W[1][3])
			r22 = (0.0 - r5)
			r5 = fma(K[9], r23, r22)
			r22 = (0.0 - W[1][1])
			r23 = (K[9] * r22)
			r22 = (0.0 - W[1][1])
			r13 = (0.0 - r32)
			r32 = fma(K[24], r22, r13)
			r22 = sin(r7)
			K[7] = (r1 * D[3][3])
			r1 = cos(r7)
			r7 = (r5 * r5)
			r13 = (0.0 - W[1][2])
			r30 = (0.0 - r23)
			r23 = fma(K[11], r13, r30)
			r13 = (r24 * r18)
			r24 = (r4 * r6)
			r18 = fma(r32, r32, r7)
			r7 = (r28 * r20)
			K[10] = (r34 * D[3][2])
			r34 = (r6 * r28)
			r30 = (r4 * r20)
			r12 = fma(r23, r23, r18)
			r18 = (0.0 - r24)
			K[14] = fma(r22, r7, r18)
			r18 = rsq(r12)
			K[15] = (r13 * D[3][4])
			K[23] = fma(r22, r30, r34)
			K[22] = (r1 * r28)
			K[25] = fma(r22, r34, r30)
			K[18] = (r4 * r1)
			K[21] = (r1 * r20)
			r20 = (0.0 - r7)
			K[30] = fma(r22, r24, r20)
			K[8] = (r32 * r18)
			K[27] = (r23 * r18)
			K[28] = (r5 * r18)
			r18 = (K[24] * K[8])
			K[12] = (r6 * r1)
			K[13] = (0.0 - r22)
			r22 = (K[11] * K[27])
			r6 = (0.0 - r18)
			K[16] = fma(K[9], K[27], r6)
			r6 = (K[9] * K[28])
			r18 = (0.0 - r22)
			K[20] = fma(K[24], K[28], r18)
			r18 = (0.0 - r6)
			K[26] = fma(K[11], K[8], r18)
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
			r6 = (K[7] * r5)
			r5 = (K[10] * r8)
			r8 = (r6 * K[14])
			r9 = (K[15] * r7)
			r7 = (r6 * K[23])
			r10 = fma(r5, K[22], r8)
			r8 = (r6 * K[21])
			r6 = fma(r5, K[18], r7)
			r7 = fma(r9, K[25], r10)
			r10 = fma(r5, K[13], r8)
			r5 = fma(K[30], r9, r6)
			r6 = (K[28] * r7)
			r8 = fma(K[12], r9, r10)
			r9 = (K[8] * r7)
			r10 = (K[27] * r7)
			r7 = fma(K[16], r5, r6)
			r6 = fma(K[20], r5, r9)
			r9 = fma(K[11], r8, r7)
			r7 = fma(K[26], r5, r10)
			r10 = fma(K[9], r8, r6)
			r6 = (0.0 + r9)
			r9 = fma(K[24], r8, r7)
			r7 = (0.0 + r10)
			r10 = (K[29] + r6)
			r6 = (0.0 + r9)
			r9 = (K[19] + r7)
			r7 = (r10 * W[0][1])
			r8 = (K[17] + r6)
			r6 = (r10 * W[1][1])
			r5 = (r10 * W[2][1])
			r11 = fma(r9, W[0][2], r7)
			r7 = fma(r9, W[1][2], r6)
			r6 = fma(r9, W[2][2], r5)
			r5 = fma(r8, W[0][3], r11)
			r11 = (r10 * W[3][1])
			r12 = fma(r8, W[1][3], r7)
			r7 = fma(r8, W[2][3], r6)
			r6 = (r5 + W[0][4])
			r5 = fma(r9, W[3][2], r11)
			r11 = (r12 + W[1][4])
			r12 = (r7 + W[2][4])
			r7 = (r6 * W[7][1])
			r13 = fma(r8, W[3][3], r5)
			r5 = (r6 * W[6][1])
			r6 = (r12 + 0)
			r12 = fma(r11, W[7][2], r7)
			r7 = (r13 + W[3][4])
			r13 = fma(r11, W[6][2], r5)
			r5 = (r10 * W[11][1])
			r11 = (r10 * W[8][1])
			r14 = (r10 * W[9][1])
			r10 = fma(r6, W[7][3], r12)
			r12 = fma(r6, W[6][3], r13)
			r13 = fma(r9, W[11][2], r5)
			r5 = fma(r9, W[8][2], r11)
			r11 = fma(r9, W[9][2], r14)
			r14 = fma(r7, W[7][4], r10)
			r10 = (1.0 / r14)
			r14 = fma(r7, W[6][4], r12)
			r12 = fma(r8, W[11][3], r13)
			r13 = fma(r8, W[8][3], r5)
			r5 = fma(r8, W[9][3], r11)
			r11 = (r12 + W[11][4])
			r12 = (r13 + W[8][4])
			r13 = (r5 + W[9][4])
			r5 = (r14 * r10)
			r14 = (r5 * r11)
			r3 = r12
			r4 = r13
			r1 = r14
			r2 = r11
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

