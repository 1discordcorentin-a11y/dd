-- oink.industries
-- lua source: lua/zarev/vp/za0420/cmn_muzzle_tp14_00__ring.lua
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
			r5 = D[10][3]
			if r11 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = r2
			if (not r11) then
				r13 = 0
			end
			K[9] = r13
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r11) then
				r5 = 0
			end
			K[30] = r5
			if (not r12) then
				r2 = 0
			end
			K[13] = r2
			if r9 then
				r5 = rsq(r10)
				r10 = r5
			else
				r10 = 0
			end
			r5 = r10
			if r11 then
				r10 = (r13 * D[8][1])
				K[30] = r10
			end
			if r11 then
				r10 = (r13 * D[9][1])
				K[19] = r10
			else
				K[19] = 0
			end
			if r12 then
				r10 = (r2 * D[8][2])
				r6 = r10
			else
				r6 = 0
			end
			K[10] = r6
			if r12 then
				r6 = (r2 * D[9][2])
				r10 = r6
			else
				r10 = 0
			end
			r6 = (r8 + r7)
			K[25] = r10
			if r11 then
				r11 = (r13 * D[10][1])
				K[9] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[13] = r11
			end
			if (not r12) then
				K[25] = 0
			end
			if (not r12) then
				K[10] = 0
			end
			if (not r9) then
				r5 = 0
			end
			K[17] = r5
			if r9 then
				r12 = (r5 * D[8][3])
				K[15] = r12
			else
				K[15] = 0
			end
			if r9 then
				r12 = (r5 * D[9][3])
				K[7] = r12
			else
				K[7] = 0
			end
			if r9 then
				r9 = (r5 * D[10][3])
				K[17] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[3]
			r5 = A.RandomAttr[2]
			r12 = (r4 * 2.0)
			r11 = floor(r12)
			r12 = (r3 + 0)
			r2 = (r11 < 0.0)
			r13 = (r2 and 1.0 or 0.0)
			r2 = (r11 > 0.0)
			r11 = (r2 and 1.0 or 0.0)
			r2 = (r9 * 2.0)
			r10 = floor(r2)
			r2 = (r5 * 2.0)
			r7 = floor(r2)
			r2 = fma(r12, 12.28571443776695, 1)
			r8 = fma(r12, 12.28571443776695, 1)
			r14 = fma(r12, 12.28571443776695, 1)
			r12 = (r3 + (-0.33000001311302185))
			r15 = (r3 + (-0.070000000298023224))
			r16 = (r10 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = (r10 > 0.0)
			r10 = (r16 and 1.0 or 0.0)
			r16 = (r7 < 0.0)
			r18 = (r16 and 1.0 or 0.0)
			r16 = fma(r12, 0.42857101802923414, 2.7400000095367432)
			r19 = (r7 > 0.0)
			r7 = (r19 and 1.0 or 0.0)
			r19 = fma(r12, 0.42857101802923414, 2.7400000095367432)
			r20 = fma(r12, 0.42857101802923414, 2.7400000095367432)
			r12 = (0.0 - r17)
			r17 = (r12 + r10)
			r10 = (0.0 - r18)
			r18 = (r10 + r7)
			r7 = (r4 + r5)
			r10 = (0.0 - r13)
			r13 = (r10 + r11)
			r10 = fma(5.9000002458691556, r15, 1.8600000143051147)
			r11 = fma(5.9000002458691556, r15, 1.8600000143051147)
			r12 = fma(5.9000002458691556, r15, 1.8600000143051147)
			r15 = (r3 + (-0.17000000178813934))
			r21 = (r3 + (-0.61000001430511475))
			r22 = (r5 + r9)
			r23 = (r4 + r9)
			r24 = fma(r7, 0.5, (-0.5))
			r7 = (r3 >= 0.070000000298023224)
			r25 = (r7 and 1.0 or 0.0)
			r7 = fma(1.8124996332917622, r15, 2.4500000476837158)
			r26 = fma(1.8124996332917622, r15, 2.4500000476837158)
			r27 = fma(1.8124996332917622, r15, 2.4500000476837158)
			r15 = fma(0.35897464112653399, r21, 2.8599998950958252)
			r28 = fma(0.35897464112653399, r21, 2.8599998950958252)
			r29 = fma(0.35897464112653399, r21, 2.8599998950958252)
			r21 = fma(r22, 0.5, (-0.5))
			r22 = fma(r23, 0.5, (-0.5))
			r23 = (r3 >= 0)
			r30 = (r23 and 1.0 or 0.0)
			r23 = (r24 * 0)
			r24 = (r21 * 0)
			r21 = (r22 * 0)
			r22 = fma(r30, (-1), 1)
			r31 = (0.0 - r25)
			r32 = fma(r30, r31, r30)
			r31 = fma(r23, 2.0, 0)
			r23 = fma(r24, 2.0, 0)
			r24 = (r3 >= 0.17000000178813934)
			r33 = (r24 and 1.0 or 0.0)
			r24 = fma(r30, (-1), 1)
			r34 = fma(r30, (-1), 1)
			r30 = fma(r21, 2.0, 0)
			r21 = fma(r2, r32, r22)
			r2 = A.InitRotateAttr[1]
			r22 = A.InitRotateAttr[2]
			r35 = A.InitRotateAttr[3]
			r36 = (r18 * 0)
			r18 = (0.0 - r33)
			r37 = fma(r25, r18, r25)
			r25 = fma(r8, r32, r24)
			r24 = (r3 >= 0.33000001311302185)
			r8 = (r24 and 1.0 or 0.0)
			r24 = fma(r14, r32, r34)
			r32 = (r17 * 0)
			r17 = fma(r11, r37, r25)
			r11 = (0.0 - r8)
			r25 = fma(r33, r11, r33)
			r11 = fma(r12, r37, r24)
			r12 = (r31 * r36)
			r24 = (r13 * 0)
			r13 = fma(r10, r37, r21)
			r21 = (r9 + (-0.5))
			r9 = fma(r26, r25, r17)
			r26 = fma(r27, r25, r11)
			r27 = (r3 >= 0.61000001430511475)
			r11 = (r27 and 1.0 or 0.0)
			r27 = fma(r12, (-2.0), r31)
			r31 = (r30 * r24)
			r12 = fma(r7, r25, r13)
			r13 = (r23 * r32)
			r7 = (r24 * r35)
			r24 = (0.0 - r11)
			r25 = fma(r8, r24, r8)
			r24 = (r32 * r22)
			r32 = (r36 * r2)
			r36 = fma(r31, (-2.0), r30)
			r30 = fma(r13, (-2.0), r23)
			r23 = fma(r7, (-2.0), r35)
			r7 = fma(r16, r25, r12)
			r12 = A.ScaleAttr[2]
			r16 = fma(r24, (-2.0), r22)
			r22 = (r3 >= 1)
			r3 = (r22 and 1.0 or 0.0)
			r22 = fma(r19, r25, r9)
			r19 = A.ScaleAttr[3]
			r9 = (r5 + (-0.5))
			r5 = (0.0 - r3)
			r24 = fma(r11, r5, r11)
			r5 = fma(r20, r25, r26)
			r26 = fma(r32, (-2.0), r2)
			r2 = (r4 + (-0.5))
			r4 = fma(r9, 0, r16)
			r9 = fma(r28, r24, r22)
			r28 = fma(r29, r24, r5)
			r29 = fma(r21, 0, r23)
			r21 = fma(r2, 0, r26)
			r2 = fma(r15, r24, r7)
			r7 = A.ScaleAttr[4]
			r24 = (r1 + D[2][4])
			r15 = fma(r3, 3, r9)
			r9 = fma(r30, r1, r4)
			r30 = A.LocalVecAttr[1]
			r4 = A.LocalVecAttr[2]
			r26 = A.LocalVecAttr[3]
			r23 = fma(r3, 3, r28)
			r28 = A.LocalPosAttr[1]
			r5 = A.LocalPosAttr[2]
			r22 = A.LocalPosAttr[3]
			r16 = fma(r27, r1, r21)
			r21 = fma(r36, r1, r29)
			r1 = (r24 * r24)
			r29 = (r15 * r12)
			r12 = fma(r3, 3, r2)
			r2 = sin(r9)
			r3 = (r1 * 0)
			r1 = cos(r21)
			r15 = sin(r21)
			K[29] = (r29 * D[3][3])
			r29 = cos(r9)
			r9 = (r6 * r12)
			r12 = cos(r16)
			r6 = sin(r16)
			r16 = (r23 * r19)
			r19 = (r3 * 0.5)
			r23 = (r19 * 0)
			r19 = (r3 * 0.5)
			r21 = (r19 * (-1))
			r19 = (r3 * 0.5)
			r3 = (r19 * 0)
			K[27] = (r9 * D[3][2])
			r9 = fma(r24, r30, r23)
			K[21] = (r16 * D[3][4])
			K[20] = (r1 * r29)
			K[24] = (0.0 - r15)
			r16 = (r12 * r29)
			r23 = (r6 * r2)
			K[28] = (r1 * r12)
			r30 = (r12 * r2)
			r12 = (r6 * r29)
			K[8] = (r1 * r2)
			K[26] = fma(r15, r16, r23)
			K[11] = (r1 * r6)
			r6 = fma(r24, r4, r21)
			r21 = fma(r24, r26, r3)
			r24 = (0.0 - r12)
			K[14] = fma(r15, r30, r24)
			r24 = fma(r9, r7, r28)
			r9 = (0.0 - r30)
			K[16] = fma(r15, r12, r9)
			r12 = fma(r6, r7, r5)
			K[18] = fma(r15, r23, r16)
			r15 = (r24 * D[4][1])
			r16 = (r24 * D[6][1])
			r23 = fma(r21, r7, r22)
			r7 = (r24 * D[5][1])
			r24 = fma(r12, D[4][2], r15)
			r15 = fma(r12, D[5][2], r7)
			r7 = fma(r23, D[4][3], r24)
			r24 = fma(r12, D[6][2], r16)
			r16 = fma(r23, D[5][3], r15)
			K[12] = (r7 + D[4][4])
			r7 = fma(r23, D[6][3], r24)
			K[23] = (r16 + D[5][4])
			K[22] = (r7 + D[6][4])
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[29] * r8)
			r8 = (K[27] * r6)
			r6 = (r5 * K[24])
			r9 = fma(r8, K[20], r6)
			r6 = (K[21] * r7)
			r7 = (r5 * K[28])
			r10 = fma(r8, K[26], r7)
			r7 = fma(K[8], r6, r9)
			r9 = (r5 * K[11])
			r11 = (0.0 * r5)
			r5 = fma(K[14], r6, r10)
			r10 = (0.0 + r7)
			r7 = fma(r8, K[16], r9)
			r9 = (0.0 + r5)
			r5 = (r10 * K[30])
			r12 = fma(0.0, r8, r11)
			r11 = fma(K[18], r6, r7)
			r7 = (r10 * K[19])
			r8 = fma(r9, K[10], r5)
			r5 = fma(0.0, r6, r12)
			r12 = (0.0 + r11)
			r11 = (r10 * K[9])
			r10 = fma(r9, K[25], r7)
			r7 = fma(r12, K[15], r8)
			r8 = (r5 + 1.0)
			r5 = fma(r9, K[13], r11)
			r9 = fma(r12, K[7], r10)
			r10 = fma(K[12], r8, r7)
			r7 = fma(r12, K[17], r5)
			r5 = fma(K[23], r8, r9)
			r9 = (r10 * W[0][1])
			r12 = (r10 * W[9][1])
			r11 = fma(K[22], r8, r7)
			r7 = (r10 * W[1][1])
			r8 = (r10 * W[2][1])
			r6 = fma(r5, W[0][2], r9)
			r9 = fma(r5, W[9][2], r12)
			r12 = fma(r5, W[1][2], r7)
			r7 = fma(r5, W[2][2], r8)
			r8 = (r10 * W[3][1])
			r13 = fma(r11, W[0][3], r6)
			r6 = fma(r11, W[9][3], r9)
			r9 = fma(r11, W[1][3], r12)
			r12 = fma(r11, W[2][3], r7)
			r7 = fma(r5, W[3][2], r8)
			r8 = (r13 + W[0][4])
			r13 = (r6 + W[9][4])
			r6 = (r9 + W[1][4])
			r9 = (r12 + W[2][4])
			r12 = fma(r11, W[3][3], r7)
			r7 = (r8 * W[7][1])
			r14 = (r8 * W[6][1])
			r8 = (r9 + 0.20000000298023224)
			r9 = (r12 + W[3][4])
			r12 = fma(r6, W[7][2], r7)
			r7 = fma(r6, W[6][2], r14)
			r6 = (r10 * W[8][1])
			r14 = fma(r8, W[7][3], r12)
			r12 = (r10 * W[11][1])
			r10 = fma(r8, W[6][3], r7)
			r7 = fma(r5, W[8][2], r6)
			r6 = fma(r9, W[7][4], r14)
			r14 = fma(r5, W[11][2], r12)
			r5 = (1.0 / r6)
			r6 = fma(r9, W[6][4], r10)
			r10 = fma(r11, W[8][3], r7)
			r7 = fma(r11, W[11][3], r14)
			r14 = (r10 + W[8][4])
			r10 = (r7 + W[11][4])
			r7 = (r6 * r5)
			r6 = (r7 * r10)
			r3 = r14
			r4 = r13
			r1 = r6
			r2 = r10
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

