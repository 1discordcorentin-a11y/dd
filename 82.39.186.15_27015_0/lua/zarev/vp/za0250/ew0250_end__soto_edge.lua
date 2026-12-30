-- oink.industries
-- lua source: lua/zarev/vp/za0250/ew0250_end__soto_edge.lua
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
local sqrt = H.sqrt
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
			r3 = A.RandomAttr[2]
			r4 = A.RandomAttr[3]
			r5 = A.ScaleAttr[1]
			r6 = A.ScaleAttr[2]
			r7 = A.ScaleAttr[3]
			r8 = mn(0.0, r2)
			r9 = (r2 + r3)
			r10 = (r8 + (-0.0))
			r8 = clamp(r10, 0.0, 1.0)
			r10 = (r3 + r4)
			r11 = (r2 + r4)
			r12 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = fma(r11, 0.5, (-0.5))
			r11 = (r8 + r5)
			r8 = (r7 * 1)
			r7 = (r2 * 2.0)
			r5 = (D[9][1] * D[9][1])
			r13 = floor(r7)
			r7 = (r6 * 1)
			r6 = (r3 * 2.0)
			r14 = floor(r6)
			r6 = (D[8][1] * D[8][1])
			r15 = fma(D[9][2], D[9][2], r5)
			r5 = (r4 * 2.0)
			r16 = (D[10][1] * D[10][1])
			r17 = floor(r5)
			r5 = fma(D[8][2], D[8][2], r6)
			r6 = fma(D[10][2], D[10][2], r16)
			r16 = (r14 < 0.0)
			r18 = (r16 and 1.0 or 0.0)
			r16 = fma(D[8][3], D[8][3], r5)
			r5 = (r14 > 0.0)
			r14 = (r5 and 1.0 or 0.0)
			r5 = (r13 < 0.0)
			r19 = (r5 and 1.0 or 0.0)
			r5 = fma(D[9][3], D[9][3], r15)
			r15 = (r13 > 0.0)
			r13 = (r15 and 1.0 or 0.0)
			K[18] = fma(D[10][3], D[10][3], r6)
			r6 = (0.0 - r18)
			r18 = (r6 + r14)
			r6 = A.InitRotateAttr[1]
			r14 = A.InitRotateAttr[2]
			r15 = A.InitRotateAttr[3]
			r20 = r16
			K[20] = r5
			r21 = sqrt(r16)
			r22 = (r17 < 0.0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = (0.0 - r19)
			r19 = (r22 + r13)
			r13 = (r10 * 0)
			r10 = (r17 > 0.0)
			r17 = (r10 and 1.0 or 0.0)
			r10 = (r18 * 0)
			r18 = fma(r13, 2.0, 0)
			r13 = (0.0 - r23)
			r23 = (r13 + r17)
			r17 = (r9 * 0)
			r9 = sqrt(r5)
			r13 = (r12 * 0)
			r12 = (r23 * 0)
			r23 = fma(r13, 2.0, 0)
			K[16] = (r21 > 0.0)
			r21 = fma(r17, 2.0, 0.01745329238474369)
			r17 = (r19 * 0)
			r19 = sqrt(K[18])
			K[29] = (r7 * D[3][3])
			r7 = (r23 * r10)
			K[21] = (r9 > 0.0)
			r9 = (r10 * r6)
			r10 = (r17 * r15)
			r13 = (r12 * r14)
			r22 = (r18 * r17)
			r17 = fma(r7, (-2.0), r23)
			r7 = (r4 + (-0.5))
			r4 = fma(r9, (-2.0), r6)
			r6 = fma(r10, (-2.0), r15)
			r15 = (r21 * r12)
			r12 = fma(r13, (-2.0), r14)
			r14 = (r3 + (-0.5))
			r3 = (r2 + (-0.5))
			r2 = fma(r22, (-2.0), r18)
			r18 = fma(r7, 0, r6)
			r7 = fma(r15, (-2.0), r21)
			r21 = (r1 + D[2][4])
			r15 = fma(r14, 0, r12)
			r14 = A.ScaleAttr[4]
			r12 = fma(r3, 0, r4)
			r3 = fma(r2, r1, r18)
			r2 = (r21 * r21)
			r18 = fma(r7, r1, r15)
			r7 = fma(r17, r1, r12)
			r12 = A.LocalVecAttr[1]
			r17 = A.LocalVecAttr[2]
			r1 = A.LocalVecAttr[3]
			r15 = (r11 * 1)
			r11 = A.LocalPosAttr[1]
			r4 = A.LocalPosAttr[2]
			r6 = A.LocalPosAttr[3]
			K[13] = (r19 > 0.0)
			K[9] = (r8 * D[3][4])
			r8 = (r2 * 0)
			r2 = sin(r3)
			r19 = cos(r3)
			K[14] = (r15 * D[3][2])
			r15 = sin(r7)
			r3 = cos(r7)
			r7 = cos(r18)
			r22 = (r8 * 0.5)
			r13 = (r22 * (-1))
			r22 = sin(r18)
			r18 = (r8 * 0.5)
			r10 = (r18 * 0)
			r18 = (r8 * 0.5)
			r8 = (r18 * 0)
			K[31] = (r19 * r3)
			if K[16] then
				r18 = rsq(r16)
				r20 = r18
			end
			r18 = (r3 * r7)
			r16 = r20
			if K[21] then
				r9 = rsq(r5)
				K[20] = r9
			end
			r9 = (r15 * r22)
			r5 = fma(r21, r12, r8)
			r8 = fma(r21, r1, r10)
			r1 = fma(r21, r17, r13)
			K[24] = (r19 * r7)
			K[26] = (0.0 - r2)
			r17 = (r3 * r22)
			K[22] = fma(r2, r18, r9)
			r3 = (r15 * r7)
			K[17] = (r19 * r15)
			K[33] = (r19 * r22)
			r19 = (0.0 - r3)
			K[10] = fma(r2, r17, r19)
			r19 = (0.0 - r17)
			K[12] = fma(r2, r3, r19)
			r3 = r1
			if K[13] then
				K[32] = rsq(K[18])
			end
			K[7] = fma(r2, r9, r18)
			r2 = fma(r5, r14, r11)
			if K[16] then
				K[23] = (r20 * D[8][1])
			end
			r11 = (r2 * D[5][1])
			r5 = (r2 * D[6][1])
			r18 = fma(r1, r14, r4)
			r4 = (r2 * D[4][1])
			if K[21] then
				K[27] = (K[20] * D[8][2])
			end
			if K[16] then
				r2 = (r20 * D[10][1])
				r3 = r2
			end
			K[15] = r3
			if K[16] then
				r3 = (r20 * D[9][1])
				r16 = r3
			end
			K[28] = r16
			if (not K[16]) then
				K[28] = 0
			end
			r16 = fma(r8, r14, r6)
			r6 = fma(r18, D[4][2], r4)
			if K[21] then
				K[19] = (K[20] * D[9][2])
			end
			if (not K[16]) then
				K[15] = 0
			end
			r4 = fma(r18, D[5][2], r11)
			r11 = fma(r16, D[4][3], r6)
			r6 = fma(r18, D[6][2], r5)
			if K[21] then
				K[11] = (K[20] * D[10][2])
			end
			r5 = fma(r16, D[5][3], r4)
			K[25] = (r11 + D[4][4])
			K[8] = (r5 + D[5][4])
			r5 = fma(r16, D[6][3], r6)
			K[30] = (r5 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17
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
			r6 = K[18]
			r9 = (K[29] * r5)
			r5 = r9
			r10 = (K[9] * r7)
			r7 = (K[14] * r8)
			r8 = (r9 * K[26])
			r11 = (r9 * K[31])
			r12 = fma(r7, K[24], r8)
			r13 = (0.0 * r9)
			r14 = fma(r7, K[22], r11)
			r11 = (r9 * K[17])
			r9 = fma(K[33], r10, r12)
			r15 = r12
			r12 = r8
			r8 = K[20]
			if K[13] then
				r15 = K[32]
			end
			r16 = fma(K[10], r10, r14)
			r14 = fma(0.0, r7, r13)
			r13 = fma(r7, K[12], r11)
			if K[16] then
				r12 = K[23]
			end
			r11 = r12
			if (not K[16]) then
				r11 = 0
			end
			r12 = (0.0 + r9)
			r9 = fma(0.0, r10, r14)
			r14 = fma(K[7], r10, r13)
			if K[21] then
				r5 = K[27]
			end
			r10 = r5
			if (not K[21]) then
				r10 = 0
			end
			r5 = (0.0 + r16)
			r16 = (r12 * r11)
			r11 = r16
			r13 = r10
			r7 = fma(r5, r10, r16)
			if K[21] then
				r11 = K[19]
			end
			r16 = r11
			if (not K[21]) then
				r16 = 0
			end
			r11 = (r12 * K[28])
			if K[13] then
				r10 = (r15 * D[8][3])
				r6 = r10
			end
			r10 = r6
			if (not K[13]) then
				r10 = 0
			end
			r6 = (0.0 + r14)
			r14 = r10
			if K[21] then
				r13 = K[11]
			end
			r17 = r13
			if K[13] then
				r13 = (r15 * D[9][3])
				r8 = r13
			end
			r13 = (r12 * K[15])
			r12 = fma(r5, r16, r11)
			r11 = r8
			if (not K[21]) then
				r17 = 0
			end
			if (not K[13]) then
				r11 = 0
			end
			r8 = fma(r6, r10, r7)
			r10 = (r9 + 1.0)
			if K[13] then
				r9 = (r15 * D[10][3])
				r14 = r9
			end
			r9 = fma(r5, r17, r13)
			r17 = fma(r6, r11, r12)
			r12 = r14
			if (not K[13]) then
				r12 = 0
			end
			r14 = fma(K[25], r10, r8)
			r8 = fma(r6, r12, r9)
			r9 = fma(K[8], r10, r17)
			r17 = (r14 * W[11][1])
			r12 = (r14 * W[10][1])
			r6 = (r14 * W[9][1])
			r11 = (r14 * W[8][1])
			r14 = fma(K[30], r10, r8)
			r8 = fma(r9, W[11][2], r17)
			r17 = fma(r9, W[10][2], r12)
			r12 = fma(r9, W[9][2], r6)
			r6 = fma(r9, W[8][2], r11)
			r9 = fma(r14, W[11][3], r8)
			r8 = fma(r14, W[10][3], r17)
			r17 = fma(r14, W[9][3], r12)
			r12 = fma(r14, W[8][3], r6)
			r14 = (r9 + W[11][4])
			r9 = (r8 + W[10][4])
			r8 = (r17 + W[9][4])
			r17 = (r12 + W[8][4])
			r3 = r17
			r4 = r8
			r1 = r9
			r2 = r14
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

