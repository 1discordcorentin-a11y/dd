-- oink.industries
-- lua source: lua/zarev/vp/za0085/ew0085_bullet__emitter1.lua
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
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26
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
			r4 = (r1 + D[2][4])
			r5 = A.RandomAttr[3]
			r6 = A.ScaleAttr[4]
			r7 = A.LocalVecAttr[1]
			r8 = A.LocalVecAttr[2]
			r9 = A.LocalVecAttr[3]
			r10 = (r2 * 2.0)
			r11 = floor(r10)
			r10 = (r3 * 2.0)
			r12 = floor(r10)
			r10 = (r4 * r4)
			r13 = (r5 * 2.0)
			r14 = (r3 + r5)
			r15 = floor(r13)
			r13 = (r2 + r5)
			r16 = A.ScaleAttr[1]
			r17 = A.ScaleAttr[2]
			r18 = A.ScaleAttr[3]
			r19 = (r2 + r3)
			r20 = (r10 * 0)
			r10 = mn(0.0, r2)
			r21 = fma(r14, 0.5, (-0.5))
			r14 = A.LocalPosAttr[1]
			r22 = A.LocalPosAttr[2]
			r23 = A.LocalPosAttr[3]
			r24 = fma(r13, 0.5, (-0.5))
			r13 = fma(r19, 0.5, (-0.5))
			r19 = (r10 + (-0.0))
			r10 = clamp(r19, 0.0, 1.0)
			r19 = (r20 * 0.5)
			r25 = (r19 * 0)
			r19 = (r20 * 0.5)
			r26 = (r19 * (-1))
			r19 = (r20 * 0.5)
			r20 = (r19 * 0)
			r19 = fma(r4, r7, r25)
			r25 = fma(r4, r8, r26)
			r8 = (r10 + r16)
			r16 = (r15 < 0.0)
			r10 = (r16 and 1.0 or 0.0)
			r16 = (r15 > 0.0)
			r15 = (r16 and 1.0 or 0.0)
			r16 = fma(r19, r6, r14)
			r14 = fma(r25, r6, r22)
			r22 = fma(r4, r9, r20)
			r20 = (r11 < 0.0)
			r9 = (r20 and 1.0 or 0.0)
			r20 = (r11 > 0.0)
			r11 = (r20 and 1.0 or 0.0)
			r20 = (r16 * D[6][1])
			r4 = (r16 * D[4][1])
			r25 = fma(r22, r6, r23)
			r6 = (r12 < 0.0)
			r22 = (r6 and 1.0 or 0.0)
			r6 = (r16 * D[5][1])
			r16 = fma(r14, D[6][2], r20)
			r20 = fma(r14, D[4][2], r4)
			r4 = (r12 > 0.0)
			r12 = (r4 and 1.0 or 0.0)
			r4 = fma(r14, D[5][2], r6)
			r14 = A.InitRotateAttr[1]
			r6 = A.InitRotateAttr[2]
			r23 = A.InitRotateAttr[3]
			r19 = (0.0 - r9)
			r9 = (r19 + r11)
			r11 = fma(r25, D[6][3], r16)
			r16 = fma(r25, D[4][3], r20)
			r20 = (0.0 - r10)
			r10 = (r20 + r15)
			r15 = (0.0 - r22)
			r22 = (r15 + r12)
			r15 = fma(r25, D[5][3], r4)
			r25 = (r21 * 0)
			K[25] = (r16 + D[4][4])
			r16 = (r22 * 0)
			r22 = (r13 * 0)
			K[21] = (r15 + D[5][4])
			r15 = (0.0 - K[25])
			r13 = (r15 + W[17][1])
			K[17] = (r11 + D[6][4])
			r11 = (r24 * 0)
			r24 = (r10 * 0)
			r10 = fma(r22, 2.0, 0)
			r22 = (0.0 - K[21])
			r15 = (r22 + W[17][2])
			r22 = (r13 * r13)
			r21 = fma(r25, 2.0, 0)
			r25 = (r9 * 0)
			r9 = fma(r11, 2.0, 0)
			r11 = (r10 * r16)
			r4 = (0.0 - K[17])
			r12 = (r4 + W[17][3])
			r4 = fma(r15, r15, r22)
			r22 = (r16 * r14)
			r16 = (r25 * r23)
			r20 = (r9 * r25)
			r25 = (r5 + (-0.5))
			r5 = fma(r12, r12, r4)
			r4 = fma(r22, (-2.0), r14)
			r22 = rsq(r5)
			r5 = (r24 * r6)
			r14 = fma(r16, (-2.0), r23)
			r23 = fma(r20, (-2.0), r9)
			r20 = (r3 + (-0.5))
			r3 = fma(r11, (-2.0), r10)
			r11 = (r2 + (-0.5))
			r2 = fma(r5, (-2.0), r6)
			r5 = (r21 * r24)
			r24 = fma(r25, 0, r14)
			r14 = (r17 * 1)
			r17 = fma(r11, 0, r4)
			K[13] = (r12 * r22)
			r12 = fma(r5, (-2.0), r21)
			r5 = fma(r20, 0, r2)
			r20 = fma(r23, r1, r24)
			K[8] = (r13 * r22)
			K[28] = (r15 * r22)
			r15 = (0.0 - W[1][2])
			r22 = (K[13] * r15)
			r15 = (r18 * 1)
			r18 = fma(r12, r1, r5)
			r12 = fma(r3, r1, r17)
			r17 = (0.0 - W[1][3])
			r1 = (K[8] * r17)
			r17 = (0.0 - W[1][1])
			r3 = (K[28] * r17)
			r17 = (0.0 - W[1][3])
			r5 = (0.0 - r22)
			r22 = fma(K[28], r17, r5)
			K[7] = (r14 * D[3][3])
			r14 = (r8 * 1)
			r8 = cos(r18)
			r5 = (0.0 - W[1][1])
			r17 = (0.0 - r1)
			r1 = fma(K[13], r5, r17)
			r5 = sin(r18)
			r18 = (r22 * r22)
			r17 = (0.0 - W[1][2])
			r13 = (0.0 - r3)
			r3 = fma(K[8], r17, r13)
			K[18] = (r15 * D[3][4])
			r15 = cos(r20)
			r13 = sin(r20)
			r20 = fma(r1, r1, r18)
			r18 = cos(r12)
			K[32] = (r14 * D[3][2])
			r14 = sin(r12)
			r12 = fma(r3, r3, r20)
			r20 = rsq(r12)
			K[30] = (r15 * r8)
			K[31] = (0.0 - r13)
			r12 = (r18 * r8)
			r17 = (r14 * r8)
			K[9] = (r15 * r18)
			r8 = (r14 * r5)
			r23 = (r18 * r5)
			K[22] = (r15 * r14)
			K[23] = (r15 * r5)
			K[26] = fma(r13, r12, r8)
			K[27] = (r1 * r20)
			r1 = (0.0 - r23)
			K[14] = fma(r13, r17, r1)
			r1 = (0.0 - r17)
			K[12] = fma(r13, r23, r1)
			K[11] = (r3 * r20)
			K[10] = (r22 * r20)
			r22 = (K[13] * K[27])
			K[19] = fma(r13, r8, r12)
			r8 = (K[8] * K[11])
			r13 = (0.0 - r22)
			K[15] = fma(K[28], K[11], r13)
			r13 = (K[28] * K[10])
			r22 = (0.0 - r8)
			K[24] = fma(K[13], K[10], r22)
			r22 = (K[25] * W[11][1])
			r8 = (0.0 - r13)
			K[29] = fma(K[8], K[27], r8)
			r8 = fma(K[21], W[11][2], r22)
			r22 = fma(K[17], W[11][3], r8)
			r8 = (r22 + W[11][4])
			r22 = (K[25] * W[10][1])
			r13 = fma(K[21], W[10][2], r22)
			r22 = fma(K[17], W[10][3], r13)
			r13 = (r22 + W[10][4])
			r22 = fma(0.0, r13, r8)
			r12 = (1.0 / r22)
			r22 = fma(0.0, r8, r13)
			r8 = (r22 * (-0.10000000149011612))
			r13 = (0.0 - r12)
			r20 = fma(r8, r13, (-0.10000000149011612))
			r8 = (0.0 - r20)
			r20 = (r22 + r8)
			r22 = (r12 * r20)
			r12 = (0.0 - W[18][2])
			r20 = fma(r22, W[18][4], r12)
			r12 = (1.0 / r20)
			r20 = (0.0 - W[18][3])
			r22 = fma(r12, r20, (-0.5))
			r20 = (r22 * 0.66666666666666663)
			r22 = clamp(r20, 0.0, 1.0)
			K[20] = (r22 <= 0.0)
			if (not K[20]) then
			else
				K[16] = (W[18][2] * 5.0)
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[7] * r5)
			r5 = (K[18] * r7)
			r7 = (K[32] * r8)
			r8 = (r6 * K[31])
			r9 = fma(r7, K[30], r8)
			r8 = (r6 * K[9])
			r10 = (r6 * K[22])
			r6 = fma(K[23], r5, r9)
			r9 = fma(r7, K[26], r8)
			r8 = fma(r7, K[14], r10)
			r7 = fma(K[12], r5, r9)
			r9 = (K[10] * r6)
			r10 = fma(K[19], r5, r8)
			r5 = (K[27] * r6)
			r8 = fma(K[15], r7, r9)
			r9 = (K[11] * r6)
			r6 = fma(K[24], r7, r5)
			r5 = fma(K[8], r10, r8)
			r8 = fma(K[29], r7, r9)
			r9 = fma(K[28], r10, r6)
			r6 = (0.0 + r5)
			r5 = fma(K[13], r10, r8)
			r8 = (0.0 + r9)
			r9 = (K[25] + r6)
			r6 = (0.0 + r5)
			r5 = (K[21] + r8)
			r8 = (r9 * W[0][1])
			r10 = (r9 * W[2][1])
			r7 = (K[17] + r6)
			r6 = (r9 * W[1][1])
			r11 = (r9 * W[9][1])
			r12 = fma(r5, W[0][2], r8)
			r8 = fma(r5, W[2][2], r10)
			r10 = (r9 * W[8][1])
			r13 = fma(r5, W[1][2], r6)
			r6 = fma(r5, W[9][2], r11)
			r11 = fma(r7, W[0][3], r12)
			r12 = (r9 * W[3][1])
			r14 = fma(r7, W[2][3], r8)
			r8 = fma(r7, W[1][3], r13)
			r13 = (r11 + W[0][4])
			r11 = fma(r5, W[3][2], r12)
			r12 = (r14 + W[2][4])
			r14 = (r8 + W[1][4])
			r8 = (r13 * W[7][1])
			r15 = (r13 * W[6][1])
			r13 = fma(r7, W[3][3], r11)
			r11 = (r12 + (-0.10000000149011612))
			r12 = (r9 * W[11][1])
			r9 = fma(r14, W[7][2], r8)
			r8 = fma(r14, W[6][2], r15)
			r15 = (r13 + W[3][4])
			r13 = fma(r5, W[8][2], r10)
			r10 = fma(r7, W[9][3], r6)
			r6 = fma(r5, W[11][2], r12)
			r12 = fma(r11, W[7][3], r9)
			r9 = fma(r11, W[6][3], r8)
			r11 = fma(r7, W[8][3], r13)
			r13 = fma(r7, W[11][3], r6)
			r7 = fma(r15, W[7][4], r12)
			r12 = fma(r15, W[6][4], r9)
			r15 = (1.0 / r7)
			r7 = (r10 + W[9][4])
			r10 = (r11 + W[8][4])
			r11 = (r12 * r15)
			r15 = (r13 + W[11][4])
			r13 = (r11 * r15)
			r4 = r10
			r3 = r7
			r1 = r13
			r2 = r15
			if (not K[20]) then
			else
				r1 = K[16]
				r3 = 0
				r4 = 0
			end
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

