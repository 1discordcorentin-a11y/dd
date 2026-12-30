-- oink.industries
-- lua source: lua/zarev/vp/za0396/ew0396_bullet__allowhead_02.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26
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
			r6 = (D[8][1] * D[8][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = (D[10][1] * D[10][1])
			r8 = fma(D[8][2], D[8][2], r6)
			r6 = fma(D[10][2], D[10][2], r5)
			r5 = (r2 + r3)
			r9 = (r3 + r4)
			r10 = (r2 + r4)
			r11 = fma(r5, 0.5, (-0.5))
			r5 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = A.ScaleAttr[1]
			r12 = A.ScaleAttr[2]
			r13 = A.ScaleAttr[3]
			r14 = fma(D[9][3], D[9][3], r7)
			r7 = (r4 * 2.0)
			r15 = floor(r7)
			r7 = (r3 * 2.0)
			r16 = (r2 * 2.0)
			r17 = floor(r16)
			r16 = fma(D[8][3], D[8][3], r8)
			r8 = floor(r7)
			r7 = sqrt(r16)
			r18 = mn(0.0, r2)
			r19 = (r11 * 0)
			r11 = (r9 * 0)
			r9 = (r15 < 0.0)
			r20 = (r9 and 1.0 or 0.0)
			r9 = (r13 * 1)
			r13 = (r18 + (-0.0))
			r18 = clamp(r13, 0.0, 1.0)
			r13 = (r15 > 0.0)
			r15 = (r13 and 1.0 or 0.0)
			r13 = (r12 * 1)
			r12 = (r18 + r10)
			r18 = (r8 > 0.0)
			r10 = (r18 and 1.0 or 0.0)
			r18 = fma(D[10][3], D[10][3], r6)
			r6 = (r8 < 0.0)
			r8 = (r6 and 1.0 or 0.0)
			r6 = sqrt(r18)
			K[32] = (r9 * D[3][4])
			r9 = (r17 < 0.0)
			r21 = (r9 and 1.0 or 0.0)
			r9 = (r17 > 0.0)
			r17 = (r9 and 1.0 or 0.0)
			K[13] = (r13 * D[3][3])
			r13 = (0.0 - r20)
			r20 = (r13 + r15)
			r15 = (0.0 - r21)
			r21 = (r15 + r17)
			r17 = sqrt(r14)
			r15 = (0.0 - r8)
			r8 = (r15 + r10)
			r10 = (r5 * 0)
			r5 = r16
			r15 = r18
			r13 = fma(r11, 2.0, 0)
			r11 = (r12 * 1)
			K[7] = (r7 > 0.0)
			K[29] = (r17 > 0.0)
			r17 = fma(r19, 2.0, 0)
			r19 = (r20 * 0)
			K[22] = (r11 * D[3][2])
			r11 = (r8 * 0)
			r8 = A.InitRotateAttr[1]
			r20 = A.InitRotateAttr[2]
			r7 = A.InitRotateAttr[3]
			r12 = fma(r10, 2.0, 0)
			r10 = (r1 + D[2][4])
			K[19] = (r6 > 0.0)
			r6 = (r21 * 0)
			r21 = (r12 * r19)
			r9 = (r10 * r10)
			r22 = (r13 * r6)
			r23 = (r2 + (-0.5))
			r2 = fma(r21, (-2.0), r12)
			r12 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r24 = A.LocalVecAttr[3]
			r25 = (r17 * r11)
			r26 = (r9 * 0)
			r9 = fma(r22, (-2.0), r13)
			r13 = (r19 * r20)
			r19 = (r6 * r7)
			r6 = fma(r25, (-2.0), r17)
			r17 = (r11 * r8)
			r11 = (r26 * 0.5)
			r25 = (r11 * (-1))
			r11 = fma(r13, (-2.0), r20)
			r20 = fma(r19, (-2.0), r7)
			r7 = (r4 + (-0.5))
			r4 = fma(r17, (-2.0), r8)
			r17 = (r26 * 0.5)
			r8 = (r17 * 0)
			r17 = (r26 * 0.5)
			r26 = (r17 * 0)
			r17 = (r3 + (-0.5))
			r19 = A.ScaleAttr[4]
			r13 = fma(r10, r12, r26)
			r26 = fma(r10, r21, r25)
			r21 = fma(r10, r24, r8)
			r24 = A.LocalPosAttr[1]
			r10 = A.LocalPosAttr[2]
			r8 = A.LocalPosAttr[3]
			r25 = fma(r7, 0, r20)
			r20 = fma(r23, 0, r4)
			r23 = fma(r17, 0, r11)
			r11 = fma(r9, r1, r25)
			r9 = fma(r6, r1, r20)
			r6 = fma(r2, r1, r23)
			if K[7] then
				r23 = rsq(r16)
				r5 = r23
			end
			r23 = fma(r13, r19, r24)
			r24 = fma(r26, r19, r10)
			r10 = sin(r6)
			r26 = fma(r21, r19, r8)
			r21 = cos(r6)
			r6 = (r23 * D[6][1])
			r19 = (r23 * D[4][1])
			r8 = (r23 * D[5][1])
			r23 = sin(r9)
			r13 = fma(r3, 0, 1.5707963705062866)
			r3 = cos(r9)
			r9 = cos(r11)
			r16 = fma(r24, D[6][2], r6)
			r6 = fma(r24, D[4][2], r19)
			r19 = fma(r24, D[5][2], r8)
			K[10] = sin(r11)
			r11 = fma(r1, 0, r13)
			r1 = (r23 * r21)
			r13 = (r3 * r10)
			K[21] = (r9 * r3)
			K[20] = (r9 * r23)
			r8 = (r3 * r21)
			r3 = (r23 * r10)
			r23 = (0.0 - r13)
			K[16] = fma(K[10], r1, r23)
			K[27] = (r9 * r10)
			K[26] = (r9 * r21)
			r9 = (0.0 - r1)
			r1 = fma(K[10], r13, r9)
			K[34] = fma(K[10], r8, r3)
			r9 = fma(K[10], r3, r8)
			r8 = fma(r26, D[6][3], r16)
			r16 = fma(r26, D[4][3], r6)
			r6 = fma(r26, D[5][3], r19)
			r26 = K[34]
			r19 = K[27]
			r3 = r5
			if K[19] then
				r13 = rsq(r18)
				r26 = r13
			end
			K[23] = (0.0 - K[27])
			K[33] = (0.0 - r1)
			K[9] = (0.0 - r9)
			if K[7] then
				r9 = (r5 * D[8][1])
				r19 = r9
			end
			K[30] = r19
			if K[7] then
				K[28] = (r5 * D[10][1])
			end
			if K[7] then
				r19 = (r5 * D[9][1])
				r5 = r19
			else
				r5 = 0
			end
			K[31] = r5
			if K[29] then
				r5 = rsq(r14)
				r3 = r5
			end
			r5 = r3
			if (not K[7]) then
				K[30] = 0
			end
			r14 = (0.0 - r11)
			if (not K[7]) then
				K[31] = 0
			end
			r11 = sin(r14)
			r14 = r11
			if K[29] then
				r11 = (r3 * D[8][2])
				r19 = r11
			else
				r19 = 0
			end
			K[24] = r19
			if (not K[29]) then
				K[24] = 0
			end
			if K[29] then
				K[25] = (r3 * D[9][2])
			end
			if K[19] then
				K[17] = (r26 * D[8][3])
			end
			if K[19] then
				r19 = (r26 * D[9][3])
				r15 = r19
			end
			K[18] = r15
			if (not K[19]) then
				K[18] = 0
			end
			if K[29] then
				r15 = (r3 * D[10][2])
				r5 = r15
			end
			K[15] = r5
			if (not K[29]) then
				K[15] = 0
			end
			K[14] = (r16 + D[4][4])
			if K[19] then
				r16 = (r26 * D[10][3])
				r14 = r16
			end
			K[8] = r14
			if (not K[19]) then
				K[8] = 0
			end
			K[11] = (r6 + D[5][4])
			K[12] = (r8 + D[6][4])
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[32] * r7)
			r7 = (K[13] * r8)
			r8 = (K[22] * r6)
			r6 = nx
			r9 = ny
			r10 = nz
			r11 = (0.0 - r5)
			r12 = (K[10] * r11)
			r11 = (0.0 - r10)
			r10 = (K[10] * r11)
			r11 = fma(r8, K[26], r12)
			r12 = fma(K[26], r6, r10)
			r6 = (K[21] * r5)
			r10 = (K[20] * r5)
			r13 = (0.0 * r5)
			r5 = fma(r8, K[34], r6)
			r6 = fma(0.0, r8, r13)
			r13 = fma(r8, K[16], r10)
			r8 = r9
			r10 = fma(r7, K[23], r11)
			r11 = fma(r7, K[33], r5)
			r5 = (0.0 - r7)
			r14 = fma(0.0, r5, r6)
			r6 = fma(r7, K[9], r13)
			r13 = (0.0 - r9)
			r9 = fma(K[27], r13, r12)
			r12 = r9
			if K[7] then
				r8 = K[28]
			end
			r9 = r8
			if (not K[7]) then
				r9 = 0
			end
			r8 = (0.0 + r10)
			r10 = (r8 * K[31])
			r13 = (r8 * K[30])
			r7 = (r8 * r9)
			if K[29] then
				r12 = K[25]
			end
			r8 = r12
			if (not K[29]) then
				r8 = 0
			end
			r12 = (0.0 + r11)
			r11 = fma(r12, r8, r10)
			r10 = fma(r12, K[24], r13)
			r13 = r8
			if K[19] then
				r13 = K[17]
			end
			r8 = (0.0 + r6)
			r6 = r13
			if (not K[19]) then
				r6 = 0
			end
			r13 = fma(r8, r6, r10)
			r6 = fma(r8, K[18], r11)
			r11 = (r14 + 1.0)
			r14 = fma(r12, K[15], r7)
			r12 = fma(K[14], r11, r13)
			r13 = fma(r8, K[8], r14)
			r8 = fma(K[11], r11, r6)
			r6 = (r12 * W[0][1])
			r14 = fma(K[12], r11, r13)
			r13 = (r12 * W[1][1])
			r11 = (r12 * W[2][1])
			r7 = fma(r8, W[0][2], r6)
			r6 = fma(r8, W[1][2], r13)
			r13 = fma(r8, W[2][2], r11)
			r11 = fma(r14, W[0][3], r7)
			r7 = fma(r14, W[1][3], r6)
			r6 = (r12 * W[3][1])
			r10 = fma(r14, W[2][3], r13)
			r13 = (r11 + W[0][4])
			r11 = (r7 + W[1][4])
			r7 = (r10 + W[2][4])
			r10 = (r13 * W[7][1])
			r9 = fma(r8, W[3][2], r6)
			r6 = (r13 * W[6][1])
			r13 = (r7 + (-0.20000000298023224))
			r7 = fma(r11, W[7][2], r10)
			r10 = fma(r14, W[3][3], r9)
			r9 = fma(r13, W[7][3], r7)
			r7 = (r10 + W[3][4])
			r10 = fma(r11, W[6][2], r6)
			r6 = (r12 * W[11][1])
			r11 = (r12 * W[8][1])
			r5 = fma(r7, W[7][4], r9)
			r9 = (1.0 / r5)
			r5 = fma(r13, W[6][3], r10)
			r10 = (r12 * W[9][1])
			r12 = fma(r8, W[11][2], r6)
			r6 = fma(r8, W[8][2], r11)
			r11 = fma(r7, W[6][4], r5)
			r5 = fma(r8, W[9][2], r10)
			r8 = fma(r14, W[11][3], r12)
			r12 = fma(r14, W[8][3], r6)
			r6 = fma(r14, W[9][3], r5)
			r14 = (r11 * r9)
			r11 = (r8 + W[11][4])
			r2 = r11
			r8 = (r6 + W[9][4])
			r6 = (r12 + W[8][4])
			r4 = r8
			r3 = r6
			r6 = (r14 * r11)
			r1 = r6
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

