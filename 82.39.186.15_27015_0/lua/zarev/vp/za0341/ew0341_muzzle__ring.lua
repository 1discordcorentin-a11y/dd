-- oink.industries
-- lua source: lua/zarev/vp/za0341/ew0341_muzzle__ring.lua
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
			r6 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = mn(0.0, r4)
			r9 = sqrt(r8)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r7 + (-0.0))
			r7 = clamp(r11, 0.0, 1.0)
			r11 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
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
			K[10] = r5
			if r12 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if r9 then
				r13 = rsq(r10)
				r10 = r13
			else
				r10 = 0
			end
			r13 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[22] = r10
			else
				K[22] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[16] = r10
			else
				K[16] = 0
			end
			if r12 then
				r10 = (r8 * D[8][2])
				r14 = r10
			else
				r14 = 0
			end
			K[11] = r14
			if r12 then
				r14 = (r8 * D[9][2])
				r10 = r14
			else
				r10 = 0
			end
			r14 = (r7 + r6)
			K[26] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[10] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[23] = r2
			if (not r12) then
				K[23] = 0
			end
			if (not r12) then
				K[26] = 0
			end
			if (not r12) then
				K[11] = 0
			end
			if (not r9) then
				r13 = 0
			end
			K[12] = r13
			if r9 then
				r12 = (r13 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[25] = r2
			if r9 then
				r2 = (r13 * D[9][3])
				K[21] = r2
			else
				K[21] = 0
			end
			if r9 then
				r2 = (r13 * D[10][3])
				K[12] = r2
			end
			if (not r9) then
				K[25] = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r13 = (r4 * 2.0)
			r12 = floor(r13)
			r13 = (r3 + 0)
			r11 = (r9 * 2.0)
			r8 = floor(r11)
			r11 = (r2 * 2.0)
			r5 = floor(r11)
			r11 = (r3 + (-0.070000000298023224))
			r10 = (r12 < 0.0)
			r7 = (r10 and 1.0 or 0.0)
			r10 = (r12 > 0.0)
			r12 = (r10 and 1.0 or 0.0)
			r10 = fma(5.9000002458691556, r11, 1.8600000143051147)
			r6 = fma(5.9000002458691556, r11, 1.8600000143051147)
			r15 = fma(5.9000002458691556, r11, 1.8600000143051147)
			r11 = (r8 < 0.0)
			r16 = (r11 and 1.0 or 0.0)
			r11 = (r8 > 0.0)
			r8 = (r11 and 1.0 or 0.0)
			r11 = (r3 + (-0.61000001430511475))
			r17 = (0.0 - r7)
			r7 = (r17 + r12)
			r12 = (r3 + (-0.33000001311302185))
			r17 = fma(r13, 12.28571443776695, 1)
			r18 = (r5 < 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = fma(0.35897464112653399, r11, 2.8599998950958252)
			r20 = (r5 > 0.0)
			r5 = (r20 and 1.0 or 0.0)
			r20 = fma(0.35897464112653399, r11, 2.8599998950958252)
			r21 = fma(0.35897464112653399, r11, 2.8599998950958252)
			r11 = fma(r12, 0.42857101802923414, 2.7400000095367432)
			r22 = fma(r12, 0.42857101802923414, 2.7400000095367432)
			r23 = fma(r12, 0.42857101802923414, 2.7400000095367432)
			r12 = fma(r13, 12.28571443776695, 1)
			r24 = fma(r13, 12.28571443776695, 1)
			r13 = (0.0 - r19)
			r19 = (r13 + r5)
			r13 = (r3 + (-0.17000000178813934))
			r5 = (r4 + r9)
			r25 = (r9 + r2)
			r26 = (r4 + r2)
			r27 = fma(1.8124996332917622, r13, 2.4500000476837158)
			r28 = fma(1.8124996332917622, r13, 2.4500000476837158)
			r29 = fma(1.8124996332917622, r13, 2.4500000476837158)
			r13 = fma(r5, 0.5, (-0.5))
			r5 = (0.0 - r16)
			r16 = (r5 + r8)
			r5 = (r3 >= 0)
			r8 = (r5 and 1.0 or 0.0)
			r5 = fma(r25, 0.5, (-0.5))
			r25 = fma(r26, 0.5, (-0.5))
			r26 = (r3 >= 0.070000000298023224)
			r30 = (r26 and 1.0 or 0.0)
			r26 = (r13 * 0)
			r13 = fma(r8, (-1), 1)
			r31 = (r5 * 0)
			r5 = fma(r8, (-1), 1)
			r32 = (r25 * 0)
			r25 = (0.0 - r30)
			r33 = fma(r8, r25, r8)
			r25 = fma(r26, 2.0, 0)
			r26 = fma(r31, 2.0, 0)
			r31 = (r3 >= 0.17000000178813934)
			r34 = (r31 and 1.0 or 0.0)
			r31 = fma(r8, (-1), 1)
			r8 = fma(r32, 2.0, 0)
			r32 = fma(r17, r33, r5)
			r5 = A.InitRotateAttr[1]
			r17 = A.InitRotateAttr[2]
			r35 = A.InitRotateAttr[3]
			r36 = (r7 * 0)
			r7 = (r19 * 0)
			r19 = (0.0 - r34)
			r37 = fma(r30, r19, r30)
			r30 = fma(r12, r33, r31)
			r12 = (r3 >= 0.33000001311302185)
			r31 = (r12 and 1.0 or 0.0)
			r12 = fma(r24, r33, r13)
			r24 = (r16 * 0)
			r16 = fma(r10, r37, r32)
			r32 = fma(r6, r37, r30)
			r6 = (0.0 - r31)
			r30 = fma(r34, r6, r34)
			r34 = fma(r15, r37, r12)
			r15 = (r25 * r24)
			r12 = fma(r28, r30, r32)
			r28 = (r3 >= 0.61000001430511475)
			r32 = (r28 and 1.0 or 0.0)
			r28 = fma(r29, r30, r34)
			r29 = fma(r15, (-2.0), r25)
			r15 = (r8 * r36)
			r25 = fma(r27, r30, r16)
			r27 = (r26 * r7)
			r30 = (r24 * r5)
			r24 = (0.0 - r32)
			r16 = fma(r31, r24, r31)
			r31 = (r36 * r35)
			r36 = (r7 * r17)
			r7 = fma(r15, (-2.0), r8)
			r8 = fma(r27, (-2.0), r26)
			r27 = fma(r30, (-2.0), r5)
			r30 = fma(r22, r16, r12)
			r22 = A.ScaleAttr[2]
			r12 = (r3 >= 1)
			r3 = (r12 and 1.0 or 0.0)
			r12 = fma(r31, (-2.0), r35)
			r31 = fma(r36, (-2.0), r17)
			r36 = fma(r11, r16, r25)
			r11 = (r4 + (-0.5))
			r4 = (0.0 - r3)
			r25 = fma(r32, r4, r32)
			r4 = (r2 + (-0.5))
			r2 = (r9 + (-0.5))
			r9 = fma(r23, r16, r28)
			r23 = fma(r11, 0, r27)
			r27 = fma(r20, r25, r30)
			r20 = fma(r4, 0, r12)
			r4 = fma(r2, 0, r31)
			r2 = fma(r18, r25, r36)
			r36 = A.ScaleAttr[3]
			r18 = fma(r21, r25, r9)
			r21 = A.ScaleAttr[4]
			r25 = fma(r3, 3, r27)
			r27 = fma(r29, r1, r23)
			r23 = A.LocalVecAttr[1]
			r29 = A.LocalVecAttr[2]
			r9 = A.LocalVecAttr[3]
			r31 = (r1 + D[2][4])
			r12 = fma(r7, r1, r20)
			r7 = fma(r8, r1, r4)
			r4 = fma(r3, 3, r2)
			r2 = fma(r3, 3, r18)
			r18 = (r25 * r22)
			r25 = A.LocalPosAttr[1]
			r22 = A.LocalPosAttr[2]
			r3 = A.LocalPosAttr[3]
			r1 = cos(r12)
			K[18] = (r18 * D[3][3])
			r18 = cos(r7)
			r8 = sin(r12)
			r12 = (r14 * r4)
			r14 = sin(r7)
			r7 = (r2 * r36)
			r36 = cos(r27)
			r2 = sin(r27)
			K[15] = (r12 * D[3][2])
			r12 = ((-0.043943305035189187) * r31)
			r27 = exp2(r12)
			r12 = fma((-32.830826421560914), r27, 32.830826421560914)
			r27 = (0.0 - r12)
			r12 = (r27 + r31)
			r27 = (r12 * 33.33336512250753)
			r12 = (r27 * 0)
			r27 = (r12 * 0)
			r4 = (r12 * (-1))
			r20 = (r12 * 0)
			r12 = ((-0.043943305035189187) * r31)
			r31 = exp2(r12)
			r12 = fma(r31, (-33.33336512250753), 33.33336512250753)
			r31 = fma(r12, r23, r27)
			K[27] = (r7 * D[3][4])
			K[17] = (r1 * r18)
			K[24] = (0.0 - r8)
			r7 = (r36 * r18)
			r23 = (r2 * r14)
			K[28] = (r1 * r36)
			r27 = fma(r12, r29, r4)
			r29 = (r36 * r14)
			K[7] = fma(r8, r7, r23)
			r36 = (r2 * r18)
			K[8] = (r1 * r14)
			K[9] = (r1 * r2)
			r1 = fma(r31, r21, r25)
			r31 = fma(r27, r21, r22)
			r27 = (0.0 - r36)
			K[30] = fma(r8, r29, r27)
			r27 = (0.0 - r29)
			K[29] = fma(r8, r36, r27)
			r36 = fma(r12, r9, r20)
			K[14] = fma(r8, r23, r7)
			r23 = (r1 * D[4][1])
			r7 = (r1 * D[6][1])
			r8 = fma(r36, r21, r3)
			r21 = (r1 * D[5][1])
			r1 = fma(r31, D[4][2], r23)
			r23 = fma(r31, D[5][2], r21)
			r21 = fma(r8, D[4][3], r1)
			r1 = fma(r31, D[6][2], r7)
			r31 = fma(r8, D[5][3], r23)
			K[20] = (r21 + D[4][4])
			r21 = fma(r8, D[6][3], r1)
			K[19] = (r31 + D[5][4])
			K[13] = (r21 + D[6][4])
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
			r8 = fma(0.5, (-0.10000000149011612), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[18] * r8)
			r8 = (K[15] * r6)
			r6 = (r5 * K[24])
			r9 = fma(r8, K[17], r6)
			r6 = (K[27] * r7)
			r7 = (r5 * K[28])
			r10 = fma(r8, K[7], r7)
			r7 = fma(K[8], r6, r9)
			r9 = (r5 * K[9])
			r11 = fma(K[30], r6, r10)
			r10 = (0.0 + r7)
			r7 = (0.0 * r5)
			r5 = fma(r8, K[29], r9)
			r9 = (0.0 + r11)
			r11 = (r10 * K[22])
			r12 = fma(0.0, r8, r7)
			r7 = fma(K[14], r6, r5)
			r5 = fma(r9, K[11], r11)
			r11 = (r10 * K[16])
			r8 = fma(0.0, r6, r12)
			r12 = (0.0 + r7)
			r7 = (r10 * K[10])
			r10 = fma(r9, K[26], r11)
			r11 = fma(r12, K[25], r5)
			r5 = (r8 + 1.0)
			r8 = fma(r9, K[23], r7)
			r9 = fma(r12, K[21], r10)
			r10 = fma(K[20], r5, r11)
			r11 = fma(r12, K[12], r8)
			r12 = fma(K[19], r5, r9)
			r9 = (r10 * W[0][1])
			r8 = (r10 * W[1][1])
			r7 = fma(K[13], r5, r11)
			r11 = (r10 * W[2][1])
			r5 = (r10 * W[9][1])
			r6 = fma(r12, W[0][2], r9)
			r9 = fma(r12, W[1][2], r8)
			r8 = (r10 * W[3][1])
			r13 = fma(r12, W[2][2], r11)
			r11 = fma(r7, W[0][3], r6)
			r6 = fma(r7, W[1][3], r9)
			r9 = fma(r12, W[3][2], r8)
			r8 = fma(r7, W[2][3], r13)
			r13 = (r11 + W[0][4])
			r11 = (r6 + W[1][4])
			r6 = fma(r7, W[3][3], r9)
			r9 = (r8 + W[2][4])
			r8 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r6 + W[3][4])
			r6 = (r9 + 0.20000000298023224)
			r9 = fma(r11, W[7][2], r8)
			r8 = fma(r11, W[6][2], r14)
			r11 = (r10 * W[11][1])
			r14 = (r10 * W[8][1])
			r10 = fma(r6, W[7][3], r9)
			r9 = fma(r6, W[6][3], r8)
			r6 = fma(r12, W[11][2], r11)
			r11 = fma(r12, W[9][2], r5)
			r5 = fma(r12, W[8][2], r14)
			r12 = fma(r13, W[7][4], r10)
			r10 = fma(r13, W[6][4], r9)
			r9 = (1.0 / r12)
			r12 = fma(r7, W[11][3], r6)
			r6 = fma(r7, W[9][3], r11)
			r11 = fma(r7, W[8][3], r5)
			r5 = (r12 + W[11][4])
			r12 = (r6 + W[9][4])
			r6 = (r11 + W[8][4])
			r11 = (r10 * r9)
			r9 = (r11 * r5)
			r3 = r6
			r4 = r12
			r1 = r9
			r2 = r5
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

