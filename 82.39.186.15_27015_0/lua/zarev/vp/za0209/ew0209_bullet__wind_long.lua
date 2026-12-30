-- oink.industries
-- lua source: lua/zarev/vp/za0209/ew0209_bullet__wind_long.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31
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
			r8 = mn(0.0, r2)
			r9 = (r2 + r3)
			r10 = (r8 + (-0.0))
			r8 = clamp(r10, 0.0, 1.0)
			r10 = (r3 + r4)
			r11 = (r2 + r4)
			r12 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = (r8 + r5)
			r5 = fma(r11, 0.5, (-0.5))
			r11 = (r6 * 1)
			r6 = (D[9][1] * D[9][1])
			r8 = (D[8][1] * D[8][1])
			r13 = (r7 * 1)
			r7 = (D[10][1] * D[10][1])
			r14 = fma(D[9][2], D[9][2], r6)
			r6 = fma(D[8][2], D[8][2], r8)
			r8 = (r3 * 2.0)
			r15 = floor(r8)
			r8 = fma(D[10][2], D[10][2], r7)
			r7 = fma(D[8][3], D[8][3], r6)
			r6 = (r4 * 2.0)
			r16 = fma(D[10][3], D[10][3], r8)
			r8 = floor(r6)
			r6 = (r5 * 0)
			r5 = fma(D[9][3], D[9][3], r14)
			r14 = sqrt(r7)
			r17 = (r2 * 2.0)
			r18 = (r9 * 0)
			r9 = floor(r17)
			K[10] = (r11 * D[3][3])
			K[26] = (r13 * D[3][4])
			r13 = (r10 * 1)
			r10 = (r15 < 0.0)
			r11 = (r10 and 1.0 or 0.0)
			r10 = (r15 > 0.0)
			r15 = (r10 and 1.0 or 0.0)
			r10 = sqrt(r5)
			K[31] = (r14 > 0.0)
			r14 = r7
			r17 = r5
			r19 = r16
			r20 = (r9 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = (r9 > 0.0)
			r9 = (r20 and 1.0 or 0.0)
			r20 = A.ScaleAttr[4]
			r22 = (r8 < 0.0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = (r8 > 0.0)
			r8 = (r22 and 1.0 or 0.0)
			r22 = sqrt(r16)
			r24 = (0.0 - r11)
			r11 = (r24 + r15)
			r24 = (r10 > 0.0)
			r10 = (0.0 - r21)
			r21 = (r10 + r9)
			r10 = A.InitRotateAttr[1]
			r9 = A.InitRotateAttr[2]
			r15 = A.InitRotateAttr[3]
			r25 = fma(r6, 2.0, 0)
			r6 = (0.0 - r23)
			r23 = (r6 + r8)
			r8 = (r11 * 0)
			r11 = (r21 * 0)
			r21 = fma(r18, 2.0, 0)
			r18 = (r23 * 0)
			r23 = (r12 * 0)
			K[23] = (r13 * D[3][2])
			r13 = (r25 * r11)
			r12 = (r1 + D[2][4])
			K[20] = (r22 > 0.0)
			r22 = fma(r23, 2.0, 0)
			r23 = A.LocalVecAttr[1]
			r6 = A.LocalVecAttr[2]
			r26 = A.LocalVecAttr[3]
			r27 = fma(r13, (-2.0), r25)
			r13 = A.LocalPosAttr[1]
			r25 = A.LocalPosAttr[2]
			r28 = A.LocalPosAttr[3]
			r29 = (r18 * r9)
			r30 = (r8 * r10)
			r31 = (r11 * r15)
			r11 = (r22 * r8)
			r8 = fma(r29, (-2.0), r9)
			r9 = fma(r30, (-2.0), r10)
			r10 = fma(r31, (-2.0), r15)
			r31 = (r4 + (-0.5))
			r4 = (r21 * r18)
			r18 = (r3 + (-0.5))
			r3 = (r2 + (-0.5))
			r2 = fma(r31, 0, r10)
			r10 = fma(r11, (-2.0), r22)
			r22 = fma(r4, (-2.0), r21)
			r4 = fma(r18, 6.2831854820251465, r8)
			r18 = fma(r3, 0, r9)
			r3 = fma(r27, r1, r2)
			r27 = ((-0.15200313166341733) * r12)
			r2 = exp2(r27)
			r27 = fma((-9.4912190572137671), r2, 9.4912190572137671)
			r2 = (0.0 - r27)
			r27 = (r2 + r12)
			r2 = (r27 * 9.9999976158147774)
			r27 = (r2 * 0)
			r2 = (r27 * 0)
			r9 = (r27 * (-1))
			r8 = (r27 * 0)
			r27 = ((-0.15200313166341733) * r12)
			r12 = exp2(r27)
			r27 = fma(r12, (-9.9999976158147774), 9.9999976158147774)
			r12 = fma(r10, r1, r18)
			if K[31] then
				r10 = rsq(r7)
				r14 = r10
			end
			r10 = fma(r22, r1, r4)
			r22 = r14
			if r24 then
				r1 = rsq(r5)
				r17 = r1
			end
			r1 = fma(r27, r23, r2)
			r2 = fma(r27, r26, r8)
			r26 = fma(r27, r6, r9)
			r27 = cos(r3)
			r6 = fma(r1, r20, r13)
			r13 = sin(r3)
			r3 = cos(r12)
			r1 = fma(r26, r20, r25)
			r25 = sin(r12)
			r12 = fma(r2, r20, r28)
			r20 = sin(r10)
			r2 = (r6 * D[6][1])
			r28 = cos(r10)
			r10 = (r6 * D[4][1])
			r26 = (r6 * D[5][1])
			r6 = fma(r1, D[6][2], r2)
			r2 = fma(r1, D[4][2], r10)
			K[16] = (r27 * r3)
			K[17] = (r27 * r25)
			r10 = (r25 * r20)
			r9 = fma(r1, D[5][2], r26)
			r26 = (r3 * r20)
			r1 = (r25 * r28)
			r25 = (r3 * r28)
			K[11] = (r27 * r20)
			K[12] = (r27 * r28)
			K[13] = (0.0 - r13)
			r28 = fma(r12, D[6][3], r6)
			r6 = fma(r12, D[4][3], r2)
			K[29] = fma(r13, r25, r10)
			K[30] = fma(r13, r10, r25)
			r10 = fma(r12, D[5][3], r9)
			r9 = (0.0 - r26)
			K[32] = fma(r13, r1, r9)
			r9 = (0.0 - r1)
			K[28] = fma(r13, r26, r9)
			r26 = r13
			r13 = K[11]
			r9 = r17
			if K[20] then
				r1 = rsq(r16)
				r26 = r1
			end
			r1 = r26
			if K[31] then
				K[25] = (r14 * D[8][1])
			end
			if K[31] then
				K[9] = (r14 * D[9][1])
			end
			if K[31] then
				K[7] = (r14 * D[10][1])
			end
			if r24 then
				r14 = (r17 * D[8][2])
				r22 = r14
			end
			K[15] = r22
			if (not r24) then
				K[15] = 0
			end
			if r24 then
				r22 = (r17 * D[9][2])
				r19 = r22
			end
			K[18] = r19
			if K[20] then
				K[19] = (r26 * D[8][3])
			end
			if (not r24) then
				K[18] = 0
			end
			if r24 then
				r19 = (r17 * D[10][2])
				r13 = r19
			end
			K[22] = r13
			if (not r24) then
				K[22] = 0
			end
			if K[20] then
				r24 = (r26 * D[9][3])
				r9 = r24
			end
			K[8] = r9
			if (not K[20]) then
				K[8] = 0
			end
			K[27] = (r6 + D[4][4])
			if K[20] then
				r6 = (r26 * D[10][3])
				r1 = r6
			end
			K[14] = r1
			if (not K[20]) then
				K[14] = 0
			end
			K[24] = (r10 + D[5][4])
			K[21] = (r28 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[10] * r5)
			r5 = (K[26] * r7)
			r7 = r5
			r9 = (K[23] * r8)
			r8 = (r6 * K[13])
			r10 = fma(r9, K[12], r8)
			r8 = (r6 * K[16])
			r11 = (0.0 * r6)
			r12 = (r6 * K[17])
			r6 = fma(r9, K[29], r8)
			r8 = fma(0.0, r9, r11)
			r11 = fma(r9, K[32], r12)
			r12 = fma(K[11], r5, r10)
			r10 = fma(0.0, r5, r8)
			r9 = fma(K[28], r5, r6)
			r13 = fma(K[30], r5, r11)
			r5 = r11
			r11 = r8
			r8 = r6
			if K[31] then
				r7 = K[25]
			end
			r6 = r7
			if (not K[31]) then
				r6 = 0
			end
			r7 = (0.0 + r12)
			if K[31] then
				r5 = K[9]
			end
			r12 = r5
			if K[31] then
				r11 = K[7]
			end
			r5 = r11
			if (not K[31]) then
				r12 = 0
			end
			r11 = (0.0 + r9)
			r9 = (r7 * r6)
			if (not K[31]) then
				r5 = 0
			end
			if K[20] then
				r8 = K[19]
			end
			r6 = r8
			if (not K[20]) then
				r6 = 0
			end
			r8 = (0.0 + r13)
			r13 = (r7 * r12)
			r12 = fma(r11, K[15], r9)
			r9 = (r7 * r5)
			r5 = (r10 + 1.0)
			r10 = fma(r11, K[18], r13)
			r13 = fma(r8, r6, r12)
			r12 = fma(r11, K[22], r9)
			r11 = fma(r8, K[8], r10)
			r10 = fma(K[27], r5, r13)
			r13 = fma(r8, K[14], r12)
			r8 = fma(K[24], r5, r11)
			r11 = (r10 * W[9][1])
			r12 = fma(K[21], r5, r13)
			r13 = (r10 * W[8][1])
			r5 = fma(r8, W[9][2], r11)
			r11 = (r10 * W[10][1])
			r9 = fma(r8, W[8][2], r13)
			r13 = fma(r12, W[9][3], r5)
			r5 = (r10 * W[11][1])
			r10 = fma(r8, W[10][2], r11)
			r11 = fma(r12, W[8][3], r9)
			r9 = (r13 + W[9][4])
			r13 = fma(r8, W[11][2], r5)
			r8 = fma(r12, W[10][3], r10)
			r10 = (r11 + W[8][4])
			r11 = fma(r12, W[11][3], r13)
			r13 = (r8 + W[10][4])
			r8 = (r11 + W[11][4])
			r3 = r10
			r4 = r9
			r1 = r13
			r2 = r8
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

