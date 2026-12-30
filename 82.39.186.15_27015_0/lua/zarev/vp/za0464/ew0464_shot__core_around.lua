-- oink.industries
-- lua source: lua/zarev/vp/za0464/ew0464_shot__core_around.lua
local H = ...
local abs = H.abs
local band = H.band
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
			r5 = A.ScaleAttr[4]
			r6 = (r2 * 2.0)
			r7 = floor(r6)
			r6 = (r3 * 2.0)
			r8 = floor(r6)
			r6 = (r4 * 2.0)
			r9 = floor(r6)
			r6 = (r3 * 0)
			r10 = (r1 + 0)
			r11 = (r7 > 0.0)
			r12 = (r11 and 1.0 or 0.0)
			r11 = (r1 + D[2][4])
			r13 = (r8 > 0.0)
			r14 = (r13 and 1.0 or 0.0)
			r13 = fma(0.083333333333333329, r10, r6)
			r6 = (r3 + r4)
			r10 = floor(r13)
			r15 = (r7 < 0.0)
			r7 = (r15 and 1.0 or 0.0)
			r15 = (r3 + r2)
			r16 = (r8 < 0.0)
			r8 = (r16 and 1.0 or 0.0)
			r16 = (r9 > 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = fma(r6, 0.5, (-0.5))
			r6 = (r9 < 0.0)
			r9 = (r6 and 1.0 or 0.0)
			r6 = fma(r15, 0.5, (-0.5))
			r15 = (0.0 - r8)
			r8 = (r14 + r15)
			r14 = (0.0 - r7)
			r7 = (r12 + r14)
			r14 = (0.0 - r9)
			r9 = (r17 + r14)
			r17 = (r6 * 0)
			r6 = (0.0 - r10)
			r10 = (r13 + r6)
			r6 = (r4 + r2)
			r14 = (r13 * 6.28318548)
			r13 = (r16 * 0)
			r16 = (r9 * 0)
			r9 = fma(r6, 0.5, (-0.5))
			r6 = fma(r13, 2.0, 0)
			r13 = cos(r14)
			r14 = (r7 * 0)
			r7 = (r9 * 0)
			r9 = (r8 * 0)
			r8 = A.InitRotateAttr[1]
			r12 = A.InitRotateAttr[2]
			r15 = A.InitRotateAttr[3]
			r18 = fma(r7, 2.0, 0)
			r7 = (r6 * r16)
			r19 = (r10 >= 0.5)
			r20 = (r19 and 1.0 or 0.0)
			r19 = fma(r13, 0.5, 0.5)
			r13 = A.LocalPosAttr[1]
			r21 = A.LocalPosAttr[2]
			r22 = A.LocalPosAttr[3]
			r23 = (r18 * r14)
			r24 = fma(r10, (-0.30000001192092896), 1.0)
			r10 = fma(r20, (-0.30000001192092896), 0.30000001192092896)
			r20 = fma(r7, (-2.0), r6)
			r6 = fma(r19, (-0.30000001192092896), 1.0)
			r19 = A.LocalVecAttr[1]
			r7 = A.LocalVecAttr[2]
			r25 = A.LocalVecAttr[3]
			r26 = fma(r17, 2.0, 0)
			r17 = fma(r23, (-2.0), r18)
			r23 = (r11 * r11)
			r18 = (r26 * r9)
			r27 = (r23 * 0)
			r23 = fma(r18, (-2.0), r26)
			r18 = (r16 * r8)
			r16 = (r9 * r15)
			r9 = (r14 * r12)
			r14 = (r27 * 0.5)
			r26 = (r14 * 0)
			r14 = (r27 * 0.5)
			r28 = (r14 * (-1))
			r14 = (r27 * 0.5)
			r27 = (r14 * 0)
			r14 = fma(r11, r19, r26)
			r19 = fma(r11, r7, r28)
			r28 = fma(r9, (-2.0), r12)
			r12 = fma(r18, (-2.0), r8)
			r8 = fma(r11, r25, r27)
			r27 = fma(r14, r5, r13)
			r14 = fma(r19, r5, r21)
			r19 = (r4 + (-0.5))
			r4 = fma(r8, r5, r22)
			r8 = (r27 * D[4][1])
			r5 = (r27 * D[5][1])
			r22 = (r27 * D[6][1])
			r27 = fma(r16, (-2.0), r15)
			r15 = fma(r19, 0, r28)
			r19 = fma(r14, D[4][2], r8)
			r8 = fma(r14, D[5][2], r5)
			r5 = fma(r14, D[6][2], r22)
			r22 = (r2 + (-0.5))
			r2 = abs(r24)
			r24 = (r2 + (-0.0))
			r2 = fma(r4, D[4][3], r19)
			r19 = fma(r4, D[5][3], r8)
			r8 = (r6 * 1)
			r6 = fma(r4, D[6][3], r5)
			r4 = fma(r22, 0, r27)
			r22 = (0.0 - r10)
			r10 = (r22 + 1.0)
			K[19] = (r2 + D[4][4])
			K[21] = (r19 + D[5][4])
			K[9] = (r6 + D[6][4])
			r6 = fma(0, r24, r8)
			r8 = (0.0 - K[19])
			r24 = (r8 + W[17][1])
			r8 = (0.0 - K[21])
			r19 = (r8 + W[17][2])
			r8 = A.ScaleAttr[1]
			r2 = A.ScaleAttr[2]
			r22 = (0.0 - K[9])
			r27 = (r22 + W[17][3])
			r22 = (r3 + (-0.5))
			r5 = (r24 * r24)
			r14 = mn(0.0, r3)
			r3 = fma(r19, r19, r5)
			r5 = fma(r23, r1, r4)
			r23 = fma(r22, 0, r12)
			r22 = abs(r10)
			r10 = (r22 + (-0.0))
			r22 = fma(r17, r1, r15)
			r17 = fma(r27, r27, r3)
			r3 = rsq(r17)
			r15 = fma(r20, r1, r23)
			r1 = (r14 + (-0.0))
			r14 = clamp(r1, 0.0, 1.0)
			r1 = fma(0, r10, r6)
			r10 = (r14 + r8)
			r14 = cos(r15)
			r8 = (r1 * D[3][3])
			r6 = sin(r15)
			K[24] = (r27 * r3)
			r27 = sin(r22)
			r15 = cos(r22)
			K[11] = (r24 * r3)
			r24 = (r8 * 1)
			K[16] = (r19 * r3)
			r19 = (0.0 - W[1][2])
			r3 = (K[24] * r19)
			r19 = (r1 * D[3][2])
			r1 = cos(r5)
			r8 = sin(r5)
			r5 = (0.0 - W[1][3])
			r22 = (K[11] * r5)
			K[18] = (r24 * r2)
			r24 = (0.0 - W[1][1])
			r2 = (K[16] * r24)
			r24 = (0.0 - W[1][3])
			r5 = (0.0 - r3)
			r3 = fma(K[16], r24, r5)
			r24 = (r19 * 1)
			r19 = (r14 * r27)
			r5 = (0.0 - W[1][1])
			r23 = (0.0 - r22)
			r22 = fma(K[24], r5, r23)
			r5 = (r6 * r15)
			r23 = (r14 * r15)
			r20 = (r3 * r3)
			K[10] = (r1 * r14)
			r14 = (0.0 - W[1][2])
			r12 = (0.0 - r2)
			r2 = fma(K[11], r14, r12)
			K[15] = (r24 * r10)
			r10 = (0.0 - r19)
			K[13] = fma(r8, r5, r10)
			r5 = fma(r22, r22, r20)
			r20 = (r6 * r27)
			r27 = fma(r2, r2, r5)
			K[17] = fma(r8, r23, r20)
			r23 = rsq(r27)
			K[27] = (r1 * r15)
			K[26] = (0.0 - r8)
			K[7] = (r1 * r6)
			K[25] = (r22 * r23)
			K[8] = (r3 * r23)
			K[12] = (r2 * r23)
			r23 = (K[24] * K[25])
			r2 = sqrt(r17)
			r17 = (0.0 - r23)
			K[14] = fma(K[16], K[12], r17)
			r17 = (K[16] * K[8])
			r23 = (K[11] * K[12])
			r3 = (0.0 - r23)
			K[20] = fma(K[24], K[8], r3)
			r3 = (0.0 - r17)
			K[23] = fma(K[11], K[25], r3)
			r3 = mn(r2, 2)
			K[22] = (r3 * 0.5)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13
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
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 2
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
			r5 = fma(0.5, 0, r9)
			r9 = (K[18] * r5)
			r5 = fma(0.5, 0, r8)
			r8 = (K[15] * r5)
			r5 = (r9 * K[26])
			r7 = (r9 * K[10])
			r6 = fma(r8, K[27], r5)
			r5 = (r9 * K[7])
			r9 = fma(r8, K[17], r7)
			r7 = (0.0 + r6)
			r6 = (0.0 + r9)
			r9 = fma(r8, K[13], r5)
			r5 = (K[8] * r7)
			r8 = (0.0 + r9)
			r9 = fma(K[14], r6, r5)
			r5 = (K[25] * r7)
			r10 = (K[12] * r7)
			r7 = fma(K[11], r8, r9)
			r9 = fma(K[20], r6, r5)
			r5 = fma(K[23], r6, r10)
			r10 = (0.0 + r7)
			r7 = fma(K[16], r8, r9)
			r9 = fma(K[24], r8, r5)
			r5 = fma(K[22], r10, K[19])
			r10 = (0.0 + r7)
			r7 = (0.0 + r9)
			r9 = (r5 * W[0][1])
			r8 = fma(K[22], r10, K[21])
			r10 = fma(r7, K[22], K[9])
			r7 = (r5 * W[1][1])
			r6 = (r5 * W[2][1])
			r11 = fma(r8, W[0][2], r9)
			r9 = fma(r8, W[1][2], r7)
			r7 = fma(r8, W[2][2], r6)
			r6 = fma(r10, W[0][3], r11)
			r11 = (r5 * W[3][1])
			r12 = fma(r10, W[1][3], r9)
			r9 = fma(r10, W[2][3], r7)
			r7 = (r6 + W[0][4])
			r6 = fma(r8, W[3][2], r11)
			r11 = (r12 + W[1][4])
			r12 = (r9 + W[2][4])
			r9 = (r7 * W[7][1])
			r13 = (r7 * W[6][1])
			r7 = fma(r10, W[3][3], r6)
			r6 = (r12 + 0.5)
			r12 = fma(r11, W[6][2], r13)
			r13 = fma(r11, W[7][2], r9)
			r9 = fma(r6, W[6][3], r12)
			r12 = (r5 * W[11][1])
			r11 = (r7 + W[3][4])
			r7 = fma(r6, W[7][3], r13)
			r13 = (r5 * W[9][1])
			r6 = (r5 * W[8][1])
			r5 = fma(r8, W[11][2], r12)
			r12 = fma(r8, W[9][2], r13)
			r13 = fma(r11, W[7][4], r7)
			r7 = fma(r8, W[8][2], r6)
			r6 = (1.0 / r13)
			r13 = fma(r10, W[9][3], r12)
			r12 = fma(r11, W[6][4], r9)
			r11 = fma(r10, W[11][3], r5)
			r5 = fma(r10, W[8][3], r7)
			r7 = (r13 + W[9][4])
			r13 = (r5 + W[8][4])
			r5 = (r12 * r6)
			r6 = (r11 + W[11][4])
			r11 = (r5 * r6)
			r2 = r13
			r4 = r7
			r1 = r11
			r3 = r6
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

