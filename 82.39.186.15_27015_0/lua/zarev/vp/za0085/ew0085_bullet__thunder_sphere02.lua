-- oink.industries
-- lua source: lua/zarev/vp/za0085/ew0085_bullet__thunder_sphere02.lua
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
			r10 = (r2 + r3)
			r12 = (r3 * 2.0)
			r13 = (r5 * 2.0)
			r14 = floor(r12)
			r12 = floor(r13)
			r13 = (r4 * r4)
			r15 = A.ScaleAttr[1]
			r16 = A.ScaleAttr[2]
			r17 = A.ScaleAttr[3]
			r18 = (r2 + r5)
			r19 = mn(0.0, r2)
			r20 = (r3 + r5)
			r21 = fma(r10, 0.5, (-0.5))
			r10 = (r13 * 0)
			r13 = A.LocalPosAttr[1]
			r22 = A.LocalPosAttr[2]
			r23 = A.LocalPosAttr[3]
			r24 = fma(r18, 0.5, (-0.5))
			r18 = fma(r20, 0.5, (-0.5))
			r20 = (r19 + (-0.0))
			r19 = clamp(r20, 0.0, 1.0)
			r20 = (r10 * 0.5)
			r25 = (r20 * 0)
			r20 = (r10 * 0.5)
			r26 = (r20 * (-1))
			r20 = (r10 * 0.5)
			r10 = (r20 * 0)
			r20 = fma(r4, r7, r25)
			r25 = fma(r4, r8, r26)
			r8 = fma(r4, r9, r10)
			r4 = (r12 < 0.0)
			r10 = (r4 and 1.0 or 0.0)
			r4 = (r19 + r15)
			r15 = (r12 > 0.0)
			r12 = (r15 and 1.0 or 0.0)
			r15 = fma(r20, r6, r13)
			r20 = fma(r25, r6, r22)
			r22 = fma(r8, r6, r23)
			r23 = (r14 < 0.0)
			r6 = (r23 and 1.0 or 0.0)
			r23 = (r14 > 0.0)
			r14 = (r23 and 1.0 or 0.0)
			r23 = (r15 * D[4][1])
			r8 = (r15 * D[5][1])
			r25 = (r15 * D[6][1])
			r15 = (r11 < 0.0)
			r13 = (r15 and 1.0 or 0.0)
			r15 = (r11 > 0.0)
			r11 = (r15 and 1.0 or 0.0)
			r15 = fma(r20, D[4][2], r23)
			r23 = (0.0 - r10)
			r10 = (r23 + r12)
			r12 = (0.0 - r6)
			r6 = (r12 + r14)
			r14 = fma(r20, D[5][2], r8)
			r8 = fma(r22, D[4][3], r15)
			r15 = fma(r20, D[6][2], r25)
			r25 = (0.0 - r13)
			r13 = (r25 + r11)
			r25 = (r6 * 0)
			r6 = A.InitRotateAttr[1]
			r11 = A.InitRotateAttr[2]
			r20 = A.InitRotateAttr[3]
			r12 = fma(r22, D[5][3], r14)
			r14 = (r21 * 0)
			K[18] = (r8 + D[4][4])
			r8 = (r18 * 0)
			r18 = (r24 * 0)
			r24 = fma(r22, D[6][3], r15)
			K[7] = (r12 + D[5][4])
			r12 = (0.0 - K[18])
			r22 = (r12 + W[17][1])
			r12 = fma(r14, 2.0, 0)
			r14 = fma(r8, 2.0, 0)
			r8 = fma(r18, 2.0, 0)
			K[11] = (r24 + D[6][4])
			r24 = (0.0 - K[7])
			r18 = (r24 + W[17][2])
			r24 = (r22 * r22)
			r15 = (r10 * 0)
			r10 = (r13 * 0)
			r13 = (0.0 - K[11])
			r21 = (r13 + W[17][3])
			r13 = fma(r18, r18, r24)
			r24 = (r15 * r11)
			r23 = (r12 * r25)
			r19 = (r25 * r6)
			r25 = (r10 * r20)
			r9 = fma(r21, r21, r13)
			r13 = fma(r24, (-2.0), r11)
			r11 = rsq(r9)
			r9 = (r14 * r15)
			r15 = fma(r19, (-2.0), r6)
			r6 = (r2 + (-0.5))
			r2 = fma(r25, (-2.0), r20)
			r20 = (r5 + (-0.5))
			r5 = (r3 + (-0.5))
			r3 = fma(r23, (-2.0), r12)
			r12 = fma(r9, (-2.0), r14)
			r14 = fma(r6, 0, r15)
			r15 = (r8 * r10)
			r10 = fma(r20, 0, r2)
			r2 = (r16 * 1)
			K[20] = (r21 * r11)
			r21 = (r17 * 1)
			r17 = fma(r5, 0, r13)
			r13 = fma(r3, r1, r14)
			K[26] = (r22 * r11)
			K[22] = (r18 * r11)
			r11 = (0.0 - W[1][2])
			r18 = (K[20] * r11)
			r11 = fma(r15, (-2.0), r8)
			r8 = fma(r12, r1, r17)
			K[16] = (r2 * D[3][3])
			r2 = (0.0 - W[1][3])
			r17 = (K[26] * r2)
			r2 = (r4 * 1)
			r4 = (0.0 - W[1][3])
			r12 = (0.0 - r18)
			r18 = fma(K[22], r4, r12)
			r12 = fma(r11, r1, r10)
			r11 = (0.0 - W[1][1])
			r1 = (K[22] * r11)
			K[29] = (r21 * D[3][4])
			r21 = (0.0 - W[1][1])
			r11 = (0.0 - r17)
			r17 = fma(K[20], r21, r11)
			K[27] = (r2 * D[3][2])
			r2 = (r18 * r18)
			r11 = (0.0 - W[1][2])
			r21 = (0.0 - r1)
			r1 = fma(K[26], r11, r21)
			r11 = sin(r12)
			r21 = cos(r13)
			r10 = sin(r13)
			r13 = fma(r17, r17, r2)
			r2 = cos(r12)
			r12 = cos(r8)
			r4 = sin(r8)
			r8 = fma(r1, r1, r13)
			r13 = rsq(r8)
			K[28] = (0.0 - r11)
			K[30] = (r2 * r21)
			r8 = (r21 * r12)
			K[8] = (r2 * r12)
			r15 = (r10 * r4)
			r22 = (r10 * r12)
			K[19] = (r2 * r10)
			r10 = (r21 * r4)
			K[21] = (r2 * r4)
			K[24] = fma(r11, r8, r15)
			K[25] = (r17 * r13)
			r17 = (0.0 - r10)
			K[14] = fma(r11, r22, r17)
			K[13] = (r1 * r13)
			r1 = (0.0 - r22)
			K[12] = fma(r11, r10, r1)
			K[10] = (r18 * r13)
			r18 = (K[20] * K[25])
			K[17] = fma(r11, r15, r8)
			r8 = (K[26] * K[13])
			r15 = (0.0 - r18)
			K[15] = fma(K[22], K[13], r15)
			r15 = (K[22] * K[10])
			r18 = (0.0 - r8)
			K[23] = fma(K[20], K[10], r18)
			r18 = (0.0 - r15)
			K[9] = fma(K[26], K[25], r18)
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
			r6 = (K[16] * r5)
			r5 = (K[27] * r8)
			r8 = (K[29] * r7)
			r7 = (r6 * K[28])
			r9 = fma(r5, K[8], r7)
			r7 = (r6 * K[30])
			r10 = (r6 * K[19])
			r6 = fma(K[21], r8, r9)
			r9 = fma(r5, K[24], r7)
			r7 = fma(r5, K[14], r10)
			r10 = fma(K[12], r8, r9)
			r9 = (K[10] * r6)
			r5 = fma(r8, K[17], r7)
			r8 = (K[25] * r6)
			r7 = fma(K[15], r10, r9)
			r9 = (K[13] * r6)
			r6 = fma(K[23], r10, r8)
			r8 = fma(K[26], r5, r7)
			r7 = fma(K[9], r10, r9)
			r10 = fma(K[22], r5, r6)
			r6 = (0.0 + r8)
			r8 = fma(K[20], r5, r7)
			r5 = (0.0 + r10)
			r10 = (K[18] + r6)
			r6 = (0.0 + r8)
			r8 = (K[7] + r5)
			r5 = (r10 * W[0][1])
			r7 = (r10 * W[1][1])
			r9 = (r10 * W[2][1])
			r11 = (K[11] + r6)
			r6 = (r10 * W[9][1])
			r12 = fma(r8, W[0][2], r5)
			r5 = fma(r8, W[1][2], r7)
			r7 = fma(r8, W[2][2], r9)
			r9 = (r10 * W[3][1])
			r13 = fma(r8, W[9][2], r6)
			r6 = fma(r11, W[0][3], r12)
			r12 = fma(r11, W[1][3], r5)
			r5 = fma(r11, W[2][3], r7)
			r7 = fma(r11, W[9][3], r13)
			r13 = (r6 + W[0][4])
			r6 = fma(r8, W[3][2], r9)
			r9 = (r12 + W[1][4])
			r12 = (r5 + W[2][4])
			r5 = (r13 * W[7][1])
			r14 = fma(r11, W[3][3], r6)
			r6 = (r13 * W[6][1])
			r13 = (r12 + 0.10000000149011612)
			r12 = (r10 * W[11][1])
			r15 = (r10 * W[8][1])
			r10 = fma(r9, W[7][2], r5)
			r5 = (r14 + W[3][4])
			r14 = fma(r9, W[6][2], r6)
			r9 = fma(r8, W[11][2], r12)
			r12 = fma(r8, W[8][2], r15)
			r15 = fma(r13, W[7][3], r10)
			r10 = fma(r13, W[6][3], r14)
			r14 = fma(r11, W[11][3], r9)
			r9 = fma(r11, W[8][3], r12)
			r12 = fma(r5, W[7][4], r15)
			r15 = (1.0 / r12)
			r12 = fma(r5, W[6][4], r10)
			r10 = (r14 + W[11][4])
			r14 = (r9 + W[8][4])
			r9 = (r12 * r15)
			r12 = (r7 + W[9][4])
			r7 = (r9 * r10)
			r4 = r14
			r3 = r12
			r1 = r7
			r2 = r10
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

