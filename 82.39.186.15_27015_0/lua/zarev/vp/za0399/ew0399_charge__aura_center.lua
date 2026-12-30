-- oink.industries
-- lua source: lua/zarev/vp/za0399/ew0399_charge__aura_center.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38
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
			K[12] = r7
			if (not r2) then
				r5 = 0
			end
			K[21] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[29] = r6
			else
				K[29] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[8] = r6
			else
				K[8] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[23] = r6
			else
				K[23] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[7] = r6
			else
				K[7] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[25] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[13] = r9
			else
				K[13] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[12] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[21] = r11
			end
			if (not r2) then
				K[25] = 0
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
			r10 = (r3 + (-0.079999998211860657))
			r9 = (r4 * 2.0)
			r6 = floor(r9)
			r9 = (r2 * 2.0)
			r13 = floor(r9)
			r9 = fma(7.4999993294478067, r10, 2.2200000286102295)
			r14 = fma(5.7185990465939893, r10, 0.71814000606536865)
			r15 = fma(7.4999993294478067, r10, 2.2200000286102295)
			r10 = (r11 * 2.0)
			r16 = floor(r10)
			r10 = (r3 + 0)
			r17 = (r3 + (-0.18000000715255737))
			r18 = fma(r10, 15.250000698491947, 1)
			r19 = fma(r10, 8.9767502764631129, 0)
			r20 = fma(r10, 15.250000698491947, 1)
			r10 = (r3 + (-0.40999999642372131))
			r21 = (r3 + (-0.28999999165534973))
			r22 = (r6 < 0.0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = fma(4.4545461688160914, r17, 2.9700000286102295)
			r24 = fma(3.2990915438065751, r17, 1.2899999618530273)
			r25 = fma(4.4545461688160914, r17, 2.9700000286102295)
			r17 = (r6 > 0.0)
			r6 = (r17 and 1.0 or 0.0)
			r17 = (r3 + (-0.56999999284744263))
			r26 = (r13 < 0.0)
			r27 = (r26 and 1.0 or 0.0)
			r26 = fma(r10, 1.7499998603016107, 3.7799999713897705)
			r28 = (r13 > 0.0)
			r13 = (r28 and 1.0 or 0.0)
			r28 = fma(r10, (-0.44668690368578373), 2.0399999618530273)
			r29 = fma(r10, 1.7499998603016107, 3.7799999713897705)
			r10 = fma(2.6666660043928623, r21, 3.4600000381469727)
			r30 = fma(3.2258330493834397, r21, 1.6528999805450439)
			r31 = fma(2.6666660043928623, r21, 3.4600000381469727)
			r21 = (0.0 - r23)
			r23 = (r21 + r6)
			r6 = (r16 < 0.0)
			r21 = (r6 and 1.0 or 0.0)
			r6 = fma(r17, 0.81395325304818833, 4.059999942779541)
			r32 = (r16 > 0.0)
			r16 = (r32 and 1.0 or 0.0)
			r32 = fma(r17, (-0.53146522214581426), 1.9685300588607788)
			r33 = fma(r17, 0.81395325304818833, 4.059999942779541)
			r17 = (0.0 - r27)
			r27 = (r17 + r13)
			r17 = (r3 >= 0)
			r13 = (r17 and 1.0 or 0.0)
			r17 = (r3 >= 0.079999998211860657)
			r34 = (r17 and 1.0 or 0.0)
			r17 = (0.0 - r21)
			r21 = (r17 + r16)
			r16 = (r12 * 0)
			r12 = (r5 * 0)
			r5 = fma(r13, (-1), 1)
			r17 = fma(r13, 0, 0)
			r35 = fma(r13, (-1), 1)
			r36 = (r7 * 0)
			r7 = (0.0 - r34)
			r37 = fma(r13, r7, r13)
			r7 = fma(r16, 2.0, 0)
			r16 = fma(r12, 2.0, 0)
			r12 = (r27 * 0)
			r27 = (r3 >= 0.18000000715255737)
			r13 = (r27 and 1.0 or 0.0)
			r27 = fma(r36, 2.0, 0)
			r36 = fma(r19, r37, r17)
			r17 = fma(r20, r37, r35)
			r35 = A.InitRotateAttr[1]
			r20 = A.InitRotateAttr[2]
			r19 = A.InitRotateAttr[3]
			r38 = fma(r18, r37, r5)
			r18 = (0.0 - r13)
			r37 = fma(r34, r18, r34)
			r34 = (r21 * 0)
			r21 = (r3 >= 0.28999999165534973)
			r18 = (r21 and 1.0 or 0.0)
			r21 = (r23 * 1)
			r23 = fma(r14, r37, r36)
			r14 = fma(r9, r37, r38)
			r38 = (0.0 - r18)
			r9 = fma(r13, r38, r13)
			r38 = fma(r15, r37, r17)
			r37 = (r7 * r12)
			r17 = (r16 * r34)
			r15 = (r27 * r21)
			r13 = fma(r24, r9, r23)
			r24 = fma(r22, r9, r14)
			r14 = fma(r25, r9, r38)
			r25 = fma(r37, (-2.0), r7)
			r37 = A.LocalVecAttr[1]
			r7 = A.LocalVecAttr[2]
			r9 = A.LocalVecAttr[3]
			r38 = (r1 + D[2][4])
			r22 = fma(r17, (-2.0), r16)
			r17 = (r3 >= 0.40999999642372131)
			r16 = (r17 and 1.0 or 0.0)
			r17 = (r34 * r20)
			r34 = (r12 * r35)
			r12 = (r21 * r19)
			r21 = fma(r15, (-2.0), r27)
			r15 = (0.0 - r16)
			r27 = fma(r18, r15, r18)
			r18 = fma(r17, (-2.0), r20)
			r20 = fma(r34, (-2.0), r35)
			r34 = fma(r12, (-2.0), r19)
			r19 = (r3 >= 0.56999999284744263)
			r12 = (r19 and 1.0 or 0.0)
			r19 = fma(r30, r27, r13)
			r13 = fma(r10, r27, r24)
			r24 = fma(r31, r27, r14)
			r14 = (r4 + (-0.5))
			r4 = ((-0.15200313166341733) * r38)
			r31 = exp2(r4)
			r4 = fma((-9.4912190572137671), r31, 9.4912190572137671)
			r31 = (0.0 - r4)
			r4 = (r31 + r38)
			r31 = (r4 * 9.9999976158147774)
			r4 = (r31 * 0)
			r31 = (r4 * 0)
			r27 = (r4 * (-1))
			r10 = (r4 * 0)
			r4 = ((-0.15200313166341733) * r38)
			r38 = exp2(r4)
			r4 = fma(r38, (-9.9999976158147774), 9.9999976158147774)
			r38 = (0.0 - r12)
			r30 = fma(r16, r38, r16)
			r38 = A.ScaleAttr[2]
			r16 = (r3 >= 1)
			r3 = (r16 and 1.0 or 0.0)
			r16 = fma(r14, 0.78539818525314331, r20)
			r14 = (r11 + (-0.5))
			r11 = (r2 + (-0.5))
			r2 = fma(r4, r37, r31)
			r37 = fma(r28, r30, r19)
			r19 = (0.0 - r3)
			r28 = fma(r12, r19, r12)
			r12 = fma(r26, r30, r13)
			r13 = A.ScaleAttr[4]
			r26 = fma(r29, r30, r24)
			r24 = A.ScaleAttr[3]
			r29 = fma(r32, r28, r37)
			r32 = fma(r14, 0.78539818525314331, r34)
			r34 = fma(r11, 6.2831854820251465, r18)
			r18 = A.LocalPosAttr[1]
			r11 = A.LocalPosAttr[2]
			r14 = A.LocalPosAttr[3]
			r37 = fma(r6, r28, r12)
			r6 = fma(r25, r1, r16)
			r25 = fma(r3, 1.7400000095367432, r29)
			r29 = fma(r21, r1, r32)
			r32 = fma(r33, r28, r26)
			r33 = fma(r22, r1, r34)
			r22 = fma(r3, 4.4099998474121094, r37)
			r37 = fma(r4, r7, r27)
			r27 = (r25 * r38)
			r25 = fma(r3, 4.4099998474121094, r32)
			r32 = sin(r29)
			r3 = (r8 * r22)
			r22 = cos(r29)
			r29 = sin(r6)
			K[9] = (r27 * D[3][3])
			r27 = cos(r6)
			r6 = fma(r4, r9, r10)
			r4 = cos(r33)
			r10 = sin(r33)
			K[14] = (r3 * D[3][2])
			r3 = (r25 * r24)
			r25 = fma(r2, r13, r18)
			r18 = fma(r6, r13, r14)
			K[15] = (r3 * D[3][4])
			K[18] = (r22 * r29)
			K[19] = (r22 * r27)
			r3 = (r29 * r4)
			r14 = (r27 * r4)
			K[22] = (r22 * r4)
			r4 = (r29 * r10)
			K[20] = (0.0 - r32)
			r29 = (r27 * r10)
			K[28] = (r22 * r10)
			K[30] = fma(r32, r14, r4)
			r10 = (0.0 - r29)
			K[26] = fma(r32, r3, r10)
			r10 = (0.0 - r3)
			K[11] = fma(r32, r29, r10)
			K[10] = fma(r32, r4, r14)
			r32 = fma(r37, r13, r11)
			r37 = (r25 * D[4][1])
			r11 = (r25 * D[6][1])
			r13 = (r25 * D[5][1])
			r25 = fma(r32, D[4][2], r37)
			r37 = fma(r32, D[5][2], r13)
			r13 = fma(r18, D[4][3], r25)
			r25 = fma(r32, D[6][2], r11)
			r11 = fma(r18, D[5][3], r37)
			K[24] = (r13 + D[4][4])
			r13 = fma(r18, D[6][3], r25)
			K[17] = (r11 + D[5][4])
			K[16] = (r13 + D[6][4])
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
			r5 = (K[9] * r8)
			r8 = (K[14] * r6)
			r6 = (r5 * K[20])
			r9 = (K[15] * r7)
			r7 = (r5 * K[19])
			r10 = fma(r8, K[22], r6)
			r6 = (r5 * K[18])
			r11 = fma(r8, K[30], r7)
			r7 = fma(K[28], r9, r10)
			r10 = fma(r8, K[26], r6)
			r6 = (0.0 * r5)
			r5 = fma(K[11], r9, r11)
			r11 = (0.0 + r7)
			r7 = fma(K[10], r9, r10)
			r10 = fma(0.0, r8, r6)
			r8 = (0.0 + r5)
			r5 = (r11 * K[29])
			r6 = (r11 * K[8])
			r12 = fma(0.0, r9, r10)
			r9 = (0.0 + r7)
			r7 = fma(r8, K[23], r5)
			r5 = (r11 * K[27])
			r11 = fma(r8, K[7], r6)
			r6 = fma(r9, K[25], r7)
			r7 = (r12 + 1.0)
			r12 = fma(r8, K[12], r5)
			r5 = fma(r9, K[13], r11)
			r11 = fma(K[24], r7, r6)
			r6 = fma(r9, K[21], r12)
			r9 = fma(K[17], r7, r5)
			r5 = (r11 * W[0][1])
			r12 = (r11 * W[1][1])
			r8 = fma(K[16], r7, r6)
			r7 = (r11 * W[2][1])
			r6 = fma(r9, W[0][2], r5)
			r5 = fma(r9, W[1][2], r12)
			r12 = (r11 * W[3][1])
			r10 = (r11 * W[9][1])
			r13 = (r11 * W[8][1])
			r14 = fma(r9, W[2][2], r7)
			r7 = fma(r8, W[0][3], r6)
			r6 = fma(r8, W[1][3], r5)
			r5 = fma(r9, W[9][2], r10)
			r10 = fma(r9, W[8][2], r13)
			r13 = fma(r8, W[2][3], r14)
			r14 = (r7 + W[0][4])
			r7 = (r6 + W[1][4])
			r6 = fma(r9, W[3][2], r12)
			r12 = fma(r8, W[9][3], r5)
			r5 = (r13 + W[2][4])
			r13 = (r14 * W[7][1])
			r15 = fma(r8, W[3][3], r6)
			r6 = (r14 * W[6][1])
			r14 = (r5 + 0.5)
			r5 = fma(r7, W[7][2], r13)
			r13 = fma(r8, W[8][3], r10)
			r10 = (r15 + W[3][4])
			r15 = fma(r7, W[6][2], r6)
			r7 = fma(r14, W[7][3], r5)
			r5 = (r11 * W[11][1])
			r11 = (r13 + W[8][4])
			r13 = fma(r14, W[6][3], r15)
			r15 = fma(r10, W[7][4], r7)
			r7 = fma(r9, W[11][2], r5)
			r5 = (1.0 / r15)
			r15 = (r12 + W[9][4])
			r12 = fma(r10, W[6][4], r13)
			r13 = fma(r8, W[11][3], r7)
			r7 = (r13 + W[11][4])
			r13 = (r12 * r5)
			r5 = (r13 * r7)
			r2 = r11
			r3 = r15
			r1 = r5
			r4 = r7
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

