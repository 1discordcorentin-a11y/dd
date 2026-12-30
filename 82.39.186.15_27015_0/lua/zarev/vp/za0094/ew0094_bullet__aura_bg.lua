-- oink.industries
-- lua source: lua/zarev/vp/za0094/ew0094_bullet__aura_bg.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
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
			r2 = A.RandomAttr[2]
			r3 = A.RandomAttr[3]
			r4 = A.RandomAttr[1]
			r5 = A.InitRotateAttr[1]
			r6 = A.InitRotateAttr[2]
			r7 = A.InitRotateAttr[3]
			r8 = A.ScaleAttr[4]
			r9 = A.ScaleAttr[1]
			r10 = A.ScaleAttr[2]
			r11 = A.ScaleAttr[3]
			r12 = A.LocalVecAttr[1]
			r13 = A.LocalVecAttr[2]
			r14 = A.LocalVecAttr[3]
			r15 = (r2 * 2.0)
			r16 = floor(r15)
			r15 = (r3 * 2.0)
			r17 = floor(r15)
			r15 = (r4 * 2.0)
			r18 = floor(r15)
			r15 = (r16 < 0.0)
			r19 = (r15 and 1.0 or 0.0)
			r15 = (r16 > 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = (r2 + (-0.5))
			r20 = (r17 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = (r3 + (-0.5))
			r22 = (r17 > 0.0)
			r17 = (r22 and 1.0 or 0.0)
			r22 = (r18 < 0.0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = (0.0 - r19)
			r19 = (r22 + r16)
			r16 = (r18 > 0.0)
			r18 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r21)
			r21 = (r16 + r17)
			r16 = (r4 + r2)
			r17 = (r2 + r3)
			r2 = (0.0 - r23)
			r23 = (r2 + r18)
			r18 = (r19 * 0)
			r19 = (r4 + r3)
			r3 = fma(r16, 0.5, (-0.5))
			r16 = (r21 * 0)
			r21 = fma(r17, 0.5, (-0.5))
			r17 = (r18 * r5)
			r2 = fma(r19, 0.5, (-0.5))
			r19 = (r3 * 0)
			r3 = A.LocalPosAttr[1]
			r22 = A.LocalPosAttr[2]
			r24 = A.LocalPosAttr[3]
			r25 = (r21 * 0)
			r21 = (r2 * 0)
			r2 = fma(r19, 2.0, 0)
			r19 = (r16 * r6)
			r26 = fma(r17, (-2.0), r5)
			r17 = fma(r25, 2.0, 0)
			r25 = (r2 * r18)
			r18 = fma(r21, 2.0, 0)
			r21 = A.EmtMat2Attr[1]
			r5 = A.EmtMat2Attr[2]
			r27 = A.EmtMat2Attr[3]
			r28 = A.EmtMat2Attr[4]
			r29 = fma(r19, (-2.0), r6)
			r19 = (r17 * r16)
			r16 = (r4 + (-0.5))
			r6 = (r23 * 1)
			r23 = A.EmtMat1Attr[1]
			r30 = A.EmtMat1Attr[2]
			r31 = A.EmtMat1Attr[3]
			r32 = A.EmtMat1Attr[4]
			r33 = fma(r25, (-2.0), r2)
			r25 = (r1 + D[2][4])
			r2 = fma(r19, (-2.0), r17)
			r17 = A.EmtMat0Attr[1]
			r19 = A.EmtMat0Attr[2]
			r34 = A.EmtMat0Attr[3]
			r35 = A.EmtMat0Attr[4]
			r36 = mn(0.0, r4)
			r4 = (r18 * r6)
			r37 = (r6 * r7)
			r6 = fma(r4, (-2.0), r18)
			r18 = fma(r37, (-2.0), r7)
			r7 = fma(r15, 6.2831854820251465, r29)
			r29 = (r36 + (-0.0))
			r36 = clamp(r29, 0.0, 1.0)
			r29 = fma(r16, 0, r26)
			r26 = (r25 * (-1/0))
			r16 = exp2(r26)
			r26 = fma((-0), r16, 0)
			r16 = (0.0 - r26)
			r26 = (r25 + r16)
			r16 = (r26 * 1)
			r26 = (r16 * 0)
			r16 = (r26 * 0)
			r15 = (r26 * (-1))
			r37 = (r26 * 0)
			r26 = (r25 * (-1/0))
			r25 = exp2(r26)
			r26 = fma(r25, (-1), 1)
			r25 = fma(r20, 0, r18)
			r18 = fma(r26, r12, r16)
			r16 = fma(r2, r1, r7)
			r7 = fma(r33, r1, r29)
			r33 = fma(r26, r13, r15)
			r13 = (r36 + r9)
			r36 = fma(r6, r1, r25)
			r1 = fma(r18, r8, r3)
			r3 = fma(r26, r14, r37)
			r14 = fma(r33, r8, r22)
			r22 = sin(r16)
			r33 = (r1 * r21)
			r21 = cos(r16)
			r16 = sin(r7)
			r37 = (r1 * r23)
			r23 = cos(r7)
			r7 = (r1 * r17)
			r1 = cos(r36)
			r17 = fma(r3, r8, r24)
			K[10] = sin(r36)
			r36 = (r11 * 1)
			r11 = fma(r14, r5, r33)
			r5 = (r10 * 1)
			r10 = fma(r14, r30, r37)
			r30 = fma(r14, r19, r7)
			r7 = (r13 * 1)
			K[23] = (r36 * D[3][4])
			r36 = fma(r17, r27, r11)
			r11 = (r21 * r16)
			r27 = (r16 * r22)
			K[18] = (r16 * r1)
			r16 = (r21 * r23)
			r13 = (r23 * r22)
			r14 = fma(r17, r31, r10)
			r31 = fma(r17, r34, r30)
			K[12] = (r21 * r1)
			K[25] = (r23 * r1)
			K[32] = fma(K[10], r16, r27)
			K[7] = (r22 * r1)
			K[9] = fma(K[10], r27, r16)
			r27 = (0.0 - r13)
			K[24] = fma(K[10], r11, r27)
			r27 = (0.0 - r11)
			K[28] = fma(K[10], r13, r27)
			K[11] = (r36 + r28)
			K[15] = (r14 + r32)
			K[26] = (r31 + r35)
			K[16] = (r5 * D[3][3])
			K[17] = (r7 * D[3][2])
			r7 = (0.0 - K[26])
			r5 = (r7 + W[17][1])
			r7 = (0.0 - K[15])
			r35 = (r7 + W[17][2])
			r7 = (0.0 - K[11])
			r31 = (r7 + W[17][3])
			r7 = (r5 * r5)
			r32 = fma(r35, r35, r7)
			r7 = fma(r31, r31, r32)
			r32 = rsq(r7)
			r7 = (r5 * r32)
			r5 = (r35 * r32)
			r35 = (r31 * r32)
			K[31] = (r7 * (-0.10000000149011612))
			K[22] = (r5 * (-0.10000000149011612))
			K[33] = (r35 * (-0.10000000149011612))
			r35 = (0.0 - K[26])
			r5 = (r35 + W[17][1])
			r35 = (0.0 - K[15])
			r7 = (r35 + W[17][2])
			r35 = (0.0 - K[11])
			r32 = (r35 + W[17][3])
			r35 = (r5 * r5)
			r31 = fma(r7, r7, r35)
			r35 = fma(r32, r32, r31)
			r31 = rsq(r35)
			K[20] = (r32 * r31)
			K[19] = (r5 * r31)
			K[29] = (r7 * r31)
			r7 = (0.0 - W[1][2])
			r31 = (K[20] * r7)
			r7 = (0.0 - W[1][3])
			r5 = (K[19] * r7)
			r7 = (0.0 - W[1][1])
			r32 = (K[29] * r7)
			r7 = (0.0 - W[1][3])
			r35 = (0.0 - r31)
			r31 = fma(K[29], r7, r35)
			r7 = (0.0 - W[1][1])
			r35 = (0.0 - r5)
			r5 = fma(K[20], r7, r35)
			r7 = (0.0 - W[1][2])
			r35 = (0.0 - r32)
			r32 = fma(K[19], r7, r35)
			r35 = (r31 * r31)
			r7 = fma(r5, r5, r35)
			r35 = fma(r32, r32, r7)
			r7 = rsq(r35)
			K[13] = (r5 * r7)
			K[14] = (r32 * r7)
			K[27] = (r31 * r7)
			r31 = (K[20] * K[13])
			r7 = (K[19] * K[14])
			r32 = (0.0 - r31)
			K[21] = fma(K[29], K[14], r32)
			r32 = (0.0 - r7)
			K[8] = fma(K[20], K[27], r32)
			r32 = (K[29] * K[27])
			r7 = (0.0 - r32)
			K[30] = fma(K[19], K[13], r7)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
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
			r5 = (K[23] * r7)
			r7 = (K[16] * r8)
			r8 = (K[17] * r6)
			r6 = (0.0 - r7)
			r9 = (K[10] * r6)
			r6 = (K[25] * r7)
			r10 = (K[18] * r7)
			r7 = fma(K[12], r8, r9)
			r9 = fma(K[32], r8, r6)
			r6 = fma(K[7], r5, r7)
			r7 = fma(K[28], r5, r9)
			r9 = fma(K[24], r8, r10)
			r8 = fma(K[9], r5, r9)
			r9 = (K[27] * r6)
			r5 = (K[13] * r6)
			r10 = (K[14] * r6)
			r6 = fma(K[21], r7, r9)
			r9 = fma(K[8], r7, r5)
			r5 = fma(K[19], r8, r6)
			r6 = fma(K[29], r8, r9)
			r9 = fma(K[30], r7, r10)
			r10 = (0.0 + r5)
			r5 = (0.0 + r6)
			r6 = fma(K[20], r8, r9)
			r8 = (K[26] + r10)
			r10 = (K[15] + r5)
			r5 = (0.0 + r6)
			r6 = (r8 + K[31])
			r8 = (r10 + K[22])
			r10 = (K[11] + r5)
			r5 = (r6 * W[9][1])
			r9 = (r6 * W[8][1])
			r7 = (r10 + K[33])
			r10 = (r6 * W[10][1])
			r11 = (r6 * W[11][1])
			r6 = fma(r8, W[9][2], r5)
			r5 = fma(r8, W[8][2], r9)
			r9 = fma(r8, W[10][2], r10)
			r10 = fma(r8, W[11][2], r11)
			r8 = fma(r7, W[9][3], r6)
			r6 = fma(r7, W[8][3], r5)
			r5 = fma(r7, W[10][3], r9)
			r9 = fma(r7, W[11][3], r10)
			r10 = (r8 + W[9][4])
			r8 = (r6 + W[8][4])
			r6 = (r5 + W[10][4])
			r5 = (r9 + W[11][4])
			r2 = r8
			r3 = r10
			r1 = r6
			r4 = r5
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

