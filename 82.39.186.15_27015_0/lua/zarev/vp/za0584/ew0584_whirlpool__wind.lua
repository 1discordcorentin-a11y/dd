-- oink.industries
-- lua source: lua/zarev/vp/za0584/ew0584_whirlpool__wind.lua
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r9 > 0.0)
			r9 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r10) then
				r12 = 0
			end
			K[29] = r12
			if r11 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r9 + (-0.0))
			r9 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[12] = r7
			if (not r2) then
				r5 = 0
			end
			K[10] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[31] = r6
			else
				K[31] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[32] = r6
			else
				K[32] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[25] = r6
			else
				K[25] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[21] = r6
			else
				K[21] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[22] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[13] = r9
			else
				K[13] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[29] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[12] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[10] = r11
			end
			if (not r2) then
				K[22] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r4 + r2)
			r7 = (r2 + r11)
			r10 = (r4 + r11)
			r12 = fma(r5, 0.5, (-0.5))
			r5 = fma(r7, 0.5, (-0.5))
			r7 = fma(r10, 0.5, (-0.5))
			r10 = (r4 * 2.0)
			r9 = floor(r10)
			r10 = (r2 * 2.0)
			r6 = floor(r10)
			r10 = (r3 + (-0.14000000059604645))
			r13 = (r11 * 2.0)
			r14 = (r12 * 0)
			r12 = floor(r13)
			r13 = (r5 * 0)
			r5 = (r9 < 0.0)
			r15 = (r5 and 1.0 or 0.0)
			r5 = fma(1.360000214576734, r10, 1.4199999570846558)
			r16 = (r9 > 0.0)
			r9 = (r16 and 1.0 or 0.0)
			r16 = (r3 + 0)
			r17 = fma(0.18488026767255472, r10, 1.060189962387085)
			r18 = fma(1.360000214576734, r10, 1.4199999570846558)
			r10 = (r7 * 0)
			r7 = fma(r16, 2.9999996806894043, 1)
			r19 = fma(r16, 0.4299283009344837, 1)
			r20 = fma(r16, 2.9999996806894043, 1)
			r16 = (r3 + (-0.38999998569488525))
			r21 = (0.0 - r15)
			r15 = (r21 + r9)
			r9 = (r12 < 0.0)
			r21 = (r9 and 1.0 or 0.0)
			r9 = (r12 > 0.0)
			r12 = (r9 and 1.0 or 0.0)
			r9 = fma(0.39344262935819868, r16, 1.7599999904632568)
			r22 = fma(0.23539339357766806, r16, 1.106410026550293)
			r23 = fma(0.39344262935819868, r16, 1.7599999904632568)
			r16 = (r3 >= 0)
			r24 = (r16 and 1.0 or 0.0)
			r16 = (r6 < 0.0)
			r25 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r21)
			r21 = (r16 + r12)
			r16 = (r6 > 0.0)
			r6 = (r16 and 1.0 or 0.0)
			r16 = fma(r14, 2.0, 0)
			r14 = fma(r24, (-1), 1)
			r12 = fma(r24, (-1), 1)
			r26 = fma(r13, 2.0, 0)
			r13 = (0.0 - r25)
			r25 = (r13 + r6)
			r6 = (r3 >= 0.14000000059604645)
			r13 = (r6 and 1.0 or 0.0)
			r6 = fma(r10, 2.0, 0)
			r10 = (r3 >= 0.38999998569488525)
			r27 = (r10 and 1.0 or 0.0)
			r10 = (r21 * 0)
			r21 = (r15 * 0)
			r15 = A.ScaleAttr[2]
			r28 = fma(r24, (-1), 1)
			r29 = (0.0 - r13)
			r30 = fma(r24, r29, r24)
			r24 = (r25 * 0)
			r25 = (r3 >= 1)
			r3 = (r25 and 1.0 or 0.0)
			r25 = fma(r7, r30, r14)
			r14 = fma(r19, r30, r12)
			r19 = fma(r20, r30, r28)
			r20 = A.InitRotateAttr[1]
			r30 = A.InitRotateAttr[2]
			r28 = A.InitRotateAttr[3]
			r12 = (0.0 - r27)
			r7 = fma(r13, r12, r13)
			r12 = (r1 + D[2][4])
			r13 = (r26 * r10)
			r29 = (r6 * r21)
			r31 = fma(r5, r7, r25)
			r5 = fma(r17, r7, r14)
			r14 = (0.0 - r3)
			r17 = fma(r27, r14, r27)
			r27 = A.ScaleAttr[3]
			r14 = fma(r18, r7, r19)
			r19 = A.ScaleAttr[4]
			r18 = (r16 * r24)
			r7 = fma(r9, r17, r31)
			r31 = fma(r22, r17, r5)
			r22 = (r12 * r12)
			r5 = fma(r13, (-2.0), r26)
			r13 = fma(r23, r17, r14)
			r17 = A.LocalVecAttr[1]
			r23 = A.LocalVecAttr[2]
			r14 = A.LocalVecAttr[3]
			r26 = fma(r18, (-2.0), r16)
			r18 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r9 = A.LocalPosAttr[3]
			r25 = (r24 * r20)
			r24 = (r10 * r30)
			r10 = (r21 * r28)
			r21 = (r22 * 0)
			r22 = fma(r29, (-2.0), r6)
			r29 = fma(r3, 2, r7)
			r7 = fma(r25, (-2.0), r20)
			r20 = fma(r24, (-2.0), r30)
			r30 = fma(r10, (-2.0), r28)
			r10 = fma(r3, 1.25, r31)
			r31 = fma(r3, 2, r13)
			r13 = (r4 + (-0.5))
			r4 = (r11 + (-0.5))
			r11 = (r2 + (-0.5))
			r2 = (r21 * 0.5)
			r3 = (r2 * (-1))
			r2 = (r21 * 0.5)
			r28 = (r2 * 0)
			r2 = (r21 * 0.5)
			r21 = (r2 * 0)
			r2 = fma(r13, 0.17453292012214661, r7)
			r13 = fma(r11, 6.2831854820251465, r20)
			r11 = fma(r4, 0.17453292012214661, r30)
			r30 = fma(r12, r14, r28)
			r14 = fma(r12, r23, r3)
			r23 = (r10 * r15)
			r10 = fma(r26, r1, r2)
			r26 = fma(r5, r1, r13)
			r5 = fma(r22, r1, r11)
			r11 = fma(r12, r17, r21)
			r21 = fma(r30, r19, r9)
			r30 = fma(r14, r19, r16)
			r16 = (r8 * r29)
			K[8] = (r23 * D[3][3])
			r23 = sin(r10)
			r8 = cos(r10)
			r10 = fma(r11, r19, r18)
			r11 = cos(r26)
			r18 = (r31 * r27)
			r31 = sin(r26)
			K[14] = (r16 * D[3][2])
			r16 = cos(r5)
			r26 = sin(r5)
			r5 = (r10 * D[5][1])
			r27 = (r10 * D[6][1])
			r19 = (r10 * D[4][1])
			K[18] = (r18 * D[3][4])
			r18 = fma(r30, D[5][2], r5)
			r5 = fma(r30, D[6][2], r27)
			r27 = fma(r30, D[4][2], r19)
			r30 = (r8 * r11)
			r19 = (r23 * r11)
			K[24] = (r16 * r11)
			K[23] = (0.0 - r26)
			K[19] = (r16 * r8)
			r11 = (r23 * r31)
			r10 = (r8 * r31)
			K[20] = (r16 * r23)
			K[7] = (r16 * r31)
			K[30] = fma(r26, r30, r11)
			K[27] = fma(r26, r11, r30)
			r11 = (0.0 - r10)
			K[28] = fma(r26, r19, r11)
			r11 = (0.0 - r19)
			K[11] = fma(r26, r10, r11)
			r10 = fma(r21, D[4][3], r27)
			r27 = fma(r21, D[5][3], r18)
			r18 = fma(r21, D[6][3], r5)
			K[16] = (r10 + D[4][4])
			K[17] = (r27 + D[5][4])
			r27 = (K[16] * W[10][1])
			r10 = (K[16] * W[11][1])
			K[26] = (r18 + D[6][4])
			r18 = fma(K[17], W[10][2], r27)
			r27 = fma(K[17], W[11][2], r10)
			r10 = fma(K[26], W[10][3], r18)
			r18 = fma(K[26], W[11][3], r27)
			r27 = (r10 + W[10][4])
			r10 = (r18 + W[11][4])
			r18 = fma(0.0, r27, r10)
			r5 = fma(0.0, r10, r27)
			r27 = (1.0 / r18)
			r18 = (r5 * r27)
			r27 = (0.0 - W[18][2])
			r5 = fma(r18, W[18][4], r27)
			r18 = (1.0 / r5)
			r5 = (0.0 - W[18][3])
			r27 = fma(r18, r5, (-0.80000001192092896))
			r5 = (r27 * 1.4285714528998554)
			r27 = clamp(r5, 0.0, 1.0)
			K[15] = (r27 <= 0.0)
			if (not K[15]) then
			else
				K[9] = (W[18][2] * 5.0)
			end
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[8] * r5)
			r5 = (K[14] * r8)
			r8 = (r6 * K[23])
			r9 = (K[18] * r7)
			r7 = fma(r5, K[24], r8)
			r8 = (r6 * K[19])
			r10 = (r6 * K[20])
			r11 = fma(r9, K[7], r7)
			r7 = fma(r5, K[30], r8)
			r8 = fma(r5, K[28], r10)
			r10 = (0.0 + r11)
			r11 = (0.0 * r6)
			r6 = fma(K[11], r9, r7)
			r7 = (r10 * K[31])
			r12 = fma(0.0, r5, r11)
			r11 = (0.0 + r6)
			r6 = fma(K[27], r9, r8)
			r8 = fma(0.0, r9, r12)
			r9 = fma(r11, K[25], r7)
			r7 = (0.0 + r6)
			r6 = (r10 * K[32])
			r12 = (r8 + 1.0)
			r8 = (r10 * K[29])
			r10 = fma(r7, K[22], r9)
			r9 = fma(r11, K[21], r6)
			r6 = fma(r11, K[12], r8)
			r11 = fma(K[16], r12, r10)
			r10 = fma(r7, K[13], r9)
			r9 = fma(r7, K[10], r6)
			r7 = fma(K[17], r12, r10)
			r10 = (r11 * W[11][1])
			r6 = (r11 * W[10][1])
			r8 = (r11 * W[9][1])
			r5 = (r11 * W[8][1])
			r11 = fma(K[26], r12, r9)
			r9 = fma(r7, W[11][2], r10)
			r10 = fma(r7, W[10][2], r6)
			r6 = fma(r7, W[9][2], r8)
			r8 = fma(r7, W[8][2], r5)
			r5 = fma(r11, W[11][3], r9)
			r9 = fma(r11, W[10][3], r10)
			r10 = fma(r11, W[9][3], r6)
			r6 = fma(r11, W[8][3], r8)
			r11 = (r5 + W[11][4])
			r5 = (r9 + W[10][4])
			r9 = (r10 + W[9][4])
			r10 = (r6 + W[8][4])
			r4 = r10
			r2 = r9
			r1 = r5
			r3 = r11
			if (not K[15]) then
			else
				r1 = K[9]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

