-- oink.industries
-- lua source: lua/zarev/vp/za0141/ew0141_bullet__kiba_ue.lua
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
			r5 = (D[9][1] * D[9][1])
			r6 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = (D[8][1] * D[8][1])
			r8 = fma(D[10][2], D[10][2], r6)
			r6 = (r2 + r3)
			r9 = fma(D[8][2], D[8][2], r5)
			r5 = (r3 + r4)
			r10 = (r2 + r4)
			r11 = fma(r6, 0.5, (-0.5))
			r6 = fma(r5, 0.5, (-0.5))
			r5 = fma(r10, 0.5, (-0.5))
			r10 = (r5 * 0)
			r5 = (r11 * 0)
			r11 = (r6 * 0)
			r6 = A.ScaleAttr[1]
			r12 = A.ScaleAttr[2]
			r13 = A.ScaleAttr[3]
			K[30] = fma(D[9][3], D[9][3], r7)
			r7 = (r3 * 2.0)
			r14 = sqrt(K[30])
			r15 = floor(r7)
			r7 = fma(D[8][3], D[8][3], r9)
			r9 = (r4 * 2.0)
			r16 = floor(r9)
			r9 = (r2 * 2.0)
			r17 = floor(r9)
			r9 = (r12 * 1)
			r12 = mn(0.0, r2)
			r18 = (r13 * 1)
			r13 = (r1 + D[2][4])
			r19 = (r12 + (-0.0))
			r12 = clamp(r19, 0.0, 1.0)
			r19 = (r15 < 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = (r3 + (-0.5))
			r3 = (r15 > 0.0)
			r15 = (r3 and 1.0 or 0.0)
			K[31] = (r9 * D[3][3])
			r9 = (r16 < 0.0)
			r3 = (r9 and 1.0 or 0.0)
			r9 = (r12 + r6)
			r12 = (r16 > 0.0)
			r16 = (r12 and 1.0 or 0.0)
			K[8] = (r18 * D[3][4])
			r18 = r7
			r12 = (0.0 - r20)
			r20 = (r12 + r15)
			r15 = (0.0 - r3)
			r3 = (r15 + r16)
			r15 = (r17 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = fma(r5, 2.0, 0)
			r5 = fma(r11, 2.0, 0)
			r11 = fma(r10, 2.0, 0)
			r10 = (r17 > 0.0)
			r17 = (r10 and 1.0 or 0.0)
			r10 = fma(D[10][3], D[10][3], r8)
			r8 = r10
			r12 = sqrt(r7)
			r6 = A.InitRotateAttr[1]
			r21 = A.InitRotateAttr[2]
			r22 = A.InitRotateAttr[3]
			r23 = (0.0 - r16)
			r16 = (r23 + r17)
			r23 = sqrt(r10)
			r17 = (r20 * 0)
			r20 = (r9 * 1)
			r9 = (r3 * 0)
			K[23] = (r12 > 0.0)
			K[16] = (r14 > 0.0)
			K[20] = (r20 * D[3][2])
			r20 = (r5 * r9)
			r14 = (r17 * r6)
			r12 = (r9 * r21)
			K[27] = (r23 > 0.0)
			r23 = (r16 * 0)
			r16 = (r15 * r17)
			r17 = (r11 * r23)
			r9 = fma(r16, (-2.0), r15)
			r15 = fma(r14, (-2.0), r6)
			r6 = fma(r17, (-2.0), r11)
			r17 = (r23 * r22)
			r23 = A.LocalVecAttr[1]
			r11 = A.LocalVecAttr[2]
			r14 = A.LocalVecAttr[3]
			r16 = (r13 * r13)
			r3 = fma(r20, (-2.0), r5)
			r20 = fma(r12, (-2.0), r21)
			r12 = fma(r17, (-2.0), r22)
			r22 = (r16 * 0)
			r16 = (r2 + (-0.5))
			r2 = (r22 * 0.5)
			r17 = (r2 * (-1))
			r2 = (r22 * 0.5)
			r21 = (r2 * 0)
			r2 = (r4 + (-0.5))
			r4 = (r22 * 0.5)
			r22 = (r4 * 0)
			r4 = fma(r19, 0, r20)
			r20 = fma(r13, r23, r22)
			r23 = fma(r13, r11, r17)
			r11 = fma(r16, 0, r15)
			r15 = A.ScaleAttr[4]
			r16 = fma(r13, r14, r21)
			r14 = A.LocalPosAttr[1]
			r21 = A.LocalPosAttr[2]
			r13 = A.LocalPosAttr[3]
			r17 = fma(r2, 0, r12)
			r12 = fma(r3, r1, r4)
			r3 = fma(r6, r1, r17)
			r17 = fma(r9, r1, r11)
			r9 = fma(r20, r15, r14)
			if K[23] then
				r20 = rsq(r7)
				r18 = r20
			end
			r20 = fma(r16, r15, r13)
			r16 = fma(r23, r15, r21)
			if K[27] then
				r21 = rsq(r10)
				r8 = r21
			end
			r21 = (r9 * D[6][1])
			r10 = (r9 * D[4][1])
			r23 = (r9 * D[5][1])
			r9 = cos(r3)
			r15 = sin(r12)
			r13 = fma(r16, D[6][2], r21)
			r21 = cos(r17)
			r7 = fma(r16, D[4][2], r10)
			r10 = sin(r17)
			r17 = fma(r16, D[5][2], r23)
			r23 = cos(r12)
			K[25] = sin(r3)
			r3 = fma(r20, D[6][3], r13)
			r13 = fma(r20, D[4][3], r7)
			K[33] = (r9 * r15)
			r7 = (r21 * r15)
			r12 = (r15 * r10)
			K[9] = (r9 * r10)
			K[7] = (r9 * r21)
			r15 = (r23 * r10)
			K[11] = (r9 * r23)
			K[32] = (0.0 - K[25])
			r9 = (r21 * r23)
			r21 = (0.0 - r7)
			K[12] = fma(K[25], r15, r21)
			r21 = (0.0 - r15)
			K[17] = fma(K[25], r7, r21)
			r7 = fma(r20, D[5][3], r17)
			K[19] = fma(K[25], r9, r12)
			if K[16] then
				K[10] = rsq(K[30])
			end
			K[18] = fma(K[25], r12, r9)
			if K[23] then
				K[29] = (r18 * D[10][1])
			end
			if K[23] then
				K[14] = (r18 * D[9][1])
			end
			if K[23] then
				r9 = (r18 * D[8][1])
				r18 = r9
			else
				r18 = 0
			end
			K[22] = r18
			if (not K[23]) then
				K[22] = 0
			end
			if K[27] then
				K[24] = (r8 * D[10][3])
			end
			if K[27] then
				K[26] = (r8 * D[9][3])
			end
			if K[27] then
				K[28] = (r8 * D[8][3])
			end
			K[21] = (r3 + D[6][4])
			K[15] = (r13 + D[4][4])
			K[13] = (r7 + D[5][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18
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
			r6 = (K[31] * r5)
			r5 = K[30]
			r9 = (K[8] * r7)
			r7 = (K[20] * r8)
			r8 = nx
			r10 = ny
			r11 = (r6 * K[32])
			r12 = fma(r7, K[11], r11)
			r11 = (r6 * K[7])
			r13 = (r6 * K[9])
			r14 = (0.0 * r6)
			r6 = (K[9] * r10)
			r15 = (0.0 - r10)
			r10 = (K[25] * r15)
			r15 = fma(0.0, r7, r14)
			r14 = fma(r7, K[12], r13)
			r13 = fma(r7, K[19], r11)
			r11 = fma(K[12], r8, r6)
			r8 = r6
			r6 = r10
			r10 = r11
			r11 = r14
			if K[16] then
				r8 = K[10]
			end
			r7 = fma(K[33], r9, r12)
			r12 = fma(K[17], r9, r13)
			if K[23] then
				r6 = K[29]
			end
			r13 = r6
			if K[16] then
				r6 = (r8 * D[10][2])
				r16 = r6
			else
				r16 = 0
			end
			r6 = r16
			if K[16] then
				r16 = (r8 * D[9][2])
				r5 = r16
			end
			r16 = r5
			if K[16] then
				r5 = (r8 * D[8][2])
				r10 = r5
			end
			r5 = r10
			if (not K[23]) then
				r13 = 0
			end
			r10 = (0.0 + r7)
			r7 = fma(0.0, r9, r15)
			r15 = fma(K[18], r9, r14)
			r9 = r10
			if K[23] then
				r11 = K[14]
			end
			r14 = r11
			if (not K[16]) then
				r6 = 0
			end
			r11 = (0.0 + r12)
			if (not K[23]) then
				r14 = 0
			end
			r12 = (r10 * r13)
			r13 = (r10 * K[22])
			r8 = r14
			r17 = r12
			if (not K[16]) then
				r5 = 0
			end
			r18 = (r10 * r14)
			r10 = fma(r11, r6, r12)
			if K[27] then
				r8 = K[24]
			end
			r6 = r8
			if K[27] then
				r17 = K[26]
			end
			r8 = r17
			if K[27] then
				r9 = K[28]
			end
			r17 = r9
			if (not K[16]) then
				r16 = 0
			end
			if (not K[27]) then
				r6 = 0
			end
			if (not K[27]) then
				r8 = 0
			end
			if (not K[27]) then
				r17 = 0
			end
			r9 = fma(r11, r5, r13)
			r13 = fma(r11, r16, r18)
			r18 = (0.0 + r15)
			r15 = (r7 + 1.0)
			r7 = fma(r18, r6, r10)
			r10 = fma(r18, r17, r9)
			r9 = fma(r18, r8, r13)
			r13 = fma(K[21], r15, r7)
			r7 = fma(K[15], r15, r10)
			r10 = fma(K[13], r15, r9)
			r9 = (r7 * W[11][1])
			r15 = (r7 * W[9][1])
			r8 = (r7 * W[10][1])
			r18 = (r7 * W[8][1])
			r7 = fma(r10, W[11][2], r9)
			r9 = fma(r10, W[9][2], r15)
			r15 = fma(r10, W[10][2], r8)
			r8 = fma(r10, W[8][2], r18)
			r10 = fma(r13, W[9][3], r9)
			r9 = fma(r13, W[11][3], r7)
			r7 = fma(r13, W[10][3], r15)
			r15 = fma(r13, W[8][3], r8)
			r8 = (r10 + W[9][4])
			r10 = (r9 + W[11][4])
			r9 = (r7 + W[10][4])
			r7 = (r15 + W[8][4])
			r2 = r7
			r4 = r8
			r1 = r9
			r3 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

