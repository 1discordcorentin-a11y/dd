-- oink.industries
-- lua source: lua/zarev/vp/za0076/ew0076_charge__trail_hoso.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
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
			r6 = fma(D[9][2], D[9][2], r5)
			r5 = (D[8][1] * D[8][1])
			r7 = fma(D[8][2], D[8][2], r5)
			r5 = (r2 * 2.0)
			r8 = floor(r5)
			r5 = (r3 * 2.0)
			r9 = floor(r5)
			r5 = (r4 * 2.0)
			r10 = floor(r5)
			r5 = (D[10][1] * D[10][1])
			r11 = (r8 < 0.0)
			r12 = (r11 and 1.0 or 0.0)
			r11 = (r9 < 0.0)
			r13 = (r11 and 1.0 or 0.0)
			r11 = fma(D[8][3], D[8][3], r7)
			r7 = (r8 > 0.0)
			r8 = (r7 and 1.0 or 0.0)
			r7 = (r2 + r3)
			r14 = (r9 > 0.0)
			r9 = (r14 and 1.0 or 0.0)
			r14 = fma(D[10][2], D[10][2], r5)
			r5 = (r10 < 0.0)
			r15 = (r5 and 1.0 or 0.0)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = (0.0 - r12)
			r12 = (r6 + r8)
			r8 = (r10 > 0.0)
			r10 = (r8 and 1.0 or 0.0)
			r8 = (0.0 - r13)
			r13 = (r8 + r9)
			r9 = A.InitRotateAttr[1]
			r8 = A.InitRotateAttr[2]
			r6 = A.InitRotateAttr[3]
			r16 = (r4 + r2)
			r17 = (0.0 - r15)
			r15 = (r17 + r10)
			r17 = fma(r7, 0.5, (-0.5))
			r7 = (r4 + r3)
			r10 = fma(r16, 0.5, (-0.5))
			r16 = (r13 * 0)
			r13 = (r17 * 0)
			r17 = fma(r7, 0.5, (-0.5))
			r7 = (r10 * 0)
			r10 = sqrt(r11)
			r18 = (r15 * 0)
			r15 = r5
			r19 = fma(r13, 2.0, 0)
			r13 = (r17 * 0)
			r17 = (r12 * 0)
			r12 = fma(r7, 2.0, 0)
			r7 = (r3 + (-0.5))
			r3 = (r19 * r16)
			r20 = (r16 * r8)
			r16 = (r18 * r6)
			r21 = fma(r13, 2.0, 0)
			r13 = sqrt(r5)
			r22 = (r17 * r9)
			r23 = fma(r20, (-2.0), r8)
			r8 = fma(r16, (-2.0), r6)
			r6 = (r2 + (-0.5))
			r2 = fma(r22, (-2.0), r9)
			r22 = (r21 * r18)
			r18 = (r12 * r17)
			r17 = (r4 + (-0.5))
			r9 = fma(r3, (-2.0), r19)
			K[31] = (r10 > 0.0)
			r10 = fma(r6, 1.0471975803375244, r23)
			r23 = fma(r22, (-2.0), r21)
			r21 = fma(r7, 5.235987663269043, r8)
			r7 = A.ScaleAttr[1]
			r8 = A.ScaleAttr[2]
			r22 = A.ScaleAttr[3]
			r6 = fma(r18, (-2.0), r12)
			r12 = fma(r17, 1.9198621511459351, r2)
			r17 = fma(r9, r1, r10)
			r9 = A.ScaleAttr[4]
			r10 = (r1 + D[2][4])
			K[10] = (r13 > 0.0)
			r13 = fma(r23, r1, r21)
			r21 = fma(r6, r1, r12)
			r6 = A.LocalVecAttr[1]
			r12 = A.LocalVecAttr[2]
			r1 = A.LocalVecAttr[3]
			r23 = mn(0.0, r4)
			r4 = (r10 * r10)
			r2 = fma(D[10][3], D[10][3], r14)
			r14 = sin(r13)
			r18 = (r23 + (-0.0))
			r23 = clamp(r18, 0.0, 1.0)
			r18 = cos(r13)
			r13 = sin(r17)
			r19 = r14
			r3 = (r4 * 0)
			r4 = cos(r21)
			r16 = sin(r21)
			r21 = (r23 + r7)
			r7 = (r8 * 1)
			r8 = (r22 * 1)
			r22 = (r3 * 0.5)
			r23 = (r22 * (-1))
			r22 = (r3 * 0.5)
			r20 = (r22 * 0)
			r22 = (r3 * 0.5)
			r3 = (r22 * 0)
			r22 = r20
			r24 = fma(r10, r6, r3)
			r3 = cos(r17)
			K[13] = (r7 * D[3][3])
			r7 = A.LocalPosAttr[1]
			r17 = A.LocalPosAttr[2]
			r6 = A.LocalPosAttr[3]
			r25 = (r21 * 1)
			r21 = (r16 * r18)
			r26 = (r4 * r14)
			r27 = fma(r10, r12, r23)
			r12 = sqrt(r2)
			r23 = (r14 * r16)
			r28 = (r4 * r18)
			K[18] = (r25 * D[3][2])
			r25 = (0.0 - r26)
			K[9] = fma(r13, r21, r25)
			K[11] = (r8 * D[3][4])
			r8 = fma(r10, r1, r20)
			r20 = r24
			if K[31] then
				r1 = rsq(r11)
				r22 = r1
			end
			K[7] = fma(r13, r23, r28)
			K[24] = (r3 * r18)
			K[28] = (r3 * r14)
			if K[10] then
				r14 = rsq(r5)
				r19 = r14
			end
			K[30] = (r3 * r16)
			K[19] = fma(r13, r28, r23)
			K[21] = (r12 > 0.0)
			r12 = (0.0 - r21)
			K[8] = fma(r13, r26, r12)
			if K[31] then
				K[12] = (r22 * D[8][1])
			end
			K[33] = (r3 * r4)
			K[27] = (0.0 - r13)
			r13 = fma(r24, r9, r7)
			if K[21] then
				r7 = rsq(r2)
				r20 = r7
			end
			if K[10] then
				r7 = (r19 * D[8][2])
				r15 = r7
			end
			K[29] = r15
			if (not K[10]) then
				K[29] = 0
			end
			r15 = fma(r27, r9, r17)
			r17 = (r13 * D[4][1])
			r27 = fma(r8, r9, r6)
			r6 = K[29]
			if K[31] then
				r9 = (r22 * D[9][1])
				r6 = r9
			end
			r9 = (r13 * D[5][1])
			K[16] = r6
			if (not K[31]) then
				K[16] = 0
			end
			r6 = fma(r15, D[4][2], r17)
			r17 = (r13 * D[6][1])
			r13 = r17
			r8 = K[16]
			if K[31] then
				K[26] = (r22 * D[10][1])
			end
			if K[10] then
				K[22] = (r19 * D[9][2])
			end
			r22 = fma(r15, D[5][2], r9)
			if K[21] then
				K[32] = (r20 * D[8][3])
			end
			r9 = fma(r27, D[4][3], r6)
			r6 = fma(r15, D[6][2], r17)
			if K[10] then
				r17 = (r19 * D[10][2])
				r13 = r17
			end
			K[23] = r13
			if (not K[10]) then
				K[23] = 0
			end
			if K[21] then
				r13 = (r20 * D[9][3])
				r8 = r13
			end
			K[20] = r8
			if (not K[21]) then
				K[20] = 0
			end
			r8 = fma(r27, D[5][3], r22)
			K[25] = (r9 + D[4][4])
			if K[21] then
				K[17] = (r20 * D[10][3])
			end
			r20 = fma(r27, D[6][3], r6)
			K[15] = (r8 + D[5][4])
			K[14] = (r20 + D[6][4])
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
			r8 = r7
			r9 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[13] * r5)
			r5 = (K[18] * r9)
			r9 = (r6 * K[9])
			r10 = r5
			r11 = (K[11] * r7)
			r7 = (r6 * K[7])
			r12 = fma(r5, K[24], r9)
			r9 = fma(r5, K[28], r7)
			r7 = (r6 * K[30])
			r13 = (0.0 * r6)
			r6 = fma(r11, K[19], r12)
			if K[31] then
				r8 = K[12]
			end
			r12 = r8
			if (not K[31]) then
				r12 = 0
			end
			r8 = fma(r11, K[8], r9)
			r9 = fma(0.0, r5, r13)
			r13 = (0.0 + r6)
			r6 = fma(r5, K[27], r7)
			r7 = r12
			r5 = (0.0 + r8)
			r8 = (r13 * r12)
			r12 = fma(0.0, r11, r9)
			r9 = fma(K[33], r11, r6)
			r11 = fma(r5, K[29], r8)
			r6 = r8
			if K[31] then
				r10 = K[26]
			end
			r8 = r10
			if (not K[31]) then
				r8 = 0
			end
			if K[10] then
				r6 = K[22]
			end
			r10 = r6
			if (not K[10]) then
				r10 = 0
			end
			r6 = (r13 * K[16])
			if K[21] then
				r7 = K[32]
			end
			r14 = r7
			if (not K[21]) then
				r14 = 0
			end
			r7 = (0.0 + r9)
			r9 = r14
			r15 = (r13 * r8)
			r13 = fma(r5, r10, r6)
			r6 = fma(r7, r14, r11)
			r11 = (r12 + 1.0)
			if K[21] then
				r9 = K[17]
			end
			r12 = fma(r5, K[23], r15)
			r5 = r9
			if (not K[21]) then
				r5 = 0
			end
			r9 = fma(r7, K[20], r13)
			r13 = fma(K[25], r11, r6)
			r6 = fma(r7, r5, r12)
			r7 = fma(K[15], r11, r9)
			r9 = (r13 * W[0][1])
			r12 = (r13 * W[1][1])
			r5 = (r13 * W[8][1])
			r15 = fma(K[14], r11, r6)
			r6 = (r13 * W[2][1])
			r11 = fma(r7, W[0][2], r9)
			r9 = fma(r7, W[1][2], r12)
			r12 = fma(r7, W[8][2], r5)
			r5 = fma(r7, W[2][2], r6)
			r6 = fma(r15, W[0][3], r11)
			r11 = (r13 * W[3][1])
			r14 = fma(r15, W[1][3], r9)
			r9 = fma(r15, W[8][3], r12)
			r12 = fma(r15, W[2][3], r5)
			r5 = (r6 + W[0][4])
			r6 = fma(r7, W[3][2], r11)
			r11 = (r14 + W[1][4])
			r14 = (r12 + W[2][4])
			r12 = (r5 * W[7][1])
			r10 = fma(r15, W[3][3], r6)
			r6 = (r5 * W[6][1])
			r5 = (r14 + 0)
			r14 = fma(r11, W[7][2], r12)
			r12 = (r10 + W[3][4])
			r10 = fma(r11, W[6][2], r6)
			r11 = (r13 * W[11][1])
			r6 = (r13 * W[9][1])
			r13 = fma(r5, W[7][3], r14)
			r14 = fma(r5, W[6][3], r10)
			r5 = fma(r7, W[11][2], r11)
			r11 = fma(r7, W[9][2], r6)
			r7 = fma(r12, W[7][4], r13)
			r13 = (1.0 / r7)
			r7 = fma(r12, W[6][4], r14)
			r14 = fma(r15, W[11][3], r5)
			r5 = fma(r15, W[9][3], r11)
			r11 = (r14 + W[11][4])
			r14 = (r5 + W[9][4])
			r5 = (r9 + W[8][4])
			r9 = (r7 * r13)
			r2 = r5
			r4 = r14
			r14 = (r9 * r11)
			r1 = r14
			r3 = r11
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

