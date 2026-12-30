-- oink.industries
-- lua source: lua/zarev/vp/za0016/ew0016_bullet__burst_copy1.lua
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
			r6 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = mn(0.0, r4)
			r9 = sqrt(r8)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = A.ScaleAttr[1]
			r11 = (r7 + (-0.0))
			r7 = clamp(r11, 0.0, 1.0)
			r11 = sqrt(r10)
			r12 = (r6 > 0.0)
			r13 = (r9 > 0.0)
			r9 = (r11 > 0.0)
			r11 = r6
			if r12 then
				r6 = rsq(r2)
				r2 = r6
			else
				r2 = 0
			end
			r6 = r2
			if (not r12) then
				r6 = 0
			end
			K[8] = r6
			if r13 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = (r7 + r5)
			r7 = r8
			if r9 then
				r5 = rsq(r10)
				r11 = r5
			end
			r5 = r11
			if r12 then
				r11 = (r6 * D[8][1])
				r10 = r11
			else
				r10 = 0
			end
			K[18] = r10
			if r12 then
				r10 = (r6 * D[9][1])
				K[13] = r10
			else
				K[13] = 0
			end
			if r13 then
				r10 = (r8 * D[8][2])
				r11 = r10
			else
				r11 = 0
			end
			K[16] = r11
			if r13 then
				r11 = (r8 * D[9][2])
				r10 = r11
			else
				r10 = 0
			end
			K[34] = r10
			if r12 then
				r10 = (r6 * D[10][1])
				K[8] = r10
			end
			if r13 then
				r10 = (r8 * D[10][2])
				r7 = r10
			end
			K[30] = r7
			if (not r12) then
				K[18] = 0
			end
			if (not r13) then
				K[30] = 0
			end
			if (not r13) then
				K[34] = 0
			end
			if (not r13) then
				K[16] = 0
			end
			if (not r9) then
				r5 = 0
			end
			K[17] = r5
			if r9 then
				r13 = (r5 * D[8][3])
				r12 = r13
			else
				r12 = 0
			end
			K[10] = r12
			if r9 then
				r12 = (r5 * D[9][3])
				K[29] = r12
			else
				K[29] = 0
			end
			if r9 then
				r12 = (r5 * D[10][3])
				K[17] = r12
			end
			if (not r9) then
				K[10] = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r12 = A.RandomAttr[3]
			r5 = (r4 + r9)
			r13 = (r9 + r12)
			r7 = (r4 + r12)
			r10 = fma(r5, 0.5, (-0.5))
			r5 = fma(r13, 0.5, (-0.5))
			r13 = fma(r7, 0.5, (-0.5))
			r7 = (r4 * 2.0)
			r8 = floor(r7)
			r7 = (r8 > 0.0)
			r6 = (r7 and 1.0 or 0.0)
			r7 = (r3 + 0)
			r11 = (r8 < 0.0)
			r8 = (r11 and 1.0 or 0.0)
			r11 = (r9 * 2.0)
			r14 = floor(r11)
			r11 = fma(r7, 3.7083333566163983, 0)
			r15 = fma(r7, 1.1250000698491947, 0)
			r16 = fma(r7, 3.7083333566163983, 0)
			r7 = (0.0 - r8)
			r8 = (r6 + r7)
			r7 = (r12 * 2.0)
			r6 = (r3 + (-0.23999999463558197))
			r17 = floor(r7)
			r7 = fma(2.1304347854255501, r6, 0.88999998569488525)
			r18 = fma(0.86021732760118064, r6, 0.27000001072883606)
			r19 = fma(2.1304347854255501, r6, 0.88999998569488525)
			r6 = (r3 + (-0.4699999988079071))
			r20 = (r3 + (-0.74000000953674316))
			r21 = (r10 * 0)
			r10 = (r5 * 0)
			r5 = (r14 > 0.0)
			r22 = (r5 and 1.0 or 0.0)
			r5 = fma(r6, 1.3333333333333335, 1.3799999952316284)
			r23 = (r14 < 0.0)
			r14 = (r23 and 1.0 or 0.0)
			r23 = fma(r6, 0.071444442347244064, 0.46784999966621399)
			r24 = fma(r20, 0.69230751596258289, 1.7400000095367432)
			r25 = fma(r6, 1.3333333333333335, 1.3799999952316284)
			r6 = fma(r20, 0.69230751596258289, 1.7400000095367432)
			r26 = (r17 > 0.0)
			r27 = (r26 and 1.0 or 0.0)
			r26 = fma(r20, 0.087923043981810486, 0.4871399998664856)
			r20 = (r17 < 0.0)
			r17 = (r20 and 1.0 or 0.0)
			r20 = (0.0 - r14)
			r14 = (r22 + r20)
			r20 = (r1 * (-0.029146317580716615))
			r22 = (r3 >= 0)
			r28 = (r22 and 1.0 or 0.0)
			r22 = (r3 >= 0.23999999463558197)
			r29 = (r22 and 1.0 or 0.0)
			r22 = (0.0 - r17)
			r17 = (r27 + r22)
			r27 = fma(r28, 0, 0)
			r22 = exp2(r20)
			r20 = fma(r28, 0, 0)
			r30 = (0.0 - r29)
			r31 = fma(r28, r30, r28)
			r30 = (r13 * 0.043633230030536652)
			r13 = (r3 >= 0.4699999988079071)
			r32 = (r13 and 1.0 or 0.0)
			r13 = fma(r28, 0, 0)
			r28 = fma(r21, 2.0, 0)
			r21 = fma(r10, 2.0, 0)
			r10 = fma(r11, r31, r27)
			r27 = fma(r15, r31, r20)
			r20 = (0.0 - r32)
			r15 = fma(r29, r20, r29)
			r20 = A.InitRotateAttr[1]
			r29 = A.InitRotateAttr[2]
			r11 = A.InitRotateAttr[3]
			r33 = fma(r16, r31, r13)
			r13 = (r3 >= 0.74000000953674316)
			r16 = (r13 and 1.0 or 0.0)
			r13 = (r14 * 0)
			r14 = (r17 * 1)
			r17 = fma(r7, r15, r10)
			r10 = A.ScaleAttr[4]
			r7 = fma(r18, r15, r27)
			r27 = (0.0 - r16)
			r18 = fma(r32, r27, r32)
			r32 = fma(r22, (-50.000047683761295), 50.000047683761295)
			r22 = (r8 * 0)
			r8 = fma(r19, r15, r33)
			r33 = (r28 * r13)
			r19 = fma(r5, r18, r17)
			r17 = A.ScaleAttr[3]
			r5 = (r21 * r14)
			r15 = fma(r23, r18, r7)
			r23 = fma(r25, r18, r8)
			r8 = fma(r33, (-2.0), r28)
			r28 = (r3 >= 1)
			r3 = (r28 and 1.0 or 0.0)
			r28 = A.LocalVecAttr[1]
			r33 = A.LocalVecAttr[2]
			r18 = A.LocalVecAttr[3]
			r25 = fma(r5, (-2.0), r21)
			r21 = A.LocalPosAttr[1]
			r5 = A.LocalPosAttr[2]
			r7 = A.LocalPosAttr[3]
			r27 = (r1 + D[2][4])
			r1 = fma(r30, 2.0, 0.13962633907794952)
			r30 = (r14 * r29)
			r14 = (0.0 - r3)
			r31 = fma(r16, r14, r16)
			r16 = (r13 * r20)
			r13 = (r1 * r22)
			r14 = (r22 * r11)
			r22 = fma(r30, (-2.0), r29)
			r30 = fma(r16, (-2.0), r20)
			r16 = fma(r24, r31, r19)
			r24 = fma(r26, r31, r15)
			r26 = fma(r14, (-2.0), r11)
			r14 = fma(r6, r31, r23)
			r6 = fma(r13, (-2.0), r1)
			r1 = (r4 + (-0.5))
			r4 = (r12 + (-0.5))
			r12 = (r9 + (-0.5))
			r9 = (r27 * (-0.089267341756292667))
			r13 = exp2(r9)
			r9 = fma(r13, (-16.161509815523335), 16.161509815523335)
			r13 = (0.0 - r9)
			r9 = (r27 + r13)
			r13 = (r9 * 16.666666004392862)
			r9 = (r13 * 0)
			r13 = (r9 * 0)
			r31 = (r9 * (-1))
			r23 = (r9 * 0)
			r9 = (r27 * (-0.089267341756292667))
			r27 = exp2(r9)
			r9 = fma(r27, (-16.666666004392862), 16.666666004392862)
			r27 = fma(r1, 0.043633230030536652, r30)
			r1 = A.ScaleAttr[2]
			r30 = fma(r4, 6.2657318115234375, r26)
			r26 = fma(r12, 0, r22)
			r22 = fma(r9, r28, r13)
			r13 = fma(r9, r33, r31)
			r31 = fma(r9, r18, r23)
			r23 = fma(r8, r32, r27)
			r8 = fma(r6, r32, r30)
			r30 = fma(r25, r32, r26)
			r25 = fma(r3, 1.9199999570846558, r16)
			r16 = fma(r3, 0.50999999046325684, r24)
			r24 = fma(r31, r10, r7)
			r31 = fma(r3, 1.9199999570846558, r14)
			r14 = fma(r22, r10, r21)
			r22 = sin(r8)
			r21 = (r2 * r25)
			r2 = sin(r23)
			r25 = cos(r8)
			r8 = fma(r13, r10, r5)
			r10 = cos(r23)
			r23 = (r31 * r17)
			r17 = cos(r30)
			r31 = (r14 * D[4][1])
			K[7] = sin(r30)
			r30 = (r14 * D[6][1])
			r13 = (r16 * r1)
			r16 = (r14 * D[5][1])
			K[31] = (r21 * D[3][2])
			K[32] = (r23 * D[3][4])
			r23 = fma(r8, D[4][2], r31)
			r31 = fma(r8, D[6][2], r30)
			K[9] = (r13 * D[3][3])
			r13 = (r22 * r2)
			r30 = (r2 * r25)
			r21 = (r22 * r10)
			K[12] = (r17 * r2)
			r2 = (r10 * r25)
			r14 = fma(r8, D[5][2], r16)
			r16 = fma(r24, D[4][3], r23)
			r23 = (0.0 - r21)
			K[21] = fma(K[7], r30, r23)
			K[20] = (r17 * r22)
			K[19] = (r17 * r25)
			r25 = (r17 * r10)
			K[23] = fma(K[7], r13, r2)
			r17 = fma(r24, D[5][3], r14)
			K[28] = (r16 + D[4][4])
			r16 = fma(K[7], r2, r13)
			r2 = fma(r24, D[6][3], r31)
			K[27] = (r17 + D[5][4])
			r17 = (0.0 - W[17][1])
			r24 = (K[28] + r17)
			r17 = (0.0 - r30)
			r30 = fma(K[7], r21, r17)
			K[11] = (0.0 - r16)
			r16 = (0.0 - W[17][2])
			r17 = (K[27] + r16)
			r16 = (r24 * r24)
			K[26] = (r2 + D[6][4])
			K[33] = (0.0 - r30)
			r30 = fma(r17, r17, r16)
			r16 = (0.0 - W[17][3])
			r17 = (K[26] + r16)
			K[22] = (0.0 - r25)
			r25 = fma(r17, r17, r30)
			r30 = sqrt(r25)
			r25 = mx(r30, 20)
			K[15] = (r25 * 0.050000000000000003)
			K[14] = (0.0 - K[28])
			K[25] = (0.0 - K[27])
			K[24] = (0.0 - K[26])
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
			r5 = fma(0.5, 0, r6)
			r6 = (K[32] * r7)
			r7 = (K[31] * r8)
			r8 = (K[21] * r6)
			r9 = (K[9] * r5)
			r5 = (K[23] * r6)
			r10 = fma(r7, K[19], r8)
			r8 = (r6 * K[12])
			r11 = fma(r7, K[20], r5)
			r5 = fma(r9, K[11], r10)
			r10 = (0.0 - r7)
			r12 = fma(K[7], r10, r8)
			r10 = fma(r9, K[33], r11)
			r11 = (0.0 + r5)
			r5 = (0.0 * r6)
			r6 = fma(r9, K[22], r12)
			r12 = (0.0 + r10)
			r10 = (r11 * K[18])
			r8 = fma(0.0, r7, r5)
			r5 = (r11 * K[13])
			r7 = (0.0 + r6)
			r6 = fma(r12, K[16], r10)
			r10 = (0.0 - r9)
			r9 = fma(0.0, r10, r8)
			r10 = (r11 * K[8])
			r11 = fma(r12, K[34], r5)
			r5 = fma(r7, K[10], r6)
			r6 = (r9 + 1.0)
			r9 = fma(r12, K[30], r10)
			r10 = fma(r7, K[29], r11)
			r11 = fma(K[28], r6, r5)
			r5 = fma(r7, K[17], r9)
			r7 = fma(K[27], r6, r10)
			r10 = (K[14] + r11)
			r11 = fma(K[26], r6, r5)
			r5 = (K[25] + r7)
			r7 = fma(r10, K[15], K[28])
			r10 = (K[24] + r11)
			r11 = fma(r5, K[15], K[27])
			r5 = (r7 * W[0][1])
			r6 = (r7 * W[2][1])
			r9 = fma(r10, K[15], K[26])
			r10 = (r7 * W[1][1])
			r12 = (r7 * W[9][1])
			r8 = fma(r11, W[0][2], r5)
			r5 = fma(r11, W[2][2], r6)
			r6 = fma(r11, W[1][2], r10)
			r10 = (r7 * W[3][1])
			r13 = fma(r11, W[9][2], r12)
			r12 = fma(r9, W[0][3], r8)
			r8 = fma(r9, W[2][3], r5)
			r5 = fma(r9, W[1][3], r6)
			r6 = fma(r11, W[3][2], r10)
			r10 = fma(r9, W[9][3], r13)
			r13 = (r12 + W[0][4])
			r12 = (r8 + W[2][4])
			r8 = (r5 + W[1][4])
			r5 = fma(r9, W[3][3], r6)
			r6 = (r13 * W[7][1])
			r14 = (r12 + 0.20000000298023224)
			r12 = (r13 * W[6][1])
			r13 = (r5 + W[3][4])
			r5 = fma(r8, W[7][2], r6)
			r6 = fma(r8, W[6][2], r12)
			r12 = (r7 * W[11][1])
			r8 = (r7 * W[8][1])
			r7 = fma(r14, W[7][3], r5)
			r5 = fma(r14, W[6][3], r6)
			r6 = fma(r11, W[11][2], r12)
			r12 = fma(r11, W[8][2], r8)
			r8 = fma(r13, W[7][4], r7)
			r7 = (1.0 / r8)
			r8 = fma(r13, W[6][4], r5)
			r5 = fma(r9, W[11][3], r6)
			r6 = fma(r9, W[8][3], r12)
			r9 = (r10 + W[9][4])
			r10 = (r5 + W[11][4])
			r5 = (r6 + W[8][4])
			r6 = (r8 * r7)
			r7 = (r6 * r10)
			r2 = r5
			r3 = r9
			r1 = r7
			r4 = r10
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

