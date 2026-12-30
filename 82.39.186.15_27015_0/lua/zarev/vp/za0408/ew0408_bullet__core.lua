-- oink.industries
-- lua source: lua/zarev/vp/za0408/ew0408_bullet__core.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35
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
			r8 = (D[9][1] * D[9][1])
			r9 = (D[8][1] * D[8][1])
			r10 = (r1 + 0)
			r11 = (r1 + 0)
			r12 = (r2 * 0)
			r13 = (r2 * 0)
			r14 = fma(D[9][2], D[9][2], r8)
			r8 = fma(D[8][2], D[8][2], r9)
			r9 = fma(r10, 0.25, r12)
			r12 = fma(0.050000000000000003, r11, r13)
			r13 = floor(r9)
			r11 = floor(r12)
			r10 = (D[10][1] * D[10][1])
			r15 = fma(D[10][2], D[10][2], r10)
			r10 = mn(0.0, r2)
			r16 = (r10 + (-0.0))
			r10 = clamp(r16, 0.0, 1.0)
			r16 = (r10 + r5)
			r10 = fma(D[9][3], D[9][3], r14)
			r14 = (r6 * 1)
			r6 = (r3 * 2.0)
			r5 = floor(r6)
			r6 = (r7 * 1)
			r7 = (r4 * 2.0)
			r17 = floor(r7)
			K[9] = (r6 * D[3][4])
			r6 = (r2 + r3)
			r7 = fma(D[8][3], D[8][3], r8)
			r8 = (r2 * 2.0)
			r18 = floor(r8)
			r8 = (r5 < 0.0)
			r19 = (r8 and 1.0 or 0.0)
			r8 = (r5 > 0.0)
			r5 = (r8 and 1.0 or 0.0)
			r8 = (r3 + r4)
			r20 = (r2 + r4)
			r21 = fma(r6, 0.5, (-0.5))
			r6 = fma(D[10][3], D[10][3], r15)
			r15 = sqrt(r6)
			r22 = (0.0 - r19)
			r19 = (r22 + r5)
			r22 = (r17 < 0.0)
			r5 = (r22 and 1.0 or 0.0)
			r22 = fma(r8, 0.5, (-0.5))
			r8 = (r17 > 0.0)
			r17 = (r8 and 1.0 or 0.0)
			r8 = fma(r20, 0.5, (-0.5))
			r20 = (r21 * 0)
			r21 = A.InitRotateAttr[1]
			r23 = A.InitRotateAttr[2]
			r24 = A.InitRotateAttr[3]
			r25 = (r18 < 0.0)
			r26 = (r25 and 1.0 or 0.0)
			r25 = (r22 * 0)
			r22 = (r18 > 0.0)
			r18 = (r22 and 1.0 or 0.0)
			r22 = (0.0 - r5)
			r5 = (r22 + r17)
			r22 = (r8 * 0)
			r8 = fma(r20, 2.0, 0)
			r20 = (0.0 - r26)
			r26 = (r20 + r18)
			r18 = (r19 * 0)
			r19 = sqrt(r10)
			r20 = fma(r25, 2.0, 0.2617993950843811)
			r25 = sqrt(r7)
			r17 = fma(r22, 2.0, 0)
			r22 = (r26 * 0)
			r26 = r10
			r27 = r6
			r28 = (r5 * 0)
			r5 = (r22 * r24)
			r29 = (r18 * r21)
			r30 = (r19 > 0.0)
			r19 = fma(r5, (-2.0), r24)
			r24 = fma(r29, (-2.0), r21)
			r29 = (r28 * r23)
			r21 = (r1 + D[2][4])
			K[10] = (r25 > 0.0)
			r25 = fma(r29, (-2.0), r23)
			r29 = (0.0 - r13)
			r13 = (r9 + r29)
			r29 = (r9 * 6.28318548)
			r9 = (r12 * 6.28318548)
			r23 = (r21 * r21)
			r5 = (0.0 - r11)
			r11 = (r12 + r5)
			r12 = cos(r29)
			r29 = (r23 * 0)
			r23 = cos(r9)
			r9 = (r29 * 0.5)
			r5 = (r9 * (-1))
			r9 = (r29 * 0.5)
			r31 = (r9 * 0)
			r9 = (r29 * 0.5)
			r29 = (r9 * 0)
			r9 = (r13 >= 0.5)
			r32 = (r9 and 1.0 or 0.0)
			r9 = fma(r12, 0.5, 0.5)
			r12 = fma(r23, 0.5, 0.5)
			K[24] = (r15 > 0.0)
			r15 = fma(r32, (-0.40000000596046448), 0.40000000596046448)
			r32 = (r11 >= 0.5)
			r23 = (r32 and 1.0 or 0.0)
			r32 = fma(r12, 0, 1.0)
			r12 = fma(r23, 0, 0)
			r23 = fma(r9, (-0.40000000596046448), 1.0)
			r9 = fma(r13, (-0.40000000596046448), 1.0)
			r13 = fma(r11, 0, 1.0)
			r11 = (r8 * r18)
			r18 = (r20 * r28)
			r28 = (r17 * r22)
			r22 = fma(r11, (-2.0), r8)
			r8 = fma(r28, (-2.0), r17)
			r17 = fma(r18, (-2.0), r20)
			r20 = A.LocalVecAttr[1]
			r18 = A.LocalVecAttr[2]
			r28 = A.LocalVecAttr[3]
			r11 = (r2 + (-0.5))
			r33 = (r3 + (-0.5))
			r34 = (r4 + (-0.5))
			r4 = (r32 * 1)
			r32 = fma(r11, 0, r24)
			r11 = (r23 * 1)
			r23 = A.ScaleAttr[4]
			r24 = fma(r33, 0, r25)
			r25 = fma(r34, 0, r19)
			r34 = abs(r13)
			r13 = (r34 + (-0.0))
			r34 = A.LocalPosAttr[1]
			r19 = A.LocalPosAttr[2]
			r33 = A.LocalPosAttr[3]
			r35 = fma(r21, r20, r29)
			r29 = fma(r21, r18, r5)
			r5 = fma(r21, r28, r31)
			r21 = (0.0 - r12)
			r12 = (r21 + 1.0)
			r21 = fma(0, r13, r4)
			r13 = abs(r12)
			r12 = (r13 + (-0.0))
			r13 = abs(r9)
			r9 = (r13 + (-0.0))
			r13 = fma(0, r12, r21)
			r21 = (0.0 - r15)
			r15 = (r21 + 1.0)
			r21 = fma(r22, r1, r32)
			r22 = fma(r8, r1, r25)
			r8 = fma(r17, r1, r24)
			r17 = fma(r35, r23, r34)
			r35 = fma(r29, r23, r19)
			r19 = fma(r5, r23, r33)
			r5 = fma(0, r9, r11)
			r9 = abs(r15)
			r15 = (r9 + (-0.0))
			r9 = (r13 * r14)
			r14 = fma(0, r15, r5)
			r15 = (r16 * 1)
			r16 = (r14 * r15)
			r15 = (r17 * D[6][1])
			r14 = cos(r22)
			r5 = sin(r8)
			r13 = (r17 * D[4][1])
			r11 = cos(r8)
			r8 = cos(r21)
			r33 = (r17 * D[5][1])
			r17 = sin(r21)
			r21 = fma(r35, D[6][2], r15)
			r15 = fma(r35, D[4][2], r13)
			if r30 then
				r13 = rsq(r10)
				r26 = r13
			end
			r13 = fma(r35, D[5][2], r33)
			if K[24] then
				r33 = rsq(r6)
				r27 = r33
			end
			K[27] = sin(r22)
			K[29] = (r14 * r5)
			K[22] = (r14 * r8)
			r22 = (r5 * r17)
			K[30] = (r14 * r17)
			r33 = (r5 * r8)
			r5 = (r17 * r11)
			r17 = (r8 * r11)
			K[32] = (r14 * r11)
			r14 = fma(r19, D[6][3], r21)
			r21 = fma(r19, D[4][3], r15)
			r15 = fma(r19, D[5][3], r13)
			K[34] = fma(K[27], r17, r22)
			K[25] = fma(K[27], r22, r17)
			r17 = (0.0 - r33)
			K[28] = fma(K[27], r5, r17)
			K[26] = fma(r3, 0, 0)
			r17 = fma(r3, 0, 0.10000000149011612)
			K[23] = (r9 * D[3][3])
			K[20] = (r16 * D[3][2])
			r16 = (0.0 - r5)
			K[19] = fma(K[27], r33, r16)
			K[13] = (0.0 - K[27])
			K[11] = r17
			r17 = K[29]
			r33 = K[19]
			r16 = K[25]
			if K[10] then
				K[33] = rsq(r7)
			end
			r7 = (r2 * 0)
			K[7] = fma(r7, (-2.0), 0)
			if (not K[10]) then
				K[11] = 0
			end
			if r30 then
				r7 = (r26 * D[10][2])
				r17 = r7
			end
			K[21] = r17
			if r30 then
				r17 = (r26 * D[9][2])
				r33 = r17
			end
			K[17] = r33
			if r30 then
				r33 = (r26 * D[8][2])
				r16 = r33
			end
			K[14] = r16
			if (not r30) then
				K[21] = 0
			end
			if (not r30) then
				K[17] = 0
			end
			if (not r30) then
				K[14] = 0
			end
			if K[24] then
				K[8] = (r27 * D[10][3])
			end
			if K[24] then
				r30 = (r27 * D[9][3])
				r16 = r30
			else
				r16 = 1.4012984643248171e-45
			end
			K[18] = r16
			if K[24] then
				K[31] = (r27 * D[8][3])
			end
			if (not K[24]) then
				K[18] = 0
			end
			K[16] = (r21 + D[4][4])
			K[15] = (r15 + D[5][4])
			K[12] = (r14 + D[6][4])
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
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[9] * r7)
			r7 = nx
			r9 = ny
			r10 = nz
			r11 = (0.0 - r9)
			r12 = (K[27] * r11)
			r11 = (K[22] * r9)
			r9 = fma(K[32], r7, r12)
			r12 = fma(K[34], r7, r11)
			r7 = (K[23] * r5)
			r5 = (K[20] * r8)
			r8 = (r7 * K[13])
			r11 = (r7 * K[22])
			r13 = fma(K[29], r10, r9)
			r14 = r9
			r9 = K[26]
			r15 = r13
			if K[10] then
				r14 = K[33]
			end
			r13 = (r7 * K[30])
			r16 = fma(r5, K[32], r8)
			r8 = fma(r5, K[34], r11)
			r11 = fma(K[19], r10, r12)
			r12 = K[7]
			r10 = r11
			r11 = K[11]
			if K[10] then
				r17 = (r14 * D[10][1])
				r11 = r17
			end
			if K[10] then
				r17 = (r14 * D[9][1])
				r9 = r17
			end
			r17 = r9
			if K[10] then
				r9 = (r14 * D[8][1])
				r12 = r9
			end
			r9 = r12
			if (not K[10]) then
				r17 = 0
			end
			if (not K[10]) then
				r9 = 0
			end
			r12 = fma(r5, K[28], r13)
			r13 = fma(K[29], r6, r16)
			r16 = fma(K[19], r6, r8)
			r8 = (0.0 * r7)
			r7 = fma(K[25], r6, r12)
			r12 = fma(0.0, r5, r8)
			r5 = fma(0.0, r6, r12)
			if K[24] then
				r15 = K[8]
			end
			r6 = r15
			if K[24] then
				r10 = K[31]
			end
			r15 = r10
			if (not K[24]) then
				r6 = 0
			end
			if (not K[24]) then
				r15 = 0
			end
			r10 = (0.0 + r13)
			r13 = (r10 * r9)
			r9 = (0.0 + r16)
			r16 = fma(r9, K[14], r13)
			r13 = (r10 * r11)
			r11 = (r10 * r17)
			r17 = fma(r9, K[21], r13)
			r13 = fma(r9, K[17], r11)
			r11 = (0.0 + r7)
			r7 = fma(r11, r6, r17)
			r6 = fma(r11, K[18], r13)
			r13 = fma(r11, r15, r16)
			r15 = (r5 + 1.0)
			r5 = fma(K[16], r15, r13)
			r13 = fma(K[15], r15, r6)
			r6 = (r5 * W[9][1])
			r11 = (r5 * W[10][1])
			r16 = (r5 * W[8][1])
			r17 = (r5 * W[11][1])
			r5 = fma(K[12], r15, r7)
			r7 = fma(r13, W[9][2], r6)
			r6 = fma(r13, W[10][2], r11)
			r11 = fma(r13, W[8][2], r16)
			r16 = fma(r13, W[11][2], r17)
			r17 = fma(r5, W[9][3], r7)
			r7 = fma(r5, W[10][3], r6)
			r6 = fma(r5, W[8][3], r11)
			r11 = fma(r5, W[11][3], r16)
			r16 = (r17 + W[9][4])
			r17 = (r7 + W[10][4])
			r7 = (r6 + W[8][4])
			r6 = (r11 + W[11][4])
			r4 = r7
			r3 = r16
			r1 = r17
			r2 = r6
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

