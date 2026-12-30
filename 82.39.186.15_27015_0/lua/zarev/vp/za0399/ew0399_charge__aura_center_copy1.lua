-- oink.industries
-- lua source: lua/zarev/vp/za0399/ew0399_charge__aura_center_copy1.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41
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
			K[29] = r5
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
				K[17] = r10
			else
				K[17] = 0
			end
			if r12 then
				r10 = (r8 * D[8][2])
				r14 = r10
			else
				r14 = 0
			end
			K[14] = r14
			if r12 then
				r14 = (r8 * D[9][2])
				r10 = r14
			else
				r10 = 0
			end
			r14 = (r7 + r6)
			K[13] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[29] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[27] = r2
			if (not r12) then
				K[27] = 0
			end
			if (not r12) then
				K[13] = 0
			end
			if (not r12) then
				K[14] = 0
			end
			if (not r9) then
				r13 = 0
			end
			K[20] = r13
			if r9 then
				r12 = (r13 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[10] = r2
			if r9 then
				r2 = (r13 * D[9][3])
				K[7] = r2
			else
				K[7] = 0
			end
			if r9 then
				r2 = (r13 * D[10][3])
				K[20] = r2
			end
			if (not r9) then
				K[10] = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r2 = (r4 * 2.0)
			r13 = floor(r2)
			r2 = A.RandomAttr[3]
			r12 = (r13 < 0.0)
			r11 = (r12 and 1.0 or 0.0)
			r12 = (r13 > 0.0)
			r13 = (r12 and 1.0 or 0.0)
			r12 = (r9 * 2.0)
			r8 = floor(r12)
			r12 = (r3 + (-0.079999998211860657))
			r5 = (0.0 - r11)
			r11 = (r5 + r13)
			r5 = (r3 + 0)
			r13 = (r3 + (-0.18000000715255737))
			r10 = fma(7.4999993294478067, r12, 2.2200000286102295)
			r7 = fma(5.7185990465939893, r12, 0.71814000606536865)
			r6 = fma(7.4999993294478067, r12, 2.2200000286102295)
			r12 = (r3 + (-0.28999999165534973))
			r15 = (r2 * 2.0)
			r16 = fma(r5, 15.250000698491947, 1)
			r17 = floor(r15)
			r15 = fma(r5, 8.9767502764631129, 0)
			r18 = fma(2.6666660043928623, r12, 3.4600000381469727)
			r19 = fma(3.2258330493834397, r12, 1.6528999805450439)
			r20 = fma(2.6666660043928623, r12, 3.4600000381469727)
			r12 = fma(r5, 15.250000698491947, 1)
			r5 = fma(4.4545461688160914, r13, 2.9700000286102295)
			r21 = fma(3.2990915438065751, r13, 1.2899999618530273)
			r22 = fma(4.4545461688160914, r13, 2.9700000286102295)
			r13 = (r3 >= 0)
			r23 = (r13 and 1.0 or 0.0)
			r13 = (r3 + (-0.56999999284744263))
			r24 = (r8 < 0.0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = (r8 > 0.0)
			r8 = (r24 and 1.0 or 0.0)
			r24 = fma(r23, (-1), 1)
			r26 = (r3 >= 0.079999998211860657)
			r27 = (r26 and 1.0 or 0.0)
			r26 = fma(r23, 0, 0)
			r28 = fma(r23, (-1), 1)
			r29 = fma(r13, 0.81395325304818833, 4.059999942779541)
			r30 = fma(r13, (-0.53146522214581426), 1.9685300588607788)
			r31 = fma(r13, 0.81395325304818833, 4.059999942779541)
			r13 = (0.0 - r25)
			r25 = (r13 + r8)
			r13 = (0.0 - r27)
			r8 = fma(r23, r13, r23)
			r23 = (r4 + r9)
			r13 = (r4 + r2)
			r32 = (r3 + (-0.40999999642372131))
			r33 = fma(r16, r8, r24)
			r16 = (r17 < 0.0)
			r24 = (r16 and 1.0 or 0.0)
			r16 = fma(r23, 0.5, (-0.5))
			r23 = (r17 > 0.0)
			r17 = (r23 and 1.0 or 0.0)
			r23 = fma(r13, 0.5, (-0.5))
			r13 = fma(r32, 1.7499998603016107, 3.7799999713897705)
			r34 = fma(r32, (-0.44668690368578373), 2.0399999618530273)
			r35 = fma(r32, 1.7499998603016107, 3.7799999713897705)
			r32 = (r16 * 0)
			r16 = (0.0 - r24)
			r24 = (r16 + r17)
			r17 = (r9 + r2)
			r16 = (r23 * 0)
			r23 = A.InitRotateAttr[1]
			r36 = A.InitRotateAttr[2]
			r37 = A.InitRotateAttr[3]
			r38 = (r25 * 0)
			r25 = (r3 >= 0.18000000715255737)
			r39 = (r25 and 1.0 or 0.0)
			r25 = fma(r17, 0.5, (-0.5))
			r17 = fma(r32, 2.0, 0)
			r32 = fma(r16, 2.0, 0)
			r16 = fma(r15, r8, r26)
			r15 = (r24 * 0)
			r24 = (r3 >= 0.28999999165534973)
			r26 = (r24 and 1.0 or 0.0)
			r24 = (r25 * 0)
			r25 = (r17 * r38)
			r40 = (0.0 - r39)
			r41 = fma(r27, r40, r27)
			r27 = fma(r12, r8, r28)
			r12 = (r11 * 1)
			r11 = fma(r24, 2.0, 0)
			r24 = fma(r25, (-2.0), r17)
			r25 = fma(r10, r41, r33)
			r10 = (0.0 - r26)
			r33 = fma(r39, r10, r39)
			r10 = fma(r7, r41, r16)
			r7 = fma(r6, r41, r27)
			r6 = (r11 * r15)
			r41 = (r3 >= 0.40999999642372131)
			r27 = (r41 and 1.0 or 0.0)
			r41 = (r15 * r36)
			r15 = (r32 * r12)
			r16 = (r12 * r37)
			r12 = fma(r5, r33, r25)
			r25 = fma(r21, r33, r10)
			r10 = fma(r22, r33, r7)
			r22 = A.ScaleAttr[3]
			r7 = (r38 * r23)
			r38 = (0.0 - r27)
			r33 = fma(r26, r38, r26)
			r26 = fma(r41, (-2.0), r36)
			r36 = (r3 >= 0.56999999284744263)
			r41 = (r36 and 1.0 or 0.0)
			r36 = fma(r7, (-2.0), r23)
			r23 = fma(r18, r33, r12)
			r12 = fma(r19, r33, r25)
			r19 = fma(r20, r33, r10)
			r20 = A.ScaleAttr[2]
			r10 = fma(r16, (-2.0), r37)
			r37 = (0.0 - r41)
			r16 = fma(r27, r37, r27)
			r27 = (r3 >= 1)
			r3 = (r27 and 1.0 or 0.0)
			r27 = (r2 + (-0.5))
			r2 = fma(r6, (-2.0), r11)
			r6 = fma(r15, (-2.0), r32)
			r15 = A.ScaleAttr[4]
			r32 = (r4 + (-0.5))
			r4 = fma(r34, r16, r12)
			r12 = (0.0 - r3)
			r34 = fma(r41, r12, r41)
			r41 = fma(r27, 0.78539818525314331, r10)
			r27 = fma(r13, r16, r23)
			r23 = fma(r35, r16, r19)
			r16 = fma(r30, r34, r4)
			r30 = (r9 + (-0.5))
			r9 = fma(r32, 0.78539818525314331, r36)
			r36 = fma(r29, r34, r27)
			r29 = fma(r31, r34, r23)
			r31 = fma(r3, 1.7400000095367432, r16)
			r16 = fma(r30, 6.2831854820251465, r26)
			r30 = (r1 + D[2][4])
			r26 = fma(r24, r1, r9)
			r24 = A.LocalVecAttr[1]
			r9 = A.LocalVecAttr[2]
			r23 = A.LocalVecAttr[3]
			r34 = fma(r6, r1, r41)
			r6 = fma(r3, 4.4099998474121094, r36)
			r36 = fma(r3, 4.4099998474121094, r29)
			r3 = (r31 * r20)
			r20 = A.LocalPosAttr[1]
			r31 = A.LocalPosAttr[2]
			r29 = A.LocalPosAttr[3]
			r41 = fma(r2, r1, r16)
			r2 = cos(r26)
			r1 = sin(r26)
			r26 = sin(r34)
			K[15] = (r3 * D[3][3])
			r3 = cos(r41)
			r16 = cos(r34)
			r34 = (r14 * r6)
			r14 = sin(r41)
			r41 = (r36 * r22)
			K[9] = (r34 * D[3][2])
			r34 = ((-0.15200313166341733) * r30)
			r22 = exp2(r34)
			r34 = fma((-9.4912190572137671), r22, 9.4912190572137671)
			r22 = (0.0 - r34)
			r34 = (r22 + r30)
			r22 = (r34 * 9.9999976158147774)
			r34 = (r22 * 0)
			r22 = (r34 * 0)
			r36 = (r34 * (-1))
			r6 = (r34 * 0)
			r34 = ((-0.15200313166341733) * r30)
			r30 = exp2(r34)
			r34 = fma(r30, (-9.9999976158147774), 9.9999976158147774)
			r30 = fma(r34, r24, r22)
			K[30] = (r41 * D[3][4])
			K[12] = (r16 * r3)
			K[16] = (0.0 - r26)
			r41 = (r2 * r3)
			r22 = (r1 * r14)
			K[18] = (r16 * r2)
			r24 = (r2 * r14)
			r2 = (r1 * r3)
			K[23] = fma(r26, r41, r22)
			K[21] = (r16 * r14)
			K[26] = (r16 * r1)
			r16 = fma(r34, r9, r36)
			r9 = fma(r34, r23, r6)
			r23 = fma(r30, r15, r20)
			r30 = (0.0 - r2)
			K[28] = fma(r26, r24, r30)
			r30 = (0.0 - r24)
			K[8] = fma(r26, r2, r30)
			r2 = fma(r9, r15, r29)
			K[11] = fma(r26, r22, r41)
			r22 = fma(r16, r15, r31)
			r16 = (r23 * D[4][1])
			r15 = (r23 * D[6][1])
			r31 = (r23 * D[5][1])
			r23 = fma(r22, D[4][2], r16)
			r16 = fma(r22, D[5][2], r31)
			r31 = fma(r2, D[4][3], r23)
			r23 = fma(r2, D[5][3], r16)
			r16 = fma(r22, D[6][2], r15)
			K[25] = (r31 + D[4][4])
			K[24] = (r23 + D[5][4])
			r23 = fma(r2, D[6][3], r16)
			K[19] = (r23 + D[6][4])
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
			r5 = (K[15] * r8)
			r8 = (K[9] * r6)
			r6 = (r5 * K[16])
			r9 = (K[30] * r7)
			r7 = fma(r8, K[12], r6)
			r6 = (r5 * K[18])
			r10 = fma(r8, K[23], r6)
			r6 = fma(K[21], r9, r7)
			r7 = (r5 * K[26])
			r11 = fma(K[28], r9, r10)
			r10 = (0.0 + r6)
			r6 = (0.0 * r5)
			r5 = fma(r8, K[8], r7)
			r7 = (0.0 + r11)
			r11 = (r10 * K[22])
			r12 = fma(0.0, r8, r6)
			r6 = fma(K[11], r9, r5)
			r5 = (r10 * K[17])
			r8 = fma(r7, K[14], r11)
			r11 = fma(0.0, r9, r12)
			r12 = (0.0 + r6)
			r6 = fma(r7, K[13], r5)
			r5 = (r10 * K[29])
			r10 = fma(r12, K[10], r8)
			r8 = (r11 + 1.0)
			r11 = fma(r12, K[7], r6)
			r6 = fma(r7, K[27], r5)
			r7 = fma(K[25], r8, r10)
			r10 = fma(K[24], r8, r11)
			r11 = fma(r12, K[20], r6)
			r12 = (r7 * W[0][1])
			r6 = (r7 * W[1][1])
			r5 = (r7 * W[2][1])
			r9 = fma(K[19], r8, r11)
			r11 = fma(r10, W[0][2], r12)
			r12 = fma(r10, W[1][2], r6)
			r6 = fma(r10, W[2][2], r5)
			r5 = (r7 * W[3][1])
			r8 = fma(r9, W[0][3], r11)
			r11 = fma(r9, W[1][3], r12)
			r12 = fma(r9, W[2][3], r6)
			r6 = fma(r10, W[3][2], r5)
			r5 = (r8 + W[0][4])
			r8 = (r11 + W[1][4])
			r11 = (r12 + W[2][4])
			r12 = fma(r9, W[3][3], r6)
			r6 = (r5 * W[7][1])
			r13 = (r5 * W[6][1])
			r5 = (r11 + 0.5)
			r11 = (r12 + W[3][4])
			r12 = fma(r8, W[7][2], r6)
			r6 = fma(r8, W[6][2], r13)
			r13 = (r7 * W[9][1])
			r8 = fma(r5, W[7][3], r12)
			r12 = (r7 * W[11][1])
			r14 = (r7 * W[8][1])
			r7 = fma(r5, W[6][3], r6)
			r6 = fma(r10, W[9][2], r13)
			r13 = fma(r11, W[7][4], r8)
			r8 = fma(r10, W[11][2], r12)
			r12 = (1.0 / r13)
			r13 = fma(r10, W[8][2], r14)
			r14 = fma(r11, W[6][4], r7)
			r11 = fma(r9, W[9][3], r6)
			r6 = fma(r9, W[11][3], r8)
			r8 = fma(r9, W[8][3], r13)
			r13 = (r11 + W[9][4])
			r11 = (r6 + W[11][4])
			r6 = (r14 * r12)
			r14 = (r8 + W[8][4])
			r8 = (r6 * r11)
			r2 = r14
			r3 = r13
			r1 = r8
			r4 = r11
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

