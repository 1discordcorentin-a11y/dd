-- oink.industries
-- lua source: lua/zarev/vp/za0585/ew0585_bullet__spheremap_aura.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24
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
			r3 = A.RandomAttr[1]
			r2 = A.RandomAttr[2]
			r4 = A.RandomAttr[3]
			r5 = (r1 + D[2][4])
			r6 = (r3 + r2)
			r7 = (r2 + r4)
			r8 = (r3 + r4)
			r9 = fma(r6, 0.5, (-0.5))
			r6 = fma(r7, 0.5, (-0.5))
			r7 = fma(r8, 0.5, (-0.5))
			r8 = (r9 * 0)
			r9 = A.ScaleAttr[1]
			r10 = A.ScaleAttr[2]
			r11 = A.ScaleAttr[3]
			r12 = (r2 * 2.0)
			r13 = floor(r12)
			r12 = (r4 * 2.0)
			r14 = floor(r12)
			r12 = (r3 * 2.0)
			r15 = floor(r12)
			r12 = (r13 < 0.0)
			r16 = (r12 and 1.0 or 0.0)
			r12 = (r10 * 1)
			r10 = (r11 * 1)
			r11 = (r13 > 0.0)
			r13 = (r11 and 1.0 or 0.0)
			r11 = (r7 * 0)
			K[30] = (r12 * D[3][3])
			K[17] = (r10 * D[3][4])
			r10 = mn(0.0, r3)
			r12 = (0.0 - r16)
			r16 = (r12 + r13)
			r13 = (r14 < 0.0)
			r12 = (r13 and 1.0 or 0.0)
			r13 = (r14 > 0.0)
			r14 = (r13 and 1.0 or 0.0)
			r13 = (r15 < 0.0)
			r7 = (r13 and 1.0 or 0.0)
			r13 = (r10 + (-0.0))
			r10 = clamp(r13, 0.0, 1.0)
			r13 = (r15 > 0.0)
			r15 = (r13 and 1.0 or 0.0)
			r13 = (0.0 - r12)
			r12 = (r13 + r14)
			r14 = (r10 + r9)
			r10 = (0.0 - r7)
			r7 = (r10 + r15)
			r10 = (r6 * 0)
			r6 = (r14 * 1)
			r14 = fma(r8, 2.0, 0)
			r8 = fma(r10, 2.0, 0)
			r10 = fma(r11, 2.0, 0)
			r11 = A.InitRotateAttr[1]
			r15 = A.InitRotateAttr[2]
			r9 = A.InitRotateAttr[3]
			r13 = (r16 * 0)
			K[8] = (r6 * D[3][2])
			r6 = (r12 * 0)
			r12 = A.LocalVecAttr[1]
			r16 = A.LocalVecAttr[2]
			r17 = A.LocalVecAttr[3]
			r18 = (r14 * r13)
			r19 = (r8 * r6)
			r20 = (r7 * 0)
			r7 = A.ScaleAttr[4]
			r21 = (r13 * r11)
			r13 = fma(r18, (-2.0), r14)
			r18 = fma(r19, (-2.0), r8)
			r8 = A.LocalPosAttr[1]
			r19 = A.LocalPosAttr[2]
			r14 = A.LocalPosAttr[3]
			r22 = (r10 * r20)
			r23 = (r20 * r9)
			r20 = (r5 * r5)
			r24 = fma(r22, (-2.0), r10)
			r10 = (r6 * r15)
			r6 = fma(r21, (-2.0), r11)
			r11 = (r20 * 0)
			r20 = fma(r10, (-2.0), r15)
			r15 = (r11 * 0.5)
			r10 = (r15 * 0)
			r15 = (r11 * 0.5)
			r21 = (r15 * (-1))
			r15 = (r11 * 0.5)
			r11 = (r15 * 0)
			r15 = fma(r5, r12, r10)
			r12 = fma(r5, r16, r21)
			r16 = fma(r5, r17, r11)
			r5 = fma(r23, (-2.0), r9)
			r23 = fma(r15, r7, r8)
			r8 = fma(r12, r7, r19)
			r19 = (r23 * D[4][1])
			r12 = (r3 + (-0.5))
			r3 = fma(r16, r7, r14)
			r16 = (r23 * D[5][1])
			r14 = (r4 + (-0.5))
			r4 = fma(r8, D[4][2], r19)
			r19 = fma(r12, 0, r6)
			r6 = (r23 * D[6][1])
			r23 = fma(r8, D[5][2], r16)
			r16 = (r2 + (-0.5))
			r2 = fma(r3, D[4][3], r4)
			r4 = fma(r14, 0, r5)
			r5 = fma(r8, D[6][2], r6)
			r8 = fma(r3, D[5][3], r23)
			r23 = fma(r16, 0, r20)
			K[23] = (r2 + D[4][4])
			r2 = fma(r24, r1, r4)
			r4 = fma(r13, r1, r19)
			r13 = fma(r3, D[6][3], r5)
			K[28] = (r8 + D[5][4])
			r8 = (0.0 - K[23])
			r5 = (r8 + W[17][1])
			K[12] = (r13 + D[6][4])
			r13 = (0.0 - K[28])
			r8 = (r13 + W[17][2])
			r13 = (r5 * r5)
			r3 = fma(r18, r1, r23)
			r18 = (0.0 - K[12])
			r1 = (r18 + W[17][3])
			r18 = fma(r8, r8, r13)
			r13 = fma(r1, r1, r18)
			r18 = rsq(r13)
			K[22] = (r5 * r18)
			K[19] = (r8 * r18)
			K[25] = (r1 * r18)
			r1 = (0.0 - W[1][2])
			r18 = (K[25] * r1)
			r1 = (0.0 - W[1][3])
			r8 = (K[22] * r1)
			r1 = cos(r2)
			r5 = sin(r3)
			r13 = cos(r3)
			r3 = (0.0 - W[1][3])
			r23 = (0.0 - r18)
			r18 = fma(K[19], r3, r23)
			r23 = cos(r4)
			r3 = sin(r4)
			K[14] = sin(r2)
			r2 = (0.0 - W[1][1])
			r4 = (K[19] * r2)
			r2 = (0.0 - W[1][1])
			r19 = (0.0 - r8)
			r8 = fma(K[25], r2, r19)
			r19 = (r18 * r18)
			K[9] = (r1 * r5)
			r2 = (0.0 - W[1][2])
			r24 = (0.0 - r4)
			r4 = fma(K[22], r2, r24)
			K[11] = (r1 * r23)
			r24 = fma(r8, r8, r19)
			K[15] = (r1 * r3)
			K[20] = (r1 * r13)
			r1 = (r13 * r23)
			r19 = (r3 * r5)
			r2 = (r23 * r5)
			r5 = fma(r4, r4, r24)
			r24 = (r13 * r3)
			r3 = rsq(r5)
			K[24] = fma(K[14], r1, r19)
			r5 = (0.0 - r2)
			K[21] = fma(K[14], r24, r5)
			r5 = (0.0 - r24)
			K[27] = fma(K[14], r2, r5)
			K[7] = fma(K[14], r19, r1)
			K[29] = (r18 * r3)
			K[26] = (r8 * r3)
			K[10] = (r4 * r3)
			r3 = (K[19] * K[29])
			r4 = (K[25] * K[26])
			r8 = (K[22] * K[10])
			r18 = (0.0 - r3)
			K[13] = fma(K[22], K[26], r18)
			r18 = (0.0 - r8)
			K[18] = fma(K[25], K[29], r18)
			r18 = (0.0 - r4)
			K[16] = fma(K[19], K[10], r18)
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
			r6 = (K[30] * r5)
			r5 = (K[17] * r7)
			r7 = (K[8] * r8)
			r8 = (0.0 - r6)
			r9 = (K[14] * r8)
			r8 = (K[11] * r6)
			r10 = (K[15] * r6)
			r6 = fma(K[20], r7, r9)
			r9 = fma(K[24], r7, r8)
			r8 = fma(K[21], r7, r10)
			r10 = fma(K[9], r5, r6)
			r6 = fma(K[27], r5, r9)
			r9 = (K[10] * r10)
			r7 = (K[26] * r10)
			r11 = (K[29] * r10)
			r10 = fma(K[7], r5, r8)
			r8 = fma(K[13], r6, r9)
			r9 = fma(K[18], r6, r7)
			r7 = fma(K[16], r6, r11)
			r11 = fma(K[22], r10, r7)
			r7 = fma(K[19], r10, r9)
			r9 = (0.0 + r11)
			r11 = fma(K[25], r10, r8)
			r10 = (0.0 + r7)
			r7 = (K[23] + r9)
			r9 = (0.0 + r11)
			r11 = (K[28] + r10)
			r10 = (K[12] + r9)
			r9 = (r7 * W[10][1])
			r8 = (r7 * W[9][1])
			r6 = (r7 * W[8][1])
			r5 = (r7 * W[11][1])
			r7 = fma(r11, W[9][2], r8)
			r8 = fma(r11, W[8][2], r6)
			r6 = fma(r11, W[11][2], r5)
			r5 = fma(r11, W[10][2], r9)
			r11 = fma(r10, W[11][3], r6)
			r6 = fma(r10, W[10][3], r5)
			r5 = fma(r10, W[9][3], r7)
			r7 = fma(r10, W[8][3], r8)
			r8 = (r6 + W[10][4])
			r6 = (r5 + W[9][4])
			r5 = (r7 + W[8][4])
			r7 = (r11 + W[11][4])
			r3 = r5
			r2 = r6
			r1 = r8
			r4 = r7
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

