-- oink.industries
-- lua source: lua/zarev/vp/za0473/ew0473_bullet__spark.lua
local H = ...
local band = H.band
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31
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
			r2 = A.LocalPosAttr[1]
			r7 = A.LocalPosAttr[2]
			r8 = A.LocalPosAttr[3]
			r9 = A.EmtMat2Attr[1]
			r10 = A.EmtMat2Attr[2]
			K[36] = A.EmtMat2Attr[3]
			r11 = A.EmtMat2Attr[4]
			r12 = A.EmtMat1Attr[1]
			r13 = A.EmtMat1Attr[2]
			r14 = A.EmtMat1Attr[3]
			r15 = A.EmtMat1Attr[4]
			r16 = A.EmtMat0Attr[1]
			r17 = A.EmtMat0Attr[2]
			r18 = A.EmtMat0Attr[3]
			r19 = A.EmtMat0Attr[4]
			r20 = (r5 * 2.0)
			r21 = (r4 * 2.0)
			r22 = floor(r21)
			r21 = A.RandomAttr[3]
			r23 = (r9 * r2)
			r24 = (r12 * r2)
			r25 = (r16 * r2)
			r2 = floor(r20)
			r20 = fma(r10, r7, r23)
			r23 = fma(r13, r7, r24)
			r24 = fma(r17, r7, r25)
			r7 = fma(K[36], r8, r20)
			r20 = fma(r14, r8, r23)
			r23 = fma(r18, r8, r24)
			r24 = (r2 > 0.0)
			r8 = (r24 and 1.0 or 0.0)
			r24 = (r2 < 0.0)
			r2 = (r24 and 1.0 or 0.0)
			K[14] = (r7 + r11)
			K[12] = (r20 + r15)
			K[31] = (r23 + r19)
			r19 = (r4 + r5)
			r23 = (0.0 - r2)
			r2 = (r8 + r23)
			r8 = (r21 * 2.0)
			r23 = (r5 + r21)
			r15 = floor(r8)
			r8 = (r22 > 0.0)
			r20 = (r8 and 1.0 or 0.0)
			r8 = (r3 + 0)
			r7 = (r4 + r21)
			r11 = (r22 < 0.0)
			r22 = (r11 and 1.0 or 0.0)
			r11 = fma(r19, 0.5, (-0.5))
			r19 = fma(r23, 0.5, (-0.5))
			r23 = fma(r8, (-0.99000000022351742), 1)
			r24 = fma(r7, 0.5, (-0.5))
			r7 = fma(r8, (-0.99000000022351742), 1)
			r8 = (0.0 - r22)
			r22 = (r20 + r8)
			r8 = (r3 >= 1)
			r20 = (r8 and 1.0 or 0.0)
			r8 = (r3 >= 0)
			r3 = (r8 and 1.0 or 0.0)
			r8 = (r11 * 0)
			r11 = (r15 > 0.0)
			r25 = (r11 and 1.0 or 0.0)
			r11 = (r19 * 0)
			r19 = (r15 < 0.0)
			r15 = (r19 and 1.0 or 0.0)
			r19 = A.InitRotateAttr[1]
			r26 = A.InitRotateAttr[2]
			r27 = A.InitRotateAttr[3]
			r28 = fma(r3, (-1), 1)
			r29 = fma(r3, (-1), 1)
			r30 = (0.0 - r3)
			r31 = fma(r20, r30, r3)
			r30 = (r1 * (-0.014499555797527194))
			r1 = (r22 * 1)
			r22 = (0.0 - r15)
			r15 = (r25 + r22)
			r22 = (0.0 - K[12])
			r25 = (r22 + W[17][2])
			r22 = fma(r7, r31, r29)
			r29 = (0.0 - K[31])
			r7 = (r29 + W[17][1])
			r29 = fma(r23, r31, r28)
			r28 = (r15 * 1)
			r15 = exp2(r30)
			r30 = fma(r11, 2.0, 0.087266460061073303)
			r11 = (r7 * r7)
			r31 = (0.0 - K[14])
			r23 = (r31 + W[17][3])
			r31 = fma(r20, 0.0099999997764825821, r29)
			r29 = fma(r20, 0.0099999997764825821, r22)
			r20 = (r2 * 1)
			r2 = (r24 * 0)
			r24 = fma(r25, r25, r11)
			r11 = fma(r8, 2.0, 0.087266460061073303)
			r8 = (r1 * r27)
			r22 = (r6 * r31)
			r6 = fma(r15, (-100.00009536752259), 100.00009536752259)
			r15 = A.ScaleAttr[2]
			r31 = (r30 * r28)
			r3 = (r28 * r26)
			r28 = fma(r8, (-2.0), r27)
			r27 = fma(r23, r23, r24)
			r24 = (r20 * r19)
			r8 = rsq(r27)
			r27 = fma(r2, 2.0, 0.087266460061073303)
			r2 = fma(r3, (-2.0), r26)
			r3 = (r5 + (-0.5))
			r5 = fma(r31, (-2.0), r30)
			r31 = (r11 * r20)
			r20 = fma(r24, (-2.0), r19)
			r19 = (r4 + (-0.5))
			r4 = (r27 * r1)
			r1 = fma(r3, 6.2831854820251465, r2)
			r3 = (r21 + (-0.5))
			r21 = fma(r31, (-2.0), r11)
			K[25] = (r23 * r8)
			r23 = fma(r19, 6.2831854820251465, r20)
			r20 = fma(r5, r6, r1)
			K[11] = (r7 * r8)
			K[17] = (r25 * r8)
			r8 = fma(r4, (-2.0), r27)
			r4 = (0.0 - W[1][2])
			r27 = (K[25] * r4)
			r4 = fma(r3, 6.2831854820251465, r28)
			r28 = (r29 * r15)
			r15 = fma(r21, r6, r23)
			r21 = (0.0 - W[1][3])
			r23 = (K[11] * r21)
			r21 = (0.0 - W[1][3])
			r29 = (0.0 - r27)
			r27 = fma(K[17], r21, r29)
			r21 = fma(r8, r6, r4)
			r6 = (0.0 - W[1][1])
			r8 = (K[17] * r6)
			r6 = sin(r20)
			r4 = (0.0 - W[1][1])
			r29 = (0.0 - r23)
			r23 = fma(K[25], r4, r29)
			r29 = cos(r15)
			r4 = (r27 * r27)
			r3 = sin(r15)
			K[28] = (r28 * D[3][3])
			r28 = cos(r21)
			r15 = (0.0 - W[1][2])
			r25 = (0.0 - r8)
			r8 = fma(K[11], r15, r25)
			r15 = sin(r21)
			r21 = fma(r23, r23, r4)
			r4 = cos(r20)
			K[24] = (r22 * D[3][2])
			r22 = fma(r8, r8, r21)
			r21 = rsq(r22)
			K[13] = (r29 * r28)
			r22 = (r6 * r3)
			K[15] = (0.0 - r15)
			r20 = (r29 * r4)
			K[34] = (r28 * r4)
			r25 = (r3 * r4)
			r4 = (r6 * r29)
			K[7] = (r28 * r3)
			K[8] = fma(r15, r20, r22)
			K[9] = (r23 * r21)
			K[26] = (r8 * r21)
			K[27] = (r27 * r21)
			r27 = (0.0 - r4)
			K[29] = fma(r15, r25, r27)
			r25 = (K[25] * K[9])
			r27 = (K[11] * K[26])
			r15 = (0.0 - r25)
			K[37] = fma(K[17], K[26], r15)
			r15 = (0.0 - r27)
			K[10] = fma(K[25], K[27], r15)
			r15 = (K[17] * K[27])
			r27 = A.LocalDiffAttr[1]
			r25 = A.LocalDiffAttr[2]
			r4 = A.LocalDiffAttr[3]
			r21 = (0.0 - r15)
			K[32] = fma(K[11], K[9], r21)
			r21 = (r27 * r9)
			r9 = (r27 * r12)
			r12 = (r27 * r16)
			r27 = fma(r25, r10, r21)
			r10 = fma(r25, r13, r9)
			r9 = fma(r25, r17, r12)
			r12 = fma(r4, K[36], r27)
			r27 = fma(r4, r14, r10)
			r10 = fma(r4, r18, r9)
			K[22] = (0.0 + r12)
			K[21] = (0.0 + r27)
			K[19] = (0.0 + r10)
			r10 = (0.0 - W[17][1])
			r27 = (K[31] + r10)
			r10 = (0.0 - W[17][2])
			r12 = (K[12] + r10)
			K[18] = (0.0 - K[31])
			K[23] = (0.0 - K[12])
			K[30] = (0.0 - K[14])
			r10 = (r27 * r27)
			r27 = (0.0 - W[17][3])
			r4 = (K[14] + r27)
			r27 = fma(r12, r12, r10)
			r10 = fma(r4, r4, r27)
			K[20] = sqrt(r10)
			K[16] = (K[20] > 3)
			r10 = mn(K[20], 3)
			K[33] = (r10 * 0.33333333333333331)
			if K[16] then
				r10 = mx(K[20], 10)
				K[35] = r10
			else
				K[35] = 0.33333333333333331
			end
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
			r5 = K[36]
			r7 = fma(0.5, 0, r9)
			r9 = fma(0.5, 0, r8)
			r8 = (K[28] * r7)
			r7 = (K[24] * r9)
			r9 = (r8 * K[15])
			r6 = (r8 * K[13])
			r10 = fma(r7, K[34], r9)
			r9 = fma(r7, K[8], r6)
			r6 = (0.0 + r10)
			r10 = (r8 * K[7])
			r8 = (0.0 + r9)
			r9 = (K[27] * r6)
			r11 = fma(r7, K[29], r10)
			r10 = fma(K[37], r8, r9)
			r9 = (K[9] * r6)
			r7 = (0.0 + r11)
			r11 = (K[26] * r6)
			r6 = fma(K[10], r8, r9)
			r9 = fma(K[11], r7, r10)
			r10 = fma(K[32], r8, r11)
			r8 = fma(K[17], r7, r6)
			r6 = (0.0 + r9)
			r9 = fma(K[25], r7, r10)
			r7 = (0.0 + r8)
			r8 = (r6 * r6)
			r10 = (0.0 + r9)
			r9 = fma(r7, r7, r8)
			r8 = fma(r10, r10, r9)
			r9 = sqrt(r8)
			r11 = (K[12] + r7)
			r12 = (K[14] + r10)
			r13 = (K[31] + r6)
			r14 = (r9 > 0.0)
			r9 = r13
			r15 = r11
			r16 = r12
			r17 = K[21]
			if r14 then
				r14 = (K[19] * K[19])
				r18 = rsq(r8)
				r8 = (K[22] + 9.99999997E-07)
				r19 = (0.0 < D[2][4])
				r20 = fma(K[21], K[21], r14)
				r21 = fma(r8, r8, r20)
				r20 = (r6 * r18)
				r6 = sqrt(r21)
				r22 = (r7 * r18)
				r7 = (r10 * r18)
				r18 = r14
				r14 = r6
				if r19 then
					r18 = K[21]
				end
				r10 = r18
				if r19 then
					r5 = r8
				end
				r18 = (r6 > 0.0)
				r6 = r5
				if r19 then
					r14 = K[19]
				end
				r5 = r14
				if (not r19) then
					r19 = (K[19] * K[19])
					r14 = A.LocalVecAttr[1]
					r23 = A.LocalVecAttr[2]
					r24 = A.LocalVecAttr[3]
					r25 = (r14 * r14)
					r14 = fma(K[21], K[21], r19)
					r19 = fma(r23, r23, r25)
					r23 = fma(r8, r8, r14)
					r14 = rsq(r23)
					r23 = fma(r24, r24, r19)
					r24 = sqrt(r23)
					r23 = (K[19] * r14)
					r19 = (K[21] * r14)
					r25 = (r8 * r14)
					r14 = (r23 * r24)
					r23 = (r19 * r24)
					r19 = (r25 * r24)
					r5 = r14
					r10 = r23
					r6 = r19
				end
				if r18 then
					r18 = rsq(r21)
					r21 = (K[19] * r18)
					r19 = (K[21] * r18)
					r23 = (r8 * r18)
					r8 = (r5 * 4.1999998092651367)
					r5 = (r10 * 4.1999998092651367)
					r10 = (r6 * 4.1999998092651367)
					r6 = (r21 * r20)
					r21 = fma(r19, r22, r6)
					r22 = fma(r23, r7, r21)
					r23 = fma(r22, r8, r13)
					r8 = fma(r22, r5, r11)
					r5 = fma(r22, r10, r12)
					r9 = r23
					r15 = r8
					r16 = r5
					r17 = r21
				end
			end
			r21 = (K[18] + r9)
			r9 = (K[23] + r15)
			r15 = (K[30] + r16)
			r16 = r17
			r17 = K[20]
			if K[16] then
				r16 = 10
			end
			r5 = r16
			if K[16] then
				r8 = (1.0 / r16)
				r5 = r8
			end
			r8 = fma(K[33], r21, K[31])
			r16 = r8
			if K[16] then
				r8 = (K[35] * r5)
				r17 = r8
			end
			r8 = fma(K[33], r9, K[12])
			r5 = fma(K[33], r15, K[14])
			r23 = r8
			r8 = r5
			if K[16] then
				r5 = fma(r21, r17, K[31])
				r16 = r5
			end
			if K[16] then
				r5 = fma(r9, r17, K[12])
				r23 = r5
			end
			if K[16] then
				r5 = fma(r15, r17, K[14])
				r8 = r5
			end
			r5 = (r16 * W[0][1])
			r15 = (r16 * W[1][1])
			r17 = (r16 * W[2][1])
			r9 = (r16 * W[9][1])
			r21 = (r16 * W[8][1])
			r10 = fma(r23, W[0][2], r5)
			r5 = fma(r23, W[1][2], r15)
			r15 = fma(r23, W[2][2], r17)
			r17 = fma(r23, W[9][2], r9)
			r9 = fma(r8, W[0][3], r10)
			r10 = (r16 * W[3][1])
			r12 = fma(r8, W[1][3], r5)
			r5 = fma(r8, W[2][3], r15)
			r15 = fma(r8, W[9][3], r17)
			r17 = (r9 + W[0][4])
			r9 = fma(r23, W[3][2], r10)
			r10 = (r12 + W[1][4])
			r12 = (r5 + W[2][4])
			r5 = (r17 * W[7][1])
			r22 = fma(r8, W[3][3], r9)
			r9 = (r17 * W[6][1])
			r17 = (r12 + 0.10000000149011612)
			r12 = fma(r10, W[7][2], r5)
			r5 = (r22 + W[3][4])
			r22 = fma(r10, W[6][2], r9)
			r9 = (r16 * W[11][1])
			r16 = (r15 + W[9][4])
			r15 = fma(r17, W[7][3], r12)
			r12 = fma(r17, W[6][3], r22)
			r22 = fma(r23, W[11][2], r9)
			r9 = fma(r23, W[8][2], r21)
			r21 = fma(r5, W[7][4], r15)
			r15 = (1.0 / r21)
			r21 = fma(r5, W[6][4], r12)
			r5 = fma(r8, W[11][3], r22)
			r22 = fma(r8, W[8][3], r9)
			r8 = (r5 + W[11][4])
			r5 = (r22 + W[8][4])
			r22 = (r21 * r15)
			r21 = (r22 * r8)
			r3 = r5
			r4 = r16
			r1 = r21
			r2 = r8
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

