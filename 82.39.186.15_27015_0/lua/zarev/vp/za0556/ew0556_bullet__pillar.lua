-- oink.industries
-- lua source: lua/zarev/vp/za0556/ew0556_bullet__pillar.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27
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
			r5 = A.LocalPosAttr[1]
			r6 = A.LocalPosAttr[2]
			r7 = A.LocalPosAttr[3]
			r8 = A.ScaleAttr[1]
			r9 = A.ScaleAttr[2]
			r10 = A.ScaleAttr[3]
			r11 = (D[10][1] * D[10][1])
			r12 = (D[9][1] * D[9][1])
			r13 = fma(D[10][2], D[10][2], r11)
			r11 = (r3 + r4)
			r14 = (r2 + r4)
			r15 = fma(D[9][2], D[9][2], r12)
			r12 = (r5 * D[6][1])
			r16 = (r5 * D[4][1])
			r17 = fma(r11, 0.5, (-0.5))
			r11 = (r2 + r3)
			r18 = fma(r14, 0.5, (-0.5))
			r14 = (r5 * D[5][1])
			r5 = fma(r11, 0.5, (-0.5))
			r11 = fma(r6, D[5][2], r14)
			r14 = fma(r6, D[6][2], r12)
			r12 = fma(r6, D[4][2], r16)
			r16 = (D[8][1] * D[8][1])
			r6 = mn(0.0, r2)
			r19 = (r3 * 2.0)
			r20 = floor(r19)
			r19 = (r4 * 2.0)
			r21 = fma(D[9][3], D[9][3], r15)
			r15 = floor(r19)
			r19 = fma(D[8][2], D[8][2], r16)
			r16 = (r6 + (-0.0))
			r6 = clamp(r16, 0.0, 1.0)
			r16 = (r10 * 1)
			r10 = (r6 + r8)
			r8 = (r2 * 2.0)
			r6 = floor(r8)
			K[8] = (r16 * D[3][4])
			r16 = (r20 < 0.0)
			r8 = (r16 and 1.0 or 0.0)
			r16 = fma(r7, D[5][3], r11)
			r11 = (r20 > 0.0)
			r20 = (r11 and 1.0 or 0.0)
			r11 = fma(D[8][3], D[8][3], r19)
			r19 = (r15 < 0.0)
			r22 = (r19 and 1.0 or 0.0)
			r19 = fma(r7, D[6][3], r14)
			r14 = (r15 > 0.0)
			r15 = (r14 and 1.0 or 0.0)
			r14 = fma(r7, D[4][3], r12)
			r12 = r11
			r7 = r21
			r23 = (0.0 - r22)
			r22 = (r23 + r15)
			r23 = (r9 * 1)
			r9 = (r6 < 0.0)
			r15 = (r9 and 1.0 or 0.0)
			r9 = (0.0 - r8)
			r8 = (r9 + r20)
			r9 = (r6 > 0.0)
			r6 = (r9 and 1.0 or 0.0)
			r9 = (r5 * 0)
			r5 = (r17 * 0)
			r17 = sqrt(r11)
			r20 = (r18 * 0.020943950861692429)
			r18 = fma(D[10][3], D[10][3], r13)
			r13 = (0.0 - r15)
			r15 = (r13 + r6)
			r6 = fma(r9, 2.0, 0)
			r9 = fma(r20, 2.0, 0.013962633907794952)
			r20 = sqrt(r21)
			r13 = r18
			r24 = sqrt(r18)
			r25 = (r8 * 0)
			K[17] = (r17 > 0.0)
			r17 = (r15 * 0)
			K[15] = (r20 > 0.0)
			K[18] = (r24 > 0.0)
			r24 = A.InitRotateAttr[1]
			r20 = A.InitRotateAttr[2]
			r15 = A.InitRotateAttr[3]
			r8 = (r22 * 0)
			r22 = fma(r5, 2.0, 0)
			r5 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r4 = (r3 + (-0.5))
			r3 = (r6 * r25)
			r26 = (r22 * r8)
			r27 = fma(r26, (-2.0), r22)
			if K[17] then
				r22 = rsq(r11)
				r12 = r22
			end
			r22 = r12
			if K[15] then
				r11 = rsq(r21)
				r7 = r11
			end
			r11 = (r25 * r24)
			r25 = r7
			if K[18] then
				r7 = rsq(r18)
				r13 = r7
			end
			r7 = (r9 * r17)
			r18 = fma(r3, (-2.0), r6)
			r3 = (r10 * 1)
			r10 = fma(r11, (-2.0), r24)
			r24 = (r17 * r15)
			r17 = fma(r7, (-2.0), r9)
			K[26] = (r23 * D[3][3])
			K[27] = (r3 * D[3][2])
			r3 = (r8 * r20)
			r8 = fma(r5, 0, r10)
			r5 = fma(r24, (-2.0), r15)
			r24 = fma(r3, (-2.0), r20)
			r3 = fma(r2, 6.2831854820251465, r5)
			r5 = fma(r4, 0, r24)
			r4 = fma(r18, r1, r8)
			r8 = fma(r27, r1, r5)
			r5 = fma(r17, r1, r3)
			r17 = cos(r5)
			r3 = cos(r8)
			r1 = sin(r4)
			r27 = sin(r8)
			if (not K[15]) then
				r25 = 0
			end
			r8 = cos(r4)
			K[30] = sin(r5)
			r5 = (r3 * r1)
			K[25] = (r17 * r1)
			r4 = (r1 * r27)
			r1 = (r8 * r27)
			K[22] = (r17 * r8)
			r18 = (r3 * r8)
			K[24] = (r17 * r3)
			K[23] = (r17 * r27)
			r17 = (0.0 - r1)
			K[7] = fma(K[30], r5, r17)
			r17 = (0.0 - r5)
			K[29] = fma(K[30], r1, r17)
			K[28] = fma(K[30], r18, r4)
			K[31] = fma(K[30], r4, r18)
			r4 = K[31]
			K[12] = r25
			if K[17] then
				r18 = (r12 * D[9][1])
				r17 = r18
			else
				r17 = 0
			end
			K[19] = r17
			if K[17] then
				r17 = (r12 * D[8][1])
				r4 = r17
			end
			K[20] = r4
			if (not K[17]) then
				K[19] = 0
			end
			if (not K[17]) then
				K[20] = 0
			end
			r4 = K[20]
			if K[17] then
				K[14] = (r12 * D[10][1])
			end
			if K[15] then
				r12 = (r25 * D[10][2])
				r22 = r12
			end
			K[33] = r22
			if K[15] then
				K[32] = (r25 * D[8][2])
			end
			if K[15] then
				r22 = (r25 * D[9][2])
				K[12] = r22
			end
			if (not K[15]) then
				K[33] = 0
			end
			if K[18] then
				K[21] = (r13 * D[8][3])
			end
			if K[18] then
				r22 = (r13 * D[9][3])
				r4 = r22
			end
			K[13] = r4
			if K[18] then
				K[9] = (r13 * D[10][3])
			end
			if (not K[18]) then
				K[13] = 0
			end
			K[11] = (r14 + D[4][4])
			K[10] = (r16 + D[5][4])
			K[16] = (r19 + D[6][4])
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, (-1), r6)
			r6 = (K[8] * r7)
			r7 = (K[27] * r8)
			r8 = (K[26] * r5)
			r5 = nx
			r9 = ny
			r10 = nz
			r11 = (0.0 - r6)
			r12 = (K[30] * r11)
			r11 = (0.0 * r6)
			r13 = (K[22] * r6)
			r14 = (K[25] * r6)
			r6 = (K[22] * r10)
			r15 = (K[25] * r10)
			r10 = fma(K[24], r7, r12)
			r12 = fma(0.0, r7, r11)
			r11 = fma(K[28], r7, r13)
			r13 = fma(K[7], r7, r14)
			r14 = fma(K[28], r5, r6)
			r6 = fma(K[7], r5, r15)
			r5 = (0.0 - r8)
			r15 = fma(K[23], r5, r10)
			r10 = (0.0 - r8)
			r5 = fma(0.0, r10, r12)
			r10 = (0.0 - r8)
			r12 = fma(K[29], r10, r11)
			r11 = (0.0 - r8)
			r8 = fma(K[31], r11, r13)
			r11 = (0.0 - r9)
			r9 = fma(K[29], r11, r14)
			r11 = r14
			r14 = r6
			r6 = r12
			r13 = r9
			if K[17] then
				r11 = K[14]
			end
			r9 = r11
			if (not K[17]) then
				r9 = 0
			end
			r11 = (0.0 + r15)
			if K[15] then
				r14 = K[32]
			end
			r15 = r14
			if (not K[15]) then
				r15 = 0
			end
			r14 = (r11 * K[19])
			r10 = (r11 * r9)
			r9 = (0.0 + r12)
			r12 = (r11 * K[20])
			if K[18] then
				r6 = K[21]
			end
			r11 = r6
			if K[18] then
				r13 = K[9]
			end
			r6 = fma(r9, K[33], r10)
			r10 = r13
			if (not K[18]) then
				r11 = 0
			end
			r13 = fma(r9, r15, r12)
			r12 = (0.0 + r8)
			if (not K[18]) then
				r10 = 0
			end
			r8 = fma(r12, r11, r13)
			r13 = fma(r9, K[12], r14)
			r14 = (r5 + 1.0)
			r5 = fma(r12, K[13], r13)
			r13 = fma(K[11], r14, r8)
			r8 = fma(r12, r10, r6)
			r12 = fma(K[10], r14, r5)
			r5 = (r13 * W[0][1])
			r10 = fma(K[16], r14, r8)
			r8 = (r13 * W[1][1])
			r14 = fma(r12, W[0][2], r5)
			r5 = (r13 * W[2][1])
			r6 = fma(r12, W[1][2], r8)
			r8 = fma(r10, W[0][3], r14)
			r14 = fma(r12, W[2][2], r5)
			r5 = fma(r10, W[1][3], r6)
			r6 = (r8 + W[0][4])
			r8 = fma(r10, W[2][3], r14)
			r14 = (r5 + W[1][4])
			r5 = (r8 + W[2][4])
			r8 = (r6 * W[7][1])
			r9 = (r6 * W[6][1])
			r6 = (r5 + 0)
			r5 = fma(r14, W[7][2], r8)
			r8 = fma(r14, W[6][2], r9)
			r9 = fma(r6, W[6][3], r8)
			r8 = fma(r6, W[7][3], r5)
			r5 = (r13 * W[3][1])
			r6 = fma(r12, W[3][2], r5)
			r5 = fma(r10, W[3][3], r6)
			r6 = (r13 * W[11][1])
			r14 = (r13 * W[8][1])
			r11 = fma(r12, W[11][2], r6)
			r6 = (r5 + W[3][4])
			r5 = (r13 * W[9][1])
			r13 = fma(r12, W[8][2], r14)
			r14 = fma(r6, W[7][4], r8)
			r8 = fma(r10, W[11][3], r11)
			r11 = (1.0 / r14)
			r14 = fma(r12, W[9][2], r5)
			r5 = fma(r6, W[6][4], r9)
			r9 = fma(r10, W[8][3], r13)
			r13 = fma(r10, W[9][3], r14)
			r10 = (r8 + W[11][4])
			r3 = r10
			r8 = (r5 * r11)
			r11 = (r9 + W[8][4])
			r2 = r11
			r11 = (r13 + W[9][4])
			r4 = r11
			r11 = (r8 * r10)
			r1 = r11
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

