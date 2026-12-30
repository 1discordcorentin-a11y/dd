-- oink.industries
-- lua source: lua/zarev/vp/za0225/ew0225_bullet__tubu_col.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32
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
			K[27] = A.EmtMat2Attr[3]
			r11 = A.EmtMat2Attr[4]
			r12 = A.EmtMat1Attr[1]
			r13 = A.EmtMat1Attr[2]
			r14 = A.EmtMat1Attr[3]
			r15 = A.EmtMat1Attr[4]
			r16 = A.EmtMat0Attr[1]
			r17 = A.EmtMat0Attr[2]
			r18 = A.EmtMat0Attr[3]
			r19 = A.EmtMat0Attr[4]
			r20 = (r4 * 2.0)
			r21 = floor(r20)
			r20 = (r5 * 2.0)
			r22 = A.RandomAttr[3]
			r23 = (r9 * r2)
			r24 = (r12 * r2)
			r25 = (r16 * r2)
			r2 = floor(r20)
			r20 = fma(r13, r7, r24)
			r24 = fma(r17, r7, r25)
			r25 = fma(r10, r7, r23)
			r23 = (r2 > 0.0)
			r7 = (r23 and 1.0 or 0.0)
			r23 = (r2 < 0.0)
			r2 = (r23 and 1.0 or 0.0)
			r23 = fma(r14, r8, r20)
			r20 = fma(K[27], r8, r25)
			r25 = fma(r18, r8, r24)
			r8 = (r3 + 0)
			r24 = (0.0 - r2)
			r2 = (r7 + r24)
			r24 = (r22 * 2.0)
			r7 = floor(r24)
			K[35] = (r23 + r15)
			r23 = fma(r8, (-1), 1)
			r15 = (r4 + r5)
			r24 = (r5 + r22)
			K[33] = (r20 + r11)
			r20 = (r4 + r22)
			r11 = (r1 * (-0.014499555797527194))
			r1 = fma(r15, 0.5, (-0.5))
			r15 = fma(r24, 0.5, (-0.5))
			r24 = (r21 > 0.0)
			r26 = (r24 and 1.0 or 0.0)
			r24 = fma(r8, (-1), 1)
			r8 = (r21 < 0.0)
			r21 = (r8 and 1.0 or 0.0)
			K[20] = (r25 + r19)
			r19 = (r3 >= 1)
			r25 = (r19 and 1.0 or 0.0)
			r19 = (r1 * 0)
			r1 = (r7 > 0.0)
			r8 = (r1 and 1.0 or 0.0)
			r1 = (r15 * 0)
			r15 = (r7 < 0.0)
			r7 = (r15 and 1.0 or 0.0)
			r15 = A.InitRotateAttr[1]
			r27 = A.InitRotateAttr[2]
			r28 = A.InitRotateAttr[3]
			r29 = (r3 >= 0)
			r3 = (r29 and 1.0 or 0.0)
			r29 = fma(r20, 0.5, (-0.5))
			K[15] = r5
			r20 = (0.0 - r21)
			r21 = (r26 + r20)
			r26 = exp2(r11)
			r11 = fma(r3, (-1), 1)
			r20 = (0.0 - r3)
			r30 = fma(r25, r20, r3)
			r20 = (r2 * 1)
			r2 = (0.0 - r7)
			r7 = (r8 + r2)
			r2 = fma(r3, (-1), 1)
			r3 = (r29 * 0)
			r29 = fma(r24, r30, r11)
			r11 = (0.0 - K[20])
			r24 = (r11 + W[17][1])
			r11 = fma(r19, 2.0, 0.087266460061073303)
			r19 = (r7 * 1)
			r7 = fma(r23, r30, r2)
			r30 = fma(r26, (-100.00009536752259), 100.00009536752259)
			r26 = (r21 * 1)
			r21 = A.ScaleAttr[2]
			r2 = (0.0 - K[35])
			r23 = (r2 + W[17][2])
			r2 = (r24 * r24)
			r8 = (r11 * r20)
			r31 = fma(r25, 0, r7)
			r7 = (r20 * r15)
			r20 = (0.0 - K[33])
			r32 = (r20 + W[17][3])
			r20 = fma(r25, 0, r29)
			r29 = fma(r23, r23, r2)
			r2 = fma(r8, (-2.0), r11)
			r11 = (r6 * r31)
			r6 = fma(r7, (-2.0), r15)
			r15 = (r26 * r28)
			r7 = fma(r1, 2.0, 0.087266460061073303)
			r1 = fma(r32, r32, r29)
			r29 = fma(r3, 2.0, 0.087266460061073303)
			r3 = rsq(r1)
			r1 = (r19 * r27)
			r31 = fma(r15, (-2.0), r28)
			r28 = (r7 * r19)
			r19 = (r5 + (-0.5))
			r5 = (r22 + (-0.5))
			r22 = (r29 * r26)
			r26 = fma(r1, (-2.0), r27)
			r27 = (r20 * r21)
			r20 = (r4 + (-0.5))
			r4 = fma(r28, (-2.0), r7)
			r28 = fma(r22, (-2.0), r29)
			K[12] = (r32 * r3)
			K[10] = (r24 * r3)
			K[16] = (r23 * r3)
			r3 = fma(r19, 6.2831854820251465, r26)
			r26 = fma(r5, 6.2831854820251465, r31)
			r5 = fma(r20, 6.2831854820251465, r6)
			r20 = (0.0 - W[1][2])
			r6 = (K[12] * r20)
			r20 = (0.0 - W[1][3])
			r31 = (K[10] * r20)
			r20 = (0.0 - W[1][1])
			r19 = (K[16] * r20)
			r20 = fma(r4, r30, r3)
			r4 = fma(r28, r30, r26)
			r26 = fma(r2, r30, r5)
			r2 = (0.0 - W[1][3])
			r5 = (0.0 - r6)
			r6 = fma(K[16], r2, r5)
			r2 = (0.0 - W[1][1])
			r5 = (0.0 - r31)
			r31 = fma(K[12], r2, r5)
			r5 = (0.0 - W[1][2])
			r2 = (0.0 - r19)
			r19 = fma(K[10], r5, r2)
			r5 = cos(r20)
			r2 = (r6 * r6)
			r30 = sin(r20)
			r20 = cos(r4)
			K[19] = (r27 * D[3][3])
			r27 = sin(r4)
			r4 = fma(r31, r31, r2)
			r2 = sin(r26)
			K[23] = (r11 * D[3][2])
			r11 = cos(r26)
			r26 = fma(r19, r19, r4)
			r4 = rsq(r26)
			K[13] = (r20 * r5)
			K[14] = (0.0 - r27)
			r26 = (r30 * r2)
			r28 = (r11 * r5)
			K[34] = (r11 * r20)
			r3 = (r30 * r11)
			r11 = (r2 * r5)
			K[7] = (r2 * r20)
			K[8] = fma(r27, r28, r26)
			K[25] = (r31 * r4)
			K[26] = (r6 * r4)
			K[36] = (r19 * r4)
			r4 = (0.0 - r3)
			K[30] = fma(r27, r11, r4)
			r4 = (K[12] * K[25])
			r27 = (K[10] * K[36])
			r11 = (0.0 - r4)
			K[11] = fma(K[16], K[36], r11)
			r11 = (0.0 - r27)
			K[24] = fma(K[12], K[26], r11)
			r11 = (K[16] * K[26])
			r27 = (0.0 - r11)
			K[17] = fma(K[10], K[25], r27)
			r27 = A.LocalDiffAttr[1]
			r11 = A.LocalDiffAttr[2]
			r4 = A.LocalDiffAttr[3]
			r3 = (r27 * r9)
			r9 = (r27 * r12)
			r12 = (r27 * r16)
			r16 = fma(r11, r10, r3)
			r10 = fma(r11, r17, r12)
			r17 = fma(r11, r13, r9)
			r9 = fma(r4, K[27], r16)
			r16 = fma(r4, r18, r10)
			r10 = fma(r4, r14, r17)
			K[32] = (0.0 + r16)
			K[21] = (0.0 + r9)
			K[18] = (0.0 + r10)
			r10 = (0.0 - W[17][1])
			r9 = (K[20] + r10)
			r10 = (r9 * r9)
			r9 = (0.0 - W[17][2])
			r16 = (K[35] + r9)
			r9 = fma(r16, r16, r10)
			r16 = (0.0 - W[17][3])
			r10 = (K[33] + r16)
			r16 = fma(r10, r10, r9)
			r10 = sqrt(r16)
			r16 = mn(r10, 4)
			K[22] = (r10 > 4)
			K[9] = (r16 * 0.25)
			if K[22] then
				r16 = 11
			else
				r16 = 3
			end
			r9 = r16
			if K[22] then
				r4 = (1.0 / r16)
				r9 = r4
			end
			if K[22] then
				r4 = mx(r10, 11)
				r10 = r4
			else
				r10 = 0
			end
			if K[22] then
				r4 = (r10 * r9)
				K[15] = r4
			end
			K[31] = (0.0 - K[20])
			K[29] = (0.0 - K[35])
			K[28] = (0.0 - K[33])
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
			r5 = K[27]
			r7 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0, r9)
			r9 = (K[19] * r8)
			r8 = (K[23] * r7)
			r7 = (r9 * K[14])
			r6 = fma(r8, K[13], r7)
			r7 = (r9 * K[34])
			r10 = (0.0 + r6)
			r6 = fma(r8, K[8], r7)
			r7 = (r9 * K[7])
			r9 = (K[26] * r10)
			r11 = (0.0 + r6)
			r6 = fma(r8, K[30], r7)
			r7 = fma(K[11], r11, r9)
			r9 = (K[25] * r10)
			r8 = (0.0 + r6)
			r6 = (K[36] * r10)
			r10 = fma(K[24], r11, r9)
			r9 = fma(K[10], r8, r7)
			r7 = fma(K[17], r11, r6)
			r6 = fma(K[16], r8, r10)
			r10 = (0.0 + r9)
			r9 = fma(K[12], r8, r7)
			r8 = (0.0 + r6)
			r6 = (r10 * r10)
			r7 = (0.0 + r9)
			r9 = fma(r8, r8, r6)
			r6 = fma(r7, r7, r9)
			r9 = sqrt(r6)
			r11 = (K[35] + r8)
			r12 = (r9 > 0.0)
			r9 = (K[20] + r10)
			r13 = (K[33] + r7)
			r14 = r9
			r15 = r11
			r16 = r13
			if r12 then
				r12 = (K[32] * K[32])
				r17 = rsq(r6)
				r6 = (K[21] + 9.99999997E-07)
				r18 = (0.0 < D[2][4])
				r19 = fma(K[18], K[18], r12)
				r20 = fma(r6, r6, r19)
				r19 = (r10 * r17)
				r10 = sqrt(r20)
				r21 = (r8 * r17)
				r8 = (r7 * r17)
				r7 = r12
				r12 = r10
				if r18 then
					r7 = K[18]
				end
				r17 = r7
				if r18 then
					r5 = r6
				end
				r7 = (r10 > 0.0)
				r10 = r5
				if r18 then
					r12 = K[32]
				end
				r5 = r12
				if (not r18) then
					r18 = (K[32] * K[32])
					r12 = A.LocalVecAttr[1]
					r22 = A.LocalVecAttr[2]
					r23 = A.LocalVecAttr[3]
					r24 = (r12 * r12)
					r12 = fma(K[18], K[18], r18)
					r18 = fma(r22, r22, r24)
					r24 = fma(r6, r6, r12)
					r12 = rsq(r24)
					r24 = fma(r23, r23, r18)
					r18 = sqrt(r24)
					r24 = (K[32] * r12)
					r23 = (K[18] * r12)
					r22 = (r6 * r12)
					r12 = (r24 * r18)
					r24 = (r23 * r18)
					r23 = (r22 * r18)
					r10 = r23
					r5 = r12
					r17 = r24
				end
				if r7 then
					r7 = (r10 * 1)
					r10 = rsq(r20)
					r20 = (K[32] * r10)
					r24 = (K[18] * r10)
					r12 = (r6 * r10)
					r6 = (r20 * r19)
					r20 = (r5 * 1)
					r5 = (r17 * 1)
					r17 = fma(r24, r21, r6)
					r6 = fma(r12, r8, r17)
					r12 = fma(r6, r20, r9)
					r20 = fma(r6, r5, r11)
					r11 = fma(r6, r7, r13)
					r14 = r12
					r15 = r20
					r16 = r11
				end
			end
			r11 = (K[31] + r14)
			r14 = (K[29] + r15)
			r15 = fma(K[9], r11, K[20])
			r20 = fma(K[9], r14, K[35])
			r12 = (K[28] + r16)
			r16 = r15
			r15 = r20
			if K[22] then
				r20 = fma(r11, K[15], K[20])
				r16 = r20
			end
			if K[22] then
				r20 = fma(r14, K[15], K[35])
				r15 = r20
			end
			r20 = fma(K[9], r12, K[33])
			r14 = r20
			if K[22] then
				r20 = fma(r12, K[15], K[33])
				r14 = r20
			end
			r20 = (r16 * W[0][1])
			r12 = (r16 * W[1][1])
			r11 = (r16 * W[11][1])
			r7 = fma(r15, W[0][2], r20)
			r20 = fma(r15, W[1][2], r12)
			r12 = fma(r15, W[11][2], r11)
			r11 = fma(r14, W[0][3], r7)
			r7 = (r16 * W[3][1])
			r6 = (r16 * W[9][1])
			r13 = (r16 * W[8][1])
			r5 = (r16 * W[2][1])
			r16 = (r11 + W[0][4])
			r11 = fma(r14, W[1][3], r20)
			r20 = fma(r15, W[2][2], r5)
			r5 = fma(r15, W[3][2], r7)
			r7 = fma(r15, W[9][2], r6)
			r6 = fma(r15, W[8][2], r13)
			r13 = (r16 * W[7][1])
			r15 = (r11 + W[1][4])
			r11 = (r16 * W[6][1])
			r16 = fma(r15, W[7][2], r13)
			r13 = fma(r15, W[6][2], r11)
			r11 = fma(r14, W[2][3], r20)
			r20 = fma(r14, W[3][3], r5)
			r5 = (r11 + W[2][4])
			r11 = (r20 + W[3][4])
			r20 = (r5 + 0.10000000149011612)
			r5 = fma(r14, W[11][3], r12)
			r12 = fma(r20, W[7][3], r16)
			r16 = fma(r20, W[6][3], r13)
			r20 = fma(r11, W[7][4], r12)
			r12 = fma(r11, W[6][4], r16)
			r16 = (1.0 / r20)
			r20 = fma(r14, W[8][3], r6)
			r6 = (r5 + W[11][4])
			r5 = (r12 * r16)
			r16 = fma(r14, W[9][3], r7)
			r14 = (r5 * r6)
			r5 = (r16 + W[9][4])
			r16 = (r20 + W[8][4])
			r3 = r16
			r2 = r5
			r1 = r14
			r4 = r6
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

