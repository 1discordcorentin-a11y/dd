-- oink.industries
-- lua source: lua/zarev/vp/za0605/ew0605_bullet__emit_aura_rainbow.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35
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
			r3 = W[18][2]
		else
			r3 = 0
		end
		if K[5] then
			r2 = (r3 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[6]) then
		else
			r2 = A.RandomAttr[1]
			r3 = A.RandomAttr[2]
			r4 = A.RandomAttr[3]
			r5 = A.ScaleAttr[1]
			r6 = A.ScaleAttr[2]
			r7 = A.ScaleAttr[3]
			r8 = (r1 + D[2][4])
			r9 = A.ScaleAttr[4]
			r10 = A.LocalVecAttr[1]
			r11 = A.LocalVecAttr[2]
			r12 = A.LocalVecAttr[3]
			r13 = A.LocalPosAttr[1]
			r14 = A.LocalPosAttr[2]
			r15 = A.LocalPosAttr[3]
			r16 = (r2 + r3)
			r17 = A.EmtMat2Attr[1]
			r18 = A.EmtMat2Attr[2]
			r19 = A.EmtMat2Attr[3]
			r20 = (r3 + r4)
			r21 = A.EmtMat1Attr[1]
			r22 = A.EmtMat1Attr[2]
			r23 = A.EmtMat1Attr[3]
			r24 = A.EmtMat0Attr[1]
			r25 = A.EmtMat0Attr[2]
			r26 = A.EmtMat0Attr[3]
			r27 = (r2 + r4)
			r28 = fma(r16, 0.5, (-0.5))
			r16 = fma(r20, 0.5, (-0.5))
			r20 = (r3 * 2.0)
			r29 = fma(r27, 0.5, (-0.5))
			r27 = floor(r20)
			r20 = (r4 * 2.0)
			r30 = mn(0.0, r2)
			r31 = floor(r20)
			r20 = (r8 * r8)
			r32 = (r30 + (-0.0))
			r30 = clamp(r32, 0.0, 1.0)
			r32 = (r2 * 2.0)
			r33 = floor(r32)
			r32 = (r20 * 0)
			r20 = (r30 + r5)
			r30 = (r27 < 0.0)
			r5 = (r30 and 1.0 or 0.0)
			r30 = (r32 * 0.5)
			r34 = (r30 * 0)
			r30 = (r32 * 0.5)
			r35 = (r30 * (-1))
			r30 = (r32 * 0.5)
			r32 = (r30 * 0)
			r30 = fma(r8, r10, r34)
			r34 = fma(r8, r11, r35)
			r35 = fma(r8, r12, r32)
			r32 = (r31 < 0.0)
			r12 = (r32 and 1.0 or 0.0)
			r32 = (r28 * 0)
			r28 = (r31 > 0.0)
			r31 = (r28 and 1.0 or 0.0)
			r28 = fma(r30, r9, r13)
			r30 = (r27 > 0.0)
			r27 = (r30 and 1.0 or 0.0)
			r30 = (r29 * 0)
			r29 = (r6 * 1)
			r6 = (r28 * r24)
			r24 = fma(r34, r9, r14)
			r34 = fma(r35, r9, r15)
			r35 = A.InitRotateAttr[1]
			r15 = A.InitRotateAttr[2]
			r9 = A.InitRotateAttr[3]
			r14 = (r28 * r21)
			r21 = (0.0 - r5)
			r5 = (r21 + r27)
			r21 = (r28 * r17)
			r28 = fma(r24, r25, r6)
			r25 = (0.0 - r12)
			r12 = (r25 + r31)
			r25 = fma(r24, r22, r14)
			r14 = (r5 * 0)
			r5 = fma(r32, 2.0, 0)
			r32 = fma(r24, r18, r21)
			r21 = fma(r34, r26, r28)
			r26 = (r33 < 0.0)
			r28 = (r26 and 1.0 or 0.0)
			r26 = fma(r34, r23, r25)
			r23 = (r33 > 0.0)
			r33 = (r23 and 1.0 or 0.0)
			r23 = (r12 * 0)
			K[24] = (r21 + D[4][4])
			r21 = fma(r34, r19, r32)
			K[21] = (r26 + D[5][4])
			r26 = (0.0 - r28)
			r28 = (r26 + r33)
			r33 = (r5 * r14)
			r26 = (0.0 - K[24])
			r19 = (r26 + W[17][1])
			r26 = (r23 * r15)
			K[22] = (r21 + D[6][4])
			r21 = (0.0 - K[21])
			r32 = (r21 + W[17][2])
			r21 = fma(r30, 2.0, 0)
			r30 = (r28 * 0)
			r28 = (r19 * r19)
			r34 = (r16 * 0)
			r16 = fma(r33, (-2.0), r5)
			r5 = fma(r26, (-2.0), r15)
			r26 = (0.0 - K[22])
			r15 = (r26 + W[17][3])
			r26 = fma(r32, r32, r28)
			r28 = (r14 * r35)
			r14 = (r21 * r30)
			r33 = fma(r34, 2.0, 0)
			r34 = (r30 * r9)
			r30 = (r4 + (-0.5))
			r4 = fma(r15, r15, r26)
			r26 = fma(r28, (-2.0), r35)
			r28 = rsq(r4)
			r4 = fma(r14, (-2.0), r21)
			r14 = (r2 + (-0.5))
			r2 = fma(r34, (-2.0), r9)
			r34 = (r3 + (-0.5))
			r3 = (r33 * r23)
			K[30] = (r29 * D[3][3])
			r29 = fma(r14, 0, r26)
			r26 = fma(r30, 0, r2)
			r30 = fma(r3, (-2.0), r33)
			r3 = fma(r34, 0, r5)
			r5 = (K[24] * W[11][1])
			r34 = (K[24] * W[10][1])
			r33 = fma(r4, r1, r26)
			r26 = fma(r16, r1, r29)
			r16 = fma(r30, r1, r3)
			K[26] = (r32 * r28)
			r32 = fma(K[21], W[11][2], r5)
			K[9] = (r19 * r28)
			r19 = fma(K[21], W[10][2], r34)
			r34 = (r20 * 1)
			K[27] = (r15 * r28)
			r28 = (r7 * 1)
			r7 = fma(K[22], W[11][3], r32)
			r32 = fma(K[22], W[10][3], r19)
			K[15] = (r34 * D[3][2])
			r34 = (0.0 - W[1][2])
			r19 = (K[27] * r34)
			r34 = sin(r16)
			K[19] = (r28 * D[3][4])
			r28 = sin(r26)
			r15 = (r7 + W[11][4])
			r7 = cos(r26)
			r26 = (r32 + W[10][4])
			r32 = (0.0 - W[1][3])
			r20 = (K[9] * r32)
			r32 = (0.0 - W[1][3])
			r5 = (0.0 - r19)
			r19 = fma(K[26], r32, r5)
			r32 = cos(r16)
			r16 = cos(r33)
			r5 = fma(0.0, r15, r26)
			r3 = fma(0.0, r26, r15)
			r26 = (0.0 - W[1][1])
			r15 = (K[26] * r26)
			r26 = (1.0 / r3)
			r3 = (0.0 - W[1][1])
			r30 = (0.0 - r20)
			r20 = fma(K[27], r3, r30)
			r3 = sin(r33)
			r33 = (r19 * r19)
			r30 = (r5 * 0)
			r1 = (r7 * r34)
			r29 = (r28 * r34)
			r4 = (0.0 - W[1][2])
			r2 = (0.0 - r15)
			r15 = fma(K[9], r4, r2)
			r4 = (r28 * r32)
			r2 = fma(r20, r20, r33)
			K[10] = (r16 * r32)
			r33 = (r7 * r32)
			K[20] = (r16 * r7)
			K[32] = (r16 * r28)
			K[18] = (r16 * r34)
			r16 = fma(r15, r15, r2)
			r2 = (0.0 - r26)
			r34 = fma(r30, r2, 0)
			r30 = rsq(r16)
			K[14] = (0.0 - r3)
			K[25] = fma(r3, r33, r29)
			r16 = (0.0 - r1)
			K[23] = fma(r3, r4, r16)
			r16 = (0.0 - r34)
			r34 = (r5 + r16)
			r16 = (0.0 - r4)
			K[8] = fma(r3, r1, r16)
			K[7] = fma(r3, r29, r33)
			r3 = (r26 * r34)
			K[29] = (r19 * r30)
			K[12] = (r20 * r30)
			K[13] = (r15 * r30)
			r30 = (K[26] * K[29])
			r15 = (K[27] * K[12])
			r20 = (K[9] * K[13])
			r19 = (0.0 - r30)
			K[17] = fma(K[9], K[12], r19)
			r19 = (0.0 - r15)
			K[31] = fma(K[26], K[13], r19)
			r19 = (0.0 - r20)
			K[28] = fma(K[27], K[29], r19)
			r19 = (0.0 - W[18][2])
			r20 = fma(r3, W[18][4], r19)
			r3 = (1.0 / r20)
			r20 = (0.0 - W[18][3])
			r19 = fma(r3, r20, 0)
			r3 = (r19 * 0.16666666666666666)
			r19 = clamp(r3, 0.0, 1.0)
			K[16] = (r19 <= 0.0)
			if (not K[16]) then
			else
				K[11] = (W[18][2] * 5.0)
			end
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[30] * r5)
			r5 = (K[15] * r8)
			r8 = (K[19] * r7)
			r7 = (r6 * K[14])
			r9 = (r6 * K[20])
			r10 = (r6 * K[32])
			r6 = fma(r5, K[10], r7)
			r7 = fma(r5, K[25], r9)
			r9 = fma(r5, K[23], r10)
			r10 = fma(K[18], r8, r6)
			r6 = fma(K[8], r8, r7)
			r7 = (K[29] * r10)
			r5 = (K[13] * r10)
			r11 = (K[12] * r10)
			r10 = fma(K[7], r8, r9)
			r8 = fma(K[17], r6, r5)
			r5 = fma(K[31], r6, r7)
			r7 = fma(K[28], r6, r11)
			r6 = fma(K[9], r10, r5)
			r5 = fma(K[27], r10, r8)
			r8 = fma(K[26], r10, r7)
			r7 = (0.0 + r6)
			r6 = (0.0 + r5)
			r5 = (0.0 + r8)
			r8 = (K[24] + r7)
			r7 = (K[22] + r6)
			r6 = (K[21] + r5)
			r5 = (r8 * W[0][1])
			r10 = (r8 * W[1][1])
			r11 = (r8 * W[2][1])
			r9 = (r8 * W[3][1])
			r12 = fma(r6, W[0][2], r5)
			r5 = fma(r6, W[1][2], r10)
			r10 = fma(r6, W[2][2], r11)
			r11 = fma(r7, W[0][3], r12)
			r12 = fma(r7, W[1][3], r5)
			r5 = fma(r7, W[2][3], r10)
			r10 = fma(r6, W[3][2], r9)
			r9 = (r8 * W[9][1])
			r13 = (r11 + W[0][4])
			r11 = (r12 + W[1][4])
			r12 = (r5 + W[2][4])
			r5 = fma(r7, W[3][3], r10)
			r10 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r12 + 0)
			r12 = (r5 + W[3][4])
			r5 = fma(r11, W[7][2], r10)
			r10 = (r8 * W[8][1])
			r15 = fma(r11, W[6][2], r14)
			r11 = fma(r6, W[9][2], r9)
			r9 = (r8 * W[11][1])
			r8 = fma(r13, W[7][3], r5)
			r5 = fma(r6, W[8][2], r10)
			r10 = fma(r13, W[6][3], r15)
			r15 = fma(r7, W[9][3], r11)
			r11 = fma(r6, W[11][2], r9)
			r6 = fma(r12, W[7][4], r8)
			r8 = fma(r7, W[8][3], r5)
			r5 = (1.0 / r6)
			r6 = (r15 + W[9][4])
			r15 = fma(r12, W[6][4], r10)
			r10 = fma(r7, W[11][3], r11)
			r11 = (r8 + W[8][4])
			r8 = (r10 + W[11][4])
			r10 = (r15 * r5)
			r5 = (r10 * r8)
			r2 = r11
			r4 = r6
			r1 = r5
			r3 = r8
			if (not K[16]) then
			else
				r1 = K[11]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

