-- oink.industries
-- lua source: lua/zarev/vp/za0434/ew0434_bullet__iwa.lua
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
local tobit = H.tobit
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
			r2 = A.RandomAttr[4]
			r3 = A.RandomAttr[2]
			r4 = (D[9][1] * D[9][1])
			r5 = A.RandomAttr[1]
			r6 = (D[8][1] * D[8][1])
			r7 = A.RandomAttr[3]
			r8 = A.ScaleAttr[4]
			r9 = fma(D[9][2], D[9][2], r4)
			r4 = fma(D[8][2], D[8][2], r6)
			r6 = (r2 > 0.5)
			r2 = (D[10][1] * D[10][1])
			r10 = fma(D[10][2], D[10][2], r2)
			r2 = (r5 + r3)
			r11 = (r3 + r7)
			r12 = (r5 + r7)
			r13 = (not r6)
			r6 = (true or r13)
			K[14] = (((r6 and tobit(-1) or 0)) ~= 0)
			r6 = fma(r2, 0.5, (-0.5))
			r2 = A.ScaleAttr[1]
			r13 = A.ScaleAttr[2]
			r14 = A.ScaleAttr[3]
			r15 = fma(r11, 0.5, (-0.5))
			r11 = fma(r12, 0.5, (-0.5))
			r12 = fma(D[8][3], D[8][3], r4)
			r4 = (r3 * 2.0)
			r16 = fma(D[9][3], D[9][3], r9)
			r9 = (r7 > 0.5)
			r17 = (r13 * 1)
			r13 = floor(r4)
			r4 = mn(0.0, r5)
			r18 = (not r9)
			r9 = (true or r18)
			K[37] = (((r9 and tobit(-1) or 0)) ~= 0)
			r9 = (r7 * 2.0)
			r18 = (r14 * 1)
			r14 = floor(r9)
			K[15] = (r17 * D[3][3])
			r17 = (r4 + (-0.0))
			r4 = clamp(r17, 0.0, 1.0)
			r17 = (r11 * 0)
			r11 = (r13 < 0.0)
			r9 = (r11 and 1.0 or 0.0)
			r11 = (r13 > 0.0)
			r13 = (r11 and 1.0 or 0.0)
			r11 = (r4 + r2)
			r2 = (r5 * 2.0)
			r4 = floor(r2)
			r2 = (0.0 - r9)
			r9 = (r2 + r13)
			K[12] = (r18 * D[3][4])
			r18 = (r14 < 0.0)
			r2 = (r18 and 1.0 or 0.0)
			r18 = r16
			r13 = (r14 > 0.0)
			r14 = (r13 and 1.0 or 0.0)
			r13 = (r15 * 0)
			r15 = fma(D[10][3], D[10][3], r10)
			r10 = (0.0 - r2)
			r2 = (r10 + r14)
			r10 = r15
			r14 = sqrt(r15)
			r19 = (r4 < 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = (r4 > 0.0)
			r4 = (r19 and 1.0 or 0.0)
			r19 = fma(r13, 2.0, 0)
			r13 = sqrt(r16)
			r21 = (r6 * 0)
			r6 = (0.0 - r20)
			r20 = (r6 + r4)
			r4 = fma(r21, 2.0, 0)
			r21 = sqrt(r12)
			K[11] = (r14 > 0.0)
			r14 = (r20 * 0)
			K[16] = (r13 > 0.0)
			K[21] = (r21 > 0.0)
			r21 = (r11 * 1)
			r11 = (r9 * 0)
			K[35] = (r21 * D[3][2])
			r21 = (r2 * 0)
			r2 = A.InitRotateAttr[1]
			r9 = A.InitRotateAttr[2]
			r13 = A.InitRotateAttr[3]
			r20 = (r19 * r21)
			r6 = fma(r17, 2.0, 0.17453292012214661)
			r17 = fma(r20, (-2.0), r19)
			r20 = (r4 * r11)
			r19 = (r6 * r14)
			r22 = fma(r20, (-2.0), r4)
			r20 = (r1 + D[2][4])
			r4 = fma(r19, (-2.0), r6)
			r6 = A.LocalVecAttr[1]
			r19 = A.LocalVecAttr[2]
			r23 = A.LocalVecAttr[3]
			r24 = (r11 * r2)
			r11 = (r21 * r9)
			r21 = A.LocalPosAttr[1]
			r25 = A.LocalPosAttr[2]
			r26 = A.LocalPosAttr[3]
			r27 = (r20 * r20)
			r28 = fma(r24, (-2.0), r2)
			r24 = fma(r11, (-2.0), r9)
			r9 = (r14 * r13)
			r14 = (r27 * 0)
			r27 = fma(r9, (-2.0), r13)
			r13 = (r14 * 0.5)
			r9 = (r13 * 0)
			r13 = (r14 * 0.5)
			r11 = (r13 * 0.05000000074505806)
			r13 = (r14 * 0.5)
			r14 = (r13 * 0)
			r13 = (r3 + (-0.5))
			r3 = (r7 + (-0.5))
			r7 = (r5 + (-0.5))
			r2 = fma(r13, 0, r24)
			r24 = fma(r3, 6.2831854820251465, r27)
			r27 = fma(r20, r6, r9)
			r6 = fma(r7, 0, r28)
			r28 = fma(r17, r1, r2)
			r17 = fma(r20, r23, r14)
			r23 = fma(r4, r1, r24)
			r4 = fma(r22, r1, r6)
			r6 = fma(r17, r8, r26)
			r17 = fma(r20, r19, r11)
			r20 = fma(r27, r8, r21)
			r21 = fma(r17, r8, r25)
			r17 = fma(r5, 0, 0)
			r25 = (r20 * D[4][1])
			r8 = sin(r28)
			r27 = cos(r28)
			r28 = cos(r4)
			r19 = sin(r4)
			r4 = cos(r23)
			r11 = fma(r21, D[4][2], r25)
			r25 = (r20 * D[6][1])
			r26 = sin(r23)
			r23 = (r20 * D[5][1])
			if K[16] then
				r20 = rsq(r16)
				r18 = r20
			end
			if K[11] then
				r20 = rsq(r15)
				r10 = r20
			end
			r20 = fma(r21, D[6][2], r25)
			r25 = fma(r21, D[5][2], r23)
			r23 = (r28 * r27)
			r21 = (r8 * r19)
			K[17] = (r4 * r8)
			K[18] = (r4 * r19)
			K[24] = (r4 * r28)
			r15 = (r19 * r27)
			K[19] = (r4 * r27)
			K[26] = fma(r26, r23, r21)
			K[22] = fma(r26, r21, r23)
			r23 = fma(r6, D[6][3], r20)
			r20 = fma(r6, D[4][3], r11)
			r11 = fma(r6, D[5][3], r25)
			r6 = (r28 * r8)
			K[28] = (0.0 - r26)
			r28 = (0.0 - r6)
			K[30] = fma(r26, r15, r28)
			r28 = (0.0 - r15)
			K[31] = fma(r26, r6, r28)
			r26 = (r5 * 1)
			r5 = fma(r1, 0, r17)
			r17 = fma(r26, (-2.0), 1)
			r26 = (0.0 - r5)
			r5 = r17
			if K[21] then
				r17 = rsq(r12)
				r12 = r17
			else
				r12 = 0
			end
			K[23] = sin(r26)
			K[38] = cos(r26)
			r26 = K[38]
			r17 = K[23]
			if K[21] then
				r1 = (r12 * D[10][1])
				r5 = r1
			end
			K[32] = r5
			if (not K[21]) then
				K[32] = 0
			end
			if K[21] then
				r5 = (r12 * D[9][1])
				r26 = r5
			end
			K[13] = r26
			if K[21] then
				K[33] = (r12 * D[8][1])
			end
			if (not K[21]) then
				K[13] = 0
			end
			if K[16] then
				r12 = (r18 * D[10][2])
				r17 = r12
			end
			K[9] = r17
			if K[16] then
				K[10] = (r18 * D[9][2])
			end
			if K[16] then
				K[8] = (r18 * D[8][2])
			end
			if (not K[16]) then
				K[9] = 0
			end
			if K[11] then
				K[7] = (r10 * D[10][3])
			end
			if K[11] then
				K[39] = (r10 * D[9][3])
			end
			if K[11] then
				K[36] = (r10 * D[8][3])
			end
			K[34] = (r20 + D[4][4])
			K[29] = (r11 + D[5][4])
			r11 = (K[34] * W[11][1])
			r20 = (K[34] * W[10][1])
			K[25] = (r23 + D[6][4])
			r23 = fma(K[29], W[11][2], r11)
			r11 = fma(K[29], W[10][2], r20)
			r20 = fma(K[25], W[11][3], r23)
			r23 = fma(K[25], W[10][3], r11)
			r11 = (r20 + W[11][4])
			r20 = (r23 + W[10][4])
			r23 = fma(0.0, r11, r20)
			r10 = fma(0.0, r20, r11)
			r11 = (1.0 / r10)
			r10 = (r23 * r11)
			r11 = (0.0 - W[18][2])
			r23 = fma(r10, W[18][4], r11)
			r11 = (1.0 / r23)
			r23 = (0.0 - W[18][3])
			r10 = fma(r11, r23, (-0.5))
			r23 = (r10 * 0.40000000000000002)
			r10 = clamp(r23, 0.0, 1.0)
			K[27] = (r10 <= 0.0)
			if (not K[27]) then
			else
				K[20] = (W[18][2] * 5.0)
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
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = tu
			r9 = tv
			r10 = (K[15] * r8)
			r8 = r9
			r11 = (K[12] * r7)
			if (not K[14]) then
				r7 = (0.0 - r9)
				r9 = (r7 + 1.0)
				r8 = r9
			end
			r9 = (K[35] * r6)
			r6 = r5
			if (not K[37]) then
				r7 = (0.0 - r5)
				r5 = (r7 + 1.0)
				r6 = r5
			end
			r5 = nx
			r7 = ny
			r12 = nz
			r13 = (r10 * K[28])
			r14 = (r10 * K[24])
			r15 = fma(r9, K[19], r13)
			r13 = (K[24] * r7)
			r7 = (r10 * K[18])
			r16 = (0.0 * r10)
			r10 = fma(r9, K[26], r14)
			r14 = fma(K[26], r5, r13)
			r13 = fma(r9, K[30], r7)
			r7 = fma(0.0, r9, r16)
			r9 = fma(K[17], r11, r15)
			r15 = fma(K[31], r11, r10)
			r10 = fma(0.0, r11, r7)
			r7 = fma(K[22], r11, r13)
			r13 = fma(K[31], r12, r14)
			r14 = fma(1, r8, (-0.5))
			r8 = fma(1, r6, (-0.5))
			r6 = (r14 * K[23])
			r12 = r6
			r6 = r8
			r8 = r13
			r13 = (r14 * K[38])
			r14 = r13
			if K[21] then
				r12 = K[33]
			end
			r13 = r12
			if (not K[21]) then
				r13 = 0
			end
			if K[16] then
				r6 = K[10]
			end
			r12 = r6
			if K[16] then
				r14 = K[8]
			end
			r6 = r14
			if (not K[16]) then
				r12 = 0
			end
			if (not K[16]) then
				r6 = 0
			end
			r14 = (0.0 + r9)
			r9 = (0.0 + r15)
			r15 = (r14 * K[32])
			r11 = (r14 * K[13])
			r16 = (r14 * r13)
			r14 = fma(r9, K[9], r15)
			r13 = fma(r9, r12, r11)
			r12 = r15
			r15 = r11
			if K[11] then
				r12 = K[7]
			end
			r11 = r12
			if K[11] then
				r8 = K[39]
			end
			r12 = r8
			if K[11] then
				r15 = K[36]
			end
			r8 = r15
			if (not K[11]) then
				r11 = 0
			end
			if (not K[11]) then
				r12 = 0
			end
			if (not K[11]) then
				r8 = 0
			end
			r15 = fma(r9, r6, r16)
			r9 = (0.0 + r7)
			r7 = fma(r9, r11, r14)
			r11 = fma(r9, r12, r13)
			r13 = fma(r9, r8, r15)
			r15 = (r10 + 1.0)
			r10 = fma(K[25], r15, r7)
			r7 = fma(K[29], r15, r11)
			r11 = fma(K[34], r15, r13)
			r15 = (r11 * W[11][1])
			r13 = (r11 * W[9][1])
			r8 = (r11 * W[8][1])
			r9 = (r11 * W[10][1])
			r11 = fma(r7, W[9][2], r13)
			r13 = fma(r7, W[8][2], r8)
			r8 = fma(r7, W[11][2], r15)
			r15 = fma(r7, W[10][2], r9)
			r7 = fma(r10, W[9][3], r11)
			r11 = fma(r10, W[8][3], r13)
			r13 = fma(r10, W[11][3], r8)
			r8 = fma(r10, W[10][3], r15)
			r10 = (r7 + W[9][4])
			r7 = (r11 + W[8][4])
			r11 = (r13 + W[11][4])
			r4 = r7
			r2 = r10
			r10 = (r8 + W[10][4])
			r1 = r10
			r3 = r11
			if (not K[27]) then
			else
				r1 = K[20]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

