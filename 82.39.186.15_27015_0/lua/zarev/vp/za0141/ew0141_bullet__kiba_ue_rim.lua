-- oink.industries
-- lua source: lua/zarev/vp/za0141/ew0141_bullet__kiba_ue_rim.lua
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
			r5 = (D[9][1] * D[9][1])
			r6 = (D[8][1] * D[8][1])
			r7 = (D[10][1] * D[10][1])
			r8 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[8][2], D[8][2], r6)
			r6 = fma(D[10][2], D[10][2], r7)
			r7 = A.ScaleAttr[1]
			r9 = A.ScaleAttr[2]
			r10 = A.ScaleAttr[3]
			r11 = mn(0.0, r2)
			r12 = (r2 + r3)
			r13 = (r3 * 2.0)
			r14 = fma(D[8][3], D[8][3], r5)
			r5 = floor(r13)
			r13 = (r3 + r4)
			r15 = (r2 + r4)
			r16 = fma(r12, 0.5, (-0.5))
			r12 = fma(r13, 0.5, (-0.5))
			r13 = fma(r15, 0.5, (-0.5))
			r15 = (r4 * 2.0)
			r17 = floor(r15)
			r15 = fma(D[9][3], D[9][3], r8)
			r8 = (r10 * 1)
			r10 = (r16 * 0)
			r16 = sqrt(r14)
			r18 = fma(D[10][3], D[10][3], r6)
			r6 = (r2 * 2.0)
			r19 = floor(r6)
			r6 = (r9 * 1)
			r9 = (r5 < 0.0)
			r20 = (r9 and 1.0 or 0.0)
			K[14] = (r8 * D[3][4])
			r8 = (r11 + (-0.0))
			r11 = clamp(r8, 0.0, 1.0)
			K[13] = (r6 * D[3][3])
			r6 = (r5 > 0.0)
			r5 = (r6 and 1.0 or 0.0)
			r6 = (r12 * 0)
			r12 = (r19 < 0.0)
			r8 = (r12 and 1.0 or 0.0)
			r12 = (r13 * 0)
			r13 = (r17 < 0.0)
			r9 = (r13 and 1.0 or 0.0)
			r13 = (r19 > 0.0)
			r19 = (r13 and 1.0 or 0.0)
			r13 = (0.0 - r20)
			r20 = (r13 + r5)
			r13 = (r17 > 0.0)
			r17 = (r13 and 1.0 or 0.0)
			r13 = (r11 + r7)
			r7 = A.InitRotateAttr[1]
			r11 = A.InitRotateAttr[2]
			r5 = A.InitRotateAttr[3]
			r21 = (0.0 - r8)
			r8 = (r21 + r19)
			r21 = (0.0 - r9)
			r9 = (r21 + r17)
			r21 = (r20 * 0)
			r20 = (r8 * 0)
			r8 = (r4 + (-0.5))
			r4 = fma(r10, 2.0, 0)
			r10 = fma(r6, 2.0, 0)
			r6 = fma(r12, 2.0, 0)
			r12 = r15
			r17 = r14
			r14 = (r9 * 0)
			r9 = (r4 * r21)
			r19 = (r1 + D[2][4])
			r22 = (r3 + (-0.5))
			r3 = (r2 + (-0.5))
			r2 = (r21 * r7)
			r21 = (r14 * r11)
			r23 = (r20 * r5)
			r24 = fma(r9, (-2.0), r4)
			r9 = sqrt(r15)
			r4 = (r10 * r14)
			r14 = (r6 * r20)
			r20 = A.ScaleAttr[4]
			K[31] = (r16 > 0.0)
			r16 = fma(r2, (-2.0), r7)
			r2 = fma(r21, (-2.0), r11)
			r11 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r7 = A.LocalVecAttr[3]
			r25 = fma(r23, (-2.0), r5)
			r5 = A.LocalPosAttr[1]
			r23 = A.LocalPosAttr[2]
			r26 = A.LocalPosAttr[3]
			r27 = fma(r4, (-2.0), r10)
			r4 = (r19 * r19)
			r10 = fma(r14, (-2.0), r6)
			r14 = fma(r22, 0, r2)
			r2 = fma(r3, 0, r16)
			r16 = sqrt(r18)
			r3 = fma(r8, 0, r25)
			r25 = (r13 * 1)
			K[24] = (r9 > 0.0)
			r9 = (r4 * 0)
			r4 = fma(r27, r1, r14)
			r14 = fma(r24, r1, r2)
			r2 = fma(r10, r1, r3)
			r10 = (r9 * 0.5)
			r3 = (r10 * (-1))
			r10 = (r9 * 0.5)
			r1 = (r10 * 0)
			r10 = (r9 * 0.5)
			r9 = (r10 * 0)
			r10 = cos(r2)
			K[33] = (r25 * D[3][2])
			r25 = sin(r2)
			r2 = sin(r4)
			r24 = fma(r19, r11, r9)
			r11 = cos(r4)
			r4 = fma(r19, r21, r3)
			r21 = cos(r14)
			r3 = fma(r19, r7, r1)
			r1 = sin(r14)
			K[25] = (r16 > 0.0)
			r16 = r2
			if K[24] then
				r14 = rsq(r15)
				r12 = r14
			end
			if (not K[31]) then
				r17 = 0
			end
			r14 = fma(r24, r20, r5)
			r5 = fma(r4, r20, r23)
			r23 = fma(r3, r20, r26)
			K[7] = (r10 * r2)
			K[9] = (r10 * r11)
			r20 = (r2 * r21)
			r3 = (r11 * r1)
			K[28] = (r10 * r21)
			r26 = (r11 * r21)
			r21 = (r2 * r1)
			K[22] = r17
			if K[31] then
				r2 = rsq(r17)
				r16 = r2
			end
			K[18] = (r10 * r1)
			K[19] = (0.0 - r25)
			r10 = (0.0 - r20)
			K[30] = fma(r25, r3, r10)
			r10 = (0.0 - r3)
			K[11] = fma(r25, r20, r10)
			K[29] = fma(r25, r26, r21)
			r20 = (r14 * D[6][1])
			r10 = (r14 * D[4][1])
			K[32] = fma(r25, r21, r26)
			r25 = (r14 * D[5][1])
			r14 = fma(r5, D[6][2], r20)
			r20 = fma(r5, D[4][2], r10)
			r10 = fma(r5, D[5][2], r25)
			r5 = r25
			r25 = r16
			if K[25] then
				r21 = rsq(r18)
				r5 = r21
			end
			r21 = r5
			if K[31] then
				r18 = (r16 * D[10][1])
				K[22] = r18
			end
			if K[31] then
				K[10] = (r16 * D[9][1])
			end
			if K[31] then
				r18 = (r16 * D[8][1])
				r25 = r18
			end
			K[16] = r25
			if (not K[31]) then
				K[16] = 0
			end
			if K[24] then
				K[27] = (r12 * D[8][2])
			end
			if K[24] then
				K[26] = (r12 * D[10][2])
			end
			if K[24] then
				K[8] = (r12 * D[9][2])
			end
			if K[25] then
				K[20] = (r5 * D[8][3])
			end
			r12 = fma(r23, D[4][3], r20)
			if K[25] then
				K[21] = (r5 * D[9][3])
			end
			r20 = fma(r23, D[5][3], r10)
			K[23] = (r12 + D[4][4])
			if K[25] then
				r12 = (r5 * D[10][3])
				r21 = r12
			end
			K[17] = r21
			if (not K[25]) then
				K[17] = 0
			end
			r21 = fma(r23, D[6][3], r14)
			K[15] = (r20 + D[5][4])
			K[12] = (r21 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16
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
			r6 = (K[13] * r5)
			r5 = (K[14] * r7)
			r7 = (K[33] * r8)
			r8 = (0.0 * r6)
			r9 = (r6 * K[19])
			r10 = fma(0.0, r7, r8)
			r8 = (r6 * K[28])
			r11 = (r6 * K[18])
			r6 = fma(r7, K[9], r9)
			r12 = fma(r7, K[29], r8)
			r8 = fma(r7, K[30], r11)
			r7 = fma(K[7], r5, r6)
			r13 = r6
			r6 = r12
			r14 = r9
			r9 = r11
			r11 = r7
			if K[31] then
				r13 = K[10]
			end
			r15 = fma(K[11], r5, r12)
			r12 = r13
			r13 = (0.0 + r7)
			r7 = r13
			r16 = fma(0.0, r5, r10)
			r10 = fma(K[32], r5, r8)
			if K[24] then
				r6 = K[27]
			end
			r5 = r6
			if K[24] then
				r14 = K[26]
			end
			r6 = r14
			if K[24] then
				r9 = K[8]
			end
			r14 = r9
			if (not K[31]) then
				r12 = 0
			end
			if (not K[24]) then
				r5 = 0
			end
			r9 = (0.0 + r15)
			r15 = (r13 * K[16])
			if (not K[24]) then
				r14 = 0
			end
			if K[25] then
				r11 = K[20]
			end
			r8 = (r13 * r12)
			r12 = r11
			if (not K[25]) then
				r12 = 0
			end
			r11 = fma(r9, r5, r15)
			r15 = (0.0 + r10)
			r10 = (r13 * K[22])
			if (not K[24]) then
				r6 = 0
			end
			if K[25] then
				r7 = K[21]
			end
			r13 = fma(r9, r14, r8)
			r14 = r7
			if (not K[25]) then
				r14 = 0
			end
			r7 = (r16 + 1.0)
			r16 = fma(r15, r12, r11)
			r12 = fma(r9, r6, r10)
			r9 = fma(r15, r14, r13)
			r13 = fma(K[23], r7, r16)
			r16 = fma(r15, K[17], r12)
			r15 = fma(K[15], r7, r9)
			r9 = (r13 * W[0][1])
			r12 = (r13 * W[1][1])
			r14 = fma(K[12], r7, r16)
			r16 = (r13 * W[2][1])
			r7 = fma(r15, W[0][2], r9)
			r9 = fma(r15, W[1][2], r12)
			r12 = fma(r15, W[2][2], r16)
			r16 = fma(r14, W[0][3], r7)
			r7 = fma(r14, W[1][3], r9)
			r9 = (r16 + W[0][4])
			r16 = (r7 + W[1][4])
			r7 = fma(r14, W[2][3], r12)
			r12 = (r9 * W[7][1])
			r6 = (r9 * W[6][1])
			r9 = (r13 * W[3][1])
			r10 = (r7 + W[2][4])
			r7 = fma(r16, W[7][2], r12)
			r12 = fma(r16, W[6][2], r6)
			r16 = fma(r15, W[3][2], r9)
			r9 = (r10 + 0.0099999997764825821)
			r10 = fma(r14, W[3][3], r16)
			r16 = fma(r9, W[7][3], r7)
			r7 = fma(r9, W[6][3], r12)
			r12 = (r10 + W[3][4])
			r10 = (r13 * W[11][1])
			r9 = fma(r12, W[7][4], r16)
			r16 = (r13 * W[9][1])
			r6 = (1.0 / r9)
			r9 = (r13 * W[8][1])
			r13 = fma(r15, W[11][2], r10)
			r10 = fma(r12, W[6][4], r7)
			r12 = fma(r15, W[8][2], r9)
			r9 = fma(r14, W[11][3], r13)
			r13 = (r10 * r6)
			r6 = fma(r14, W[8][3], r12)
			r12 = (r9 + W[11][4])
			r3 = r12
			r9 = fma(r15, W[9][2], r16)
			r15 = fma(r14, W[9][3], r9)
			r9 = (r6 + W[8][4])
			r6 = (r15 + W[9][4])
			r2 = r9
			r9 = (r13 * r12)
			r4 = r6
			r1 = r9
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

