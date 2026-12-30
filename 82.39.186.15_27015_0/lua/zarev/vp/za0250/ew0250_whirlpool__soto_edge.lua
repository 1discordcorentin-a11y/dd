-- oink.industries
-- lua source: lua/zarev/vp/za0250/ew0250_whirlpool__soto_edge.lua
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
			r5 = (D[9][1] * D[9][1])
			r6 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = (D[8][1] * D[8][1])
			r8 = fma(D[10][2], D[10][2], r6)
			r6 = fma(D[8][2], D[8][2], r5)
			r5 = (r2 + r3)
			r9 = (r3 + r4)
			r10 = (r2 + r4)
			r11 = fma(r5, 0.5, (-0.5))
			r5 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = A.ScaleAttr[1]
			r12 = A.ScaleAttr[2]
			r13 = A.ScaleAttr[3]
			r14 = fma(D[9][3], D[9][3], r7)
			r7 = (r2 * 2.0)
			r15 = fma(D[8][3], D[8][3], r6)
			r6 = floor(r7)
			r7 = (r3 * 2.0)
			r16 = floor(r7)
			r7 = (r4 * 2.0)
			r17 = floor(r7)
			r7 = fma(D[10][3], D[10][3], r8)
			r8 = sqrt(r7)
			r18 = mn(0.0, r2)
			r19 = (r12 * 1)
			r12 = (r13 * 1)
			r13 = (r5 * 0)
			r5 = (r18 + (-0.0))
			r18 = clamp(r5, 0.0, 1.0)
			K[14] = (r19 * D[3][3])
			K[16] = (r12 * D[3][4])
			r12 = (r6 < 0.0)
			r19 = (r12 and 1.0 or 0.0)
			r12 = (r11 * 0)
			r11 = (r16 < 0.0)
			r5 = (r11 and 1.0 or 0.0)
			r11 = (r18 + r10)
			r10 = (r6 > 0.0)
			r6 = (r10 and 1.0 or 0.0)
			r10 = r7
			r18 = (r16 > 0.0)
			r16 = (r18 and 1.0 or 0.0)
			r18 = fma(r13, 2.0, 0.01745329238474369)
			r13 = (r17 < 0.0)
			r20 = (r13 and 1.0 or 0.0)
			r13 = (0.0 - r19)
			r19 = (r13 + r6)
			r6 = sqrt(r15)
			r13 = (r17 > 0.0)
			r17 = (r13 and 1.0 or 0.0)
			r13 = sqrt(r14)
			r21 = (0.0 - r5)
			r5 = (r21 + r16)
			r16 = (0.0 - r20)
			r20 = (r16 + r17)
			K[26] = (r6 > 0.0)
			r6 = (r13 > 0.0)
			r13 = (r9 * 0)
			r9 = fma(r12, 2.0, 0)
			r12 = fma(r13, 2.0, 0)
			r13 = (r11 * 1)
			r11 = A.InitRotateAttr[1]
			r17 = A.InitRotateAttr[2]
			r16 = A.InitRotateAttr[3]
			r21 = (r5 * 0)
			r5 = (r8 > 0.0)
			r8 = (r20 * 0)
			K[28] = (r13 * D[3][2])
			r13 = (r9 * r21)
			r20 = (r19 * 0)
			r19 = (r1 + D[2][4])
			r22 = fma(r13, (-2.0), r9)
			r9 = A.ScaleAttr[4]
			r13 = (r19 * r19)
			r23 = (r12 * r20)
			r24 = (r21 * r11)
			r21 = fma(r23, (-2.0), r12)
			r23 = fma(r24, (-2.0), r11)
			r24 = (r13 * 0)
			r13 = A.LocalVecAttr[1]
			r11 = A.LocalVecAttr[2]
			r12 = A.LocalVecAttr[3]
			r25 = (r18 * r8)
			r26 = (r20 * r16)
			r20 = (r8 * r17)
			r8 = fma(r25, (-2.0), r18)
			r18 = fma(r26, (-2.0), r16)
			r26 = (r24 * 0.5)
			r16 = (r26 * 0)
			r26 = (r24 * 0.5)
			r25 = (r26 * (-1))
			r26 = fma(r20, (-2.0), r17)
			r20 = (r24 * 0.5)
			r24 = (r20 * 0)
			r20 = (r4 + (-0.5))
			r17 = A.LocalPosAttr[1]
			r27 = A.LocalPosAttr[2]
			r28 = A.LocalPosAttr[3]
			r29 = (r2 + (-0.5))
			r30 = (r3 + (-0.5))
			r31 = fma(r20, 0, r18)
			r18 = fma(r19, r11, r25)
			r25 = fma(r29, 0, r23)
			r23 = fma(r30, 0, r26)
			r30 = fma(r21, r1, r31)
			r21 = fma(r19, r13, r24)
			r24 = fma(r19, r12, r16)
			r16 = fma(r22, r1, r25)
			r22 = fma(r8, r1, r23)
			r23 = fma(r18, r9, r27)
			r27 = fma(r21, r9, r17)
			r21 = fma(r24, r9, r28)
			r28 = fma(r4, 0, 3)
			r4 = fma(r2, 0, 0)
			r9 = r4
			r4 = r28
			r28 = cos(r16)
			r24 = (r27 * D[6][1])
			r17 = sin(r16)
			r16 = sin(r22)
			r18 = (r27 * D[5][1])
			r8 = cos(r22)
			r22 = (r27 * D[4][1])
			r27 = cos(r30)
			r1 = sin(r30)
			r30 = fma(r23, D[6][2], r24)
			r24 = fma(r23, D[5][2], r18)
			r18 = fma(r23, D[4][2], r22)
			r23 = (r28 * r16)
			r22 = (r17 * r8)
			r25 = (r28 * r8)
			r19 = (r17 * r16)
			K[21] = (r27 * r16)
			r16 = fma(r21, D[5][3], r24)
			r24 = (0.0 - r23)
			K[25] = fma(r1, r22, r24)
			r24 = (0.0 - r22)
			K[27] = fma(r1, r23, r24)
			K[30] = fma(r1, r25, r19)
			K[29] = fma(r1, r19, r25)
			K[7] = (0.0 - r1)
			r1 = fma(r21, D[6][3], r30)
			r30 = fma(r21, D[4][3], r18)
			K[9] = (r27 * r17)
			K[8] = (r27 * r28)
			if r6 then
				r28 = rsq(r14)
				r14 = r28
			else
				r14 = 0
			end
			K[10] = (r27 * r8)
			r27 = fma(r3, 0, 4)
			r3 = (r2 * 7)
			r8 = fma(r2, 0, 2)
			r2 = r3
			r3 = r27
			r27 = r8
			if K[26] then
				r8 = rsq(r15)
				r2 = r8
			end
			if K[26] then
				r8 = (r2 * D[9][1])
				r15 = r8
			else
				r15 = 0
			end
			K[31] = r15
			if K[26] then
				r15 = (r2 * D[10][1])
				r8 = r15
			else
				r8 = 0
			end
			K[23] = r8
			if (not K[26]) then
				K[23] = 0
			end
			if (not K[26]) then
				K[31] = 0
			end
			if K[26] then
				K[24] = (r2 * D[8][1])
			end
			if r5 then
				r2 = rsq(r7)
				r3 = r2
			end
			if r6 then
				r2 = (r14 * D[9][2])
				r9 = r2
			end
			K[13] = r9
			if (not r6) then
				K[13] = 0
			end
			if r6 then
				r9 = (r14 * D[8][2])
				r4 = r9
			end
			K[12] = r4
			if (not r6) then
				K[12] = 0
			end
			r4 = K[12]
			if (not r5) then
				r10 = 0
			end
			K[11] = r10
			if r5 then
				r10 = (r3 * D[10][3])
				K[11] = r10
			end
			if r5 then
				r10 = (r3 * D[8][3])
				r4 = r10
			end
			K[20] = r4
			if (not r5) then
				K[20] = 0
			end
			if r5 then
				r4 = (r3 * D[9][3])
				r3 = r4
			else
				r3 = 0
			end
			K[19] = r3
			if (not r5) then
				K[19] = 0
			end
			if r6 then
				r5 = (r14 * D[10][2])
				r27 = r5
			end
			K[22] = r27
			if (not r6) then
				K[22] = 0
			end
			K[17] = (r1 + D[6][4])
			K[15] = (r30 + D[4][4])
			K[18] = (r16 + D[5][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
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
			r5 = (K[14] * r8)
			r8 = (K[16] * r7)
			r7 = (K[28] * r6)
			r6 = (r5 * K[7])
			r9 = (r5 * K[9])
			r10 = (r5 * K[8])
			r11 = (0.0 * r5)
			r5 = fma(r7, K[25], r9)
			r9 = fma(r7, K[10], r6)
			r6 = fma(0.0, r7, r11)
			r11 = fma(r7, K[30], r10)
			r7 = r11
			r10 = fma(K[21], r8, r9)
			r9 = fma(K[27], r8, r11)
			r11 = (0.0 + r10)
			if K[26] then
				r7 = K[24]
			end
			r10 = r7
			if (not K[26]) then
				r10 = 0
			end
			r7 = fma(0.0, r8, r6)
			r6 = fma(K[29], r8, r5)
			r8 = (r11 * K[23])
			r5 = (r11 * K[31])
			r12 = (r11 * r10)
			r11 = (0.0 + r9)
			r9 = fma(r11, K[13], r5)
			r5 = fma(r11, K[12], r12)
			r12 = (0.0 + r6)
			r6 = fma(r11, K[22], r8)
			r11 = (r7 + 1.0)
			r7 = fma(r12, K[20], r5)
			r5 = fma(r12, K[11], r6)
			r6 = fma(K[17], r11, r5)
			r5 = fma(r12, K[19], r9)
			r9 = fma(K[15], r11, r7)
			r7 = fma(K[18], r11, r5)
			r5 = (r9 * W[10][1])
			r11 = (r9 * W[11][1])
			r12 = (r9 * W[9][1])
			r8 = (r9 * W[8][1])
			r9 = fma(r7, W[10][2], r5)
			r5 = fma(r7, W[11][2], r11)
			r11 = fma(r7, W[9][2], r12)
			r12 = fma(r7, W[8][2], r8)
			r8 = fma(r6, W[10][3], r9)
			r9 = fma(r6, W[11][3], r5)
			r5 = fma(r6, W[9][3], r11)
			r11 = fma(r6, W[8][3], r12)
			r6 = (r8 + W[10][4])
			r8 = (r9 + W[11][4])
			r9 = (r5 + W[9][4])
			r5 = (r11 + W[8][4])
			r3 = r5
			r4 = r9
			r1 = r6
			r2 = r8
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

