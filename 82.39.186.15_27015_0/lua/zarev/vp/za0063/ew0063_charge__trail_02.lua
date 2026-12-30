-- oink.industries
-- lua source: lua/zarev/vp/za0063/ew0063_charge__trail_02.lua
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
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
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
			r4 = A.ScaleAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = A.RandomAttr[1]
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = sqrt(r9)
			r11 = (r5 > 0.0)
			if r10 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = (r6 > 0.0)
			r6 = r2
			if (not r10) then
				r6 = 0
			end
			r2 = mn(0.0, r7)
			K[31] = r6
			if r11 then
				r12 = rsq(r8)
				r8 = r12
			else
				r8 = 0
			end
			r12 = (r2 + (-0.0))
			r2 = clamp(r12, 0.0, 1.0)
			r12 = r8
			if r5 then
				r8 = rsq(r9)
				r9 = r8
			else
				r9 = 0
			end
			r8 = r9
			if r10 then
				r9 = (r6 * D[8][1])
				K[12] = r9
			else
				K[12] = 0
			end
			if r10 then
				r9 = (r6 * D[9][1])
				K[7] = r9
			else
				K[7] = 0
			end
			if r10 then
				r10 = (r6 * D[10][1])
				K[31] = r10
			end
			if (not r11) then
				r12 = 0
			end
			K[15] = r12
			r10 = (r2 + r4)
			if (not r5) then
				r8 = 0
			end
			K[26] = r8
			if r11 then
				r4 = (r12 * D[8][2])
				K[22] = r4
			else
				K[22] = 0
			end
			if r11 then
				r4 = (r12 * D[9][2])
				K[13] = r4
			else
				K[13] = 0
			end
			if r5 then
				r4 = (r8 * D[8][3])
				K[28] = r4
			else
				K[28] = 0
			end
			if r5 then
				r4 = (r8 * D[9][3])
				K[27] = r4
			else
				K[27] = 0
			end
			if r11 then
				r11 = (r12 * D[10][2])
				K[15] = r11
			end
			if r5 then
				r5 = (r8 * D[10][3])
				K[26] = r5
			end
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[2]
			r8 = A.RandomAttr[3]
			r11 = A.ScaleAttr[2]
			r12 = A.ScaleAttr[3]
			r4 = (r7 + r5)
			r2 = (r5 * 2.0)
			r6 = floor(r2)
			r2 = (r5 + r8)
			r9 = (r7 + r8)
			r13 = fma(r4, 0.5, (-0.5))
			r4 = fma(r2, 0.5, (-0.5))
			r2 = fma(r9, 0.5, (-0.5))
			r9 = (r7 * 2.0)
			r14 = floor(r9)
			r9 = (r8 * 2.0)
			r15 = floor(r9)
			r9 = (r6 < 0.0)
			r16 = (r9 and 1.0 or 0.0)
			r9 = (r3 + 0)
			r17 = (r14 > 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = (r14 < 0.0)
			r14 = (r17 and 1.0 or 0.0)
			r17 = (r13 * 0)
			r13 = (r6 > 0.0)
			r6 = (r13 and 1.0 or 0.0)
			r13 = (0.0 - r14)
			r14 = (r18 + r13)
			r18 = (r15 > 0.0)
			r13 = (r18 and 1.0 or 0.0)
			r18 = (0.0 - r16)
			r16 = (r6 + r18)
			r6 = (r15 < 0.0)
			r15 = (r6 and 1.0 or 0.0)
			r6 = fma(r9, 0.04999995231628418, 1)
			r18 = fma(r9, 0, 1)
			r19 = fma(r9, 0.04999995231628418, 1)
			r9 = (r3 >= 0)
			r20 = (r9 and 1.0 or 0.0)
			r9 = (r4 * 0)
			r4 = (r3 >= 1)
			r3 = (r4 and 1.0 or 0.0)
			r4 = (r2 * 0)
			r2 = (0.0 - r15)
			r15 = (r13 + r2)
			r13 = fma(r20, (-1), 1)
			r2 = fma(r20, (-1), 1)
			r21 = fma(r20, (-1), 1)
			r22 = (0.0 - r3)
			r23 = fma(r20, r22, r20)
			r20 = fma(r17, 2.0, 0)
			r17 = fma(r9, 2.0, 0)
			r9 = fma(r4, 2.0, 0)
			r4 = A.InitRotateAttr[1]
			r22 = A.InitRotateAttr[2]
			r24 = A.InitRotateAttr[3]
			r25 = fma(r6, r23, r21)
			r21 = fma(r18, r23, r13)
			r18 = A.ScaleAttr[4]
			r13 = fma(r19, r23, r2)
			r19 = (r16 * 0)
			r16 = fma(r3, 1.0499999523162842, r25)
			r25 = fma(r3, 1, r21)
			r21 = fma(r3, 1.0499999523162842, r13)
			r13 = (r20 * r19)
			r3 = (r15 * 0)
			r15 = (r14 * 0)
			r14 = (r10 * r16)
			r16 = A.LocalVecAttr[1]
			r10 = A.LocalVecAttr[2]
			r2 = A.LocalVecAttr[3]
			r23 = (r25 * r11)
			r25 = (r1 + D[2][4])
			r11 = fma(r13, (-2.0), r20)
			r20 = A.LocalPosAttr[1]
			r13 = A.LocalPosAttr[2]
			r6 = A.LocalPosAttr[3]
			r26 = (r21 * r12)
			r12 = (r17 * r3)
			r21 = (r9 * r15)
			r27 = (r3 * r22)
			r3 = (r25 * r25)
			r28 = (r19 * r4)
			r19 = (r15 * r24)
			r15 = fma(r12, (-2.0), r17)
			r17 = fma(r21, (-2.0), r9)
			r9 = fma(r27, (-2.0), r22)
			r22 = (r3 * 0)
			r3 = fma(r28, (-2.0), r4)
			r4 = fma(r19, (-2.0), r24)
			r24 = (r7 + (-0.5))
			r7 = (r5 + (-0.5))
			r5 = (r8 + (-0.5))
			r8 = (r22 * 0.5)
			r19 = (r8 * 0)
			r8 = (r22 * 0.5)
			r28 = (r8 * (-1))
			r8 = (r22 * 0.5)
			r22 = (r8 * 0)
			r8 = fma(r24, 6.2831854820251465, r3)
			r24 = fma(r5, 6.2831854820251465, r4)
			r5 = fma(r7, 6.2831854820251465, r9)
			K[23] = (r14 * D[3][2])
			K[32] = (r23 * D[3][3])
			r23 = fma(r25, r16, r19)
			r19 = fma(r11, r1, r8)
			r8 = fma(r17, r1, r24)
			r17 = fma(r15, r1, r5)
			r5 = fma(r25, r10, r28)
			r28 = fma(r23, r18, r20)
			K[34] = (r26 * D[3][4])
			r26 = sin(r19)
			r20 = cos(r19)
			r19 = fma(r5, r18, r13)
			r13 = cos(r8)
			r5 = sin(r8)
			r8 = fma(r25, r2, r22)
			r2 = sin(r17)
			r22 = (r28 * D[4][1])
			r25 = cos(r17)
			r17 = (r28 * D[6][1])
			r23 = (r28 * D[5][1])
			r28 = fma(r8, r18, r6)
			r6 = fma(r19, D[4][2], r22)
			r22 = fma(r19, D[6][2], r17)
			r17 = (r26 * r13)
			r8 = (r5 * r20)
			r18 = (r26 * r5)
			r10 = (r13 * r20)
			r1 = fma(r19, D[5][2], r23)
			r23 = fma(r28, D[4][3], r6)
			K[8] = (r25 * r13)
			r13 = (0.0 - r8)
			K[10] = fma(r2, r17, r13)
			K[9] = (r25 * r26)
			K[19] = fma(r2, r18, r10)
			r26 = fma(r28, D[5][3], r1)
			K[21] = (r23 + D[4][4])
			K[20] = (r25 * r5)
			K[14] = (r25 * r20)
			K[17] = fma(r2, r10, r18)
			r18 = fma(r28, D[6][3], r22)
			K[24] = (r26 + D[5][4])
			r26 = (0.0 - W[17][1])
			r22 = (K[21] + r26)
			r26 = (0.0 - r17)
			K[25] = fma(r2, r8, r26)
			r8 = (0.0 - W[17][2])
			r26 = (K[24] + r8)
			r8 = (r22 * r22)
			K[18] = (r18 + D[6][4])
			K[33] = (0.0 - r2)
			r2 = fma(r26, r26, r8)
			r8 = (0.0 - W[17][3])
			r26 = (K[18] + r8)
			r8 = fma(r26, r26, r2)
			r2 = sqrt(r8)
			r8 = mn(r2, 3)
			K[29] = (r8 * 0.33333333333333331)
			K[30] = (0.0 - K[21])
			K[16] = (0.0 - K[24])
			K[11] = (0.0 - K[18])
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
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[23] * r8)
			r8 = (K[32] * r5)
			r5 = (K[34] * r7)
			r7 = (r8 * K[10])
			r9 = (r8 * K[19])
			r10 = fma(r6, K[8], r7)
			r7 = (r8 * K[9])
			r11 = fma(r6, K[20], r9)
			r9 = fma(K[17], r5, r10)
			r10 = fma(r6, K[33], r7)
			r7 = fma(K[25], r5, r11)
			r11 = (0.0 * r8)
			r8 = (0.0 + r9)
			r9 = fma(K[14], r5, r10)
			r10 = (0.0 + r7)
			r7 = fma(0.0, r6, r11)
			r6 = (r8 * K[12])
			r11 = (r8 * K[7])
			r12 = (0.0 + r9)
			r9 = fma(0.0, r5, r7)
			r7 = fma(r10, K[22], r6)
			r6 = (r8 * K[31])
			r8 = fma(r10, K[13], r11)
			r11 = (r9 + 1.0)
			r9 = fma(r12, K[28], r7)
			r7 = fma(r10, K[15], r6)
			r6 = fma(r12, K[27], r8)
			r8 = fma(K[21], r11, r9)
			r9 = fma(r12, K[26], r7)
			r12 = fma(K[24], r11, r6)
			r6 = (K[30] + r8)
			r8 = fma(K[18], r11, r9)
			r11 = (K[16] + r12)
			r12 = fma(K[29], r6, K[21])
			r6 = (K[11] + r8)
			r8 = fma(K[29], r11, K[24])
			r11 = (r12 * W[0][1])
			r9 = fma(K[29], r6, K[18])
			r6 = (r12 * W[1][1])
			r7 = (r12 * W[2][1])
			r10 = (r12 * W[9][1])
			r5 = fma(r8, W[0][2], r11)
			r11 = fma(r8, W[1][2], r6)
			r6 = fma(r8, W[2][2], r7)
			r7 = (r12 * W[3][1])
			r13 = fma(r8, W[9][2], r10)
			r10 = fma(r9, W[0][3], r5)
			r5 = fma(r9, W[1][3], r11)
			r11 = fma(r9, W[2][3], r6)
			r6 = fma(r8, W[3][2], r7)
			r7 = fma(r9, W[9][3], r13)
			r13 = (r10 + W[0][4])
			r10 = (r5 + W[1][4])
			r5 = (r11 + W[2][4])
			r11 = fma(r9, W[3][3], r6)
			r6 = (r7 + W[9][4])
			r7 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r5 + 0.10000000149011612)
			r5 = (r11 + W[3][4])
			r11 = fma(r10, W[7][2], r7)
			r7 = fma(r10, W[6][2], r14)
			r14 = (r12 * W[11][1])
			r10 = (r12 * W[8][1])
			r12 = fma(r13, W[7][3], r11)
			r11 = fma(r13, W[6][3], r7)
			r7 = fma(r8, W[11][2], r14)
			r14 = fma(r8, W[8][2], r10)
			r8 = fma(r5, W[7][4], r12)
			r12 = fma(r5, W[6][4], r11)
			r11 = (1.0 / r8)
			r8 = fma(r9, W[11][3], r7)
			r7 = fma(r9, W[8][3], r14)
			r14 = (r8 + W[11][4])
			r8 = (r7 + W[8][4])
			r7 = (r12 * r11)
			r11 = (r7 * r14)
			r2 = r8
			r4 = r6
			r1 = r11
			r3 = r14
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

