-- oink.industries
-- lua source: lua/zarev/vp/za0247/ew0247_impact__aura_copy1.lua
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
			if r10 then
				r12 = rsq(r4)
				r4 = r12
			else
				r4 = 0
			end
			r12 = r4
			if (not r10) then
				r12 = 0
			end
			K[27] = r12
			if r11 then
				r4 = rsq(r5)
				r5 = r4
			else
				r5 = 0
			end
			r4 = r5
			if r8 then
				r5 = rsq(r7)
				r7 = r5
			else
				r7 = 0
			end
			r5 = r7
			r7 = (r9 + (-0.0))
			r9 = clamp(r7, 0.0, 1.0)
			if (not r11) then
				r4 = 0
			end
			K[17] = r4
			if (not r8) then
				r5 = 0
			end
			K[10] = r5
			r7 = (r9 + r2)
			if r10 then
				r2 = (r12 * D[8][1])
				K[29] = r2
			else
				K[29] = 0
			end
			if r10 then
				r2 = (r12 * D[9][1])
				K[8] = r2
			else
				K[8] = 0
			end
			if r11 then
				r2 = (r4 * D[8][2])
				K[23] = r2
			else
				K[23] = 0
			end
			if r11 then
				r2 = (r4 * D[9][2])
				K[22] = r2
			else
				K[22] = 0
			end
			if r8 then
				r2 = (r5 * D[8][3])
				r9 = r2
			else
				r9 = 0
			end
			K[21] = r9
			if r8 then
				r9 = (r5 * D[9][3])
				K[12] = r9
			else
				K[12] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r4 * D[10][2])
				K[17] = r11
			end
			if r8 then
				r11 = (r5 * D[10][3])
				K[10] = r11
			end
			if (not r8) then
				K[21] = 0
			end
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = A.RandomAttr[3]
			r11 = A.RandomAttr[2]
			r5 = (r6 * 2.0)
			r4 = floor(r5)
			r5 = (r4 > 0.0)
			r10 = (r5 and 1.0 or 0.0)
			r5 = (r4 < 0.0)
			r4 = (r5 and 1.0 or 0.0)
			r5 = (r11 * 2.0)
			r12 = (0.0 - r4)
			r4 = (r12 + r10)
			r10 = floor(r5)
			r5 = (r3 + (-0.18000000715255737))
			r12 = fma(4.4545461688160914, r5, 2.9700000286102295)
			r9 = fma(3.2990915438065751, r5, 1.2899999618530273)
			r2 = fma(4.4545461688160914, r5, 2.9700000286102295)
			r5 = (r3 + (-0.40999999642372131))
			r13 = (r3 + (-0.28999999165534973))
			r14 = (r10 < 0.0)
			r15 = (r14 and 1.0 or 0.0)
			r14 = fma(1.7499998603016107, r5, 3.7799999713897705)
			r16 = fma((-0.44668690368578373), r5, 2.0399999618530273)
			r17 = fma(1.7499998603016107, r5, 3.7799999713897705)
			r5 = fma(2.6666660043928623, r13, 3.4600000381469727)
			r18 = fma(3.2258330493834397, r13, 1.6528999805450439)
			r19 = fma(2.6666660043928623, r13, 3.4600000381469727)
			r13 = (r3 >= 0)
			r20 = (r13 and 1.0 or 0.0)
			r13 = (r3 + 0)
			r21 = (r10 > 0.0)
			r10 = (r21 and 1.0 or 0.0)
			r21 = (r6 + r8)
			r22 = (r3 >= 0.079999998211860657)
			r23 = (r22 and 1.0 or 0.0)
			r22 = fma(r20, (-1), 1)
			r24 = fma(r20, 0, 0)
			r25 = fma(r20, (-1), 1)
			r26 = fma(r13, 15.250000698491947, 1)
			r27 = (0.0 - r15)
			r15 = (r27 + r10)
			r27 = (0.0 - r23)
			r10 = fma(r20, r27, r20)
			r27 = (r6 + r11)
			r20 = (r8 * 2.0)
			r28 = (r11 + r8)
			r29 = floor(r20)
			r20 = fma(r26, r10, r22)
			r26 = fma(r21, 0.5, (-0.5))
			r21 = fma(r27, 0.5, (-0.5))
			r27 = (r3 + (-0.079999998211860657))
			r22 = fma(r28, 0.5, (-0.5))
			r28 = (r26 * 0)
			r26 = A.InitRotateAttr[1]
			r30 = A.InitRotateAttr[2]
			r31 = A.InitRotateAttr[3]
			r32 = fma(r13, 8.9767502764631129, 0)
			r33 = fma(r13, 15.250000698491947, 1)
			r13 = (r3 + (-0.56999999284744263))
			r34 = (r21 * 0)
			r21 = fma(7.4999993294478067, r27, 2.2200000286102295)
			r35 = fma(5.7185990465939893, r27, 0.71814000606536865)
			r36 = fma(7.4999993294478067, r27, 2.2200000286102295)
			r27 = (r22 * 0)
			r22 = (r29 < 0.0)
			r37 = (r22 and 1.0 or 0.0)
			r22 = fma(r13, 0.81395325304818833, 4.059999942779541)
			r38 = (r29 > 0.0)
			r29 = (r38 and 1.0 or 0.0)
			r38 = fma(r13, (-0.53146522214581426), 1.9685300588607788)
			r39 = fma(r13, 0.81395325304818833, 4.059999942779541)
			r13 = fma(r34, 2.0, 0)
			r34 = (r15 * 0)
			r15 = fma(r27, 2.0, 0)
			r27 = (r3 >= 0.18000000715255737)
			r40 = (r27 and 1.0 or 0.0)
			r27 = fma(r28, 2.0, 0)
			r28 = fma(r32, r10, r24)
			r32 = (0.0 - r37)
			r37 = (r32 + r29)
			r32 = (r13 * r34)
			r29 = (r3 >= 0.28999999165534973)
			r24 = (r29 and 1.0 or 0.0)
			r29 = (0.0 - r40)
			r41 = fma(r23, r29, r23)
			r29 = fma(r33, r10, r25)
			r10 = (r4 * 0)
			r4 = (r37 * 0)
			r37 = fma(r32, (-2.0), r13)
			r32 = (r34 * r26)
			r34 = fma(r21, r41, r20)
			r21 = (0.0 - r24)
			r20 = fma(r40, r21, r40)
			r21 = fma(r36, r41, r29)
			r36 = (r3 >= 0.40999999642372131)
			r29 = (r36 and 1.0 or 0.0)
			r36 = fma(r35, r41, r28)
			r35 = (r15 * r4)
			r41 = (r27 * r10)
			r28 = fma(r32, (-2.0), r26)
			r26 = fma(r12, r20, r34)
			r12 = A.ScaleAttr[2]
			r34 = fma(r2, r20, r21)
			r21 = (r4 * r30)
			r4 = (r10 * r31)
			r10 = (0.0 - r29)
			r2 = fma(r24, r10, r24)
			r10 = (r3 >= 0.56999999284744263)
			r24 = (r10 and 1.0 or 0.0)
			r10 = fma(r9, r20, r36)
			r20 = fma(r35, (-2.0), r15)
			r35 = fma(r21, (-2.0), r30)
			r30 = fma(r4, (-2.0), r31)
			r31 = fma(r5, r2, r26)
			r26 = (r8 + (-0.5))
			r8 = (0.0 - r24)
			r5 = fma(r29, r8, r29)
			r29 = fma(r19, r2, r34)
			r19 = fma(r18, r2, r10)
			r2 = (r3 >= 1)
			r3 = (r2 and 1.0 or 0.0)
			r2 = (r6 + (-0.5))
			r6 = fma(r26, 6.2831854820251465, r30)
			r30 = fma(r14, r5, r31)
			r31 = fma(r17, r5, r29)
			r17 = fma(r41, (-2.0), r27)
			r41 = fma(r16, r5, r19)
			r16 = (0.0 - r3)
			r5 = fma(r24, r16, r24)
			r24 = (r11 + (-0.5))
			r11 = fma(r2, 1.0471975803375244, r28)
			r2 = (r1 + D[2][4])
			r28 = fma(r17, r1, r6)
			r17 = A.ScaleAttr[4]
			r6 = fma(r38, r5, r41)
			r41 = fma(r24, 0, r35)
			r35 = fma(r37, r1, r11)
			r11 = fma(r22, r5, r30)
			r22 = fma(r39, r5, r31)
			r5 = A.ScaleAttr[3]
			r31 = fma(r3, 1.7400000095367432, r6)
			r6 = fma(r20, r1, r41)
			r41 = fma(r3, 4.4099998474121094, r11)
			r11 = cos(r35)
			r20 = A.LocalPosAttr[1]
			r1 = A.LocalPosAttr[2]
			r39 = A.LocalPosAttr[3]
			r30 = (r31 * r12)
			r31 = sin(r35)
			r35 = fma(r3, 4.4099998474121094, r22)
			r22 = cos(r28)
			r3 = sin(r28)
			r28 = A.LocalVecAttr[1]
			r12 = A.LocalVecAttr[2]
			r37 = A.LocalVecAttr[3]
			r24 = (r7 * r41)
			r41 = sin(r6)
			r7 = cos(r6)
			K[24] = (r30 * D[3][3])
			K[20] = (r24 * D[3][2])
			r24 = (r31 * r22)
			r30 = (r11 * r3)
			r6 = (r35 * r5)
			r35 = (r3 * r31)
			r5 = (r11 * r22)
			r38 = (0.0 - r30)
			K[14] = fma(r41, r24, r38)
			r38 = ((-0.15200313166341733) * r2)
			r16 = exp2(r38)
			r38 = fma((-9.4912190572137671), r16, 9.4912190572137671)
			r16 = (0.0 - r38)
			r38 = (r16 + r2)
			r16 = (r38 * 9.9999976158147774)
			r38 = (r16 * 0)
			r16 = (r38 * 0)
			r19 = (r38 * (-1))
			r27 = (r38 * 0)
			r38 = ((-0.15200313166341733) * r2)
			r2 = exp2(r38)
			r38 = fma(r2, (-9.9999976158147774), 9.9999976158147774)
			K[16] = (r6 * D[3][4])
			K[18] = (r7 * r22)
			K[19] = fma(r41, r35, r5)
			r22 = fma(r38, r28, r16)
			r16 = fma(r38, r12, r19)
			r19 = fma(r38, r37, r27)
			K[30] = fma(r41, r5, r35)
			K[26] = (r7 * r3)
			K[25] = (r7 * r31)
			r31 = (0.0 - r24)
			K[7] = fma(r41, r30, r31)
			r31 = fma(r22, r17, r20)
			r22 = fma(r16, r17, r1)
			r16 = fma(r19, r17, r39)
			K[11] = (r7 * r11)
			K[13] = (0.0 - r41)
			r41 = (r31 * D[4][1])
			r11 = (r31 * D[6][1])
			r7 = (r31 * D[5][1])
			r31 = fma(r22, D[4][2], r41)
			r41 = fma(r22, D[6][2], r11)
			r11 = fma(r22, D[5][2], r7)
			r22 = fma(r16, D[4][3], r31)
			r31 = fma(r16, D[5][3], r11)
			K[28] = (r22 + D[4][4])
			r22 = fma(r16, D[6][3], r41)
			K[9] = (r31 + D[5][4])
			K[15] = (r22 + D[6][4])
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
			r4 = 1
			r3 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0.30000001192092896, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[24] * r8)
			r8 = (K[20] * r6)
			r6 = (r5 * K[14])
			r9 = (K[16] * r7)
			r7 = (r5 * K[19])
			r10 = fma(r8, K[18], r6)
			r6 = fma(r8, K[26], r7)
			r7 = fma(K[30], r9, r10)
			r10 = (r5 * K[25])
			r11 = (0.0 * r5)
			r5 = fma(K[7], r9, r6)
			r6 = (0.0 + r7)
			r7 = fma(r8, K[13], r10)
			r10 = fma(0.0, r8, r11)
			r8 = (0.0 + r5)
			r5 = (r6 * K[29])
			r11 = fma(K[11], r9, r7)
			r7 = (r6 * K[8])
			r12 = fma(r8, K[23], r5)
			r5 = (0.0 + r11)
			r11 = fma(0.0, r9, r10)
			r10 = (r6 * K[27])
			r6 = fma(r8, K[22], r7)
			r7 = fma(r5, K[21], r12)
			r12 = (r11 + 1.0)
			r11 = fma(r8, K[17], r10)
			r8 = fma(r5, K[12], r6)
			r6 = fma(K[28], r12, r7)
			r7 = fma(r5, K[10], r11)
			r11 = fma(K[9], r12, r8)
			r8 = (r6 * W[0][1])
			r5 = (r6 * W[2][1])
			r10 = fma(K[15], r12, r7)
			r7 = (r6 * W[1][1])
			r12 = (r6 * W[9][1])
			r9 = fma(r11, W[0][2], r8)
			r8 = fma(r11, W[2][2], r5)
			r5 = fma(r11, W[1][2], r7)
			r7 = (r6 * W[3][1])
			r13 = fma(r11, W[9][2], r12)
			r12 = fma(r10, W[0][3], r9)
			r9 = fma(r10, W[2][3], r8)
			r8 = fma(r10, W[1][3], r5)
			r5 = fma(r11, W[3][2], r7)
			r7 = fma(r10, W[9][3], r13)
			r13 = (r12 + W[0][4])
			r12 = (r9 + W[2][4])
			r9 = (r8 + W[1][4])
			r8 = fma(r10, W[3][3], r5)
			r5 = (r7 + W[9][4])
			r7 = (r13 * W[7][1])
			r14 = (r12 + 0.05000000074505806)
			r12 = (r13 * W[6][1])
			r13 = (r8 + W[3][4])
			r8 = fma(r9, W[7][2], r7)
			r7 = fma(r9, W[6][2], r12)
			r12 = (r6 * W[8][1])
			r9 = fma(r14, W[7][3], r8)
			r8 = (r6 * W[11][1])
			r6 = fma(r14, W[6][3], r7)
			r14 = fma(r11, W[8][2], r12)
			r12 = fma(r13, W[7][4], r9)
			r9 = fma(r11, W[11][2], r8)
			r8 = (1.0 / r12)
			r12 = fma(r13, W[6][4], r6)
			r13 = fma(r10, W[8][3], r14)
			r14 = fma(r10, W[11][3], r9)
			r10 = (r13 + W[8][4])
			r13 = (r14 + W[11][4])
			r14 = (r12 * r8)
			r8 = (r14 * r13)
			r2 = r10
			r3 = r5
			r1 = r8
			r4 = r13
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

