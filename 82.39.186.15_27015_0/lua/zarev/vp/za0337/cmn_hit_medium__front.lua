-- oink.industries
-- lua source: lua/zarev/vp/za0337/cmn_hit_medium__front.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35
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
			r9 = A.ScaleAttr[1]
			r10 = sqrt(r8)
			r11 = (r6 > 0.0)
			r6 = (r2 > 0.0)
			r2 = (r10 > 0.0)
			r10 = mn(0.0, r4)
			if r11 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r11) then
				r12 = 0
			end
			K[19] = r12
			if r6 then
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
			r8 = (r10 + (-0.0))
			r10 = clamp(r8, 0.0, 1.0)
			if (not r6) then
				r7 = 0
			end
			K[10] = r7
			if (not r2) then
				r5 = 0
			end
			K[22] = r5
			r8 = (r10 + r9)
			if r11 then
				r10 = (r12 * D[8][1])
				K[20] = r10
			else
				K[20] = 0
			end
			if r11 then
				r10 = (r12 * D[9][1])
				K[21] = r10
			else
				K[21] = 0
			end
			if r6 then
				r10 = (r7 * D[8][2])
				K[38] = r10
			else
				K[38] = 0
			end
			if r6 then
				r10 = (r7 * D[9][2])
				K[36] = r10
			else
				K[36] = 0
			end
			if r2 then
				r10 = (r5 * D[8][3])
				r9 = r10
			else
				r9 = 0
			end
			K[35] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[24] = r9
			else
				K[24] = 0
			end
			if r11 then
				r11 = (r12 * D[10][1])
				K[19] = r11
			end
			if r6 then
				r6 = (r7 * D[10][2])
				K[10] = r6
			end
			if r2 then
				r6 = (r5 * D[10][3])
				K[22] = r6
			end
			if (not r2) then
				K[35] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[3]
			r6 = A.RandomAttr[2]
			r5 = (r4 + r2)
			r7 = (r4 + r6)
			r11 = (r6 + r2)
			r12 = fma(r5, 0.5, (-0.5))
			r5 = fma(r7, 0.5, (-0.5))
			r7 = fma(r11, 0.5, (-0.5))
			r11 = (r4 * 2.0)
			r9 = floor(r11)
			r11 = (r6 * 2.0)
			r10 = (r9 < 0.0)
			r13 = (r10 and 1.0 or 0.0)
			r10 = floor(r11)
			r11 = (r9 > 0.0)
			r9 = (r11 and 1.0 or 0.0)
			r11 = (r2 * 2.0)
			r14 = floor(r11)
			r11 = (0.0 - r13)
			r13 = (r11 + r9)
			r9 = (r3 + (-0.38999998569488525))
			r11 = (r3 + 0)
			r15 = (r10 > 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = (r3 + (-0.55000001192092896))
			r17 = fma((-1.2499997438863339), r9, 0.25999999046325684)
			r18 = fma((-1.2499997438863339), r9, 0.25999999046325684)
			r19 = fma((-1.2499997438863339), r9, 0.25999999046325684)
			r9 = fma(r11, 4.4545455653805384, 0.25999999046325684)
			r20 = fma(r11, 4.4545455653805384, 0.25999999046325684)
			r21 = fma(r11, 4.4545455653805384, 0.25999999046325684)
			r11 = (r10 < 0.0)
			r10 = (r11 and 1.0 or 0.0)
			r11 = (r14 < 0.0)
			r22 = (r11 and 1.0 or 0.0)
			r11 = (r14 > 0.0)
			r14 = (r11 and 1.0 or 0.0)
			r11 = (r5 * 0)
			r5 = (r3 >= 0)
			r23 = (r5 and 1.0 or 0.0)
			r5 = fma((-0.13333333388522819), r15, 0.059999998658895493)
			r24 = fma((-0.13333333388522819), r15, 0.059999998658895493)
			r25 = fma((-0.13333333388522819), r15, 0.059999998658895493)
			r15 = (0.0 - r22)
			r22 = (r15 + r14)
			r14 = (r3 >= 0.10999999940395355)
			r15 = (r14 and 1.0 or 0.0)
			r14 = (0.0 - r10)
			r10 = (r14 + r16)
			r16 = fma(r11, 2.0, 0)
			r11 = (r3 + (-0.10999999940395355))
			r14 = fma(r23, (-0.25999999046325684), 0.25999999046325684)
			r26 = fma(r23, (-0.25999999046325684), 0.25999999046325684)
			r27 = fma(r23, (-0.25999999046325684), 0.25999999046325684)
			r28 = (0.0 - r15)
			r29 = fma(r23, r28, r23)
			r28 = fma(0, r11, 0.75)
			r23 = fma(0, r11, 0.75)
			r30 = fma(0, r11, 0.75)
			r11 = (r3 + (-0.23000000417232513))
			r31 = (r7 * 0)
			r7 = (r12 * 0)
			r12 = fma(r9, r29, r14)
			r9 = fma(r20, r29, r26)
			r20 = fma((-3.0625004132744404), r11, 0.75)
			r26 = fma((-3.0625004132744404), r11, 0.75)
			r14 = fma((-3.0625004132744404), r11, 0.75)
			r11 = fma(r31, 2.0, 0)
			r31 = fma(r7, 2.0, 0)
			r7 = A.InitRotateAttr[1]
			r32 = A.InitRotateAttr[2]
			r33 = A.InitRotateAttr[3]
			r34 = (r3 >= 0.23000000417232513)
			r35 = (r34 and 1.0 or 0.0)
			r34 = fma(r21, r29, r27)
			r29 = (r10 * 0)
			r10 = (r22 * 0)
			r22 = (r13 * 0)
			r13 = (0.0 - r35)
			r21 = fma(r15, r13, r15)
			r15 = (r3 >= 0.38999998569488525)
			r13 = (r15 and 1.0 or 0.0)
			r15 = (r16 * r29)
			r27 = fma(r28, r21, r12)
			r28 = fma(r23, r21, r9)
			r23 = (0.0 - r13)
			r9 = fma(r35, r23, r35)
			r35 = fma(r30, r21, r34)
			r30 = (r31 * r22)
			r34 = fma(r15, (-2.0), r16)
			r16 = fma(r20, r9, r27)
			r27 = fma(r26, r9, r28)
			r28 = fma(r14, r9, r35)
			r35 = (r11 * r10)
			r9 = (r29 * r7)
			r29 = (r10 * r32)
			r10 = A.ScaleAttr[4]
			r14 = (r22 * r33)
			r22 = fma(r35, (-2.0), r11)
			r35 = fma(r30, (-2.0), r31)
			r30 = A.LocalPosAttr[1]
			r31 = A.LocalPosAttr[2]
			r11 = A.LocalPosAttr[3]
			r26 = fma(r9, (-2.0), r7)
			r9 = fma(r29, (-2.0), r32)
			r29 = fma(r14, (-2.0), r33)
			r14 = A.LocalVecAttr[1]
			r33 = A.LocalVecAttr[2]
			r32 = A.LocalVecAttr[3]
			r7 = (r1 + D[2][4])
			r20 = (r3 >= 0.55000001192092896)
			r15 = (r20 and 1.0 or 0.0)
			r20 = (r3 >= 1)
			r3 = (r20 and 1.0 or 0.0)
			r20 = (r7 * r7)
			r21 = (0.0 - r15)
			r23 = fma(r13, r21, r13)
			r13 = (r20 * 0)
			r20 = fma(r18, r23, r27)
			r27 = fma(r19, r23, r28)
			r28 = fma(r17, r23, r16)
			r16 = (0.0 - r3)
			r17 = fma(r15, r16, r15)
			r15 = (r13 * 0.5)
			r16 = (r15 * (-1))
			r15 = (r13 * 0.5)
			r23 = (r15 * 0)
			r15 = (r4 + (-0.5))
			r19 = (r6 + (-0.5))
			r18 = (r2 + (-0.5))
			r21 = (r13 * 0.5)
			r13 = (r21 * 0)
			r21 = fma(r18, 6.2831854820251465, r29)
			r29 = fma(r24, r17, r20)
			r20 = A.ScaleAttr[2]
			r24 = fma(r7, r14, r13)
			r14 = A.ScaleAttr[3]
			r13 = fma(r19, 6.2831854820251465, r9)
			r9 = fma(r15, 6.2831854820251465, r26)
			r26 = fma(r7, r33, r16)
			r16 = fma(r7, r32, r23)
			r23 = fma(r35, r1, r21)
			r35 = fma(r5, r17, r28)
			r28 = fma(r22, r1, r13)
			r13 = fma(r34, r1, r9)
			r9 = fma(r25, r17, r27)
			r25 = fma(r24, r10, r30)
			r24 = fma(r26, r10, r31)
			r26 = fma(r16, r10, r11)
			r11 = fma(r3, 0, r35)
			r35 = fma(r3, 0, r29)
			r29 = fma(r3, 0, r9)
			r9 = cos(r13)
			r3 = cos(r23)
			r10 = (r25 * D[6][1])
			r16 = sin(r13)
			r13 = (r25 * D[4][1])
			r31 = cos(r28)
			r30 = (r25 * D[5][1])
			r25 = sin(r28)
			r28 = (r8 * r11)
			r8 = (r35 * r20)
			K[25] = sin(r23)
			r23 = (r29 * r14)
			r14 = fma(r24, D[6][2], r10)
			r10 = fma(r24, D[4][2], r13)
			r13 = fma(r24, D[5][2], r30)
			K[39] = (r3 * r9)
			K[41] = (r3 * r16)
			r30 = (r9 * r31)
			r24 = (r9 * r25)
			K[37] = (r3 * r31)
			K[45] = (r3 * r25)
			K[7] = (r28 * D[3][2])
			K[43] = (r8 * D[3][3])
			r8 = fma(r26, D[4][3], r10)
			r10 = (r16 * r25)
			K[8] = (r23 * D[3][4])
			r23 = fma(r26, D[5][3], r13)
			r13 = (r16 * r31)
			K[34] = (r8 + D[4][4])
			r8 = fma(r26, D[6][3], r14)
			K[12] = (r23 + D[5][4])
			r23 = (0.0 - r24)
			K[13] = fma(K[25], r13, r23)
			r23 = (0.0 - W[17][1])
			r14 = (K[34] + r23)
			r23 = (0.0 - r13)
			K[14] = fma(K[25], r24, r23)
			K[16] = fma(K[25], r30, r10)
			K[15] = fma(K[25], r10, r30)
			K[17] = (0.0 - K[25])
			r30 = (r14 * r14)
			r14 = (0.0 - W[17][2])
			r10 = (K[12] + r14)
			K[18] = (r8 + D[6][4])
			r8 = fma(r10, r10, r30)
			r10 = (0.0 - W[17][3])
			r30 = (K[18] + r10)
			r10 = fma(r30, r30, r8)
			r30 = sqrt(r10)
			K[26] = (r30 > 10)
			K[31] = r30
			r10 = mn(r30, 10)
			if K[26] then
				r8 = mx(r30, 100)
				K[31] = r8
			end
			K[40] = (r10 * 0.10000000000000001)
			K[32] = (0.0 - K[34])
			K[44] = (0.0 - K[12])
			K[42] = (0.0 - K[18])
			r10 = (r6 > 0.5)
			r8 = (r6 * 0)
			r30 = (r4 > 0.5)
			r14 = fma(r8, (-2.0), 0)
			r8 = fma(r2, 6.2831854820251465, 6.2831854820251465)
			r2 = (r4 * 0)
			r24 = fma(r2, (-2.0), 0)
			r2 = (not r10)
			r10 = (true or r2)
			K[9] = (((r10 and tobit(-1) or 0)) ~= 0)
			r10 = fma(r6, 0, 1.75)
			r6 = fma(r1, 0, r8)
			r8 = fma(r4, 0, 1.75)
			r4 = (not r30)
			r30 = (true or r4)
			K[33] = (((r30 and tobit(-1) or 0)) ~= 0)
			r30 = (0.0 - r24)
			r24 = fma(r1, 0, r30)
			r30 = fma(r1, 0, r14)
			K[29] = fma(r1, 0, r10)
			K[28] = fma(r1, 0, r8)
			r8 = (0.0 - r6)
			K[30] = cos(r8)
			K[23] = sin(r8)
			K[27] = fma(1, 0, r24)
			r24 = fma(1, 0, r30)
			K[11] = (0.0 - r24)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21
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
			r3 = 0
			r6 = 0
			r4 = 0
			r5 = 0
		else
			r7 = K[35]
			r8 = px
			r9 = py
			r10 = pz
			r11 = fma(0.5, 0, r9)
			r9 = fma(0.5, 0, r8)
			r8 = nx
			r12 = ny
			r13 = nz
			r14 = (K[7] * r9)
			r9 = (K[43] * r11)
			r11 = (K[8] * r10)
			r10 = (0.0 - r12)
			r15 = (K[25] * r10)
			r10 = (r9 * K[17])
			r16 = (K[39] * r12)
			r17 = (K[41] * r12)
			r12 = fma(K[37], r8, r15)
			r15 = fma(r14, K[37], r10)
			r10 = fma(K[16], r8, r16)
			r16 = fma(K[13], r8, r17)
			r17 = (r9 * K[39])
			r8 = (r9 * K[41])
			r18 = (0.0 * r9)
			r9 = fma(K[45], r11, r15)
			r15 = fma(r14, K[16], r17)
			r17 = fma(K[45], r13, r12)
			r12 = fma(r14, K[13], r8)
			r8 = fma(0.0, r14, r18)
			r14 = fma(K[15], r13, r16)
			r16 = (0.0 + r9)
			r9 = fma(K[14], r11, r15)
			r15 = fma(K[14], r13, r10)
			r13 = fma(K[15], r11, r12)
			r12 = (r17 * K[20])
			r18 = (r17 * K[21])
			r19 = (r16 * K[20])
			r20 = (0.0 + r9)
			r9 = (r16 * K[21])
			r21 = fma(0.0, r11, r8)
			r11 = (0.0 + r13)
			r13 = (r17 * K[19])
			r17 = fma(r20, K[38], r19)
			r19 = (r16 * K[19])
			r16 = fma(r20, K[36], r9)
			r9 = (r21 + 1.0)
			r21 = r10
			if K[26] then
				r21 = 100
			end
			r10 = fma(r11, K[35], r17)
			r17 = r21
			if K[26] then
				r8 = (1.0 / r21)
				r17 = r8
			end
			r8 = fma(r20, K[10], r19)
			r19 = fma(r15, K[38], r12)
			r12 = fma(r11, K[24], r16)
			r16 = fma(r15, K[10], r13)
			r13 = fma(K[34], r9, r10)
			r10 = fma(r11, K[22], r8)
			r11 = fma(r15, K[36], r18)
			r18 = fma(r14, K[35], r19)
			r19 = fma(K[12], r9, r12)
			r12 = (K[32] + r13)
			if K[26] then
				r13 = (K[31] * r17)
				r7 = r13
			end
			r13 = fma(K[18], r9, r10)
			r10 = fma(r14, K[24], r11)
			r11 = fma(0.0, K[34], r18)
			r18 = (K[44] + r19)
			r19 = fma(K[40], r12, K[34])
			r9 = r19
			if K[26] then
				r19 = fma(r12, r7, K[34])
				r9 = r19
			end
			r19 = fma(r14, K[22], r16)
			r16 = fma(0.0, K[12], r10)
			r10 = (r11 * W[0][1])
			r14 = fma(K[40], r18, K[12])
			r12 = (K[42] + r13)
			r13 = r14
			if K[26] then
				r14 = fma(r18, r7, K[12])
				r13 = r14
			end
			r14 = (r9 * W[0][1])
			r18 = (r11 * W[2][1])
			r17 = fma(0.0, K[18], r19)
			r19 = fma(r16, W[0][2], r10)
			r10 = fma(K[40], r12, K[18])
			r15 = (r11 * W[1][1])
			r11 = (r9 * W[1][1])
			r8 = r10
			if K[26] then
				r10 = fma(r12, r7, K[18])
				r8 = r10
			end
			r10 = fma(r13, W[0][2], r14)
			r14 = fma(r16, W[2][2], r18)
			r18 = fma(r17, W[0][3], r19)
			r19 = fma(r16, W[1][2], r15)
			r15 = (r9 * W[2][1])
			r16 = fma(r13, W[1][2], r11)
			r11 = fma(r8, W[0][3], r10)
			r10 = fma(r17, W[2][3], r14)
			r14 = fma(0.0, W[0][4], r18)
			r18 = fma(r17, W[1][3], r19)
			r19 = fma(r13, W[2][2], r15)
			r15 = fma(r8, W[1][3], r16)
			r16 = (r11 + W[0][4])
			r11 = (r14 * r14)
			r17 = fma(0.0, W[1][4], r18)
			r18 = fma(r8, W[2][3], r19)
			r19 = (r15 + W[1][4])
			r15 = (r16 * r16)
			r12 = fma(0.0, W[2][4], r10)
			r10 = fma(r17, r17, r11)
			r11 = (r18 + W[2][4])
			r18 = fma(r19, r19, r15)
			r15 = fma(r12, r12, r10)
			r10 = fma(r11, r11, r18)
			r18 = rsq(r15)
			r15 = rsq(r10)
			r10 = (r12 * r18)
			r12 = (r14 * r18)
			r14 = (r17 * r18)
			r17 = (r16 * r15)
			r18 = mx(r10, 0.20000000298023224)
			r10 = (r19 * r15)
			r7 = (r11 * r15)
			r15 = (r12 * r17)
			r20 = (r18 + (-0.0))
			r18 = clamp(r20, 0.0, 1.0)
			r20 = fma(r14, r10, r15)
			r15 = fma(r7, r18, r20)
			r20 = (r11 + 0.25)
			r11 = (r12 * r15)
			r12 = (r14 * r15)
			r14 = (r18 * r15)
			r18 = fma(r11, (-2.0), r17)
			r11 = fma(r12, (-2.0), r10)
			r10 = (0.0 + r18)
			r12 = (0.0 + r11)
			r17 = fma(r14, (-2.0), r7)
			r7 = (r10 * r10)
			r10 = (r17 + 1.0)
			r17 = fma(r12, r12, r7)
			r12 = fma(r10, r10, r17)
			r10 = sqrt(r12)
			r12 = (r10 * 2.0)
			r10 = (1.0 / r12)
			r12 = fma(r18, r10, 0.5)
			r18 = (0.0 - r10)
			r10 = fma(r11, r18, 0.5)
			r18 = r10
			if (not K[9]) then
				r11 = (0.0 - r10)
				r10 = (r11 + 1.0)
				r18 = r10
			end
			r10 = (r9 * W[3][1])
			r11 = (r16 * W[7][1])
			r17 = (r16 * W[6][1])
			r16 = r12
			if (not K[33]) then
				r7 = (0.0 - r12)
				r12 = (r7 + 1.0)
				r16 = r12
			end
			r12 = fma(r13, W[3][2], r10)
			r10 = fma(r19, W[7][2], r11)
			r11 = fma(1, r18, (-0.5))
			r18 = fma(r8, W[3][3], r12)
			r12 = fma(r19, W[6][2], r17)
			r17 = (r9 * W[11][1])
			r19 = (r9 * W[9][1])
			r7 = fma(r20, W[7][3], r10)
			r10 = fma(1, r16, (-0.5))
			r16 = (r18 + W[3][4])
			r18 = (r9 * W[8][1])
			r9 = (K[30] * r11)
			r14 = (r11 * K[23])
			r11 = fma(r16, W[7][4], r7)
			r7 = fma(r20, W[6][3], r12)
			r12 = (1.0 / r11)
			r11 = fma(r13, W[11][2], r17)
			r17 = fma(r13, W[9][2], r19)
			r19 = fma(r13, W[8][2], r18)
			r13 = fma(K[23], r10, r9)
			r9 = (0.0 - r14)
			r14 = fma(K[30], r10, r9)
			r10 = fma(r16, W[6][4], r7)
			r16 = fma(r8, W[11][3], r11)
			r11 = fma(r8, W[9][3], r17)
			r17 = fma(r8, W[8][3], r19)
			r19 = fma(r13, K[29], K[11])
			r13 = fma(r14, K[28], K[27])
			r14 = (r10 * r12)
			r10 = (r16 + W[11][4])
			r16 = (r17 + W[8][4])
			r17 = (r13 + 0.5)
			r13 = (r11 + W[9][4])
			r11 = (r10 * r14)
			r14 = (r19 + 0.5)
			r3 = r16
			r4 = r13
			r1 = r11
			r2 = r10
			r6 = r17
			r5 = r14
		end
	end
	return r3, r4, r1, r2, r6, r5
end
return {pre = pre, vert = vert}

