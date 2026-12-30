-- oink.industries
-- lua source: lua/zarev/vp/za0076/ew0076_charge__trail_01_line.lua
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
			r2 = A.RandomAttr[2]
			r3 = A.RandomAttr[3]
			r4 = A.RandomAttr[1]
			r5 = (D[9][1] * D[9][1])
			r6 = (D[8][1] * D[8][1])
			r7 = (D[10][1] * D[10][1])
			r8 = fma(D[9][2], D[9][2], r5)
			r5 = (r2 * 2.0)
			r9 = fma(D[8][2], D[8][2], r6)
			r6 = floor(r5)
			r5 = (r3 * 2.0)
			r10 = floor(r5)
			r5 = fma(D[10][2], D[10][2], r7)
			r7 = (r4 + r2)
			r11 = (r2 + r3)
			r12 = (r4 * 2.0)
			r13 = floor(r12)
			r12 = (r4 + r3)
			r14 = (r6 > 0.0)
			r15 = (r14 and 1.0 or 0.0)
			r14 = (r6 < 0.0)
			r6 = (r14 and 1.0 or 0.0)
			r14 = fma(r7, 0.5, (-0.5))
			r7 = (r10 > 0.0)
			r16 = (r7 and 1.0 or 0.0)
			r7 = fma(r11, 0.5, (-0.5))
			r11 = (r10 < 0.0)
			r10 = (r11 and 1.0 or 0.0)
			r11 = fma(r12, 0.5, (-0.5))
			r12 = fma(D[8][3], D[8][3], r9)
			r9 = (0.0 - r6)
			r6 = (r15 + r9)
			r15 = A.InitRotateAttr[1]
			r9 = A.InitRotateAttr[2]
			r17 = A.InitRotateAttr[3]
			r18 = (0.0 - r10)
			r10 = (r16 + r18)
			r18 = (r13 > 0.0)
			r16 = (r18 and 1.0 or 0.0)
			r18 = (r7 * 0)
			r7 = (r13 < 0.0)
			r13 = (r7 and 1.0 or 0.0)
			r7 = (r6 * 0)
			r6 = fma(D[9][3], D[9][3], r8)
			r8 = (0.0 - r13)
			r13 = (r16 + r8)
			r8 = (r14 * 0)
			r14 = sqrt(r6)
			r16 = (r10 * 0)
			r10 = (r11 * 0)
			r11 = fma(r8, 2.0, 0)
			r8 = fma(r18, 2.0, 0)
			r18 = (r13 * 0)
			r13 = (r16 * r9)
			r19 = (r11 * r7)
			r20 = (r7 * r15)
			K[12] = (r14 > 0.0)
			r14 = fma(r10, 2.0, 0)
			r10 = fma(r13, (-2.0), r9)
			r13 = (r18 * r17)
			r9 = (r8 * r16)
			r16 = (r2 + (-0.5))
			r2 = fma(r20, (-2.0), r15)
			r15 = fma(r19, (-2.0), r11)
			r19 = A.ScaleAttr[1]
			r11 = A.ScaleAttr[2]
			r20 = A.ScaleAttr[3]
			r7 = (r14 * r18)
			r18 = fma(r13, (-2.0), r17)
			r13 = (r4 + (-0.5))
			r17 = (r3 + (-0.5))
			r3 = sqrt(r12)
			r21 = fma(r9, (-2.0), r8)
			r9 = fma(r16, 1.0471975803375244, r10)
			r16 = fma(r7, (-2.0), r14)
			r14 = fma(r13, 1.9198621511459351, r2)
			r2 = fma(r17, 5.235987663269043, r18)
			r17 = (r1 + D[2][4])
			r18 = mn(0.0, r4)
			r4 = fma(r21, r1, r9)
			r21 = A.ScaleAttr[4]
			r9 = A.LocalVecAttr[1]
			r13 = A.LocalVecAttr[2]
			r7 = A.LocalVecAttr[3]
			r10 = fma(r15, r1, r14)
			r15 = fma(r16, r1, r2)
			r16 = (r17 * r17)
			K[13] = (r3 > 0.0)
			r3 = (r11 * 1)
			r11 = (r18 + (-0.0))
			r18 = clamp(r11, 0.0, 1.0)
			r11 = (r16 * 0)
			r16 = sin(r15)
			r2 = cos(r15)
			r15 = (r20 * 1)
			K[27] = sin(r4)
			r20 = (r18 + r19)
			r18 = cos(r10)
			r19 = fma(D[10][3], D[10][3], r5)
			r5 = sin(r10)
			r10 = (r11 * 0.5)
			r1 = (r10 * 0)
			r10 = (r11 * 0.5)
			r14 = (r10 * (-1))
			r10 = (r11 * 0.5)
			r11 = (r10 * 0)
			K[19] = (r3 * D[3][3])
			r3 = cos(r4)
			r4 = (r20 * 1)
			r20 = A.LocalPosAttr[1]
			r10 = A.LocalPosAttr[2]
			r8 = A.LocalPosAttr[3]
			r22 = (r2 * r5)
			r23 = r17
			if K[12] then
				r24 = rsq(r6)
				r6 = r24
			else
				r6 = 0
			end
			r24 = (r16 * r18)
			r25 = fma(r17, r13, r14)
			r13 = sqrt(r19)
			r14 = (r2 * r18)
			r26 = (r16 * r5)
			K[22] = (r4 * D[3][2])
			r4 = (0.0 - r24)
			K[17] = fma(K[27], r22, r4)
			r4 = fma(r17, r9, r1)
			K[32] = (r15 * D[3][4])
			K[7] = fma(r17, r7, r11)
			if K[13] then
				r11 = rsq(r12)
				r23 = r11
			end
			K[26] = fma(K[27], r26, r14)
			K[30] = (r2 * r3)
			K[16] = (r16 * r3)
			K[18] = fma(K[27], r14, r26)
			K[33] = (r5 * r3)
			K[21] = (r13 > 0.0)
			r13 = (0.0 - r22)
			K[10] = fma(K[27], r24, r13)
			if K[13] then
				K[11] = (r23 * D[8][1])
			end
			r24 = fma(r4, r21, r20)
			if K[12] then
				K[8] = (r6 * D[8][2])
			end
			if K[21] then
				K[25] = rsq(r19)
			end
			K[28] = (r18 * r3)
			r3 = fma(r25, r21, r10)
			r10 = (r24 * D[4][1])
			K[9] = (r24 * D[6][1])
			r25 = (r24 * D[5][1])
			if K[13] then
				K[29] = (r23 * D[9][1])
			end
			r24 = fma(K[7], r21, r8)
			r8 = fma(r3, D[4][2], r10)
			if K[12] then
				K[24] = (r6 * D[9][2])
			end
			if K[13] then
				K[20] = (r23 * D[10][1])
			end
			r23 = fma(r3, D[5][2], r25)
			r25 = fma(r24, D[4][3], r8)
			r8 = fma(r3, D[6][2], K[9])
			if K[12] then
				K[15] = (r6 * D[10][2])
			end
			r6 = fma(r24, D[5][3], r23)
			K[23] = (r25 + D[4][4])
			r25 = fma(r24, D[6][3], r8)
			K[31] = (r6 + D[5][4])
			K[14] = (r25 + D[6][4])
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
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = r7
			r9 = (K[19] * r8)
			r8 = K[7]
			r10 = (K[22] * r6)
			r6 = (r9 * K[17])
			r11 = (K[32] * r7)
			r7 = (r9 * K[26])
			r12 = fma(K[30], r10, r6)
			r6 = fma(K[16], r10, r7)
			r13 = r7
			if K[13] then
				r13 = K[11]
			end
			r7 = (r9 * K[33])
			r14 = fma(K[18], r11, r12)
			r12 = (0.0 * r9)
			r9 = r13
			r13 = r14
			r15 = r12
			if (not K[13]) then
				r9 = 0
			end
			r16 = fma(K[10], r11, r6)
			if K[12] then
				r5 = K[8]
			end
			r6 = (0.0 + r14)
			r14 = r5
			if K[21] then
				r13 = K[25]
			end
			r5 = fma(0.0, r10, r12)
			if (not K[12]) then
				r14 = 0
			end
			r12 = (0.0 + r16)
			r16 = (0.0 - r10)
			r10 = fma(K[27], r16, r7)
			r7 = (r6 * r9)
			r9 = fma(0.0, r11, r5)
			r5 = fma(r12, r14, r7)
			r16 = r7
			r7 = r14
			r14 = K[9]
			if K[13] then
				r16 = K[29]
			end
			r17 = r16
			if (not K[13]) then
				r17 = 0
			end
			r16 = fma(K[28], r11, r10)
			r11 = r17
			if K[12] then
				r7 = K[24]
			end
			r10 = r7
			if (not K[12]) then
				r10 = 0
			end
			r7 = (r6 * r17)
			r17 = r10
			if K[13] then
				r15 = K[20]
			end
			r18 = r15
			if (not K[13]) then
				r18 = 0
			end
			if K[21] then
				r15 = (r13 * D[8][3])
				r8 = r15
			end
			r15 = r8
			if (not K[21]) then
				r15 = 0
			end
			r8 = (0.0 + r16)
			if K[21] then
				r16 = (r13 * D[9][3])
				r14 = r16
			end
			r16 = fma(r12, r10, r7)
			r7 = r14
			if (not K[21]) then
				r7 = 0
			end
			if K[12] then
				r11 = K[15]
			end
			r14 = (r6 * r18)
			r18 = r11
			if (not K[12]) then
				r18 = 0
			end
			r11 = fma(r8, r15, r5)
			r15 = (r9 + 1.0)
			r9 = fma(r8, r7, r16)
			if K[21] then
				r16 = (r13 * D[10][3])
				r17 = r16
			end
			r16 = fma(r12, r18, r14)
			r12 = r17
			if (not K[21]) then
				r12 = 0
			end
			r17 = fma(K[23], r15, r11)
			r11 = fma(r8, r12, r16)
			r8 = fma(K[31], r15, r9)
			r9 = (r17 * W[0][1])
			r12 = (r17 * W[1][1])
			r16 = (r17 * W[11][1])
			r18 = (r17 * W[8][1])
			r14 = fma(K[14], r15, r11)
			r11 = (r17 * W[2][1])
			r15 = fma(r8, W[0][2], r9)
			r9 = fma(r8, W[1][2], r12)
			r12 = (r17 * W[3][1])
			r13 = (r17 * W[9][1])
			r17 = fma(r8, W[11][2], r16)
			r16 = fma(r8, W[2][2], r11)
			r11 = fma(r14, W[0][3], r15)
			r15 = fma(r14, W[1][3], r9)
			r9 = fma(r8, W[3][2], r12)
			r12 = fma(r8, W[9][2], r13)
			r13 = fma(r14, W[11][3], r17)
			r17 = fma(r14, W[2][3], r16)
			r16 = (r11 + W[0][4])
			r11 = (r15 + W[1][4])
			r15 = fma(r14, W[3][3], r9)
			r9 = fma(r14, W[9][3], r12)
			r12 = (r13 + W[11][4])
			r13 = (r17 + W[2][4])
			r3 = r12
			r17 = (r16 * W[7][1])
			r7 = (r16 * W[6][1])
			r16 = (r15 + W[3][4])
			r15 = (r9 + W[9][4])
			r9 = (r13 + 0)
			r4 = r15
			r15 = fma(r11, W[7][2], r17)
			r17 = fma(r11, W[6][2], r7)
			r7 = fma(r9, W[7][3], r15)
			r15 = fma(r9, W[6][3], r17)
			r9 = fma(r8, W[8][2], r18)
			r8 = fma(r16, W[7][4], r7)
			r7 = fma(r16, W[6][4], r15)
			r16 = (1.0 / r8)
			r8 = fma(r14, W[8][3], r9)
			r9 = (r8 + W[8][4])
			r2 = r9
			r9 = (r7 * r16)
			r16 = (r9 * r12)
			r1 = r16
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

