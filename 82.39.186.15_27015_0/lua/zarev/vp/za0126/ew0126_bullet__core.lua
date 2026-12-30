-- oink.industries
-- lua source: lua/zarev/vp/za0126/ew0126_bullet__core.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30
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
			r2 = A.RandomAttr[3]
			r3 = A.RandomAttr[1]
			r4 = A.RandomAttr[2]
			r5 = A.ScaleAttr[1]
			r6 = A.ScaleAttr[2]
			r7 = A.ScaleAttr[3]
			r8 = mn(0.0, r3)
			r9 = (r8 + (-0.0))
			r8 = clamp(r9, 0.0, 1.0)
			r9 = (r8 + r5)
			r5 = (r6 * 1)
			r6 = (D[8][1] * D[8][1])
			r8 = fma(D[8][2], D[8][2], r6)
			r6 = (r3 + r2)
			r10 = (r4 * 2.0)
			r11 = floor(r10)
			r10 = (r3 * 2.0)
			r12 = floor(r10)
			r10 = (D[9][1] * D[9][1])
			r13 = (r3 + r4)
			r14 = (r4 + r2)
			r15 = (r7 * 1)
			r7 = fma(r6, 0.5, (-0.5))
			r6 = fma(D[9][2], D[9][2], r10)
			r10 = fma(r13, 0.5, (-0.5))
			r13 = fma(r14, 0.5, (-0.5))
			r14 = (D[10][1] * D[10][1])
			K[20] = (r15 * D[3][4])
			r15 = (r11 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = (r10 * 0)
			r10 = (r11 > 0.0)
			r11 = (r10 and 1.0 or 0.0)
			r10 = fma(D[10][2], D[10][2], r14)
			r14 = (r12 < 0.0)
			r17 = (r14 and 1.0 or 0.0)
			r14 = fma(D[9][3], D[9][3], r6)
			r6 = (r12 > 0.0)
			r12 = (r6 and 1.0 or 0.0)
			r6 = r14
			r18 = (r2 * 2.0)
			r19 = (0.0 - r17)
			r17 = (r19 + r12)
			r12 = floor(r18)
			r18 = fma(D[10][3], D[10][3], r10)
			r10 = (r13 * 0)
			r13 = (r7 * 0)
			r7 = fma(D[8][3], D[8][3], r8)
			r8 = (0.0 - r16)
			r16 = (r8 + r11)
			r11 = sqrt(r7)
			r8 = fma(r15, 2.0, 0)
			r15 = sqrt(r14)
			r19 = fma(r10, 2.0, 0)
			r10 = fma(r13, 2.0, 0)
			r13 = (r12 < 0.0)
			r20 = (r13 and 1.0 or 0.0)
			r13 = (r12 > 0.0)
			r12 = (r13 and 1.0 or 0.0)
			r13 = (0.0 - r20)
			r20 = (r13 + r12)
			r13 = sqrt(r18)
			r12 = (r11 > 0.0)
			r11 = (r15 > 0.0)
			r15 = A.InitRotateAttr[1]
			r21 = A.InitRotateAttr[2]
			r22 = A.InitRotateAttr[3]
			r23 = (r16 * 0)
			r16 = (r20 * 0)
			K[8] = (r13 > 0.0)
			r13 = (r17 * 0)
			r17 = (r8 * r23)
			r20 = (r23 * r15)
			r23 = (r19 * r16)
			r24 = (r10 * r13)
			r25 = fma(r17, (-2.0), r8)
			r8 = fma(r20, (-2.0), r15)
			r15 = (r13 * r22)
			r13 = A.ScaleAttr[4]
			r20 = (r1 + D[2][4])
			r17 = fma(r23, (-2.0), r19)
			r23 = fma(r24, (-2.0), r10)
			r24 = (r16 * r21)
			r16 = (r20 * r20)
			r10 = fma(r15, (-2.0), r22)
			r22 = fma(r24, (-2.0), r21)
			r24 = (r16 * 0)
			r16 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r15 = A.LocalVecAttr[3]
			r19 = (r9 * 1)
			K[18] = (r5 * D[3][3])
			K[17] = (r19 * D[3][2])
			r19 = (r24 * 0.5)
			r5 = (r19 * 0)
			r19 = (r24 * 0.5)
			r9 = (r19 * (-1))
			r19 = (r24 * 0.5)
			r24 = (r19 * 0)
			r19 = (r3 + (-0.5))
			r26 = A.LocalPosAttr[1]
			r27 = A.LocalPosAttr[2]
			r28 = A.LocalPosAttr[3]
			r29 = (r2 + (-0.5))
			r30 = (r4 + (-0.5))
			r4 = fma(r19, 0, r8)
			r19 = fma(r29, 0, r10)
			r10 = fma(r30, 0, r22)
			r30 = fma(r20, r21, r9)
			r21 = fma(r20, r16, r5)
			r5 = fma(r25, r1, r4)
			r4 = fma(r23, r1, r19)
			r19 = fma(r17, r1, r10)
			r17 = fma(r20, r15, r24)
			r20 = fma(r30, r13, r27)
			r30 = fma(r21, r13, r26)
			r21 = fma(r17, r13, r28)
			r17 = (r30 * D[6][1])
			r13 = (r30 * D[4][1])
			r28 = cos(r4)
			r26 = (r30 * D[5][1])
			K[12] = sin(r4)
			r4 = cos(r5)
			r30 = fma(r20, D[6][2], r17)
			r17 = sin(r5)
			r5 = fma(r20, D[4][2], r13)
			r13 = sin(r19)
			r27 = fma(r20, D[5][2], r26)
			r26 = cos(r19)
			r19 = (r26 * r4)
			r20 = (r17 * r13)
			r15 = (r4 * r13)
			r24 = (r17 * r26)
			r10 = (r28 * r13)
			K[9] = (r28 * r4)
			K[24] = (r28 * r26)
			K[10] = (r28 * r17)
			K[11] = fma(K[12], r19, r20)
			r17 = fma(K[12], r20, r19)
			r20 = (0.0 - r15)
			K[15] = fma(K[12], r24, r20)
			r20 = (0.0 - r24)
			K[16] = fma(K[12], r15, r20)
			r20 = fma(r21, D[6][3], r30)
			r30 = fma(r21, D[4][3], r5)
			r5 = fma(r21, D[5][3], r27)
			r21 = (r2 * 2)
			r2 = fma(r21, (-2.0), 2)
			K[26] = (0.0 - r10)
			K[31] = (0.0 - K[16])
			K[29] = (0.0 - r17)
			r17 = r2
			if r12 then
				r2 = rsq(r7)
				r7 = r2
			else
				r7 = 0
			end
			r2 = (r3 * 1)
			r3 = r7
			if r11 then
				r10 = rsq(r14)
				r14 = r10
			else
				r14 = 0
			end
			r10 = fma(r2, (-2.0), 1)
			r2 = r10
			if K[8] then
				r10 = rsq(r18)
				r18 = r10
			else
				r18 = 0
			end
			if r12 then
				r10 = (r7 * D[9][1])
				r21 = r10
			else
				r21 = 0
			end
			K[28] = r21
			if r12 then
				r21 = (r7 * D[8][1])
				r6 = r21
			end
			K[32] = r6
			if (not r12) then
				K[32] = 0
			end
			if (not r12) then
				K[28] = 0
			end
			r6 = K[28]
			if r12 then
				r21 = (r7 * D[10][1])
				r7 = r21
			else
				r7 = 0
			end
			K[7] = r7
			if (not r12) then
				K[7] = 0
			end
			if r11 then
				r12 = (r14 * D[10][2])
				r3 = r12
			end
			K[23] = r3
			if r11 then
				r3 = (r14 * D[9][2])
				r17 = r3
			end
			K[21] = r17
			if r11 then
				r17 = (r14 * D[8][2])
				r2 = r17
			end
			K[19] = r2
			if (not r11) then
				K[19] = 0
			end
			if (not r11) then
				K[21] = 0
			end
			if (not r11) then
				K[23] = 0
			end
			if K[8] then
				K[14] = (r18 * D[10][3])
			end
			if K[8] then
				r11 = (r18 * D[9][3])
				r6 = r11
			end
			K[13] = r6
			if K[8] then
				r6 = (r18 * D[8][3])
				r18 = r6
			else
				r18 = 0
			end
			K[27] = r18
			if (not K[8]) then
				K[13] = 0
			end
			if (not K[8]) then
				K[27] = 0
			end
			K[30] = (r30 + D[4][4])
			K[25] = (r5 + D[5][4])
			K[22] = (r20 + D[6][4])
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[20] * r7)
			r7 = (K[17] * r8)
			r8 = (K[18] * r5)
			r5 = nx
			r9 = ny
			r10 = nz
			r11 = (0.0 - r6)
			r12 = (K[12] * r11)
			r11 = (0.0 * r6)
			r13 = (K[9] * r10)
			r10 = (K[9] * r6)
			r14 = fma(r7, K[24], r12)
			r12 = (K[10] * r6)
			r6 = fma(0.0, r7, r11)
			r11 = fma(r7, K[11], r10)
			r10 = fma(K[11], r5, r13)
			r13 = fma(r7, K[15], r12)
			r7 = fma(r8, K[26], r14)
			r14 = (0.0 - r8)
			r12 = fma(0.0, r14, r6)
			r14 = fma(r8, K[31], r11)
			r11 = (0.0 - r9)
			r9 = fma(K[16], r11, r10)
			r10 = fma(r8, K[29], r13)
			r13 = r9
			r9 = (0.0 + r7)
			r7 = (0.0 + r14)
			r14 = (r9 * K[28])
			r8 = (r9 * K[32])
			r11 = fma(r7, K[21], r14)
			r14 = (r9 * K[7])
			if K[8] then
				r13 = K[14]
			end
			r9 = r13
			if (not K[8]) then
				r9 = 0
			end
			r13 = fma(r7, K[19], r8)
			r8 = fma(r7, K[23], r14)
			r14 = (0.0 + r10)
			r10 = fma(r14, r9, r8)
			r8 = fma(r14, K[13], r11)
			r11 = fma(r14, K[27], r13)
			r14 = (r12 + 1.0)
			r12 = fma(K[25], r14, r8)
			r8 = fma(K[30], r14, r11)
			r11 = fma(K[22], r14, r10)
			r14 = (r8 * W[0][1])
			r10 = (r8 * W[1][1])
			r13 = fma(r12, W[0][2], r14)
			r14 = (r8 * W[2][1])
			r9 = fma(r12, W[1][2], r10)
			r10 = fma(r11, W[0][3], r13)
			r13 = fma(r12, W[2][2], r14)
			r14 = fma(r11, W[1][3], r9)
			r9 = (r10 + W[0][4])
			r10 = fma(r11, W[2][3], r13)
			r13 = (r14 + W[1][4])
			r14 = (r10 + W[2][4])
			r10 = (r8 * W[3][1])
			r7 = (r8 * W[11][1])
			r6 = (r8 * W[8][1])
			r5 = (r8 * W[9][1])
			r8 = fma(r12, W[3][2], r10)
			r10 = fma(r12, W[11][2], r7)
			r7 = fma(r12, W[8][2], r6)
			r6 = fma(r12, W[9][2], r5)
			r12 = fma(r11, W[3][3], r8)
			r8 = fma(r11, W[11][3], r10)
			r10 = fma(r11, W[8][3], r7)
			r7 = (r9 * W[7][1])
			r5 = (r14 + 0.15000000596046448)
			r14 = fma(r13, W[7][2], r7)
			r7 = (r9 * W[6][1])
			r9 = (r12 + W[3][4])
			r12 = fma(r5, W[7][3], r14)
			r14 = fma(r13, W[6][2], r7)
			r7 = fma(r9, W[7][4], r12)
			r12 = fma(r5, W[6][3], r14)
			r5 = (1.0 / r7)
			r7 = fma(r11, W[9][3], r6)
			r6 = fma(r9, W[6][4], r12)
			r9 = (r6 * r5)
			r5 = (r8 + W[11][4])
			r8 = (r7 + W[9][4])
			r7 = (r10 + W[8][4])
			r10 = (r9 * r5)
			r3 = r7
			r2 = r8
			r1 = r10
			r4 = r5
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

