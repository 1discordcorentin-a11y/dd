-- oink.industries
-- lua source: lua/zarev/vp/za0076/ew0076_charge__niji.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22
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
			r3 = A.RandomAttr[3]
			r4 = A.RandomAttr[1]
			r5 = A.ScaleAttr[1]
			r6 = A.ScaleAttr[2]
			r7 = A.ScaleAttr[3]
			r8 = (r2 + r3)
			r9 = (r4 + r2)
			r10 = (r2 * 2.0)
			r11 = (r4 + r3)
			r12 = floor(r10)
			r10 = fma(r9, 0.5, (-0.5))
			r9 = fma(r8, 0.5, (-0.5))
			r8 = fma(r11, 0.5, (-0.5))
			r11 = (r6 * 1)
			r6 = (r3 * 2.0)
			r13 = (r7 * 1)
			r7 = floor(r6)
			r6 = mn(0.0, r4)
			r14 = (r4 * 2.0)
			K[18] = (r11 * D[3][3])
			r11 = floor(r14)
			r14 = (r6 + (-0.0))
			r6 = clamp(r14, 0.0, 1.0)
			r14 = (r12 < 0.0)
			r15 = (r14 and 1.0 or 0.0)
			K[25] = (r13 * D[3][4])
			r13 = (r12 > 0.0)
			r12 = (r13 and 1.0 or 0.0)
			r13 = (r8 * 0)
			r8 = (r6 + r5)
			r6 = (0.0 - r15)
			r15 = (r6 + r12)
			r6 = (r7 < 0.0)
			r12 = (r6 and 1.0 or 0.0)
			r6 = (r7 > 0.0)
			r7 = (r6 and 1.0 or 0.0)
			r6 = (r10 * 0)
			r10 = (r9 * 0)
			r9 = (r11 < 0.0)
			r5 = (r9 and 1.0 or 0.0)
			r9 = (r11 > 0.0)
			r11 = (r9 and 1.0 or 0.0)
			r9 = (r8 * 1)
			r8 = (0.0 - r12)
			r12 = (r8 + r7)
			r7 = (0.0 - r5)
			r5 = (r7 + r11)
			r11 = (r15 * 0)
			r15 = fma(r13, 2.0, 0)
			r13 = A.InitRotateAttr[1]
			r7 = A.InitRotateAttr[2]
			r8 = A.InitRotateAttr[3]
			r14 = fma(r6, 2.0, 0)
			r6 = fma(r10, 2.0, 0)
			K[21] = (r9 * D[3][2])
			r9 = (r12 * 0)
			r12 = (r5 * 0)
			r5 = (r14 * r11)
			r10 = A.ScaleAttr[4]
			r16 = fma(r5, (-2.0), r14)
			r5 = (r11 * r13)
			r11 = (r6 * r9)
			r14 = (r15 * r12)
			r17 = fma(r5, (-2.0), r13)
			r5 = (r9 * r7)
			r9 = fma(r11, (-2.0), r6)
			r6 = (r1 + D[2][4])
			r11 = fma(r14, (-2.0), r15)
			r14 = A.LocalVecAttr[1]
			r15 = A.LocalVecAttr[2]
			r13 = A.LocalVecAttr[3]
			r18 = (r12 * r8)
			r12 = A.LocalPosAttr[1]
			r19 = A.LocalPosAttr[2]
			r20 = A.LocalPosAttr[3]
			r21 = fma(r5, (-2.0), r7)
			r7 = (r6 * r6)
			r5 = fma(r18, (-2.0), r8)
			r8 = (r7 * 0)
			r7 = (r3 + (-0.5))
			r3 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = (r8 * 0.5)
			r18 = (r2 * 0)
			r2 = (r8 * 0.5)
			r22 = (r2 * (-1))
			r2 = (r8 * 0.5)
			r8 = (r2 * 0)
			r2 = fma(r7, 0, r5)
			r5 = fma(r3, 0, r17)
			r17 = fma(r4, 0, r21)
			r21 = fma(r6, r15, r22)
			r15 = fma(r6, r14, r18)
			r14 = fma(r6, r13, r8)
			r13 = fma(r21, r10, r19)
			r21 = fma(r9, r1, r17)
			r17 = fma(r15, r10, r12)
			r15 = fma(r11, r1, r2)
			r11 = fma(r16, r1, r5)
			r5 = fma(r14, r10, r20)
			r14 = (r17 * D[6][1])
			r20 = cos(r15)
			r10 = (r17 * D[4][1])
			r16 = sin(r11)
			r1 = cos(r11)
			r11 = (r17 * D[5][1])
			r17 = cos(r21)
			r2 = sin(r21)
			r21 = fma(r13, D[6][2], r14)
			r14 = fma(r13, D[4][2], r10)
			r10 = sin(r15)
			r15 = fma(r13, D[5][2], r11)
			K[26] = (r20 * r16)
			K[24] = (r20 * r1)
			r13 = (r16 * r17)
			r11 = (r1 * r17)
			K[8] = (r20 * r17)
			r17 = (r16 * r2)
			r16 = (r1 * r2)
			K[10] = (r20 * r2)
			r2 = fma(r5, D[5][3], r15)
			r15 = fma(r5, D[6][3], r21)
			r21 = fma(r5, D[4][3], r14)
			r14 = (0.0 - r16)
			K[13] = fma(r10, r13, r14)
			K[30] = fma(r10, r11, r17)
			K[29] = (0.0 - r10)
			r14 = (0.0 - r13)
			K[22] = fma(r10, r16, r14)
			K[23] = fma(r10, r17, r11)
			K[7] = (r21 + D[4][4])
			K[9] = (r2 + D[5][4])
			r2 = (0.0 - K[7])
			r21 = (r2 + W[17][1])
			K[11] = (r15 + D[6][4])
			r15 = (0.0 - K[9])
			r2 = (r15 + W[17][2])
			r15 = (r21 * r21)
			r17 = (0.0 - K[11])
			r10 = (r17 + W[17][3])
			r17 = fma(r2, r2, r15)
			r15 = fma(r10, r10, r17)
			r17 = rsq(r15)
			K[15] = (r10 * r17)
			K[14] = (r21 * r17)
			K[17] = (r2 * r17)
			r17 = (0.0 - W[1][2])
			r2 = (K[15] * r17)
			r17 = (0.0 - W[1][3])
			r21 = (K[14] * r17)
			r17 = (0.0 - W[1][3])
			r10 = (0.0 - r2)
			r2 = fma(K[17], r17, r10)
			r17 = (0.0 - W[1][1])
			r10 = (K[17] * r17)
			r17 = (0.0 - W[1][1])
			r15 = (0.0 - r21)
			r21 = fma(K[15], r17, r15)
			r15 = (r2 * r2)
			r17 = (0.0 - W[1][2])
			r11 = (0.0 - r10)
			r10 = fma(K[14], r17, r11)
			r11 = fma(r21, r21, r15)
			r15 = fma(r10, r10, r11)
			r11 = rsq(r15)
			K[19] = (r21 * r11)
			K[16] = (r10 * r11)
			K[20] = (r2 * r11)
			r11 = (K[15] * K[19])
			r2 = (K[14] * K[16])
			r10 = (0.0 - r11)
			K[27] = fma(K[17], K[16], r10)
			r10 = (0.0 - r2)
			K[28] = fma(K[15], K[20], r10)
			r10 = (K[17] * K[20])
			r2 = (0.0 - r10)
			K[12] = fma(K[14], K[19], r2)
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
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[18] * r5)
			r5 = (K[25] * r7)
			r7 = (K[21] * r8)
			r8 = (r6 * K[29])
			r9 = (r6 * K[24])
			r10 = (r6 * K[26])
			r6 = fma(r7, K[8], r8)
			r8 = fma(r7, K[30], r9)
			r9 = fma(r7, K[13], r10)
			r7 = fma(K[22], r5, r8)
			r8 = fma(K[10], r5, r6)
			r6 = fma(K[23], r5, r9)
			r5 = (K[20] * r8)
			r9 = (K[19] * r8)
			r10 = fma(K[27], r7, r5)
			r5 = fma(K[28], r7, r9)
			r9 = (K[16] * r8)
			r8 = fma(K[14], r6, r10)
			r10 = fma(K[17], r6, r5)
			r5 = fma(K[12], r7, r9)
			r9 = (0.0 + r8)
			r8 = (0.0 + r10)
			r10 = fma(K[15], r6, r5)
			r6 = (K[7] + r9)
			r9 = (K[9] + r8)
			r8 = (0.0 + r10)
			r10 = (r6 * W[0][1])
			r5 = (K[11] + r8)
			r8 = (r6 * W[1][1])
			r7 = (r6 * W[2][1])
			r11 = fma(r9, W[0][2], r10)
			r10 = fma(r9, W[1][2], r8)
			r8 = fma(r9, W[2][2], r7)
			r7 = fma(r5, W[0][3], r11)
			r11 = (r6 * W[3][1])
			r12 = fma(r5, W[1][3], r10)
			r10 = fma(r5, W[2][3], r8)
			r8 = (r7 + W[0][4])
			r7 = fma(r9, W[3][2], r11)
			r11 = (r12 + W[1][4])
			r12 = (r10 + W[2][4])
			r10 = (r8 * W[7][1])
			r13 = (r8 * W[6][1])
			r8 = fma(r5, W[3][3], r7)
			r7 = (r12 + 0)
			r12 = fma(r11, W[7][2], r10)
			r10 = (r8 + W[3][4])
			r8 = fma(r11, W[6][2], r13)
			r11 = fma(r7, W[7][3], r12)
			r12 = fma(r10, W[7][4], r11)
			r11 = fma(r7, W[6][3], r8)
			r8 = (1.0 / r12)
			r12 = fma(r10, W[6][4], r11)
			r10 = (r6 * W[9][1])
			r11 = (r12 * r8)
			r8 = (r6 * W[8][1])
			r12 = fma(r9, W[9][2], r10)
			r10 = (r6 * W[11][1])
			r6 = fma(r9, W[8][2], r8)
			r8 = fma(r5, W[9][3], r12)
			r12 = fma(r9, W[11][2], r10)
			r10 = fma(r5, W[8][3], r6)
			r6 = (r8 + W[9][4])
			r8 = fma(r5, W[11][3], r12)
			r5 = (r10 + W[8][4])
			r10 = (r8 + W[11][4])
			r8 = (r11 * r10)
			r2 = r5
			r4 = r6
			r1 = r8
			r3 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

