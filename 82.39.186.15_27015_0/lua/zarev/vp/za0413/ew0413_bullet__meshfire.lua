-- oink.industries
-- lua source: lua/zarev/vp/za0413/ew0413_bullet__meshfire.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38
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
			r5 = sqrt(r7)
			r8 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r8)
			r9 = fma(D[10][3], D[10][3], r2)
			r2 = A.ScaleAttr[1]
			r10 = (r5 > 0.0)
			r5 = sqrt(r9)
			r11 = (r6 > 0.0)
			r6 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = (r5 > 0.0)
			r5 = r7
			if r11 then
				r7 = rsq(r8)
				r8 = r7
			else
				r8 = 0
			end
			r7 = r8
			if (not r10) then
				r5 = 0
			end
			K[25] = r5
			r8 = (r6 + (-0.0))
			r6 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[12] = r7
			if r12 then
				r8 = rsq(r9)
				r9 = r8
			else
				r9 = 0
			end
			r8 = r9
			if r10 then
				r9 = (r5 * D[8][1])
				K[30] = r9
			else
				K[30] = 0
			end
			if r10 then
				r9 = (r5 * D[9][1])
				K[27] = r9
			else
				K[27] = 0
			end
			if r11 then
				r9 = (r7 * D[8][2])
				r13 = r9
			else
				r13 = 0
			end
			K[9] = r13
			if r11 then
				r13 = (r7 * D[9][2])
				r9 = r13
			else
				r9 = 0
			end
			r13 = (r6 + r2)
			K[20] = r9
			if r10 then
				r10 = (r5 * D[10][1])
				K[25] = r10
			end
			if r11 then
				r10 = (r7 * D[10][2])
				K[12] = r10
			end
			if (not r11) then
				K[20] = 0
			end
			if (not r11) then
				K[9] = 0
			end
			if (not r12) then
				r8 = 0
			end
			K[16] = r8
			if r12 then
				r11 = (r8 * D[8][3])
				K[13] = r11
			else
				K[13] = 0
			end
			if r12 then
				r11 = (r8 * D[9][3])
				K[26] = r11
			else
				K[26] = 0
			end
			if r12 then
				r12 = (r8 * D[10][3])
				K[16] = r12
			end
			r12 = (1.0 / r3)
			r3 = (r1 * r12)
			r12 = A.RandomAttr[2]
			r8 = A.RandomAttr[3]
			r11 = (r4 + r12)
			r10 = (r12 + r8)
			r7 = (r4 + r8)
			r5 = fma(r11, 0.5, (-0.5))
			r11 = fma(r10, 0.5, (-0.5))
			r10 = fma(r7, 0.5, (-0.5))
			r7 = (r4 * 2.0)
			r9 = floor(r7)
			r7 = (r9 > 0.0)
			r6 = (r7 and 1.0 or 0.0)
			r7 = (r8 * 2.0)
			r2 = (r9 < 0.0)
			r9 = (r2 and 1.0 or 0.0)
			r2 = (r12 * 2.0)
			r14 = floor(r2)
			r2 = (0.0 - r9)
			r9 = (r6 + r2)
			r6 = (r3 + 0)
			r2 = (r3 + (-0.15999999642372131))
			r15 = fma(r6, 5.1571876963344447, 0.37000000476837158)
			r16 = fma(r6, 3.0643750667059813, 0.37000000476837158)
			r17 = fma(r6, 5.1571876963344447, 0.37000000476837158)
			r6 = floor(r7)
			r7 = (r3 + (-0.25999999046325684))
			r18 = (r3 + (-0.40999999642372131))
			r19 = (r14 > 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = fma(1.5454996553361211, r2, 1.1951500177383423)
			r21 = (r14 < 0.0)
			r14 = (r21 and 1.0 or 0.0)
			r21 = fma(2.266699806851137, r2, 0.86030000448226929)
			r22 = fma(1.5454996553361211, r2, 1.1951500177383423)
			r2 = fma(0.65253334631389992, r7, 1.3496999740600586)
			r23 = fma(1.3050666926277998, r7, 1.0869699716567993)
			r24 = fma(0.65253334631389992, r7, 1.3496999740600586)
			r7 = fma(r18, 0.64736388297169789, 1.4475799798965454)
			r25 = fma(r18, 0.84295435842034139, 1.2827299833297729)
			r26 = fma(r18, 0.64736388297169789, 1.4475799798965454)
			r18 = (r6 > 0.0)
			r27 = (r18 and 1.0 or 0.0)
			r18 = (r3 + (-0.62999999523162842))
			r28 = (r6 < 0.0)
			r6 = (r28 and 1.0 or 0.0)
			r28 = (0.0 - r14)
			r14 = (r20 + r28)
			r20 = (r5 * 0)
			r5 = (r10 * 0)
			r10 = fma(r18, 0.29729733212835296, 1.5900000333786011)
			r28 = (0.0 - r6)
			r6 = (r27 + r28)
			r27 = fma(r18, 0.62654082032099523, 1.4681799411773682)
			r28 = fma(r18, 0.29729733212835296, 1.5900000333786011)
			r18 = (r11 * 0)
			r11 = (r3 >= 0)
			r29 = (r11 and 1.0 or 0.0)
			r11 = (r3 >= 0.15999999642372131)
			r30 = (r11 and 1.0 or 0.0)
			r11 = fma(r20, 2.0, 0)
			r20 = fma(r18, 2.0, 0.01745329238474369)
			r18 = fma(r5, 2.0, 0)
			r5 = fma(r29, (-0.37000000476837158), 0.37000000476837158)
			r31 = A.InitRotateAttr[1]
			r32 = A.InitRotateAttr[2]
			r33 = A.InitRotateAttr[3]
			r34 = fma(r29, (-0.37000000476837158), 0.37000000476837158)
			r35 = fma(r29, (-0.37000000476837158), 0.37000000476837158)
			r36 = (0.0 - r30)
			r37 = fma(r29, r36, r29)
			r29 = (r3 >= 0.25999999046325684)
			r36 = (r29 and 1.0 or 0.0)
			r29 = (r6 * 0)
			r6 = (r9 * 0)
			r9 = (r14 * 0)
			r14 = (r3 >= 0.62999999523162842)
			r38 = (r14 and 1.0 or 0.0)
			r14 = fma(r15, r37, r5)
			r5 = (0.0 - r36)
			r15 = fma(r30, r5, r30)
			r30 = fma(r17, r37, r35)
			r17 = (r3 >= 0.40999999642372131)
			r35 = (r17 and 1.0 or 0.0)
			r17 = fma(r16, r37, r34)
			r34 = (r3 >= 1)
			r3 = (r34 and 1.0 or 0.0)
			r34 = fma(r19, r15, r14)
			r19 = fma(r22, r15, r30)
			r22 = (0.0 - r35)
			r30 = fma(r36, r22, r36)
			r36 = fma(r21, r15, r17)
			r21 = (r11 * r9)
			r17 = (0.0 - r38)
			r15 = fma(r35, r17, r35)
			r17 = (0.0 - r3)
			r35 = fma(r38, r17, r38)
			r17 = fma(r2, r30, r34)
			r34 = fma(r24, r30, r19)
			r24 = (r20 * r29)
			r19 = (r18 * r6)
			r2 = (r29 * r32)
			r29 = (r6 * r33)
			r6 = (r9 * r31)
			r9 = fma(r23, r30, r36)
			r30 = fma(r24, (-2.0), r20)
			r20 = fma(r19, (-2.0), r18)
			r18 = fma(r2, (-2.0), r32)
			r32 = A.ScaleAttr[2]
			r2 = fma(r29, (-2.0), r33)
			r33 = (r12 + (-0.5))
			r12 = (r8 + (-0.5))
			r8 = fma(r6, (-2.0), r31)
			r6 = A.ScaleAttr[3]
			r31 = fma(r7, r15, r17)
			r17 = (r4 + (-0.5))
			r4 = fma(r25, r15, r9)
			r9 = fma(r33, 6.2831854820251465, r18)
			r33 = fma(r12, 0, r2)
			r2 = fma(r26, r15, r34)
			r15 = fma(r10, r35, r31)
			r10 = fma(r21, (-2.0), r11)
			r11 = fma(r17, 0, r8)
			r8 = fma(r30, r1, r9)
			r9 = fma(r20, r1, r33)
			r33 = fma(r27, r35, r4)
			r27 = fma(r28, r35, r2)
			r2 = A.ScaleAttr[4]
			r35 = fma(r3, 1.7000000476837158, r15)
			r15 = fma(r10, r1, r11)
			r11 = fma(r3, 1.7000000476837158, r33)
			r33 = cos(r8)
			r10 = sin(r8)
			r8 = fma(r3, 1.7000000476837158, r27)
			r27 = cos(r9)
			r3 = sin(r9)
			r9 = (r13 * r35)
			r13 = (r11 * r32)
			K[23] = sin(r15)
			r32 = (r8 * r6)
			r6 = A.LocalVecAttr[1]
			r8 = A.LocalVecAttr[2]
			r11 = A.LocalVecAttr[3]
			r35 = (r1 + D[2][4])
			K[22] = (r9 * D[3][2])
			r9 = A.LocalPosAttr[1]
			r1 = A.LocalPosAttr[2]
			r28 = A.LocalPosAttr[3]
			K[8] = (r13 * D[3][3])
			r13 = cos(r15)
			r15 = (r27 * r10)
			r4 = (r10 * r3)
			r20 = (r33 * r3)
			r30 = (r33 * r27)
			K[28] = (r32 * D[3][4])
			r32 = (0.0 - r20)
			K[18] = fma(K[23], r15, r32)
			K[19] = (r27 * r13)
			K[15] = fma(K[23], r4, r30)
			r27 = (r35 * (-0.074000599547213899))
			r32 = exp2(r27)
			r27 = fma(r32, (-19.495720694526682), 19.495720694526682)
			r32 = (0.0 - r27)
			r27 = (r35 + r32)
			r32 = (r27 * 19.999995231629555)
			r27 = (r32 * 0)
			r32 = (r27 * 0)
			r17 = (r27 * (-1))
			r21 = (r27 * 0)
			r27 = (r35 * (-0.074000599547213899))
			r35 = exp2(r27)
			r27 = fma(r35, (-19.999995231629555), 19.999995231629555)
			r35 = fma(r27, r6, r32)
			K[7] = (r3 * r13)
			K[10] = (r10 * r13)
			K[11] = fma(K[23], r30, r4)
			r4 = fma(r27, r8, r17)
			r8 = fma(r35, r2, r9)
			r9 = (0.0 - r15)
			K[29] = fma(K[23], r20, r9)
			r20 = fma(r27, r11, r21)
			r21 = fma(r4, r2, r1)
			K[17] = (r33 * r13)
			r33 = (r8 * D[4][1])
			r13 = (r8 * D[6][1])
			r4 = (r8 * D[5][1])
			r8 = fma(r20, r2, r28)
			r28 = fma(r21, D[4][2], r33)
			r33 = fma(r21, D[5][2], r4)
			r4 = fma(r8, D[4][3], r28)
			r28 = fma(r8, D[5][3], r33)
			K[24] = (r4 + D[4][4])
			r4 = fma(r21, D[6][2], r13)
			K[14] = (r28 + D[5][4])
			r28 = fma(r8, D[6][3], r4)
			K[21] = (r28 + D[6][4])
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
			r5 = (K[22] * r6)
			r6 = (K[8] * r8)
			r8 = (r6 * K[18])
			r9 = fma(r5, K[15], r8)
			r8 = (r6 * K[19])
			r10 = (K[28] * r7)
			r7 = fma(r5, K[7], r8)
			r8 = fma(K[10], r10, r9)
			r9 = (r6 * K[11])
			r11 = (0.0 * r6)
			r6 = (0.0 - r10)
			r12 = fma(K[23], r6, r7)
			r6 = (0.0 + r8)
			r8 = fma(r5, K[29], r9)
			r9 = (0.0 + r12)
			r12 = fma(0.0, r5, r11)
			r11 = (r6 * K[30])
			r5 = fma(K[17], r10, r8)
			r8 = (r6 * K[27])
			r7 = fma(0.0, r10, r12)
			r10 = fma(r9, K[9], r11)
			r11 = (0.0 + r5)
			r5 = (r6 * K[25])
			r6 = fma(r9, K[20], r8)
			r8 = (r7 + 1.0)
			r7 = fma(r11, K[13], r10)
			r10 = fma(r9, K[12], r5)
			r9 = fma(r11, K[26], r6)
			r6 = fma(K[24], r8, r7)
			r7 = fma(r11, K[16], r10)
			r11 = fma(K[14], r8, r9)
			r9 = (r6 * W[11][1])
			r10 = (r6 * W[9][1])
			r5 = (r6 * W[10][1])
			r12 = (r6 * W[8][1])
			r6 = fma(r11, W[11][2], r9)
			r9 = fma(r11, W[9][2], r10)
			r10 = fma(r11, W[10][2], r5)
			r5 = fma(K[21], r8, r7)
			r7 = fma(r11, W[8][2], r12)
			r12 = fma(r5, W[11][3], r6)
			r6 = fma(r5, W[9][3], r9)
			r9 = fma(r5, W[10][3], r10)
			r10 = fma(r5, W[8][3], r7)
			r7 = (r12 + W[11][4])
			r12 = (r6 + W[9][4])
			r6 = (r9 + W[10][4])
			r9 = (r10 + W[8][4])
			r4 = r9
			r3 = r12
			r1 = r6
			r2 = r7
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

