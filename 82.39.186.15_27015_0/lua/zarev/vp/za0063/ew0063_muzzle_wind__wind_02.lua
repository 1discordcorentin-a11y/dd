-- oink.industries
-- lua source: lua/zarev/vp/za0063/ew0063_muzzle_wind__wind_02.lua
local H = ...
local abs = H.abs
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
			r4 = (r1 + 0)
			r5 = A.RandomAttr[3]
			r6 = A.ScaleAttr[1]
			r7 = A.ScaleAttr[2]
			r8 = A.ScaleAttr[3]
			r9 = (D[8][1] * D[8][1])
			r10 = (r2 * 1)
			r11 = fma(r4, 0.050000000000000003, r10)
			r10 = floor(r11)
			r4 = (D[9][1] * D[9][1])
			r12 = fma(D[8][2], D[8][2], r9)
			r9 = (D[10][1] * D[10][1])
			r13 = fma(D[9][2], D[9][2], r4)
			r4 = fma(D[10][2], D[10][2], r9)
			r9 = (r5 * 2.0)
			r14 = floor(r9)
			r9 = (r3 * 2.0)
			r15 = floor(r9)
			r9 = (r7 * 1)
			r7 = mn(0.0, r2)
			r16 = (r8 * 1)
			r8 = (r2 * 2.0)
			r17 = floor(r8)
			r8 = (r7 + (-0.0))
			r7 = clamp(r8, 0.0, 1.0)
			r8 = (r15 < 0.0)
			r18 = (r8 and 1.0 or 0.0)
			r8 = (r15 > 0.0)
			r15 = (r8 and 1.0 or 0.0)
			r8 = (r7 + r6)
			r7 = (r14 < 0.0)
			r6 = (r7 and 1.0 or 0.0)
			r7 = fma(D[8][3], D[8][3], r12)
			r12 = (r14 > 0.0)
			r14 = (r12 and 1.0 or 0.0)
			r12 = sqrt(r7)
			r19 = (0.0 - r18)
			r18 = (r19 + r15)
			r19 = (r2 + r5)
			r15 = fma(D[10][3], D[10][3], r4)
			r4 = (r3 + r5)
			r20 = (0.0 - r6)
			r6 = (r20 + r14)
			r20 = (r2 + r3)
			r14 = fma(r19, 0.5, (-0.5))
			r19 = fma(r4, 0.5, (-0.5))
			r4 = fma(r20, 0.5, (-0.5))
			r20 = (r17 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = (r14 * 0)
			r14 = fma(D[9][3], D[9][3], r13)
			r13 = sqrt(r14)
			r22 = (r17 > 0.0)
			r17 = (r22 and 1.0 or 0.0)
			r22 = r7
			r23 = r14
			r24 = r15
			r25 = fma(r20, 2.0, 0)
			r20 = sqrt(r15)
			r26 = (r4 * 0)
			r4 = (r19 * 0)
			r19 = (0.0 - r21)
			r21 = (r19 + r17)
			r17 = fma(r26, 2.0, 0)
			r26 = fma(r4, 2.0, 0)
			K[19] = (r13 > 0.0)
			K[15] = (r12 > 0.0)
			r12 = (r6 * 0)
			K[30] = (r20 > 0.0)
			r20 = (r18 * 0)
			r18 = (0.0 - r10)
			r10 = (r11 + r18)
			r18 = (r11 * 6.28318548)
			r11 = (r21 * 0)
			r21 = A.InitRotateAttr[1]
			r6 = A.InitRotateAttr[2]
			r13 = A.InitRotateAttr[3]
			r4 = cos(r18)
			r18 = (r10 >= 0.5)
			r19 = (r18 and 1.0 or 0.0)
			r18 = fma(r10, (-0.20000000298023224), 1.0)
			r10 = fma(r19, (-0.20000000298023224), 0.20000000298023224)
			r19 = fma(r4, 0.5, 0.5)
			r4 = fma(r19, (-0.20000000298023224), 1.0)
			r19 = (r26 * r12)
			r27 = (r17 * r20)
			r28 = (r25 * r11)
			r29 = (r20 * r21)
			r20 = fma(r19, (-2.0), r26)
			r26 = fma(r27, (-2.0), r17)
			r27 = fma(r28, (-2.0), r25)
			r28 = fma(r29, (-2.0), r21)
			r29 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r25 = A.LocalVecAttr[3]
			r17 = (r1 + D[2][4])
			r19 = (r11 * r13)
			r11 = (r17 * r17)
			r30 = (r12 * r6)
			r12 = (r11 * 0)
			r11 = fma(r30, (-2.0), r6)
			r30 = fma(r19, (-2.0), r13)
			r13 = (r12 * 0.5)
			r19 = (r13 * 0)
			r13 = (r12 * 0.5)
			r6 = (r13 * (-1))
			r13 = (r12 * 0.5)
			r12 = (r13 * 0)
			r13 = (r4 * 1)
			r4 = A.ScaleAttr[4]
			r31 = (r2 + (-0.5))
			r2 = (r5 + (-0.5))
			r5 = (r3 + (-0.5))
			r3 = fma(r17, r29, r19)
			r19 = fma(r17, r21, r6)
			r6 = fma(r17, r25, r12)
			r17 = A.LocalPosAttr[1]
			r25 = A.LocalPosAttr[2]
			r12 = A.LocalPosAttr[3]
			r21 = fma(r31, 0, r28)
			r31 = abs(r18)
			r18 = (r31 + (-0.0))
			r31 = fma(r2, 0, r30)
			r2 = fma(r5, 0, r11)
			r11 = fma(r26, r1, r21)
			r21 = fma(0, r18, r13)
			r13 = (0.0 - r10)
			r10 = (r13 + 1.0)
			r13 = fma(r20, r1, r2)
			r2 = fma(r27, r1, r31)
			r27 = abs(r10)
			r10 = (r27 + (-0.0))
			r27 = fma(0, r10, r21)
			if K[15] then
				r10 = rsq(r7)
				r22 = r10
			end
			r10 = (r8 * 1)
			if K[19] then
				r8 = rsq(r14)
				r23 = r8
			end
			r8 = fma(r3, r4, r17)
			r3 = fma(r6, r4, r12)
			r6 = fma(r19, r4, r25)
			r25 = (r27 * r16)
			r16 = (r27 * r9)
			r9 = (r27 * r10)
			r10 = cos(r2)
			r27 = sin(r2)
			r2 = (r8 * D[6][1])
			r19 = sin(r11)
			r4 = (r8 * D[4][1])
			r12 = sin(r13)
			r17 = (r8 * D[5][1])
			r8 = cos(r11)
			r11 = cos(r13)
			r13 = fma(r6, D[6][2], r2)
			r2 = fma(r6, D[4][2], r4)
			r4 = fma(r6, D[5][2], r17)
			K[32] = (r9 * D[3][2])
			K[31] = (r10 * r12)
			r9 = (r8 * r12)
			K[33] = (r10 * r8)
			r17 = (r8 * r11)
			r8 = (r12 * r19)
			K[7] = (r10 * r19)
			r12 = (r19 * r11)
			K[8] = (r10 * r11)
			K[9] = (r25 * D[3][4])
			K[10] = (r16 * D[3][3])
			r16 = (0.0 - r9)
			K[12] = fma(r27, r12, r16)
			K[13] = fma(r27, r17, r8)
			K[14] = fma(r27, r8, r17)
			r8 = (0.0 - r12)
			K[18] = fma(r27, r9, r8)
			K[21] = (0.0 - r27)
			r27 = fma(r3, D[6][3], r13)
			r13 = fma(r3, D[4][3], r2)
			r2 = fma(r3, D[5][3], r4)
			r4 = K[31]
			if K[30] then
				K[26] = rsq(r15)
			end
			if K[15] then
				K[22] = (r22 * D[8][1])
			end
			if K[15] then
				r15 = (r22 * D[10][1])
				r3 = r15
			else
				r3 = 0
			end
			K[20] = r3
			if (not K[15]) then
				K[20] = 0
			end
			if K[15] then
				K[29] = (r22 * D[9][1])
			end
			if K[19] then
				K[27] = (r23 * D[8][2])
			end
			if K[19] then
				r22 = (r23 * D[10][2])
				r4 = r22
			end
			K[25] = r4
			if K[19] then
				r4 = (r23 * D[9][2])
				r24 = r4
			end
			K[24] = r24
			if (not K[19]) then
				K[25] = 0
			end
			if (not K[19]) then
				K[24] = 0
			end
			K[28] = (r13 + D[4][4])
			K[17] = (r2 + D[5][4])
			r2 = (K[28] * W[10][1])
			r13 = (K[28] * W[11][1])
			K[23] = (r27 + D[6][4])
			r27 = fma(K[17], W[10][2], r2)
			r2 = fma(K[17], W[11][2], r13)
			r13 = fma(K[23], W[10][3], r27)
			r27 = fma(K[23], W[11][3], r2)
			r2 = (r13 + W[10][4])
			r13 = (r27 + W[11][4])
			r27 = fma(0.0, r13, r2)
			r24 = fma(0.0, r2, r13)
			r2 = (1.0 / r24)
			r24 = (r27 * r2)
			r2 = (0.0 - W[18][2])
			r27 = fma(r24, W[18][4], r2)
			r24 = (1.0 / r27)
			r27 = (0.0 - W[18][3])
			r2 = fma(r24, r27, (-1))
			r24 = (r2 * 0.25)
			r2 = clamp(r24, 0.0, 1.0)
			K[16] = (r2 <= 0.0)
			if (not K[16]) then
			else
				K[11] = (W[18][2] * 5.0)
			end
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17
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
			r5 = fma(0.5, (-1.0499999523162842), r6)
			r6 = nx
			r9 = ny
			r10 = nz
			r11 = (K[32] * r8)
			r8 = (K[9] * r7)
			r7 = (K[10] * r5)
			r5 = (r7 * K[7])
			r12 = (K[7] * r9)
			r9 = (r7 * K[21])
			r13 = fma(K[12], r6, r12)
			r12 = (r7 * K[33])
			r6 = fma(r11, K[13], r12)
			r12 = (0.0 * r7)
			r7 = fma(r11, K[8], r9)
			r9 = fma(r11, K[12], r5)
			r5 = r10
			r10 = r6
			r14 = r11
			r15 = r7
			r16 = r13
			if K[30] then
				r5 = K[26]
			end
			r13 = fma(K[18], r8, r6)
			r6 = fma(0.0, r11, r12)
			r12 = r5
			if K[15] then
				r10 = K[22]
			end
			r11 = r10
			if (not K[15]) then
				r11 = 0
			end
			if K[15] then
				r14 = K[29]
			end
			r10 = r14
			if (not K[15]) then
				r10 = 0
			end
			r14 = fma(K[31], r8, r7)
			if K[19] then
				r15 = K[27]
			end
			r7 = r15
			if (not K[19]) then
				r7 = 0
			end
			if K[30] then
				r15 = (r5 * D[8][3])
				r17 = r15
			else
				r17 = 0
			end
			r15 = r17
			if K[30] then
				r17 = (r5 * D[9][3])
				r16 = r17
			end
			r17 = r16
			if K[30] then
				r16 = (r5 * D[10][3])
				r12 = r16
			end
			r16 = r12
			if (not K[30]) then
				r16 = 0
			end
			if (not K[30]) then
				r15 = 0
			end
			if (not K[30]) then
				r17 = 0
			end
			r12 = fma(K[14], r8, r9)
			r9 = fma(0.0, r8, r6)
			r6 = (0.0 + r14)
			r14 = (r6 * K[20])
			r8 = (r6 * r11)
			r11 = (r6 * r10)
			r6 = (0.0 + r13)
			r13 = fma(r6, K[25], r14)
			r14 = fma(r6, r7, r8)
			r8 = fma(r6, K[24], r11)
			r11 = (0.0 + r12)
			r12 = fma(r11, r16, r13)
			r16 = fma(r11, r15, r14)
			r14 = fma(r11, r17, r8)
			r17 = (r9 + 1.0)
			r9 = fma(K[23], r17, r12)
			r12 = fma(K[28], r17, r16)
			r16 = fma(K[17], r17, r14)
			r17 = (r12 * W[9][1])
			r14 = (r12 * W[8][1])
			r8 = fma(r16, W[9][2], r17)
			r17 = (r12 * W[11][1])
			r11 = (r12 * W[10][1])
			r12 = fma(r16, W[8][2], r14)
			r14 = fma(r9, W[9][3], r8)
			r8 = fma(r16, W[11][2], r17)
			r17 = fma(r16, W[10][2], r11)
			r11 = fma(r9, W[8][3], r12)
			r12 = (r14 + W[9][4])
			r14 = fma(r9, W[11][3], r8)
			r8 = fma(r9, W[10][3], r17)
			r17 = (r11 + W[8][4])
			r11 = (r14 + W[11][4])
			r14 = (r8 + W[10][4])
			r2 = r17
			r4 = r12
			r1 = r14
			r3 = r11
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

