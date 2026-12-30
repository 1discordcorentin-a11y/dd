-- oink.industries
-- lua source: lua/zarev/vp/za0370/ew0370_bullet__spark.lua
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
			r5 = A.RandomAttr[2]
			r2 = (r4 * 2.0)
			r7 = A.LocalPosAttr[1]
			r8 = A.LocalPosAttr[2]
			r9 = A.LocalPosAttr[3]
			r10 = floor(r2)
			r2 = A.EmtMat2Attr[1]
			r11 = A.EmtMat2Attr[2]
			K[11] = A.EmtMat2Attr[3]
			r12 = A.EmtMat2Attr[4]
			r13 = A.EmtMat1Attr[1]
			r14 = A.EmtMat1Attr[2]
			r15 = A.EmtMat1Attr[3]
			r16 = A.EmtMat1Attr[4]
			r17 = A.EmtMat0Attr[1]
			r18 = A.EmtMat0Attr[2]
			r19 = A.EmtMat0Attr[3]
			r20 = A.EmtMat0Attr[4]
			r21 = A.RandomAttr[3]
			r22 = (r2 * r7)
			r23 = (r5 * 2.0)
			r24 = floor(r23)
			r23 = (r13 * r7)
			r25 = (r17 * r7)
			r7 = (r21 * 2.0)
			r26 = fma(r11, r8, r22)
			r22 = floor(r7)
			r7 = fma(r14, r8, r23)
			r23 = fma(r18, r8, r25)
			r25 = (r3 + 0)
			r8 = (r10 < 0.0)
			r27 = (r8 and 1.0 or 0.0)
			r8 = (r24 < 0.0)
			r28 = (r8 and 1.0 or 0.0)
			r8 = fma(r15, r9, r7)
			r7 = (r24 > 0.0)
			r24 = (r7 and 1.0 or 0.0)
			r7 = (r10 > 0.0)
			r10 = (r7 and 1.0 or 0.0)
			r7 = fma(K[11], r9, r26)
			r26 = (r22 < 0.0)
			r29 = (r26 and 1.0 or 0.0)
			K[27] = (r8 + r16)
			r8 = (r22 > 0.0)
			r22 = (r8 and 1.0 or 0.0)
			r8 = fma(r19, r9, r23)
			r9 = (0.0 - r28)
			r28 = (r9 + r24)
			r24 = (0.0 - r27)
			r27 = (r24 + r10)
			r10 = fma(r25, (-0.99000000022351742), 1)
			r24 = fma(r25, (-0.99000000022351742), 1)
			r25 = (r4 + r5)
			r9 = (r3 >= 0)
			r23 = (r9 and 1.0 or 0.0)
			r9 = (r3 >= 1)
			r3 = (r9 and 1.0 or 0.0)
			r9 = (0.0 - r29)
			r29 = (r9 + r22)
			K[29] = (r8 + r20)
			r8 = fma(r25, 0.5, (-0.5))
			r25 = (r28 * 1)
			r28 = (r1 * (-0.014499555797527194))
			r1 = fma(r23, (-1), 1)
			r20 = fma(r23, (-1), 1)
			r22 = (0.0 - r3)
			r9 = fma(r23, r22, r23)
			r23 = (r8 * 0)
			r8 = (0.0 - K[29])
			r22 = (r8 + W[17][1])
			K[26] = (r7 + r12)
			r7 = A.ScaleAttr[2]
			r12 = (0.0 - K[27])
			r8 = (r12 + W[17][2])
			r12 = exp2(r28)
			r28 = (r5 + r21)
			r16 = A.InitRotateAttr[1]
			r26 = A.InitRotateAttr[2]
			r30 = A.InitRotateAttr[3]
			r31 = fma(r23, 2.0, 0.087266460061073303)
			r23 = (r22 * r22)
			r32 = (r4 + r21)
			r33 = fma(r10, r9, r1)
			r10 = fma(r24, r9, r20)
			r20 = (r29 * 1)
			r29 = (r31 * r25)
			r9 = (0.0 - K[26])
			r24 = (r9 + W[17][3])
			r9 = fma(r8, r8, r23)
			r23 = (r27 * 1)
			r27 = fma(r28, 0.5, (-0.5))
			r28 = fma(r32, 0.5, (-0.5))
			r32 = fma(r3, 0.0099999997764825821, r33)
			r33 = fma(r3, 0.0099999997764825821, r10)
			r10 = fma(r29, (-2.0), r31)
			r31 = fma(r24, r24, r9)
			r9 = (r27 * 0)
			r27 = rsq(r31)
			r31 = (r28 * 0)
			r28 = (r6 * r32)
			r32 = fma(r12, (-100.00009536752259), 100.00009536752259)
			r12 = (r21 + (-0.5))
			r21 = (r23 * r30)
			r6 = (r25 * r16)
			r25 = (r20 * r26)
			r29 = fma(r9, 2.0, 0.087266460061073303)
			r9 = fma(r31, 2.0, 0.087266460061073303)
			r31 = (r33 * r7)
			r33 = fma(r21, (-2.0), r30)
			r30 = fma(r6, (-2.0), r16)
			r16 = (r4 + (-0.5))
			r4 = fma(r25, (-2.0), r26)
			r25 = (r9 * r23)
			r23 = (r29 * r20)
			r20 = (r5 + (-0.5))
			K[16] = (r24 * r27)
			r24 = fma(r16, 6.2831854820251465, r30)
			r30 = fma(r12, 6.2831854820251465, r33)
			r33 = fma(r25, (-2.0), r9)
			r9 = fma(r23, (-2.0), r29)
			r23 = fma(r20, 6.2831854820251465, r4)
			K[13] = (r22 * r27)
			r22 = fma(r10, r32, r24)
			K[32] = (r8 * r27)
			r27 = (0.0 - W[1][2])
			r8 = (K[16] * r27)
			r27 = fma(r33, r32, r30)
			r30 = fma(r9, r32, r23)
			r9 = (0.0 - W[1][3])
			r23 = (K[13] * r9)
			K[33] = (r31 * D[3][3])
			r31 = (0.0 - W[1][3])
			r9 = (0.0 - r8)
			r8 = fma(K[32], r31, r9)
			r9 = (0.0 - W[1][1])
			r31 = (K[32] * r9)
			r9 = (0.0 - W[1][1])
			r32 = (0.0 - r23)
			r23 = fma(K[16], r9, r32)
			r32 = cos(r22)
			r9 = (r8 * r8)
			r33 = sin(r30)
			r24 = cos(r30)
			r30 = sin(r22)
			r22 = (0.0 - W[1][2])
			r10 = (0.0 - r31)
			r31 = fma(K[13], r22, r10)
			r10 = cos(r27)
			K[19] = (r28 * D[3][2])
			r28 = sin(r27)
			r27 = fma(r23, r23, r9)
			r9 = fma(r31, r31, r27)
			r27 = rsq(r9)
			r9 = (r30 * r33)
			r22 = (r32 * r24)
			K[30] = (r10 * r32)
			K[14] = (0.0 - r28)
			K[31] = (r10 * r24)
			r20 = (r32 * r33)
			r33 = (r30 * r24)
			K[34] = fma(r28, r22, r9)
			K[8] = (r10 * r30)
			K[9] = (r23 * r27)
			K[23] = (r8 * r27)
			K[24] = (r31 * r27)
			r31 = (0.0 - r20)
			K[28] = fma(r28, r33, r31)
			r33 = (K[16] * K[9])
			r31 = (K[13] * K[24])
			r28 = (0.0 - r33)
			K[12] = fma(K[32], K[24], r28)
			r28 = (0.0 - r31)
			K[10] = fma(K[16], K[23], r28)
			r28 = (K[32] * K[23])
			r31 = (0.0 - r28)
			K[17] = fma(K[13], K[9], r31)
			r31 = A.LocalDiffAttr[1]
			r28 = A.LocalDiffAttr[2]
			r33 = A.LocalDiffAttr[3]
			r20 = (r31 * r2)
			r2 = (r31 * r13)
			r13 = (r31 * r17)
			r31 = fma(r28, r11, r20)
			r11 = fma(r28, r14, r2)
			r14 = fma(r28, r18, r13)
			r18 = fma(r33, K[11], r31)
			r31 = fma(r33, r15, r11)
			r15 = fma(r33, r19, r14)
			K[18] = (0.0 + r18)
			K[22] = (0.0 + r31)
			K[25] = (0.0 + r15)
			r15 = (0.0 - W[17][1])
			r31 = (K[29] + r15)
			r15 = (0.0 - W[17][2])
			r18 = (K[27] + r15)
			K[21] = (0.0 - K[29])
			K[15] = (0.0 - K[27])
			r15 = (r31 * r31)
			r31 = (0.0 - W[17][3])
			r19 = (K[26] + r31)
			r31 = fma(r18, r18, r15)
			r15 = fma(r19, r19, r31)
			r19 = sqrt(r15)
			r15 = mx(r19, 20)
			K[20] = (r15 * 0.050000000000000003)
			K[7] = (0.0 - K[26])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24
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
			r5 = K[11]
			r7 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0, r9)
			r9 = (K[33] * r8)
			r8 = (K[19] * r7)
			r7 = (r9 * K[14])
			r6 = (r9 * K[30])
			r10 = fma(r8, K[31], r7)
			r7 = fma(r8, K[34], r6)
			r6 = (0.0 + r10)
			r10 = (r9 * K[8])
			r9 = (0.0 + r7)
			r7 = (K[23] * r6)
			r11 = fma(r8, K[28], r10)
			r8 = fma(K[12], r9, r7)
			r7 = (K[9] * r6)
			r10 = (0.0 + r11)
			r11 = (K[24] * r6)
			r6 = fma(K[10], r9, r7)
			r7 = fma(K[13], r10, r8)
			r8 = fma(K[17], r9, r11)
			r11 = fma(K[32], r10, r6)
			r6 = (0.0 + r7)
			r7 = fma(K[16], r10, r8)
			r8 = (0.0 + r11)
			r11 = (r6 * r6)
			r10 = (0.0 + r7)
			r7 = fma(r8, r8, r11)
			r11 = fma(r10, r10, r7)
			r7 = sqrt(r11)
			r9 = (K[29] + r6)
			r12 = (K[27] + r8)
			r13 = (r7 > 0.0)
			r7 = (K[26] + r10)
			r14 = r9
			r15 = r12
			r16 = r7
			if r13 then
				r13 = (K[25] * K[25])
				r17 = rsq(r11)
				r11 = (K[18] + 9.99999997E-07)
				r18 = (0.0 < D[2][4])
				r19 = fma(K[22], K[22], r13)
				r13 = fma(r11, r11, r19)
				r20 = (r6 * r17)
				r6 = sqrt(r13)
				r21 = (r8 * r17)
				r8 = (r10 * r17)
				r17 = r19
				r19 = r6
				if r18 then
					r17 = K[22]
				end
				r10 = r17
				if r18 then
					r5 = r11
				end
				r17 = (r6 > 0.0)
				r6 = r5
				if r18 then
					r19 = K[25]
				end
				r5 = r19
				if (not r18) then
					r18 = (K[25] * K[25])
					r19 = A.LocalVecAttr[1]
					r22 = A.LocalVecAttr[2]
					r23 = A.LocalVecAttr[3]
					r24 = fma(K[22], K[22], r18)
					r18 = fma(r11, r11, r24)
					r24 = rsq(r18)
					r18 = (r19 * r19)
					r19 = fma(r22, r22, r18)
					r22 = (K[22] * r24)
					r18 = fma(r23, r23, r19)
					r23 = (K[25] * r24)
					r19 = sqrt(r18)
					r18 = (r11 * r24)
					r24 = (r22 * r19)
					r22 = (r23 * r19)
					r23 = (r18 * r19)
					r10 = r24
					r5 = r22
					r6 = r23
				end
				if r17 then
					r17 = (r10 * 5)
					r10 = rsq(r13)
					r13 = (K[25] * r10)
					r23 = (K[22] * r10)
					r22 = (r11 * r10)
					r10 = (r5 * 5)
					r5 = (r6 * 5)
					r6 = (r13 * r20)
					r20 = fma(r23, r21, r6)
					r6 = fma(r22, r8, r20)
					r8 = fma(r6, r10, r9)
					r10 = fma(r6, r17, r12)
					r12 = fma(r6, r5, r7)
					r14 = r8
					r15 = r10
					r16 = r12
				end
			end
			r12 = (K[21] + r14)
			r14 = (K[15] + r15)
			r15 = (K[7] + r16)
			r16 = fma(K[20], r12, K[29])
			r12 = fma(K[20], r14, K[27])
			r14 = fma(K[20], r15, K[26])
			r15 = (r16 * W[0][1])
			r10 = (r16 * W[1][1])
			r8 = (r16 * W[2][1])
			r6 = (r16 * W[9][1])
			r5 = fma(r12, W[0][2], r15)
			r15 = fma(r12, W[1][2], r10)
			r10 = fma(r12, W[2][2], r8)
			r8 = (r16 * W[3][1])
			r7 = fma(r12, W[9][2], r6)
			r6 = fma(r14, W[0][3], r5)
			r5 = fma(r14, W[1][3], r15)
			r15 = fma(r14, W[2][3], r10)
			r10 = fma(r12, W[3][2], r8)
			r8 = fma(r14, W[9][3], r7)
			r7 = (r6 + W[0][4])
			r6 = (r5 + W[1][4])
			r5 = (r15 + W[2][4])
			r15 = fma(r14, W[3][3], r10)
			r10 = (r7 * W[7][1])
			r17 = (r7 * W[6][1])
			r7 = (r5 + 0.10000000149011612)
			r5 = (r15 + W[3][4])
			r15 = fma(r6, W[7][2], r10)
			r10 = fma(r6, W[6][2], r17)
			r6 = (r16 * W[11][1])
			r17 = (r16 * W[8][1])
			r16 = fma(r7, W[7][3], r15)
			r15 = fma(r7, W[6][3], r10)
			r10 = fma(r12, W[11][2], r6)
			r6 = fma(r12, W[8][2], r17)
			r12 = fma(r5, W[7][4], r16)
			r16 = fma(r5, W[6][4], r15)
			r15 = (1.0 / r12)
			r12 = fma(r14, W[11][3], r10)
			r10 = fma(r14, W[8][3], r6)
			r6 = (r12 + W[11][4])
			r12 = (r10 + W[8][4])
			r10 = (r16 * r15)
			r16 = (r8 + W[9][4])
			r8 = (r10 * r6)
			r3 = r12
			r2 = r16
			r1 = r8
			r4 = r6
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

