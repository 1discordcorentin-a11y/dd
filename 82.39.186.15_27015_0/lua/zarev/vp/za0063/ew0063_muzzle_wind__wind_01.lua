-- oink.industries
-- lua source: lua/zarev/vp/za0063/ew0063_muzzle_wind__wind_01.lua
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
			r3 = A.RandomAttr[1]
			r4 = A.RandomAttr[3]
			r5 = A.ScaleAttr[1]
			r6 = A.ScaleAttr[2]
			r7 = A.ScaleAttr[3]
			r8 = (r4 + (-0.5))
			r9 = (r2 + (-0.5))
			r10 = (r7 * 1)
			K[24] = (r10 * D[3][4])
			r10 = (r1 + 0)
			r7 = (r3 * 0)
			r11 = (r1 + 0)
			r12 = (r3 * 1)
			r13 = fma(r10, 0.050000000000000003, r7)
			r10 = fma(r11, 0.050000000000000003, r12)
			r12 = floor(r10)
			r11 = (D[9][1] * D[9][1])
			r7 = (D[8][1] * D[8][1])
			r14 = (r6 * 1)
			r6 = fma(D[9][2], D[9][2], r11)
			r11 = fma(D[8][2], D[8][2], r7)
			r7 = (r4 * 2.0)
			r15 = floor(r7)
			r7 = (D[10][1] * D[10][1])
			r16 = (r3 * 2.0)
			r17 = mn(0.0, r3)
			r18 = floor(r16)
			r16 = fma(D[10][2], D[10][2], r7)
			r7 = (r17 + (-0.0))
			r17 = clamp(r7, 0.0, 1.0)
			r7 = (0.0 - r12)
			r12 = (r10 + r7)
			r7 = (r17 + r5)
			r5 = (r2 * 2.0)
			r17 = floor(r5)
			K[28] = fma(D[9][3], D[9][3], r6)
			r6 = fma(D[8][3], D[8][3], r11)
			r11 = fma(D[10][3], D[10][3], r16)
			r16 = (r3 + r2)
			r5 = (r2 + r4)
			r2 = (r3 + r4)
			r4 = r6
			r19 = r11
			r20 = fma(r16, 0.5, (-0.5))
			r16 = fma(r5, 0.5, (-0.5))
			r5 = fma(r2, 0.5, (-0.5))
			r2 = (r17 < 0.0)
			r21 = (r2 and 1.0 or 0.0)
			r2 = (r20 * 0)
			r20 = (r17 > 0.0)
			r17 = (r20 and 1.0 or 0.0)
			r20 = (r16 * 0)
			r16 = (r15 < 0.0)
			r22 = (r16 and 1.0 or 0.0)
			r16 = (r5 * 0)
			r5 = (r15 > 0.0)
			r15 = (r5 and 1.0 or 0.0)
			r5 = (0.0 - r21)
			r21 = (r5 + r17)
			r17 = sqrt(r6)
			r5 = fma(r2, 2.0, 0)
			r2 = sqrt(K[28])
			r23 = fma(r20, 2.0, 0)
			r20 = (r18 < 0.0)
			r24 = (r20 and 1.0 or 0.0)
			r20 = (0.0 - r22)
			r22 = (r20 + r15)
			r15 = sqrt(r11)
			r20 = (r18 > 0.0)
			r18 = (r20 and 1.0 or 0.0)
			r20 = fma(r16, 2.0, 0)
			r16 = floor(r13)
			r25 = (0.0 - r24)
			r24 = (r25 + r18)
			K[31] = (r17 > 0.0)
			r17 = (r15 > 0.0)
			r15 = (0.0 - r16)
			r16 = (r13 + r15)
			r15 = (r13 * 6.28318548)
			r13 = (r10 * 6.28318548)
			r10 = (r2 > 0.0)
			r2 = (r21 * 0)
			r21 = cos(r15)
			r15 = cos(r13)
			r13 = (r22 * 0)
			r22 = (r16 >= 0.5)
			r18 = (r22 and 1.0 or 0.0)
			r22 = (r24 * 0)
			r24 = fma(r21, 0.5, 0.5)
			r21 = (r3 + (-0.5))
			r3 = fma(r18, 0, 0)
			r18 = A.InitRotateAttr[1]
			r25 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r27 = fma(r15, 0.5, 0.5)
			r15 = (r12 >= 0.5)
			r28 = (r15 and 1.0 or 0.0)
			r15 = (r20 * r22)
			r29 = fma(r24, 0, 1.0)
			r24 = fma(r12, (-0.20000000298023224), 1.0)
			r12 = fma(r28, (-0.20000000298023224), 0.20000000298023224)
			r28 = (r23 * r13)
			r30 = (r13 * r25)
			r13 = fma(r16, 0, 1.0)
			r16 = (r5 * r2)
			r31 = (r2 * r18)
			r2 = fma(r15, (-2.0), r20)
			r20 = fma(r28, (-2.0), r23)
			r23 = fma(r30, (-2.0), r25)
			r30 = (r22 * r26)
			r22 = fma(r31, (-2.0), r18)
			r18 = fma(r27, (-0.20000000298023224), 1.0)
			r27 = fma(r16, (-2.0), r5)
			r5 = (r1 + D[2][4])
			r16 = fma(r30, (-2.0), r26)
			r26 = A.LocalVecAttr[1]
			r30 = A.LocalVecAttr[2]
			r31 = A.LocalVecAttr[3]
			r25 = (r5 * r5)
			r28 = (r25 * 0)
			r25 = (r28 * 0.5)
			r15 = (r25 * 0)
			r25 = (r28 * 0.5)
			r32 = (r25 * 0)
			r25 = (r28 * 0.5)
			r28 = (r25 * (-1))
			r25 = fma(r9, 0, r23)
			r23 = (r29 * 1)
			r29 = fma(r8, 0, r16)
			r8 = (1 * r18)
			r18 = fma(r21, 0, r22)
			r22 = A.ScaleAttr[4]
			r21 = abs(r13)
			r13 = (r21 + (-0.0))
			r21 = abs(r24)
			r24 = (r21 + (-0.0))
			r21 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r9 = A.LocalPosAttr[3]
			r33 = fma(r5, r26, r15)
			r15 = fma(r5, r30, r28)
			r28 = fma(r5, r31, r32)
			r5 = fma(0, r13, r23)
			r13 = fma(0, r24, r8)
			r24 = (0.0 - r3)
			r3 = (r24 + 1.0)
			r24 = (0.0 - r12)
			r12 = (r24 + 1.0)
			r24 = abs(r3)
			r3 = (r24 + (-0.0))
			r24 = abs(r12)
			r12 = (r24 + (-0.0))
			r24 = fma(r15, r22, r16)
			r15 = fma(r2, r1, r29)
			r2 = fma(r20, r1, r25)
			r20 = fma(r27, r1, r18)
			r27 = fma(0, r3, r5)
			r3 = fma(0, r12, r13)
			r13 = fma(r33, r22, r21)
			r33 = fma(r28, r22, r9)
			r9 = (r7 * 1)
			r7 = (r27 * r14)
			r27 = (r3 * r9)
			r9 = sin(r20)
			r3 = (r13 * D[6][1])
			r14 = cos(r20)
			r20 = sin(r15)
			r28 = (r13 * D[4][1])
			r22 = cos(r15)
			r15 = (r13 * D[5][1])
			r13 = cos(r2)
			r21 = fma(r24, D[6][2], r3)
			r3 = fma(r24, D[4][2], r28)
			r28 = fma(r24, D[5][2], r15)
			K[27] = sin(r2)
			r2 = fma(r33, D[6][3], r21)
			r21 = (r9 * r20)
			r15 = (r20 * r14)
			r24 = (r9 * r22)
			r12 = (r22 * r14)
			K[22] = (r13 * r20)
			K[32] = (r13 * r9)
			K[23] = (r13 * r22)
			K[25] = (r13 * r14)
			K[20] = (r27 * D[3][2])
			K[19] = (r7 * D[3][3])
			r7 = fma(r33, D[4][3], r3)
			r3 = fma(r33, D[5][3], r28)
			K[16] = fma(K[27], r21, r12)
			K[13] = fma(K[27], r12, r21)
			r21 = (0.0 - r24)
			K[26] = fma(K[27], r15, r21)
			r21 = (0.0 - r15)
			K[11] = fma(K[27], r24, r21)
			if K[31] then
				K[14] = rsq(r6)
			end
			if r10 then
				r6 = rsq(K[28])
				r21 = r6
			else
				r21 = 0
			end
			r6 = r21
			if r17 then
				r24 = rsq(r11)
				r11 = r24
			else
				r11 = 0
			end
			K[29] = (r7 + D[4][4])
			if r10 then
				r7 = (r21 * D[8][2])
				r24 = r7
			else
				r24 = 1.4012984643248171e-45
			end
			K[21] = r24
			if (not r10) then
				K[21] = 0
			end
			K[17] = (r3 + D[5][4])
			r3 = (K[29] * W[11][1])
			r24 = (K[29] * W[10][1])
			K[18] = (r2 + D[6][4])
			r2 = fma(K[17], W[11][2], r3)
			if r10 then
				r3 = (r21 * D[10][2])
				r7 = r3
			else
				r7 = 0
			end
			K[12] = r7
			if (not r10) then
				K[12] = 0
			end
			r7 = fma(K[17], W[10][2], r24)
			r24 = K[12]
			if r10 then
				r3 = (r21 * D[9][2])
				r4 = r3
			end
			r3 = fma(K[18], W[11][3], r2)
			K[9] = r4
			if r17 then
				r4 = (r11 * D[10][3])
				r6 = r4
			end
			K[10] = r6
			if (not r17) then
				K[10] = 0
			end
			if r17 then
				r6 = (r11 * D[8][3])
				r19 = r6
			end
			K[8] = r19
			if r17 then
				r19 = (r11 * D[9][3])
				r24 = r19
			end
			r19 = fma(K[18], W[10][3], r7)
			K[7] = r24
			if (not r17) then
				K[8] = 0
			end
			if (not r17) then
				K[7] = 0
			end
			r17 = (r3 + W[11][4])
			r3 = (r19 + W[10][4])
			if (not r10) then
				K[9] = 0
			end
			r10 = fma(0.0, r17, r3)
			r19 = fma(0.0, r3, r17)
			r17 = (1.0 / r19)
			r19 = (r10 * r17)
			r17 = (0.0 - W[18][2])
			r10 = fma(r19, W[18][4], r17)
			r19 = (1.0 / r10)
			r10 = (0.0 - W[18][3])
			r17 = fma(r19, r10, (-1))
			r10 = (r17 * 0.25)
			r17 = clamp(r10, 0.0, 1.0)
			K[15] = (r17 <= 0.0)
			if (not K[15]) then
			else
				K[30] = (W[18][2] * 5.0)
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
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = (K[24] * r7)
			r7 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = K[28]
			r9 = (K[20] * r6)
			r6 = (K[19] * r7)
			r7 = nz
			r10 = (r6 * K[11])
			r11 = fma(r9, K[23], r10)
			r10 = (r6 * K[32])
			r12 = (K[16] * r6)
			r13 = (0.0 - r9)
			r14 = fma(K[27], r13, r10)
			r10 = fma(K[13], r8, r11)
			r11 = r7
			if K[31] then
				r11 = K[14]
			end
			r7 = fma(K[22], r9, r12)
			r12 = r11
			if (not K[31]) then
				r12 = 0
			end
			r11 = r12
			if K[31] then
				r13 = (r12 * D[9][1])
				r15 = r13
			else
				r15 = 1.4012984643248171e-45
			end
			r13 = r15
			r15 = (0.0 + r10)
			if K[31] then
				r10 = (r12 * D[10][1])
				r5 = r10
			end
			r10 = r5
			if K[31] then
				r5 = (r12 * D[8][1])
				r11 = r5
			end
			if (not K[31]) then
				r10 = 0
			end
			r5 = fma(K[26], r8, r7)
			if (not K[31]) then
				r13 = 0
			end
			r7 = (r15 * r10)
			r10 = (r15 * r11)
			r11 = (r15 * r13)
			r13 = (0.0 + r5)
			r5 = fma(r13, K[21], r10)
			r10 = fma(r13, K[12], r7)
			r7 = fma(K[25], r8, r14)
			r14 = (0.0 + r7)
			r7 = fma(r13, K[9], r11)
			r11 = fma(r14, K[8], r5)
			r5 = fma(r14, K[10], r10)
			r10 = fma(r14, K[7], r7)
			r14 = (0.0 * r6)
			r6 = fma(0.0, r9, r14)
			r9 = fma(0.0, r8, r6)
			r8 = (r9 + 1.0)
			r9 = fma(K[18], r8, r5)
			r5 = fma(K[29], r8, r11)
			r11 = fma(K[17], r8, r10)
			r10 = (r5 * W[9][1])
			r8 = (r5 * W[10][1])
			r6 = fma(r11, W[9][2], r10)
			r10 = (r5 * W[8][1])
			r14 = (r5 * W[11][1])
			r5 = fma(r11, W[10][2], r8)
			r8 = fma(r9, W[9][3], r6)
			r6 = fma(r11, W[8][2], r10)
			r10 = fma(r11, W[11][2], r14)
			r14 = fma(r9, W[8][3], r6)
			r6 = (r8 + W[9][4])
			r8 = fma(r9, W[11][3], r10)
			r10 = fma(r9, W[10][3], r5)
			r9 = (r14 + W[8][4])
			r14 = (r10 + W[10][4])
			r10 = (r8 + W[11][4])
			r2 = r9
			r4 = r6
			r1 = r14
			r3 = r10
			if (not K[15]) then
			else
				r1 = K[30]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

