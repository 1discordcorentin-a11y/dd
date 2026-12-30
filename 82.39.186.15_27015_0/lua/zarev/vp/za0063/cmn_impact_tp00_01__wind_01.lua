-- oink.industries
-- lua source: lua/zarev/vp/za0063/cmn_impact_tp00_01__wind_01.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31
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
			r4 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = A.RandomAttr[1]
			r7 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r4)
			r8 = sqrt(r5)
			r9 = sqrt(r7)
			r10 = (r2 > 0.0)
			r2 = A.ScaleAttr[1]
			r11 = (r8 > 0.0)
			r8 = (r9 > 0.0)
			r9 = mn(0.0, r6)
			r12 = D[10][3]
			if r10 then
				r13 = rsq(r4)
				r4 = r13
			else
				r4 = 0
			end
			r13 = r4
			if (not r10) then
				r13 = 0
			end
			K[21] = r13
			if r11 then
				r4 = rsq(r5)
				r5 = r4
			else
				r5 = 0
			end
			r4 = r5
			if r8 then
				r5 = rsq(r7)
				r12 = r5
			end
			r5 = r12
			r12 = (r9 + (-0.0))
			r9 = clamp(r12, 0.0, 1.0)
			if (not r11) then
				r4 = 0
			end
			K[12] = r4
			if (not r8) then
				r5 = 0
			end
			K[26] = r5
			r12 = (r9 + r2)
			if r10 then
				r2 = (r13 * D[8][1])
				K[31] = r2
			else
				K[31] = 0
			end
			if r10 then
				r2 = (r13 * D[9][1])
				K[29] = r2
			else
				K[29] = 0
			end
			if r11 then
				r2 = (r4 * D[8][2])
				K[25] = r2
			else
				K[25] = 0
			end
			if r11 then
				r2 = (r4 * D[9][2])
				K[27] = r2
			else
				K[27] = 0
			end
			if r8 then
				r2 = (r5 * D[8][3])
				r9 = r2
			else
				r9 = 0
			end
			K[22] = r9
			if r8 then
				r9 = (r5 * D[9][3])
				K[14] = r9
			else
				K[14] = 0
			end
			if r10 then
				r10 = (r13 * D[10][1])
				K[21] = r10
			end
			if r11 then
				r11 = (r4 * D[10][2])
				K[12] = r11
			end
			if r8 then
				r11 = (r5 * D[10][3])
				K[26] = r11
			end
			if (not r8) then
				K[22] = 0
			end
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r6 * 2.0)
			r4 = floor(r5)
			r5 = (r6 + r8)
			r10 = A.ScaleAttr[3]
			r13 = (r8 + r11)
			r9 = (r6 + r11)
			r2 = fma(r5, 0.5, (-0.5))
			r5 = A.ScaleAttr[2]
			r7 = fma(r13, 0.5, (-0.5))
			r13 = fma(r9, 0.5, (-0.5))
			r9 = (r11 * 2.0)
			r14 = floor(r9)
			r9 = (r3 >= 0)
			r15 = (r9 and 1.0 or 0.0)
			r9 = (r7 * 0)
			r7 = (r8 * 2.0)
			r16 = floor(r7)
			r7 = fma(r15, (-1), 1)
			r17 = (r4 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = (r4 > 0.0)
			r4 = (r17 and 1.0 or 0.0)
			r17 = (r3 + 0)
			r19 = (r13 * 0)
			r13 = (0.0 - r18)
			r18 = (r13 + r4)
			r4 = (r3 + (-0.20000000298023224))
			r13 = fma(r17, 1.1000001266598682, 1)
			r20 = fma(r17, 1.1000001266598682, 1)
			r21 = fma(r17, 1.1000001266598682, 1)
			r17 = (r16 < 0.0)
			r22 = (r17 and 1.0 or 0.0)
			r17 = fma(r4, 0.18749997089616943, 1.2200000286102295)
			r23 = fma(r4, 0.18749997089616943, 1.2200000286102295)
			r24 = fma(r4, 0.18749997089616943, 1.2200000286102295)
			r4 = (r16 > 0.0)
			r16 = (r4 and 1.0 or 0.0)
			r4 = (r14 < 0.0)
			r25 = (r4 and 1.0 or 0.0)
			r4 = fma(r15, (-1), 1)
			r26 = (0.0 - r22)
			r22 = (r26 + r16)
			r16 = (r3 >= 0.20000000298023224)
			r26 = (r16 and 1.0 or 0.0)
			r16 = (r14 > 0.0)
			r14 = (r16 and 1.0 or 0.0)
			r16 = (r3 >= 1)
			r3 = (r16 and 1.0 or 0.0)
			r16 = fma(r15, (-1), 1)
			r27 = (0.0 - r26)
			r28 = fma(r15, r27, r15)
			r27 = (0.0 - r25)
			r25 = (r27 + r14)
			r27 = (r2 * 0)
			r2 = fma(r20, r28, r4)
			r4 = fma(r9, 2.0, 0)
			r9 = fma(r13, r28, r7)
			r7 = A.InitRotateAttr[1]
			r13 = A.InitRotateAttr[2]
			r20 = A.InitRotateAttr[3]
			r14 = (0.0 - r3)
			r15 = fma(r26, r14, r26)
			r26 = fma(r21, r28, r16)
			r28 = fma(r27, 2.0, 0)
			r27 = (r22 * 0)
			r22 = fma(r19, 2.0, 0)
			r19 = fma(r17, r15, r9)
			r17 = fma(r23, r15, r2)
			r2 = fma(r24, r15, r26)
			r24 = (r28 * r27)
			r26 = (r25 * 0)
			r25 = A.ScaleAttr[4]
			r15 = (r18 * 0)
			r18 = fma(r3, 1.3700000047683716, r19)
			r19 = fma(r3, 1.3700000047683716, r17)
			r17 = fma(r3, 1.3700000047683716, r2)
			r3 = A.LocalVecAttr[1]
			r2 = A.LocalVecAttr[2]
			r23 = A.LocalVecAttr[3]
			r9 = fma(r24, (-2.0), r28)
			r28 = A.LocalPosAttr[1]
			r24 = A.LocalPosAttr[2]
			r16 = A.LocalPosAttr[3]
			r21 = (r1 + D[2][4])
			r14 = (r4 * r26)
			r29 = (r26 * r13)
			r26 = (r22 * r15)
			r30 = (r27 * r7)
			r27 = (r15 * r20)
			r15 = (r21 * r21)
			r31 = (r12 * r18)
			r18 = fma(r14, (-2.0), r4)
			r14 = (r19 * r5)
			r5 = fma(r30, (-2.0), r7)
			r7 = fma(r27, (-2.0), r20)
			r20 = (r15 * 0.00014999999257270247)
			r15 = (r17 * r10)
			r17 = fma(r26, (-2.0), r22)
			r22 = fma(r29, (-2.0), r13)
			r13 = (r6 + (-0.5))
			r6 = (r11 + (-0.5))
			r11 = (r8 + (-0.5))
			r8 = (r20 * 0.5)
			r29 = (r8 * 0)
			r8 = (r20 * 0.5)
			r26 = (r8 * 1)
			r8 = (r20 * 0.5)
			r20 = (r8 * 0)
			r8 = fma(r6, 0, r7)
			r7 = fma(r11, 0, r22)
			r22 = fma(r13, 0, r5)
			r13 = fma(r21, r3, r20)
			r20 = fma(r21, r2, r29)
			r29 = fma(r21, r23, r26)
			r21 = fma(r17, r1, r8)
			r17 = fma(r18, r1, r7)
			r7 = fma(r9, r1, r22)
			K[16] = (r31 * D[3][2])
			K[15] = (r14 * D[3][3])
			r14 = fma(r13, r25, r28)
			r13 = fma(r20, r25, r24)
			r24 = fma(r29, r25, r16)
			r16 = cos(r21)
			K[19] = (r15 * D[3][4])
			r15 = cos(r17)
			r29 = sin(r21)
			r21 = (r14 * D[5][1])
			r25 = sin(r17)
			r17 = (r14 * D[6][1])
			r20 = cos(r7)
			r28 = (r14 * D[4][1])
			r14 = sin(r7)
			r7 = fma(r13, D[5][2], r21)
			r21 = fma(r13, D[6][2], r17)
			r17 = fma(r13, D[4][2], r28)
			K[7] = (r16 * r15)
			K[32] = (0.0 - r29)
			K[8] = (r16 * r25)
			r28 = (r20 * r15)
			K[28] = (r16 * r20)
			r13 = (r14 * r25)
			r31 = (r14 * r15)
			r15 = (r20 * r25)
			r20 = fma(r24, D[4][3], r17)
			K[9] = fma(r29, r28, r13)
			K[10] = (r16 * r14)
			K[11] = fma(r29, r13, r28)
			r13 = (0.0 - r15)
			K[18] = fma(r29, r31, r13)
			r13 = (0.0 - r31)
			K[30] = fma(r29, r15, r13)
			r29 = fma(r24, D[5][3], r7)
			K[17] = (r20 + D[4][4])
			r20 = fma(r24, D[6][3], r21)
			K[24] = (r29 + D[5][4])
			r29 = (K[17] * W[10][1])
			r21 = (K[17] * W[11][1])
			K[23] = (r20 + D[6][4])
			r20 = fma(K[24], W[10][2], r29)
			r29 = fma(K[24], W[11][2], r21)
			r21 = fma(K[23], W[10][3], r20)
			r20 = fma(K[23], W[11][3], r29)
			r29 = (r21 + W[10][4])
			r21 = (r20 + W[11][4])
			r20 = fma(0.0, r29, r21)
			r24 = (1.0 / r20)
			r20 = fma(0.0, r21, r29)
			r29 = (r20 * r24)
			r20 = (0.0 - W[18][2])
			r24 = fma(r29, W[18][4], r20)
			r20 = (1.0 / r24)
			r24 = (0.0 - W[18][3])
			r29 = fma(r20, r24, (-1))
			r24 = (r29 * 0.25)
			r29 = clamp(r24, 0.0, 1.0)
			K[20] = (r29 <= 0.0)
			if (not K[20]) then
			else
				K[13] = (W[18][2] * 5.0)
			end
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
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[15] * r5)
			r5 = (K[16] * r8)
			r8 = (K[19] * r7)
			r7 = (r6 * K[32])
			r9 = fma(r5, K[7], r7)
			r7 = (r6 * K[28])
			r10 = fma(r5, K[9], r7)
			r7 = (r6 * K[10])
			r11 = fma(r8, K[8], r9)
			r9 = fma(K[30], r8, r10)
			r10 = fma(r5, K[18], r7)
			r7 = (0.0 + r11)
			r11 = (0.0 * r6)
			r6 = (0.0 + r9)
			r9 = (r7 * K[31])
			r12 = fma(0.0, r5, r11)
			r5 = fma(K[11], r8, r10)
			r10 = (r7 * K[29])
			r11 = fma(r6, K[25], r9)
			r9 = fma(0.0, r8, r12)
			r12 = (0.0 + r5)
			r5 = (r7 * K[21])
			r7 = fma(r6, K[27], r10)
			r10 = (r9 + 1.0)
			r9 = fma(r12, K[22], r11)
			r11 = fma(r6, K[12], r5)
			r6 = fma(r12, K[14], r7)
			r7 = fma(K[17], r10, r9)
			r9 = fma(r12, K[26], r11)
			r12 = fma(K[24], r10, r6)
			r6 = (r7 * W[11][1])
			r11 = (r7 * W[10][1])
			r5 = (r7 * W[9][1])
			r8 = (r7 * W[8][1])
			r7 = fma(K[23], r10, r9)
			r10 = fma(r12, W[11][2], r6)
			r6 = fma(r12, W[10][2], r11)
			r11 = fma(r12, W[9][2], r5)
			r5 = fma(r12, W[8][2], r8)
			r8 = fma(r7, W[11][3], r10)
			r10 = fma(r7, W[10][3], r6)
			r6 = fma(r7, W[9][3], r11)
			r11 = fma(r7, W[8][3], r5)
			r5 = (r8 + W[11][4])
			r8 = (r10 + W[10][4])
			r10 = (r6 + W[9][4])
			r6 = (r11 + W[8][4])
			r2 = r6
			r4 = r10
			r1 = r8
			r3 = r5
			if (not K[20]) then
			else
				r1 = K[13]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

