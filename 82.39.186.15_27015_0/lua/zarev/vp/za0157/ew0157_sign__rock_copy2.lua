-- oink.industries
-- lua source: lua/zarev/vp/za0157/ew0157_sign__rock_copy2.lua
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
			r4 = A.RandomAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = mn(0.0, r4)
			r9 = sqrt(r6)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			r5 = D[10][3]
			r13 = r7
			if r11 then
				r14 = rsq(r2)
				r2 = r14
			else
				r2 = 0
			end
			r14 = r2
			if (not r11) then
				r14 = 0
			end
			K[25] = r14
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r12) then
				r2 = 0
			end
			K[29] = r2
			if r9 then
				r6 = rsq(r10)
				r5 = r6
			end
			r6 = (r8 + r7)
			r7 = r5
			if r11 then
				r5 = (r14 * D[8][1])
				K[14] = r5
			else
				K[14] = 0
			end
			if r11 then
				r5 = (r14 * D[9][1])
				K[30] = r5
			else
				K[30] = 0
			end
			if r12 then
				r5 = (r2 * D[8][2])
				r8 = r5
			else
				r8 = 0
			end
			K[10] = r8
			if r12 then
				r8 = (r2 * D[9][2])
				r5 = r8
			else
				r5 = 0
			end
			K[23] = r5
			if r11 then
				r11 = (r14 * D[10][1])
				K[25] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[29] = r11
			end
			if (not r12) then
				K[23] = 0
			end
			if (not r12) then
				K[10] = 0
			end
			if (not r9) then
				r7 = 0
			end
			K[20] = r7
			if (not r9) then
				r13 = 0
			end
			K[7] = r13
			if r9 then
				r13 = (r7 * D[8][3])
				K[8] = r13
			else
				K[8] = 0
			end
			if r9 then
				r13 = (r7 * D[9][3])
				K[7] = r13
			end
			if r9 then
				r9 = (r7 * D[10][3])
				K[20] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.LocalPosAttr[1]
			r7 = A.LocalPosAttr[2]
			r13 = A.LocalPosAttr[3]
			r12 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r2 = (r9 * D[6][1])
			r14 = (r9 * D[4][1])
			r5 = (r9 * D[5][1])
			r9 = (r4 + r12)
			r8 = fma(r7, D[6][2], r2)
			r2 = (r12 + r11)
			r10 = (r4 + r11)
			r15 = fma(r9, 0.5, (-0.5))
			r9 = fma(r2, 0.5, (-0.5))
			r2 = fma(r10, 0.5, (-0.5))
			r10 = fma(r7, D[4][2], r14)
			r14 = fma(r7, D[5][2], r5)
			r7 = fma(r13, D[6][3], r8)
			r8 = fma(r13, D[5][3], r14)
			r14 = (r4 * 2.0)
			r5 = floor(r14)
			r14 = (r15 * 0)
			r15 = (r11 * 2.0)
			r16 = floor(r15)
			r15 = (r5 < 0.0)
			r17 = (r15 and 1.0 or 0.0)
			r15 = (r5 > 0.0)
			r5 = (r15 and 1.0 or 0.0)
			r15 = (r12 * 2.0)
			r18 = fma(r13, D[4][3], r10)
			r13 = floor(r15)
			r15 = (r3 + 0)
			r10 = (r3 + (-0.34999999403953552))
			r19 = (0.0 - r17)
			r17 = (r19 + r5)
			r5 = (r16 < 0.0)
			r19 = (r5 and 1.0 or 0.0)
			r5 = (r3 + (-0.10000000149011612))
			r20 = (r16 > 0.0)
			r16 = (r20 and 1.0 or 0.0)
			r20 = fma(9.4999997392296827, r15, 0)
			r21 = fma(9.4999997392296827, r15, 0)
			r22 = fma(9.4999997392296827, r15, 0)
			r15 = (r13 < 0.0)
			r23 = (r15 and 1.0 or 0.0)
			r15 = fma(0.20000005364418189, r5, 0.94999998807907104)
			r24 = (r13 > 0.0)
			r13 = (r24 and 1.0 or 0.0)
			r24 = fma(0.20000005364418189, r5, 0.94999998807907104)
			r25 = fma(0.20000005364418189, r5, 0.94999998807907104)
			r5 = fma((-0.61538457306179106), r10, 1)
			r26 = fma((-0.61538457306179106), r10, 1)
			r27 = fma((-0.61538457306179106), r10, 1)
			r10 = (r3 >= 0)
			r28 = (r10 and 1.0 or 0.0)
			r10 = (0.0 - r23)
			r23 = (r10 + r13)
			r10 = (0.0 - r19)
			r19 = (r10 + r16)
			r10 = (r3 >= 0.10000000149011612)
			r16 = (r10 and 1.0 or 0.0)
			r10 = fma(r28, 0, 0)
			r13 = fma(r28, 0, 0)
			r29 = (r9 * 0)
			r9 = (r2 * 0)
			r2 = fma(r28, 0, 0)
			r30 = (0.0 - r16)
			r31 = fma(r28, r30, r28)
			r30 = fma(r14, 2.0, 0.052359879016876221)
			r14 = fma(r29, 2.0, 0.052359879016876221)
			r29 = fma(r9, 2.0, 0.052359879016876221)
			r9 = fma(r22, r31, r2)
			r2 = fma(r20, r31, r10)
			r10 = (r3 >= 0.34999999403953552)
			r20 = (r10 and 1.0 or 0.0)
			r10 = (r3 >= 1)
			r3 = (r10 and 1.0 or 0.0)
			r10 = (0.0 - r20)
			r22 = fma(r16, r10, r16)
			r10 = fma(r21, r31, r13)
			r21 = (r23 * 1)
			r23 = A.InitRotateAttr[1]
			r31 = A.InitRotateAttr[2]
			r13 = A.InitRotateAttr[3]
			r16 = (0.0 - r3)
			r28 = fma(r20, r16, r20)
			r20 = fma(r15, r22, r9)
			r9 = fma(r24, r22, r2)
			r24 = (r17 * 0)
			r17 = fma(r25, r22, r10)
			r22 = fma(r5, r28, r20)
			r5 = fma(r26, r28, r9)
			r9 = (r19 * 1)
			r19 = fma(r27, r28, r17)
			r27 = (r30 * r21)
			r17 = (r14 * r9)
			r28 = fma(r27, (-2.0), r30)
			r27 = (r29 * r24)
			r30 = fma(r17, (-2.0), r14)
			r17 = (r24 * r13)
			r24 = (r21 * r23)
			r21 = (r9 * r31)
			r9 = fma(r27, (-2.0), r29)
			r27 = fma(r24, (-2.0), r23)
			r23 = fma(r21, (-2.0), r31)
			r31 = fma(r17, (-2.0), r13)
			r13 = A.ScaleAttr[2]
			r17 = A.ScaleAttr[3]
			r21 = (r12 + (-0.5))
			r12 = (r4 + (-0.5))
			r4 = fma(r3, 0.60000002384185791, r5)
			r5 = fma(r21, 6.2831854820251465, r23)
			r23 = fma(r12, 6.2831854820251465, r27)
			r27 = (r11 + (-0.5))
			r11 = fma(r3, 0.60000002384185791, r22)
			r22 = fma(r3, 0.60000002384185791, r19)
			r19 = fma(r27, 6.2831854820251465, r31)
			r31 = fma(r30, r1, r5)
			r5 = fma(r28, r1, r23)
			r23 = fma(r9, r1, r19)
			r9 = (r6 * r11)
			r11 = (r4 * r13)
			r13 = (r22 * r17)
			K[13] = (r9 * D[3][2])
			K[15] = (r11 * D[3][3])
			K[16] = (r13 * D[3][4])
			r13 = cos(r23)
			r11 = sin(r5)
			r9 = cos(r5)
			r5 = sin(r23)
			r23 = sin(r31)
			r22 = cos(r31)
			K[26] = (r18 + D[4][4])
			K[11] = (r8 + D[5][4])
			K[24] = (r13 * r11)
			K[28] = (r13 * r9)
			r8 = (r11 * r23)
			r18 = (r11 * r22)
			r11 = (r9 * r23)
			r31 = (r9 * r22)
			K[21] = (r13 * r22)
			K[19] = (0.0 - r5)
			K[17] = (r13 * r23)
			r23 = (0.0 - r11)
			K[27] = fma(r5, r18, r23)
			r23 = (0.0 - r18)
			K[22] = fma(r5, r11, r23)
			K[18] = fma(r5, r31, r8)
			K[12] = fma(r5, r8, r31)
			K[9] = (r7 + D[6][4])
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
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[13] * r8)
			r8 = (K[15] * r5)
			r5 = (K[16] * r7)
			r7 = (r8 * K[19])
			r9 = (r8 * K[28])
			r10 = fma(r6, K[21], r7)
			r7 = (r8 * K[24])
			r11 = (0.0 * r8)
			r8 = fma(r6, K[18], r9)
			r9 = fma(K[17], r5, r10)
			r10 = fma(r6, K[27], r7)
			r7 = fma(0.0, r6, r11)
			r11 = fma(K[22], r5, r8)
			r8 = (0.0 + r9)
			r9 = fma(0.0, r5, r7)
			r7 = fma(K[12], r5, r10)
			r10 = (0.0 + r11)
			r11 = (r8 * K[14])
			r5 = (r8 * K[30])
			r6 = (r8 * K[25])
			r8 = fma(r10, K[10], r11)
			r11 = (0.0 + r7)
			r7 = fma(r10, K[23], r5)
			r5 = fma(r10, K[29], r6)
			r10 = (r9 + 1.0)
			r9 = fma(r11, K[8], r8)
			r8 = fma(r11, K[7], r7)
			r7 = fma(r11, K[20], r5)
			r11 = fma(K[26], r10, r9)
			r9 = fma(K[11], r10, r8)
			r8 = fma(K[9], r10, r7)
			r10 = (r11 * W[0][1])
			r7 = (r11 * W[1][1])
			r5 = fma(r9, W[0][2], r10)
			r10 = (r11 * W[2][1])
			r6 = fma(r9, W[1][2], r7)
			r7 = fma(r8, W[0][3], r5)
			r5 = fma(r9, W[2][2], r10)
			r10 = fma(r8, W[1][3], r6)
			r6 = (r7 + W[0][4])
			r7 = (r10 + W[1][4])
			r10 = fma(r8, W[2][3], r5)
			r5 = (r10 + W[2][4])
			r10 = (r11 * W[3][1])
			r12 = (r11 * W[11][1])
			r13 = (r11 * W[8][1])
			r14 = (r11 * W[9][1])
			r11 = fma(r9, W[3][2], r10)
			r10 = fma(r9, W[11][2], r12)
			r12 = fma(r9, W[8][2], r13)
			r13 = fma(r9, W[9][2], r14)
			r9 = fma(r8, W[8][3], r12)
			r12 = fma(r8, W[3][3], r11)
			r11 = (r5 + 0)
			r5 = fma(r8, W[11][3], r10)
			r10 = (r6 * W[7][1])
			r14 = (r6 * W[6][1])
			r6 = fma(r7, W[7][2], r10)
			r10 = fma(r7, W[6][2], r14)
			r7 = (r12 + W[3][4])
			r12 = fma(r11, W[7][3], r6)
			r6 = fma(r11, W[6][3], r10)
			r11 = fma(r7, W[7][4], r12)
			r12 = fma(r7, W[6][4], r6)
			r7 = (1.0 / r11)
			r11 = fma(r8, W[9][3], r13)
			r8 = (r12 * r7)
			r12 = (r5 + W[11][4])
			r5 = (r9 + W[8][4])
			r9 = (r11 + W[9][4])
			r11 = (r8 * r12)
			r2 = r5
			r4 = r9
			r1 = r11
			r3 = r12
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

