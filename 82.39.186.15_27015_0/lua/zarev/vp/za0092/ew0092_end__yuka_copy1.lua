-- oink.industries
-- lua source: lua/zarev/vp/za0092/ew0092_end__yuka_copy1.lua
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
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = (r1 + 0)
			r5 = (r1 + 0)
			r6 = (D[9][1] * D[9][1])
			r7 = fma(D[9][2], D[9][2], r6)
			r6 = (r4 * 0)
			r8 = (r4 * 1)
			r9 = fma(0.050000000000000003, r2, r6)
			r6 = (D[8][1] * D[8][1])
			r2 = fma(r5, 0.017857142857142856, r8)
			r5 = (r9 * 6.28318548)
			r8 = fma(D[8][2], D[8][2], r6)
			r6 = (r2 * 6.28318548)
			r10 = (D[10][1] * D[10][1])
			r11 = fma(D[8][3], D[8][3], r8)
			r8 = fma(D[10][2], D[10][2], r10)
			r10 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r11)
			r12 = floor(r9)
			r13 = floor(r2)
			r14 = fma(D[10][3], D[10][3], r8)
			r8 = sqrt(r10)
			r15 = cos(r5)
			r5 = cos(r6)
			r6 = (r7 > 0.0)
			r7 = sqrt(r14)
			r16 = (0.0 - r12)
			r12 = (r9 + r16)
			r16 = A.ScaleAttr[1]
			r9 = (0.0 - r13)
			r13 = (r2 + r9)
			r9 = (r8 > 0.0)
			r8 = r11
			r2 = r10
			r17 = r14
			if r6 then
				r18 = rsq(r11)
				r8 = r18
			end
			r18 = (r12 >= 0.5)
			r11 = (r18 and 1.0 or 0.0)
			r18 = fma(r12, 0, 1.0)
			r12 = (r7 > 0.0)
			r7 = fma(r15, 0.5, 0.5)
			r15 = fma(r5, 0.5, 0.5)
			if r9 then
				r5 = rsq(r10)
				r2 = r5
			end
			r5 = (r13 >= 0.5)
			r10 = (r5 and 1.0 or 0.0)
			if r12 then
				r5 = rsq(r14)
				r17 = r5
			end
			r5 = fma(r7, 0, 1.0)
			r7 = fma(r13, (-0.30000001192092896), 1.0)
			r13 = fma(r15, (-0.30000001192092896), 1.0)
			r15 = fma(r11, 0, 0)
			r11 = abs(r18)
			r18 = (r11 + (-0.0))
			r11 = fma(r10, (-0.30000001192092896), 0.30000001192092896)
			r10 = (r5 * 1)
			r5 = abs(r7)
			r7 = (r5 + (-0.0))
			r5 = (1 * r13)
			r13 = (0.0 - r15)
			r15 = (r13 + 1.0)
			r13 = r7
			if r9 then
				r14 = (r2 * D[9][2])
				r19 = r14
			else
				r19 = 1
			end
			r14 = (0.0 - r11)
			r11 = (r14 + 1.0)
			r14 = fma(0, r18, r10)
			r18 = mn(0.0, r4)
			r10 = fma(0, r7, r5)
			r5 = abs(r15)
			r15 = (r5 + (-0.0))
			r5 = r14
			r7 = r10
			K[8] = r19
			if r6 then
				r19 = (r8 * D[10][1])
				r13 = r19
			end
			r19 = abs(r11)
			r11 = (r19 + (-0.0))
			r19 = r11
			K[17] = r13
			if r9 then
				r13 = (r2 * D[10][2])
				r20 = r13
			else
				r20 = 0
			end
			r13 = (r18 + (-0.0))
			r18 = clamp(r13, 0.0, 1.0)
			K[20] = r20
			if r12 then
				r20 = (r17 * D[8][3])
				r13 = r20
			else
				r13 = 0.30000001192092896
			end
			r20 = fma(0, r15, r14)
			K[14] = r13
			if r6 then
				r13 = (r8 * D[9][1])
				r5 = r13
			end
			r13 = fma(0, r11, r10)
			K[9] = r5
			if r6 then
				r5 = (r8 * D[8][1])
				r19 = r5
			end
			r5 = (r18 + r16)
			K[28] = r19
			if r9 then
				r19 = (r2 * D[8][2])
				r7 = r19
			end
			K[18] = r7
			if r12 then
				r7 = (r17 * D[9][3])
				r19 = r7
			else
				r19 = 0
			end
			K[12] = r19
			if r12 then
				r19 = (r17 * D[10][3])
				r17 = r19
			else
				r17 = 0
			end
			K[22] = r17
			if (not r6) then
				K[17] = 0
			end
			if (not r6) then
				K[9] = 0
			end
			if (not r6) then
				K[28] = 0
			end
			if (not r9) then
				K[20] = 0
			end
			if (not r9) then
				K[8] = 0
			end
			if (not r9) then
				K[18] = 0
			end
			if (not r12) then
				K[22] = 0
			end
			if (not r12) then
				K[12] = 0
			end
			if (not r12) then
				K[14] = 0
			end
			r12 = (1.0 / r3)
			r3 = (r1 * r12)
			r12 = A.RandomAttr[2]
			r9 = A.RandomAttr[3]
			r6 = (r4 * 2.0)
			r17 = (r4 + r12)
			r19 = floor(r6)
			r6 = (r12 * 2.0)
			r7 = (r12 + r9)
			r2 = floor(r6)
			r6 = (r4 + r9)
			r18 = fma(r17, 0.5, (-0.5))
			r17 = fma(r7, 0.5, (-0.5))
			r7 = fma(r6, 0.5, (-0.5))
			r6 = (r9 * 2.0)
			r16 = floor(r6)
			r6 = (r19 < 0.0)
			r8 = (r6 and 1.0 or 0.0)
			r6 = (r19 > 0.0)
			r19 = (r6 and 1.0 or 0.0)
			r6 = (r3 + 0)
			r10 = (r2 < 0.0)
			r11 = (r10 and 1.0 or 0.0)
			r10 = (r18 * 0)
			r18 = (r2 > 0.0)
			r2 = (r18 and 1.0 or 0.0)
			r18 = (0.0 - r8)
			r8 = (r18 + r19)
			r18 = (r16 < 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = fma(r6, (-1), 1)
			r15 = (r16 > 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = fma(r6, 0, 1)
			r14 = fma(r6, 0, 1)
			r6 = (r3 >= 1)
			r21 = (r6 and 1.0 or 0.0)
			r6 = (r3 >= 0)
			r3 = (r6 and 1.0 or 0.0)
			r6 = (0.0 - r19)
			r19 = (r6 + r16)
			r16 = A.InitRotateAttr[1]
			r6 = A.InitRotateAttr[2]
			r22 = A.InitRotateAttr[3]
			r23 = (0.0 - r11)
			r11 = (r23 + r2)
			r23 = fma(r3, (-1), 1)
			r2 = (r17 * 0)
			r17 = A.ScaleAttr[3]
			r24 = fma(r3, (-1), 1)
			r25 = A.ScaleAttr[2]
			r26 = fma(r3, (-1), 1)
			r27 = (r7 * 0)
			r7 = (0.0 - r3)
			r28 = fma(r21, r7, r3)
			r3 = (r8 * 0)
			r8 = fma(r10, 2.0, 0)
			r10 = fma(r2, 2.0, 0.02617993950843811)
			r2 = fma(r27, 2.0, 0)
			r27 = fma(r18, r28, r26)
			r26 = fma(r15, r28, r24)
			r15 = fma(r14, r28, r23)
			r23 = (r19 * 0)
			r19 = (r11 * 0)
			r11 = (r2 * r3)
			r28 = (r3 * r22)
			r3 = fma(r21, 1, r26)
			r26 = fma(r21, 0, r27)
			r27 = A.ScaleAttr[4]
			r14 = fma(r21, 1, r15)
			r21 = fma(r11, (-2.0), r2)
			r2 = fma(r28, (-2.0), r22)
			r22 = (r1 + D[2][4])
			r28 = (r5 * r3)
			r5 = A.LocalVecAttr[1]
			r3 = A.LocalVecAttr[2]
			r11 = A.LocalVecAttr[3]
			r15 = (r26 * r25)
			r26 = (r14 * r17)
			r14 = A.LocalPosAttr[1]
			r17 = A.LocalPosAttr[2]
			r25 = A.LocalPosAttr[3]
			r24 = (r8 * r19)
			r18 = (r22 * r22)
			r7 = (r9 + (-0.5))
			r9 = (r10 * r23)
			r29 = (r19 * r16)
			r19 = (r23 * r6)
			r23 = fma(r24, (-2.0), r8)
			r24 = (r18 * 0)
			r18 = fma(r7, 0, r2)
			r2 = (r20 * r28)
			r28 = (r13 * r15)
			r15 = fma(r9, (-2.0), r10)
			r9 = fma(r29, (-2.0), r16)
			r29 = (r24 * 0.5)
			r16 = (r29 * (-1))
			r29 = (r24 * 0.5)
			r10 = (r29 * 0)
			r29 = fma(r19, (-2.0), r6)
			r6 = (r4 + (-0.5))
			r4 = (r12 + (-0.5))
			r12 = (r24 * 0.5)
			r24 = (r12 * 0)
			r12 = fma(r4, 6.2831854820251465, r29)
			r29 = fma(r6, 0, r9)
			r6 = fma(r21, r1, r18)
			r18 = fma(r22, r5, r24)
			r24 = fma(r22, r3, r16)
			r3 = fma(r22, r11, r10)
			r22 = fma(r15, r1, r12)
			K[26] = (r26 * D[3][4])
			r26 = fma(r23, r1, r29)
			r23 = fma(r18, r27, r14)
			r18 = fma(r24, r27, r17)
			r24 = fma(r3, r27, r25)
			K[11] = (r2 * D[3][2])
			r2 = cos(r6)
			r25 = sin(r6)
			r6 = (r23 * D[6][1])
			r27 = sin(r22)
			r3 = cos(r22)
			r22 = (r23 * D[4][1])
			r17 = cos(r26)
			r14 = (r23 * D[5][1])
			K[16] = sin(r26)
			K[15] = (r28 * D[3][3])
			r28 = fma(r18, D[6][2], r6)
			r6 = fma(r18, D[4][2], r22)
			r22 = fma(r18, D[5][2], r14)
			r14 = (r2 * r27)
			r18 = (r3 * r25)
			r26 = (r25 * r27)
			K[27] = (r17 * r27)
			r27 = (r2 * r3)
			K[25] = (r17 * r25)
			K[7] = (r17 * r3)
			r3 = (0.0 - r18)
			K[30] = fma(K[16], r14, r3)
			K[29] = (r17 * r2)
			r17 = fma(r24, D[6][3], r28)
			K[24] = fma(K[16], r26, r27)
			r28 = fma(r24, D[4][3], r6)
			r6 = fma(r24, D[5][3], r22)
			K[10] = fma(K[16], r27, r26)
			r26 = (0.0 - r14)
			K[13] = fma(K[16], r18, r26)
			K[23] = (r28 + D[4][4])
			K[21] = (r6 + D[5][4])
			K[19] = (r17 + D[6][4])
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
			r5 = fma(0.5, 0, r6)
			r6 = (K[26] * r7)
			r7 = (K[11] * r8)
			r8 = (K[15] * r5)
			r5 = (K[30] * r8)
			r9 = (K[29] * r8)
			r10 = (0.0 * r8)
			r11 = fma(K[24], r7, r5)
			r5 = (K[10] * r8)
			r8 = fma(K[25], r7, r9)
			r9 = fma(0.0, r7, r10)
			r10 = fma(K[27], r6, r11)
			r11 = fma(K[13], r7, r5)
			r5 = (0.0 - r6)
			r7 = fma(K[16], r5, r8)
			r8 = (0.0 + r10)
			r10 = fma(0.0, r6, r9)
			r9 = fma(K[7], r6, r11)
			r6 = (0.0 + r7)
			r7 = (r8 * K[28])
			r11 = (r8 * K[9])
			r5 = (0.0 + r9)
			r9 = (r10 + 1.0)
			r10 = fma(r6, K[18], r7)
			r7 = (r8 * K[17])
			r8 = fma(r6, K[8], r11)
			r11 = fma(r5, K[14], r10)
			r10 = fma(r6, K[20], r7)
			r6 = fma(r5, K[12], r8)
			r8 = fma(K[23], r9, r11)
			r11 = fma(r5, K[22], r10)
			r10 = fma(K[21], r9, r6)
			r6 = (r8 * W[9][1])
			r5 = (r8 * W[11][1])
			r7 = (r8 * W[10][1])
			r12 = (r8 * W[8][1])
			r8 = fma(K[19], r9, r11)
			r11 = fma(r10, W[9][2], r6)
			r6 = fma(r10, W[11][2], r5)
			r5 = fma(r10, W[10][2], r7)
			r7 = fma(r10, W[8][2], r12)
			r12 = fma(r8, W[9][3], r11)
			r11 = fma(r8, W[11][3], r6)
			r6 = fma(r8, W[10][3], r5)
			r5 = fma(r8, W[8][3], r7)
			r7 = (r12 + W[9][4])
			r12 = (r11 + W[11][4])
			r11 = (r6 + W[10][4])
			r6 = (r5 + W[8][4])
			r2 = r6
			r3 = r7
			r1 = r11
			r4 = r12
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

