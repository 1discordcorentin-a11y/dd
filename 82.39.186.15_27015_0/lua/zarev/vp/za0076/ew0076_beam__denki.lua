-- oink.industries
-- lua source: lua/zarev/vp/za0076/ew0076_beam__denki.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33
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
				K[26] = r6
			else
				K[26] = 0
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
			r2 = (r4 * 2.0)
			r11 = floor(r2)
			r2 = A.RandomAttr[3]
			r5 = A.RandomAttr[2]
			r7 = (r11 < 0.0)
			r10 = (r7 and 1.0 or 0.0)
			r7 = (r11 > 0.0)
			r11 = (r7 and 1.0 or 0.0)
			r7 = (0.0 - r10)
			r10 = (r7 + r11)
			r11 = (r3 + 0)
			r7 = (r3 + (-0.090000003576278687))
			r12 = fma(r11, 2.1111110007321439, 0.31999999284744263)
			r9 = fma(r11, 0, 1)
			r6 = fma(r11, 2.1111110007321439, 0.31999999284744263)
			r11 = fma(1.3076924840374171, r7, 0.50999999046325684)
			r13 = fma(0, r7, 1)
			r14 = fma(1.3076924840374171, r7, 0.50999999046325684)
			r7 = (r5 * 2.0)
			r15 = (r2 * 2.0)
			r16 = floor(r7)
			r7 = floor(r15)
			r15 = (r3 + (-0.2199999988079071))
			r17 = (r3 >= 0.090000003576278687)
			r18 = (r17 and 1.0 or 0.0)
			r17 = fma(0.63636357478858974, r15, 0.68000000715255737)
			r19 = fma(0, r15, 1)
			r20 = (r3 >= 0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = fma(0.63636357478858974, r15, 0.68000000715255737)
			r15 = (r3 + (-0.43999999761581421))
			r22 = (r4 + r2)
			r23 = (r16 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (r5 + r2)
			r25 = (r16 > 0.0)
			r16 = (r25 and 1.0 or 0.0)
			r25 = fma(r21, (-1), 1)
			r26 = (r7 < 0.0)
			r27 = (r26 and 1.0 or 0.0)
			r26 = fma(0.32142858283252124, r15, 0.81999999284744263)
			r28 = (r7 > 0.0)
			r7 = (r28 and 1.0 or 0.0)
			r28 = (0.0 - r18)
			r29 = fma(r21, r28, r21)
			r28 = fma(0, r15, 1)
			r30 = fma(0.32142858283252124, r15, 0.81999999284744263)
			r15 = fma(r21, (-0.31999999284744263), 0.31999999284744263)
			r31 = fma(r21, (-0.31999999284744263), 0.31999999284744263)
			r21 = (0.0 - r27)
			r27 = (r21 + r7)
			r7 = fma(r9, r29, r25)
			r9 = A.InitRotateAttr[1]
			r25 = A.InitRotateAttr[2]
			r21 = A.InitRotateAttr[3]
			r32 = (r3 >= 0.2199999988079071)
			r33 = (r32 and 1.0 or 0.0)
			r32 = (0.0 - r24)
			r24 = (r32 + r16)
			r16 = (r4 + r5)
			r32 = fma(r22, 0.5, (-0.5))
			r22 = fma(r12, r29, r15)
			r12 = fma(r23, 0.5, (-0.5))
			r23 = (0.0 - r33)
			r15 = fma(r18, r23, r18)
			r18 = (r3 >= 0.43999999761581421)
			r23 = (r18 and 1.0 or 0.0)
			r18 = fma(r16, 0.5, (-0.5))
			r16 = (r32 * 0)
			r32 = (r12 * 0.034906584769487381)
			r12 = fma(r6, r29, r31)
			r29 = fma(r11, r15, r22)
			r11 = (0.0 - r23)
			r22 = fma(r33, r11, r33)
			r33 = (r24 * 0)
			r24 = (r18 * 0)
			r18 = fma(r16, 2.0, 0)
			r16 = (r10 * 0)
			r10 = fma(r13, r15, r7)
			r13 = (r1 * (-0.32192807338953117))
			r7 = fma(r32, 2.0, 0.052359879016876221)
			r32 = fma(r14, r15, r12)
			r15 = (r27 * 0)
			r27 = fma(r17, r22, r29)
			r29 = fma(r24, 2.0, 0)
			r24 = (r18 * r16)
			r17 = fma(r19, r22, r10)
			r19 = (r16 * r21)
			r16 = (r7 * r15)
			r10 = (r15 * r25)
			r15 = exp2(r13)
			r13 = (r3 >= 1)
			r3 = (r13 and 1.0 or 0.0)
			r13 = (r29 * r33)
			r12 = (r33 * r9)
			r33 = fma(r19, (-2.0), r21)
			r19 = fma(r20, r22, r32)
			r20 = A.ScaleAttr[2]
			r22 = fma(r10, (-2.0), r25)
			r25 = (0.0 - r3)
			r10 = fma(r23, r25, r23)
			r23 = (r5 + (-0.5))
			r5 = fma(r13, (-2.0), r29)
			r13 = fma(r16, (-2.0), r7)
			r16 = fma(r24, (-2.0), r18)
			r18 = fma(r12, (-2.0), r9)
			r12 = (r4 + (-0.5))
			r4 = fma(r26, r10, r27)
			r26 = fma(r15, (-5.0000002980232416), 5.0000002980232416)
			r15 = (r2 + (-0.5))
			r2 = fma(r23, 6.2831854820251465, r22)
			r23 = fma(r28, r10, r17)
			r17 = fma(r30, r10, r19)
			r30 = A.ScaleAttr[3]
			r19 = fma(r12, 0, r18)
			r18 = fma(r3, 1, r4)
			r4 = fma(r15, 0, r33)
			r33 = fma(r13, r26, r2)
			r13 = (r1 + D[2][4])
			r1 = fma(r3, 1, r23)
			r23 = fma(r3, 1, r17)
			r3 = fma(r5, r26, r19)
			r5 = A.ScaleAttr[4]
			r19 = (r8 * r18)
			r8 = A.LocalVecAttr[1]
			r18 = A.LocalVecAttr[2]
			r17 = A.LocalVecAttr[3]
			r2 = fma(r16, r26, r4)
			r26 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r4 = A.LocalPosAttr[3]
			r15 = (r13 * r13)
			r12 = (r1 * r20)
			r20 = cos(r3)
			r1 = sin(r3)
			r3 = (r15 * 0)
			r15 = sin(r2)
			r10 = cos(r2)
			K[11] = (r12 * D[3][3])
			r12 = cos(r33)
			r2 = (r23 * r30)
			r23 = sin(r33)
			K[18] = (r19 * D[3][2])
			r19 = (r3 * 0.5)
			r33 = (r19 * (-1))
			r19 = (r3 * 0.5)
			r30 = (r19 * 0)
			r19 = (r3 * 0.5)
			r3 = (r19 * 0)
			r19 = fma(r13, r8, r3)
			K[7] = (r2 * D[3][4])
			K[8] = (r10 * r12)
			K[25] = (0.0 - r15)
			K[28] = (r10 * r20)
			r2 = (r20 * r12)
			r8 = (r1 * r23)
			r3 = fma(r13, r18, r33)
			r18 = (r20 * r23)
			K[12] = fma(r15, r2, r8)
			r20 = (r1 * r12)
			K[14] = (r10 * r23)
			K[13] = (r10 * r1)
			r1 = fma(r13, r17, r30)
			r30 = fma(r19, r5, r26)
			r19 = (0.0 - r20)
			K[15] = fma(r15, r18, r19)
			r19 = (0.0 - r18)
			K[19] = fma(r15, r20, r19)
			r19 = fma(r3, r5, r16)
			K[24] = fma(r15, r8, r2)
			r2 = (r30 * D[4][1])
			r8 = (r30 * D[6][1])
			r15 = fma(r1, r5, r4)
			r5 = (r30 * D[5][1])
			r30 = fma(r19, D[4][2], r2)
			r2 = fma(r19, D[5][2], r5)
			r5 = fma(r15, D[4][3], r30)
			r30 = fma(r19, D[6][2], r8)
			r8 = fma(r15, D[5][3], r2)
			K[16] = (r5 + D[4][4])
			r5 = fma(r15, D[6][3], r30)
			K[17] = (r8 + D[5][4])
			K[21] = (r5 + D[6][4])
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
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[11] * r8)
			r8 = (K[18] * r6)
			r6 = (r5 * K[25])
			r9 = fma(r8, K[8], r6)
			r6 = (K[7] * r7)
			r7 = (r5 * K[28])
			r10 = fma(r8, K[12], r7)
			r7 = fma(K[14], r6, r9)
			r9 = (r5 * K[13])
			r11 = fma(K[15], r6, r10)
			r10 = (0.0 + r7)
			r7 = (0.0 * r5)
			r5 = fma(r8, K[19], r9)
			r9 = (0.0 + r11)
			r11 = (r10 * K[29])
			r12 = fma(0.0, r8, r7)
			r8 = fma(K[24], r6, r5)
			r5 = fma(r9, K[23], r11)
			r11 = (r10 * K[30])
			r7 = fma(0.0, r6, r12)
			r12 = (0.0 + r8)
			r8 = (r10 * K[27])
			r10 = fma(r9, K[26], r11)
			r11 = fma(r12, K[20], r5)
			r5 = (r7 + 1.0)
			r7 = fma(r9, K[10], r8)
			r8 = fma(r12, K[22], r10)
			r10 = fma(K[16], r5, r11)
			r11 = fma(r12, K[9], r7)
			r7 = fma(K[17], r5, r8)
			r8 = (r10 * W[0][1])
			r12 = (r10 * W[1][1])
			r9 = fma(K[21], r5, r11)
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
			r6 = fma(r9, W[2][3], r14)
			r14 = (r5 + W[0][4])
			r5 = (r11 + W[1][4])
			r11 = fma(r9, W[3][3], r8)
			r8 = fma(r9, W[9][3], r12)
			r12 = (r6 + W[2][4])
			r6 = (r14 * W[7][1])
			r15 = (r14 * W[6][1])
			r14 = (r11 + W[3][4])
			r11 = (r8 + W[9][4])
			r8 = (r12 + 0.05000000074505806)
			r4 = r11
			r11 = fma(r5, W[7][2], r6)
			r6 = fma(r5, W[6][2], r15)
			r15 = (r10 * W[11][1])
			r10 = fma(r8, W[7][3], r11)
			r11 = fma(r8, W[6][3], r6)
			r8 = fma(r7, W[11][2], r15)
			r15 = fma(r7, W[8][2], r13)
			r7 = fma(r14, W[7][4], r10)
			r10 = fma(r14, W[6][4], r11)
			r11 = (1.0 / r7)
			r7 = fma(r9, W[11][3], r8)
			r8 = fma(r9, W[8][3], r15)
			r15 = (r7 + W[11][4])
			r7 = (r8 + W[8][4])
			r3 = r15
			r8 = (r10 * r11)
			r2 = r7
			r7 = (r8 * r15)
			r1 = r7
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

