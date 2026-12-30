-- oink.industries
-- lua source: lua/zarev/vp/za0247/ew0247_bullet__soto_copy1.lua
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
			r2 = A.RandomAttr[1]
			r3 = A.RandomAttr[2]
			r4 = A.RandomAttr[3]
			r5 = (r2 + r3)
			r6 = (r2 + r4)
			r7 = fma(r5, 0.5, (-0.5))
			r5 = A.ScaleAttr[1]
			r8 = A.ScaleAttr[2]
			r9 = A.ScaleAttr[3]
			r10 = (r3 + r4)
			r11 = fma(r10, 0.5, (-0.5))
			r10 = fma(r6, 0.5, (-0.5))
			r6 = (r2 * 2.0)
			r12 = floor(r6)
			r6 = (r7 * 0)
			r7 = (r4 * 2.0)
			r13 = floor(r7)
			r7 = (r3 * 2.0)
			r14 = floor(r7)
			r7 = mn(0.0, r2)
			r15 = (r8 * 1)
			r8 = (r9 * 1)
			r9 = (r10 * 0)
			r10 = (r7 + (-0.0))
			r7 = clamp(r10, 0.0, 1.0)
			r10 = (r11 * 0)
			r11 = (r14 < 0.0)
			r16 = (r11 and 1.0 or 0.0)
			r11 = (r14 > 0.0)
			r14 = (r11 and 1.0 or 0.0)
			K[21] = (r15 * D[3][3])
			r15 = (r13 < 0.0)
			r11 = (r15 and 1.0 or 0.0)
			r15 = (r7 + r5)
			r7 = (r13 > 0.0)
			r13 = (r7 and 1.0 or 0.0)
			K[9] = (r8 * D[3][4])
			r8 = (r12 < 0.0)
			r7 = (r8 and 1.0 or 0.0)
			r8 = (0.0 - r16)
			r16 = (r8 + r14)
			r8 = (r12 > 0.0)
			r12 = (r8 and 1.0 or 0.0)
			r8 = (0.0 - r7)
			r7 = (r8 + r12)
			r8 = (r15 * 1)
			r15 = fma(r10, 2.0, 0)
			r10 = fma(r6, 2.0, 0)
			r6 = fma(r9, 2.0, 0)
			r9 = (r16 * 0)
			r16 = (0.0 - r11)
			r11 = (r16 + r13)
			r13 = A.InitRotateAttr[1]
			r16 = A.InitRotateAttr[2]
			r12 = A.InitRotateAttr[3]
			r14 = (r7 * 0)
			r7 = (r1 + D[2][4])
			r5 = (r11 * 0)
			r11 = (r10 * r9)
			r17 = (r6 * r14)
			r18 = A.ScaleAttr[4]
			r19 = (r15 * r5)
			r20 = fma(r11, (-2.0), r10)
			r11 = fma(r17, (-2.0), r6)
			K[28] = (r8 * D[3][2])
			r8 = fma(r19, (-2.0), r15)
			r19 = (r7 * r7)
			r15 = (r5 * r16)
			r5 = fma(r15, (-2.0), r16)
			r15 = (r19 * 0)
			r19 = A.LocalVecAttr[1]
			r16 = A.LocalVecAttr[2]
			r17 = A.LocalVecAttr[3]
			r6 = (r9 * r13)
			r9 = fma(r6, (-2.0), r13)
			r13 = (r14 * r12)
			r14 = fma(r13, (-2.0), r12)
			r12 = (r15 * 0.5)
			r13 = (r12 * 0)
			r12 = (r15 * 0.5)
			r6 = (r12 * (-1))
			r12 = (r15 * 0.5)
			r15 = (r12 * 0)
			r12 = (r2 + (-0.5))
			r2 = A.LocalPosAttr[1]
			r10 = A.LocalPosAttr[2]
			r21 = A.LocalPosAttr[3]
			r22 = (r4 + (-0.5))
			r4 = (r3 + (-0.5))
			r3 = fma(r12, 0, r9)
			r12 = fma(r22, 0, r14)
			r22 = fma(r7, r19, r13)
			r19 = fma(r4, 0, r5)
			r5 = fma(r7, r16, r6)
			r6 = fma(r20, r1, r3)
			r20 = fma(r7, r17, r15)
			r15 = fma(r11, r1, r12)
			r11 = fma(r8, r1, r19)
			r1 = fma(r22, r18, r2)
			r2 = fma(r5, r18, r10)
			r5 = fma(r20, r18, r21)
			r20 = (r1 * D[6][1])
			r21 = cos(r11)
			r18 = (r1 * D[5][1])
			r10 = (r1 * D[4][1])
			r1 = cos(r6)
			r22 = sin(r11)
			r11 = sin(r6)
			r6 = fma(r2, D[6][2], r20)
			r20 = cos(r15)
			r8 = fma(r2, D[5][2], r18)
			K[29] = sin(r15)
			r15 = fma(r2, D[4][2], r10)
			r10 = fma(r5, D[5][3], r8)
			r8 = fma(r5, D[4][3], r15)
			r15 = (r21 * r1)
			r2 = (r22 * r11)
			r18 = (r22 * r1)
			K[26] = (r20 * r11)
			r19 = (r21 * r11)
			K[27] = (r20 * r1)
			K[25] = (r20 * r21)
			K[30] = (r20 * r22)
			r20 = fma(r5, D[6][3], r6)
			K[8] = fma(K[29], r15, r2)
			K[7] = fma(K[29], r2, r15)
			K[10] = (r8 + D[4][4])
			r8 = (0.0 - r19)
			K[12] = fma(K[29], r18, r8)
			r8 = (0.0 - r18)
			K[13] = fma(K[29], r19, r8)
			K[16] = (r10 + D[5][4])
			r10 = (0.0 - K[10])
			r8 = (r10 + W[17][1])
			K[19] = (r20 + D[6][4])
			r20 = (0.0 - K[16])
			r10 = (r20 + W[17][2])
			r20 = (r8 * r8)
			r19 = (0.0 - K[19])
			r18 = (r19 + W[17][3])
			r19 = fma(r10, r10, r20)
			r20 = fma(r18, r18, r19)
			r19 = rsq(r20)
			K[11] = (r18 * r19)
			K[20] = (r8 * r19)
			K[14] = (r10 * r19)
			r19 = (0.0 - W[1][2])
			r10 = (K[11] * r19)
			r19 = (0.0 - W[1][3])
			r8 = (K[20] * r19)
			r19 = (0.0 - W[1][3])
			r18 = (0.0 - r10)
			r10 = fma(K[14], r19, r18)
			r19 = (0.0 - W[1][1])
			r18 = (K[14] * r19)
			r19 = (0.0 - W[1][1])
			r20 = (0.0 - r8)
			r8 = fma(K[11], r19, r20)
			r20 = (r10 * r10)
			r19 = (0.0 - W[1][2])
			r15 = (0.0 - r18)
			r18 = fma(K[20], r19, r15)
			r15 = fma(r8, r8, r20)
			r20 = fma(r18, r18, r15)
			r15 = rsq(r20)
			K[24] = (r18 * r15)
			K[23] = (r8 * r15)
			K[22] = (r10 * r15)
			r15 = (K[20] * K[24])
			r10 = (K[11] * K[23])
			r8 = (K[14] * K[22])
			r18 = (0.0 - r15)
			K[18] = fma(K[11], K[22], r18)
			r18 = (0.0 - r10)
			K[17] = fma(K[14], K[24], r18)
			r18 = (0.0 - r8)
			K[15] = fma(K[20], K[23], r18)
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
			r6 = (K[21] * r5)
			r5 = (K[9] * r7)
			r7 = (K[28] * r8)
			r8 = (0.0 - r6)
			r9 = (K[29] * r8)
			r8 = (K[27] * r6)
			r10 = (K[26] * r6)
			r6 = fma(K[25], r7, r9)
			r9 = fma(K[13], r7, r10)
			r10 = fma(K[8], r7, r8)
			r7 = fma(K[30], r5, r6)
			r6 = fma(K[12], r5, r10)
			r10 = fma(K[7], r5, r9)
			r9 = (K[24] * r7)
			r5 = (K[23] * r7)
			r8 = (K[22] * r7)
			r7 = fma(K[18], r6, r5)
			r5 = fma(K[15], r6, r9)
			r9 = fma(K[17], r6, r8)
			r8 = fma(K[20], r10, r9)
			r9 = fma(K[14], r10, r7)
			r7 = (0.0 + r8)
			r8 = fma(K[11], r10, r5)
			r5 = (0.0 + r9)
			r9 = (K[10] + r7)
			r7 = (K[16] + r5)
			r5 = (0.0 + r8)
			r8 = (r9 * W[0][1])
			r10 = (r9 * W[1][1])
			r6 = (K[19] + r5)
			r5 = fma(r7, W[0][2], r8)
			r8 = (r9 * W[2][1])
			r11 = fma(r7, W[1][2], r10)
			r10 = fma(r6, W[0][3], r5)
			r5 = fma(r7, W[2][2], r8)
			r8 = fma(r6, W[1][3], r11)
			r11 = (r10 + W[0][4])
			r10 = fma(r6, W[2][3], r5)
			r5 = (r8 + W[1][4])
			r8 = (r10 + W[2][4])
			r10 = (r9 * W[3][1])
			r12 = (r9 * W[9][1])
			r13 = fma(r7, W[3][2], r10)
			r10 = fma(r7, W[9][2], r12)
			r12 = (r9 * W[11][1])
			r14 = (r9 * W[8][1])
			r9 = fma(r6, W[3][3], r13)
			r13 = fma(r6, W[9][3], r10)
			r10 = (r11 * W[6][1])
			r15 = fma(r7, W[11][2], r12)
			r12 = fma(r7, W[8][2], r14)
			r7 = (r11 * W[7][1])
			r11 = fma(r5, W[6][2], r10)
			r10 = fma(r6, W[11][3], r15)
			r15 = fma(r6, W[8][3], r12)
			r6 = fma(r5, W[7][2], r7)
			r5 = (r8 + 0.05000000074505806)
			r8 = (r9 + W[3][4])
			r9 = fma(r5, W[7][3], r6)
			r6 = fma(r8, W[7][4], r9)
			r9 = fma(r5, W[6][3], r11)
			r11 = (1.0 / r6)
			r6 = fma(r8, W[6][4], r9)
			r8 = (r6 * r11)
			r6 = (r10 + W[11][4])
			r10 = (r13 + W[9][4])
			r13 = (r15 + W[8][4])
			r15 = (r8 * r6)
			r2 = r13
			r3 = r10
			r1 = r15
			r4 = r6
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

