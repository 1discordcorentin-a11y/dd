-- oink.industries
-- lua source: lua/zarev/vp/za0250/ew0250_whirlpool__naka.lua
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
		r2 = r3
		if K[5] then
			r2 = W[18][2]
		end
		if K[5] then
			r3 = (r2 * 5.0)
			K[4] = f2i(r3)
		end
		if (not K[6]) then
		else
			r3 = A.RandomAttr[2]
			r2 = A.RandomAttr[1]
			r4 = A.RandomAttr[3]
			r5 = A.ScaleAttr[4]
			r6 = (r2 + r3)
			r7 = (r3 + r4)
			r8 = (r2 + r4)
			r9 = fma(r6, 0.5, (-0.5))
			r6 = fma(r7, 0.5, (-0.5))
			r7 = fma(r8, 0.5, (-0.5))
			r8 = A.ScaleAttr[1]
			r10 = A.ScaleAttr[2]
			r11 = A.ScaleAttr[3]
			r12 = mn(0.0, r2)
			r13 = (r12 + (-0.0))
			r12 = clamp(r13, 0.0, 1.0)
			r13 = (r2 * 2.0)
			r14 = floor(r13)
			r13 = (D[9][1] * D[9][1])
			r15 = (r12 + r8)
			r12 = (r11 * 1)
			r11 = fma(D[9][2], D[9][2], r13)
			r13 = (D[8][1] * D[8][1])
			r8 = fma(D[9][3], D[9][3], r11)
			r11 = (D[10][1] * D[10][1])
			r16 = (r3 * 2.0)
			r17 = fma(D[8][2], D[8][2], r13)
			r13 = floor(r16)
			r16 = (r9 * 0)
			r9 = fma(D[10][2], D[10][2], r11)
			r11 = (r6 * 0)
			r6 = (r4 * 2.0)
			r18 = (r1 + D[2][4])
			r19 = floor(r6)
			r6 = fma(D[10][3], D[10][3], r9)
			r9 = fma(D[8][3], D[8][3], r17)
			K[14] = (r12 * D[3][4])
			r12 = (r14 < 0.0)
			r17 = (r12 and 1.0 or 0.0)
			r12 = (r14 > 0.0)
			r14 = (r12 and 1.0 or 0.0)
			r12 = r9
			r20 = r6
			r21 = (r15 * 1)
			r15 = (r10 * 1)
			r10 = (0.0 - r17)
			r17 = (r10 + r14)
			r14 = sqrt(r9)
			K[28] = (r21 * D[3][2])
			K[22] = (r15 * D[3][3])
			r15 = (r13 < 0.0)
			r21 = (r15 and 1.0 or 0.0)
			r15 = fma(r16, 2.0, 0)
			r16 = fma(r11, 2.0, 0.01745329238474369)
			r11 = sqrt(r8)
			r10 = (r13 > 0.0)
			r13 = (r10 and 1.0 or 0.0)
			r10 = (r7 * 0)
			r7 = (0.0 - r21)
			r21 = (r7 + r13)
			r7 = (r19 < 0.0)
			r13 = (r7 and 1.0 or 0.0)
			r7 = (r19 > 0.0)
			r19 = (r7 and 1.0 or 0.0)
			r7 = fma(r10, 2.0, 0)
			r10 = A.InitRotateAttr[1]
			r22 = A.InitRotateAttr[2]
			r23 = A.InitRotateAttr[3]
			r24 = (0.0 - r13)
			r13 = (r24 + r19)
			r19 = (r13 * 0)
			r13 = sqrt(r6)
			K[25] = (r14 > 0.0)
			r14 = (r17 * 0)
			r17 = (r16 * r19)
			r24 = (r21 * 0)
			K[12] = (r11 > 0.0)
			r11 = (r19 * r22)
			r19 = fma(r17, (-2.0), r16)
			r17 = (r15 * r24)
			r16 = (r24 * r10)
			K[20] = (r13 > 0.0)
			r13 = (r7 * r14)
			r24 = fma(r11, (-2.0), r22)
			r22 = fma(r17, (-2.0), r15)
			r17 = (r14 * r23)
			r14 = fma(r16, (-2.0), r10)
			r16 = (r18 * r18)
			r10 = fma(r17, (-2.0), r23)
			r23 = fma(r13, (-2.0), r7)
			r13 = (r16 * 0)
			r16 = A.LocalVecAttr[1]
			r7 = A.LocalVecAttr[2]
			r17 = A.LocalVecAttr[3]
			r15 = (r13 * 0.5)
			r11 = (r15 * (-1))
			r15 = (r13 * 0.5)
			r21 = (r15 * 0)
			r15 = (r13 * 0.5)
			r13 = (r15 * 0)
			r15 = (r4 + (-0.5))
			r25 = A.LocalPosAttr[1]
			r26 = A.LocalPosAttr[2]
			r27 = A.LocalPosAttr[3]
			r28 = fma(r18, r16, r13)
			r16 = fma(r15, 0, r10)
			r15 = fma(r18, r7, r11)
			r7 = (r2 + (-0.5))
			r11 = (r3 + (-0.5))
			r10 = fma(r23, r1, r16)
			r16 = fma(r18, r17, r21)
			r17 = fma(r7, 0, r14)
			r7 = fma(r11, 0, r24)
			r24 = fma(r22, r1, r17)
			r17 = fma(r28, r5, r25)
			r28 = fma(r15, r5, r26)
			r15 = fma(r19, r1, r7)
			r1 = fma(r16, r5, r27)
			K[27] = fma(r4, 0, 3)
			K[26] = fma(r3, 0, 2)
			K[29] = fma(r2, 0, 3)
			r2 = (r17 * D[6][1])
			r3 = cos(r24)
			r4 = (r17 * D[5][1])
			r5 = sin(r24)
			r24 = sin(r15)
			r27 = (r17 * D[4][1])
			r17 = cos(r15)
			r15 = cos(r10)
			r16 = fma(r28, D[6][2], r2)
			r2 = sin(r10)
			r10 = fma(r28, D[5][2], r4)
			r4 = fma(r28, D[4][2], r27)
			if K[25] then
				r27 = rsq(r9)
				r12 = r27
			end
			if K[20] then
				r27 = rsq(r6)
				r20 = r27
			end
			r27 = fma(r1, D[6][3], r16)
			r16 = fma(r1, D[5][3], r10)
			r10 = (r5 * r24)
			r6 = (r3 * r17)
			K[24] = (r15 * r3)
			r9 = (r3 * r24)
			r3 = (r5 * r17)
			K[32] = (r15 * r17)
			K[7] = (r15 * r5)
			K[34] = fma(r2, r6, r10)
			K[33] = fma(r2, r10, r6)
			r6 = (0.0 - r9)
			K[8] = fma(r2, r3, r6)
			r6 = (0.0 - r3)
			K[9] = fma(r2, r9, r6)
			K[11] = (r15 * r24)
			r24 = fma(r1, D[4][3], r4)
			K[13] = (0.0 - r2)
			r2 = K[8]
			if K[25] then
				r1 = (r12 * D[9][1])
				r2 = r1
			end
			K[21] = r2
			if K[25] then
				K[31] = (r12 * D[8][1])
			end
			if (not K[25]) then
				K[21] = 0
			end
			if K[25] then
				r2 = (r12 * D[10][1])
				r12 = r2
			else
				r12 = 0
			end
			K[16] = r12
			if (not K[25]) then
				K[16] = 0
			end
			if K[12] then
				K[30] = rsq(r8)
			end
			if K[20] then
				K[10] = (r20 * D[10][3])
			end
			if K[20] then
				r8 = (r20 * D[8][3])
				r12 = r8
			else
				r12 = 0
			end
			K[18] = r12
			if K[20] then
				K[19] = (r20 * D[9][3])
			end
			if (not K[20]) then
				K[18] = 0
			end
			K[17] = (r27 + D[6][4])
			K[23] = (r24 + D[4][4])
			K[15] = (r16 + D[5][4])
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
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[28] * r8)
			r8 = (K[14] * r7)
			r7 = (K[22] * r5)
			r5 = K[29]
			r9 = K[26]
			r10 = K[27]
			r11 = (r7 * K[13])
			r12 = (r7 * K[24])
			r13 = (r7 * K[7])
			r14 = (0.0 * r7)
			r7 = fma(r6, K[32], r11)
			r11 = fma(r6, K[8], r13)
			r13 = fma(0.0, r6, r14)
			r14 = fma(r6, K[34], r12)
			r6 = fma(K[11], r8, r7)
			r7 = fma(K[33], r8, r11)
			r12 = r11
			r11 = r14
			if K[25] then
				r12 = K[31]
			end
			r15 = r12
			if (not K[25]) then
				r15 = 0
			end
			r12 = fma(K[9], r8, r14)
			if K[12] then
				r11 = K[30]
			end
			r14 = (0.0 + r6)
			r6 = fma(0.0, r8, r13)
			r8 = (r14 * K[16])
			r13 = (r14 * K[21])
			r16 = (r14 * r15)
			if K[12] then
				r15 = (r11 * D[10][2])
				r5 = r15
			end
			r15 = r5
			if K[12] then
				r5 = (r11 * D[8][2])
				r9 = r5
			end
			r5 = r9
			if K[12] then
				r9 = (r11 * D[9][2])
				r10 = r9
			end
			r9 = r10
			if (not K[12]) then
				r15 = 0
			end
			if (not K[12]) then
				r9 = 0
			end
			r10 = r9
			if (not K[12]) then
				r5 = 0
			end
			r11 = (0.0 + r12)
			r12 = fma(r11, r9, r13)
			r9 = fma(r11, r5, r16)
			r16 = r5
			if K[20] then
				r10 = K[10]
			end
			r5 = r10
			if K[20] then
				r16 = K[19]
			end
			r10 = fma(r11, r15, r8)
			r11 = r16
			if (not K[20]) then
				r5 = 0
			end
			r16 = (0.0 + r7)
			r7 = fma(r16, r5, r10)
			r10 = (r6 + 1.0)
			r6 = fma(r16, K[18], r9)
			if (not K[20]) then
				r11 = 0
			end
			r9 = fma(K[17], r10, r7)
			r7 = fma(r16, r11, r12)
			r11 = fma(K[15], r10, r7)
			r7 = fma(K[23], r10, r6)
			r10 = (r7 * W[9][1])
			r6 = fma(r11, W[9][2], r10)
			r10 = (r7 * W[10][1])
			r16 = (r7 * W[11][1])
			r12 = (r7 * W[8][1])
			r7 = fma(r11, W[10][2], r10)
			r10 = fma(r11, W[11][2], r16)
			r16 = fma(r11, W[8][2], r12)
			r11 = fma(r9, W[11][3], r10)
			r10 = fma(r9, W[10][3], r7)
			r7 = fma(r9, W[9][3], r6)
			r6 = fma(r9, W[8][3], r16)
			r9 = (r11 + W[11][4])
			r11 = (r10 + W[10][4])
			r10 = (r7 + W[9][4])
			r7 = (r6 + W[8][4])
			r3 = r7
			r4 = r10
			r1 = r11
			r2 = r9
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

