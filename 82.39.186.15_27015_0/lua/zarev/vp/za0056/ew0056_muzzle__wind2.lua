-- oink.industries
-- lua source: lua/zarev/vp/za0056/ew0056_muzzle__wind2.lua
local H = ...
local abs = H.abs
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36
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
			r4 = (r1 + 0)
			r5 = A.RandomAttr[2]
			r6 = A.ScaleAttr[4]
			r7 = (D[9][1] * D[9][1])
			r8 = (r2 * 1)
			r9 = fma(r4, 0.050000000000000003, r8)
			r4 = A.ScaleAttr[1]
			r8 = A.ScaleAttr[2]
			r10 = A.ScaleAttr[3]
			r11 = fma(D[9][2], D[9][2], r7)
			r7 = floor(r9)
			r12 = (D[8][1] * D[8][1])
			r13 = (D[10][1] * D[10][1])
			r14 = mn(0.0, r2)
			r15 = fma(D[8][2], D[8][2], r12)
			r12 = fma(D[10][2], D[10][2], r13)
			r13 = (r14 + (-0.0))
			r14 = clamp(r13, 0.0, 1.0)
			r13 = fma(D[10][3], D[10][3], r12)
			r12 = (r10 * 1)
			r10 = (r3 * 2.0)
			r16 = (r8 * 1)
			r8 = floor(r10)
			r10 = (r5 * 2.0)
			r17 = floor(r10)
			r10 = (r14 + r4)
			r14 = (r2 * 2.0)
			r4 = (r8 < 0.0)
			r18 = (r4 and 1.0 or 0.0)
			r4 = floor(r14)
			r14 = fma(D[9][3], D[9][3], r11)
			r11 = (r8 > 0.0)
			r8 = (r11 and 1.0 or 0.0)
			r11 = fma(D[8][3], D[8][3], r15)
			r15 = (r17 < 0.0)
			r19 = (r15 and 1.0 or 0.0)
			r15 = (r5 + r3)
			r20 = (r17 > 0.0)
			r17 = (r20 and 1.0 or 0.0)
			r20 = (0.0 - r7)
			r7 = (r9 + r20)
			r20 = (0.0 - r18)
			r18 = (r20 + r8)
			r20 = (r2 + r3)
			r8 = fma(r15, 0.5, (-0.5))
			r15 = (0.0 - r19)
			r19 = (r15 + r17)
			r17 = (r2 + r5)
			r15 = (r4 < 0.0)
			r21 = (r15 and 1.0 or 0.0)
			r15 = fma(r20, 0.5, (-0.5))
			r20 = (r9 * 6.28318548)
			r9 = sqrt(r11)
			r22 = (r8 * 0)
			r8 = sqrt(r13)
			r23 = fma(r17, 0.5, (-0.5))
			r17 = (r4 > 0.0)
			r4 = (r17 and 1.0 or 0.0)
			r17 = r14
			r24 = r11
			r25 = (r23 * 0)
			r23 = (r15 * 0)
			r15 = (0.0 - r21)
			r21 = (r15 + r4)
			r4 = sqrt(r14)
			r15 = fma(r25, 2.0, 0)
			r25 = fma(r22, 2.0, 0)
			r22 = fma(r23, 2.0, 0)
			K[23] = (r8 > 0.0)
			r8 = A.InitRotateAttr[1]
			r23 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r27 = (r19 * 0)
			K[28] = (r9 > 0.0)
			r9 = cos(r20)
			r20 = (r7 >= 0.5)
			r19 = (r20 and 1.0 or 0.0)
			r20 = (r18 * 0)
			r18 = (r21 * 0)
			K[29] = (r4 > 0.0)
			r4 = A.LocalPosAttr[1]
			r21 = A.LocalPosAttr[2]
			r28 = A.LocalPosAttr[3]
			r29 = (r15 * r27)
			r30 = (r1 + D[2][4])
			r31 = fma(r19, (-0.20000000298023224), 0.20000000298023224)
			r19 = fma(r7, (-0.20000000298023224), 1.0)
			r7 = fma(r9, 0.5, 0.5)
			r9 = A.LocalVecAttr[1]
			r32 = A.LocalVecAttr[2]
			r33 = A.LocalVecAttr[3]
			r34 = (r30 * r30)
			r35 = (r25 * r20)
			r36 = fma(r29, (-2.0), r15)
			r15 = fma(r7, (-0.20000000298023224), 1.0)
			r7 = (r34 * 0)
			r34 = (r22 * r18)
			r29 = (r20 * r23)
			r20 = (r18 * r26)
			r18 = (r27 * r8)
			r27 = fma(r35, (-2.0), r25)
			r35 = fma(r34, (-2.0), r22)
			r34 = fma(r29, (-2.0), r23)
			r23 = fma(r20, (-2.0), r26)
			r26 = fma(r18, (-2.0), r8)
			r8 = (r7 * 0.5)
			r18 = (r8 * 0)
			r8 = (r7 * 0.5)
			r20 = (r8 * (-1))
			r8 = (r7 * 0.5)
			r7 = (r8 * 0)
			r8 = (r15 * 1)
			r15 = (r5 + (-0.5))
			if K[29] then
				r5 = rsq(r14)
				r17 = r5
			end
			r5 = (r3 + (-0.5))
			if K[28] then
				r3 = rsq(r11)
				r24 = r3
			end
			r3 = (r2 + (-0.5))
			r2 = abs(r19)
			r19 = (r2 + (-0.0))
			r2 = (0.0 - r31)
			r31 = (r2 + 1.0)
			r2 = fma(r30, r32, r20)
			r20 = fma(r15, 0, r34)
			r15 = fma(r5, 0, r23)
			r5 = fma(r3, 0, r26)
			r3 = fma(0, r19, r8)
			r19 = abs(r31)
			r31 = (r19 + (-0.0))
			r19 = fma(r30, r9, r18)
			r18 = fma(r27, r1, r20)
			r27 = fma(r35, r1, r15)
			r35 = fma(r36, r1, r5)
			r36 = fma(r30, r33, r7)
			r33 = fma(0, r31, r3)
			r31 = fma(r19, r6, r4)
			r19 = fma(r2, r6, r21)
			r2 = (r10 * 1)
			r10 = fma(r36, r6, r28)
			r36 = cos(r27)
			r6 = (r31 * D[4][1])
			r28 = cos(r35)
			r21 = sin(r35)
			r35 = (r33 * r16)
			r16 = sin(r18)
			r4 = (r31 * D[6][1])
			r3 = cos(r18)
			r18 = (r31 * D[5][1])
			r31 = (r33 * r12)
			r12 = sin(r27)
			r27 = (r33 * r2)
			r33 = fma(r19, D[4][2], r6)
			r6 = fma(r19, D[6][2], r4)
			r4 = fma(r19, D[5][2], r18)
			K[25] = (r31 * D[3][4])
			K[24] = (r36 * r28)
			K[8] = (r27 * D[3][2])
			K[7] = (r36 * r21)
			r27 = (r28 * r16)
			r31 = (r28 * r3)
			K[35] = (r35 * D[3][3])
			K[34] = (r36 * r16)
			r35 = (r16 * r21)
			r16 = (r21 * r3)
			r21 = fma(r10, D[6][3], r6)
			r6 = fma(r10, D[4][3], r33)
			r28 = r33
			r33 = K[7]
			if K[23] then
				r18 = rsq(r13)
				r28 = r18
			end
			r18 = fma(r10, D[5][3], r4)
			r4 = (0.0 - r27)
			K[20] = fma(r12, r16, r4)
			K[27] = fma(r12, r31, r35)
			K[18] = (r36 * r3)
			r3 = (0.0 - r16)
			K[19] = fma(r12, r27, r3)
			K[32] = fma(r12, r35, r31)
			K[26] = (0.0 - r12)
			K[12] = (r6 + D[4][4])
			r6 = K[18]
			if K[29] then
				K[16] = (r17 * D[8][2])
			end
			if K[29] then
				K[17] = (r17 * D[10][2])
			end
			if K[29] then
				K[30] = (r17 * D[9][2])
			end
			K[15] = (r18 + D[5][4])
			r18 = (K[12] * W[11][1])
			r17 = (K[12] * W[10][1])
			if K[28] then
				r12 = (r24 * D[8][1])
				r33 = r12
			end
			K[31] = r33
			if (not K[28]) then
				K[31] = 0
			end
			K[33] = (r21 + D[6][4])
			r21 = fma(K[15], W[11][2], r18)
			r18 = fma(K[15], W[10][2], r17)
			r17 = K[31]
			if K[28] then
				K[13] = (r24 * D[10][1])
			end
			if K[28] then
				r33 = (r24 * D[9][1])
				r6 = r33
			end
			K[21] = r6
			if (not K[28]) then
				K[21] = 0
			end
			r6 = fma(K[33], W[11][3], r21)
			r21 = fma(K[33], W[10][3], r18)
			r18 = K[21]
			r33 = (r6 + W[11][4])
			r6 = (r21 + W[10][4])
			r21 = fma(0.0, r6, r33)
			if K[23] then
				r24 = (r28 * D[10][3])
				r18 = r24
			end
			K[9] = r18
			if K[23] then
				K[22] = (r28 * D[8][3])
			end
			if K[23] then
				r18 = (r28 * D[9][3])
				r17 = r18
			end
			r18 = (1.0 / r21)
			K[14] = r17
			r17 = fma(0.0, r33, r6)
			if (not K[23]) then
				K[9] = 0
			end
			if (not K[23]) then
				K[14] = 0
			end
			r6 = (r17 * r18)
			r18 = (0.0 - W[18][2])
			r17 = fma(r6, W[18][4], r18)
			r18 = (1.0 / r17)
			r17 = (0.0 - W[18][3])
			r6 = fma(r18, r17, (-1))
			r17 = (r6 * 0.25)
			r6 = clamp(r17, 0.0, 1.0)
			K[11] = (r6 <= 0.0)
			if (not K[11]) then
			else
				K[10] = (W[18][2] * 5.0)
			end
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
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, (-1.0499999523162842), r6)
			r6 = nx
			r9 = ny
			r10 = nz
			r11 = (K[35] * r5)
			r5 = (K[25] * r7)
			r7 = (K[8] * r8)
			r8 = (K[24] * r9)
			r9 = (r11 * K[26])
			r12 = (r11 * K[7])
			r13 = (r11 * K[24])
			r14 = (0.0 * r11)
			r11 = fma(K[27], r6, r8)
			r6 = fma(r7, K[18], r9)
			r9 = fma(r7, K[20], r12)
			r12 = fma(r7, K[27], r13)
			r8 = fma(0.0, r7, r14)
			r7 = fma(K[34], r5, r6)
			r14 = fma(K[32], r5, r9)
			r15 = fma(K[19], r5, r12)
			r12 = fma(0.0, r5, r8)
			r5 = r9
			r9 = r6
			r6 = r8
			r8 = r13
			if K[29] then
				r5 = K[16]
			end
			r13 = r5
			if K[29] then
				r9 = K[17]
			end
			r5 = r9
			if K[29] then
				r6 = K[30]
			end
			r9 = fma(K[19], r10, r11)
			r10 = r6
			r6 = r9
			if K[28] then
				r8 = K[13]
			end
			r9 = r8
			if (not K[28]) then
				r9 = 0
			end
			if (not K[29]) then
				r13 = 0
			end
			r8 = (0.0 + r7)
			if (not K[29]) then
				r5 = 0
			end
			if (not K[29]) then
				r10 = 0
			end
			r7 = (0.0 + r15)
			r15 = (r8 * r9)
			r9 = (r8 * K[31])
			r11 = (r8 * K[21])
			if K[23] then
				r6 = K[22]
			end
			r8 = r6
			r6 = fma(r7, r5, r15)
			r15 = fma(r7, r13, r9)
			r13 = (0.0 + r14)
			if (not K[23]) then
				r8 = 0
			end
			r14 = fma(r7, r10, r11)
			r10 = (r12 + 1.0)
			r12 = fma(r13, r8, r15)
			r15 = fma(r13, K[9], r6)
			r6 = fma(r13, K[14], r14)
			r14 = fma(K[12], r10, r12)
			r12 = fma(K[33], r10, r15)
			r15 = fma(K[15], r10, r6)
			r6 = (r14 * W[9][1])
			r10 = (r14 * W[8][1])
			r13 = (r14 * W[10][1])
			r8 = fma(r15, W[9][2], r6)
			r6 = fma(r15, W[8][2], r10)
			r10 = fma(r15, W[10][2], r13)
			r13 = fma(r12, W[9][3], r8)
			r8 = fma(r12, W[8][3], r6)
			r6 = (r14 * W[11][1])
			r14 = fma(r12, W[10][3], r10)
			r10 = (r13 + W[9][4])
			r13 = (r8 + W[8][4])
			r8 = fma(r15, W[11][2], r6)
			r15 = (r14 + W[10][4])
			r14 = fma(r12, W[11][3], r8)
			r8 = (r14 + W[11][4])
			r2 = r13
			r3 = r10
			r1 = r15
			r4 = r8
			if (not K[11]) then
			else
				r1 = K[10]
				r2 = 0
				r3 = 0
			end
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

