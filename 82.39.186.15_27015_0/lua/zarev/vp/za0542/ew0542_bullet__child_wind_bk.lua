-- oink.industries
-- lua source: lua/zarev/vp/za0542/ew0542_bullet__child_wind_bk.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33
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
			r5 = A.ScaleAttr[1]
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = sqrt(r10)
			r12 = (r7 > 0.0)
			r13 = (r9 > 0.0)
			r14 = (r11 > 0.0)
			r15 = r7
			r7 = r9
			r9 = r5
			r16 = r11
			if r12 then
				r11 = rsq(r2)
				r2 = r11
			else
				r2 = 0
			end
			r11 = (r8 + r5)
			r8 = r2
			if r13 then
				r2 = rsq(r6)
				r15 = r2
			end
			r2 = r15
			if (not r12) then
				r8 = 0
			end
			K[14] = r8
			if r14 then
				r6 = rsq(r10)
				r7 = r6
			end
			r6 = r7
			if r12 then
				r7 = (r8 * D[8][1])
				K[29] = r7
			else
				K[29] = 0
			end
			if r12 then
				r7 = (r8 * D[9][1])
				K[18] = r7
			else
				K[18] = 0
			end
			if r13 then
				r7 = (r15 * D[8][2])
				r10 = r7
			else
				r10 = 0
			end
			K[10] = r10
			if r13 then
				r10 = (r15 * D[9][2])
				r9 = r10
			end
			K[13] = r9
			if r12 then
				r12 = (r8 * D[10][1])
				K[14] = r12
			end
			if r13 then
				r12 = (r15 * D[10][2])
				r2 = r12
			end
			K[9] = r2
			if (not r13) then
				K[9] = 0
			end
			if (not r13) then
				K[13] = 0
			end
			if (not r13) then
				K[10] = 0
			end
			if (not r14) then
				r6 = 0
			end
			K[17] = r6
			if (not r14) then
				r16 = 0
			end
			K[23] = r16
			if r14 then
				r16 = (r6 * D[8][3])
				K[27] = r16
			else
				K[27] = 0
			end
			if r14 then
				r16 = (r6 * D[9][3])
				K[23] = r16
			end
			if r14 then
				r14 = (r6 * D[10][3])
				K[17] = r14
			end
			r14 = (1.0 / r3)
			r3 = (r1 * r14)
			r14 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r16 = (r4 * 2.0)
			r13 = floor(r16)
			r16 = (r14 * 2.0)
			r2 = floor(r16)
			r16 = (r13 < 0.0)
			r12 = (r16 and 1.0 or 0.0)
			r16 = (r3 + 0)
			r15 = (r13 > 0.0)
			r13 = (r15 and 1.0 or 0.0)
			r15 = (r6 * 2.0)
			r8 = (0.0 - r12)
			r12 = (r8 + r13)
			r8 = floor(r15)
			r15 = (r3 + (-0.18000000715255737))
			r13 = fma(1.1666668322351179, r16, 0.38999998569488525)
			r9 = fma(1.1666668322351179, r16, 0.38999998569488525)
			r10 = fma(1.1666668322351179, r16, 0.38999998569488525)
			r16 = (r2 < 0.0)
			r7 = (r16 and 1.0 or 0.0)
			r16 = (r2 > 0.0)
			r2 = (r16 and 1.0 or 0.0)
			r16 = fma(r15, 0.6470587822805195, 0.60000002384185791)
			r5 = fma(r15, 0.6470587822805195, 0.60000002384185791)
			r17 = (r3 + (-0.51999998092651367))
			r18 = fma(r15, 0.6470587822805195, 0.60000002384185791)
			r15 = (0.0 - r7)
			r7 = (r15 + r2)
			r15 = (r4 + r14)
			r2 = (r14 + r6)
			r19 = (r4 + r6)
			r20 = (r8 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = (r8 > 0.0)
			r8 = (r20 and 1.0 or 0.0)
			r20 = fma(r17, 0.375, 0.81999999284744263)
			r22 = fma(r15, 0.5, (-0.5))
			r15 = fma(r2, 0.5, (-0.5))
			r2 = fma(r19, 0.5, (-0.5))
			r19 = A.InitRotateAttr[1]
			r23 = A.InitRotateAttr[2]
			r24 = A.InitRotateAttr[3]
			r25 = fma(r17, 0.375, 0.81999999284744263)
			r26 = (0.0 - r21)
			r21 = (r26 + r8)
			r26 = fma(r17, 0.375, 0.81999999284744263)
			r17 = (r3 >= 0)
			r8 = (r17 and 1.0 or 0.0)
			r17 = (r3 >= 0.18000000715255737)
			r27 = (r17 and 1.0 or 0.0)
			r17 = (r15 * 0)
			r15 = fma(r8, (-0.38999998569488525), 0.38999998569488525)
			r28 = fma(r8, (-0.38999998569488525), 0.38999998569488525)
			r29 = fma(r8, (-0.38999998569488525), 0.38999998569488525)
			r30 = (0.0 - r27)
			r31 = fma(r8, r30, r8)
			r30 = (r1 * (-0.058893721300315914))
			r1 = (r22 * 0)
			r22 = fma(r17, 2.0, 0)
			r17 = (r21 * 0)
			r21 = (r7 * 0)
			r7 = fma(r9, r31, r15)
			r15 = (r12 * 0)
			r12 = (r2 * 0.01745329238474369)
			r2 = (r3 >= 0.51999998092651367)
			r9 = (r2 and 1.0 or 0.0)
			r2 = fma(r10, r31, r28)
			r28 = exp2(r30)
			r30 = fma(r1, 2.0, 0)
			r1 = (r22 * r17)
			r10 = (r21 * r19)
			r8 = (r15 * r24)
			r32 = fma(r12, 2.0, 0.052359879016876221)
			r12 = (r17 * r23)
			r17 = (0.0 - r9)
			r33 = fma(r27, r17, r27)
			r27 = (r3 >= 1)
			r3 = (r27 and 1.0 or 0.0)
			r27 = fma(r10, (-2.0), r19)
			r10 = fma(r8, (-2.0), r24)
			r8 = (r32 * r15)
			r15 = fma(r12, (-2.0), r23)
			r12 = (r6 + (-0.5))
			r6 = (r14 + (-0.5))
			r14 = fma(r18, r33, r2)
			r18 = A.ScaleAttr[3]
			r2 = fma(r13, r31, r29)
			r31 = (r30 * r21)
			r21 = fma(r28, (-24.99998658896212), 24.99998658896212)
			r28 = fma(r1, (-2.0), r22)
			r1 = (r4 + (-0.5))
			r4 = fma(r8, (-2.0), r32)
			r32 = fma(r12, 6.2831854820251465, r10)
			r12 = fma(r6, 0.052359879016876221, r15)
			r6 = (0.0 - r3)
			r15 = fma(r9, r6, r9)
			r9 = fma(r31, (-2.0), r30)
			r30 = fma(r1, 0, r27)
			r1 = fma(r16, r33, r2)
			r16 = fma(r4, r21, r32)
			r32 = fma(r28, r21, r12)
			r12 = A.ScaleAttr[2]
			r28 = fma(r26, r15, r14)
			r14 = fma(r9, r21, r30)
			r21 = fma(r5, r33, r7)
			r5 = fma(r20, r15, r1)
			r20 = cos(r16)
			r1 = sin(r16)
			r16 = fma(r3, 1, r28)
			r28 = sin(r32)
			r33 = cos(r32)
			r32 = fma(r25, r15, r21)
			K[22] = sin(r14)
			r25 = fma(r3, 1, r5)
			r5 = (r16 * r18)
			r18 = cos(r14)
			r14 = fma(r3, 1, r32)
			r3 = (r11 * r25)
			K[30] = (r5 * D[3][4])
			r5 = (r20 * r28)
			r25 = (r33 * r1)
			K[15] = (r3 * D[3][2])
			r3 = (r14 * r12)
			r14 = (r20 * r33)
			r12 = (0.0 - r25)
			K[12] = fma(K[22], r5, r12)
			r12 = (r1 * r28)
			K[19] = (r3 * D[3][3])
			K[28] = (r18 * r20)
			r20 = A.LocalPosAttr[1]
			r3 = A.LocalPosAttr[2]
			r11 = A.LocalPosAttr[3]
			K[16] = fma(K[22], r12, r14)
			K[24] = (r18 * r1)
			r1 = (r18 * r28)
			K[21] = fma(K[22], r14, r12)
			r14 = (0.0 - r5)
			K[20] = fma(K[22], r25, r14)
			r14 = (r18 * r33)
			K[7] = (0.0 - r1)
			r1 = (r20 * D[4][1])
			r18 = (r20 * D[6][1])
			r33 = (r20 * D[5][1])
			K[11] = (0.0 - r14)
			r14 = fma(r3, D[4][2], r1)
			r1 = fma(r3, D[5][2], r33)
			r33 = fma(r3, D[6][2], r18)
			r3 = fma(r11, D[4][3], r14)
			r14 = fma(r11, D[5][3], r1)
			K[25] = (r3 + D[4][4])
			r3 = fma(r11, D[6][3], r33)
			K[8] = (r14 + D[5][4])
			K[26] = (r3 + D[6][4])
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
			r5 = (K[30] * r7)
			r7 = fma(0.5, 0, r6)
			r6 = (K[15] * r8)
			r8 = (K[12] * r5)
			r9 = (K[19] * r7)
			r7 = (K[28] * r5)
			r10 = fma(K[16], r6, r8)
			r8 = fma(r6, K[24], r7)
			r7 = (K[21] * r5)
			r11 = fma(r9, K[7], r10)
			r10 = (0.0 * r5)
			r5 = fma(K[22], r9, r8)
			r8 = fma(K[20], r6, r7)
			r7 = (0.0 + r11)
			r11 = fma(0.0, r6, r10)
			r10 = (0.0 + r5)
			r5 = (r7 * K[29])
			r6 = fma(r9, K[11], r8)
			r8 = (0.0 - r9)
			r9 = fma(0.0, r8, r11)
			r8 = fma(r10, K[10], r5)
			r5 = (r7 * K[18])
			r11 = (0.0 + r6)
			r6 = (r7 * K[14])
			r7 = fma(r10, K[13], r5)
			r5 = fma(r11, K[27], r8)
			r8 = (r9 + 1.0)
			r9 = fma(r10, K[9], r6)
			r10 = fma(r11, K[23], r7)
			r7 = fma(K[25], r8, r5)
			r5 = fma(r11, K[17], r9)
			r9 = fma(K[8], r8, r10)
			r10 = (r7 * W[11][1])
			r11 = (r7 * W[10][1])
			r6 = (r7 * W[9][1])
			r12 = (r7 * W[8][1])
			r7 = fma(K[26], r8, r5)
			r5 = fma(r9, W[11][2], r10)
			r10 = fma(r9, W[10][2], r11)
			r11 = fma(r9, W[9][2], r6)
			r6 = fma(r9, W[8][2], r12)
			r9 = fma(r7, W[11][3], r5)
			r5 = fma(r7, W[10][3], r10)
			r10 = fma(r7, W[9][3], r11)
			r11 = fma(r7, W[8][3], r6)
			r6 = (r9 + W[11][4])
			r9 = (r5 + W[10][4])
			r5 = (r10 + W[9][4])
			r10 = (r11 + W[8][4])
			r2 = r10
			r3 = r5
			r1 = r9
			r4 = r6
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

