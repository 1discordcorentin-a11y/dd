-- oink.industries
-- lua source: lua/zarev/vp/za0406/ew0406_charge__wind.lua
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
			r11 = (r2 + r3)
			r12 = fma(D[8][3], D[8][3], r5)
			r5 = (r3 + r4)
			r13 = (r2 + r4)
			r14 = fma(r11, 0.5, (-0.5))
			r11 = (r3 * 2.0)
			r15 = floor(r11)
			r11 = fma(r5, 0.5, (-0.5))
			r5 = fma(r13, 0.5, (-0.5))
			r13 = (r2 * 2.0)
			r16 = (r4 * 2.0)
			r17 = floor(r13)
			r13 = floor(r16)
			r16 = (r9 * 2)
			r9 = mn(0.0, r2)
			r18 = (r10 * 2)
			r10 = fma(D[10][3], D[10][3], r6)
			K[19] = (r16 * D[3][3])
			r16 = sqrt(r12)
			r6 = (r9 + (-0.0))
			r9 = clamp(r6, 0.0, 1.0)
			r6 = (r15 < 0.0)
			r19 = (r6 and 1.0 or 0.0)
			r6 = fma(D[9][3], D[9][3], r8)
			r8 = (r15 > 0.0)
			r15 = (r8 and 1.0 or 0.0)
			r8 = (r17 < 0.0)
			r20 = (r8 and 1.0 or 0.0)
			r8 = (r9 + r7)
			r7 = (r17 > 0.0)
			r17 = (r7 and 1.0 or 0.0)
			r7 = (0.0 - r19)
			r19 = (r7 + r15)
			r7 = A.InitRotateAttr[1]
			r15 = A.InitRotateAttr[2]
			r9 = A.InitRotateAttr[3]
			r21 = (r13 < 0.0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = (r13 > 0.0)
			r13 = (r21 and 1.0 or 0.0)
			K[28] = (r18 * D[3][4])
			r18 = (0.0 - r20)
			r20 = (r18 + r17)
			r18 = r12
			r12 = r6
			K[11] = (r16 > 0.0)
			r16 = (r19 * 0)
			r19 = sqrt(r6)
			r17 = (r14 * 0)
			r14 = sqrt(r10)
			r21 = (r20 * 0)
			r20 = (0.0 - r22)
			r22 = (r20 + r13)
			r13 = (r11 * 0)
			r11 = (r5 * 0)
			r5 = fma(r17, 2.0, 0)
			r17 = A.ScaleAttr[4]
			r20 = (r4 + (-0.5))
			r4 = fma(r13, 2.0, 0)
			r13 = fma(r11, 2.0, 0)
			K[33] = (r19 > 0.0)
			r19 = A.LocalVecAttr[1]
			r11 = A.LocalVecAttr[2]
			r23 = A.LocalVecAttr[3]
			r24 = (r5 * r16)
			r25 = (r22 * 0)
			r22 = (r1 + D[2][4])
			K[16] = (r14 > 0.0)
			r14 = A.LocalPosAttr[1]
			r26 = A.LocalPosAttr[2]
			r27 = A.LocalPosAttr[3]
			r28 = (r21 * r9)
			r29 = (r13 * r21)
			r21 = fma(r24, (-2.0), r5)
			r5 = (r16 * r7)
			r16 = fma(r28, (-2.0), r9)
			r28 = (r4 * r25)
			r9 = (r25 * r15)
			r25 = fma(r29, (-2.0), r13)
			r29 = fma(r5, (-2.0), r7)
			r5 = fma(r20, 0.78539818525314331, r16)
			r20 = fma(r28, (-2.0), r4)
			r4 = fma(r9, (-2.0), r15)
			r9 = (r2 + (-0.5))
			r2 = (r3 + (-0.5))
			r3 = ((-0.15200313166341733) * r22)
			r15 = exp2(r3)
			r3 = fma((-9.4912190572137671), r15, 9.4912190572137671)
			r15 = (0.0 - r3)
			r3 = (r15 + r22)
			r15 = (r3 * 9.9999976158147774)
			r3 = (r15 * 0)
			r15 = (r3 * 0)
			r28 = (r3 * (-1))
			r16 = (r3 * 0)
			r3 = ((-0.15200313166341733) * r22)
			r22 = exp2(r3)
			r3 = fma(r22, (-9.9999976158147774), 9.9999976158147774)
			r22 = fma(r9, 0.78539818525314331, r29)
			r29 = fma(r2, 6.2831854820251465, r4)
			r4 = fma(r25, r1, r5)
			r5 = fma(r3, r19, r15)
			r19 = fma(r3, r11, r28)
			r28 = fma(r3, r23, r16)
			r23 = fma(r21, r1, r22)
			r21 = fma(r20, r1, r29)
			r20 = (r8 * 2)
			r8 = fma(r5, r17, r14)
			r14 = cos(r4)
			r5 = fma(r19, r17, r26)
			r26 = cos(r23)
			r19 = sin(r23)
			K[29] = (r20 * D[3][2])
			r20 = sin(r4)
			r23 = (r8 * D[6][1])
			r29 = sin(r21)
			r1 = (r8 * D[5][1])
			r22 = cos(r21)
			r21 = (r8 * D[4][1])
			r8 = r4
			r4 = r22
			if K[33] then
				r16 = rsq(r6)
				r8 = r16
			end
			r16 = fma(r28, r17, r27)
			if (not K[11]) then
				r18 = 0
			end
			r28 = fma(r5, D[6][2], r23)
			r23 = fma(r5, D[5][2], r1)
			r1 = fma(r5, D[4][2], r21)
			K[17] = r18
			r5 = r23
			r21 = r28
			if (not K[33]) then
				r12 = 0
			end
			K[21] = (r14 * r26)
			K[22] = (r14 * r19)
			K[23] = (0.0 - r20)
			r17 = (r26 * r29)
			r27 = (r26 * r22)
			r26 = (r19 * r29)
			r6 = (r19 * r22)
			K[13] = (r14 * r22)
			K[14] = r12
			if K[11] then
				r12 = rsq(r18)
				r4 = r12
			end
			K[34] = (r14 * r29)
			K[7] = fma(r20, r27, r26)
			r29 = (0.0 - r17)
			K[8] = fma(r20, r6, r29)
			r29 = (0.0 - r6)
			K[25] = fma(r20, r17, r29)
			K[27] = fma(r20, r26, r27)
			r27 = K[25]
			if K[11] then
				K[12] = (r4 * D[8][1])
			end
			if K[11] then
				r20 = (r4 * D[9][1])
				K[17] = r20
			end
			if K[16] then
				r20 = rsq(r10)
				r27 = r20
			end
			if K[11] then
				K[18] = (r4 * D[10][1])
			end
			if K[33] then
				r4 = (r8 * D[8][2])
				K[14] = r4
			end
			r4 = fma(r16, D[4][3], r1)
			if K[33] then
				K[35] = (r8 * D[9][2])
			end
			if K[16] then
				K[32] = (r27 * D[8][3])
			end
			r1 = fma(r16, D[6][3], r28)
			if K[33] then
				K[9] = (r8 * D[10][2])
			end
			r8 = fma(r16, D[5][3], r23)
			K[26] = (r4 + D[4][4])
			if K[16] then
				r4 = (r27 * D[9][3])
				r5 = r4
			end
			K[30] = r5
			if (not K[16]) then
				K[30] = 0
			end
			if K[16] then
				r5 = (r27 * D[10][3])
				r21 = r5
			end
			K[24] = (r8 + D[5][4])
			r8 = (K[26] * W[11][1])
			r5 = (K[26] * W[10][1])
			K[20] = r21
			if (not K[16]) then
				K[20] = 0
			end
			K[31] = (r1 + D[6][4])
			r1 = fma(K[24], W[11][2], r8)
			r8 = fma(K[24], W[10][2], r5)
			r5 = fma(K[31], W[11][3], r1)
			r1 = fma(K[31], W[10][3], r8)
			r8 = (r5 + W[11][4])
			r5 = (r1 + W[10][4])
			r1 = fma(0.0, r5, r8)
			r21 = fma(0.0, r8, r5)
			r8 = (1.0 / r1)
			r1 = (r21 * 0)
			r5 = (0.0 - r8)
			r27 = fma(r1, r5, 0)
			r5 = (0.0 - r27)
			r27 = (r21 + r5)
			r21 = (r8 * r27)
			r8 = (0.0 - W[18][2])
			r27 = fma(r21, W[18][4], r8)
			r8 = (1.0 / r27)
			r27 = (0.0 - W[18][3])
			r21 = fma(r8, r27, (-0.099999986588954926))
			r27 = (r21 * 0.20408163209450042)
			r21 = clamp(r27, 0.0, 1.0)
			K[15] = (r21 <= 0.0)
			if (not K[15]) then
			else
				K[10] = (W[18][2] * 5.0)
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
			r8 = fma(0.5, 0.20000000298023224, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[19] * r5)
			r5 = (K[28] * r7)
			r7 = (K[29] * r8)
			r8 = r7
			r9 = (r6 * K[23])
			r10 = (r6 * K[21])
			r11 = (r6 * K[22])
			r12 = fma(r7, K[13], r9)
			r9 = (0.0 * r6)
			r6 = fma(r7, K[7], r10)
			r13 = fma(r7, K[8], r11)
			r14 = fma(r5, K[34], r12)
			r15 = r11
			r11 = r12
			r12 = r10
			if K[11] then
				r15 = K[12]
			end
			r10 = r15
			if (not K[11]) then
				r10 = 0
			end
			r15 = r10
			r16 = fma(K[25], r5, r6)
			if K[11] then
				r11 = K[18]
			end
			r6 = (0.0 + r14)
			r14 = r11
			if (not K[11]) then
				r14 = 0
			end
			r11 = fma(0.0, r7, r9)
			r7 = fma(K[27], r5, r13)
			r13 = (0.0 + r16)
			r16 = (r6 * r10)
			r10 = (r6 * K[17])
			r9 = (r6 * r14)
			r6 = fma(0.0, r5, r11)
			if K[33] then
				r12 = K[35]
			end
			r5 = r12
			if K[16] then
				r15 = K[32]
			end
			r12 = fma(r13, K[14], r16)
			r16 = r15
			if (not K[33]) then
				r5 = 0
			end
			if (not K[16]) then
				r16 = 0
			end
			r15 = (0.0 + r7)
			if K[33] then
				r8 = K[9]
			end
			r7 = r8
			if (not K[33]) then
				r7 = 0
			end
			r8 = fma(r13, r5, r10)
			r5 = fma(r15, r16, r12)
			r12 = (r6 + 1.0)
			r6 = fma(r13, r7, r9)
			r9 = fma(r15, K[30], r8)
			r8 = fma(K[26], r12, r5)
			r5 = fma(r15, K[20], r6)
			r15 = fma(K[24], r12, r9)
			r9 = (r8 * W[0][1])
			r6 = (r8 * W[2][1])
			r13 = fma(K[31], r12, r5)
			r12 = (r8 * W[1][1])
			r5 = fma(r15, W[0][2], r9)
			r9 = fma(r15, W[2][2], r6)
			r6 = fma(r15, W[1][2], r12)
			r12 = fma(r13, W[0][3], r5)
			r5 = (r8 * W[3][1])
			r7 = fma(r13, W[2][3], r9)
			r9 = fma(r13, W[1][3], r6)
			r6 = (r12 + W[0][4])
			r12 = fma(r15, W[3][2], r5)
			r5 = (r7 + W[2][4])
			r7 = (r9 + W[1][4])
			r9 = (r6 * W[7][1])
			r16 = fma(r13, W[3][3], r12)
			r12 = (r5 + 0)
			r5 = (r6 * W[6][1])
			r6 = fma(r7, W[7][2], r9)
			r9 = (r16 + W[3][4])
			r16 = fma(r7, W[6][2], r5)
			r7 = (r8 * W[11][1])
			r5 = fma(r12, W[7][3], r6)
			r6 = (r8 * W[9][1])
			r10 = (r8 * W[8][1])
			r8 = fma(r12, W[6][3], r16)
			r12 = fma(r15, W[11][2], r7)
			r7 = fma(r9, W[7][4], r5)
			r5 = fma(r15, W[9][2], r6)
			r6 = (1.0 / r7)
			r7 = fma(r15, W[8][2], r10)
			r10 = fma(r9, W[6][4], r8)
			r8 = fma(r13, W[11][3], r12)
			r12 = fma(r13, W[9][3], r5)
			r5 = fma(r13, W[8][3], r7)
			r7 = (r8 + W[11][4])
			r8 = (r12 + W[9][4])
			r12 = (r10 * r6)
			r6 = (r5 + W[8][4])
			r5 = (r12 * r7)
			r3 = r6
			r4 = r8
			r1 = r5
			r2 = r7
			if (not K[15]) then
			else
				r1 = K[10]
				r3 = 0
				r4 = 0
			end
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

