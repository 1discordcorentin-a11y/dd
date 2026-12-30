-- oink.industries
-- lua source: lua/zarev/vp/za0412/ew0412_bullet__spheremap_aura.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25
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
			r5 = (r3 + r2)
			r6 = (r2 + r4)
			r7 = (r3 + r4)
			r8 = fma(r5, 0.5, (-0.5))
			r5 = fma(r6, 0.5, (-0.5))
			r6 = fma(r7, 0.5, (-0.5))
			r7 = A.ScaleAttr[1]
			r9 = A.ScaleAttr[2]
			r10 = A.ScaleAttr[3]
			r11 = (r8 * 0)
			r8 = (r2 * 2.0)
			r12 = floor(r8)
			r8 = (r5 * 0)
			r5 = (r4 * 2.0)
			r13 = (r9 * 1)
			r9 = floor(r5)
			r5 = (r10 * 1)
			r10 = (r3 * 2.0)
			r14 = mn(0.0, r3)
			r15 = floor(r10)
			K[30] = (r13 * D[3][3])
			r13 = (r6 * 0)
			r6 = (r14 + (-0.0))
			r14 = clamp(r6, 0.0, 1.0)
			r6 = (r12 < 0.0)
			r10 = (r6 and 1.0 or 0.0)
			r6 = (r12 > 0.0)
			r12 = (r6 and 1.0 or 0.0)
			r6 = (r9 < 0.0)
			r16 = (r6 and 1.0 or 0.0)
			r6 = (r14 + r7)
			r14 = (r9 > 0.0)
			r9 = (r14 and 1.0 or 0.0)
			K[18] = (r5 * D[3][4])
			r5 = (0.0 - r10)
			r10 = (r5 + r12)
			r12 = (r15 < 0.0)
			r5 = (r12 and 1.0 or 0.0)
			r12 = (r15 > 0.0)
			r15 = (r12 and 1.0 or 0.0)
			r12 = (0.0 - r16)
			r16 = (r12 + r9)
			r9 = A.ScaleAttr[4]
			r12 = (r10 * 0)
			r10 = A.InitRotateAttr[1]
			r14 = A.InitRotateAttr[2]
			r7 = A.InitRotateAttr[3]
			r17 = (0.0 - r5)
			r5 = (r17 + r15)
			r17 = (r16 * 0)
			r16 = A.LocalVecAttr[1]
			r15 = A.LocalVecAttr[2]
			r18 = A.LocalVecAttr[3]
			r19 = (r1 + D[2][4])
			r20 = A.LocalPosAttr[1]
			r21 = A.LocalPosAttr[2]
			r22 = A.LocalPosAttr[3]
			r23 = fma(r11, 2.0, 0)
			r11 = fma(r8, 2.0, 0)
			r8 = fma(r13, 2.0, 0)
			r13 = (r6 * 1)
			r6 = (r19 * r19)
			r24 = (r23 * r12)
			r25 = (r11 * r17)
			K[25] = (r13 * D[3][2])
			r13 = (r6 * 0)
			r6 = (r5 * 0)
			r5 = fma(r24, (-2.0), r23)
			r23 = fma(r25, (-2.0), r11)
			r11 = (r13 * 0.5)
			r25 = (r11 * 0)
			r11 = (r13 * 0.5)
			r24 = (r11 * (-1))
			r11 = (r13 * 0.5)
			r13 = (r11 * 0)
			r11 = fma(r19, r16, r25)
			r25 = (r8 * r6)
			r16 = fma(r19, r15, r24)
			r24 = (r12 * r10)
			r12 = fma(r19, r18, r13)
			r19 = (r6 * r7)
			r6 = fma(r11, r9, r20)
			r20 = fma(r25, (-2.0), r8)
			r8 = fma(r16, r9, r21)
			r16 = fma(r24, (-2.0), r10)
			r10 = fma(r12, r9, r22)
			r9 = (r6 * D[4][1])
			r12 = (r6 * D[5][1])
			r22 = (r6 * D[6][1])
			r6 = (r4 + (-0.5))
			r4 = fma(r8, D[4][2], r9)
			r9 = fma(r8, D[5][2], r12)
			r12 = fma(r8, D[6][2], r22)
			r8 = (r17 * r14)
			r17 = fma(r10, D[4][3], r4)
			r4 = fma(r10, D[5][3], r9)
			K[23] = (r17 + D[4][4])
			r17 = fma(r8, (-2.0), r14)
			r8 = fma(r10, D[6][3], r12)
			K[22] = (r4 + D[5][4])
			r4 = (0.0 - K[23])
			r10 = (r4 + W[17][1])
			r4 = fma(r19, (-2.0), r7)
			r19 = (r3 + (-0.5))
			r3 = (0.0 - K[22])
			r7 = (r3 + W[17][2])
			r3 = (r10 * r10)
			K[21] = (r8 + D[6][4])
			r8 = fma(r19, 0, r16)
			r16 = fma(r6, 0, r4)
			r6 = fma(r7, r7, r3)
			r3 = (0.0 - K[21])
			r4 = (r3 + W[17][3])
			r3 = (r2 + (-0.5))
			r2 = fma(r5, r1, r8)
			r5 = fma(r4, r4, r6)
			r6 = fma(r3, 0, r17)
			r17 = rsq(r5)
			r5 = fma(r20, r1, r16)
			r16 = fma(r23, r1, r6)
			K[16] = (r4 * r17)
			K[15] = (r10 * r17)
			K[13] = (r7 * r17)
			r7 = (0.0 - W[1][2])
			r17 = (K[16] * r7)
			r7 = (0.0 - W[1][3])
			r10 = (K[15] * r7)
			r7 = cos(r2)
			r4 = (0.0 - W[1][3])
			r23 = (0.0 - r17)
			r17 = fma(K[13], r4, r23)
			r4 = cos(r16)
			r23 = (0.0 - W[1][1])
			r1 = (K[13] * r23)
			r23 = sin(r16)
			r16 = sin(r2)
			r2 = cos(r5)
			K[7] = sin(r5)
			r5 = (0.0 - W[1][1])
			r6 = (0.0 - r10)
			r10 = fma(K[16], r5, r6)
			r5 = (r17 * r17)
			r6 = (0.0 - W[1][2])
			r20 = (0.0 - r1)
			r1 = fma(K[15], r6, r20)
			r20 = fma(r10, r10, r5)
			r5 = (r4 * r7)
			r6 = (r7 * r23)
			r3 = (r16 * r23)
			r8 = (r4 * r16)
			K[24] = (r2 * r7)
			r7 = fma(r1, r1, r20)
			K[19] = (r2 * r16)
			r16 = rsq(r7)
			K[20] = (r2 * r4)
			K[29] = fma(K[7], r5, r3)
			K[8] = fma(K[7], r3, r5)
			r5 = (0.0 - r6)
			K[26] = fma(K[7], r8, r5)
			r5 = (0.0 - r8)
			K[28] = fma(K[7], r6, r5)
			K[11] = (r2 * r23)
			K[14] = (r17 * r16)
			K[12] = (r10 * r16)
			K[17] = (r1 * r16)
			r16 = (K[13] * K[14])
			r1 = (K[16] * K[12])
			r10 = (K[15] * K[17])
			r17 = (0.0 - r1)
			K[27] = fma(K[13], K[17], r17)
			r17 = (0.0 - r16)
			K[10] = fma(K[15], K[12], r17)
			r17 = (0.0 - r10)
			K[9] = fma(K[16], K[14], r17)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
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
			r6 = (K[30] * r5)
			r5 = (K[18] * r7)
			r7 = (K[25] * r8)
			r8 = (0.0 - r6)
			r9 = (K[7] * r8)
			r8 = (K[24] * r6)
			r10 = (K[19] * r6)
			r6 = fma(K[20], r7, r9)
			r9 = fma(K[29], r7, r8)
			r8 = fma(K[11], r5, r6)
			r6 = fma(K[26], r7, r10)
			r7 = fma(K[28], r5, r9)
			r9 = (K[17] * r8)
			r10 = (K[12] * r8)
			r11 = (K[14] * r8)
			r8 = fma(K[8], r5, r6)
			r6 = fma(K[10], r7, r9)
			r9 = fma(K[9], r7, r10)
			r10 = fma(K[27], r7, r11)
			r11 = fma(K[15], r8, r10)
			r10 = fma(K[13], r8, r9)
			r9 = (0.0 + r11)
			r11 = fma(K[16], r8, r6)
			r6 = (0.0 + r10)
			r10 = (K[23] + r9)
			r9 = (0.0 + r11)
			r11 = (K[22] + r6)
			r6 = (K[21] + r9)
			r9 = (r10 * W[10][1])
			r8 = (r10 * W[9][1])
			r7 = (r10 * W[11][1])
			r5 = (r10 * W[8][1])
			r10 = fma(r11, W[10][2], r9)
			r9 = fma(r11, W[9][2], r8)
			r8 = fma(r11, W[11][2], r7)
			r7 = fma(r11, W[8][2], r5)
			r5 = fma(r6, W[10][3], r10)
			r10 = fma(r6, W[9][3], r9)
			r9 = fma(r6, W[11][3], r8)
			r8 = fma(r6, W[8][3], r7)
			r7 = (r9 + W[11][4])
			r9 = (r5 + W[10][4])
			r5 = (r8 + W[8][4])
			r8 = (r10 + W[9][4])
			r3 = r5
			r4 = r8
			r1 = r9
			r2 = r7
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

