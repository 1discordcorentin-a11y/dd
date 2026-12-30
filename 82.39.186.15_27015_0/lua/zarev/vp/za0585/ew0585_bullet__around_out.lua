-- oink.industries
-- lua source: lua/zarev/vp/za0585/ew0585_bullet__around_out.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23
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
			r3 = A.RandomAttr[3]
			r4 = A.RandomAttr[2]
			r5 = (r1 + D[2][4])
			r6 = (r2 + r4)
			r7 = (r4 + r3)
			r8 = (r2 + r3)
			r9 = fma(r6, 0.5, (-0.5))
			r6 = fma(r7, 0.5, (-0.5))
			r7 = fma(r8, 0.5, (-0.5))
			r8 = A.ScaleAttr[1]
			r10 = A.ScaleAttr[2]
			r11 = A.ScaleAttr[3]
			r12 = (r6 * 0)
			r6 = (r7 * 0)
			r7 = (r4 * 2.0)
			r13 = floor(r7)
			r7 = fma(r12, 2.0, 0)
			r12 = (r3 * 2.0)
			r14 = floor(r12)
			r12 = mn(0.0, r2)
			r15 = fma(r6, 2.0, 0)
			r6 = (r10 * 1)
			r10 = (r13 < 0.0)
			r16 = (r10 and 1.0 or 0.0)
			r10 = (r11 * 1)
			r11 = (r13 > 0.0)
			r13 = (r11 and 1.0 or 0.0)
			r11 = (r12 + (-0.0))
			r12 = clamp(r11, 0.0, 1.0)
			r11 = (r2 * 2.0)
			r17 = (r14 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = floor(r11)
			r11 = (r14 > 0.0)
			r14 = (r11 and 1.0 or 0.0)
			r11 = (r12 + r8)
			r8 = A.InitRotateAttr[1]
			r12 = A.InitRotateAttr[2]
			r19 = A.InitRotateAttr[3]
			K[25] = (r6 * D[3][3])
			K[24] = (r10 * D[3][4])
			r10 = (0.0 - r16)
			r16 = (r10 + r13)
			r13 = (r17 < 0.0)
			r10 = (r13 and 1.0 or 0.0)
			r13 = (0.0 - r18)
			r18 = (r13 + r14)
			r13 = (r17 > 0.0)
			r17 = (r13 and 1.0 or 0.0)
			r13 = (r9 * 0)
			r9 = (0.0 - r10)
			r10 = (r9 + r17)
			r17 = (r11 * 1)
			r11 = fma(r13, 2.0, 0)
			r13 = (r16 * 0)
			r16 = (r18 * 0)
			r18 = (r10 * 0)
			r10 = A.ScaleAttr[4]
			K[27] = (r17 * D[3][2])
			r17 = (r11 * r13)
			r9 = (r7 * r16)
			r14 = (r15 * r18)
			r6 = (r13 * r8)
			r13 = fma(r17, (-2.0), r11)
			r17 = A.LocalVecAttr[1]
			r11 = A.LocalVecAttr[2]
			r20 = A.LocalVecAttr[3]
			r21 = fma(r9, (-2.0), r7)
			r9 = fma(r14, (-2.0), r15)
			r15 = fma(r6, (-2.0), r8)
			r6 = A.LocalPosAttr[1]
			r8 = A.LocalPosAttr[2]
			r14 = A.LocalPosAttr[3]
			r7 = (r5 * r5)
			r22 = (r18 * r19)
			r18 = (r7 * 0)
			r7 = (r16 * r12)
			r16 = (r18 * 0.5)
			r23 = (r16 * 0)
			r16 = fma(r7, (-2.0), r12)
			r12 = fma(r22, (-2.0), r19)
			r22 = (r18 * 0.5)
			r19 = (r22 * (-1))
			r22 = (r18 * 0.5)
			r18 = (r22 * 0)
			r22 = (r3 + (-0.5))
			r3 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r4 = fma(r22, 0, r12)
			r22 = fma(r3, 0, r15)
			r15 = fma(r2, 0, r16)
			r2 = fma(r5, r17, r23)
			r17 = fma(r5, r11, r19)
			r19 = fma(r9, r1, r4)
			r9 = fma(r13, r1, r22)
			r22 = fma(r21, r1, r15)
			r21 = fma(r5, r20, r18)
			r20 = fma(r2, r10, r6)
			r6 = fma(r17, r10, r8)
			r8 = fma(r21, r10, r14)
			r14 = (r20 * D[4][1])
			r21 = (r20 * D[6][1])
			r10 = (r20 * D[5][1])
			r20 = fma(r6, D[4][2], r14)
			r14 = fma(r6, D[5][2], r10)
			r10 = fma(r8, D[4][3], r20)
			r20 = fma(r6, D[6][2], r21)
			r21 = fma(r8, D[5][3], r14)
			K[21] = (r10 + D[4][4])
			r10 = fma(r8, D[6][3], r20)
			r20 = cos(r19)
			K[29] = (r21 + D[5][4])
			r21 = (0.0 - K[21])
			r8 = (r21 + W[17][1])
			K[11] = (r10 + D[6][4])
			r10 = cos(r22)
			r21 = sin(r22)
			r22 = (0.0 - K[29])
			r14 = (r22 + W[17][2])
			r22 = cos(r9)
			r6 = (r8 * r8)
			r17 = sin(r9)
			r9 = (0.0 - K[11])
			r2 = (r9 + W[17][3])
			r9 = fma(r14, r14, r6)
			r6 = fma(r2, r2, r9)
			r9 = rsq(r6)
			K[28] = sin(r19)
			r19 = (r21 * r17)
			r6 = (r10 * r22)
			K[8] = (r20 * r17)
			r18 = (r10 * r17)
			K[12] = (r20 * r10)
			K[13] = (r20 * r22)
			r10 = (r22 * r21)
			K[16] = (r2 * r9)
			K[22] = (r8 * r9)
			K[14] = (r14 * r9)
			K[15] = fma(K[28], r6, r19)
			K[19] = fma(K[28], r19, r6)
			r19 = (0.0 - W[1][2])
			r6 = (K[16] * r19)
			r19 = (0.0 - W[1][3])
			r9 = (K[22] * r19)
			r19 = (0.0 - W[1][1])
			r14 = (K[14] * r19)
			K[26] = (r20 * r21)
			r20 = (0.0 - W[1][3])
			r21 = (0.0 - r6)
			r6 = fma(K[14], r20, r21)
			r20 = (0.0 - W[1][1])
			r21 = (0.0 - r9)
			r9 = fma(K[16], r20, r21)
			r20 = (0.0 - W[1][2])
			r21 = (0.0 - r14)
			r14 = fma(K[22], r20, r21)
			r20 = (r6 * r6)
			r21 = fma(r9, r9, r20)
			r20 = (0.0 - r10)
			K[17] = fma(K[28], r18, r20)
			r20 = (0.0 - r18)
			K[18] = fma(K[28], r10, r20)
			r20 = fma(r14, r14, r21)
			r21 = rsq(r20)
			K[30] = (r6 * r21)
			K[7] = (r14 * r21)
			K[20] = (r9 * r21)
			r21 = (K[14] * K[30])
			r9 = (K[22] * K[7])
			r14 = (K[16] * K[20])
			r6 = (0.0 - r21)
			K[23] = fma(K[22], K[20], r6)
			r6 = (0.0 - r9)
			K[9] = fma(K[16], K[30], r6)
			r6 = (0.0 - r14)
			K[10] = fma(K[14], K[7], r6)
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[24] * r7)
			r7 = (K[25] * r8)
			r8 = (K[27] * r6)
			r6 = (0.0 - r7)
			r9 = (K[28] * r6)
			r6 = (K[13] * r7)
			r10 = fma(K[12], r8, r9)
			r9 = (K[8] * r7)
			r7 = fma(K[15], r8, r6)
			r6 = fma(K[26], r5, r10)
			r10 = fma(K[17], r8, r9)
			r8 = fma(K[18], r5, r7)
			r7 = (K[7] * r6)
			r9 = (K[20] * r6)
			r11 = (K[30] * r6)
			r6 = fma(K[19], r5, r10)
			r5 = fma(K[23], r8, r7)
			r7 = fma(K[9], r8, r9)
			r9 = fma(K[10], r8, r11)
			r11 = fma(K[22], r6, r9)
			r9 = fma(K[14], r6, r7)
			r7 = (0.0 + r11)
			r11 = fma(K[16], r6, r5)
			r6 = (0.0 + r9)
			r9 = (K[21] + r7)
			r7 = (K[29] + r6)
			r6 = (0.0 + r11)
			r11 = (r9 * W[0][1])
			r5 = (r9 * W[1][1])
			r8 = (K[11] + r6)
			r6 = fma(r7, W[0][2], r11)
			r11 = (r9 * W[2][1])
			r10 = fma(r7, W[1][2], r5)
			r5 = fma(r8, W[0][3], r6)
			r6 = fma(r7, W[2][2], r11)
			r11 = fma(r8, W[1][3], r10)
			r10 = (r5 + W[0][4])
			r5 = fma(r8, W[2][3], r6)
			r6 = (r11 + W[1][4])
			r11 = (r5 + W[2][4])
			r5 = (r10 * W[6][1])
			r12 = (r9 * W[3][1])
			r13 = (r11 + 0.05000000074505806)
			r11 = (r10 * W[7][1])
			r10 = fma(r6, W[6][2], r5)
			r5 = fma(r7, W[3][2], r12)
			r12 = (r9 * W[9][1])
			r14 = (r9 * W[11][1])
			r15 = (r9 * W[8][1])
			r9 = fma(r6, W[7][2], r11)
			r6 = fma(r8, W[3][3], r5)
			r5 = fma(r7, W[9][2], r12)
			r12 = fma(r13, W[6][3], r10)
			r10 = fma(r7, W[11][2], r14)
			r14 = fma(r7, W[8][2], r15)
			r15 = fma(r13, W[7][3], r9)
			r13 = (r6 + W[3][4])
			r6 = fma(r8, W[11][3], r10)
			r10 = fma(r8, W[9][3], r5)
			r5 = fma(r8, W[8][3], r14)
			r14 = fma(r13, W[7][4], r15)
			r15 = (1.0 / r14)
			r14 = fma(r13, W[6][4], r12)
			r12 = (r14 * r15)
			r15 = (r6 + W[11][4])
			r6 = (r10 + W[9][4])
			r10 = (r5 + W[8][4])
			r5 = (r12 * r15)
			r3 = r10
			r2 = r6
			r1 = r5
			r4 = r15
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

