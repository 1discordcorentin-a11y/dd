-- oink.industries
-- lua source: lua/zarev/vp/za0141/ew0141_user__aura01.lua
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
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = (r3 + r4)
			r12 = (r2 + r4)
			r13 = fma(r9, 0.5, (-0.5))
			r9 = fma(r11, 0.5, (-0.5))
			r11 = fma(r12, 0.5, (-0.5))
			r12 = (r7 * 1)
			r7 = (r8 + r5)
			r8 = (r6 * 1)
			r6 = (r4 * 2.0)
			r5 = (r3 * 2.0)
			r14 = floor(r6)
			r6 = floor(r5)
			r5 = (r10 > 0.0)
			r15 = (r5 and 1.0 or 0.0)
			r5 = (r9 * 0)
			r9 = (D[8][1] * D[8][1])
			r16 = (D[9][1] * D[9][1])
			K[32] = (r12 * D[3][4])
			r12 = fma(D[8][2], D[8][2], r9)
			r9 = (D[10][1] * D[10][1])
			r17 = fma(D[9][2], D[9][2], r16)
			r16 = (r14 > 0.0)
			r18 = (r16 and 1.0 or 0.0)
			r16 = (r14 < 0.0)
			r14 = (r16 and 1.0 or 0.0)
			r16 = (r6 > 0.0)
			r19 = (r16 and 1.0 or 0.0)
			r16 = fma(D[10][2], D[10][2], r9)
			r9 = (r6 < 0.0)
			r6 = (r9 and 1.0 or 0.0)
			r9 = (0.0 - r14)
			r14 = (r18 + r9)
			r18 = (0.0 - r6)
			r6 = (r19 + r18)
			r19 = A.InitRotateAttr[1]
			r18 = A.InitRotateAttr[2]
			r9 = A.InitRotateAttr[3]
			r20 = (r10 < 0.0)
			r10 = (r20 and 1.0 or 0.0)
			r20 = fma(D[9][3], D[9][3], r17)
			r17 = (r6 * 0)
			r6 = (r13 * 0)
			r13 = sqrt(r20)
			r21 = (0.0 - r10)
			r10 = (r15 + r21)
			r15 = (r11 * 0)
			r11 = (r14 * 0)
			r14 = fma(r5, 2.0, 0)
			r5 = fma(D[8][3], D[8][3], r12)
			r12 = fma(r6, 2.0, 0)
			r6 = (r10 * 0)
			r10 = sqrt(r5)
			r21 = fma(r15, 2.0, 0)
			r15 = (r14 * r11)
			r22 = (r12 * r17)
			K[10] = (r13 > 0.0)
			r13 = (r17 * r19)
			r17 = (r11 * r18)
			r11 = fma(r22, (-2.0), r12)
			r12 = (r6 * r9)
			r22 = (r21 * r6)
			r6 = fma(r15, (-2.0), r14)
			r14 = fma(r13, (-2.0), r19)
			r19 = (r2 + (-0.5))
			r2 = fma(r17, (-2.0), r18)
			r18 = fma(r12, (-2.0), r9)
			r9 = (r4 + (-0.5))
			r4 = (r3 + (-0.5))
			r3 = fma(r22, (-2.0), r21)
			r21 = fma(r19, 0, r14)
			r14 = fma(r9, 0, r18)
			r18 = fma(D[10][3], D[10][3], r16)
			r16 = fma(r4, 0, r2)
			r2 = sqrt(r18)
			r4 = fma(r11, r1, r21)
			r11 = A.ScaleAttr[4]
			r21 = fma(r3, r1, r14)
			K[17] = (r10 > 0.0)
			r10 = (r1 + D[2][4])
			r3 = fma(r6, r1, r16)
			K[11] = (r8 * D[3][3])
			r8 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r1 = A.LocalPosAttr[3]
			r6 = cos(r4)
			r14 = (r7 * 1)
			r7 = sin(r4)
			r4 = sin(r21)
			r9 = cos(r21)
			K[22] = (r2 > 0.0)
			r2 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r19 = A.LocalVecAttr[3]
			r22 = r18
			r12 = r8
			r17 = r6
			r13 = (r10 * r10)
			K[8] = sin(r3)
			K[30] = (r14 * D[3][2])
			r14 = cos(r3)
			r3 = (r13 * 0)
			r13 = (r4 * r6)
			r15 = (r9 * r7)
			r23 = (r3 * 0.5)
			r24 = (r23 * 0)
			r23 = (r3 * 0.5)
			r25 = (r23 * (-1))
			r23 = (r4 * r7)
			r26 = (r9 * r6)
			r27 = (r3 * 0.5)
			r28 = (r27 * 0)
			r27 = (0.0 - r13)
			K[7] = fma(K[8], r15, r27)
			r27 = r3
			r3 = r25
			K[26] = fma(K[8], r23, r26)
			if K[17] then
				r29 = rsq(r5)
				r27 = r29
			end
			K[15] = (r9 * r14)
			if K[22] then
				r9 = rsq(r18)
				r22 = r9
			end
			K[18] = (r4 * r14)
			K[19] = fma(K[8], r26, r23)
			K[20] = (r7 * r14)
			r7 = fma(r10, r2, r24)
			r24 = fma(r10, r21, r25)
			if K[10] then
				r21 = rsq(r20)
				r3 = r21
			end
			r21 = (0.0 - r15)
			K[12] = fma(K[8], r13, r21)
			r13 = fma(r7, r11, r8)
			K[33] = (r6 * r14)
			r14 = fma(r10, r19, r28)
			if K[17] then
				r19 = (r27 * D[8][1])
				r12 = r19
			end
			K[24] = r12
			if (not K[17]) then
				K[24] = 0
			end
			r12 = fma(r24, r11, r16)
			r24 = (r13 * D[4][1])
			r16 = r12
			if K[10] then
				K[9] = (r3 * D[8][2])
			end
			r19 = (r13 * D[6][1])
			r10 = fma(r14, r11, r1)
			if K[17] then
				K[14] = (r27 * D[9][1])
			end
			r11 = (r13 * D[5][1])
			r13 = fma(r12, D[4][2], r24)
			if K[17] then
				K[23] = (r27 * D[10][1])
			end
			r27 = fma(r12, D[6][2], r19)
			if K[10] then
				K[31] = (r3 * D[9][2])
			end
			if K[22] then
				r19 = (r22 * D[8][3])
				r17 = r19
			end
			K[13] = r17
			if (not K[22]) then
				K[13] = 0
			end
			r17 = fma(r12, D[5][2], r11)
			r12 = fma(r10, D[4][3], r13)
			if K[10] then
				K[27] = (r3 * D[10][2])
			end
			if K[22] then
				r3 = (r22 * D[9][3])
				r16 = r3
			end
			K[25] = r16
			if (not K[22]) then
				K[25] = 0
			end
			r16 = fma(r10, D[5][3], r17)
			K[21] = (r12 + D[4][4])
			if K[22] then
				K[28] = (r22 * D[10][3])
			end
			r22 = fma(r10, D[6][3], r27)
			K[29] = (r16 + D[5][4])
			K[16] = (r22 + D[6][4])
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
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[32] * r7)
			r7 = (K[11] * r5)
			r5 = r7
			r9 = (K[30] * r8)
			r8 = (r7 * K[7])
			r10 = (r7 * K[26])
			r11 = fma(r9, K[15], r8)
			r8 = (r7 * K[20])
			r12 = fma(r9, K[18], r10)
			r10 = fma(K[19], r6, r11)
			r11 = (0.0 * r7)
			r7 = r11
			r13 = fma(K[12], r6, r12)
			r12 = (0.0 + r10)
			r10 = fma(0.0, r9, r11)
			r11 = (0.0 - r9)
			r9 = fma(K[8], r11, r8)
			r8 = r9
			if K[10] then
				r5 = K[9]
			end
			r11 = r5
			if (not K[10]) then
				r11 = 0
			end
			r5 = (0.0 + r13)
			r13 = (r12 * K[24])
			r14 = fma(0.0, r6, r10)
			r10 = fma(K[33], r6, r9)
			r6 = r11
			if K[17] then
				r8 = K[14]
			end
			r9 = r8
			if (not K[17]) then
				r9 = 0
			end
			r8 = r9
			if K[17] then
				r7 = K[23]
			end
			r15 = fma(r5, r11, r13)
			r11 = r7
			if (not K[17]) then
				r11 = 0
			end
			if K[10] then
				r6 = K[31]
			end
			r7 = r6
			if (not K[10]) then
				r7 = 0
			end
			r6 = r7
			r13 = (r12 * r9)
			r9 = (0.0 + r10)
			if K[10] then
				r8 = K[27]
			end
			r10 = (r12 * r11)
			r12 = r8
			if (not K[10]) then
				r12 = 0
			end
			r8 = fma(r5, r7, r13)
			r13 = fma(r9, K[13], r15)
			r15 = (r14 + 1.0)
			if K[22] then
				r6 = K[28]
			end
			r14 = fma(r5, r12, r10)
			r12 = r6
			if (not K[22]) then
				r12 = 0
			end
			r6 = fma(r9, K[25], r8)
			r8 = fma(K[21], r15, r13)
			r13 = fma(r9, r12, r14)
			r12 = fma(K[29], r15, r6)
			r6 = (r8 * W[11][1])
			r9 = (r8 * W[10][1])
			r14 = (r8 * W[9][1])
			r5 = (r8 * W[8][1])
			r8 = fma(K[16], r15, r13)
			r15 = fma(r12, W[11][2], r6)
			r6 = fma(r12, W[10][2], r9)
			r9 = fma(r12, W[9][2], r14)
			r14 = fma(r12, W[8][2], r5)
			r12 = fma(r8, W[11][3], r15)
			r15 = fma(r8, W[10][3], r6)
			r6 = fma(r8, W[9][3], r9)
			r9 = fma(r8, W[8][3], r14)
			r14 = (r12 + W[11][4])
			r12 = (r15 + W[10][4])
			r15 = (r6 + W[9][4])
			r6 = (r9 + W[8][4])
			r2 = r6
			r4 = r15
			r1 = r12
			r3 = r14
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

