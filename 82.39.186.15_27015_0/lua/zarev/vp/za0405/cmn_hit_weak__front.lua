-- oink.industries
-- lua source: lua/zarev/vp/za0405/cmn_hit_weak__front.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local tobit = H.tobit
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36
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
			K[14] = r12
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
			K[8] = r7
			if (not r2) then
				r5 = 0
			end
			K[17] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[15] = r6
			else
				K[15] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[16] = r6
			else
				K[16] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[34] = r6
			else
				K[34] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[7] = r6
			else
				K[7] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[23] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[21] = r9
			else
				K[21] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[14] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[8] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[17] = r11
			end
			if (not r2) then
				K[23] = 0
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
			r10 = (r9 < 0.0)
			r13 = (r10 and 1.0 or 0.0)
			r10 = (r9 > 0.0)
			r9 = (r10 and 1.0 or 0.0)
			r10 = (r3 + 0)
			r14 = (r11 * 2.0)
			r15 = (r3 + (-0.55000001192092896))
			r16 = floor(r14)
			r14 = (0.0 - r13)
			r13 = (r14 + r9)
			r9 = (r6 < 0.0)
			r14 = (r9 and 1.0 or 0.0)
			r9 = fma(r10, 4.4545455653805384, 0.25999999046325684)
			r17 = (r6 > 0.0)
			r6 = (r17 and 1.0 or 0.0)
			r17 = fma(r10, 4.4545455653805384, 0.25999999046325684)
			r18 = fma(r10, 4.4545455653805384, 0.25999999046325684)
			r10 = (r3 + (-0.10999999940395355))
			r19 = (r3 + (-0.23000000417232513))
			r20 = (0.0 - r14)
			r14 = (r20 + r6)
			r6 = (r3 + (-0.38999998569488525))
			r20 = fma(0, r10, 0.75)
			r21 = fma(0, r10, 0.75)
			r22 = fma(0, r10, 0.75)
			r10 = fma((-3.0625004132744404), r19, 0.75)
			r23 = fma((-3.0625004132744404), r19, 0.75)
			r24 = fma((-3.0625004132744404), r19, 0.75)
			r19 = (r16 < 0.0)
			r25 = (r19 and 1.0 or 0.0)
			r19 = fma((-0.13333333388522819), r15, 0.059999998658895493)
			r26 = (r16 > 0.0)
			r16 = (r26 and 1.0 or 0.0)
			r26 = fma((-0.13333333388522819), r15, 0.059999998658895493)
			r27 = fma((-0.13333333388522819), r15, 0.059999998658895493)
			r15 = fma((-1.2499997438863339), r6, 0.25999999046325684)
			r28 = fma((-1.2499997438863339), r6, 0.25999999046325684)
			r29 = fma((-1.2499997438863339), r6, 0.25999999046325684)
			r6 = (r3 >= 0)
			r30 = (r6 and 1.0 or 0.0)
			r6 = (r12 * 0)
			r12 = (r5 * 0)
			r5 = (r7 * 0)
			r7 = (0.0 - r25)
			r25 = (r7 + r16)
			r7 = fma(r30, (-0.25999999046325684), 0.25999999046325684)
			r16 = fma(r6, 2.0, 0)
			r6 = fma(r12, 2.0, 0)
			r12 = fma(r5, 2.0, 0)
			r5 = (r3 >= 0.10999999940395355)
			r31 = (r5 and 1.0 or 0.0)
			r5 = fma(r30, (-0.25999999046325684), 0.25999999046325684)
			r32 = fma(r30, (-0.25999999046325684), 0.25999999046325684)
			r33 = (0.0 - r31)
			r34 = fma(r30, r33, r30)
			r30 = (r14 * 0)
			r14 = (r13 * 0)
			r13 = A.InitRotateAttr[1]
			r33 = A.InitRotateAttr[2]
			r35 = A.InitRotateAttr[3]
			r36 = fma(r9, r34, r5)
			r5 = (r3 >= 0.23000000417232513)
			r9 = (r5 and 1.0 or 0.0)
			r5 = fma(r17, r34, r7)
			r7 = fma(r18, r34, r32)
			r18 = (0.0 - r9)
			r32 = fma(r31, r18, r31)
			r31 = (r3 >= 0.38999998569488525)
			r18 = (r31 and 1.0 or 0.0)
			r31 = A.ScaleAttr[4]
			r34 = (r25 * 0)
			r25 = fma(r20, r32, r36)
			r36 = (0.0 - r18)
			r20 = fma(r9, r36, r9)
			r36 = fma(r21, r32, r5)
			r5 = fma(r22, r32, r7)
			r32 = (r16 * r30)
			r22 = (r30 * r13)
			r30 = (r6 * r34)
			r7 = fma(r10, r20, r25)
			r10 = fma(r23, r20, r36)
			r36 = fma(r24, r20, r5)
			r20 = (r12 * r14)
			r5 = (r34 * r33)
			r34 = fma(r32, (-2.0), r16)
			r16 = A.LocalPosAttr[1]
			r32 = A.LocalPosAttr[2]
			r24 = A.LocalPosAttr[3]
			r23 = (r3 >= 0.55000001192092896)
			r25 = (r23 and 1.0 or 0.0)
			r23 = fma(r30, (-2.0), r6)
			r6 = (r14 * r35)
			r14 = fma(r20, (-2.0), r12)
			r12 = A.LocalVecAttr[1]
			r20 = A.LocalVecAttr[2]
			r30 = A.LocalVecAttr[3]
			r21 = fma(r22, (-2.0), r13)
			r22 = (r1 + D[2][4])
			r13 = fma(r5, (-2.0), r33)
			r5 = (0.0 - r25)
			r33 = fma(r18, r5, r18)
			r5 = fma(r6, (-2.0), r35)
			r6 = (r3 >= 1)
			r3 = (r6 and 1.0 or 0.0)
			r6 = (r22 * r22)
			r35 = fma(r15, r33, r7)
			r15 = fma(r28, r33, r10)
			r28 = fma(r29, r33, r36)
			r29 = (r4 + (-0.5))
			r36 = (0.0 - r3)
			r33 = fma(r25, r36, r25)
			r25 = (r6 * 0)
			r6 = (r2 + (-0.5))
			r36 = (r11 + (-0.5))
			r10 = (r25 * 0.5)
			r7 = (r10 * (-1))
			r10 = (r25 * 0.5)
			r18 = (r10 * 0)
			r10 = (r25 * 0.5)
			r25 = (r10 * 0)
			r10 = fma(r22, r12, r25)
			r12 = A.ScaleAttr[3]
			r25 = fma(r29, 6.2831854820251465, r21)
			r21 = fma(r36, 6.2831854820251465, r5)
			r5 = A.ScaleAttr[2]
			r36 = fma(r6, 6.2831854820251465, r13)
			r6 = fma(r22, r20, r7)
			r20 = fma(r10, r31, r16)
			r16 = fma(r34, r1, r25)
			r34 = fma(r27, r33, r28)
			r27 = fma(r14, r1, r21)
			r14 = fma(r23, r1, r36)
			r23 = fma(r19, r33, r35)
			r19 = fma(r22, r30, r18)
			r30 = fma(r6, r31, r32)
			r32 = (r20 * D[4][1])
			r6 = fma(r26, r33, r15)
			r15 = fma(r3, 0, r34)
			r34 = (r20 * D[6][1])
			r26 = cos(r16)
			r33 = sin(r16)
			r16 = (r20 * D[5][1])
			r20 = cos(r27)
			K[13] = sin(r27)
			r27 = fma(r19, r31, r24)
			r24 = fma(r3, 0, r23)
			r23 = cos(r14)
			r31 = fma(r30, D[4][2], r32)
			r32 = fma(r3, 0, r6)
			r3 = sin(r14)
			r14 = fma(r30, D[5][2], r16)
			r16 = (r15 * r12)
			r15 = fma(r30, D[6][2], r34)
			r34 = (r8 * r24)
			r8 = fma(r27, D[4][3], r31)
			r31 = (r32 * r5)
			r32 = fma(r27, D[5][3], r14)
			K[24] = (r20 * r26)
			K[29] = (r20 * r33)
			r14 = fma(r27, D[6][3], r15)
			K[27] = (r8 + D[4][4])
			r8 = (r26 * r23)
			r15 = (r26 * r3)
			r26 = (r33 * r23)
			r27 = (r33 * r3)
			K[32] = (r20 * r23)
			K[42] = (r20 * r3)
			K[38] = (r34 * D[3][2])
			K[43] = (r31 * D[3][3])
			K[36] = (r32 + D[5][4])
			r32 = (0.0 - W[17][1])
			r31 = (K[27] + r32)
			K[41] = (r16 * D[3][4])
			r16 = (0.0 - r15)
			K[45] = fma(K[13], r26, r16)
			r16 = (0.0 - W[17][2])
			r32 = (K[36] + r16)
			r16 = (r31 * r31)
			r31 = (0.0 - r26)
			K[9] = fma(K[13], r15, r31)
			K[31] = fma(K[13], r8, r27)
			K[10] = fma(K[13], r27, r8)
			r27 = fma(r32, r32, r16)
			K[12] = (r14 + D[6][4])
			K[11] = (0.0 - K[13])
			r14 = (0.0 - W[17][3])
			r32 = (K[12] + r14)
			r14 = fma(r32, r32, r27)
			r32 = sqrt(r14)
			K[19] = (r32 > 10)
			K[25] = r32
			r14 = mn(r32, 10)
			if K[19] then
				r27 = mx(r32, 100)
				K[25] = r27
			end
			K[33] = (r14 * 0.10000000000000001)
			K[35] = (0.0 - K[27])
			K[37] = (0.0 - K[36])
			K[39] = (0.0 - K[12])
			r14 = (r2 > 0.5)
			r27 = (r2 * 0)
			r32 = fma(r27, (-2.0), 0)
			r27 = fma(r2, 0, 1.75)
			r2 = (r4 * 0)
			r16 = fma(r11, 6.2831854820251465, 6.2831854820251465)
			r11 = fma(r2, (-2.0), 0)
			r2 = fma(r4, 0, 1.75)
			r8 = (r4 > 0.5)
			r4 = (0.0 - r11)
			r11 = fma(r1, 0, r4)
			K[44] = fma(r1, 0, r27)
			r27 = fma(r1, 0, r16)
			r16 = (not r14)
			r14 = (true or r16)
			K[40] = (((r14 and tobit(-1) or 0)) ~= 0)
			r14 = fma(r1, 0, r32)
			K[20] = fma(r1, 0, r2)
			r2 = (not r8)
			r8 = (true or r2)
			K[30] = (((r8 and tobit(-1) or 0)) ~= 0)
			K[18] = fma(1, 0, r11)
			r11 = (0.0 - r27)
			K[26] = sin(r11)
			K[28] = cos(r11)
			r11 = fma(1, 0, r14)
			K[22] = (0.0 - r11)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 1
		r3 = 0
		r4 = 0
		r5 = 0
		r6 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r6 = 0
			r4 = 0
			r5 = 0
			r3 = 0
		else
			r7 = px
			r8 = py
			r9 = pz
			r10 = fma(0.5, 0, r7)
			r7 = fma(0.5, 0, r8)
			r8 = nx
			r11 = ny
			r12 = nz
			r13 = (K[38] * r10)
			r10 = (K[43] * r7)
			r7 = (K[41] * r9)
			r9 = (0.0 - r11)
			r14 = (K[13] * r9)
			r9 = (r10 * K[11])
			r15 = (K[24] * r11)
			r16 = (K[29] * r11)
			r11 = (r10 * K[24])
			r17 = fma(K[32], r8, r14)
			r14 = fma(r13, K[32], r9)
			r9 = fma(K[31], r8, r15)
			r15 = fma(K[45], r8, r16)
			r16 = (r10 * K[29])
			r8 = (0.0 * r10)
			r10 = fma(r13, K[31], r11)
			r18 = fma(K[42], r7, r14)
			r14 = fma(K[42], r12, r17)
			r17 = fma(r13, K[45], r16)
			r16 = fma(0.0, r13, r8)
			r8 = fma(K[9], r12, r9)
			r9 = fma(K[9], r7, r10)
			r10 = (0.0 + r18)
			r18 = (r14 * K[16])
			r13 = fma(K[10], r12, r15)
			r15 = fma(K[10], r7, r17)
			r17 = fma(0.0, r7, r16)
			r7 = (0.0 + r9)
			r9 = (r10 * K[16])
			r16 = (r10 * K[15])
			r12 = fma(r8, K[7], r18)
			r18 = (r10 * K[14])
			r10 = fma(r7, K[7], r9)
			r9 = (0.0 + r15)
			r15 = fma(r7, K[34], r16)
			r16 = (r14 * K[15])
			r19 = (r17 + 1.0)
			r17 = fma(r7, K[8], r18)
			r18 = (r14 * K[14])
			r14 = r11
			if K[19] then
				r14 = 100
			end
			r11 = fma(r9, K[23], r15)
			r15 = r14
			if K[19] then
				r7 = (1.0 / r14)
				r15 = r7
			end
			r7 = fma(r9, K[21], r10)
			r10 = fma(r8, K[34], r16)
			r16 = fma(r9, K[17], r17)
			r17 = fma(K[27], r19, r11)
			r11 = fma(K[36], r19, r7)
			r7 = fma(r13, K[23], r10)
			r10 = fma(r8, K[8], r18)
			r18 = fma(K[12], r19, r16)
			r19 = (K[35] + r17)
			if K[19] then
				r17 = (K[25] * r15)
				r15 = r17
			else
				r15 = 0.10000000000000001
			end
			r17 = (K[37] + r11)
			r11 = fma(r13, K[21], r12)
			r12 = fma(0.0, K[27], r7)
			r7 = (K[39] + r18)
			r18 = fma(K[33], r19, K[27])
			r16 = r18
			if K[19] then
				r18 = fma(r19, r15, K[27])
				r16 = r18
			end
			r18 = fma(r13, K[17], r10)
			r10 = fma(K[33], r17, K[36])
			r13 = fma(0.0, K[36], r11)
			r11 = (r12 * W[0][1])
			r19 = r10
			if K[19] then
				r10 = fma(r17, r15, K[36])
				r19 = r10
			end
			r10 = (r16 * W[0][1])
			r17 = (r12 * W[2][1])
			r8 = fma(K[33], r7, K[12])
			r9 = (r12 * W[1][1])
			r12 = fma(0.0, K[12], r18)
			r18 = fma(r13, W[0][2], r11)
			r11 = r8
			if K[19] then
				r8 = fma(r7, r15, K[12])
				r11 = r8
			end
			r8 = (r16 * W[1][1])
			r7 = fma(r19, W[0][2], r10)
			r10 = fma(r13, W[2][2], r17)
			r17 = fma(r13, W[1][2], r9)
			r13 = fma(r12, W[0][3], r18)
			r18 = (r16 * W[2][1])
			r9 = fma(r19, W[1][2], r8)
			r8 = fma(r11, W[0][3], r7)
			r7 = fma(r12, W[2][3], r10)
			r10 = fma(r12, W[1][3], r17)
			r17 = fma(0.0, W[0][4], r13)
			r13 = fma(r19, W[2][2], r18)
			r18 = fma(r11, W[1][3], r9)
			r9 = (r8 + W[0][4])
			r8 = fma(0.0, W[1][4], r10)
			r10 = (r17 * r17)
			r12 = fma(r11, W[2][3], r13)
			r13 = (r18 + W[1][4])
			r18 = (r9 * r9)
			r15 = fma(0.0, W[2][4], r7)
			r7 = fma(r8, r8, r10)
			r10 = (r12 + W[2][4])
			r12 = fma(r13, r13, r18)
			r18 = fma(r15, r15, r7)
			r7 = rsq(r18)
			r18 = fma(r10, r10, r12)
			r12 = rsq(r18)
			r18 = (r15 * r7)
			r15 = (r17 * r7)
			r17 = (r8 * r7)
			r8 = (r9 * r12)
			r7 = (r13 * r12)
			r14 = (r10 * r12)
			r12 = (r10 + 0.25)
			r10 = mx(r18, 0.20000000298023224)
			r18 = (r15 * r8)
			r20 = (r10 + (-0.0))
			r10 = clamp(r20, 0.0, 1.0)
			r20 = fma(r17, r7, r18)
			r18 = fma(r14, r10, r20)
			r20 = (r15 * r18)
			r15 = (r17 * r18)
			r17 = (r10 * r18)
			r18 = fma(r20, (-2.0), r8)
			r8 = fma(r15, (-2.0), r7)
			r7 = fma(r17, (-2.0), r14)
			r14 = (0.0 + r18)
			r17 = (0.0 + r8)
			r15 = (r7 + 1.0)
			r7 = (r14 * r14)
			r14 = fma(r17, r17, r7)
			r17 = fma(r15, r15, r14)
			r15 = sqrt(r17)
			r17 = (r15 * 2.0)
			r15 = (1.0 / r17)
			r17 = (r9 * W[7][1])
			r14 = (0.0 - r15)
			r7 = fma(r8, r14, 0.5)
			r14 = (r9 * W[6][1])
			r9 = (r16 * W[3][1])
			r8 = fma(r13, W[7][2], r17)
			r17 = fma(r13, W[6][2], r14)
			r13 = fma(r18, r15, 0.5)
			r18 = (r16 * W[8][1])
			r15 = fma(r19, W[3][2], r9)
			r9 = fma(r12, W[6][3], r17)
			r17 = fma(r12, W[7][3], r8)
			r12 = r7
			r8 = r13
			if (not K[40]) then
				r14 = (0.0 - r7)
				r7 = (r14 + 1.0)
				r12 = r7
			end
			r7 = fma(r11, W[3][3], r15)
			if (not K[30]) then
				r15 = (0.0 - r13)
				r13 = (r15 + 1.0)
				r8 = r13
			end
			r13 = fma(1, r12, (-0.5))
			r12 = (r7 + W[3][4])
			r7 = (r16 * W[11][1])
			r15 = (r16 * W[9][1])
			r16 = fma(1, r8, (-0.5))
			r8 = fma(r19, W[8][2], r18)
			r18 = (K[28] * r13)
			r14 = fma(r12, W[7][4], r17)
			r17 = fma(r19, W[11][2], r7)
			r7 = (1.0 / r14)
			r14 = fma(r19, W[9][2], r15)
			r19 = (r13 * K[26])
			r13 = fma(K[26], r16, r18)
			r18 = fma(r12, W[6][4], r9)
			r9 = fma(r11, W[11][3], r17)
			r17 = fma(r11, W[9][3], r14)
			r14 = fma(r11, W[8][3], r8)
			r8 = (0.0 - r19)
			r19 = fma(K[28], r16, r8)
			r8 = fma(r13, K[44], K[22])
			r13 = (r18 * r7)
			r7 = (r9 + W[11][4])
			r9 = fma(r19, K[20], K[18])
			r19 = (r14 + W[8][4])
			r14 = (r17 + W[9][4])
			r17 = (r7 * r13)
			r13 = (r9 + 0.5)
			r4 = r19
			r3 = r14
			r1 = r17
			r2 = r7
			r7 = (r8 + 0.5)
			r5 = r13
			r6 = r7
		end
	end
	return r4, r3, r1, r2, r5, r6
end
return {pre = pre, vert = vert}

