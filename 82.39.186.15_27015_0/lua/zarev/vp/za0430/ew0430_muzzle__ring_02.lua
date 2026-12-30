-- oink.industries
-- lua source: lua/zarev/vp/za0430/ew0430_muzzle__ring_02.lua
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
			r13 = (r5 > 0.0)
			r14 = r5
			r5 = r9
			if r11 then
				r9 = rsq(r2)
				r2 = r9
			else
				r2 = 0
			end
			r9 = r2
			if (not r11) then
				r9 = 0
			end
			K[9] = r9
			if r12 then
				r2 = rsq(r6)
				r14 = r2
			end
			r2 = r14
			if (not r12) then
				r2 = 0
			end
			K[12] = r2
			if r13 then
				r14 = rsq(r10)
				r5 = r14
			end
			r14 = r5
			if r11 then
				r5 = (r9 * D[8][1])
				K[30] = r5
			else
				K[30] = 0
			end
			if r11 then
				r5 = (r9 * D[9][1])
				K[13] = r5
			else
				K[13] = 0
			end
			if r12 then
				r5 = (r2 * D[8][2])
				r10 = r5
			else
				r10 = 0
			end
			K[10] = r10
			if r12 then
				r10 = (r2 * D[9][2])
				r5 = r10
			else
				r5 = 0
			end
			r10 = (r8 + r7)
			K[26] = r5
			if r11 then
				r11 = (r9 * D[10][1])
				K[9] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[12] = r11
			end
			if (not r12) then
				K[26] = 0
			end
			if (not r12) then
				K[10] = 0
			end
			if (not r13) then
				r14 = 0
			end
			K[17] = r14
			if r13 then
				r12 = (r14 * D[8][3])
				K[27] = r12
			else
				K[27] = 0
			end
			if r13 then
				r12 = (r14 * D[9][3])
				K[25] = r12
			else
				K[25] = 0
			end
			if r13 then
				r13 = (r14 * D[10][3])
				K[17] = r13
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[2]
			r14 = A.RandomAttr[3]
			r12 = (r4 + r13)
			r11 = (r13 + r14)
			r2 = (r4 + r14)
			r9 = fma(r12, 0.5, (-0.5))
			r12 = (r4 * 2.0)
			r5 = floor(r12)
			r12 = fma(r11, 0.5, (-0.5))
			r11 = fma(r2, 0.5, (-0.5))
			r2 = (r3 + (-0.17000000178813934))
			r7 = (r5 > 0.0)
			r8 = (r7 and 1.0 or 0.0)
			r7 = fma(1.8124996332917622, r2, 2.4500000476837158)
			r6 = (r5 < 0.0)
			r5 = (r6 and 1.0 or 0.0)
			r6 = fma(1.8124996332917622, r2, 2.4500000476837158)
			r15 = fma(1.8124996332917622, r2, 2.4500000476837158)
			r2 = (r13 * 2.0)
			r16 = (r3 + (-0.61000001430511475))
			r17 = floor(r2)
			r2 = (0.0 - r5)
			r5 = (r2 + r8)
			r2 = (r14 * 2.0)
			r8 = (r3 + 0)
			r18 = floor(r2)
			r2 = (r3 + (-0.070000000298023224))
			r19 = fma(0.35897464112653399, r16, 2.8599998950958252)
			r20 = fma(0.35897464112653399, r16, 2.8599998950958252)
			r21 = fma(0.35897464112653399, r16, 2.8599998950958252)
			r16 = fma(r8, 12.28571443776695, 1)
			r22 = fma(r8, 12.28571443776695, 1)
			r23 = fma(r8, 12.28571443776695, 1)
			r8 = (r3 + (-0.33000001311302185))
			r24 = fma(5.9000002458691556, r2, 1.8600000143051147)
			r25 = fma(5.9000002458691556, r2, 1.8600000143051147)
			r26 = fma(5.9000002458691556, r2, 1.8600000143051147)
			r2 = (r17 < 0.0)
			r27 = (r2 and 1.0 or 0.0)
			r2 = (r17 > 0.0)
			r17 = (r2 and 1.0 or 0.0)
			r2 = (r3 >= 0)
			r28 = (r2 and 1.0 or 0.0)
			r2 = fma(r8, 0.42857101802923414, 2.7400000095367432)
			r29 = (r3 >= 0.070000000298023224)
			r30 = (r29 and 1.0 or 0.0)
			r29 = fma(r8, 0.42857101802923414, 2.7400000095367432)
			r31 = fma(r8, 0.42857101802923414, 2.7400000095367432)
			r8 = (r18 < 0.0)
			r32 = (r8 and 1.0 or 0.0)
			r8 = (0.0 - r27)
			r27 = (r8 + r17)
			r8 = (r18 > 0.0)
			r18 = (r8 and 1.0 or 0.0)
			r8 = fma(r28, (-1), 1)
			r17 = fma(r28, (-1), 1)
			r33 = fma(r28, (-1), 1)
			r34 = (r9 * 0)
			r9 = (r12 * 0)
			r12 = (0.0 - r30)
			r35 = fma(r28, r12, r28)
			r12 = (r11 * 0)
			r11 = (0.0 - r32)
			r32 = (r11 + r18)
			r11 = fma(r34, 2.0, 0)
			r34 = fma(r9, 2.0, 0)
			r9 = fma(r12, 2.0, 0)
			r12 = fma(r16, r35, r8)
			r16 = A.InitRotateAttr[1]
			r8 = A.InitRotateAttr[2]
			r18 = A.InitRotateAttr[3]
			r28 = (r3 >= 0.17000000178813934)
			r36 = (r28 and 1.0 or 0.0)
			r28 = fma(r22, r35, r17)
			r22 = fma(r23, r35, r33)
			r23 = (r27 * 0)
			r27 = (r5 * 0)
			r5 = (0.0 - r36)
			r35 = fma(r30, r5, r30)
			r30 = (r3 >= 0.33000001311302185)
			r5 = (r30 and 1.0 or 0.0)
			r30 = (r11 * r23)
			r33 = (r32 * 0)
			r32 = fma(r24, r35, r12)
			r24 = fma(r25, r35, r28)
			r25 = (0.0 - r5)
			r28 = fma(r36, r25, r36)
			r25 = fma(r26, r35, r22)
			r22 = fma(r30, (-2.0), r11)
			r11 = A.ScaleAttr[3]
			r30 = (r1 + D[2][4])
			r35 = (r34 * r33)
			r26 = (r9 * r27)
			r36 = fma(r7, r28, r32)
			r7 = A.ScaleAttr[2]
			r32 = fma(r6, r28, r24)
			r24 = fma(r15, r28, r25)
			r15 = A.LocalVecAttr[1]
			r28 = A.LocalVecAttr[2]
			r25 = A.LocalVecAttr[3]
			r6 = (r3 >= 0.61000001430511475)
			r12 = (r6 and 1.0 or 0.0)
			r6 = (r33 * r8)
			r33 = (r30 * r30)
			r17 = fma(r35, (-2.0), r34)
			r34 = (r23 * r16)
			r23 = (r27 * r18)
			r27 = (0.0 - r12)
			r35 = fma(r5, r27, r5)
			r27 = fma(r26, (-2.0), r9)
			r9 = (r33 * 0)
			r33 = fma(r6, (-2.0), r8)
			r6 = (r3 >= 1)
			r3 = (r6 and 1.0 or 0.0)
			r6 = fma(r34, (-2.0), r16)
			r34 = fma(r2, r35, r36)
			r36 = fma(r29, r35, r32)
			r29 = fma(r31, r35, r24)
			r35 = (r9 * 0.5)
			r31 = (r35 * (-1))
			r35 = (r9 * 0.5)
			r24 = (r35 * 0)
			r35 = fma(r23, (-2.0), r18)
			r23 = (r4 + (-0.5))
			r4 = (0.0 - r3)
			r18 = fma(r12, r4, r12)
			r12 = (r14 + (-0.5))
			r14 = (r13 + (-0.5))
			r13 = (r9 * 0.5)
			r9 = (r13 * 0)
			r13 = fma(r19, r18, r34)
			r19 = fma(r12, 0, r35)
			r35 = fma(r23, 0, r6)
			r6 = A.ScaleAttr[4]
			r23 = fma(r14, 0, r33)
			r33 = A.LocalPosAttr[1]
			r14 = A.LocalPosAttr[2]
			r12 = A.LocalPosAttr[3]
			r34 = fma(r20, r18, r36)
			r20 = fma(r21, r18, r29)
			r18 = fma(r3, 3, r13)
			r13 = fma(r22, r1, r35)
			r22 = fma(r27, r1, r19)
			r27 = fma(r17, r1, r23)
			r23 = fma(r3, 3, r34)
			r34 = fma(r3, 3, r20)
			r20 = (r10 * r18)
			r18 = fma(r30, r15, r9)
			r9 = cos(r13)
			r15 = sin(r13)
			r13 = (r23 * r7)
			r7 = cos(r22)
			r23 = (r34 * r11)
			r11 = cos(r27)
			K[19] = (r20 * D[3][2])
			r20 = sin(r27)
			r27 = fma(r30, r25, r24)
			r25 = sin(r22)
			K[21] = (r13 * D[3][3])
			r13 = fma(r30, r28, r31)
			K[20] = (r23 * D[3][4])
			r23 = fma(r18, r6, r33)
			K[23] = (r7 * r9)
			K[22] = (r7 * r15)
			r33 = fma(r13, r6, r14)
			r13 = (r9 * r11)
			r14 = (r15 * r20)
			r18 = (r15 * r11)
			K[28] = (r7 * r11)
			K[7] = (0.0 - r25)
			r11 = (r9 * r20)
			K[11] = fma(r25, r13, r14)
			K[8] = (r7 * r20)
			r20 = (0.0 - r11)
			K[29] = fma(r25, r18, r20)
			r20 = (0.0 - r18)
			K[14] = fma(r25, r11, r20)
			K[18] = fma(r25, r14, r13)
			r13 = fma(r27, r6, r12)
			r6 = (r23 * D[4][1])
			r27 = (r23 * D[6][1])
			r12 = (r23 * D[5][1])
			r23 = fma(r33, D[4][2], r6)
			r6 = fma(r33, D[6][2], r27)
			r27 = fma(r33, D[5][2], r12)
			r33 = fma(r13, D[4][3], r23)
			r23 = fma(r13, D[6][3], r6)
			K[24] = (r33 + D[4][4])
			r33 = fma(r13, D[5][3], r27)
			K[16] = (r23 + D[6][4])
			K[15] = (r33 + D[5][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r6 = (K[19] * r8)
			r8 = (K[21] * r5)
			r5 = (r8 * K[7])
			r9 = (r8 * K[23])
			r10 = (K[20] * r7)
			r7 = fma(r6, K[28], r5)
			r5 = (r8 * K[22])
			r11 = fma(r6, K[11], r9)
			r9 = (0.0 * r8)
			r8 = fma(r10, K[8], r7)
			r7 = fma(r6, K[29], r5)
			r5 = fma(0.0, r6, r9)
			r6 = fma(K[14], r10, r11)
			r11 = (0.0 + r8)
			r8 = fma(K[18], r10, r7)
			r7 = (0.0 + r6)
			r6 = (r11 * K[30])
			r9 = (0.0 + r8)
			r8 = fma(0.0, r10, r5)
			r10 = fma(r7, K[10], r6)
			r6 = (r11 * K[13])
			r5 = (r11 * K[9])
			r11 = fma(r9, K[27], r10)
			r10 = fma(r7, K[26], r6)
			r6 = (r8 + 1.0)
			r8 = fma(r7, K[12], r5)
			r7 = fma(r9, K[25], r10)
			r10 = fma(K[24], r6, r11)
			r11 = fma(r9, K[17], r8)
			r9 = fma(K[15], r6, r7)
			r7 = (r10 * W[0][1])
			r8 = fma(K[16], r6, r11)
			r6 = (r10 * W[1][1])
			r11 = (r10 * W[2][1])
			r5 = fma(r9, W[0][2], r7)
			r7 = (r10 * W[9][1])
			r12 = (r10 * W[8][1])
			r13 = fma(r9, W[1][2], r6)
			r6 = fma(r9, W[2][2], r11)
			r11 = fma(r8, W[0][3], r5)
			r5 = (r10 * W[3][1])
			r14 = fma(r9, W[8][2], r12)
			r12 = fma(r8, W[1][3], r13)
			r13 = fma(r8, W[2][3], r6)
			r6 = (r11 + W[0][4])
			r11 = fma(r9, W[3][2], r5)
			r5 = fma(r8, W[8][3], r14)
			r14 = (r12 + W[1][4])
			r12 = (r13 + W[2][4])
			r13 = (r6 * W[7][1])
			r15 = fma(r8, W[3][3], r11)
			r11 = (r6 * W[6][1])
			r6 = (r12 + 0.20000000298023224)
			r12 = fma(r14, W[7][2], r13)
			r13 = (r5 + W[8][4])
			r5 = (r15 + W[3][4])
			r15 = fma(r14, W[6][2], r11)
			r11 = fma(r6, W[7][3], r12)
			r12 = (r10 * W[11][1])
			r10 = fma(r6, W[6][3], r15)
			r15 = fma(r9, W[9][2], r7)
			r7 = fma(r5, W[7][4], r11)
			r11 = fma(r9, W[11][2], r12)
			r12 = (1.0 / r7)
			r7 = fma(r5, W[6][4], r10)
			r5 = fma(r8, W[9][3], r15)
			r15 = fma(r8, W[11][3], r11)
			r8 = (r5 + W[9][4])
			r5 = (r15 + W[11][4])
			r15 = (r7 * r12)
			r7 = (r15 * r5)
			r3 = r13
			r2 = r8
			r1 = r7
			r4 = r5
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

