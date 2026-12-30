-- oink.industries
-- lua source: lua/zarev/vp/za0056/ew0056_beam__denki.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34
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
			r7 = sqrt(r8)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r9)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r7 > 0.0)
			r7 = (r5 > 0.0)
			if r10 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = mn(0.0, r4)
			r12 = r2
			if r11 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r10) then
				r12 = 0
			end
			K[25] = r12
			if r7 then
				r13 = rsq(r9)
				r9 = r13
			else
				r9 = 0
			end
			r13 = (r5 + (-0.0))
			r5 = clamp(r13, 0.0, 1.0)
			r13 = r9
			if r10 then
				r14 = (r12 * D[8][1])
				r15 = r14
			else
				r15 = 0
			end
			K[21] = r15
			if r10 then
				r15 = (r12 * D[9][1])
				K[30] = r15
			else
				K[30] = 0
			end
			if r11 then
				r15 = (r8 * D[8][2])
				r14 = r15
			else
				r14 = 0
			end
			K[23] = r14
			if r11 then
				r14 = (r8 * D[9][2])
				r15 = r14
			else
				r15 = 0
			end
			K[9] = r15
			if r10 then
				r15 = (r12 * D[10][1])
				K[25] = r15
			end
			r15 = (r5 + r6)
			if r11 then
				r5 = (r8 * D[10][2])
				r2 = r5
			end
			K[26] = r2
			if (not r10) then
				K[21] = 0
			end
			if (not r11) then
				K[26] = 0
			end
			if (not r11) then
				K[9] = 0
			end
			if (not r11) then
				K[23] = 0
			end
			if r7 then
				r11 = (r9 * D[8][3])
				r10 = r11
			else
				r10 = 0
			end
			K[20] = r10
			if r7 then
				r10 = (r9 * D[9][3])
				r11 = r10
			else
				r11 = 0
			end
			K[11] = r11
			if r7 then
				r11 = (r9 * D[10][3])
				r13 = r11
			end
			K[22] = r13
			if (not r7) then
				K[22] = 0
			end
			if (not r7) then
				K[11] = 0
			end
			if (not r7) then
				K[20] = 0
			end
			r7 = (1.0 / r3)
			r3 = (r1 * r7)
			r7 = (r4 * 2.0)
			r13 = floor(r7)
			r7 = A.RandomAttr[3]
			r11 = A.RandomAttr[2]
			r9 = (r13 < 0.0)
			r10 = (r9 and 1.0 or 0.0)
			r9 = (r13 > 0.0)
			r13 = (r9 and 1.0 or 0.0)
			r9 = (0.0 - r10)
			r10 = (r9 + r13)
			r9 = (r3 + 0)
			r13 = (r3 + (-0.090000003576278687))
			r2 = (r3 >= 0)
			r5 = (r2 and 1.0 or 0.0)
			r2 = fma(r9, 2.1111110007321439, 0.31999999284744263)
			r8 = fma(r9, 0, 1)
			r6 = fma(r9, 2.1111110007321439, 0.31999999284744263)
			r9 = fma(1.3076924840374171, r13, 0.50999999046325684)
			r12 = fma(0, r13, 1)
			r14 = fma(1.3076924840374171, r13, 0.50999999046325684)
			r13 = (r11 * 2.0)
			r16 = (r7 * 2.0)
			r17 = floor(r13)
			r13 = (r3 >= 0.090000003576278687)
			r18 = (r13 and 1.0 or 0.0)
			r13 = floor(r16)
			r16 = (r3 + (-0.2199999988079071))
			r19 = (r11 + r7)
			r20 = fma(0.63636357478858974, r16, 0.68000000715255737)
			r21 = fma(0, r16, 1)
			r22 = fma(0.63636357478858974, r16, 0.68000000715255737)
			r16 = (r3 + (-0.43999999761581421))
			r23 = fma(r5, (-0.31999999284744263), 0.31999999284744263)
			r24 = (r17 < 0.0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = (r4 + r7)
			r26 = (r17 > 0.0)
			r17 = (r26 and 1.0 or 0.0)
			r26 = fma(r5, (-1), 1)
			r27 = (r13 < 0.0)
			r28 = (r27 and 1.0 or 0.0)
			r27 = fma(r16, 0.32142858283252124, 0.81999999284744263)
			r29 = (r13 > 0.0)
			r13 = (r29 and 1.0 or 0.0)
			r29 = (0.0 - r18)
			r30 = fma(r5, r29, r5)
			r29 = fma(r16, 0, 1)
			r31 = fma(r16, 0.32142858283252124, 0.81999999284744263)
			r16 = fma(r5, (-0.31999999284744263), 0.31999999284744263)
			r5 = (0.0 - r28)
			r28 = (r5 + r13)
			r5 = fma(r8, r30, r26)
			r8 = (r1 * (-0.32192807338953117))
			r26 = (r3 >= 0.2199999988079071)
			r13 = (r26 and 1.0 or 0.0)
			r26 = (0.0 - r25)
			r25 = (r26 + r17)
			r17 = (r4 + r11)
			r26 = fma(r19, 0.5, (-0.5))
			r19 = fma(r24, 0.5, (-0.5))
			r24 = A.InitRotateAttr[1]
			r32 = A.InitRotateAttr[2]
			r33 = A.InitRotateAttr[3]
			r34 = fma(r2, r30, r23)
			r2 = (0.0 - r13)
			r23 = fma(r18, r2, r18)
			r2 = exp2(r8)
			r8 = (r3 >= 0.43999999761581421)
			r18 = (r8 and 1.0 or 0.0)
			r8 = fma(r17, 0.5, (-0.5))
			r17 = (r19 * 0)
			r19 = (r26 * 0.034906584769487381)
			r26 = fma(r6, r30, r16)
			r30 = fma(r9, r23, r34)
			r34 = (0.0 - r18)
			r9 = fma(r13, r34, r13)
			r13 = (r25 * 0)
			r25 = (r8 * 0)
			r8 = fma(r17, 2.0, 0)
			r17 = (r10 * 0)
			r10 = fma(r12, r23, r5)
			r12 = fma(r19, 2.0, 0.052359879016876221)
			r19 = fma(r14, r23, r26)
			r26 = (r28 * 0)
			r28 = fma(r20, r9, r30)
			r30 = fma(r25, 2.0, 0)
			r25 = (r8 * r17)
			r20 = fma(r21, r9, r10)
			r10 = fma(r22, r9, r19)
			r19 = A.ScaleAttr[2]
			r22 = (r17 * r33)
			r17 = (r12 * r26)
			r9 = (r3 >= 1)
			r3 = (r9 and 1.0 or 0.0)
			r9 = (r26 * r32)
			r26 = (r30 * r13)
			r21 = (r13 * r24)
			r13 = fma(r22, (-2.0), r33)
			r33 = (0.0 - r3)
			r22 = fma(r18, r33, r18)
			r18 = fma(r9, (-2.0), r32)
			r32 = (r11 + (-0.5))
			r11 = fma(r26, (-2.0), r30)
			r30 = fma(r17, (-2.0), r12)
			r12 = fma(r25, (-2.0), r8)
			r8 = fma(r21, (-2.0), r24)
			r24 = (r4 + (-0.5))
			r4 = fma(r27, r22, r28)
			r27 = fma(r2, (-5.0000002980232416), 5.0000002980232416)
			r2 = (r7 + (-0.5))
			r7 = fma(r32, 6.2831854820251465, r18)
			r18 = fma(r29, r22, r20)
			r29 = fma(r31, r22, r10)
			r22 = A.ScaleAttr[3]
			r31 = fma(r24, 0, r8)
			r8 = fma(r3, 1, r4)
			r4 = fma(r2, 0, r13)
			r2 = fma(r30, r27, r7)
			r30 = (r1 + D[2][4])
			r1 = fma(r3, 1, r18)
			r18 = fma(r3, 1, r29)
			r3 = fma(r11, r27, r31)
			r11 = A.ScaleAttr[4]
			r31 = (r15 * r8)
			r15 = A.LocalVecAttr[1]
			r8 = A.LocalVecAttr[2]
			r29 = A.LocalVecAttr[3]
			r7 = fma(r12, r27, r4)
			r12 = A.LocalPosAttr[1]
			r27 = A.LocalPosAttr[2]
			r4 = A.LocalPosAttr[3]
			r13 = (r30 * r30)
			r24 = (r1 * r19)
			r1 = cos(r3)
			r19 = sin(r3)
			r3 = (r13 * 0)
			r13 = sin(r7)
			r10 = cos(r7)
			K[28] = (r24 * D[3][3])
			r24 = cos(r2)
			r7 = (r18 * r22)
			r18 = sin(r2)
			K[17] = (r31 * D[3][2])
			r31 = (r3 * 0.5)
			r2 = (r31 * (-1))
			r31 = (r3 * 0.5)
			r22 = (r31 * 0)
			r31 = (r3 * 0.5)
			r3 = (r31 * 0)
			r31 = fma(r30, r15, r3)
			K[7] = (r7 * D[3][4])
			K[8] = (r10 * r24)
			K[29] = (0.0 - r13)
			K[27] = (r10 * r1)
			r7 = (r19 * r18)
			r15 = (r1 * r24)
			r3 = fma(r30, r8, r2)
			r8 = (r1 * r18)
			r1 = (r19 * r24)
			K[10] = fma(r13, r15, r7)
			K[13] = (r10 * r18)
			K[12] = (r10 * r19)
			r19 = fma(r30, r29, r22)
			r30 = (0.0 - r1)
			K[16] = fma(r13, r8, r30)
			r30 = fma(r31, r11, r12)
			r31 = (0.0 - r8)
			K[19] = fma(r13, r1, r31)
			r31 = fma(r3, r11, r27)
			K[24] = fma(r13, r7, r15)
			r7 = (r30 * D[4][1])
			r15 = (r30 * D[6][1])
			r13 = (r30 * D[5][1])
			r30 = fma(r19, r11, r4)
			r4 = fma(r31, D[4][2], r7)
			r7 = fma(r31, D[5][2], r13)
			r13 = fma(r30, D[4][3], r4)
			r4 = fma(r31, D[6][2], r15)
			r15 = fma(r30, D[5][3], r7)
			K[15] = (r13 + D[4][4])
			r13 = fma(r30, D[6][3], r4)
			K[18] = (r15 + D[5][4])
			K[14] = (r13 + D[6][4])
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[28] * r8)
			r8 = (K[17] * r6)
			r6 = (r5 * K[29])
			r9 = fma(r8, K[8], r6)
			r6 = (K[7] * r7)
			r7 = (r5 * K[27])
			r10 = fma(r8, K[10], r7)
			r7 = fma(K[13], r6, r9)
			r9 = (r5 * K[12])
			r11 = fma(K[16], r6, r10)
			r10 = (0.0 + r7)
			r7 = (0.0 * r5)
			r5 = fma(r8, K[19], r9)
			r9 = (0.0 + r11)
			r11 = (r10 * K[21])
			r12 = fma(0.0, r8, r7)
			r8 = fma(K[24], r6, r5)
			r5 = fma(r9, K[23], r11)
			r11 = (r10 * K[30])
			r7 = fma(0.0, r6, r12)
			r12 = (0.0 + r8)
			r8 = (r10 * K[25])
			r10 = fma(r9, K[9], r11)
			r11 = fma(r12, K[20], r5)
			r5 = (r7 + 1.0)
			r7 = fma(r9, K[26], r8)
			r8 = fma(r12, K[11], r10)
			r10 = fma(K[15], r5, r11)
			r11 = fma(r12, K[22], r7)
			r7 = fma(K[18], r5, r8)
			r8 = (r10 * W[0][1])
			r12 = (r10 * W[1][1])
			r9 = fma(K[14], r5, r11)
			r5 = (r10 * W[2][1])
			r11 = fma(r7, W[0][2], r8)
			r8 = fma(r7, W[1][2], r12)
			r12 = (r10 * W[3][1])
			r6 = (r10 * W[9][1])
			r13 = (r10 * W[8][1])
			r14 = fma(r7, W[2][2], r5)
			r5 = fma(r9, W[0][3], r11)
			r11 = fma(r9, W[1][3], r8)
			r8 = fma(r7, W[3][2], r12)
			r12 = fma(r7, W[9][2], r6)
			r6 = fma(r7, W[8][2], r13)
			r13 = fma(r9, W[2][3], r14)
			r14 = (r5 + W[0][4])
			r5 = (r11 + W[1][4])
			r11 = fma(r9, W[3][3], r8)
			r8 = fma(r9, W[8][3], r6)
			r6 = (r13 + W[2][4])
			r13 = (r14 * W[7][1])
			r15 = (r14 * W[6][1])
			r14 = (r11 + W[3][4])
			r11 = (r6 + 0.05000000074505806)
			r6 = fma(r5, W[7][2], r13)
			r13 = fma(r5, W[6][2], r15)
			r5 = (r10 * W[11][1])
			r10 = fma(r11, W[7][3], r6)
			r6 = fma(r11, W[6][3], r13)
			r13 = fma(r7, W[11][2], r5)
			r7 = fma(r9, W[9][3], r12)
			r12 = fma(r14, W[7][4], r10)
			r10 = fma(r14, W[6][4], r6)
			r14 = (1.0 / r12)
			r12 = fma(r9, W[11][3], r13)
			r9 = (r7 + W[9][4])
			r7 = (r8 + W[8][4])
			r8 = (r12 + W[11][4])
			r2 = r7
			r3 = r9
			r9 = (r10 * r14)
			r14 = (r9 * r8)
			r1 = r14
			r4 = r8
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

