-- oink.industries
-- lua source: lua/zarev/vp/za0443/ew0443_1_bullet__grain_00.lua
local H = ...
local band = H.band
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34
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
			r8 = (r4 * 2.0)
			r9 = floor(r8)
			r8 = A.EmtMat2Attr[1]
			r10 = A.EmtMat2Attr[2]
			r11 = A.EmtMat2Attr[3]
			r12 = A.EmtMat2Attr[4]
			r13 = (r3 >= 0)
			r14 = (r13 and 1.0 or 0.0)
			r13 = A.EmtMat1Attr[1]
			r15 = A.EmtMat1Attr[2]
			r16 = A.EmtMat1Attr[3]
			r17 = A.EmtMat1Attr[4]
			r18 = A.EmtMat0Attr[1]
			r19 = A.EmtMat0Attr[2]
			r20 = A.EmtMat0Attr[3]
			r21 = A.EmtMat0Attr[4]
			r22 = A.RandomAttr[3]
			r23 = A.RandomAttr[2]
			r24 = (r8 * r5)
			r25 = (r13 * r5)
			r26 = (r18 * r5)
			r5 = fma(r10, r2, r24)
			r24 = (r22 * 2.0)
			r27 = floor(r24)
			r24 = (r23 * 2.0)
			r28 = (r9 < 0.0)
			r29 = (r28 and 1.0 or 0.0)
			r28 = floor(r24)
			r24 = (r9 > 0.0)
			r9 = (r24 and 1.0 or 0.0)
			r24 = fma(r19, r2, r26)
			r26 = fma(r15, r2, r25)
			r25 = (r3 + 0)
			r2 = (r27 < 0.0)
			r30 = (r2 and 1.0 or 0.0)
			r2 = (r27 > 0.0)
			r27 = (r2 and 1.0 or 0.0)
			r2 = fma(r20, r7, r24)
			r24 = (0.0 - r29)
			r29 = (r24 + r9)
			r9 = fma(r16, r7, r26)
			r26 = (r28 < 0.0)
			r24 = (r26 and 1.0 or 0.0)
			r26 = (r28 > 0.0)
			r28 = (r26 and 1.0 or 0.0)
			r26 = fma(r11, r7, r5)
			r7 = fma(r25, (-1), 1)
			r5 = (0.0 - r30)
			r30 = (r5 + r27)
			r5 = fma(r25, (-1), 1)
			K[19] = (r2 + r21)
			r2 = (0.0 - r24)
			r24 = (r2 + r28)
			r28 = (r3 >= 1)
			r3 = (r28 and 1.0 or 0.0)
			r28 = (r23 + r22)
			r2 = fma(r14, (-1), 1)
			K[28] = (r9 + r17)
			r17 = fma(r28, 0.5, (-0.5))
			r28 = A.InitRotateAttr[1]
			r9 = A.InitRotateAttr[2]
			r21 = A.InitRotateAttr[3]
			r25 = (0.0 - K[19])
			r27 = (r25 + W[17][1])
			r25 = fma(r14, (-1), 1)
			r31 = (0.0 - r3)
			r32 = fma(r14, r31, r14)
			r31 = (r4 + r22)
			r14 = (r24 * 1)
			r24 = (r29 * 1)
			r29 = (r4 + r23)
			r33 = fma(r5, r32, r25)
			r25 = fma(r7, r32, r2)
			K[12] = (r26 + r12)
			r26 = A.ScaleAttr[2]
			r12 = (0.0 - K[28])
			r32 = (r12 + W[17][2])
			r12 = (r27 * r27)
			r2 = fma(r31, 0.5, (-0.5))
			r31 = fma(r3, 0, r33)
			r33 = fma(r3, 0, r25)
			r25 = (0.0 - K[12])
			r3 = (r25 + W[17][3])
			r25 = fma(r32, r32, r12)
			r12 = (r2 * 0)
			r2 = (r30 * 1)
			r30 = fma(r29, 0.5, (-0.5))
			r29 = (r14 * r28)
			r7 = (r24 * r21)
			r5 = (r17 * 0)
			r17 = fma(r12, 2.0, 0.087266460061073303)
			r12 = (r2 * r9)
			r34 = (r30 * 0)
			r30 = fma(r29, (-2.0), r28)
			r28 = fma(r3, r3, r25)
			r25 = fma(r7, (-2.0), r21)
			r21 = rsq(r28)
			r28 = (r17 * r24)
			r24 = (r22 + (-0.5))
			r22 = fma(r12, (-2.0), r9)
			r9 = (r23 + (-0.5))
			r23 = fma(r34, 2.0, 0.087266460061073303)
			r34 = fma(r5, 2.0, 0.087266460061073303)
			r5 = fma(r28, (-2.0), r17)
			r28 = fma(r24, 6.2831854820251465, r25)
			r25 = (r6 * r33)
			r33 = fma(r9, 6.2831854820251465, r22)
			K[30] = (r3 * r21)
			r3 = (r23 * r14)
			r14 = (r34 * r2)
			r2 = (r4 + (-0.5))
			r4 = fma(r5, r1, r28)
			K[21] = (r27 * r21)
			K[11] = (r32 * r21)
			r21 = (0.0 - W[1][2])
			r32 = (K[30] * r21)
			r21 = fma(r3, (-2.0), r23)
			r3 = fma(r14, (-2.0), r34)
			r34 = fma(r2, 6.2831854820251465, r30)
			r2 = (0.0 - W[1][3])
			r30 = (K[21] * r2)
			r2 = (0.0 - W[1][3])
			r14 = (0.0 - r32)
			r32 = fma(K[11], r2, r14)
			r2 = (r31 * r26)
			r31 = fma(r21, r1, r34)
			r34 = fma(r3, r1, r33)
			r3 = (0.0 - W[1][1])
			r1 = (K[11] * r3)
			r3 = (0.0 - W[1][1])
			r33 = (0.0 - r30)
			r30 = fma(K[30], r3, r33)
			r33 = (r32 * r32)
			K[31] = (r2 * D[3][3])
			r2 = cos(r4)
			r3 = sin(r4)
			r4 = (0.0 - W[1][2])
			r21 = (0.0 - r1)
			r1 = fma(K[21], r4, r21)
			r21 = cos(r31)
			r4 = sin(r31)
			r31 = fma(r30, r30, r33)
			r33 = cos(r34)
			r26 = sin(r34)
			K[22] = (r25 * D[3][2])
			r25 = fma(r1, r1, r31)
			r31 = rsq(r25)
			K[10] = (r2 * r21)
			K[35] = (0.0 - r3)
			r25 = (r21 * r33)
			r34 = (r4 * r26)
			K[15] = (r2 * r33)
			r14 = (r4 * r33)
			K[33] = (r4 * r2)
			r4 = (r21 * r26)
			K[7] = fma(r3, r25, r34)
			K[8] = (r30 * r31)
			r30 = (0.0 - r4)
			K[25] = fma(r3, r14, r30)
			K[26] = (r32 * r31)
			K[34] = (r1 * r31)
			r1 = (K[30] * K[8])
			r31 = (K[11] * K[26])
			r32 = (K[21] * K[34])
			r3 = (0.0 - r1)
			K[32] = fma(K[11], K[34], r3)
			r3 = A.LocalDiffAttr[1]
			r1 = A.LocalDiffAttr[2]
			r14 = A.LocalDiffAttr[3]
			r30 = (0.0 - r32)
			K[17] = fma(K[30], K[26], r30)
			r30 = (0.0 - r31)
			K[29] = fma(K[21], K[8], r30)
			r30 = (r3 * r8)
			r8 = (r3 * r13)
			r13 = (r3 * r18)
			r18 = fma(r1, r10, r30)
			r30 = fma(r1, r15, r8)
			r8 = fma(r1, r19, r13)
			r1 = fma(r14, r11, r18)
			r11 = fma(r14, r16, r30)
			r16 = fma(r14, r20, r8)
			K[24] = (0.0 + r1)
			K[23] = (0.0 + r11)
			K[27] = (0.0 + r16)
			r16 = (0.0 - W[17][1])
			r11 = (K[19] + r16)
			r16 = (0.0 - W[17][2])
			r1 = (K[28] + r16)
			r16 = (r11 * r11)
			r11 = fma(r1, r1, r16)
			r16 = (0.0 - W[17][3])
			r1 = (K[12] + r16)
			r16 = fma(r1, r1, r11)
			r1 = sqrt(r16)
			r16 = mn(r1, 5)
			K[9] = (r16 * 0.20000000000000001)
			K[20] = (r1 > 5)
			K[13] = r1
			if K[20] then
				r16 = mx(r1, 10)
				K[13] = r16
			end
			K[16] = (0.0 - K[28])
			K[18] = (0.0 - K[12])
			K[14] = (0.0 - K[19])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25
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
			r4 = 1
			r2 = 0
			r3 = 0
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0, r9)
			r9 = (K[31] * r8)
			r8 = (K[22] * r5)
			r5 = (r9 * K[35])
			r7 = (r9 * K[10])
			r6 = fma(r8, K[15], r5)
			r5 = (r9 * K[33])
			r9 = fma(r8, K[7], r7)
			r7 = (0.0 + r6)
			r6 = fma(r8, K[25], r5)
			r5 = (0.0 + r9)
			r9 = (K[26] * r7)
			r8 = (0.0 + r6)
			r6 = (K[8] * r7)
			r10 = fma(K[32], r5, r9)
			r9 = (K[34] * r7)
			r7 = fma(K[17], r5, r6)
			r6 = fma(K[21], r8, r10)
			r10 = fma(K[29], r5, r9)
			r9 = fma(K[11], r8, r7)
			r7 = (0.0 + r6)
			r6 = fma(K[30], r8, r10)
			r8 = (0.0 + r9)
			r9 = (r7 * r7)
			r10 = (0.0 + r6)
			r6 = fma(r8, r8, r9)
			r9 = fma(r10, r10, r6)
			r6 = sqrt(r9)
			r5 = (K[28] + r8)
			r11 = (r6 > 0.0)
			r6 = (K[19] + r7)
			r12 = (K[12] + r10)
			r13 = r10
			r14 = r7
			r15 = r5
			r16 = r12
			r17 = r6
			if r11 then
				r11 = (K[27] * K[27])
				r18 = (K[24] + 9.99999997E-07)
				r19 = (0.0 < D[2][4])
				r20 = fma(K[23], K[23], r11)
				r11 = rsq(r9)
				r9 = fma(r18, r18, r20)
				r20 = sqrt(r9)
				r21 = (r7 * r11)
				r7 = (r8 * r11)
				r8 = (r10 * r11)
				r10 = r11
				r11 = r20
				r14 = r21
				if r19 then
					r10 = K[27]
				end
				r22 = r10
				if r19 then
					r13 = r18
				end
				r10 = (r20 > 0.0)
				r20 = r13
				if r19 then
					r11 = K[23]
				end
				r13 = r11
				if (not r19) then
					r19 = (K[27] * K[27])
					r11 = A.LocalVecAttr[1]
					r23 = A.LocalVecAttr[2]
					r24 = A.LocalVecAttr[3]
					r25 = fma(K[23], K[23], r19)
					r19 = fma(r18, r18, r25)
					r25 = rsq(r19)
					r19 = (r11 * r11)
					r11 = fma(r23, r23, r19)
					r19 = (K[27] * r25)
					r23 = fma(r24, r24, r11)
					r24 = (K[23] * r25)
					r11 = sqrt(r23)
					r23 = (r18 * r25)
					r25 = (r24 * r11)
					r24 = (r19 * r11)
					r19 = (r23 * r11)
					r22 = r24
					r13 = r25
					r20 = r19
				end
				if r10 then
					r10 = rsq(r9)
					r9 = (K[27] * r10)
					r19 = (K[23] * r10)
					r25 = (r18 * r10)
					r10 = (r22 * 5)
					r22 = (r9 * r21)
					r9 = fma(r19, r7, r22)
					r22 = fma(r25, r8, r9)
					r8 = (r13 * 5)
					r13 = (r20 * 5)
					r20 = fma(r22, r10, r6)
					r10 = fma(r22, r8, r5)
					r5 = fma(r22, r13, r12)
					r15 = r10
					r16 = r5
					r17 = r20
				end
			end
			r20 = r14
			if K[20] then
				r20 = 10
			end
			r14 = r20
			if K[20] then
				r5 = (1.0 / r20)
				r14 = r5
			end
			r5 = r14
			r20 = (K[16] + r15)
			r15 = (K[18] + r16)
			r16 = (K[14] + r17)
			if K[20] then
				r17 = (K[13] * r14)
				r5 = r17
			end
			r17 = fma(K[9], r16, K[19])
			r14 = fma(K[9], r20, K[28])
			r10 = fma(K[9], r15, K[12])
			r13 = r17
			r17 = r14
			r14 = r10
			if K[20] then
				r10 = fma(r16, r5, K[19])
				r13 = r10
			end
			if K[20] then
				r10 = fma(r20, r5, K[28])
				r17 = r10
			end
			r10 = (r13 * W[0][1])
			if K[20] then
				r20 = fma(r15, r5, K[12])
				r14 = r20
			end
			r20 = (r13 * W[1][1])
			r15 = fma(r17, W[0][2], r10)
			r10 = (r13 * W[2][1])
			r5 = fma(r17, W[1][2], r20)
			r20 = fma(r14, W[0][3], r15)
			r15 = fma(r17, W[2][2], r10)
			r10 = fma(r14, W[1][3], r5)
			r5 = (r20 + W[0][4])
			r20 = fma(r14, W[2][3], r15)
			r15 = (r10 + W[1][4])
			r10 = (r20 + W[2][4])
			r20 = (r13 * W[3][1])
			r16 = (r13 * W[11][1])
			r22 = (r13 * W[9][1])
			r12 = (r13 * W[8][1])
			r13 = fma(r17, W[3][2], r20)
			r20 = fma(r17, W[11][2], r16)
			r16 = fma(r17, W[9][2], r22)
			r22 = fma(r17, W[8][2], r12)
			r12 = fma(r14, W[3][3], r13)
			r13 = fma(r14, W[11][3], r20)
			r20 = fma(r14, W[9][3], r16)
			r16 = fma(r14, W[8][3], r22)
			r22 = (r5 * W[6][1])
			r14 = (r5 * W[7][1])
			r5 = fma(r15, W[6][2], r22)
			r22 = fma(r15, W[7][2], r14)
			r15 = (r10 + 0.10000000149011612)
			r10 = fma(r15, W[7][3], r22)
			r22 = (r12 + W[3][4])
			r12 = fma(r15, W[6][3], r5)
			r5 = fma(r22, W[7][4], r10)
			r10 = fma(r22, W[6][4], r12)
			r22 = (1.0 / r5)
			r5 = (r10 * r22)
			r22 = (r13 + W[11][4])
			r13 = (r20 + W[9][4])
			r20 = (r16 + W[8][4])
			r16 = (r22 * r5)
			r2 = r20
			r3 = r13
			r1 = r16
			r4 = r22
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

