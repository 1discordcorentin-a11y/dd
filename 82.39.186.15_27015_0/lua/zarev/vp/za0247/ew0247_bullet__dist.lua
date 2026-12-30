-- oink.industries
-- lua source: lua/zarev/vp/za0247/ew0247_bullet__dist.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18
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
			r5 = A.ScaleAttr[1]
			r6 = A.ScaleAttr[2]
			r7 = A.ScaleAttr[3]
			r8 = (r3 + r2)
			r9 = (r2 + r4)
			r10 = (r3 + r4)
			r11 = fma(r8, 0.5, (-0.5))
			r8 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = (r7 * 1)
			r7 = mn(0.0, r3)
			r12 = (r7 + (-0.0))
			r7 = clamp(r12, 0.0, 1.0)
			r12 = (r6 * 1)
			r6 = (r7 + r5)
			K[16] = (r10 * D[3][4])
			K[19] = (r12 * D[3][3])
			r12 = (r4 * 2.0)
			r10 = floor(r12)
			r12 = (r2 * 2.0)
			r7 = (r3 * 2.0)
			r5 = floor(r12)
			r12 = floor(r7)
			r7 = (r10 < 0.0)
			r13 = (r7 and 1.0 or 0.0)
			r7 = (r8 * 0)
			r8 = (r10 > 0.0)
			r10 = (r8 and 1.0 or 0.0)
			r8 = (r5 < 0.0)
			r14 = (r8 and 1.0 or 0.0)
			r8 = (0.0 - r13)
			r13 = (r8 + r10)
			r10 = (r5 > 0.0)
			r5 = (r10 and 1.0 or 0.0)
			r10 = (r12 < 0.0)
			r8 = (r10 and 1.0 or 0.0)
			r10 = (r12 > 0.0)
			r12 = (r10 and 1.0 or 0.0)
			r10 = fma(r7, 2.0, 0)
			r7 = (r9 * 0)
			r9 = (0.0 - r8)
			r8 = (r9 + r12)
			r12 = (r11 * 0)
			r11 = fma(r7, 2.0, 0)
			r7 = fma(r12, 2.0, 0)
			r12 = (0.0 - r14)
			r14 = (r12 + r5)
			r5 = (r14 * 0)
			r14 = (r6 * 1)
			r6 = (r1 + D[2][4])
			r12 = (r13 * 0)
			r13 = A.InitRotateAttr[1]
			r9 = A.InitRotateAttr[2]
			r15 = A.InitRotateAttr[3]
			K[28] = (r14 * D[3][2])
			r14 = (r8 * 0)
			r8 = (r7 * r5)
			r16 = (r11 * r14)
			r17 = (r5 * r13)
			r5 = (r10 * r12)
			r18 = (r12 * r9)
			r12 = fma(r16, (-2.0), r11)
			r11 = fma(r5, (-2.0), r10)
			r5 = fma(r17, (-2.0), r13)
			r17 = fma(r18, (-2.0), r9)
			r9 = A.LocalVecAttr[1]
			r18 = A.LocalVecAttr[2]
			r13 = A.LocalVecAttr[3]
			r10 = fma(r8, (-2.0), r7)
			r7 = (r6 * r6)
			r8 = (r14 * r15)
			r14 = (r7 * 0)
			r7 = fma(r8, (-2.0), r15)
			r8 = (r14 * 0.5)
			r15 = (r8 * 0)
			r8 = (r14 * 0.5)
			r16 = (r8 * (-1))
			r8 = (r14 * 0.5)
			r14 = (r8 * 0)
			r8 = (r4 + (-0.5))
			r4 = (r3 + (-0.5))
			r3 = (r2 + (-0.5))
			r2 = fma(r8, 0, r7)
			r8 = fma(r6, r9, r15)
			r9 = fma(r6, r18, r16)
			r16 = fma(r6, r13, r14)
			r13 = A.LocalPosAttr[1]
			r6 = A.LocalPosAttr[2]
			r14 = A.LocalPosAttr[3]
			r18 = fma(r12, r1, r2)
			r12 = A.ScaleAttr[4]
			r2 = fma(r4, 0, r5)
			r5 = fma(r3, 0, r17)
			r17 = fma(r10, r1, r2)
			r10 = fma(r11, r1, r5)
			r5 = fma(r8, r12, r13)
			r8 = fma(r9, r12, r6)
			r6 = (r5 * D[4][1])
			r9 = (r5 * D[6][1])
			r13 = (r5 * D[5][1])
			r5 = fma(r16, r12, r14)
			r14 = fma(r8, D[4][2], r6)
			r6 = fma(r8, D[6][2], r9)
			r9 = fma(r8, D[5][2], r13)
			r8 = cos(r18)
			r13 = fma(r5, D[4][3], r14)
			r14 = sin(r18)
			r18 = fma(r5, D[5][3], r9)
			r9 = cos(r17)
			r16 = sin(r17)
			K[8] = (r13 + D[4][4])
			r13 = sin(r10)
			r17 = fma(r5, D[6][3], r6)
			r5 = cos(r10)
			K[9] = (r18 + D[5][4])
			r18 = (0.0 - K[8])
			r10 = (r18 + W[17][1])
			K[22] = (r17 + D[6][4])
			r17 = (0.0 - K[9])
			r18 = (r17 + W[17][2])
			K[18] = (r8 * r9)
			r17 = (r10 * r10)
			K[20] = (r8 * r16)
			r6 = (r16 * r5)
			r12 = (r16 * r13)
			r16 = (0.0 - K[22])
			r1 = (r16 + W[17][3])
			r16 = (r9 * r13)
			r11 = fma(r18, r18, r17)
			r17 = (r9 * r5)
			K[7] = (r8 * r5)
			K[30] = (r8 * r13)
			r8 = fma(r1, r1, r11)
			r11 = rsq(r8)
			K[10] = (0.0 - r14)
			r8 = (0.0 - r16)
			K[11] = fma(r14, r6, r8)
			r8 = (0.0 - r6)
			K[12] = fma(r14, r16, r8)
			K[23] = (r1 * r11)
			K[26] = (r10 * r11)
			K[25] = (r18 * r11)
			K[14] = fma(r14, r17, r12)
			K[15] = fma(r14, r12, r17)
			r14 = (0.0 - W[1][2])
			r17 = (K[23] * r14)
			r14 = (0.0 - W[1][3])
			r12 = (K[26] * r14)
			r14 = (0.0 - W[1][3])
			r11 = (0.0 - r17)
			r17 = fma(K[25], r14, r11)
			r11 = (0.0 - W[1][1])
			r14 = (K[25] * r11)
			r11 = (0.0 - W[1][1])
			r18 = (0.0 - r12)
			r12 = fma(K[23], r11, r18)
			r18 = (r17 * r17)
			r11 = (0.0 - W[1][2])
			r10 = (0.0 - r14)
			r14 = fma(K[26], r11, r10)
			r11 = fma(r12, r12, r18)
			r18 = fma(r14, r14, r11)
			r11 = rsq(r18)
			K[24] = (r12 * r11)
			K[29] = (r17 * r11)
			r17 = (K[25] * K[29])
			K[21] = (r14 * r11)
			r14 = (K[23] * K[24])
			r11 = (K[26] * K[21])
			r12 = (0.0 - r14)
			K[17] = fma(K[25], K[21], r12)
			r12 = (0.0 - r11)
			K[27] = fma(K[23], K[29], r12)
			r12 = (0.0 - r17)
			K[13] = fma(K[26], K[24], r12)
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
			r6 = (K[19] * r5)
			r5 = (K[16] * r7)
			r7 = (K[28] * r8)
			r8 = (r6 * K[20])
			r9 = (r6 * K[10])
			r10 = (r6 * K[18])
			r6 = fma(r7, K[11], r8)
			r8 = fma(r7, K[7], r9)
			r9 = fma(K[30], r5, r8)
			r8 = fma(r7, K[14], r10)
			r7 = fma(K[15], r5, r6)
			r6 = fma(K[12], r5, r8)
			r8 = (K[29] * r9)
			r5 = (K[21] * r9)
			r10 = (K[24] * r9)
			r9 = fma(K[17], r6, r8)
			r8 = fma(K[27], r6, r10)
			r10 = fma(K[13], r6, r5)
			r5 = fma(K[26], r7, r9)
			r9 = fma(K[25], r7, r8)
			r8 = fma(K[23], r7, r10)
			r7 = (0.0 + r5)
			r5 = (0.0 + r9)
			r9 = (K[8] + r7)
			r7 = (K[9] + r5)
			r5 = (r9 * W[0][1])
			r10 = (0.0 + r8)
			r8 = fma(r7, W[0][2], r5)
			r5 = (K[22] + r10)
			r10 = (r9 * W[1][1])
			r6 = (r9 * W[2][1])
			r11 = fma(r7, W[1][2], r10)
			r10 = fma(r5, W[0][3], r8)
			r8 = fma(r7, W[2][2], r6)
			r6 = fma(r5, W[1][3], r11)
			r11 = (r10 + W[0][4])
			r10 = (r9 * W[3][1])
			r12 = fma(r5, W[2][3], r8)
			r8 = (r6 + W[1][4])
			r6 = (r11 * W[7][1])
			r13 = fma(r7, W[3][2], r10)
			r10 = (r12 + W[2][4])
			r12 = (r11 * W[6][1])
			r11 = fma(r8, W[7][2], r6)
			r6 = fma(r5, W[3][3], r13)
			r13 = (r10 + 0.10000000149011612)
			r10 = (r9 * W[9][1])
			r14 = fma(r8, W[6][2], r12)
			r8 = (r6 + W[3][4])
			r6 = fma(r13, W[7][3], r11)
			r11 = (r9 * W[8][1])
			r12 = (r9 * W[11][1])
			r9 = fma(r7, W[9][2], r10)
			r10 = fma(r8, W[7][4], r6)
			r6 = fma(r13, W[6][3], r14)
			r13 = (1.0 / r10)
			r10 = fma(r7, W[8][2], r11)
			r11 = fma(r7, W[11][2], r12)
			r7 = fma(r5, W[9][3], r9)
			r9 = fma(r8, W[6][4], r6)
			r8 = fma(r5, W[8][3], r10)
			r10 = fma(r5, W[11][3], r11)
			r5 = (r7 + W[9][4])
			r7 = (r9 * r13)
			r9 = (r8 + W[8][4])
			r8 = (r10 + W[11][4])
			r10 = (r7 * r8)
			r2 = r9
			r3 = r5
			r1 = r10
			r4 = r8
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

