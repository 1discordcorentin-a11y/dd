-- oink.industries
-- lua source: lua/zarev/vp/za0408/ew0408_bullet__shell_dark.lua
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
			K[10] = r7
			if (not r2) then
				r5 = 0
			end
			K[9] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[22] = r6
			else
				K[22] = 0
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
				K[21] = r6
			else
				K[21] = 0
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
				K[11] = r9
			else
				K[11] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[10] = r11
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
			r5 = (r4 + r2)
			r7 = (r2 + r11)
			r10 = (r4 + r11)
			r12 = fma(r5, 0.5, (-0.5))
			r5 = fma(r7, 0.5, (-0.5))
			r7 = fma(r10, 0.5, (-0.5))
			r10 = (r4 * 2.0)
			r9 = floor(r10)
			r10 = (r9 < 0.0)
			r6 = (r10 and 1.0 or 0.0)
			r10 = (r2 * 2.0)
			r13 = (r9 > 0.0)
			r9 = (r13 and 1.0 or 0.0)
			r13 = floor(r10)
			r10 = (r3 + (-0.090000003576278687))
			r14 = (r3 + 0)
			r15 = (r3 + (-0.75))
			r16 = (r3 + (-0.43999999761581421))
			r17 = fma(1.3076924840374171, r10, 0.50999999046325684)
			r18 = fma(0, r10, 1)
			r19 = fma(1.3076924840374171, r10, 0.50999999046325684)
			r10 = (r11 * 2.0)
			r20 = fma(r14, 2.1111110007321439, 0.31999999284744263)
			r21 = floor(r10)
			r10 = fma(r14, 0, 1)
			r22 = fma(r14, 2.1111110007321439, 0.31999999284744263)
			r14 = fma(r15, 0.31999993324279785, 0.92000001668930054)
			r23 = fma(r15, 0, 1)
			r24 = fma(r15, 0.31999993324279785, 0.92000001668930054)
			r15 = (r3 + (-0.2199999988079071))
			r25 = (0.0 - r6)
			r6 = (r25 + r9)
			r9 = fma(0.32258071958956624, r16, 0.81999999284744263)
			r25 = fma(0, r16, 1)
			r26 = fma(0.32258071958956624, r16, 0.81999999284744263)
			r16 = (r21 < 0.0)
			r27 = (r16 and 1.0 or 0.0)
			r16 = fma(0.63636357478858974, r15, 0.68000000715255737)
			r28 = (r21 > 0.0)
			r21 = (r28 and 1.0 or 0.0)
			r28 = fma(0, r15, 1)
			r29 = fma(0.63636357478858974, r15, 0.68000000715255737)
			r15 = (r3 >= 0)
			r30 = (r15 and 1.0 or 0.0)
			r15 = (r13 < 0.0)
			r31 = (r15 and 1.0 or 0.0)
			r15 = (0.0 - r27)
			r27 = (r15 + r21)
			r15 = (r13 > 0.0)
			r13 = (r15 and 1.0 or 0.0)
			r15 = fma(r30, (-1), 1)
			r21 = fma(r30, (-0.31999999284744263), 0.31999999284744263)
			r32 = (r12 * 0)
			r12 = (0.0 - r31)
			r31 = (r12 + r13)
			r13 = (r5 * 0)
			r5 = (r7 * 0)
			r7 = (r3 >= 0.090000003576278687)
			r12 = (r7 and 1.0 or 0.0)
			r7 = (r27 * 0)
			r27 = fma(r32, 2.0, 0)
			r32 = fma(r13, 2.0, 0)
			r13 = fma(r5, 2.0, 0)
			r5 = fma(r30, (-0.31999999284744263), 0.31999999284744263)
			r33 = (r3 >= 0.2199999988079071)
			r34 = (r33 and 1.0 or 0.0)
			r33 = (0.0 - r12)
			r35 = fma(r30, r33, r30)
			r33 = (r31 * 0)
			r31 = (r6 * 0)
			r6 = (0.0 - r34)
			r30 = fma(r12, r6, r12)
			r12 = fma(r20, r35, r5)
			r20 = A.InitRotateAttr[1]
			r5 = A.InitRotateAttr[2]
			r6 = A.InitRotateAttr[3]
			r36 = (r3 >= 0.43999999761581421)
			r37 = (r36 and 1.0 or 0.0)
			r36 = fma(r10, r35, r15)
			r15 = fma(r22, r35, r21)
			r22 = (r27 * r33)
			r35 = fma(r17, r30, r12)
			r12 = (0.0 - r37)
			r17 = fma(r34, r12, r34)
			r34 = fma(r18, r30, r36)
			r18 = A.ScaleAttr[2]
			r36 = fma(r19, r30, r15)
			r19 = A.ScaleAttr[3]
			r15 = fma(r16, r17, r35)
			r35 = fma(r28, r17, r34)
			r28 = (r32 * r7)
			r34 = fma(r22, (-2.0), r27)
			r27 = fma(r29, r17, r36)
			r17 = (r13 * r31)
			r29 = (r1 + D[2][4])
			r36 = fma(r28, (-2.0), r32)
			r28 = A.LocalVecAttr[1]
			r32 = A.LocalVecAttr[2]
			r22 = A.LocalVecAttr[3]
			r16 = (r3 >= 0.75)
			r30 = (r16 and 1.0 or 0.0)
			r16 = (r33 * r20)
			r33 = fma(r17, (-2.0), r13)
			r17 = (r7 * r5)
			r7 = (r31 * r6)
			r31 = (0.0 - r30)
			r13 = fma(r37, r31, r37)
			r31 = (r29 * r29)
			r37 = fma(r16, (-2.0), r20)
			r16 = (r3 >= 1)
			r3 = (r16 and 1.0 or 0.0)
			r16 = fma(r17, (-2.0), r5)
			r17 = fma(r7, (-2.0), r6)
			r7 = fma(r9, r13, r15)
			r15 = (r31 * 0)
			r31 = fma(r25, r13, r35)
			r35 = fma(r26, r13, r27)
			r13 = (r4 + (-0.5))
			r4 = (0.0 - r3)
			r26 = fma(r30, r4, r30)
			r30 = (r11 + (-0.5))
			r11 = (r2 + (-0.5))
			r2 = (r15 * 0.5)
			r4 = (r2 * (-1))
			r2 = (r15 * 0.5)
			r27 = (r2 * 0)
			r2 = (r15 * 0.5)
			r15 = (r2 * 0)
			r2 = fma(r13, 0, r37)
			r13 = A.ScaleAttr[4]
			r37 = fma(r30, 0, r17)
			r17 = fma(r11, 0, r16)
			r11 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r30 = A.LocalPosAttr[3]
			r25 = fma(r23, r26, r31)
			r23 = fma(r14, r26, r7)
			r7 = fma(r24, r26, r35)
			r26 = fma(r29, r32, r4)
			r4 = fma(r33, r1, r37)
			r37 = fma(r34, r1, r2)
			r2 = fma(r36, r1, r17)
			r17 = fma(r3, 1, r25)
			r25 = fma(r29, r28, r15)
			r15 = fma(r3, 1, r23)
			r23 = fma(r3, 1, r7)
			r7 = fma(r29, r22, r27)
			r27 = cos(r4)
			r29 = (r17 * r18)
			r17 = cos(r37)
			r18 = sin(r37)
			r37 = (r8 * r15)
			r8 = sin(r4)
			r4 = (r23 * r19)
			r19 = cos(r2)
			r23 = sin(r2)
			K[19] = (r29 * D[3][3])
			K[17] = (r37 * D[3][2])
			K[24] = (r4 * D[3][4])
			r4 = fma(r25, r13, r11)
			r11 = fma(r7, r13, r30)
			K[28] = (r27 * r17)
			K[26] = (r27 * r18)
			r7 = (r17 * r19)
			r30 = (r18 * r19)
			K[7] = (r27 * r19)
			r19 = (r18 * r23)
			K[29] = (0.0 - r8)
			r18 = (r17 * r23)
			K[8] = (r27 * r23)
			K[12] = fma(r8, r7, r19)
			r23 = (0.0 - r30)
			K[14] = fma(r8, r18, r23)
			r23 = (0.0 - r18)
			K[13] = fma(r8, r30, r23)
			r23 = fma(r26, r13, r16)
			K[25] = fma(r8, r19, r7)
			r7 = (r4 * D[4][1])
			r19 = (r4 * D[6][1])
			r8 = (r4 * D[5][1])
			r4 = fma(r23, D[4][2], r7)
			r7 = fma(r23, D[6][2], r19)
			r19 = fma(r23, D[5][2], r8)
			r8 = fma(r11, D[4][3], r4)
			r4 = fma(r11, D[5][3], r19)
			r19 = fma(r11, D[6][3], r7)
			K[18] = (r8 + D[4][4])
			K[16] = (r4 + D[5][4])
			K[15] = (r19 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[19] * r5)
			r5 = (K[17] * r8)
			r8 = (r6 * K[29])
			r9 = (r6 * K[28])
			r10 = (K[24] * r7)
			r7 = fma(r5, K[7], r8)
			r8 = (r6 * K[26])
			r11 = fma(r5, K[12], r9)
			r9 = fma(K[8], r10, r7)
			r7 = (0.0 * r6)
			r6 = fma(r5, K[13], r8)
			r8 = fma(K[14], r10, r11)
			r11 = (0.0 + r9)
			r9 = fma(0.0, r5, r7)
			r5 = (0.0 + r8)
			r8 = (r11 * K[22])
			r7 = fma(K[25], r10, r6)
			r6 = fma(0.0, r10, r9)
			r9 = (r11 * K[30])
			r10 = (r11 * K[27])
			r11 = fma(r5, K[23], r8)
			r8 = (0.0 + r7)
			r7 = fma(r5, K[21], r9)
			r9 = fma(r5, K[10], r10)
			r5 = fma(r8, K[20], r11)
			r11 = (r6 + 1.0)
			r6 = fma(r8, K[11], r7)
			r7 = fma(r8, K[9], r9)
			r9 = fma(K[18], r11, r5)
			r5 = fma(K[16], r11, r6)
			r6 = fma(K[15], r11, r7)
			r11 = (r9 * W[10][1])
			r7 = (r9 * W[9][1])
			r8 = (r9 * W[8][1])
			r10 = (r9 * W[11][1])
			r9 = fma(r5, W[10][2], r11)
			r11 = fma(r5, W[9][2], r7)
			r7 = fma(r5, W[8][2], r8)
			r8 = fma(r5, W[11][2], r10)
			r10 = fma(r6, W[10][3], r9)
			r9 = fma(r6, W[9][3], r11)
			r11 = fma(r6, W[8][3], r7)
			r7 = fma(r6, W[11][3], r8)
			r6 = (r10 + W[10][4])
			r10 = (r9 + W[9][4])
			r9 = (r11 + W[8][4])
			r11 = (r7 + W[11][4])
			r4 = r9
			r3 = r10
			r1 = r6
			r2 = r11
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

