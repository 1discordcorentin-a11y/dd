-- oink.industries
-- lua source: lua/zarev/vp/za0584/ew0584_whirlpool__burst_copy1.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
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
		r4 = i2f(K[4])
		if (not K[6]) then
		else
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = A.RandomAttr[1]
			r8 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r2)
			r9 = sqrt(r6)
			r10 = sqrt(r8)
			r11 = (r5 > 0.0)
			r5 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r13 = (r10 > 0.0)
			r14 = mn(0.0, r7)
			r15 = r9
			r9 = r8
			r16 = r10
			r10 = r5
			if r11 then
				r17 = rsq(r2)
				r2 = r17
			else
				r2 = 0
			end
			r17 = r2
			if (not r11) then
				r17 = 0
			end
			K[29] = r17
			if r12 then
				r2 = rsq(r6)
				r4 = r2
			end
			r2 = r4
			if r13 then
				r4 = rsq(r8)
				r15 = r4
			end
			r4 = (r14 + (-0.0))
			r14 = clamp(r4, 0.0, 1.0)
			if (not r12) then
				r2 = 0
			end
			K[31] = r2
			if (not r13) then
				r9 = 0
			end
			K[34] = r9
			if (not r13) then
				r16 = 0
			end
			r9 = (r14 + r5)
			K[21] = r16
			if r11 then
				r16 = (r17 * D[8][1])
				K[17] = r16
			else
				K[17] = 0
			end
			if r11 then
				r16 = (r17 * D[9][1])
				K[11] = r16
			else
				K[11] = 0
			end
			if r12 then
				r16 = (r2 * D[8][2])
				K[25] = r16
			else
				K[25] = 0
			end
			if r12 then
				r16 = (r2 * D[9][2])
				K[27] = r16
			else
				K[27] = 0
			end
			if r11 then
				r11 = (r17 * D[10][1])
				K[29] = r11
			end
			if r12 then
				r12 = (r2 * D[10][2])
				K[31] = r12
			end
			if r13 then
				r12 = (r15 * D[8][3])
				r10 = r12
			end
			K[32] = r10
			if r13 then
				r10 = (r15 * D[9][3])
				K[21] = r10
			end
			if r13 then
				r10 = (r15 * D[10][3])
				K[34] = r10
			end
			if (not r13) then
				K[32] = 0
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[2]
			r10 = A.RandomAttr[3]
			r15 = (r7 + r13)
			r12 = (r13 + r10)
			r2 = (r7 + r10)
			r11 = fma(r15, 0.5, (-0.5))
			r15 = fma(r12, 0.5, (-0.5))
			r12 = fma(r2, 0.5, (-0.5))
			r2 = (r7 * 2.0)
			r17 = floor(r2)
			r2 = (r13 * 2.0)
			r16 = floor(r2)
			r2 = (r17 > 0.0)
			r14 = (r2 and 1.0 or 0.0)
			r2 = (r17 < 0.0)
			r17 = (r2 and 1.0 or 0.0)
			r2 = (r10 * 2.0)
			r5 = (r3 + 0)
			r4 = floor(r2)
			r2 = (r3 + (-0.23999999463558197))
			r8 = fma(r5, 3.7083333566163983, 0)
			r6 = fma(r5, 1.1250000698491947, 0)
			r18 = fma(r5, 3.7083333566163983, 0)
			r5 = (r3 + (-0.4699999988079071))
			r19 = fma(2.1304347854255501, r2, 0.88999998569488525)
			r20 = fma(0.86021732760118064, r2, 0.27000001072883606)
			r21 = fma(2.1304347854255501, r2, 0.88999998569488525)
			r2 = (r3 + (-0.74000000953674316))
			r22 = (0.0 - r17)
			r17 = (r14 + r22)
			r22 = (r16 > 0.0)
			r14 = (r22 and 1.0 or 0.0)
			r22 = (r16 < 0.0)
			r16 = (r22 and 1.0 or 0.0)
			r22 = (r3 >= 0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = fma(r5, 1.3333333333333335, 1.3799999952316284)
			r24 = (r3 >= 0.23999999463558197)
			r25 = (r24 and 1.0 or 0.0)
			r24 = fma(r5, 0.071444442347244064, 0.46784999966621399)
			r26 = fma(r5, 1.3333333333333335, 1.3799999952316284)
			r5 = fma(r2, 0.69230751596258289, 1.7400000095367432)
			r27 = fma(r2, 0.087923043981810486, 0.4871399998664856)
			r28 = fma(r2, 0.69230751596258289, 1.7400000095367432)
			r2 = (r4 > 0.0)
			r29 = (r2 and 1.0 or 0.0)
			r2 = (0.0 - r16)
			r16 = (r14 + r2)
			r2 = (r4 < 0.0)
			r4 = (r2 and 1.0 or 0.0)
			r2 = (r1 * (-0.029146317580716615))
			r14 = fma(r23, 0, 0)
			r30 = fma(r23, 0, 0)
			r31 = fma(r23, 0, 0)
			r32 = (r11 * 0)
			r11 = (r15 * 0)
			r15 = (0.0 - r25)
			r33 = fma(r23, r15, r23)
			r23 = (r12 * 0.043633230030536652)
			r12 = (r3 >= 0.4699999988079071)
			r15 = (r12 and 1.0 or 0.0)
			r12 = (0.0 - r4)
			r4 = (r29 + r12)
			r12 = fma(r32, 2.0, 0)
			r32 = fma(r11, 2.0, 0)
			r11 = exp2(r2)
			r2 = fma(r23, 2.0, 0.13962633907794952)
			r23 = A.InitRotateAttr[1]
			r29 = A.InitRotateAttr[2]
			r34 = A.InitRotateAttr[3]
			r35 = fma(r6, r33, r30)
			r30 = fma(r8, r33, r14)
			r14 = (r3 >= 0.74000000953674316)
			r8 = (r14 and 1.0 or 0.0)
			r14 = fma(r18, r33, r31)
			r33 = (0.0 - r15)
			r31 = fma(r25, r33, r25)
			r33 = (r16 * 0)
			r16 = (r4 * 1)
			r4 = (0.0 - r8)
			r25 = fma(r15, r4, r15)
			r15 = (r1 + D[2][4])
			r1 = fma(r20, r31, r35)
			r35 = fma(r19, r31, r30)
			r30 = fma(r11, (-50.000047683761295), 50.000047683761295)
			r11 = (r17 * 0)
			r17 = fma(r21, r31, r14)
			r14 = A.ScaleAttr[2]
			r21 = fma(r24, r25, r1)
			r1 = (r12 * r33)
			r24 = (r32 * r16)
			r31 = fma(r22, r25, r35)
			r22 = A.ScaleAttr[4]
			r35 = fma(r26, r25, r17)
			r26 = (r3 >= 1)
			r3 = (r26 and 1.0 or 0.0)
			r26 = fma(r1, (-2.0), r12)
			r12 = A.LocalVecAttr[1]
			r1 = A.LocalVecAttr[2]
			r17 = A.LocalVecAttr[3]
			r25 = fma(r24, (-2.0), r32)
			r32 = A.LocalPosAttr[1]
			r24 = A.LocalPosAttr[2]
			r19 = A.LocalPosAttr[3]
			r20 = (r33 * r23)
			r33 = (r16 * r29)
			r16 = (0.0 - r3)
			r4 = fma(r8, r16, r8)
			r8 = (r2 * r11)
			r16 = (r11 * r34)
			r11 = fma(r20, (-2.0), r23)
			r23 = fma(r33, (-2.0), r29)
			r33 = fma(r5, r4, r31)
			r5 = fma(r8, (-2.0), r2)
			r2 = fma(r27, r4, r21)
			r27 = fma(r28, r4, r35)
			r28 = fma(r16, (-2.0), r34)
			r16 = (r7 + (-0.5))
			r7 = (r10 + (-0.5))
			r10 = (r13 + (-0.5))
			r13 = (r15 * (-0.089267341756292667))
			r34 = exp2(r13)
			r13 = fma(r34, (-16.161509815523335), 16.161509815523335)
			r34 = (0.0 - r13)
			r13 = (r15 + r34)
			r34 = (r13 * 16.666666004392862)
			r13 = (r34 * 0)
			r34 = (r13 * 0)
			r35 = (r13 * (-1))
			r4 = (r13 * 0)
			r13 = (r15 * (-0.089267341756292667))
			r15 = exp2(r13)
			r13 = fma(r15, (-16.666666004392862), 16.666666004392862)
			r15 = fma(r16, 0.043633230030536652, r11)
			r16 = A.ScaleAttr[3]
			r11 = fma(r7, 6.2657318115234375, r28)
			r7 = fma(r10, 0, r23)
			r10 = fma(r13, r12, r34)
			r34 = fma(r13, r1, r35)
			r35 = fma(r13, r17, r4)
			r4 = fma(r26, r30, r15)
			r26 = fma(r5, r30, r11)
			r11 = fma(r25, r30, r7)
			r30 = fma(r3, 1.9199999570846558, r33)
			r33 = fma(r3, 0.50999999046325684, r2)
			r2 = fma(r3, 1.9199999570846558, r27)
			r27 = fma(r10, r22, r32)
			r32 = fma(r34, r22, r24)
			r24 = sin(r26)
			r34 = cos(r26)
			r26 = fma(r35, r22, r19)
			r19 = sin(r4)
			r22 = cos(r4)
			r4 = (r9 * r30)
			K[24] = sin(r11)
			r30 = (r33 * r14)
			r14 = cos(r11)
			r11 = (r27 * D[6][1])
			r33 = (r2 * r16)
			r2 = (r27 * D[4][1])
			r16 = (r27 * D[5][1])
			r27 = fma(r32, D[6][2], r11)
			K[8] = (r33 * D[3][4])
			r33 = (r34 * r19)
			r11 = (r24 * r22)
			r9 = fma(r32, D[4][2], r2)
			r2 = fma(r32, D[5][2], r16)
			r16 = (r24 * r19)
			K[9] = (r4 * D[3][2])
			r4 = (0.0 - r11)
			K[15] = fma(K[24], r33, r4)
			K[33] = (r14 * r19)
			r19 = (r34 * r22)
			K[20] = (r14 * r24)
			K[19] = (r14 * r34)
			r34 = fma(r26, D[4][3], r9)
			K[23] = fma(K[24], r16, r19)
			K[22] = (r30 * D[3][3])
			r30 = fma(r26, D[5][3], r2)
			r2 = fma(K[24], r19, r16)
			K[28] = (r34 + D[4][4])
			r34 = fma(r26, D[6][3], r27)
			K[30] = (r30 + D[5][4])
			r30 = (0.0 - r33)
			r33 = fma(K[24], r11, r30)
			r30 = (0.0 - W[17][1])
			r11 = (K[28] + r30)
			K[7] = (0.0 - r2)
			r2 = (0.0 - W[17][2])
			r30 = (K[30] + r2)
			K[13] = (r34 + D[6][4])
			r34 = (r11 * r11)
			K[14] = (0.0 - r33)
			r33 = (r14 * r22)
			r14 = fma(r30, r30, r34)
			r30 = (0.0 - W[17][3])
			r34 = (K[13] + r30)
			K[26] = (0.0 - r33)
			r33 = fma(r34, r34, r14)
			r14 = sqrt(r33)
			r33 = mx(r14, 20)
			K[12] = (r33 * 0.050000000000000003)
			K[18] = (0.0 - K[28])
			K[16] = (0.0 - K[30])
			K[10] = (0.0 - K[13])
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
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[8] * r7)
			r7 = (K[9] * r8)
			r8 = (K[15] * r6)
			r9 = fma(r7, K[19], r8)
			r8 = (K[23] * r6)
			r10 = (K[22] * r5)
			r5 = fma(r7, K[20], r8)
			r8 = fma(r10, K[7], r9)
			r9 = (K[33] * r6)
			r11 = (0.0 * r6)
			r6 = fma(r10, K[14], r5)
			r5 = (0.0 + r8)
			r8 = (0.0 - r7)
			r12 = fma(K[24], r8, r9)
			r9 = fma(0.0, r7, r11)
			r7 = (0.0 + r6)
			r6 = (r5 * K[17])
			r11 = fma(r10, K[26], r12)
			r12 = (r5 * K[11])
			r8 = (0.0 - r10)
			r10 = fma(0.0, r8, r9)
			r8 = fma(r7, K[25], r6)
			r6 = (0.0 + r11)
			r11 = (r5 * K[29])
			r5 = fma(r7, K[27], r12)
			r12 = (r10 + 1.0)
			r10 = fma(r6, K[32], r8)
			r8 = fma(r7, K[31], r11)
			r7 = fma(r6, K[21], r5)
			r5 = fma(K[28], r12, r10)
			r10 = fma(r6, K[34], r8)
			r6 = fma(K[30], r12, r7)
			r7 = (K[18] + r5)
			r5 = fma(K[13], r12, r10)
			r10 = (K[16] + r6)
			r6 = fma(K[12], r7, K[28])
			r7 = (K[10] + r5)
			r5 = fma(K[12], r10, K[30])
			r10 = (r6 * W[0][1])
			r12 = (r6 * W[1][1])
			r8 = fma(K[12], r7, K[13])
			r7 = (r6 * W[2][1])
			r11 = fma(r5, W[0][2], r10)
			r10 = fma(r5, W[1][2], r12)
			r12 = (r6 * W[3][1])
			r9 = fma(r5, W[2][2], r7)
			r7 = fma(r8, W[0][3], r11)
			r11 = fma(r8, W[1][3], r10)
			r10 = fma(r5, W[3][2], r12)
			r12 = fma(r8, W[2][3], r9)
			r9 = (r7 + W[0][4])
			r7 = (r11 + W[1][4])
			r11 = (r12 + W[2][4])
			r12 = fma(r8, W[3][3], r10)
			r10 = (r9 * W[7][1])
			r13 = (r9 * W[6][1])
			r9 = (r11 + 0.20000000298023224)
			r11 = (r12 + W[3][4])
			r12 = fma(r7, W[7][2], r10)
			r10 = fma(r7, W[6][2], r13)
			r13 = (r6 * W[11][1])
			r7 = fma(r9, W[7][3], r12)
			r12 = (r6 * W[9][1])
			r14 = (r6 * W[8][1])
			r6 = fma(r9, W[6][3], r10)
			r9 = fma(r5, W[11][2], r13)
			r13 = fma(r11, W[7][4], r7)
			r7 = fma(r5, W[9][2], r12)
			r12 = (1.0 / r13)
			r13 = fma(r5, W[8][2], r14)
			r14 = fma(r11, W[6][4], r6)
			r11 = fma(r8, W[11][3], r9)
			r9 = fma(r8, W[9][3], r7)
			r7 = fma(r8, W[8][3], r13)
			r8 = (r11 + W[11][4])
			r11 = (r9 + W[9][4])
			r9 = (r14 * r12)
			r12 = (r7 + W[8][4])
			r7 = (r9 * r8)
			r4 = r12
			r2 = r11
			r1 = r7
			r3 = r8
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

