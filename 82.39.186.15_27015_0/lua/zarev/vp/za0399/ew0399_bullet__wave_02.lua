-- oink.industries
-- lua source: lua/zarev/vp/za0399/ew0399_bullet__wave_02.lua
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
			r2 = A.ScaleAttr[1]
			r5 = (D[8][1] * D[8][1])
			r6 = fma(D[8][2], D[8][2], r5)
			r5 = (D[10][1] * D[10][1])
			r7 = (D[9][1] * D[9][1])
			r8 = fma(D[10][2], D[10][2], r5)
			r5 = fma(D[9][2], D[9][2], r7)
			r7 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r7)
			r9 = mn(0.0, r4)
			r10 = fma(D[9][3], D[9][3], r5)
			r5 = fma(D[10][3], D[10][3], r8)
			r8 = sqrt(r10)
			r11 = (r9 + (-0.0))
			r9 = clamp(r11, 0.0, 1.0)
			r11 = sqrt(r5)
			r12 = (r6 > 0.0)
			r6 = (r9 + r2)
			r2 = (r8 > 0.0)
			if r12 then
				r8 = rsq(r7)
				r7 = r8
			else
				r7 = 0
			end
			r8 = (r11 > 0.0)
			r11 = r7
			if (not r12) then
				r11 = 0
			end
			K[8] = r11
			if r2 then
				r7 = rsq(r10)
				r10 = r7
			else
				r10 = 0
			end
			r7 = r10
			if r8 then
				r10 = rsq(r5)
				r5 = r10
			else
				r5 = 0
			end
			r10 = r5
			if r12 then
				r5 = (r11 * D[8][1])
				K[31] = r5
			else
				K[31] = 0
			end
			if r12 then
				r5 = (r11 * D[9][1])
				K[11] = r5
			else
				K[11] = 0
			end
			if r12 then
				r12 = (r11 * D[10][1])
				K[8] = r12
			end
			if (not r2) then
				r7 = 0
			end
			K[28] = r7
			if (not r8) then
				r10 = 0
			end
			K[12] = r10
			if r2 then
				r12 = (r7 * D[8][2])
				K[21] = r12
			else
				K[21] = 0
			end
			if r2 then
				r12 = (r7 * D[9][2])
				K[29] = r12
			else
				K[29] = 0
			end
			if r8 then
				r12 = (r10 * D[8][3])
				K[27] = r12
			else
				K[27] = 0
			end
			if r8 then
				r12 = (r10 * D[9][3])
				K[23] = r12
			else
				K[23] = 0
			end
			if r2 then
				r2 = (r7 * D[10][2])
				K[28] = r2
			end
			if r8 then
				r8 = (r10 * D[10][3])
				K[12] = r8
			end
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = A.RandomAttr[2]
			r10 = A.RandomAttr[3]
			r2 = A.ScaleAttr[4]
			r7 = (r4 * 2.0)
			r12 = floor(r7)
			r7 = (r1 + D[2][4])
			r11 = A.LocalVecAttr[1]
			r5 = A.LocalVecAttr[2]
			r9 = A.LocalVecAttr[3]
			r13 = (r12 < 0.0)
			r14 = (r13 and 1.0 or 0.0)
			r13 = (r10 * 2.0)
			r15 = (r12 > 0.0)
			r12 = (r15 and 1.0 or 0.0)
			r15 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r17 = A.LocalPosAttr[3]
			r18 = (r7 * r7)
			r19 = (0.0 - r14)
			r14 = (r19 + r12)
			r19 = (r8 * 2.0)
			r12 = (r18 * 0)
			r18 = floor(r13)
			r13 = (r3 + (-0.20999999344348907))
			r20 = floor(r19)
			r19 = (r3 + 0)
			r21 = (r12 * 0.5)
			r22 = (r21 * (-1))
			r21 = fma(0.30230015065818799, r13, 0.72272998094558716)
			r23 = fma(0.30230015065818799, r13, 0.72272998094558716)
			r24 = fma(0.30230015065818799, r13, 0.72272998094558716)
			r13 = fma(r19, 0.40566667052204664, 0.63753998279571533)
			r25 = fma(r19, 0.40566667052204664, 0.63753998279571533)
			r26 = fma(r19, 0.40566667052204664, 0.63753998279571533)
			r19 = (r3 + (-0.40999999642372131))
			r27 = (r12 * 0.5)
			r28 = (r27 * 0)
			r27 = (r12 * 0.5)
			r12 = (r27 * 0)
			r27 = fma(r7, r11, r12)
			r12 = fma(0.21831023910198408, r19, 0.78319001197814941)
			r11 = fma(0.21831023910198408, r19, 0.78319001197814941)
			r29 = fma(0.21831023910198408, r19, 0.78319001197814941)
			r19 = (r3 + (-0.69999998807907104))
			r30 = fma(r7, r5, r22)
			r5 = fma(r27, r2, r15)
			r27 = (r20 < 0.0)
			r15 = (r27 and 1.0 or 0.0)
			r27 = fma(r7, r9, r28)
			r28 = (r20 > 0.0)
			r20 = (r28 and 1.0 or 0.0)
			r28 = fma(0.20116666153404469, r19, 0.8464999794960022)
			r9 = (r18 < 0.0)
			r7 = (r9 and 1.0 or 0.0)
			r9 = fma(0.20116666153404469, r19, 0.8464999794960022)
			r22 = (r18 > 0.0)
			r18 = (r22 and 1.0 or 0.0)
			r22 = fma(r30, r2, r16)
			r16 = (r5 * D[6][1])
			r30 = (r5 * D[5][1])
			r31 = (r5 * D[4][1])
			r5 = fma(r27, r2, r17)
			r17 = fma(0.20116666153404469, r19, 0.8464999794960022)
			r19 = (0.0 - r7)
			r7 = (r19 + r18)
			r19 = fma(r22, D[6][2], r16)
			r16 = fma(r22, D[5][2], r30)
			r30 = fma(r22, D[4][2], r31)
			r31 = (r8 + r10)
			r22 = (r4 + r8)
			r18 = (r3 >= 0)
			r27 = (r18 and 1.0 or 0.0)
			r18 = (r4 + r10)
			r2 = fma(r31, 0.5, (-0.5))
			r31 = fma(r22, 0.5, (-0.5))
			r22 = (0.0 - r15)
			r15 = (r22 + r20)
			r20 = fma(r27, (-0.63753998279571533), 0.63753998279571533)
			r22 = (r2 * 0)
			r2 = (r3 >= 0.20999999344348907)
			r32 = (r2 and 1.0 or 0.0)
			r2 = fma(r18, 0.5, (-0.5))
			r18 = (r31 * 0)
			r31 = fma(r5, D[4][3], r30)
			r30 = fma(r27, (-0.63753998279571533), 0.63753998279571533)
			r33 = fma(r27, (-0.63753998279571533), 0.63753998279571533)
			r34 = fma(r22, 2.0, 0.034906584769487381)
			r22 = (r2 * 0)
			r2 = (0.0 - r32)
			r35 = fma(r27, r2, r27)
			r2 = fma(r5, D[5][3], r16)
			K[20] = (r31 + D[4][4])
			r31 = (r1 * (-0.1202942075464391))
			r1 = fma(r22, 2.0, 0)
			r22 = fma(r13, r35, r30)
			r30 = fma(r5, D[6][3], r19)
			K[14] = (r2 + D[5][4])
			r2 = (0.0 - W[17][1])
			r19 = (K[20] + r2)
			r2 = fma(r18, 2.0, 0)
			r18 = exp2(r31)
			K[17] = (r30 + D[6][4])
			r30 = (0.0 - W[17][2])
			r31 = (K[14] + r30)
			r30 = (r19 * r19)
			r5 = (r3 >= 0.40999999642372131)
			r13 = (r5 and 1.0 or 0.0)
			r5 = fma(r25, r35, r20)
			r20 = A.InitRotateAttr[1]
			r25 = A.InitRotateAttr[2]
			r16 = A.InitRotateAttr[3]
			r27 = (0.0 - W[17][3])
			r36 = (K[17] + r27)
			r27 = fma(r31, r31, r30)
			r30 = (0.0 - r13)
			r37 = fma(r32, r30, r32)
			r32 = (r15 * 0)
			r15 = (r3 >= 0.69999998807907104)
			r30 = (r15 and 1.0 or 0.0)
			r15 = fma(r26, r35, r33)
			r33 = (r7 * 0)
			r7 = fma(r36, r36, r27)
			r27 = fma(r21, r37, r22)
			r22 = rsq(r7)
			r7 = (r14 * 0)
			r14 = (r2 * r32)
			r21 = fma(r23, r37, r5)
			r23 = fma(r18, (-12.500002607703752), 12.500002607703752)
			r18 = (0.0 - r30)
			r5 = fma(r13, r18, r13)
			r18 = (r34 * r33)
			r13 = fma(r24, r37, r15)
			r24 = A.ScaleAttr[3]
			r15 = fma(r14, (-2.0), r2)
			r2 = fma(r11, r5, r21)
			r11 = (r1 * r7)
			r21 = (0.0 - r22)
			K[16] = (r19 * r21)
			r21 = fma(r18, (-2.0), r34)
			r34 = (r32 * r20)
			r32 = (r3 >= 1)
			r3 = (r32 and 1.0 or 0.0)
			r32 = (0.0 - r22)
			K[15] = (r31 * r32)
			r32 = fma(r11, (-2.0), r1)
			r1 = A.ScaleAttr[2]
			r11 = fma(K[16], 0.20000000298023224, r19)
			r19 = (r33 * r25)
			r33 = fma(r34, (-2.0), r20)
			r34 = (r7 * r16)
			r7 = fma(K[15], 0.20000000298023224, r31)
			r31 = (0.0 - r22)
			K[22] = (r36 * r31)
			r31 = (r11 * r11)
			r11 = (0.0 - r3)
			r20 = fma(r30, r11, r30)
			r11 = fma(r12, r5, r27)
			r27 = fma(r19, (-2.0), r25)
			r19 = fma(r34, (-2.0), r16)
			r34 = fma(K[22], 0.20000000298023224, r36)
			r36 = fma(r7, r7, r31)
			r31 = fma(r28, r20, r2)
			r28 = fma(r29, r5, r13)
			r29 = fma(r17, r20, r11)
			r17 = (r10 + (-0.5))
			r10 = (r4 + (-0.5))
			r4 = (r8 + (-0.5))
			r8 = fma(r34, r34, r36)
			r36 = fma(r3, 0.90684998035430908, r31)
			r31 = sqrt(r8)
			r8 = fma(r17, 6.2831854820251465, r19)
			r19 = fma(r10, 6.2831854820251465, r33)
			r33 = fma(r4, 6.2831854820251465, r27)
			r4 = fma(r9, r20, r28)
			r9 = fma(r3, 0.90684998035430908, r29)
			r29 = (r36 * r1)
			r36 = fma(r32, r23, r8)
			r32 = fma(r15, r23, r19)
			r19 = fma(r21, r23, r33)
			r23 = fma(r3, 0.90684998035430908, r4)
			r3 = (r6 * r9)
			r9 = (r29 * D[3][3])
			r29 = (r22 * r31)
			r22 = cos(r36)
			r31 = (r23 * r24)
			r24 = cos(r32)
			r23 = sin(r32)
			r32 = (r3 * D[3][2])
			r3 = sin(r36)
			K[32] = (r9 * r29)
			r9 = cos(r19)
			r36 = sin(r19)
			r19 = (r31 * D[3][4])
			K[10] = (r32 * r29)
			K[9] = (r19 * r29)
			K[13] = (0.0 - r3)
			K[33] = (r22 * r9)
			r29 = (r24 * r9)
			r19 = (r23 * r36)
			K[18] = (r22 * r24)
			r32 = (r24 * r36)
			r24 = (r23 * r9)
			K[19] = fma(r3, r29, r19)
			K[25] = (r22 * r36)
			K[26] = (r22 * r23)
			r22 = (0.0 - r24)
			K[24] = fma(r3, r32, r22)
			r22 = (0.0 - r32)
			K[30] = fma(r3, r24, r22)
			K[7] = fma(r3, r19, r29)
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
			r5 = (r8 * K[32])
			r8 = (r6 * K[10])
			r6 = (r5 * K[13])
			r9 = (K[9] * r7)
			r7 = fma(r8, K[33], r6)
			r6 = (r5 * K[18])
			r10 = fma(r8, K[19], r6)
			r6 = fma(r9, K[25], r7)
			r7 = (r5 * K[26])
			r11 = fma(K[24], r9, r10)
			r10 = (0.0 + r6)
			r6 = fma(r8, K[30], r7)
			r7 = (0.0 * r5)
			r5 = (0.0 + r11)
			r11 = (r10 * K[31])
			r12 = fma(r9, K[7], r6)
			r6 = fma(0.0, r8, r7)
			r8 = (r10 * K[11])
			r7 = (r10 * K[8])
			r10 = fma(r5, K[21], r11)
			r11 = (0.0 + r12)
			r12 = fma(0.0, r9, r6)
			r9 = fma(r5, K[29], r8)
			r8 = fma(r5, K[28], r7)
			r7 = fma(r11, K[27], r10)
			r10 = (r12 + 1.0)
			r12 = fma(r11, K[23], r9)
			r9 = fma(r11, K[12], r8)
			r8 = fma(K[20], r10, r7)
			r7 = fma(K[14], r10, r12)
			r12 = fma(K[17], r10, r9)
			r9 = fma(K[16], 0.20000000298023224, r8)
			r8 = fma(K[15], 0.20000000298023224, r7)
			r7 = fma(K[22], 0.20000000298023224, r12)
			r12 = (r9 * W[11][1])
			r10 = (r9 * W[10][1])
			r11 = (r9 * W[9][1])
			r5 = (r9 * W[8][1])
			r9 = fma(r8, W[11][2], r12)
			r12 = fma(r8, W[10][2], r10)
			r10 = fma(r8, W[9][2], r11)
			r11 = fma(r8, W[8][2], r5)
			r5 = fma(r7, W[11][3], r9)
			r9 = fma(r7, W[10][3], r12)
			r12 = fma(r7, W[9][3], r10)
			r10 = fma(r7, W[8][3], r11)
			r11 = (r5 + W[11][4])
			r5 = (r9 + W[10][4])
			r9 = (r12 + W[9][4])
			r12 = (r10 + W[8][4])
			r2 = r12
			r3 = r9
			r1 = r5
			r4 = r11
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

