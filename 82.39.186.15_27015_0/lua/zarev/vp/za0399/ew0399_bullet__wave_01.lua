-- oink.industries
-- lua source: lua/zarev/vp/za0399/ew0399_bullet__wave_01.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37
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
			K[13] = r5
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
				r10 = r6
			else
				r10 = 0
			end
			r6 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[33] = r10
			else
				K[33] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[19] = r10
			else
				K[19] = 0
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
			K[21] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[13] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[29] = r11
			end
			if (not r12) then
				K[21] = 0
			end
			if (not r12) then
				K[8] = 0
			end
			if (not r9) then
				r6 = 0
			end
			K[15] = r6
			if r9 then
				r12 = (r6 * D[8][3])
				K[11] = r12
			else
				K[11] = 0
			end
			if r9 then
				r12 = (r6 * D[9][3])
				K[7] = r12
			else
				K[7] = 0
			end
			if r9 then
				r9 = (r6 * D[10][3])
				K[15] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r12 = A.ScaleAttr[4]
			r11 = (r4 * 2.0)
			r2 = floor(r11)
			r11 = (r1 + D[2][4])
			r5 = A.LocalVecAttr[1]
			r10 = A.LocalVecAttr[2]
			r7 = A.LocalVecAttr[3]
			r8 = (r2 < 0.0)
			r14 = (r8 and 1.0 or 0.0)
			r8 = (r6 * 2.0)
			r15 = (r2 > 0.0)
			r2 = (r15 and 1.0 or 0.0)
			r15 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r17 = A.LocalPosAttr[3]
			r18 = (r11 * r11)
			r19 = (0.0 - r14)
			r14 = (r19 + r2)
			r19 = (r9 * 2.0)
			r2 = (r18 * 0)
			r18 = floor(r8)
			r8 = (r3 + (-0.20999999344348907))
			r20 = floor(r19)
			r19 = (r3 + 0)
			r21 = (r2 * 0.5)
			r22 = (r21 * (-1))
			r21 = fma(0.30230015065818799, r8, 0.72272998094558716)
			r23 = fma(0.30230015065818799, r8, 0.72272998094558716)
			r24 = fma(0.30230015065818799, r8, 0.72272998094558716)
			r8 = fma(r19, 0.40566667052204664, 0.63753998279571533)
			r25 = fma(r19, 0.40566667052204664, 0.63753998279571533)
			r26 = fma(r19, 0.40566667052204664, 0.63753998279571533)
			r19 = (r3 + (-0.40999999642372131))
			r27 = (r2 * 0.5)
			r28 = (r27 * 0)
			r27 = (r2 * 0.5)
			r2 = (r27 * 0)
			r27 = fma(r11, r5, r2)
			r2 = fma(0.21831023910198408, r19, 0.78319001197814941)
			r5 = fma(0.21831023910198408, r19, 0.78319001197814941)
			r29 = fma(0.21831023910198408, r19, 0.78319001197814941)
			r19 = (r3 + (-0.69999998807907104))
			r30 = fma(r11, r10, r22)
			r10 = fma(r27, r12, r15)
			r27 = (r20 < 0.0)
			r15 = (r27 and 1.0 or 0.0)
			r27 = fma(r11, r7, r28)
			r7 = (r20 > 0.0)
			r20 = (r7 and 1.0 or 0.0)
			r7 = fma(r19, 0.20116666153404469, 0.8464999794960022)
			r28 = (r18 < 0.0)
			r11 = (r28 and 1.0 or 0.0)
			r28 = fma(r19, 0.20116666153404469, 0.8464999794960022)
			r22 = (r18 > 0.0)
			r18 = (r22 and 1.0 or 0.0)
			r22 = fma(r30, r12, r16)
			r16 = (r10 * D[6][1])
			r30 = (r10 * D[5][1])
			r31 = (r10 * D[4][1])
			r10 = fma(r27, r12, r17)
			r17 = fma(r19, 0.20116666153404469, 0.8464999794960022)
			r19 = (0.0 - r11)
			r11 = (r19 + r18)
			r19 = fma(r22, D[6][2], r16)
			r16 = fma(r22, D[5][2], r30)
			r30 = fma(r22, D[4][2], r31)
			r22 = (r9 + r6)
			r31 = (r4 + r9)
			r18 = (r3 >= 0)
			r12 = (r18 and 1.0 or 0.0)
			r18 = (r4 + r6)
			r27 = fma(r22, 0.5, (-0.5))
			r22 = fma(r31, 0.5, (-0.5))
			r31 = (0.0 - r15)
			r15 = (r31 + r20)
			r20 = fma(r12, (-0.63753998279571533), 0.63753998279571533)
			r31 = (r27 * 0)
			r27 = (r3 >= 0.20999999344348907)
			r32 = (r27 and 1.0 or 0.0)
			r27 = fma(r18, 0.5, (-0.5))
			r18 = (r22 * 0)
			r22 = fma(r10, D[4][3], r30)
			r30 = fma(r12, (-0.63753998279571533), 0.63753998279571533)
			r33 = fma(r12, (-0.63753998279571533), 0.63753998279571533)
			r34 = fma(r31, 2.0, 0.034906584769487381)
			r31 = (r27 * 0)
			r27 = (0.0 - r32)
			r35 = fma(r12, r27, r12)
			r27 = fma(r10, D[5][3], r16)
			K[28] = (r22 + D[4][4])
			r22 = (r1 * (-0.1202942075464391))
			r1 = fma(r31, 2.0, 0)
			r31 = fma(r8, r35, r30)
			r30 = fma(r10, D[6][3], r19)
			K[24] = (r27 + D[5][4])
			r27 = (0.0 - W[17][1])
			r19 = (K[28] + r27)
			r27 = fma(r18, 2.0, 0)
			r18 = exp2(r22)
			K[22] = (r30 + D[6][4])
			r30 = (0.0 - W[17][2])
			r22 = (K[24] + r30)
			r30 = (r19 * r19)
			r10 = (r3 >= 0.40999999642372131)
			r8 = (r10 and 1.0 or 0.0)
			r10 = fma(r25, r35, r20)
			r20 = A.InitRotateAttr[1]
			r25 = A.InitRotateAttr[2]
			r16 = A.InitRotateAttr[3]
			r12 = (0.0 - W[17][3])
			r36 = (K[22] + r12)
			r12 = fma(r22, r22, r30)
			r30 = (0.0 - r8)
			r37 = fma(r32, r30, r32)
			r32 = (r15 * 0)
			r15 = (r3 >= 0.69999998807907104)
			r30 = (r15 and 1.0 or 0.0)
			r15 = fma(r26, r35, r33)
			r33 = (r11 * 0)
			r11 = fma(r36, r36, r12)
			r12 = fma(r21, r37, r31)
			r31 = rsq(r11)
			r11 = (r14 * 0)
			r14 = (r27 * r32)
			r21 = fma(r23, r37, r10)
			r23 = fma(r18, (-12.500002607703752), 12.500002607703752)
			r18 = (0.0 - r30)
			r10 = fma(r8, r18, r8)
			r18 = (r34 * r33)
			r8 = fma(r24, r37, r15)
			r24 = A.ScaleAttr[3]
			r15 = fma(r14, (-2.0), r27)
			r27 = fma(r5, r10, r21)
			r5 = (r32 * r20)
			r32 = (0.0 - r31)
			K[18] = (r19 * r32)
			r32 = (r1 * r11)
			r21 = fma(r18, (-2.0), r34)
			r34 = (r3 >= 1)
			r3 = (r34 and 1.0 or 0.0)
			r34 = (0.0 - r31)
			K[16] = (r22 * r34)
			r34 = fma(r5, (-2.0), r20)
			r20 = fma(K[18], 0.20000000298023224, r19)
			r19 = (r33 * r25)
			r33 = (r11 * r16)
			r11 = fma(r32, (-2.0), r1)
			r32 = A.ScaleAttr[2]
			r1 = fma(r2, r10, r12)
			r12 = fma(K[16], 0.20000000298023224, r22)
			r22 = (r20 * r20)
			r20 = (0.0 - r31)
			K[12] = (r36 * r20)
			r20 = fma(r19, (-2.0), r25)
			r19 = fma(r33, (-2.0), r16)
			r16 = (0.0 - r3)
			r33 = fma(r30, r16, r30)
			r16 = fma(r29, r10, r8)
			r8 = fma(r12, r12, r22)
			r22 = fma(K[12], 0.20000000298023224, r36)
			r36 = (r6 + (-0.5))
			r6 = (r9 + (-0.5))
			r9 = fma(r17, r33, r1)
			r17 = fma(r7, r33, r27)
			r7 = (r4 + (-0.5))
			r4 = fma(r22, r22, r8)
			r8 = fma(r36, 6.2831854820251465, r19)
			r36 = sqrt(r4)
			r4 = fma(r6, 6.2831854820251465, r20)
			r20 = fma(r3, 0.90684998035430908, r17)
			r17 = fma(r7, 6.2831854820251465, r34)
			r34 = fma(r3, 0.90684998035430908, r9)
			r9 = fma(r28, r33, r16)
			r28 = fma(r11, r23, r8)
			r11 = fma(r21, r23, r4)
			r21 = (r20 * r32)
			r32 = fma(r15, r23, r17)
			r15 = (r13 * r34)
			r13 = fma(r3, 0.90684998035430908, r9)
			r3 = (r31 * r36)
			r31 = (r21 * D[3][3])
			r21 = (r15 * D[3][2])
			r15 = cos(r28)
			r36 = (r13 * r24)
			r24 = cos(r32)
			r13 = sin(r32)
			K[32] = (r31 * r3)
			r31 = sin(r28)
			K[9] = (r21 * r3)
			r21 = cos(r11)
			r28 = (r36 * D[3][4])
			r36 = sin(r11)
			K[10] = (r28 * r3)
			K[30] = (r15 * r24)
			K[14] = (0.0 - r31)
			r3 = (r24 * r21)
			K[17] = (r15 * r21)
			r28 = (r13 * r36)
			r11 = (r24 * r36)
			r24 = (r13 * r21)
			K[20] = (r15 * r36)
			K[25] = fma(r31, r3, r28)
			K[26] = (r15 * r13)
			K[23] = fma(r31, r28, r3)
			r28 = (0.0 - r24)
			K[27] = fma(r31, r11, r28)
			r28 = (0.0 - r11)
			K[31] = fma(r31, r24, r28)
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
			r5 = (K[32] * r8)
			r8 = (K[9] * r6)
			r6 = (r5 * K[14])
			r9 = (K[10] * r7)
			r7 = (r5 * K[30])
			r10 = fma(r8, K[17], r6)
			r6 = fma(K[20], r9, r10)
			r10 = fma(r8, K[25], r7)
			r7 = (r5 * K[26])
			r11 = fma(r9, K[27], r10)
			r10 = (0.0 + r6)
			r6 = fma(r8, K[31], r7)
			r7 = (0.0 * r5)
			r5 = (0.0 + r11)
			r11 = (r10 * K[33])
			r12 = fma(r9, K[23], r6)
			r6 = fma(0.0, r8, r7)
			r8 = (r10 * K[19])
			r7 = (r10 * K[13])
			r10 = fma(r5, K[8], r11)
			r11 = (0.0 + r12)
			r12 = fma(0.0, r9, r6)
			r6 = fma(r5, K[21], r8)
			r8 = fma(r5, K[29], r7)
			r7 = fma(r11, K[11], r10)
			r10 = (r12 + 1.0)
			r12 = fma(r11, K[7], r6)
			r6 = fma(r11, K[15], r8)
			r8 = fma(K[28], r10, r7)
			r7 = fma(K[24], r10, r12)
			r12 = fma(K[22], r10, r6)
			r6 = fma(K[18], 0.20000000298023224, r8)
			r8 = fma(K[16], 0.20000000298023224, r7)
			r7 = fma(K[12], 0.20000000298023224, r12)
			r12 = (r6 * W[11][1])
			r10 = (r6 * W[10][1])
			r11 = (r6 * W[9][1])
			r5 = (r6 * W[8][1])
			r6 = fma(r8, W[11][2], r12)
			r12 = fma(r8, W[10][2], r10)
			r10 = fma(r8, W[9][2], r11)
			r11 = fma(r8, W[8][2], r5)
			r5 = fma(r7, W[11][3], r6)
			r6 = fma(r7, W[10][3], r12)
			r12 = fma(r7, W[9][3], r10)
			r10 = fma(r7, W[8][3], r11)
			r11 = (r5 + W[11][4])
			r5 = (r6 + W[10][4])
			r6 = (r12 + W[9][4])
			r12 = (r10 + W[8][4])
			r2 = r12
			r3 = r6
			r1 = r5
			r4 = r11
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

