-- oink.industries
-- lua source: lua/zarev/vp/za0250/ew0250_end__naka.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29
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
			r2 = A.RandomAttr[3]
			r3 = A.RandomAttr[2]
			r4 = A.RandomAttr[1]
			r5 = (D[9][1] * D[9][1])
			r6 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = (D[8][1] * D[8][1])
			r8 = fma(D[10][2], D[10][2], r6)
			r6 = A.ScaleAttr[1]
			r9 = A.ScaleAttr[2]
			r10 = A.ScaleAttr[3]
			r11 = (r2 * 2.0)
			r12 = floor(r11)
			r11 = (r3 * 2.0)
			r13 = fma(D[8][2], D[8][2], r5)
			r5 = floor(r11)
			r11 = (r4 + r3)
			r14 = (r4 * 2.0)
			r15 = (r4 + r2)
			r16 = floor(r14)
			r14 = fma(r11, 0.5, (-0.5))
			r11 = mn(0.0, r4)
			r17 = fma(r15, 0.5, (-0.5))
			r15 = (r3 + r2)
			r18 = (r12 < 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = fma(D[9][3], D[9][3], r7)
			r7 = (r5 < 0.0)
			r20 = (r7 and 1.0 or 0.0)
			r7 = (r5 > 0.0)
			r5 = (r7 and 1.0 or 0.0)
			r7 = (r11 + (-0.0))
			r11 = clamp(r7, 0.0, 1.0)
			r7 = (r12 > 0.0)
			r12 = (r7 and 1.0 or 0.0)
			r7 = fma(r15, 0.5, (-0.5))
			r15 = (0.0 - r20)
			r20 = (r15 + r5)
			r15 = (0.0 - r19)
			r19 = (r15 + r12)
			r15 = A.InitRotateAttr[1]
			r12 = A.InitRotateAttr[2]
			r5 = A.InitRotateAttr[3]
			r21 = (r16 < 0.0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = (r11 + r6)
			r6 = (r16 > 0.0)
			r16 = (r6 and 1.0 or 0.0)
			r6 = fma(D[8][3], D[8][3], r13)
			r13 = r6
			r11 = r18
			r23 = sqrt(r6)
			r24 = (0.0 - r22)
			r22 = (r24 + r16)
			r24 = (r7 * 0)
			r7 = sqrt(r18)
			r16 = (r14 * 0)
			r14 = (r17 * 0)
			r17 = (r20 * 0)
			r20 = (r19 * 0)
			r19 = fma(r24, 2.0, 0.01745329238474369)
			r24 = fma(r16, 2.0, 0)
			r16 = (r22 * 0)
			r22 = fma(r14, 2.0, 0)
			K[7] = (r23 > 0.0)
			K[29] = (r7 > 0.0)
			r7 = (r24 * r17)
			r23 = (r19 * r20)
			r14 = (r17 * r15)
			r17 = (r16 * r5)
			r25 = (r20 * r12)
			r20 = fma(r7, (-2.0), r24)
			r24 = A.ScaleAttr[4]
			r7 = fma(r23, (-2.0), r19)
			r19 = A.LocalVecAttr[1]
			r23 = A.LocalVecAttr[2]
			r26 = A.LocalVecAttr[3]
			r27 = fma(r14, (-2.0), r15)
			r15 = fma(r17, (-2.0), r5)
			r17 = A.LocalPosAttr[1]
			r5 = A.LocalPosAttr[2]
			r14 = A.LocalPosAttr[3]
			r28 = (r1 + D[2][4])
			r29 = (r22 * r16)
			r16 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r4 = fma(r25, (-2.0), r12)
			r25 = (r3 + (-0.5))
			r3 = (r28 * r28)
			r12 = fma(r29, (-2.0), r22)
			r22 = fma(r16, 0, r15)
			r16 = fma(r2, 0, r27)
			r2 = (r9 * 1)
			r9 = fma(r25, 0, r4)
			r4 = (r3 * 0)
			r3 = fma(r12, r1, r22)
			r12 = (r10 * 1)
			r10 = fma(r20, r1, r16)
			r20 = fma(D[10][3], D[10][3], r8)
			r8 = fma(r7, r1, r9)
			r7 = (r4 * 0.5)
			r1 = (r7 * (-1))
			r7 = (r4 * 0.5)
			r9 = (r7 * 0)
			r7 = (r4 * 0.5)
			r4 = (r7 * 0)
			r7 = cos(r3)
			r16 = fma(r28, r19, r4)
			r4 = sin(r3)
			r3 = cos(r10)
			r19 = (r21 * 1)
			r21 = sin(r10)
			K[13] = (r2 * D[3][3])
			r2 = cos(r8)
			K[33] = (r12 * D[3][4])
			r12 = sin(r8)
			r8 = fma(r28, r26, r9)
			r26 = sqrt(r20)
			r9 = fma(r28, r23, r1)
			r28 = r7
			r23 = r26
			if K[7] then
				r1 = rsq(r6)
				r13 = r1
			end
			r1 = fma(r16, r24, r17)
			r16 = r13
			if K[29] then
				r17 = rsq(r18)
				r11 = r17
			end
			K[10] = (r19 * D[3][2])
			r19 = fma(r8, r24, r14)
			r8 = fma(r9, r24, r5)
			r24 = (r1 * D[4][1])
			K[8] = (r7 * r3)
			r9 = (r3 * r2)
			r5 = (r21 * r12)
			K[30] = (0.0 - r4)
			K[16] = (r7 * r2)
			r14 = (r3 * r12)
			r3 = (r21 * r2)
			K[19] = fma(r4, r9, r5)
			K[20] = (r7 * r12)
			K[21] = (r26 > 0.0)
			K[9] = (r7 * r21)
			r7 = r11
			if K[7] then
				K[12] = (r13 * D[8][1])
			end
			r21 = (0.0 - r3)
			K[32] = fma(r4, r14, r21)
			if K[21] then
				r21 = rsq(r20)
				r28 = r21
			end
			r21 = (0.0 - r14)
			K[22] = fma(r4, r3, r21)
			K[25] = fma(r4, r5, r9)
			if K[29] then
				r5 = (r11 * D[8][2])
				r23 = r5
			end
			K[11] = r23
			if (not K[29]) then
				K[11] = 0
			end
			if K[7] then
				K[31] = (r13 * D[10][1])
			end
			if K[7] then
				r23 = (r13 * D[9][1])
				r16 = r23
			end
			K[15] = r16
			if (not K[7]) then
				K[15] = 0
			end
			if K[21] then
				K[28] = (r28 * D[8][3])
			end
			r16 = (r1 * D[5][1])
			r23 = fma(r8, D[4][2], r24)
			r24 = (r1 * D[6][1])
			r1 = r24
			if K[29] then
				K[27] = (r11 * D[9][2])
			end
			r13 = fma(r8, D[5][2], r16)
			r16 = fma(r19, D[4][3], r23)
			r23 = fma(r8, D[6][2], r24)
			if K[29] then
				r24 = (r11 * D[10][2])
				r1 = r24
			end
			K[24] = r1
			if (not K[29]) then
				K[24] = 0
			end
			if K[21] then
				r1 = (r28 * D[9][3])
				r7 = r1
			end
			K[23] = r7
			if (not K[21]) then
				K[23] = 0
			end
			r7 = fma(r19, D[5][3], r13)
			K[18] = (r16 + D[4][4])
			if K[21] then
				K[26] = (r28 * D[10][3])
			end
			r28 = fma(r19, D[6][3], r23)
			K[17] = (r7 + D[5][4])
			K[14] = (r28 + D[6][4])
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
			r5 = (K[13] * r8)
			r8 = (K[33] * r7)
			r7 = (K[10] * r6)
			r6 = (r5 * K[30])
			r9 = (r5 * K[8])
			r10 = fma(r7, K[16], r6)
			r11 = r6
			r6 = r7
			r12 = r8
			if K[7] then
				r11 = K[12]
			end
			r13 = fma(r7, K[19], r9)
			r9 = r11
			r11 = fma(K[20], r8, r10)
			r10 = (r5 * K[9])
			if (not K[7]) then
				r9 = 0
			end
			r14 = fma(K[32], r8, r13)
			r13 = (0.0 + r11)
			r11 = (0.0 * r5)
			r5 = fma(r7, K[22], r10)
			r10 = (0.0 + r14)
			r14 = (r13 * r9)
			r9 = fma(0.0, r7, r11)
			r7 = fma(K[25], r8, r5)
			r5 = r14
			if K[7] then
				r6 = K[31]
			end
			r11 = r6
			r6 = fma(r10, K[11], r14)
			if K[21] then
				r5 = K[28]
			end
			r14 = r5
			if (not K[21]) then
				r14 = 0
			end
			r5 = (0.0 + r7)
			r7 = fma(0.0, r8, r9)
			if (not K[7]) then
				r11 = 0
			end
			if K[29] then
				r12 = K[27]
			end
			r8 = r12
			if (not K[29]) then
				r8 = 0
			end
			r12 = (r13 * K[15])
			r9 = fma(r5, r14, r6)
			r6 = (r13 * r11)
			r13 = r8
			r11 = fma(r10, r8, r12)
			r8 = (r7 + 1.0)
			if K[21] then
				r13 = K[26]
			end
			r7 = fma(r10, K[24], r6)
			r10 = r13
			if (not K[21]) then
				r10 = 0
			end
			r13 = fma(r5, K[23], r11)
			r11 = fma(K[18], r8, r9)
			r9 = fma(r5, r10, r7)
			r5 = fma(K[17], r8, r13)
			r13 = (r11 * W[11][1])
			r7 = (r11 * W[10][1])
			r10 = (r11 * W[9][1])
			r6 = (r11 * W[8][1])
			r11 = fma(K[14], r8, r9)
			r9 = fma(r5, W[11][2], r13)
			r13 = fma(r5, W[10][2], r7)
			r7 = fma(r5, W[9][2], r10)
			r10 = fma(r5, W[8][2], r6)
			r5 = fma(r11, W[11][3], r9)
			r9 = fma(r11, W[10][3], r13)
			r13 = fma(r11, W[9][3], r7)
			r7 = fma(r11, W[8][3], r10)
			r11 = (r5 + W[11][4])
			r5 = (r9 + W[10][4])
			r9 = (r13 + W[9][4])
			r13 = (r7 + W[8][4])
			r3 = r13
			r4 = r9
			r1 = r5
			r2 = r11
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

