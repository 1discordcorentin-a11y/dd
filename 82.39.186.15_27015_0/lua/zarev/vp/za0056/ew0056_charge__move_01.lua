-- oink.industries
-- lua source: lua/zarev/vp/za0056/ew0056_charge__move_01.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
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
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r7 = (r4 * 2.0)
			r8 = floor(r7)
			r7 = (r4 + r5)
			r9 = (r5 + r2)
			r10 = (r4 + r2)
			r11 = fma(r7, 0.5, (-0.5))
			r7 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = (r11 * 0)
			r11 = (r8 < 0.0)
			r12 = (r11 and 1.0 or 0.0)
			r11 = (r8 > 0.0)
			r8 = (r11 and 1.0 or 0.0)
			r11 = (r3 + (-0.090000003576278687))
			r13 = (r3 + 0)
			r14 = (0.0 - r12)
			r12 = (r14 + r8)
			r14 = (r2 * 2.0)
			r8 = floor(r14)
			r14 = fma(1.3076924840374171, r11, 0.50999999046325684)
			r15 = fma(0, r11, 1)
			r16 = fma(1.3076924840374171, r11, 0.50999999046325684)
			r11 = (r5 * 2.0)
			r17 = floor(r11)
			r11 = fma(r13, 2.1111110007321439, 0.31999999284744263)
			r18 = fma(r13, 0, 1)
			r19 = fma(r13, 2.1111110007321439, 0.31999999284744263)
			r13 = (r3 + (-0.2199999988079071))
			r20 = (r3 + (-0.43999999761581421))
			r21 = (r3 >= 0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = fma(0.63636357478858974, r13, 0.68000000715255737)
			r23 = fma(0, r13, 1)
			r24 = fma(0.63636357478858974, r13, 0.68000000715255737)
			r13 = fma(0.50000005321843255, r20, 0.81999999284744263)
			r25 = fma(0.17857147038591131, r20, 1)
			r26 = fma(0.50000005321843255, r20, 0.81999999284744263)
			r20 = (r8 < 0.0)
			r27 = (r20 and 1.0 or 0.0)
			r20 = (r8 > 0.0)
			r8 = (r20 and 1.0 or 0.0)
			r20 = (r17 < 0.0)
			r28 = (r20 and 1.0 or 0.0)
			r20 = (r7 * 0.034906584769487381)
			r7 = (r17 > 0.0)
			r17 = (r7 and 1.0 or 0.0)
			r7 = (r9 * 0)
			r9 = (r3 >= 0.090000003576278687)
			r29 = (r9 and 1.0 or 0.0)
			r9 = (r1 * (-0.32192807338953117))
			r30 = (0.0 - r27)
			r27 = (r30 + r8)
			r30 = fma(r22, (-0.31999999284744263), 0.31999999284744263)
			r8 = fma(r10, 2.0, 0)
			r10 = (0.0 - r28)
			r28 = (r10 + r17)
			r10 = fma(r22, (-0.31999999284744263), 0.31999999284744263)
			r17 = fma(r22, (-1), 1)
			r31 = fma(r20, 2.0, 0.052359879016876221)
			r20 = fma(r7, 2.0, 0)
			r7 = (0.0 - r29)
			r32 = fma(r22, r7, r22)
			r7 = (r3 >= 0.2199999988079071)
			r22 = (r7 and 1.0 or 0.0)
			r7 = exp2(r9)
			r9 = fma(r11, r32, r10)
			r10 = fma(r18, r32, r17)
			r17 = A.InitRotateAttr[1]
			r18 = A.InitRotateAttr[2]
			r11 = A.InitRotateAttr[3]
			r33 = (0.0 - r22)
			r34 = fma(r29, r33, r29)
			r29 = (r3 >= 0.43999999761581421)
			r33 = (r29 and 1.0 or 0.0)
			r29 = fma(r19, r32, r30)
			r32 = (r27 * 0)
			r27 = (r28 * 0)
			r28 = fma(r14, r34, r9)
			r14 = (0.0 - r33)
			r9 = fma(r22, r14, r22)
			r14 = fma(r7, (-5.0000002980232416), 5.0000002980232416)
			r7 = A.ScaleAttr[4]
			r22 = (r12 * 0)
			r12 = fma(r15, r34, r10)
			r10 = A.ScaleAttr[2]
			r15 = fma(r21, r9, r28)
			r21 = (r8 * r27)
			r28 = fma(r16, r34, r29)
			r16 = A.ScaleAttr[3]
			r34 = (r31 * r32)
			r29 = fma(r23, r9, r12)
			r12 = (r1 + D[2][4])
			r1 = fma(r21, (-2.0), r8)
			r21 = fma(r24, r9, r28)
			r28 = (r3 >= 1)
			r3 = (r28 and 1.0 or 0.0)
			r28 = A.LocalVecAttr[1]
			r9 = A.LocalVecAttr[2]
			r24 = A.LocalVecAttr[3]
			r8 = fma(r34, (-2.0), r31)
			r31 = A.LocalPosAttr[1]
			r34 = A.LocalPosAttr[2]
			r23 = A.LocalPosAttr[3]
			r19 = (r20 * r22)
			r30 = (r32 * r18)
			r32 = (r22 * r11)
			r22 = (r12 * r12)
			r35 = (r27 * r17)
			r27 = (0.0 - r3)
			r36 = fma(r33, r27, r33)
			r27 = fma(r19, (-2.0), r20)
			r20 = fma(r30, (-2.0), r18)
			r30 = fma(r32, (-2.0), r11)
			r32 = (r22 * 0)
			r22 = fma(r35, (-2.0), r17)
			r35 = fma(r25, r36, r29)
			r29 = fma(r13, r36, r15)
			r13 = fma(r26, r36, r21)
			r36 = (r4 + (-0.5))
			r4 = (r32 * 0.5)
			r26 = (r4 * 0)
			r4 = (r32 * 0.5)
			r21 = (r4 * (-1))
			r4 = (r2 + (-0.5))
			r2 = (r5 + (-0.5))
			r5 = (r32 * 0.5)
			r32 = (r5 * 0)
			r5 = fma(r4, 0, r30)
			r30 = fma(r36, 0, r22)
			r22 = fma(r2, 6.2831854820251465, r20)
			r2 = fma(r12, r28, r26)
			r26 = fma(r12, r9, r21)
			r9 = fma(r12, r24, r32)
			r32 = fma(r27, r14, r5)
			r5 = fma(r1, r14, r30)
			r30 = fma(r8, r14, r22)
			r8 = fma(r3, 1.1000000238418579, r29)
			r29 = fma(r2, r7, r31)
			r2 = fma(r26, r7, r34)
			r26 = fma(r3, 1.1000000238418579, r35)
			r35 = fma(r3, 1.1000000238418579, r13)
			r3 = fma(r9, r7, r23)
			r23 = (r6 * r8)
			r6 = (r29 * D[4][1])
			r8 = (r29 * D[5][1])
			r7 = (r26 * r10)
			r26 = (r29 * D[6][1])
			r29 = (r35 * r16)
			K[15] = (r23 * D[3][2])
			r23 = fma(r2, D[4][2], r6)
			r6 = fma(r2, D[5][2], r8)
			r8 = cos(r32)
			r16 = sin(r32)
			r32 = cos(r5)
			r35 = sin(r5)
			r5 = fma(r3, D[4][3], r23)
			r23 = sin(r30)
			r10 = fma(r2, D[6][2], r26)
			r26 = cos(r30)
			K[19] = (r7 * D[3][3])
			K[18] = (r29 * D[3][4])
			r29 = fma(r3, D[5][3], r6)
			K[17] = (r5 + D[4][4])
			r5 = fma(r3, D[6][3], r10)
			K[13] = (r8 * r32)
			K[12] = (r29 + D[5][4])
			K[7] = (r8 * r35)
			r29 = (r32 * r23)
			r10 = (r32 * r26)
			r32 = (0.0 - W[17][1])
			r3 = (K[17] + r32)
			r32 = (r35 * r26)
			K[21] = (r8 * r26)
			K[20] = (0.0 - r16)
			r26 = (r35 * r23)
			r35 = (0.0 - W[17][2])
			r6 = (K[12] + r35)
			r35 = (r3 * r3)
			K[8] = (r5 + D[6][4])
			K[11] = (r8 * r23)
			K[22] = fma(r16, r10, r26)
			r23 = fma(r6, r6, r35)
			r6 = (0.0 - W[17][3])
			r35 = (K[8] + r6)
			r6 = (0.0 - r29)
			K[16] = fma(r16, r32, r6)
			r6 = (0.0 - r32)
			K[14] = fma(r16, r29, r6)
			r29 = fma(r35, r35, r23)
			K[10] = fma(r16, r26, r10)
			r26 = sqrt(r29)
			r29 = mn(r26, 2)
			K[9] = (r29 * 0.5)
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[15] * r6)
			r6 = (K[19] * r8)
			r8 = (K[18] * r7)
			r7 = (r6 * K[20])
			r9 = fma(r5, K[21], r7)
			r7 = (r6 * K[13])
			r10 = (r6 * K[7])
			r6 = fma(r5, K[22], r7)
			r7 = fma(K[11], r8, r9)
			r9 = fma(r5, K[16], r10)
			r10 = fma(K[14], r8, r6)
			r6 = (r7 * W[12][1])
			r5 = (r7 * W[13][1])
			r11 = fma(K[10], r8, r9)
			r9 = (r7 * W[14][1])
			r7 = fma(r10, W[12][2], r6)
			r6 = fma(r10, W[13][2], r5)
			r5 = fma(r10, W[14][2], r9)
			r10 = fma(r11, W[12][3], r7)
			r7 = fma(r11, W[13][3], r6)
			r6 = fma(r11, W[14][3], r5)
			r11 = (r10 + W[12][4])
			r10 = (r7 + W[13][4])
			r7 = (r6 + W[14][4])
			r6 = fma(r11, K[9], K[17])
			r11 = fma(r10, K[9], K[12])
			r10 = fma(r7, K[9], K[8])
			r7 = (r6 * W[0][1])
			r5 = (r6 * W[1][1])
			r9 = (r6 * W[2][1])
			r8 = fma(r11, W[0][2], r7)
			r7 = fma(r11, W[1][2], r5)
			r5 = fma(r11, W[2][2], r9)
			r9 = (r6 * W[3][1])
			r12 = fma(r10, W[0][3], r8)
			r8 = fma(r10, W[1][3], r7)
			r7 = fma(r10, W[2][3], r5)
			r5 = fma(r11, W[3][2], r9)
			r9 = (r12 + W[0][4])
			r12 = (r8 + W[1][4])
			r8 = (r7 + W[2][4])
			r7 = fma(r10, W[3][3], r5)
			r5 = (r9 * W[7][1])
			r13 = (r9 * W[6][1])
			r9 = (r8 + 0.05000000074505806)
			r8 = (r7 + W[3][4])
			r7 = fma(r12, W[7][2], r5)
			r5 = fma(r12, W[6][2], r13)
			r12 = (r6 * W[11][1])
			r13 = (r6 * W[9][1])
			r14 = (r6 * W[8][1])
			r6 = fma(r9, W[7][3], r7)
			r7 = fma(r9, W[6][3], r5)
			r9 = fma(r11, W[11][2], r12)
			r12 = fma(r11, W[9][2], r13)
			r13 = fma(r11, W[8][2], r14)
			r14 = fma(r8, W[7][4], r6)
			r6 = fma(r8, W[6][4], r7)
			r8 = (1.0 / r14)
			r14 = fma(r10, W[11][3], r9)
			r9 = fma(r10, W[9][3], r12)
			r12 = fma(r10, W[8][3], r13)
			r13 = (r14 + W[11][4])
			r14 = (r9 + W[9][4])
			r9 = (r12 + W[8][4])
			r12 = (r6 * r8)
			r6 = (r12 * r13)
			r2 = r9
			r3 = r14
			r1 = r6
			r4 = r13
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

