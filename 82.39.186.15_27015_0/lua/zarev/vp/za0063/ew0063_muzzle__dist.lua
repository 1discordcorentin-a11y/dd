-- oink.industries
-- lua source: lua/zarev/vp/za0063/ew0063_muzzle__dist.lua
local H = ...
local clamp = H.clamp
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r4 = (r5 + (-0.0))
			r5 = clamp(r4, 0.0, 1.0)
			r4 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.ScaleAttr[4]
			r2 = (r1 + D[2][4])
			r1 = A.LocalVecAttr[1]
			r6 = A.LocalVecAttr[2]
			r7 = A.LocalVecAttr[3]
			r8 = A.LocalPosAttr[1]
			r9 = A.LocalPosAttr[2]
			r10 = A.LocalPosAttr[3]
			r11 = (r2 * r2)
			r12 = (r11 * 0)
			r11 = (r12 * 0.5)
			r13 = (r11 * 0)
			r11 = (r12 * 0.5)
			r14 = (r11 * (-1))
			r11 = (r12 * 0.5)
			r12 = (r11 * 0)
			r11 = fma(r2, r1, r13)
			r13 = fma(r2, r6, r14)
			r6 = (r3 >= 0)
			r14 = (r6 and 1.0 or 0.0)
			r6 = (r3 + 0)
			r1 = (r3 >= 1)
			r3 = (r1 and 1.0 or 0.0)
			r1 = fma(r11, r5, r8)
			r8 = fma(r2, r7, r12)
			r7 = fma(r13, r5, r9)
			r9 = (r1 * D[4][1])
			r13 = fma(r8, r5, r10)
			r8 = (r1 * D[5][1])
			r5 = (r1 * D[6][1])
			r1 = fma(r14, (-2.0799999237060547), 2.0799999237060547)
			r10 = fma(r7, D[4][2], r9)
			r9 = fma(r14, (-2.0799999237060547), 2.0799999237060547)
			r2 = fma(r7, D[5][2], r8)
			r8 = fma(r7, D[6][2], r5)
			r5 = fma(r13, D[4][3], r10)
			r10 = fma(r13, D[5][3], r2)
			r2 = fma(r13, D[6][3], r8)
			K[12] = (r5 + D[4][4])
			K[14] = (r10 + D[5][4])
			K[10] = (r2 + D[6][4])
			r2 = (0.0 - K[12])
			r10 = (r2 + W[17][1])
			r2 = (0.0 - K[14])
			r5 = (r2 + W[17][2])
			r2 = (0.0 - K[10])
			r13 = (r2 + W[17][3])
			r2 = (r10 * r10)
			r8 = fma(r5, r5, r2)
			r2 = fma(r13, r13, r8)
			r8 = rsq(r2)
			K[13] = (r13 * r8)
			K[18] = (r10 * r8)
			K[17] = (r5 * r8)
			r8 = A.ScaleAttr[2]
			r5 = (0.0 - W[1][2])
			r10 = (K[13] * r5)
			r5 = (0.0 - W[1][3])
			r13 = (K[18] * r5)
			r5 = (0.0 - W[1][1])
			r2 = (K[17] * r5)
			r5 = (0.0 - r3)
			r7 = fma(r14, r5, r14)
			r5 = fma(r6, 7.9200000762939453, 2.0799999237060547)
			r12 = fma(r6, 7.9200000762939453, 2.0799999237060547)
			r11 = (0.0 - W[1][3])
			r15 = (0.0 - r10)
			r10 = fma(K[17], r11, r15)
			r11 = (0.0 - W[1][1])
			r15 = (0.0 - r13)
			r13 = fma(K[13], r11, r15)
			r15 = (0.0 - W[1][2])
			r11 = (0.0 - r2)
			r2 = fma(K[18], r15, r11)
			r11 = A.ScaleAttr[3]
			r15 = fma(r14, (-2.0799999237060547), 2.0799999237060547)
			r14 = fma(r5, r7, r1)
			r5 = fma(r6, 7.9200000762939453, 2.0799999237060547)
			r6 = (r10 * r10)
			r1 = fma(r12, r7, r9)
			r9 = fma(r3, 10, r14)
			r14 = fma(r5, r7, r15)
			r5 = fma(r13, r13, r6)
			r6 = (r4 * r9)
			r9 = fma(r3, 10, r1)
			r1 = fma(r2, r2, r5)
			r5 = fma(r3, 10, r14)
			r3 = rsq(r1)
			K[16] = (r6 * D[3][2])
			r6 = (r9 * r8)
			r8 = (r5 * r11)
			K[8] = (r6 * D[3][3])
			K[21] = (r8 * D[3][4])
			K[11] = (r13 * r3)
			K[9] = (r2 * r3)
			K[15] = (r10 * r3)
			r10 = (K[13] * K[11])
			r3 = (K[18] * K[9])
			r2 = (K[17] * K[15])
			r13 = (0.0 - r10)
			K[19] = fma(K[17], K[9], r13)
			r13 = (0.0 - r3)
			K[7] = fma(K[13], K[15], r13)
			r13 = (0.0 - r2)
			K[20] = fma(K[18], K[11], r13)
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
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[16] * r8)
			r8 = (K[8] * r5)
			r5 = (K[21] * r7)
			r7 = (K[15] * r6)
			r9 = (K[11] * r6)
			r10 = (K[9] * r6)
			r6 = fma(K[19], r8, r7)
			r7 = fma(K[7], r8, r9)
			r9 = fma(K[20], r8, r10)
			r10 = fma(K[18], r5, r6)
			r6 = fma(K[17], r5, r7)
			r7 = fma(K[13], r5, r9)
			r5 = (0.0 + r10)
			r10 = (0.0 + r6)
			r6 = (K[12] + r5)
			r5 = (0.0 + r7)
			r7 = (K[14] + r10)
			r10 = (K[10] + r5)
			r5 = (r6 * W[10][1])
			r9 = fma(r7, W[10][2], r5)
			r5 = (r6 * W[9][1])
			r8 = (r6 * W[8][1])
			r11 = fma(r7, W[9][2], r5)
			r5 = fma(r10, W[10][3], r9)
			r9 = fma(r7, W[8][2], r8)
			r8 = fma(r10, W[9][3], r11)
			r11 = fma(r10, W[8][3], r9)
			r9 = (r6 * W[11][1])
			r6 = (r8 + W[9][4])
			r8 = (r11 + W[8][4])
			r11 = (r5 + W[10][4])
			r5 = fma(r7, W[11][2], r9)
			r7 = fma(r10, W[11][3], r5)
			r10 = (r7 + W[11][4])
			r2 = r8
			r4 = r6
			r1 = r11
			r3 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

