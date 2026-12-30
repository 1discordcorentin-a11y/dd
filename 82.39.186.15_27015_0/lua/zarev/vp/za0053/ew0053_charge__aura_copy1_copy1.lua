-- oink.industries
-- lua source: lua/zarev/vp/za0053/ew0053_charge__aura_copy1_copy1.lua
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
			r2 = A.RandomAttr[1]
			r3 = A.RandomAttr[2]
			r4 = A.RandomAttr[3]
			r5 = A.ScaleAttr[1]
			r6 = A.ScaleAttr[2]
			r7 = A.ScaleAttr[3]
			r8 = mn(0.0, r2)
			r9 = (r2 * 2.0)
			r10 = floor(r9)
			r9 = (r2 + r3)
			r11 = (r3 + r4)
			r12 = (r2 + r4)
			r13 = fma(r9, 0.5, (-0.5))
			r9 = fma(r11, 0.5, (-0.5))
			r11 = fma(r12, 0.5, (-0.5))
			r12 = (r8 + (-0.0))
			r8 = clamp(r12, 0.0, 1.0)
			r12 = (r13 * 0)
			r13 = (D[9][1] * D[9][1])
			r14 = (r6 * 1)
			r6 = (r3 * 2.0)
			r15 = (r7 * 1)
			r7 = floor(r6)
			r6 = (r8 + r5)
			r8 = fma(D[9][2], D[9][2], r13)
			r13 = (r4 * 2.0)
			r5 = floor(r13)
			r13 = (D[8][1] * D[8][1])
			r16 = (D[10][1] * D[10][1])
			r17 = (r10 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = (r10 > 0.0)
			r10 = (r17 and 1.0 or 0.0)
			r17 = fma(D[8][2], D[8][2], r13)
			r13 = fma(D[10][2], D[10][2], r16)
			r16 = (r7 < 0.0)
			r19 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r18)
			r18 = (r16 + r10)
			r10 = (r7 > 0.0)
			r7 = (r10 and 1.0 or 0.0)
			r10 = fma(D[9][3], D[9][3], r8)
			r8 = (r5 < 0.0)
			r16 = (r8 and 1.0 or 0.0)
			r8 = fma(D[10][3], D[10][3], r13)
			r13 = (r5 > 0.0)
			r5 = (r13 and 1.0 or 0.0)
			r13 = fma(D[8][3], D[8][3], r17)
			r17 = (0.0 - r19)
			r19 = (r17 + r7)
			r7 = A.InitRotateAttr[1]
			r17 = A.InitRotateAttr[2]
			r20 = A.InitRotateAttr[3]
			r21 = (0.0 - r16)
			r16 = (r21 + r5)
			r21 = sqrt(r13)
			r5 = (r11 * 0)
			r11 = sqrt(r10)
			r22 = (r19 * 0)
			r19 = fma(r12, 2.0, 0)
			r12 = sqrt(r8)
			r23 = (r9 * 0)
			r9 = r10
			r24 = r8
			r25 = (r16 * 0)
			r16 = fma(r5, 2.0, 0)
			r5 = fma(r23, 2.0, 0)
			K[18] = (r21 > 0.0)
			r21 = (r19 * r22)
			r23 = (r18 * 0)
			K[25] = (r11 > 0.0)
			r11 = (r22 * r7)
			r22 = fma(r21, (-2.0), r19)
			r21 = A.ScaleAttr[4]
			r19 = (r25 * r17)
			r18 = (r23 * r20)
			r26 = (r5 * r25)
			r25 = (r16 * r23)
			r23 = fma(r11, (-2.0), r7)
			r11 = (r2 + (-0.5))
			r2 = fma(r19, (-2.0), r17)
			r17 = fma(r18, (-2.0), r20)
			r20 = (r3 + (-0.5))
			r3 = (r4 + (-0.5))
			r4 = fma(r26, (-2.0), r5)
			r26 = fma(r11, 0.78539818525314331, r23)
			r23 = fma(r25, (-2.0), r16)
			r25 = fma(r20, 6.2831854820251465, r2)
			r2 = fma(r3, 0.78539818525314331, r17)
			r3 = (r1 + D[2][4])
			K[15] = (r12 > 0.0)
			r12 = fma(r22, r1, r26)
			r26 = (r6 * 1)
			r6 = fma(r4, r1, r25)
			r4 = fma(r23, r1, r2)
			r1 = A.LocalVecAttr[1]
			r23 = A.LocalVecAttr[2]
			r2 = A.LocalVecAttr[3]
			K[31] = (r14 * D[3][3])
			r14 = A.LocalPosAttr[1]
			r25 = A.LocalPosAttr[2]
			r22 = A.LocalPosAttr[3]
			K[27] = (r15 * D[3][4])
			r15 = sin(r4)
			K[12] = (r26 * D[3][2])
			r26 = cos(r12)
			r17 = sin(r12)
			r12 = cos(r4)
			r4 = cos(r6)
			r20 = sin(r6)
			r6 = ((-0.15200313166341733) * r3)
			r16 = exp2(r6)
			r6 = fma((-9.4912190572137671), r16, 9.4912190572137671)
			r16 = (0.0 - r6)
			r6 = (r16 + r3)
			r16 = (r6 * 9.9999976158147774)
			r6 = (r16 * 0)
			r16 = (r6 * 0)
			r11 = (r6 * (-1))
			r5 = (r6 * 0)
			r6 = ((-0.15200313166341733) * r3)
			r3 = exp2(r6)
			r6 = fma(r3, (-9.9999976158147774), 9.9999976158147774)
			r18 = fma(r6, r1, r16)
			r16 = r3
			if K[18] then
				r3 = rsq(r13)
				r16 = r3
			end
			r3 = fma(r6, r23, r11)
			if K[25] then
				r11 = rsq(r10)
				r9 = r11
			end
			r11 = fma(r6, r2, r5)
			K[24] = (r12 * r26)
			r2 = (r26 * r4)
			r5 = (r17 * r20)
			K[30] = (0.0 - r15)
			K[16] = (r12 * r4)
			r6 = (r26 * r20)
			r26 = (r17 * r4)
			K[19] = fma(r15, r2, r5)
			K[20] = (r12 * r17)
			K[7] = (r12 * r20)
			r12 = fma(r18, r21, r14)
			r14 = (0.0 - r26)
			K[9] = fma(r15, r6, r14)
			r14 = (0.0 - r6)
			K[32] = fma(r15, r26, r14)
			r26 = K[20]
			r14 = K[24]
			r6 = r9
			if K[15] then
				r18 = rsq(r8)
				r26 = r18
			end
			if K[18] then
				r18 = (r16 * D[8][1])
				r14 = r18
			end
			K[26] = r14
			if (not K[18]) then
				K[26] = 0
			end
			K[28] = fma(r15, r5, r2)
			if K[25] then
				K[10] = (r9 * D[8][2])
			end
			r5 = (r12 * D[6][1])
			r2 = (r12 * D[5][1])
			r15 = fma(r3, r21, r25)
			r25 = (r12 * D[4][1])
			if K[18] then
				K[29] = (r16 * D[9][1])
			end
			if K[15] then
				r12 = (r26 * D[8][3])
				r24 = r12
			end
			K[13] = r24
			if (not K[15]) then
				K[13] = 0
			end
			r24 = fma(r11, r21, r22)
			r22 = fma(r15, D[4][2], r25)
			if K[18] then
				K[33] = (r16 * D[10][1])
			end
			if K[25] then
				K[23] = (r9 * D[9][2])
			end
			r16 = fma(r15, D[5][2], r2)
			r2 = fma(r24, D[4][3], r22)
			r22 = fma(r15, D[6][2], r5)
			if K[25] then
				K[17] = (r9 * D[10][2])
			end
			if K[15] then
				r9 = (r26 * D[9][3])
				r6 = r9
			end
			K[14] = r6
			if (not K[15]) then
				K[14] = 0
			end
			r6 = fma(r24, D[5][3], r16)
			K[21] = (r2 + D[4][4])
			if K[15] then
				K[22] = (r26 * D[10][3])
			end
			r26 = fma(r24, D[6][3], r22)
			K[11] = (r6 + D[5][4])
			K[8] = (r26 + D[6][4])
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
			r8 = fma(0.5, 0.5, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[31] * r5)
			r5 = (K[27] * r7)
			r7 = (K[12] * r8)
			r8 = r5
			r9 = (r6 * K[30])
			r10 = (r6 * K[24])
			r11 = fma(r7, K[16], r9)
			r9 = fma(r7, K[19], r10)
			r10 = (r6 * K[20])
			r12 = r11
			r13 = r10
			r14 = fma(r5, K[7], r11)
			r11 = (0.0 * r6)
			r6 = fma(K[9], r5, r9)
			r9 = (0.0 + r14)
			r14 = fma(r7, K[32], r10)
			r10 = fma(0.0, r7, r11)
			r7 = (0.0 + r6)
			if K[25] then
				r12 = K[10]
			end
			r6 = r12
			if (not K[25]) then
				r6 = 0
			end
			r12 = (r9 * K[26])
			r11 = fma(K[28], r5, r14)
			r14 = fma(0.0, r5, r10)
			r10 = fma(r7, r6, r12)
			r6 = r12
			if K[18] then
				r8 = K[29]
			end
			r12 = r8
			if (not K[18]) then
				r12 = 0
			end
			r8 = r12
			r5 = (0.0 + r11)
			if K[18] then
				r13 = K[33]
			end
			r11 = r13
			if K[25] then
				r6 = K[23]
			end
			r13 = r6
			if (not K[18]) then
				r11 = 0
			end
			if (not K[25]) then
				r13 = 0
			end
			r6 = (r9 * r12)
			r12 = fma(r5, K[13], r10)
			r10 = r13
			if K[25] then
				r8 = K[17]
			end
			r15 = (r9 * r11)
			r11 = r8
			r8 = fma(r7, r13, r6)
			if (not K[25]) then
				r11 = 0
			end
			r13 = (r14 + 1.0)
			if K[15] then
				r10 = K[22]
			end
			r14 = fma(r7, r11, r15)
			r15 = fma(r5, K[14], r8)
			r8 = r10
			if (not K[15]) then
				r8 = 0
			end
			r10 = fma(K[21], r13, r12)
			r12 = fma(r5, r8, r14)
			r5 = fma(K[11], r13, r15)
			r15 = (r10 * W[0][1])
			r14 = (r10 * W[1][1])
			r8 = (r10 * W[2][1])
			r7 = (r10 * W[11][1])
			r11 = fma(K[8], r13, r12)
			r12 = (r10 * W[9][1])
			r13 = fma(r5, W[0][2], r15)
			r15 = fma(r5, W[1][2], r14)
			r14 = fma(r5, W[2][2], r8)
			r8 = (r10 * W[3][1])
			r6 = (r10 * W[8][1])
			r10 = fma(r5, W[11][2], r7)
			r7 = fma(r11, W[0][3], r13)
			r13 = fma(r11, W[1][3], r15)
			r15 = fma(r11, W[2][3], r14)
			r14 = fma(r5, W[3][2], r8)
			r8 = fma(r5, W[9][2], r12)
			r12 = fma(r5, W[8][2], r6)
			r6 = (r7 + W[0][4])
			r7 = (r13 + W[1][4])
			r13 = (r15 + W[2][4])
			r15 = fma(r11, W[3][3], r14)
			r14 = fma(r11, W[11][3], r10)
			r10 = fma(r11, W[9][3], r8)
			r8 = (r6 * W[7][1])
			r5 = (r6 * W[6][1])
			r6 = (r13 + 0)
			r13 = (r15 + W[3][4])
			r15 = fma(r11, W[8][3], r12)
			r12 = (r14 + W[11][4])
			r14 = fma(r7, W[7][2], r8)
			r8 = fma(r7, W[6][2], r5)
			r5 = (r10 + W[9][4])
			r10 = (r15 + W[8][4])
			r15 = fma(r6, W[7][3], r14)
			r14 = fma(r6, W[6][3], r8)
			r6 = fma(r13, W[7][4], r15)
			r15 = fma(r13, W[6][4], r14)
			r13 = (1.0 / r6)
			r6 = (r15 * r13)
			r15 = (r6 * r12)
			r3 = r10
			r4 = r5
			r1 = r15
			r2 = r12
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

