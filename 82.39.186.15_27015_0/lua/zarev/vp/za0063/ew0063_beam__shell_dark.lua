-- oink.industries
-- lua source: lua/zarev/vp/za0063/ew0063_beam__shell_dark.lua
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
			K[21] = r12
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
			K[11] = r7
			if (not r2) then
				r5 = 0
			end
			K[10] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[29] = r6
			else
				K[29] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[30] = r6
			else
				K[30] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[23] = r6
			else
				K[23] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[28] = r6
			else
				K[28] = 0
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
				K[12] = r9
			else
				K[12] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[21] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[11] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[10] = r11
			end
			if (not r2) then
				K[20] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[3]
			r11 = A.RandomAttr[2]
			r5 = (r4 + r2)
			r7 = (r3 + (-0.090000003576278687))
			r10 = (r3 + (-0.43999999761581421))
			r12 = fma(r5, 0.5, (-0.5))
			r5 = (r4 + r11)
			r9 = (r11 + r2)
			r6 = (r3 >= 0)
			r13 = (r6 and 1.0 or 0.0)
			r6 = (r3 + (-0.75))
			r14 = fma(r5, 0.5, (-0.5))
			r5 = fma(r9, 0.5, (-0.5))
			r9 = (r4 * 2.0)
			r15 = floor(r9)
			r9 = fma(1.3076924840374171, r7, 0.50999999046325684)
			r16 = fma(0, r7, 1)
			r17 = fma(1.3076924840374171, r7, 0.50999999046325684)
			r7 = (r15 < 0.0)
			r18 = (r7 and 1.0 or 0.0)
			r7 = (r11 * 2.0)
			r19 = (r2 * 2.0)
			r20 = floor(r7)
			r7 = (r15 > 0.0)
			r15 = (r7 and 1.0 or 0.0)
			r7 = floor(r19)
			r19 = (r3 + 0)
			r21 = fma(r10, 0.32258071958956624, 0.81999999284744263)
			r22 = fma(r10, 0, 1)
			r23 = fma(r10, 0.32258071958956624, 0.81999999284744263)
			r10 = (0.0 - r18)
			r18 = (r10 + r15)
			r10 = (r3 + (-0.2199999988079071))
			r15 = fma(r19, 2.1111110007321439, 0.31999999284744263)
			r24 = fma(r19, 0, 1)
			r25 = fma(r19, 2.1111110007321439, 0.31999999284744263)
			r19 = (r20 < 0.0)
			r26 = (r19 and 1.0 or 0.0)
			r19 = fma(0.63636357478858974, r10, 0.68000000715255737)
			r27 = fma(0, r10, 1)
			r28 = fma(0.63636357478858974, r10, 0.68000000715255737)
			r10 = (r20 > 0.0)
			r20 = (r10 and 1.0 or 0.0)
			r10 = (r7 < 0.0)
			r29 = (r10 and 1.0 or 0.0)
			r10 = fma(0.31999993324279785, r6, 0.92000001668930054)
			r30 = (r7 > 0.0)
			r7 = (r30 and 1.0 or 0.0)
			r30 = fma(0, r6, 1)
			r31 = (0.0 - r26)
			r26 = (r31 + r20)
			r20 = fma(0.31999993324279785, r6, 0.92000001668930054)
			r6 = (r3 >= 0.090000003576278687)
			r31 = (r6 and 1.0 or 0.0)
			r6 = fma(r13, (-0.31999999284744263), 0.31999999284744263)
			r32 = (0.0 - r29)
			r29 = (r32 + r7)
			r7 = fma(r13, (-1), 1)
			r32 = fma(r13, (-0.31999999284744263), 0.31999999284744263)
			r33 = (r5 * 0)
			r5 = (r3 >= 0.2199999988079071)
			r34 = (r5 and 1.0 or 0.0)
			r5 = (0.0 - r31)
			r35 = fma(r13, r5, r13)
			r5 = (r14 * 0)
			r14 = fma(r33, 2.0, 0)
			r33 = fma(r15, r35, r6)
			r6 = (r12 * 0)
			r12 = fma(r24, r35, r7)
			r24 = A.InitRotateAttr[1]
			r7 = A.InitRotateAttr[2]
			r15 = A.InitRotateAttr[3]
			r13 = (r29 * 0)
			r29 = (0.0 - r34)
			r36 = fma(r31, r29, r31)
			r31 = (r3 >= 0.43999999761581421)
			r29 = (r31 and 1.0 or 0.0)
			r31 = fma(r25, r35, r32)
			r35 = fma(r5, 2.0, 0)
			r5 = (r26 * 0)
			r26 = fma(r6, 2.0, 0)
			r6 = fma(r9, r36, r33)
			r33 = (r14 * r13)
			r9 = (0.0 - r29)
			r32 = fma(r34, r9, r34)
			r34 = (r18 * 0)
			r18 = fma(r17, r36, r31)
			r31 = fma(r16, r36, r12)
			r16 = (r35 * r5)
			r36 = fma(r33, (-2.0), r14)
			r14 = (r26 * r34)
			r33 = fma(r28, r32, r18)
			r28 = fma(r19, r32, r6)
			r6 = A.ScaleAttr[2]
			r19 = fma(r27, r32, r31)
			r32 = fma(r16, (-2.0), r35)
			r16 = A.LocalVecAttr[1]
			r35 = A.LocalVecAttr[2]
			r31 = A.LocalVecAttr[3]
			r27 = (r1 + D[2][4])
			r18 = (r3 >= 0.75)
			r12 = (r18 and 1.0 or 0.0)
			r18 = fma(r14, (-2.0), r26)
			r14 = (r13 * r7)
			r13 = (r5 * r24)
			r5 = (r34 * r15)
			r34 = (r27 * r27)
			r26 = (0.0 - r12)
			r17 = fma(r29, r26, r29)
			r29 = fma(r14, (-2.0), r7)
			r14 = fma(r13, (-2.0), r24)
			r13 = fma(r5, (-2.0), r15)
			r5 = (r34 * 0)
			r34 = fma(r21, r17, r28)
			r28 = (r3 >= 1)
			r3 = (r28 and 1.0 or 0.0)
			r28 = fma(r22, r17, r19)
			r22 = fma(r23, r17, r33)
			r17 = (r4 + (-0.5))
			r4 = (r5 * 0.5)
			r23 = (r4 * (-1))
			r4 = (r5 * 0.5)
			r33 = (r4 * 0)
			r4 = (r2 + (-0.5))
			r2 = (r11 + (-0.5))
			r11 = (r5 * 0.5)
			r5 = (r11 * 0)
			r11 = (0.0 - r3)
			r19 = fma(r12, r11, r12)
			r11 = A.ScaleAttr[3]
			r12 = fma(r17, 0, r14)
			r14 = A.ScaleAttr[4]
			r17 = fma(r4, 0, r13)
			r13 = fma(r30, r19, r28)
			r28 = fma(r2, 0, r29)
			r29 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r30 = A.LocalPosAttr[3]
			r4 = fma(r10, r19, r34)
			r34 = fma(r32, r1, r12)
			r32 = fma(r18, r1, r17)
			r17 = fma(r3, 1, r13)
			r13 = fma(r20, r19, r22)
			r19 = fma(r36, r1, r28)
			r28 = fma(r3, 1, r4)
			r4 = fma(r27, r16, r5)
			r16 = (r17 * r6)
			r17 = fma(r27, r35, r23)
			r35 = fma(r3, 1, r13)
			r3 = cos(r34)
			r13 = cos(r32)
			r23 = (r8 * r28)
			r8 = sin(r34)
			K[18] = (r16 * D[3][3])
			r16 = cos(r19)
			r34 = fma(r27, r31, r33)
			r27 = sin(r19)
			r19 = sin(r32)
			r32 = (r35 * r11)
			K[17] = (r23 * D[3][2])
			r23 = fma(r4, r14, r29)
			K[22] = (r32 * D[3][4])
			r32 = fma(r17, r14, r2)
			K[27] = (r13 * r3)
			r17 = (r3 * r16)
			r2 = (r8 * r27)
			K[8] = (r13 * r16)
			K[7] = (0.0 - r19)
			K[24] = (r13 * r8)
			r29 = (r8 * r16)
			r16 = (r3 * r27)
			K[25] = (r13 * r27)
			K[9] = fma(r19, r17, r2)
			r27 = (0.0 - r16)
			K[14] = fma(r19, r29, r27)
			r27 = (0.0 - r29)
			K[13] = fma(r19, r16, r27)
			K[19] = fma(r19, r2, r17)
			r17 = (r23 * D[6][1])
			r2 = (r23 * D[5][1])
			r19 = (r23 * D[4][1])
			r23 = fma(r32, D[6][2], r17)
			r17 = fma(r34, r14, r30)
			r34 = fma(r32, D[4][2], r19)
			r19 = fma(r32, D[5][2], r2)
			r2 = fma(r17, D[4][3], r34)
			r34 = fma(r17, D[5][3], r19)
			r19 = fma(r17, D[6][3], r23)
			K[26] = (r2 + D[4][4])
			K[16] = (r34 + D[5][4])
			K[15] = (r19 + D[6][4])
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[18] * r8)
			r8 = (K[17] * r6)
			r6 = (r5 * K[7])
			r9 = (r5 * K[27])
			r10 = (K[22] * r7)
			r7 = fma(r8, K[8], r6)
			r6 = (r5 * K[24])
			r11 = fma(r8, K[9], r9)
			r9 = fma(K[25], r10, r7)
			r7 = (0.0 * r5)
			r5 = fma(r8, K[14], r6)
			r6 = fma(K[13], r10, r11)
			r11 = (0.0 + r9)
			r9 = fma(0.0, r8, r7)
			r8 = (0.0 + r6)
			r6 = fma(K[19], r10, r5)
			r5 = (r11 * K[30])
			r7 = (r11 * K[29])
			r12 = (0.0 + r6)
			r6 = fma(r8, K[28], r5)
			r5 = fma(r8, K[23], r7)
			r7 = fma(0.0, r10, r9)
			r9 = (r11 * K[21])
			r11 = fma(r12, K[20], r5)
			r5 = (r7 + 1.0)
			r7 = fma(r8, K[11], r9)
			r8 = fma(r12, K[12], r6)
			r6 = fma(K[26], r5, r11)
			r11 = fma(r12, K[10], r7)
			r7 = fma(K[16], r5, r8)
			r8 = (r6 * W[9][1])
			r12 = (r6 * W[8][1])
			r9 = fma(K[15], r5, r11)
			r5 = (r6 * W[10][1])
			r11 = (r6 * W[11][1])
			r6 = fma(r7, W[9][2], r8)
			r8 = fma(r7, W[8][2], r12)
			r12 = fma(r7, W[10][2], r5)
			r5 = fma(r7, W[11][2], r11)
			r11 = fma(r9, W[9][3], r6)
			r6 = fma(r9, W[8][3], r8)
			r8 = fma(r9, W[10][3], r12)
			r12 = fma(r9, W[11][3], r5)
			r5 = (r11 + W[9][4])
			r11 = (r6 + W[8][4])
			r6 = (r8 + W[10][4])
			r8 = (r12 + W[11][4])
			r2 = r11
			r4 = r5
			r1 = r6
			r3 = r8
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

