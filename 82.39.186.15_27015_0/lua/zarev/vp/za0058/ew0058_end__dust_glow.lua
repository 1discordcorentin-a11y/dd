-- oink.industries
-- lua source: lua/zarev/vp/za0058/ew0058_end__dust_glow.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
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
			r3 = A.ScaleAttr[1]
			r4 = A.ScaleAttr[2]
			r5 = A.ScaleAttr[3]
			r6 = A.RandomAttr[2]
			r7 = A.RandomAttr[3]
			r8 = mn(0.0, r2)
			r9 = (r4 * 1)
			r4 = (r5 * 1)
			r5 = (r8 + (-0.0))
			r8 = clamp(r5, 0.0, 1.0)
			K[17] = (r9 * D[3][3])
			r9 = (r8 + r3)
			r8 = (D[9][1] * D[9][1])
			r3 = (D[8][1] * D[8][1])
			r5 = (D[10][1] * D[10][1])
			r10 = fma(D[9][2], D[9][2], r8)
			r8 = fma(D[10][2], D[10][2], r5)
			r5 = (r6 * 2.0)
			r11 = fma(D[8][2], D[8][2], r3)
			r3 = floor(r5)
			r5 = (r9 * 1)
			r9 = (r7 * 2.0)
			r12 = floor(r9)
			r9 = fma(D[9][3], D[9][3], r10)
			r10 = (r2 * 2.0)
			r13 = floor(r10)
			r10 = (r3 < 0.0)
			r14 = (r10 and 1.0 or 0.0)
			r10 = fma(D[8][3], D[8][3], r11)
			r11 = (r3 > 0.0)
			r3 = (r11 and 1.0 or 0.0)
			r11 = (r2 + r7)
			r15 = (r12 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = (r12 > 0.0)
			r12 = (r15 and 1.0 or 0.0)
			r15 = fma(D[10][3], D[10][3], r8)
			r8 = (r13 < 0.0)
			r17 = (r8 and 1.0 or 0.0)
			r8 = (r6 + r7)
			r18 = (r13 > 0.0)
			r13 = (r18 and 1.0 or 0.0)
			r18 = (0.0 - r14)
			r14 = (r18 + r3)
			r3 = (0.0 - r16)
			r16 = (r3 + r12)
			r12 = (r2 + r6)
			r3 = fma(r11, 0.5, (-0.5))
			r11 = (0.0 - r17)
			r17 = (r11 + r13)
			r13 = (r1 * (-1/0))
			r11 = fma(r8, 0.5, (-0.5))
			r8 = fma(r12, 0.5, (-0.5))
			r12 = A.InitRotateAttr[1]
			r18 = A.InitRotateAttr[2]
			r19 = A.InitRotateAttr[3]
			r20 = (r14 * 0)
			r14 = (r3 * 0)
			r3 = r10
			r21 = r9
			r22 = r15
			r23 = sqrt(r10)
			r24 = (r11 * 0)
			r11 = exp2(r13)
			r13 = (r8 * 0)
			r8 = sqrt(r9)
			r25 = (r17 * 0)
			r17 = fma(r14, 2.0, 0)
			r14 = fma(r24, 2.0, 0)
			r24 = fma(r13, 2.0, 0)
			K[32] = (r23 > 0.0)
			r23 = fma(r11, (-1), 1)
			r11 = sqrt(r15)
			r13 = (r24 * r20)
			r26 = (r7 + (-0.5))
			K[16] = (r8 > 0.0)
			r8 = (r16 * 0)
			r16 = (r20 * r12)
			r20 = (r25 * r19)
			r7 = fma(r13, (-2.0), r24)
			r24 = (r17 * r25)
			r25 = (r8 * r18)
			r13 = fma(r16, (-2.0), r12)
			r12 = fma(r20, (-2.0), r19)
			r20 = (r2 + (-0.5))
			r2 = (r14 * r8)
			r8 = (r6 + (-0.5))
			r6 = fma(r25, (-2.0), r18)
			r18 = fma(r24, (-2.0), r17)
			r17 = fma(r26, 0, r12)
			r26 = fma(r20, 0, r13)
			r13 = fma(r2, (-2.0), r14)
			r14 = A.ScaleAttr[4]
			r2 = (r1 + D[2][4])
			r1 = fma(r8, 0, r6)
			K[29] = (r11 > 0.0)
			r11 = fma(r18, r23, r17)
			r18 = fma(r7, r23, r26)
			r26 = A.LocalVecAttr[1]
			r7 = A.LocalVecAttr[2]
			r17 = A.LocalVecAttr[3]
			K[9] = (r4 * D[3][4])
			r4 = (r2 * r2)
			r8 = fma(r13, r23, r1)
			r13 = A.LocalPosAttr[1]
			r1 = A.LocalPosAttr[2]
			r23 = A.LocalPosAttr[3]
			r6 = sin(r11)
			r20 = r1
			r12 = (r4 * 0)
			r4 = cos(r11)
			K[8] = (r5 * D[3][2])
			r5 = cos(r18)
			r11 = sin(r18)
			r18 = cos(r8)
			r24 = sin(r8)
			r8 = (r12 * 0.5)
			r25 = (r8 * (-1))
			r8 = (r12 * 0.5)
			r19 = (r8 * 0)
			r8 = (r12 * 0.5)
			r12 = (r8 * 0)
			if K[32] then
				r8 = rsq(r10)
				r3 = r8
			end
			r8 = fma(r2, r26, r12)
			if K[16] then
				r12 = rsq(r9)
				r21 = r12
			end
			r12 = fma(r2, r7, r25)
			r25 = r12
			if K[29] then
				r7 = rsq(r15)
				r22 = r7
			end
			r7 = fma(r2, r17, r19)
			K[26] = (r4 * r5)
			r19 = (r5 * r18)
			r2 = (r11 * r24)
			K[15] = (0.0 - r6)
			K[12] = (r4 * r18)
			r17 = (r5 * r24)
			r5 = (r11 * r18)
			K[20] = fma(r6, r19, r2)
			K[21] = (r4 * r24)
			r24 = fma(r8, r14, r13)
			K[10] = (r4 * r11)
			r4 = (0.0 - r5)
			K[11] = fma(r6, r17, r4)
			r4 = (0.0 - r17)
			K[14] = fma(r6, r5, r4)
			r5 = K[10]
			r4 = r24
			r17 = r22
			if K[32] then
				K[7] = (r3 * D[8][1])
			end
			K[25] = fma(r6, r2, r19)
			if K[16] then
				r2 = (r21 * D[8][2])
				r5 = r2
			end
			K[13] = r5
			if (not K[16]) then
				K[13] = 0
			end
			r5 = fma(r12, r14, r1)
			r12 = fma(r7, r14, r23)
			if K[32] then
				r7 = (r3 * D[10][1])
				r25 = r7
			end
			K[27] = r25
			if K[32] then
				r25 = (r3 * D[9][1])
				r20 = r25
			end
			r25 = (r24 * D[4][1])
			r3 = (r24 * D[6][1])
			r7 = (r24 * D[5][1])
			K[28] = r20
			if (not K[32]) then
				K[28] = 0
			end
			r20 = fma(r5, D[4][2], r25)
			r25 = K[28]
			if K[16] then
				K[22] = (r21 * D[9][2])
			end
			if (not K[32]) then
				K[27] = 0
			end
			r24 = fma(r5, D[6][2], r3)
			r3 = fma(r5, D[5][2], r7)
			if K[29] then
				K[30] = (r22 * D[8][3])
			end
			r7 = fma(r12, D[4][3], r20)
			if K[16] then
				r20 = (r21 * D[10][2])
				r25 = r20
			end
			K[19] = r25
			if K[29] then
				r25 = (r22 * D[9][3])
				r4 = r25
			end
			K[24] = r4
			if (not K[16]) then
				K[19] = 0
			end
			if (not K[29]) then
				K[24] = 0
			end
			r4 = fma(r12, D[5][3], r3)
			K[23] = (r7 + D[4][4])
			r7 = fma(r12, D[6][3], r24)
			if K[29] then
				r24 = (r22 * D[10][3])
				r17 = r24
			end
			K[18] = r17
			if (not K[29]) then
				K[18] = 0
			end
			K[33] = (r4 + D[5][4])
			K[31] = (r7 + D[6][4])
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
			r6 = (K[9] * r7)
			r7 = r6
			r9 = (K[8] * r8)
			r8 = r9
			r10 = (K[17] * r5)
			r5 = (r10 * K[15])
			r11 = (r10 * K[26])
			r12 = fma(r9, K[12], r5)
			r5 = fma(r9, K[20], r11)
			r13 = fma(K[21], r6, r12)
			r12 = r11
			if K[32] then
				r12 = K[7]
			end
			r11 = (r10 * K[10])
			r14 = r12
			if (not K[32]) then
				r14 = 0
			end
			r12 = fma(K[11], r6, r5)
			r5 = (0.0 + r13)
			r13 = fma(r9, K[14], r11)
			r11 = (0.0 + r12)
			r12 = (0.0 * r10)
			r10 = (r5 * r14)
			r14 = fma(0.0, r9, r12)
			r9 = fma(r11, K[13], r10)
			r10 = fma(K[25], r6, r13)
			r13 = fma(0.0, r6, r14)
			if K[16] then
				r7 = K[22]
			end
			r6 = r7
			if (not K[16]) then
				r6 = 0
			end
			r7 = (r5 * K[28])
			if K[29] then
				r8 = K[30]
			end
			r14 = r8
			if (not K[29]) then
				r14 = 0
			end
			r8 = (0.0 + r10)
			r10 = (r5 * K[27])
			r5 = fma(r11, r6, r7)
			r6 = fma(r8, r14, r9)
			r9 = (r13 + 1.0)
			r13 = fma(r11, K[19], r10)
			r11 = fma(r8, K[24], r5)
			r5 = fma(K[23], r9, r6)
			r6 = fma(r8, K[18], r13)
			r8 = fma(K[33], r9, r11)
			r11 = (r5 * W[10][1])
			r13 = (r5 * W[9][1])
			r10 = (r5 * W[8][1])
			r14 = (r5 * W[11][1])
			r5 = fma(K[31], r9, r6)
			r6 = fma(r8, W[10][2], r11)
			r11 = fma(r8, W[9][2], r13)
			r13 = fma(r8, W[8][2], r10)
			r10 = fma(r8, W[11][2], r14)
			r8 = fma(r5, W[10][3], r6)
			r6 = fma(r5, W[9][3], r11)
			r11 = fma(r5, W[8][3], r13)
			r13 = fma(r5, W[11][3], r10)
			r5 = (r8 + W[10][4])
			r8 = (r6 + W[9][4])
			r6 = (r11 + W[8][4])
			r11 = (r13 + W[11][4])
			r2 = r6
			r4 = r8
			r1 = r5
			r3 = r11
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

