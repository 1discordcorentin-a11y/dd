-- oink.industries
-- lua source: lua/zarev/vp/za0430/ew0430_bullet__wind_01.lua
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
			K[26] = fma(D[10][3], D[10][3], r6)
			r6 = (r4 + r3)
			r12 = (r4 + r2)
			r13 = (r4 * 2.0)
			r14 = floor(r13)
			r13 = fma(r8, 0.5, (-0.5))
			r8 = fma(r6, 0.5, (-0.5))
			r6 = fma(r12, 0.5, (-0.5))
			r12 = (r13 * 0)
			r13 = (r8 * 0)
			r8 = (r2 * 2.0)
			r15 = fma(D[8][3], D[8][3], r5)
			r5 = floor(r8)
			r8 = sqrt(r15)
			r16 = (r9 * 1)
			r9 = (r10 * 1)
			r10 = (r3 * 2.0)
			K[14] = (r16 * D[3][3])
			r16 = floor(r10)
			r10 = (r6 * 0)
			K[11] = (r9 * D[3][4])
			r9 = (r5 < 0.0)
			r6 = (r9 and 1.0 or 0.0)
			r9 = mn(0.0, r4)
			r17 = (r5 > 0.0)
			r5 = (r17 and 1.0 or 0.0)
			r17 = (r14 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = (r14 > 0.0)
			r14 = (r17 and 1.0 or 0.0)
			r17 = (r9 + (-0.0))
			r9 = clamp(r17, 0.0, 1.0)
			r17 = (0.0 - r6)
			r6 = (r17 + r5)
			r5 = A.InitRotateAttr[1]
			r17 = A.InitRotateAttr[2]
			r19 = A.InitRotateAttr[3]
			r20 = (r16 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = (0.0 - r18)
			r18 = (r20 + r14)
			r14 = (r16 > 0.0)
			r16 = (r14 and 1.0 or 0.0)
			r14 = (r9 + r7)
			r7 = sqrt(r11)
			r9 = fma(r13, 2.0, 0)
			r13 = (0.0 - r21)
			r21 = (r13 + r16)
			r13 = A.ScaleAttr[4]
			r16 = (r6 * 0)
			r6 = r15
			K[25] = r11
			r11 = fma(r10, 2.0, 0)
			r10 = (r21 * 0)
			r21 = fma(r12, 2.0, 0)
			r12 = (r18 * 0)
			r18 = A.LocalPosAttr[1]
			r20 = A.LocalPosAttr[2]
			r22 = A.LocalPosAttr[3]
			K[29] = (r7 > 0.0)
			r7 = A.LocalVecAttr[1]
			r23 = A.LocalVecAttr[2]
			r24 = A.LocalVecAttr[3]
			r25 = (r11 * r16)
			r26 = (r1 + D[2][4])
			r27 = (r12 * r19)
			K[27] = (r8 > 0.0)
			r8 = (r10 * r17)
			r28 = (r21 * r10)
			r10 = fma(r25, (-2.0), r11)
			r25 = (r26 * r26)
			r11 = (r16 * r5)
			r16 = fma(r8, (-2.0), r17)
			r17 = (r9 * r12)
			r12 = (r2 + (-0.5))
			r2 = fma(r28, (-2.0), r21)
			r21 = (r25 * 0)
			r25 = fma(r11, (-2.0), r5)
			r5 = fma(r17, (-2.0), r9)
			r9 = fma(r12, 0, r16)
			r16 = fma(r27, (-2.0), r19)
			r19 = (r4 + (-0.5))
			r4 = (r3 + (-0.5))
			r3 = (r21 * 0.5)
			r27 = (r3 * (-1))
			r3 = (r21 * 0.5)
			r12 = (r3 * 0)
			r3 = (r21 * 0.5)
			r21 = (r3 * 0)
			r3 = fma(r19, 0, r25)
			if K[27] then
				r25 = rsq(r15)
				r6 = r25
			end
			r25 = fma(r4, 0, r16)
			r16 = fma(r2, r1, r9)
			r9 = fma(r26, r7, r21)
			r21 = fma(r26, r23, r27)
			r23 = fma(r26, r24, r12)
			r24 = sqrt(K[26])
			r26 = fma(r10, r1, r3)
			r3 = fma(r5, r1, r25)
			r1 = (r14 * 1)
			r14 = fma(r9, r13, r18)
			r18 = cos(r16)
			r9 = fma(r21, r13, r20)
			r20 = cos(r26)
			K[23] = (r1 * D[3][2])
			r1 = sin(r26)
			r26 = fma(r23, r13, r22)
			r22 = sin(r3)
			r23 = (r14 * D[4][1])
			r13 = cos(r3)
			r3 = (r14 * D[6][1])
			K[9] = sin(r16)
			r16 = (r14 * D[5][1])
			K[30] = (r24 > 0.0)
			r24 = r6
			if (not K[27]) then
				r24 = 0
			end
			r6 = fma(r9, D[4][2], r23)
			r23 = fma(r9, D[6][2], r3)
			r3 = fma(r9, D[5][2], r16)
			K[24] = r24
			if (not K[29]) then
				K[25] = 0
			end
			K[20] = (r18 * r20)
			K[21] = (r18 * r1)
			r9 = (r22 * r20)
			r16 = (r13 * r20)
			r20 = (r1 * r13)
			r14 = (r1 * r22)
			K[12] = (r18 * r22)
			r22 = fma(r26, D[6][3], r23)
			K[13] = fma(r26, D[4][3], r6)
			r6 = fma(r26, D[5][3], r3)
			r3 = (0.0 - r9)
			K[31] = fma(K[9], r20, r3)
			K[32] = fma(K[9], r14, r16)
			K[33] = fma(K[9], r16, r14)
			K[34] = (r18 * r13)
			r18 = (0.0 - r20)
			K[8] = fma(K[9], r9, r18)
			r9 = K[12]
			if K[30] then
				K[18] = rsq(K[26])
			end
			if K[29] then
				K[28] = rsq(K[25])
			end
			if K[27] then
				r18 = (r24 * D[8][1])
				r9 = r18
			end
			K[19] = (K[13] + D[4][4])
			K[22] = r9
			if K[27] then
				K[7] = (r24 * D[9][1])
			end
			if K[27] then
				r9 = (r24 * D[10][1])
				K[24] = r9
			end
			if (not K[27]) then
				K[22] = 0
			end
			K[16] = (r6 + D[5][4])
			r6 = (K[19] * W[10][1])
			K[17] = (r22 + D[6][4])
			r22 = fma(K[16], W[10][2], r6)
			r6 = (K[19] * W[11][1])
			r9 = fma(K[17], W[10][3], r22)
			r22 = fma(K[16], W[11][2], r6)
			r6 = (r9 + W[10][4])
			r9 = fma(K[17], W[11][3], r22)
			r22 = (r9 + W[11][4])
			r9 = fma(0.0, r6, r22)
			r24 = (1.0 / r9)
			r9 = fma(0.0, r22, r6)
			r22 = (r9 * r24)
			r9 = (0.0 - W[18][2])
			r24 = fma(r22, W[18][4], r9)
			r22 = (1.0 / r24)
			r24 = (0.0 - W[18][3])
			r9 = fma(r22, r24, (-1))
			r22 = (r9 * 0.5)
			r9 = clamp(r22, 0.0, 1.0)
			K[10] = (r9 <= 0.0)
			if (not K[10]) then
			else
				K[15] = (W[18][2] * 5.0)
			end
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[14] * r8)
			r8 = (K[11] * r7)
			r7 = K[26]
			r9 = nx
			r10 = ny
			r11 = (K[23] * r6)
			r6 = (0.0 * r5)
			r12 = (r5 * K[31])
			r13 = (r5 * K[21])
			r14 = (K[21] * r10)
			r10 = (K[32] * r5)
			r5 = fma(r11, K[34], r12)
			r12 = (0.0 - r11)
			r15 = fma(K[9], r12, r13)
			r12 = fma(0.0, r11, r6)
			r6 = fma(K[12], r11, r10)
			r11 = (0.0 - r9)
			r9 = fma(K[9], r11, r14)
			r11 = r14
			r14 = r15
			r10 = r9
			r9 = K[25]
			r13 = K[13]
			if K[30] then
				r11 = K[18]
			end
			r16 = fma(K[33], r8, r5)
			r5 = fma(K[20], r8, r15)
			if K[29] then
				r14 = K[28]
			end
			r15 = (0.0 + r16)
			if K[27] then
				r10 = K[7]
			end
			r16 = r10
			r10 = K[24]
			if (not K[27]) then
				r16 = 0
			end
			r17 = fma(0.0, r8, r12)
			r12 = fma(K[8], r8, r6)
			r8 = (r15 * K[22])
			r6 = (r15 * K[24])
			r18 = (r15 * r16)
			r16 = r12
			if K[29] then
				r15 = (r14 * D[8][2])
				r9 = r15
			end
			if K[29] then
				r15 = (r14 * D[9][2])
				r13 = r15
			end
			r15 = r13
			if K[29] then
				r13 = (r14 * D[10][2])
				r10 = r13
			end
			r13 = r10
			if (not K[29]) then
				r13 = 0
			end
			if (not K[29]) then
				r15 = 0
			end
			r10 = (0.0 + r12)
			r12 = fma(r10, r9, r8)
			r9 = fma(r10, r13, r6)
			r6 = fma(r10, r15, r18)
			r18 = r10
			if K[30] then
				r10 = (r11 * D[8][3])
				r18 = r10
			end
			r10 = r18
			if (not K[30]) then
				r10 = 0
			end
			r18 = (0.0 + r5)
			if K[30] then
				r5 = (r11 * D[10][3])
				r16 = r5
			end
			r5 = r16
			if (not K[30]) then
				r5 = 0
			end
			if K[30] then
				r16 = (r11 * D[9][3])
				r7 = r16
			end
			r16 = r7
			if (not K[30]) then
				r16 = 0
			end
			r7 = fma(r18, r10, r12)
			r10 = (r17 + 1.0)
			r17 = fma(r18, r5, r9)
			r5 = fma(r18, r16, r6)
			r6 = fma(K[19], r10, r7)
			r7 = fma(K[17], r10, r17)
			r17 = fma(K[16], r10, r5)
			r10 = (r6 * W[9][1])
			r5 = (r6 * W[10][1])
			r18 = (r6 * W[8][1])
			r16 = (r6 * W[11][1])
			r6 = fma(r17, W[9][2], r10)
			r10 = fma(r17, W[10][2], r5)
			r5 = fma(r17, W[8][2], r18)
			r18 = fma(r17, W[11][2], r16)
			r17 = fma(r7, W[9][3], r6)
			r6 = fma(r7, W[10][3], r10)
			r10 = fma(r7, W[8][3], r5)
			r5 = fma(r7, W[11][3], r18)
			r7 = (r17 + W[9][4])
			r17 = (r6 + W[10][4])
			r6 = (r10 + W[8][4])
			r10 = (r5 + W[11][4])
			r3 = r6
			r2 = r7
			r1 = r17
			r4 = r10
			if (not K[10]) then
			else
				r1 = K[15]
				r2 = 0
				r3 = 0
			end
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

