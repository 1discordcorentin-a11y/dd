-- oink.industries
-- lua source: lua/zarev/vp/za0247/ew0247_bullet__main.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19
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
			r8 = (r2 + r3)
			r9 = (r3 + r4)
			r10 = (r3 * 2.0)
			r11 = floor(r10)
			r10 = (r2 + r4)
			r12 = (r6 * 1)
			r6 = mn(0.0, r2)
			r13 = (r4 * 2.0)
			r14 = floor(r13)
			r13 = (r2 * 2.0)
			r15 = fma(r8, 0.5, (-0.5))
			r8 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = floor(r13)
			r13 = (r7 * 1)
			K[8] = (r12 * D[3][3])
			r12 = (r6 + (-0.0))
			r6 = clamp(r12, 0.0, 1.0)
			r12 = (r11 < 0.0)
			r7 = (r12 and 1.0 or 0.0)
			r12 = (r15 * 0)
			r15 = (r11 > 0.0)
			r11 = (r15 and 1.0 or 0.0)
			r15 = (r6 + r5)
			r6 = (0.0 - r7)
			r7 = (r6 + r11)
			K[29] = (r13 * D[3][4])
			r13 = (r8 * 0)
			r8 = (r10 < 0.0)
			r6 = (r8 and 1.0 or 0.0)
			r8 = (r9 * 0)
			r9 = fma(r12, 2.0, 0)
			r12 = (r10 > 0.0)
			r10 = (r12 and 1.0 or 0.0)
			r12 = (0.0 - r6)
			r6 = (r12 + r10)
			r12 = (r14 < 0.0)
			r10 = (r12 and 1.0 or 0.0)
			r12 = fma(r13, 2.0, 0)
			r13 = (r14 > 0.0)
			r14 = (r13 and 1.0 or 0.0)
			r13 = fma(r8, 2.0, 0)
			r8 = (0.0 - r10)
			r10 = (r8 + r14)
			r8 = (r10 * 0)
			r10 = (r7 * 0)
			r7 = (r15 * 1)
			r15 = A.InitRotateAttr[1]
			r14 = A.InitRotateAttr[2]
			r11 = A.InitRotateAttr[3]
			K[20] = (r7 * D[3][2])
			r7 = (r6 * 0)
			r6 = (r12 * r8)
			r5 = (r1 + D[2][4])
			r16 = (r7 * r11)
			r17 = (r8 * r14)
			r8 = (r9 * r10)
			r18 = (r13 * r7)
			r7 = (r10 * r15)
			r10 = fma(r8, (-2.0), r9)
			r8 = fma(r6, (-2.0), r12)
			r12 = fma(r18, (-2.0), r13)
			r13 = fma(r7, (-2.0), r15)
			r7 = A.LocalVecAttr[1]
			r15 = A.LocalVecAttr[2]
			r18 = A.LocalVecAttr[3]
			r6 = (r5 * r5)
			r9 = fma(r16, (-2.0), r11)
			r11 = fma(r17, (-2.0), r14)
			r14 = (r6 * 0)
			r6 = (r14 * 0.5)
			r17 = (r6 * 0)
			r6 = (r14 * 0.5)
			r16 = (r6 * (-1))
			r6 = (r14 * 0.5)
			r14 = (r6 * 0)
			r6 = (r2 + (-0.5))
			r2 = (r3 + (-0.5))
			r3 = (r4 + (-0.5))
			r4 = fma(r6, 0, r13)
			r13 = fma(r2, 0, r11)
			r2 = fma(r3, 0, r9)
			r3 = A.LocalPosAttr[1]
			r9 = A.LocalPosAttr[2]
			r11 = A.LocalPosAttr[3]
			r6 = A.ScaleAttr[4]
			r19 = fma(r5, r7, r17)
			r17 = fma(r5, r18, r14)
			r14 = fma(r12, r1, r2)
			r12 = fma(r5, r15, r16)
			r5 = fma(r10, r1, r4)
			r4 = fma(r8, r1, r13)
			r13 = fma(r19, r6, r3)
			r3 = fma(r12, r6, r9)
			r12 = fma(r17, r6, r11)
			r11 = (r13 * D[4][1])
			r6 = (r13 * D[6][1])
			r17 = cos(r14)
			r9 = sin(r14)
			r14 = cos(r5)
			r19 = (r13 * D[5][1])
			r13 = sin(r4)
			r1 = fma(r3, D[6][2], r6)
			r6 = cos(r4)
			r4 = sin(r5)
			r5 = fma(r3, D[4][2], r11)
			r11 = fma(r3, D[5][2], r19)
			r19 = fma(r12, D[4][3], r5)
			K[11] = (r17 * r14)
			r5 = (r14 * r13)
			r3 = (r14 * r6)
			r14 = (r4 * r6)
			r8 = fma(r12, D[5][3], r11)
			K[13] = (r19 + D[4][4])
			K[17] = (r17 * r4)
			K[16] = (r17 * r6)
			r6 = (r4 * r13)
			r4 = fma(r12, D[6][3], r1)
			r12 = (0.0 - r5)
			K[30] = fma(r9, r14, r12)
			r12 = (0.0 - r14)
			K[23] = fma(r9, r5, r12)
			K[22] = (r8 + D[5][4])
			r8 = (0.0 - K[13])
			r12 = (r8 + W[17][1])
			K[26] = fma(r9, r3, r6)
			K[25] = fma(r9, r6, r3)
			K[7] = (0.0 - r9)
			K[9] = (r4 + D[6][4])
			r4 = (0.0 - K[22])
			r9 = (r4 + W[17][2])
			r4 = (r12 * r12)
			K[19] = (r17 * r13)
			r17 = (0.0 - K[9])
			r13 = (r17 + W[17][3])
			r17 = fma(r9, r9, r4)
			r4 = fma(r13, r13, r17)
			r17 = rsq(r4)
			K[28] = (r13 * r17)
			K[10] = (r12 * r17)
			K[12] = (r9 * r17)
			r17 = (0.0 - W[1][2])
			r9 = (K[28] * r17)
			r17 = (0.0 - W[1][3])
			r12 = (K[10] * r17)
			r17 = (0.0 - W[1][3])
			r13 = (0.0 - r9)
			r9 = fma(K[12], r17, r13)
			r13 = (0.0 - W[1][1])
			r17 = (0.0 - r12)
			r12 = fma(K[28], r13, r17)
			r17 = (0.0 - W[1][1])
			r13 = (K[12] * r17)
			r17 = (r9 * r9)
			r4 = (0.0 - W[1][2])
			r6 = (0.0 - r13)
			r13 = fma(K[10], r4, r6)
			r6 = fma(r12, r12, r17)
			r17 = fma(r13, r13, r6)
			r6 = rsq(r17)
			K[14] = (r12 * r6)
			K[27] = (r13 * r6)
			K[15] = (r9 * r6)
			r6 = (K[28] * K[14])
			r9 = (K[10] * K[27])
			r13 = (0.0 - r6)
			K[18] = fma(K[12], K[27], r13)
			r13 = (K[12] * K[15])
			r6 = (0.0 - r9)
			K[21] = fma(K[28], K[15], r6)
			r6 = (0.0 - r13)
			K[24] = fma(K[10], K[14], r6)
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
			r6 = (K[8] * r5)
			r5 = (K[29] * r7)
			r7 = (K[20] * r8)
			r8 = (r6 * K[7])
			r9 = (r6 * K[11])
			r10 = (r6 * K[17])
			r6 = fma(r7, K[16], r8)
			r8 = fma(r7, K[26], r9)
			r9 = fma(r7, K[30], r10)
			r10 = fma(K[19], r5, r6)
			r6 = fma(K[25], r5, r9)
			r9 = fma(K[23], r5, r8)
			r8 = (K[27] * r10)
			r5 = (K[14] * r10)
			r7 = (K[15] * r10)
			r10 = fma(K[18], r9, r7)
			r7 = fma(K[21], r9, r5)
			r5 = fma(K[10], r6, r10)
			r10 = fma(K[24], r9, r8)
			r8 = fma(K[12], r6, r7)
			r7 = (0.0 + r5)
			r5 = fma(K[28], r6, r10)
			r10 = (0.0 + r8)
			r8 = (K[13] + r7)
			r7 = (0.0 + r5)
			r5 = (K[22] + r10)
			r10 = (r8 * W[0][1])
			r6 = (K[9] + r7)
			r7 = fma(r5, W[0][2], r10)
			r10 = (r8 * W[1][1])
			r9 = (r8 * W[2][1])
			r11 = fma(r6, W[0][3], r7)
			r7 = fma(r5, W[1][2], r10)
			r10 = fma(r5, W[2][2], r9)
			r9 = (r11 + W[0][4])
			r11 = fma(r6, W[1][3], r7)
			r7 = (r8 * W[3][1])
			r12 = fma(r6, W[2][3], r10)
			r10 = (r9 * W[7][1])
			r13 = (r11 + W[1][4])
			r11 = fma(r5, W[3][2], r7)
			r7 = (r12 + W[2][4])
			r12 = fma(r13, W[7][2], r10)
			r10 = fma(r6, W[3][3], r11)
			r11 = (r7 + 0.05000000074505806)
			r7 = (r9 * W[6][1])
			r9 = (r10 + W[3][4])
			r10 = fma(r11, W[7][3], r12)
			r12 = fma(r13, W[6][2], r7)
			r13 = (r8 * W[11][1])
			r7 = fma(r9, W[7][4], r10)
			r10 = (r8 * W[8][1])
			r14 = (r8 * W[9][1])
			r8 = (1.0 / r7)
			r7 = fma(r11, W[6][3], r12)
			r11 = fma(r5, W[11][2], r13)
			r13 = fma(r5, W[8][2], r10)
			r10 = fma(r5, W[9][2], r14)
			r14 = fma(r9, W[6][4], r7)
			r7 = fma(r6, W[11][3], r11)
			r11 = fma(r6, W[8][3], r13)
			r13 = fma(r6, W[9][3], r10)
			r10 = (r14 * r8)
			r8 = (r7 + W[11][4])
			r7 = (r11 + W[8][4])
			r11 = (r13 + W[9][4])
			r13 = (r10 * r8)
			r2 = r7
			r3 = r11
			r1 = r13
			r4 = r8
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

