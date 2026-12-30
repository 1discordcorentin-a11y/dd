-- oink.industries
-- lua source: lua/zarev/vp/za0084/ew0084_bullet__thunder_radial.lua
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
			r5 = A.ScaleAttr[1]
			r6 = A.ScaleAttr[2]
			r7 = A.ScaleAttr[3]
			r8 = A.ScaleAttr[4]
			r9 = A.LocalVecAttr[1]
			r10 = A.LocalVecAttr[2]
			r11 = A.LocalVecAttr[3]
			r12 = (r1 + D[2][4])
			r13 = (r2 + r3)
			r14 = (r3 * 2.0)
			r15 = floor(r14)
			r14 = (r3 + r4)
			r16 = (r2 + r4)
			r17 = fma(r13, 0.5, (-0.5))
			r13 = (r4 * 2.0)
			r18 = fma(r14, 0.5, (-0.5))
			r14 = floor(r13)
			r13 = fma(r16, 0.5, (-0.5))
			r16 = A.LocalPosAttr[1]
			r19 = A.LocalPosAttr[2]
			r20 = A.LocalPosAttr[3]
			r21 = mn(0.0, r2)
			r22 = (r12 * r12)
			r23 = (r21 + (-0.0))
			r21 = clamp(r23, 0.0, 1.0)
			r23 = (r2 * 2.0)
			r24 = floor(r23)
			r23 = (r22 * 0)
			r22 = (r15 < 0.0)
			r25 = (r22 and 1.0 or 0.0)
			r22 = (r21 + r5)
			r21 = (r15 > 0.0)
			r15 = (r21 and 1.0 or 0.0)
			r21 = (r14 < 0.0)
			r5 = (r21 and 1.0 or 0.0)
			r21 = (r23 * 0.5)
			r26 = (r21 * 0)
			r21 = (r23 * 0.5)
			r27 = (r21 * (-1))
			r21 = (r23 * 0.5)
			r23 = (r21 * 0)
			r21 = (r14 > 0.0)
			r14 = (r21 and 1.0 or 0.0)
			r21 = fma(r12, r9, r26)
			r26 = fma(r12, r10, r27)
			r27 = fma(r12, r11, r23)
			r23 = (r24 < 0.0)
			r12 = (r23 and 1.0 or 0.0)
			r23 = (0.0 - r25)
			r25 = (r23 + r15)
			r15 = (r24 > 0.0)
			r24 = (r15 and 1.0 or 0.0)
			r15 = fma(r21, r8, r16)
			r16 = fma(r26, r8, r19)
			r19 = fma(r27, r8, r20)
			r8 = A.InitRotateAttr[1]
			r27 = A.InitRotateAttr[2]
			r20 = A.InitRotateAttr[3]
			r26 = (r17 * 0)
			r17 = (r13 * 0)
			r13 = (r15 * D[4][1])
			r21 = (r15 * D[5][1])
			r23 = (r15 * D[6][1])
			r15 = (r18 * 0)
			r18 = fma(r26, 2.0, 0)
			r26 = fma(r17, 2.0, 0)
			r17 = fma(r16, D[4][2], r13)
			r13 = fma(r16, D[5][2], r21)
			r21 = fma(r16, D[6][2], r23)
			r16 = (0.0 - r5)
			r5 = (r16 + r14)
			r16 = (0.0 - r12)
			r12 = (r16 + r24)
			r16 = fma(r19, D[4][3], r17)
			r17 = fma(r19, D[5][3], r13)
			r13 = (r25 * 0)
			r25 = fma(r19, D[6][3], r21)
			r21 = fma(r15, 2.0, 0)
			K[17] = (r16 + D[4][4])
			K[7] = (r17 + D[5][4])
			r17 = (r12 * 0)
			r12 = (r13 * r8)
			K[29] = (r25 + D[6][4])
			r25 = (r5 * 0)
			r5 = (0.0 - K[17])
			r16 = (r5 + W[17][1])
			r5 = (0.0 - K[7])
			r15 = (r5 + W[17][2])
			r5 = fma(r12, (-2.0), r8)
			r12 = (0.0 - K[29])
			r8 = (r12 + W[17][3])
			r12 = (r17 * r20)
			r19 = (r16 * r16)
			r24 = (r18 * r13)
			r13 = fma(r12, (-2.0), r20)
			r12 = fma(r15, r15, r19)
			r19 = (r3 + (-0.5))
			r3 = fma(r24, (-2.0), r18)
			r24 = (r25 * r27)
			r18 = (r21 * r25)
			r25 = fma(r8, r8, r12)
			r12 = (r26 * r17)
			r17 = rsq(r25)
			r25 = (r6 * 1)
			r6 = fma(r24, (-2.0), r27)
			r24 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r4 = fma(r18, (-2.0), r21)
			r21 = fma(r12, (-2.0), r26)
			r26 = fma(r19, 0, r6)
			r19 = fma(r24, 0, r5)
			r24 = (r7 * 1)
			r7 = fma(r2, 0, r13)
			r2 = (r22 * 1)
			K[8] = (r8 * r17)
			K[18] = (r15 * r17)
			r15 = fma(r3, r1, r19)
			K[23] = (r16 * r17)
			r16 = fma(r21, r1, r7)
			r7 = fma(r4, r1, r26)
			r26 = (0.0 - W[1][2])
			r4 = (K[8] * r26)
			K[19] = (r25 * D[3][3])
			K[11] = (r24 * D[3][4])
			r24 = (0.0 - W[1][3])
			r25 = (K[23] * r24)
			K[25] = (r2 * D[3][2])
			r2 = (0.0 - W[1][3])
			r24 = (0.0 - r4)
			r4 = fma(K[18], r2, r24)
			r2 = sin(r15)
			r24 = (0.0 - W[1][1])
			r26 = (K[18] * r24)
			r24 = cos(r16)
			r1 = (0.0 - W[1][1])
			r21 = (0.0 - r25)
			r25 = fma(K[8], r1, r21)
			r1 = cos(r15)
			r15 = (r4 * r4)
			r21 = sin(r7)
			r17 = cos(r7)
			r7 = sin(r16)
			r16 = (0.0 - W[1][2])
			r3 = (0.0 - r26)
			r26 = fma(K[23], r16, r3)
			r3 = fma(r25, r25, r15)
			K[16] = (r2 * r24)
			K[27] = (r24 * r1)
			r15 = fma(r26, r26, r3)
			r3 = (r2 * r21)
			r16 = rsq(r15)
			r15 = (r1 * r21)
			r19 = (r2 * r17)
			r2 = (r1 * r17)
			K[9] = (r24 * r17)
			K[28] = (0.0 - r7)
			K[21] = (r24 * r21)
			r24 = (0.0 - r15)
			K[24] = fma(r7, r19, r24)
			r24 = (0.0 - r19)
			K[26] = fma(r7, r15, r24)
			K[14] = fma(r7, r2, r3)
			K[13] = fma(r7, r3, r2)
			K[12] = (r25 * r16)
			K[30] = (r4 * r16)
			K[10] = (r26 * r16)
			r16 = (K[8] * K[12])
			r26 = (K[23] * K[10])
			r4 = (0.0 - r16)
			K[15] = fma(K[18], K[10], r4)
			r4 = (K[18] * K[30])
			r16 = (0.0 - r26)
			K[22] = fma(K[8], K[30], r16)
			r16 = (0.0 - r4)
			K[20] = fma(K[23], K[12], r16)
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
			r6 = (K[19] * r5)
			r5 = (K[11] * r7)
			r7 = (K[25] * r8)
			r8 = (r6 * K[28])
			r9 = (r6 * K[27])
			r10 = fma(r7, K[9], r8)
			r8 = (r6 * K[16])
			r6 = fma(r7, K[14], r9)
			r9 = fma(K[21], r5, r10)
			r10 = fma(r7, K[24], r8)
			r7 = fma(K[26], r5, r6)
			r6 = (K[30] * r9)
			r8 = (K[10] * r9)
			r11 = (K[12] * r9)
			r9 = fma(K[13], r5, r10)
			r5 = fma(K[15], r7, r6)
			r6 = fma(K[22], r7, r11)
			r11 = fma(K[23], r9, r5)
			r5 = fma(K[20], r7, r8)
			r8 = fma(K[18], r9, r6)
			r6 = (0.0 + r11)
			r11 = fma(K[8], r9, r5)
			r5 = (0.0 + r8)
			r8 = (K[17] + r6)
			r6 = (0.0 + r11)
			r11 = (K[7] + r5)
			r5 = (r8 * W[0][1])
			r9 = (r8 * W[2][1])
			r7 = (K[29] + r6)
			r6 = (r8 * W[1][1])
			r10 = fma(r11, W[0][2], r5)
			r5 = fma(r11, W[2][2], r9)
			r9 = fma(r11, W[1][2], r6)
			r6 = fma(r7, W[0][3], r10)
			r10 = (r8 * W[3][1])
			r12 = fma(r7, W[2][3], r5)
			r5 = fma(r7, W[1][3], r9)
			r9 = (r6 + W[0][4])
			r6 = fma(r11, W[3][2], r10)
			r10 = (r5 + W[1][4])
			r5 = (r12 + W[2][4])
			r12 = (r9 * W[7][1])
			r13 = fma(r7, W[3][3], r6)
			r6 = (r9 * W[6][1])
			r9 = (r5 + 0.5)
			r5 = fma(r10, W[7][2], r12)
			r12 = (r13 + W[3][4])
			r13 = fma(r9, W[7][3], r5)
			r5 = fma(r10, W[6][2], r6)
			r6 = (r8 * W[11][1])
			r10 = fma(r12, W[7][4], r13)
			r13 = (1.0 / r10)
			r10 = (r8 * W[9][1])
			r14 = fma(r9, W[6][3], r5)
			r9 = (r8 * W[8][1])
			r8 = fma(r11, W[11][2], r6)
			r6 = fma(r12, W[6][4], r14)
			r14 = fma(r11, W[9][2], r10)
			r10 = fma(r11, W[8][2], r9)
			r11 = fma(r7, W[11][3], r8)
			r8 = (r6 * r13)
			r6 = fma(r7, W[9][3], r14)
			r14 = fma(r7, W[8][3], r10)
			r7 = (r11 + W[11][4])
			r11 = (r6 + W[9][4])
			r6 = (r14 + W[8][4])
			r14 = (r8 * r7)
			r4 = r6
			r3 = r11
			r1 = r14
			r2 = r7
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

