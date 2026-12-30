-- oink.industries
-- lua source: lua/zarev/vp/za0413/ew0413_end__line.lua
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
			K[27] = r12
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
			K[19] = r7
			if (not r2) then
				r5 = 0
			end
			K[9] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[29] = r6
			else
				K[29] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[8] = r6
			else
				K[8] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[23] = r6
			else
				K[23] = 0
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
			K[20] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[22] = r9
			else
				K[22] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[19] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[9] = r11
			end
			if (not r2) then
				K[20] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r4 * 2.0)
			r7 = floor(r5)
			r5 = (r2 * 2.0)
			r10 = floor(r5)
			r5 = (r11 * 2.0)
			r12 = floor(r5)
			r5 = (r3 + 0)
			r9 = (r3 + (-0.15999999642372131))
			r6 = (r7 < 0.0)
			r13 = (r6 and 1.0 or 0.0)
			r6 = fma(r5, 5.1571876963344447, 0.37000000476837158)
			r14 = (r7 > 0.0)
			r7 = (r14 and 1.0 or 0.0)
			r14 = (r10 < 0.0)
			r15 = (r14 and 1.0 or 0.0)
			r14 = fma(r5, 3.0643750667059813, 0.37000000476837158)
			r16 = (r10 > 0.0)
			r10 = (r16 and 1.0 or 0.0)
			r16 = fma(r5, 5.1571876963344447, 0.37000000476837158)
			r5 = (r3 + (-0.25999999046325684))
			r17 = (r3 + (-0.40999999642372131))
			r18 = (0.0 - r15)
			r15 = (r18 + r10)
			r18 = (0.0 - r13)
			r13 = (r18 + r7)
			r7 = fma(1.5454996553361211, r9, 1.1951500177383423)
			r18 = fma(2.266699806851137, r9, 0.86030000448226929)
			r10 = fma(1.5454996553361211, r9, 1.1951500177383423)
			r9 = (r12 < 0.0)
			r19 = (r9 and 1.0 or 0.0)
			r9 = fma(0.65253334631389992, r5, 1.3496999740600586)
			r20 = fma(1.3050666926277998, r5, 1.0869699716567993)
			r21 = fma(0.65253334631389992, r5, 1.3496999740600586)
			r5 = fma(0.64736388297169789, r17, 1.4475799798965454)
			r22 = fma(0.84295435842034139, r17, 1.2827299833297729)
			r23 = fma(0.64736388297169789, r17, 1.4475799798965454)
			r17 = (r2 + r11)
			r24 = (r3 + (-0.62999999523162842))
			r25 = (r12 > 0.0)
			r12 = (r25 and 1.0 or 0.0)
			r25 = (r4 + r2)
			r26 = (r3 >= 0)
			r27 = (r26 and 1.0 or 0.0)
			r26 = (r4 + r11)
			r28 = fma(r17, 0.5, (-0.5))
			r17 = fma(0.29729733212835296, r24, 1.5900000333786011)
			r29 = fma(0.62654082032099523, r24, 1.4681799411773682)
			r30 = fma(0.29729733212835296, r24, 1.5900000333786011)
			r24 = (0.0 - r19)
			r19 = (r24 + r12)
			r24 = fma(r25, 0.5, (-0.5))
			r25 = fma(r27, (-0.37000000476837158), 0.37000000476837158)
			r12 = fma(r26, 0.5, (-0.5))
			r26 = (r3 >= 0.15999999642372131)
			r31 = (r26 and 1.0 or 0.0)
			r26 = (r24 * 0)
			r24 = (r28 * 0)
			r28 = fma(r27, (-0.37000000476837158), 0.37000000476837158)
			r32 = (r12 * 0)
			r12 = (0.0 - r31)
			r33 = fma(r27, r12, r27)
			r12 = fma(r27, (-0.37000000476837158), 0.37000000476837158)
			r27 = fma(r26, 2.0, 0)
			r26 = fma(r24, 2.0, 0.01745329238474369)
			r24 = (r3 >= 0.25999999046325684)
			r34 = (r24 and 1.0 or 0.0)
			r24 = fma(r32, 2.0, 0)
			r32 = fma(r6, r33, r28)
			r28 = A.InitRotateAttr[1]
			r6 = A.InitRotateAttr[2]
			r35 = A.InitRotateAttr[3]
			r36 = fma(r14, r33, r25)
			r25 = fma(r16, r33, r12)
			r12 = (r15 * 0)
			r15 = (0.0 - r34)
			r16 = fma(r31, r15, r31)
			r31 = (r19 * 0)
			r19 = (r3 >= 0.40999999642372131)
			r15 = (r19 and 1.0 or 0.0)
			r19 = (r13 * 0)
			r13 = fma(r18, r16, r36)
			r18 = fma(r7, r16, r32)
			r32 = (0.0 - r15)
			r7 = fma(r34, r32, r34)
			r34 = fma(r10, r16, r25)
			r10 = (r27 * r12)
			r25 = (r11 + (-0.5))
			r11 = fma(r20, r7, r13)
			r20 = (r3 >= 0.62999999523162842)
			r13 = (r20 and 1.0 or 0.0)
			r20 = fma(r9, r7, r18)
			r18 = fma(r21, r7, r34)
			r21 = (r26 * r31)
			r34 = (r24 * r19)
			r7 = (r12 * r28)
			r12 = (0.0 - r13)
			r9 = fma(r15, r12, r15)
			r12 = (r19 * r35)
			r19 = fma(r10, (-2.0), r27)
			r27 = (r31 * r6)
			r31 = fma(r21, (-2.0), r26)
			r21 = fma(r7, (-2.0), r28)
			r7 = fma(r5, r9, r20)
			r5 = A.ScaleAttr[2]
			r20 = fma(r22, r9, r11)
			r22 = (r3 >= 1)
			r3 = (r22 and 1.0 or 0.0)
			r22 = fma(r12, (-2.0), r35)
			r12 = (r4 + (-0.5))
			r4 = fma(r27, (-2.0), r6)
			r6 = (0.0 - r3)
			r27 = fma(r13, r6, r13)
			r6 = (r2 + (-0.5))
			r2 = fma(r23, r9, r18)
			r23 = A.ScaleAttr[3]
			r9 = fma(r34, (-2.0), r24)
			r34 = fma(r25, 0, r22)
			r25 = fma(r29, r27, r20)
			r29 = fma(r12, 0, r21)
			r21 = fma(r17, r27, r7)
			r17 = A.ScaleAttr[4]
			r7 = fma(r6, 6.2831854820251465, r4)
			r4 = fma(r30, r27, r2)
			r30 = (r1 + D[2][4])
			r27 = fma(r3, 1.7000000476837158, r25)
			r25 = fma(r9, r1, r34)
			r9 = fma(r19, r1, r29)
			r29 = A.LocalVecAttr[1]
			r19 = A.LocalVecAttr[2]
			r34 = A.LocalVecAttr[3]
			r2 = fma(r3, 1.7000000476837158, r21)
			r21 = fma(r31, r1, r7)
			r7 = fma(r3, 1.7000000476837158, r4)
			r4 = (r27 * r5)
			r27 = A.LocalPosAttr[1]
			r5 = A.LocalPosAttr[2]
			r3 = A.LocalPosAttr[3]
			r1 = sin(r25)
			K[21] = (r4 * D[3][3])
			r4 = cos(r9)
			r31 = sin(r9)
			r9 = cos(r25)
			r25 = (r8 * r2)
			r2 = cos(r21)
			r8 = sin(r21)
			r21 = (r7 * r23)
			K[15] = (r25 * D[3][2])
			r25 = ((-0.074000599547213899) * r30)
			r23 = exp2(r25)
			r25 = fma((-19.495720694526682), r23, 19.495720694526682)
			r23 = (0.0 - r25)
			r25 = (r23 + r30)
			r23 = (r25 * 19.999995231629555)
			r25 = (r23 * 0)
			r23 = (r25 * 0)
			r7 = (r25 * (-1))
			r6 = (r25 * 0)
			r25 = ((-0.074000599547213899) * r30)
			r30 = exp2(r25)
			r25 = fma(r30, (-19.999995231629555), 19.999995231629555)
			r30 = fma(r25, r29, r23)
			K[18] = (r21 * D[3][4])
			K[17] = (r9 * r2)
			K[24] = (0.0 - r1)
			r21 = (r4 * r2)
			r29 = (r31 * r8)
			K[28] = (r9 * r4)
			r23 = (r4 * r8)
			r4 = (r31 * r2)
			K[26] = fma(r1, r21, r29)
			K[25] = (r9 * r8)
			K[10] = (r9 * r31)
			r9 = fma(r25, r19, r7)
			r7 = fma(r25, r34, r6)
			r6 = (0.0 - r4)
			K[12] = fma(r1, r23, r6)
			r6 = fma(r30, r17, r27)
			r30 = (0.0 - r23)
			K[14] = fma(r1, r4, r30)
			r30 = fma(r7, r17, r3)
			r7 = fma(r9, r17, r5)
			K[30] = fma(r1, r29, r21)
			r21 = (r6 * D[4][1])
			r29 = (r6 * D[6][1])
			r1 = (r6 * D[5][1])
			r6 = fma(r7, D[4][2], r21)
			r21 = fma(r7, D[5][2], r1)
			r1 = fma(r30, D[4][3], r6)
			r6 = fma(r7, D[6][2], r29)
			r29 = fma(r30, D[5][3], r21)
			K[11] = (r1 + D[4][4])
			K[13] = (r29 + D[5][4])
			r29 = fma(r30, D[6][3], r6)
			K[16] = (r29 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[21] * r8)
			r8 = (K[15] * r6)
			r6 = (r5 * K[24])
			r9 = (K[18] * r7)
			r7 = fma(r8, K[17], r6)
			r6 = (r5 * K[28])
			r10 = fma(r8, K[26], r6)
			r6 = fma(K[25], r9, r7)
			r7 = (r5 * K[10])
			r11 = fma(K[12], r9, r10)
			r10 = (0.0 + r6)
			r6 = (0.0 * r5)
			r5 = fma(r8, K[14], r7)
			r7 = (0.0 + r11)
			r11 = (r10 * K[29])
			r12 = fma(0.0, r8, r6)
			r6 = fma(K[30], r9, r5)
			r5 = (r10 * K[8])
			r8 = fma(r7, K[23], r11)
			r11 = fma(0.0, r9, r12)
			r9 = (0.0 + r6)
			r6 = fma(r7, K[7], r5)
			r5 = (r11 + 1.0)
			r11 = fma(r9, K[20], r8)
			r8 = (r10 * K[27])
			r10 = fma(r9, K[22], r6)
			r6 = fma(K[11], r5, r11)
			r11 = fma(r7, K[19], r8)
			r8 = fma(K[13], r5, r10)
			r10 = (r6 * W[11][1])
			r7 = (r6 * W[10][1])
			r12 = (r6 * W[9][1])
			r13 = fma(r9, K[9], r11)
			r11 = (r6 * W[8][1])
			r6 = fma(r8, W[11][2], r10)
			r10 = fma(r8, W[10][2], r7)
			r7 = fma(r8, W[9][2], r12)
			r12 = fma(K[16], r5, r13)
			r5 = fma(r8, W[8][2], r11)
			r11 = fma(r12, W[11][3], r6)
			r6 = fma(r12, W[10][3], r10)
			r10 = fma(r12, W[9][3], r7)
			r7 = fma(r12, W[8][3], r5)
			r5 = (r11 + W[11][4])
			r11 = (r6 + W[10][4])
			r6 = (r10 + W[9][4])
			r10 = (r7 + W[8][4])
			r4 = r10
			r3 = r6
			r1 = r11
			r2 = r5
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

