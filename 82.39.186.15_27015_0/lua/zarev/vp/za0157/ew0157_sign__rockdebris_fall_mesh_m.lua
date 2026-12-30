-- oink.industries
-- lua source: lua/zarev/vp/za0157/ew0157_sign__rockdebris_fall_mesh_m.lua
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
			r4 = A.ScaleAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = A.RandomAttr[1]
			r10 = sqrt(r8)
			r11 = (r6 > 0.0)
			r12 = (r2 > 0.0)
			r13 = (r10 > 0.0)
			r14 = r6
			r6 = r2
			r2 = r10
			if r11 then
				r10 = rsq(r7)
				r14 = r10
			end
			r10 = r14
			if (not r11) then
				r10 = 0
			end
			K[19] = r10
			if r12 then
				r14 = rsq(r5)
				r5 = r14
			else
				r5 = 0
			end
			r14 = mn(0.0, r9)
			r7 = r5
			if (not r11) then
				r6 = 0
			end
			K[24] = r6
			if r13 then
				r6 = rsq(r8)
				r8 = r6
			else
				r8 = 0
			end
			r6 = (r14 + (-0.0))
			r14 = clamp(r6, 0.0, 1.0)
			r6 = r8
			if r11 then
				r15 = (r10 * D[8][1])
				r2 = r15
			end
			K[21] = r2
			if r11 then
				r2 = (r10 * D[9][1])
				K[24] = r2
			end
			if r12 then
				r2 = (r5 * D[8][2])
				r15 = r2
			else
				r15 = 0
			end
			K[23] = r15
			if r12 then
				r15 = (r5 * D[9][2])
				r2 = r15
			else
				r2 = 0
			end
			K[7] = r2
			if r11 then
				r2 = (r10 * D[10][1])
				K[19] = r2
			end
			r2 = (r14 + r4)
			if r12 then
				r14 = (r5 * D[10][2])
				r7 = r14
			end
			K[17] = r7
			if (not r11) then
				K[21] = 0
			end
			if (not r12) then
				K[17] = 0
			end
			if (not r12) then
				K[7] = 0
			end
			if (not r12) then
				K[23] = 0
			end
			if r13 then
				r12 = (r8 * D[8][3])
				r11 = r12
			else
				r11 = 0
			end
			K[20] = r11
			if r13 then
				r11 = (r8 * D[9][3])
				r12 = r11
			else
				r12 = 0
			end
			K[10] = r12
			if r13 then
				r12 = (r8 * D[10][3])
				r6 = r12
			end
			K[12] = r6
			if (not r13) then
				K[12] = 0
			end
			if (not r13) then
				K[10] = 0
			end
			if (not r13) then
				K[20] = 0
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r12 = (r9 * 2.0)
			r8 = (r9 + r13)
			r11 = floor(r12)
			r12 = (r13 + r6)
			r7 = (r9 + r6)
			r14 = fma(r8, 0.5, (-0.5))
			r8 = fma(r12, 0.5, (-0.5))
			r12 = fma(r7, 0.5, (-0.5))
			r7 = (r6 * 2.0)
			r5 = (r11 > 0.0)
			r4 = (r5 and 1.0 or 0.0)
			r5 = floor(r7)
			r7 = (r13 * 2.0)
			r10 = floor(r7)
			r7 = (r3 + (-0.14000000059604645))
			r15 = (r3 + 0)
			r16 = (r14 * 0.01745329238474369)
			r14 = (r11 < 0.0)
			r11 = (r14 and 1.0 or 0.0)
			r14 = (r8 * 0.01745329238474369)
			r8 = fma((-0.37837842300566937), r7, 1.0800000429153442)
			r17 = fma((-0.37837842300566937), r7, 1.0800000429153442)
			r18 = fma((-0.37837842300566937), r7, 1.0800000429153442)
			r7 = fma(r15, 0, 1.0800000429153442)
			r19 = fma(r15, 0, 1.0800000429153442)
			r20 = (r10 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = fma(r15, 0, 1.0800000429153442)
			r15 = (r3 + (-0.87999999523162842))
			r22 = (r10 > 0.0)
			r10 = (r22 and 1.0 or 0.0)
			r22 = (0.0 - r11)
			r11 = (r22 + r4)
			r22 = (r5 < 0.0)
			r4 = (r22 and 1.0 or 0.0)
			r22 = (r5 > 0.0)
			r5 = (r22 and 1.0 or 0.0)
			r22 = fma(r15, (-6.6666665010982156), 0.80000001192092896)
			r23 = (0.0 - r21)
			r21 = (r23 + r10)
			r23 = fma(r15, (-6.6666665010982156), 0.80000001192092896)
			r10 = fma(r15, (-6.6666665010982156), 0.80000001192092896)
			r15 = (0.0 - r4)
			r4 = (r15 + r5)
			r5 = (r3 >= 0)
			r15 = (r5 and 1.0 or 0.0)
			r5 = (r3 >= 0.14000000059604645)
			r24 = (r5 and 1.0 or 0.0)
			r5 = (r12 * 0.01745329238474369)
			r12 = (r4 * 1)
			r4 = fma(r15, (-1.0800000429153442), 1.0800000429153442)
			r25 = fma(r15, (-1.0800000429153442), 1.0800000429153442)
			r26 = fma(r15, (-1.0800000429153442), 1.0800000429153442)
			r27 = (0.0 - r24)
			r28 = fma(r15, r27, r15)
			r15 = fma(r16, 2.0, 0.052359879016876221)
			r16 = fma(r14, 2.0, 0.052359879016876221)
			r14 = fma(r5, 2.0, 0.052359879016876221)
			r5 = (r3 >= 0.87999999523162842)
			r27 = (r5 and 1.0 or 0.0)
			r5 = (r21 * 1)
			r21 = fma(r7, r28, r25)
			r25 = fma(r19, r28, r4)
			r19 = fma(r20, r28, r26)
			r20 = A.InitRotateAttr[1]
			r28 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r4 = (r3 >= 1)
			r3 = (r4 and 1.0 or 0.0)
			r4 = (0.0 - r27)
			r7 = fma(r24, r4, r24)
			r24 = (r11 * 1)
			r11 = A.ScaleAttr[2]
			r4 = A.ScaleAttr[4]
			r29 = fma(r8, r7, r21)
			r8 = fma(r17, r7, r25)
			r25 = A.ScaleAttr[3]
			r17 = (0.0 - r3)
			r21 = fma(r27, r17, r27)
			r17 = fma(r18, r7, r19)
			r18 = (r15 * r5)
			r19 = (r14 * r24)
			r7 = fma(r22, r21, r29)
			r22 = fma(r23, r21, r8)
			r23 = fma(r10, r21, r17)
			r17 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r10 = A.LocalVecAttr[3]
			r8 = fma(r18, (-2.0), r15)
			r18 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r29 = A.LocalPosAttr[3]
			r27 = (r1 + D[2][4])
			r30 = (r16 * r12)
			r31 = (r24 * r26)
			r24 = (r5 * r20)
			r5 = (r12 * r28)
			r12 = fma(r19, (-2.0), r14)
			r14 = (r27 * r27)
			r19 = fma(r30, (-2.0), r16)
			r16 = fma(r31, (-2.0), r26)
			r31 = fma(r24, (-2.0), r20)
			r20 = fma(r3, 0, r22)
			r22 = fma(r5, (-2.0), r28)
			r28 = (r14 * 0.0030000000260770321)
			r14 = fma(r3, 0, r7)
			r7 = fma(r3, 0, r23)
			r3 = (r9 + (-0.5))
			r9 = (r6 + (-0.5))
			r6 = (r13 + (-0.5))
			r13 = (r28 * 0.5)
			r23 = (r13 * (-1))
			r13 = (r28 * 0.5)
			r5 = (r13 * 0)
			r13 = (r28 * 0.5)
			r28 = (r13 * 0)
			r13 = fma(r9, 6.2831854820251465, r16)
			r9 = fma(r6, 6.2831854820251465, r22)
			r6 = fma(r3, 6.2831854820251465, r31)
			r3 = fma(r27, r17, r28)
			r28 = fma(r27, r21, r23)
			r23 = fma(r27, r10, r5)
			r27 = (r20 * r11)
			r11 = (r2 * r14)
			r14 = fma(r12, r1, r13)
			r12 = fma(r19, r1, r9)
			r19 = (r7 * r25)
			r7 = fma(r8, r1, r6)
			r8 = fma(r3, r4, r18)
			r18 = fma(r28, r4, r15)
			r28 = fma(r23, r4, r29)
			K[26] = (r27 * D[3][3])
			K[22] = (r11 * D[3][2])
			K[28] = (r19 * D[3][4])
			r19 = sin(r12)
			r11 = cos(r12)
			r12 = (r8 * D[6][1])
			r27 = cos(r14)
			r23 = sin(r14)
			r14 = cos(r7)
			r29 = (r8 * D[4][1])
			r4 = (r8 * D[5][1])
			K[15] = sin(r7)
			r7 = fma(r18, D[6][2], r12)
			r12 = fma(r18, D[4][2], r29)
			r29 = fma(r18, D[5][2], r4)
			r4 = (r19 * r27)
			r18 = (r11 * r23)
			r8 = (r11 * r27)
			K[18] = (r14 * r27)
			r27 = (r23 * r19)
			K[29] = (r14 * r11)
			K[30] = (r14 * r23)
			r23 = (r14 * r19)
			r19 = (0.0 - r18)
			K[25] = fma(K[15], r4, r19)
			r19 = fma(r28, D[6][3], r7)
			r7 = fma(r28, D[4][3], r12)
			K[27] = fma(K[15], r8, r27)
			K[8] = fma(K[15], r27, r8)
			r27 = fma(r28, D[5][3], r29)
			r28 = (0.0 - r4)
			K[9] = fma(K[15], r18, r28)
			K[14] = (0.0 - r23)
			K[11] = (r7 + D[4][4])
			K[13] = (r27 + D[5][4])
			K[16] = (r19 + D[6][4])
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
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[22] * r8)
			r8 = (K[28] * r7)
			r7 = (K[26] * r5)
			r5 = (K[25] * r8)
			r9 = (K[18] * r8)
			r10 = (0.0 * r8)
			r11 = (K[27] * r8)
			r8 = fma(K[8], r6, r5)
			r5 = fma(r6, K[30], r9)
			r9 = fma(0.0, r6, r10)
			r10 = fma(K[9], r6, r11)
			r6 = fma(r7, K[14], r8)
			r8 = fma(K[15], r7, r5)
			r5 = (0.0 - r7)
			r11 = fma(K[29], r5, r10)
			r5 = (0.0 + r6)
			r6 = (0.0 + r8)
			r8 = (0.0 + r11)
			r11 = (r5 * K[21])
			r10 = (r5 * K[24])
			r12 = (0.0 - r7)
			r7 = fma(0.0, r12, r9)
			r12 = fma(r6, K[23], r11)
			r11 = (r5 * K[19])
			r5 = fma(r6, K[7], r10)
			r10 = (r7 + 1.0)
			r7 = fma(r8, K[20], r12)
			r12 = fma(r6, K[17], r11)
			r11 = fma(r8, K[10], r5)
			r5 = fma(K[11], r10, r7)
			r7 = fma(r8, K[12], r12)
			r8 = fma(K[13], r10, r11)
			r11 = (r5 * W[9][1])
			r12 = (r5 * W[11][1])
			r6 = (r5 * W[10][1])
			r9 = (r5 * W[8][1])
			r5 = fma(K[16], r10, r7)
			r10 = fma(r8, W[9][2], r11)
			r11 = fma(r8, W[11][2], r12)
			r12 = fma(r8, W[10][2], r6)
			r6 = fma(r8, W[8][2], r9)
			r9 = fma(r5, W[9][3], r10)
			r10 = fma(r5, W[11][3], r11)
			r11 = fma(r5, W[10][3], r12)
			r12 = fma(r5, W[8][3], r6)
			r5 = (r9 + W[9][4])
			r9 = (r10 + W[11][4])
			r10 = (r11 + W[10][4])
			r11 = (r12 + W[8][4])
			r2 = r11
			r4 = r5
			r1 = r10
			r3 = r9
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

