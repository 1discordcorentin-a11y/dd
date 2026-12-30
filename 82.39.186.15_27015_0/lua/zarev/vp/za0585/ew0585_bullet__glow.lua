-- oink.industries
-- lua source: lua/zarev/vp/za0585/ew0585_bullet__glow.lua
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
			r4 = A.RandomAttr[3]
			r5 = A.ScaleAttr[4]
			r6 = (r1 + D[2][4])
			r7 = (r2 * 2.0)
			r8 = (r2 + r3)
			r9 = floor(r7)
			r7 = (r3 + r4)
			r10 = (r2 + r4)
			r11 = fma(r8, 0.5, (-0.5))
			r8 = fma(r7, 0.5, (-0.5))
			r7 = fma(r10, 0.5, (-0.5))
			r10 = A.ScaleAttr[1]
			r12 = A.ScaleAttr[2]
			r13 = A.ScaleAttr[3]
			r14 = (r11 * 0)
			r11 = (r3 * 2.0)
			r15 = floor(r11)
			r11 = (r4 * 2.0)
			r16 = (r8 * 0)
			r8 = floor(r11)
			r11 = (r7 * 0)
			r7 = (r12 * 1)
			r12 = (r13 * 1)
			r13 = (r15 < 0.0)
			r17 = (r13 and 1.0 or 0.0)
			r13 = (r15 > 0.0)
			r15 = (r13 and 1.0 or 0.0)
			K[15] = (r7 * D[3][3])
			r7 = (r8 < 0.0)
			r13 = (r7 and 1.0 or 0.0)
			r7 = (r8 > 0.0)
			r8 = (r7 and 1.0 or 0.0)
			K[29] = (r12 * D[3][4])
			r12 = (0.0 - r17)
			r17 = (r12 + r15)
			r12 = mn(0.0, r2)
			r15 = (r9 < 0.0)
			r7 = (r15 and 1.0 or 0.0)
			r15 = fma(r16, 2.0, 0)
			r16 = (r12 + (-0.0))
			r12 = clamp(r16, 0.0, 1.0)
			r16 = (r9 > 0.0)
			r9 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r13)
			r13 = (r16 + r8)
			r8 = (r12 + r10)
			r10 = (0.0 - r7)
			r7 = (r10 + r9)
			r10 = fma(r14, 2.0, 0)
			r14 = fma(r11, 2.0, 0)
			r11 = A.LocalPosAttr[1]
			r9 = A.LocalPosAttr[2]
			r12 = A.LocalPosAttr[3]
			r16 = (r17 * 0)
			r17 = A.LocalVecAttr[1]
			r18 = A.LocalVecAttr[2]
			r19 = A.LocalVecAttr[3]
			r20 = A.InitRotateAttr[1]
			r21 = A.InitRotateAttr[2]
			r22 = A.InitRotateAttr[3]
			r23 = (r6 * r6)
			r24 = (r23 * 0)
			r23 = (r24 * 0.5)
			r25 = (r23 * 0)
			r23 = (r24 * 0.5)
			r26 = (r23 * (-1))
			r23 = (r24 * 0.5)
			r24 = (r23 * 0)
			r23 = fma(r6, r17, r25)
			r17 = fma(r6, r18, r26)
			r26 = fma(r6, r19, r24)
			r24 = (r7 * 0)
			r7 = (r13 * 0)
			r13 = fma(r23, r5, r11)
			r11 = fma(r17, r5, r9)
			r9 = fma(r26, r5, r12)
			r26 = (r10 * r16)
			r5 = (r16 * r20)
			r16 = (r15 * r7)
			r12 = (r13 * D[4][1])
			r17 = (r13 * D[6][1])
			r23 = (r13 * D[5][1])
			r13 = fma(r26, (-2.0), r10)
			r10 = (r24 * r22)
			r26 = fma(r16, (-2.0), r15)
			r15 = fma(r11, D[4][2], r12)
			r12 = fma(r11, D[6][2], r17)
			r17 = fma(r11, D[5][2], r23)
			r11 = fma(r5, (-2.0), r20)
			r20 = fma(r10, (-2.0), r22)
			r10 = fma(r9, D[4][3], r15)
			r15 = fma(r9, D[6][3], r12)
			r12 = fma(r9, D[5][3], r17)
			r9 = (r4 + (-0.5))
			K[18] = (r10 + D[4][4])
			K[17] = (r12 + D[5][4])
			r12 = (r2 + (-0.5))
			r2 = (0.0 - K[18])
			r10 = (r2 + W[17][1])
			r2 = (r7 * r21)
			K[23] = (r15 + D[6][4])
			r15 = (0.0 - K[17])
			r7 = (r15 + W[17][2])
			r15 = (r14 * r24)
			r24 = fma(r9, 0, r20)
			r9 = (r10 * r10)
			r20 = fma(r2, (-2.0), r21)
			r2 = (0.0 - K[23])
			r21 = (r2 + W[17][3])
			r2 = (r3 + (-0.5))
			r3 = fma(r15, (-2.0), r14)
			r15 = fma(r12, 0, r11)
			r11 = fma(r7, r7, r9)
			r9 = fma(r2, 0, r20)
			r20 = fma(r21, r21, r11)
			r11 = (r8 * 1)
			r8 = rsq(r20)
			r20 = fma(r26, r1, r9)
			r26 = fma(r3, r1, r24)
			r24 = fma(r13, r1, r15)
			K[24] = (r11 * D[3][2])
			r11 = cos(r20)
			K[9] = (r21 * r8)
			r21 = cos(r26)
			K[8] = (r10 * r8)
			r10 = sin(r26)
			K[30] = (r7 * r8)
			r8 = sin(r20)
			r20 = cos(r24)
			r7 = (0.0 - W[1][2])
			r26 = (K[9] * r7)
			r7 = sin(r24)
			r24 = (0.0 - W[1][3])
			r13 = (K[8] * r24)
			r24 = (0.0 - W[1][1])
			r1 = (K[30] * r24)
			r24 = (0.0 - W[1][3])
			r15 = (0.0 - r26)
			r26 = fma(K[30], r24, r15)
			r24 = (0.0 - W[1][1])
			r15 = (0.0 - r13)
			r13 = fma(K[9], r24, r15)
			K[21] = (0.0 - r10)
			r15 = (0.0 - W[1][2])
			r24 = (0.0 - r1)
			r1 = fma(K[8], r15, r24)
			r24 = (r26 * r26)
			K[28] = (r21 * r20)
			r15 = (r20 * r8)
			r3 = (r20 * r11)
			r20 = (r7 * r11)
			K[11] = (r21 * r11)
			r11 = fma(r13, r13, r24)
			K[12] = (r21 * r7)
			r24 = (r7 * r8)
			r7 = (0.0 - r15)
			K[19] = fma(r10, r20, r7)
			r7 = fma(r1, r1, r11)
			r11 = rsq(r7)
			r7 = (0.0 - r20)
			K[14] = fma(r10, r15, r7)
			K[13] = (r21 * r8)
			K[22] = fma(r10, r3, r24)
			K[25] = fma(r10, r24, r3)
			K[7] = (r13 * r11)
			K[27] = (r26 * r11)
			K[26] = (r1 * r11)
			r1 = (K[9] * K[7])
			r11 = (K[30] * K[27])
			r26 = (K[8] * K[26])
			r13 = (0.0 - r1)
			K[10] = fma(K[30], K[26], r13)
			r13 = (0.0 - r11)
			K[16] = fma(K[8], K[7], r13)
			r13 = (0.0 - r26)
			K[20] = fma(K[9], K[27], r13)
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
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 1
			r3 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[29] * r7)
			r7 = (K[15] * r5)
			r5 = (K[24] * r8)
			r8 = (r7 * K[21])
			r9 = (r7 * K[28])
			r10 = (r7 * K[12])
			r7 = fma(r5, K[19], r10)
			r10 = fma(r5, K[11], r8)
			r8 = fma(r5, K[22], r9)
			r5 = fma(K[13], r6, r10)
			r10 = fma(K[25], r6, r7)
			r7 = fma(K[14], r6, r8)
			r6 = (K[27] * r5)
			r8 = (K[7] * r5)
			r9 = (K[26] * r5)
			r5 = fma(K[10], r7, r6)
			r6 = fma(K[16], r7, r9)
			r9 = fma(K[8], r10, r5)
			r5 = fma(K[20], r7, r8)
			r8 = fma(K[9], r10, r6)
			r6 = (0.0 + r9)
			r9 = fma(K[30], r10, r5)
			r5 = (K[18] + r6)
			r6 = (0.0 + r9)
			r9 = (0.0 + r8)
			r8 = (K[17] + r6)
			r6 = (r5 * W[0][1])
			r10 = (K[23] + r9)
			r9 = (r5 * W[1][1])
			r7 = (r5 * W[2][1])
			r11 = fma(r8, W[0][2], r6)
			r6 = fma(r8, W[1][2], r9)
			r9 = fma(r8, W[2][2], r7)
			r7 = fma(r10, W[0][3], r11)
			r11 = fma(r10, W[1][3], r6)
			r6 = fma(r10, W[2][3], r9)
			r9 = (r7 + W[0][4])
			r7 = (r5 * W[3][1])
			r12 = (r11 + W[1][4])
			r11 = (r6 + W[2][4])
			r6 = (r9 * W[7][1])
			r13 = fma(r8, W[3][2], r7)
			r7 = (r5 * W[11][1])
			r14 = (r5 * W[9][1])
			r15 = (r9 * W[6][1])
			r9 = (r5 * W[8][1])
			r5 = (r11 + 0.30000001192092896)
			r11 = fma(r12, W[7][2], r6)
			r6 = fma(r10, W[3][3], r13)
			r13 = fma(r8, W[11][2], r7)
			r7 = fma(r12, W[6][2], r15)
			r12 = fma(r8, W[9][2], r14)
			r14 = fma(r8, W[8][2], r9)
			r8 = fma(r5, W[7][3], r11)
			r11 = (r6 + W[3][4])
			r6 = fma(r5, W[6][3], r7)
			r7 = fma(r11, W[7][4], r8)
			r8 = fma(r10, W[9][3], r12)
			r12 = (1.0 / r7)
			r7 = fma(r11, W[6][4], r6)
			r6 = fma(r10, W[8][3], r14)
			r14 = (r8 + W[9][4])
			r8 = fma(r10, W[11][3], r13)
			r13 = (r6 + W[8][4])
			r6 = (r7 * r12)
			r7 = (r8 + W[11][4])
			r8 = (r6 * r7)
			r3 = r13
			r2 = r14
			r1 = r8
			r4 = r7
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

