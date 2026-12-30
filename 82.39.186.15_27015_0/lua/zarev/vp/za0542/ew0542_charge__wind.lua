-- oink.industries
-- lua source: lua/zarev/vp/za0542/ew0542_charge__wind.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30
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
			if r11 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = r2
			if (not r11) then
				r5 = 0
			end
			K[27] = r5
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
			K[22] = r2
			if r9 then
				r6 = rsq(r10)
				r10 = r6
			else
				r10 = 0
			end
			r6 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[30] = r10
			else
				K[30] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[16] = r10
			else
				K[16] = 0
			end
			if r12 then
				r10 = (r2 * D[8][2])
				r13 = r10
			else
				r13 = 0
			end
			K[8] = r13
			if r12 then
				r13 = (r2 * D[9][2])
				r10 = r13
			else
				r10 = 0
			end
			r13 = (r8 + r7)
			K[18] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[27] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[22] = r11
			end
			if (not r12) then
				K[18] = 0
			end
			if (not r12) then
				K[8] = 0
			end
			if (not r9) then
				r6 = 0
			end
			K[20] = r6
			if r9 then
				r12 = (r6 * D[8][3])
				K[25] = r12
			else
				K[25] = 0
			end
			if r9 then
				r12 = (r6 * D[9][3])
				K[7] = r12
			else
				K[7] = 0
			end
			if r9 then
				r9 = (r6 * D[10][3])
				K[20] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r6 = (r4 * 2.0)
			r12 = floor(r6)
			r6 = A.RandomAttr[3]
			r11 = (r3 + 0)
			r2 = (r12 < 0.0)
			r5 = (r2 and 1.0 or 0.0)
			r2 = (r12 > 0.0)
			r12 = (r2 and 1.0 or 0.0)
			r2 = (r6 * 2.0)
			r10 = (r9 * 2.0)
			r7 = floor(r2)
			r2 = fma(r11, 2.6666665010982156, 0)
			r8 = floor(r10)
			r10 = (r3 + (-0.18000000715255737))
			r14 = (0.0 - r5)
			r5 = (r14 + r12)
			r14 = (r3 >= 0)
			r12 = (r14 and 1.0 or 0.0)
			r14 = fma(r11, 2.6666665010982156, 0)
			r15 = (r3 >= 0.18000000715255737)
			r16 = (r15 and 1.0 or 0.0)
			r15 = fma(r11, 2.6666665010982156, 0)
			r11 = fma(r10, 1.3913045112036653, 0.47999998927116394)
			r17 = fma(r10, 1.3913045112036653, 0.47999998927116394)
			r18 = (r3 + (-0.40999999642372131))
			r19 = fma(r10, 1.3913045112036653, 0.47999998927116394)
			r10 = fma(r12, 0, 0)
			r20 = fma(r12, 0, 0)
			r21 = fma(r12, 0, 0)
			r22 = (r7 < 0.0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = (0.0 - r16)
			r24 = fma(r12, r22, r12)
			r12 = (r7 > 0.0)
			r7 = (r12 and 1.0 or 0.0)
			r12 = fma(0.33898302858775131, r18, 0.80000001192092896)
			r22 = (r8 < 0.0)
			r25 = (r22 and 1.0 or 0.0)
			r22 = fma(0.33898302858775131, r18, 0.80000001192092896)
			r26 = (r8 > 0.0)
			r8 = (r26 and 1.0 or 0.0)
			r26 = fma(r2, r24, r10)
			r2 = (0.0 - r23)
			r23 = (r2 + r7)
			r7 = (r4 + r9)
			r2 = (r4 + r6)
			r10 = fma(0.33898302858775131, r18, 0.80000001192092896)
			r18 = (0.0 - r25)
			r25 = (r18 + r8)
			r8 = (r3 >= 0.40999999642372131)
			r18 = (r8 and 1.0 or 0.0)
			r8 = (r1 * (-0.029146317580716615))
			r27 = (r3 >= 1)
			r3 = (r27 and 1.0 or 0.0)
			r27 = A.InitRotateAttr[1]
			r28 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r30 = fma(r7, 0.5, (-0.5))
			r7 = fma(r2, 0.5, (-0.5))
			r2 = fma(r14, r24, r20)
			r14 = (0.0 - r18)
			r20 = fma(r16, r14, r16)
			r16 = (r30 * 0)
			r30 = (r9 + r6)
			r14 = exp2(r8)
			r8 = (r7 * 0)
			r7 = fma(r17, r20, r2)
			r2 = (r23 * 1)
			r23 = fma(r15, r24, r21)
			r21 = fma(r30, 0.5, (-0.5))
			r30 = (r25 * 0)
			r25 = A.ScaleAttr[3]
			r15 = fma(r16, 2.0, 0)
			r16 = fma(r8, 2.0, 0)
			r8 = (r5 * 0)
			r5 = (r21 * 0)
			r21 = (0.0 - r3)
			r24 = fma(r18, r21, r18)
			r18 = fma(r11, r20, r26)
			r11 = (r30 * r27)
			r26 = (r2 * r28)
			r21 = (r8 * r29)
			r17 = fma(r5, 2.0, 0)
			r5 = fma(r19, r20, r23)
			r20 = A.ScaleAttr[2]
			r19 = fma(r12, r24, r7)
			r12 = A.ScaleAttr[4]
			r7 = fma(r11, (-2.0), r27)
			r27 = (r4 + (-0.5))
			r4 = fma(r21, (-2.0), r29)
			r21 = (r15 * r30)
			r30 = (r16 * r8)
			r8 = (r6 + (-0.5))
			r6 = fma(r26, (-2.0), r28)
			r28 = fma(r27, 0, r7)
			r27 = fma(r14, (-50.000047683761295), 50.000047683761295)
			r14 = fma(r21, (-2.0), r15)
			r15 = (r17 * r2)
			r2 = (r9 + (-0.5))
			r9 = fma(r30, (-2.0), r16)
			r30 = fma(r8, 6.2831854820251465, r4)
			r8 = fma(r10, r24, r18)
			r10 = fma(r15, (-2.0), r17)
			r17 = fma(r2, 0, r6)
			r6 = fma(r14, r27, r28)
			r28 = fma(r9, r27, r30)
			r9 = fma(r22, r24, r5)
			r5 = fma(r3, 1, r19)
			r19 = fma(r10, r27, r17)
			r10 = A.LocalPosAttr[1]
			r17 = A.LocalPosAttr[2]
			r27 = A.LocalPosAttr[3]
			r22 = A.LocalVecAttr[1]
			r24 = A.LocalVecAttr[2]
			r30 = A.LocalVecAttr[3]
			r14 = fma(r3, 1, r8)
			r8 = cos(r28)
			r2 = fma(r3, 1, r9)
			r9 = sin(r6)
			r3 = (r1 + D[2][4])
			r1 = cos(r6)
			r6 = (r5 * r20)
			r5 = sin(r28)
			K[10] = sin(r19)
			r28 = (r13 * r14)
			r14 = cos(r19)
			r19 = (r3 * r3)
			K[13] = (r6 * D[3][3])
			K[12] = (r28 * D[3][2])
			r28 = (r19 * 0)
			r19 = (r9 * r8)
			r6 = (r5 * r1)
			r13 = (r2 * r25)
			r2 = (r9 * r5)
			r25 = (r28 * 0.5)
			r20 = (r25 * (-1))
			r25 = (r28 * 0.5)
			r15 = (r25 * 0)
			r25 = (r1 * r8)
			r18 = (0.0 - r6)
			K[11] = fma(K[10], r19, r18)
			r18 = (r28 * 0.5)
			r28 = (r18 * 0)
			K[9] = (r13 * D[3][4])
			K[14] = (r8 * r14)
			K[15] = fma(K[10], r2, r25)
			r8 = fma(r3, r22, r28)
			r22 = fma(r3, r24, r20)
			r20 = fma(r3, r30, r15)
			K[28] = fma(K[10], r25, r2)
			K[21] = (r5 * r14)
			K[24] = (r9 * r14)
			r9 = (0.0 - r19)
			K[29] = fma(K[10], r6, r9)
			r6 = fma(r8, r12, r10)
			r10 = fma(r22, r12, r17)
			r17 = fma(r20, r12, r27)
			K[26] = (r1 * r14)
			r1 = (r6 * D[4][1])
			r14 = (r6 * D[6][1])
			r20 = (r6 * D[5][1])
			r6 = fma(r10, D[4][2], r1)
			r1 = fma(r10, D[6][2], r14)
			r14 = fma(r10, D[5][2], r20)
			r10 = fma(r17, D[4][3], r6)
			r6 = fma(r17, D[5][3], r14)
			K[23] = (r10 + D[4][4])
			r10 = fma(r17, D[6][3], r1)
			K[19] = (r6 + D[5][4])
			K[17] = (r10 + D[6][4])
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[13] * r8)
			r8 = (K[12] * r6)
			r6 = (r5 * K[11])
			r9 = (K[9] * r7)
			r7 = (r5 * K[15])
			r10 = fma(r8, K[14], r6)
			r6 = fma(r8, K[21], r7)
			r7 = fma(K[28], r9, r10)
			r10 = (r5 * K[24])
			r11 = (0.0 * r5)
			r5 = fma(K[29], r9, r6)
			r6 = (0.0 + r7)
			r7 = (0.0 - r8)
			r12 = fma(K[10], r7, r10)
			r10 = fma(0.0, r8, r11)
			r8 = (0.0 + r5)
			r5 = (r6 * K[30])
			r11 = fma(K[26], r9, r12)
			r12 = (r6 * K[16])
			r7 = fma(r8, K[8], r5)
			r5 = (0.0 + r11)
			r11 = fma(0.0, r9, r10)
			r9 = fma(r8, K[18], r12)
			r12 = (r6 * K[27])
			r6 = fma(r5, K[25], r7)
			r7 = (r11 + 1.0)
			r11 = fma(r8, K[22], r12)
			r8 = fma(r5, K[7], r9)
			r9 = fma(K[23], r7, r6)
			r6 = fma(r5, K[20], r11)
			r11 = fma(K[19], r7, r8)
			r8 = (r9 * W[10][1])
			r5 = (r9 * W[9][1])
			r12 = (r9 * W[8][1])
			r10 = (r9 * W[11][1])
			r9 = fma(K[17], r7, r6)
			r6 = fma(r11, W[10][2], r8)
			r8 = fma(r11, W[9][2], r5)
			r5 = fma(r11, W[8][2], r12)
			r12 = fma(r11, W[11][2], r10)
			r11 = fma(r9, W[10][3], r6)
			r6 = fma(r9, W[9][3], r8)
			r8 = fma(r9, W[8][3], r5)
			r5 = fma(r9, W[11][3], r12)
			r12 = (r11 + W[10][4])
			r11 = (r6 + W[9][4])
			r6 = (r8 + W[8][4])
			r8 = (r5 + W[11][4])
			r2 = r6
			r3 = r11
			r1 = r12
			r4 = r8
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

