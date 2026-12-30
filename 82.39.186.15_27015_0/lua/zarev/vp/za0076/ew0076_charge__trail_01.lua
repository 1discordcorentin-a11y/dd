-- oink.industries
-- lua source: lua/zarev/vp/za0076/ew0076_charge__trail_01.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30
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
			r7 = (D[10][1] * D[10][1])
			r8 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[8][2], D[8][2], r6)
			r6 = fma(D[10][2], D[10][2], r7)
			r7 = A.ScaleAttr[1]
			r9 = A.ScaleAttr[2]
			r10 = A.ScaleAttr[3]
			r11 = fma(D[9][3], D[9][3], r8)
			r8 = (r2 + r3)
			r12 = (r3 + r4)
			r13 = fma(r8, 0.5, (-0.5))
			r8 = (r2 + r4)
			r14 = (r3 * 2.0)
			r15 = floor(r14)
			r14 = fma(r12, 0.5, (-0.5))
			r12 = fma(r8, 0.5, (-0.5))
			r8 = (r4 * 2.0)
			r16 = fma(D[8][3], D[8][3], r5)
			r5 = floor(r8)
			r8 = (r2 * 2.0)
			r17 = floor(r8)
			r8 = mn(0.0, r2)
			r18 = (r10 * 1)
			r10 = (r9 * 1)
			r9 = (r15 > 0.0)
			r19 = (r9 and 1.0 or 0.0)
			r9 = (r8 + (-0.0))
			r8 = clamp(r9, 0.0, 1.0)
			r9 = fma(D[10][3], D[10][3], r6)
			r6 = (r15 < 0.0)
			r15 = (r6 and 1.0 or 0.0)
			K[17] = (r18 * D[3][4])
			K[12] = (r10 * D[3][3])
			r10 = (r5 < 0.0)
			r18 = (r10 and 1.0 or 0.0)
			r10 = (r8 + r7)
			r7 = sqrt(r9)
			r8 = (r5 > 0.0)
			r5 = (r8 and 1.0 or 0.0)
			r8 = sqrt(r11)
			r6 = (r17 < 0.0)
			r20 = (r6 and 1.0 or 0.0)
			r6 = (0.0 - r15)
			r15 = (r6 + r19)
			r6 = (r17 > 0.0)
			r17 = (r6 and 1.0 or 0.0)
			r6 = (r13 * 0)
			r13 = A.InitRotateAttr[1]
			r19 = A.InitRotateAttr[2]
			r21 = A.InitRotateAttr[3]
			r22 = (0.0 - r18)
			r18 = (r22 + r5)
			r5 = sqrt(r16)
			r22 = (r14 * 0)
			r14 = r16
			r23 = (0.0 - r20)
			r20 = (r23 + r17)
			r23 = (r12 * 0)
			r12 = fma(r22, 2.0, 0)
			r22 = (r15 * 0)
			K[10] = (r5 > 0.0)
			r5 = fma(r6, 2.0, 0)
			r6 = (r18 * 0)
			r18 = fma(r23, 2.0, 0)
			r23 = A.ScaleAttr[4]
			K[25] = (r8 > 0.0)
			r8 = (r5 * r22)
			r15 = (r20 * 0)
			r20 = (r22 * r13)
			r22 = A.LocalPosAttr[1]
			r17 = A.LocalPosAttr[2]
			r24 = A.LocalPosAttr[3]
			K[27] = (r7 > 0.0)
			r7 = A.LocalVecAttr[1]
			r25 = A.LocalVecAttr[2]
			r26 = A.LocalVecAttr[3]
			r27 = (r1 + D[2][4])
			r28 = (r6 * r19)
			r29 = (r15 * r21)
			r30 = fma(r20, (-2.0), r13)
			r13 = fma(r8, (-2.0), r5)
			r8 = (r12 * r6)
			r6 = (r27 * r27)
			r5 = fma(r28, (-2.0), r19)
			r28 = fma(r29, (-2.0), r21)
			r29 = (r2 + (-0.5))
			r2 = (r3 + (-0.5))
			r3 = (r18 * r15)
			r15 = (r4 + (-0.5))
			r4 = (r6 * 0)
			r6 = fma(r8, (-2.0), r12)
			r8 = fma(r29, 1.9198621511459351, r30)
			r30 = fma(r2, 1.0471975803375244, r5)
			r5 = fma(r3, (-2.0), r18)
			r3 = fma(r15, 5.235987663269043, r28)
			r15 = (r4 * 0.5)
			r28 = (r15 * (-1))
			r15 = (r4 * 0.5)
			r18 = (r15 * 0)
			r15 = (r4 * 0.5)
			r4 = (r15 * 0)
			r15 = fma(r5, r1, r3)
			if K[10] then
				r5 = rsq(r16)
				r14 = r5
			end
			r5 = fma(r13, r1, r8)
			r13 = (r10 * 1)
			r10 = fma(r6, r1, r30)
			r6 = fma(r27, r7, r4)
			r4 = fma(r27, r25, r28)
			r28 = fma(r27, r26, r18)
			K[7] = (r13 * D[3][2])
			r13 = sin(r15)
			r27 = cos(r15)
			r15 = fma(r6, r23, r22)
			r6 = sin(r5)
			r22 = cos(r5)
			r5 = fma(r4, r23, r17)
			r4 = cos(r10)
			r17 = sin(r10)
			r10 = fma(r28, r23, r24)
			r23 = (r15 * D[6][1])
			r24 = (r15 * D[5][1])
			r28 = (r15 * D[4][1])
			r15 = fma(r5, D[6][2], r23)
			r23 = (r27 * r6)
			r18 = (r13 * r22)
			r26 = (r13 * r6)
			r25 = (r22 * r27)
			r7 = fma(r5, D[5][2], r24)
			K[32] = (r4 * r6)
			K[34] = (r4 * r27)
			r27 = (0.0 - r18)
			K[18] = fma(r17, r23, r27)
			r27 = fma(r5, D[4][2], r28)
			K[20] = fma(r17, r26, r25)
			K[23] = (r4 * r13)
			r28 = r13
			r13 = r17
			r5 = r25
			if K[25] then
				r6 = rsq(r11)
				r28 = r6
			end
			r6 = (0.0 - r23)
			K[33] = fma(r17, r18, r6)
			K[35] = fma(r17, r25, r26)
			K[28] = (r4 * r22)
			if K[10] then
				K[26] = (r14 * D[8][1])
			end
			K[29] = (0.0 - r17)
			if K[27] then
				r17 = rsq(r9)
				r13 = r17
			end
			if K[10] then
				K[11] = (r14 * D[9][1])
			end
			if K[10] then
				K[21] = (r14 * D[10][1])
			end
			if K[25] then
				K[30] = (r28 * D[8][2])
			end
			if K[25] then
				K[24] = (r28 * D[9][2])
			end
			r14 = fma(r10, D[4][3], r27)
			if K[27] then
				K[22] = (r13 * D[8][3])
			end
			if K[25] then
				r27 = (r28 * D[10][2])
				r5 = r27
			end
			K[16] = r5
			if (not K[25]) then
				K[16] = 0
			end
			r5 = fma(r10, D[5][3], r7)
			K[14] = (r14 + D[4][4])
			if K[27] then
				K[19] = (r13 * D[9][3])
			end
			K[13] = (r5 + D[5][4])
			r5 = fma(r10, D[6][3], r15)
			if K[27] then
				K[9] = (r13 * D[10][3])
			end
			r13 = (K[14] * W[11][1])
			r10 = (K[14] * W[10][1])
			K[31] = (r5 + D[6][4])
			r5 = fma(K[13], W[11][2], r13)
			r13 = fma(K[13], W[10][2], r10)
			r10 = fma(K[31], W[11][3], r5)
			r5 = fma(K[31], W[10][3], r13)
			r13 = (r10 + W[11][4])
			r10 = (r5 + W[10][4])
			r5 = fma(0.0, r10, r13)
			r15 = fma(0.0, r13, r10)
			r13 = (1.0 / r5)
			r5 = (r15 * 0)
			r10 = (0.0 - r13)
			r14 = fma(r5, r10, 0)
			r10 = (0.0 - r14)
			r14 = (r15 + r10)
			r15 = (r13 * r14)
			r13 = (0.0 - W[18][2])
			r14 = fma(r15, W[18][4], r13)
			r13 = (1.0 / r14)
			r14 = (0.0 - W[18][3])
			r15 = fma(r13, r14, 0)
			r13 = (r15 * 0.16666666666666666)
			r15 = clamp(r13, 0.0, 1.0)
			K[15] = (r15 <= 0.0)
			if (not K[15]) then
			else
				K[8] = (W[18][2] * 5.0)
			end
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16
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
			r6 = (K[17] * r7)
			r7 = (K[12] * r5)
			r5 = (K[7] * r8)
			r8 = (0.0 * r7)
			r9 = (r7 * K[32])
			r10 = r8
			r11 = r9
			r12 = (r7 * K[18])
			r13 = (r7 * K[20])
			r7 = fma(0.0, r5, r8)
			r8 = fma(r5, K[34], r12)
			r12 = r13
			r14 = r8
			r15 = r7
			if K[10] then
				r10 = K[26]
			end
			r16 = fma(r5, K[23], r13)
			r13 = fma(r5, K[29], r9)
			r5 = r10
			if (not K[10]) then
				r5 = 0
			end
			r10 = r5
			if K[10] then
				r12 = K[11]
			end
			r9 = fma(K[35], r6, r8)
			r8 = r12
			if (not K[10]) then
				r8 = 0
			end
			r12 = fma(K[33], r6, r16)
			if K[10] then
				r11 = K[21]
			end
			r16 = r11
			if K[25] then
				r14 = K[30]
			end
			r11 = fma(K[28], r6, r13)
			r13 = (0.0 + r9)
			r9 = r14
			if (not K[25]) then
				r9 = 0
			end
			r14 = (0.0 + r12)
			r12 = fma(0.0, r6, r7)
			r6 = r9
			if (not K[10]) then
				r16 = 0
			end
			if K[25] then
				r15 = K[24]
			end
			r7 = (r13 * r5)
			r5 = (r13 * r8)
			r8 = r15
			if (not K[25]) then
				r8 = 0
			end
			if K[27] then
				r10 = K[22]
			end
			r15 = r10
			if (not K[27]) then
				r15 = 0
			end
			r10 = fma(r14, r9, r7)
			r9 = (0.0 + r11)
			r11 = r15
			r7 = (r13 * r16)
			r16 = fma(r14, r8, r5)
			if K[27] then
				r6 = K[19]
			end
			r5 = fma(r9, r15, r10)
			r15 = r6
			if (not K[27]) then
				r15 = 0
			end
			r6 = (r12 + 1.0)
			r12 = fma(r14, K[16], r7)
			if K[27] then
				r11 = K[9]
			end
			r14 = r11
			if (not K[27]) then
				r14 = 0
			end
			r11 = fma(r9, r15, r16)
			r15 = fma(K[14], r6, r5)
			r5 = fma(r9, r14, r12)
			r14 = fma(K[13], r6, r11)
			r11 = (r15 * W[0][1])
			r12 = (r15 * W[9][1])
			r9 = fma(K[31], r6, r5)
			r6 = (r15 * W[1][1])
			r5 = (r15 * W[2][1])
			r16 = fma(r14, W[0][2], r11)
			r11 = (r15 * W[8][1])
			r7 = fma(r14, W[1][2], r6)
			r6 = fma(r14, W[2][2], r5)
			r5 = fma(r9, W[0][3], r16)
			r16 = (r15 * W[3][1])
			r10 = fma(r9, W[1][3], r7)
			r7 = fma(r9, W[2][3], r6)
			r6 = (r5 + W[0][4])
			r5 = fma(r14, W[3][2], r16)
			r16 = fma(r14, W[8][2], r11)
			r11 = (r10 + W[1][4])
			r10 = (r7 + W[2][4])
			r7 = (r6 * W[7][1])
			r8 = fma(r9, W[3][3], r5)
			r5 = (r6 * W[6][1])
			r6 = (r10 + 0)
			r10 = fma(r11, W[7][2], r7)
			r7 = (r8 + W[3][4])
			r8 = fma(r11, W[6][2], r5)
			r5 = (r15 * W[11][1])
			r15 = fma(r14, W[9][2], r12)
			r12 = fma(r6, W[7][3], r10)
			r10 = fma(r9, W[8][3], r16)
			r16 = fma(r6, W[6][3], r8)
			r6 = fma(r14, W[11][2], r5)
			r14 = fma(r7, W[7][4], r12)
			r12 = fma(r9, W[9][3], r15)
			r15 = (1.0 / r14)
			r14 = fma(r7, W[6][4], r16)
			r16 = fma(r9, W[11][3], r6)
			r9 = (r12 + W[9][4])
			r12 = (r16 + W[11][4])
			r16 = (r10 + W[8][4])
			r10 = (r14 * r15)
			r14 = (r10 * r12)
			r2 = r16
			r4 = r9
			r1 = r14
			r3 = r12
			if (not K[15]) then
			else
				r1 = K[8]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

