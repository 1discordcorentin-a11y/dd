-- oink.industries
-- lua source: lua/zarev/vp/za0247/ew0247_impact__smoke_burst.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42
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
		K[5] = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r1 = trunc(r3)
		r3 = toint(r1)
		K[6] = (K[5] >= r3)
		K[7] = (not K[6])
		if K[6] then
			r1 = W[18][2]
		else
			r1 = 0
		end
		if K[6] then
			r2 = (r1 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[7]) then
		else
			r2 = A.RandomAttr[1]
			r1 = A.ScaleAttr[1]
			r4 = (D[8][1] * D[8][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = (D[9][1] * D[9][1])
			r7 = fma(D[10][2], D[10][2], r4)
			r4 = fma(D[9][2], D[9][2], r6)
			r6 = fma(D[8][3], D[8][3], r5)
			r5 = sqrt(r6)
			r8 = mn(0.0, r2)
			r9 = fma(D[9][3], D[9][3], r4)
			r4 = fma(D[10][3], D[10][3], r7)
			r7 = sqrt(r9)
			r10 = (r8 + (-0.0))
			r8 = clamp(r10, 0.0, 1.0)
			r10 = sqrt(r4)
			r11 = (r5 > 0.0)
			r5 = (r8 + r1)
			r1 = (r7 > 0.0)
			if r11 then
				r7 = rsq(r6)
				r6 = r7
			else
				r6 = 0
			end
			r7 = (r10 > 0.0)
			r10 = r6
			if (not r11) then
				r10 = 0
			end
			K[8] = r10
			if r1 then
				r6 = rsq(r9)
				r9 = r6
			else
				r9 = 0
			end
			r6 = r9
			if r7 then
				r9 = rsq(r4)
				r4 = r9
			else
				r4 = 0
			end
			r9 = r4
			if r11 then
				r4 = (r10 * D[8][1])
				K[13] = r4
			else
				K[13] = 0
			end
			if r11 then
				r4 = (r10 * D[9][1])
				K[45] = r4
			else
				K[45] = 0
			end
			if r11 then
				r11 = (r10 * D[10][1])
				K[8] = r11
			end
			if (not r1) then
				r6 = 0
			end
			K[35] = r6
			if (not r7) then
				r9 = 0
			end
			K[49] = r9
			if r1 then
				r11 = (r6 * D[8][2])
				K[14] = r11
			else
				K[14] = 0
			end
			if r1 then
				r11 = (r6 * D[9][2])
				K[30] = r11
			else
				K[30] = 0
			end
			if r7 then
				r11 = (r9 * D[8][3])
				K[36] = r11
			else
				K[36] = 0
			end
			if r7 then
				r11 = (r9 * D[9][3])
				K[10] = r11
			else
				K[10] = 0
			end
			if r1 then
				r1 = (r6 * D[10][2])
				K[35] = r1
			end
			if r7 then
				r7 = (r9 * D[10][3])
				K[49] = r7
			end
			r7 = (1.0 / r3)
			r3 = (K[5] * r7)
			r7 = A.RandomAttr[2]
			r9 = A.RandomAttr[3]
			r1 = (r2 + r7)
			r6 = (r7 + r9)
			r11 = (r2 + r9)
			r10 = fma(r1, 0.5, (-0.5))
			r1 = fma(r6, 0.5, (-0.5))
			r6 = fma(r11, 0.5, (-0.5))
			r11 = (r2 * 2.0)
			r4 = floor(r11)
			r11 = (r4 < 0.0)
			r8 = (r11 and 1.0 or 0.0)
			r11 = (r4 > 0.0)
			r4 = (r11 and 1.0 or 0.0)
			r11 = (r3 + 0)
			r12 = (0.0 - r8)
			r8 = (r12 + r4)
			r12 = (r3 + (-0.079999998211860657))
			r4 = fma(r11, 15.250000698491947, 1)
			r13 = fma(r11, 8.9767502764631129, 0)
			r14 = fma(r11, 15.250000698491947, 1)
			r11 = (r3 + (-0.28999999165534973))
			r15 = (r3 + (-0.40999999642372131))
			r16 = fma(7.4999993294478067, r12, 2.2200000286102295)
			r17 = fma(5.7185990465939893, r12, 0.71814000606536865)
			r18 = fma(7.4999993294478067, r12, 2.2200000286102295)
			r12 = fma(2.6666660043928623, r11, 3.4600000381469727)
			r19 = fma(3.2258330493834397, r11, 1.6528999805450439)
			r20 = fma(2.6666660043928623, r11, 3.4600000381469727)
			r11 = (r7 * 2.0)
			r21 = floor(r11)
			r11 = fma(1.7499998603016107, r15, 3.7799999713897705)
			r22 = fma((-0.44668690368578373), r15, 2.0399999618530273)
			r23 = fma(1.7499998603016107, r15, 3.7799999713897705)
			r15 = (r9 * 2.0)
			r24 = floor(r15)
			r15 = (r3 + (-0.18000000715255737))
			r25 = (r3 + (-0.56999999284744263))
			r26 = (r3 >= 0)
			r27 = (r26 and 1.0 or 0.0)
			r26 = (K[5] * (-0.10469736757103847))
			r28 = fma(4.4545461688160914, r15, 2.9700000286102295)
			r29 = fma(3.2990915438065751, r15, 1.2899999618530273)
			r30 = fma(4.4545461688160914, r15, 2.9700000286102295)
			r15 = (r3 >= 0.079999998211860657)
			r31 = (r15 and 1.0 or 0.0)
			r15 = (r10 * 0)
			r10 = (r1 * 0)
			r1 = (r6 * 0)
			r6 = A.InitRotateAttr[1]
			r32 = A.InitRotateAttr[2]
			r33 = A.InitRotateAttr[3]
			r34 = fma(0.81395325304818833, r25, 4.059999942779541)
			r35 = (r21 < 0.0)
			r36 = (r35 and 1.0 or 0.0)
			r35 = fma((-0.53146522214581426), r25, 1.9685300588607788)
			r37 = (r21 > 0.0)
			r21 = (r37 and 1.0 or 0.0)
			r37 = fma(0.81395325304818833, r25, 4.059999942779541)
			r25 = (r24 < 0.0)
			r38 = (r25 and 1.0 or 0.0)
			r25 = fma(r27, (-1), 1)
			r39 = (r24 > 0.0)
			r24 = (r39 and 1.0 or 0.0)
			r39 = fma(r27, 0, 0)
			r40 = fma(r27, (-1), 1)
			r41 = (0.0 - r31)
			r42 = fma(r27, r41, r27)
			r27 = (0.0 - r36)
			r36 = (r27 + r21)
			r27 = exp2(r26)
			r26 = (r3 >= 0.18000000715255737)
			r21 = (r26 and 1.0 or 0.0)
			r26 = (0.0 - r38)
			r38 = (r26 + r24)
			r26 = (r3 >= 0.28999999165534973)
			r24 = (r26 and 1.0 or 0.0)
			r26 = fma(r14, r42, r40)
			r14 = fma(r4, r42, r25)
			r4 = (0.0 - r21)
			r25 = fma(r31, r4, r31)
			r31 = fma(r13, r42, r39)
			r13 = (0.0 - r24)
			r39 = fma(r21, r13, r21)
			r13 = (r38 * 0)
			r38 = fma(r15, 2.0, 0)
			r15 = (r36 * 0)
			r36 = fma(r18, r25, r26)
			r18 = fma(r16, r25, r14)
			r16 = fma(r17, r25, r31)
			r17 = fma(r10, 2.0, 0)
			r10 = fma(r1, 2.0, 0)
			r1 = (r38 * r15)
			r25 = fma(r30, r39, r36)
			r30 = (r8 * 0)
			r8 = (r3 >= 0.40999999642372131)
			r36 = (r8 and 1.0 or 0.0)
			r8 = (r15 * r6)
			r15 = fma(r29, r39, r16)
			r29 = A.ScaleAttr[3]
			r16 = fma(r1, (-2.0), r38)
			r1 = (r17 * r13)
			r38 = (r10 * r30)
			r31 = (0.0 - r36)
			r14 = fma(r24, r31, r24)
			r24 = (r13 * r32)
			r13 = (r30 * r33)
			r30 = fma(r8, (-2.0), r6)
			r6 = fma(r28, r39, r18)
			r28 = fma(r38, (-2.0), r10)
			r10 = (r3 >= 0.56999999284744263)
			r38 = (r10 and 1.0 or 0.0)
			r10 = fma(r19, r14, r15)
			r15 = (r3 >= 1)
			r3 = (r15 and 1.0 or 0.0)
			r15 = fma(r24, (-2.0), r32)
			r32 = fma(r13, (-2.0), r33)
			r33 = (r9 + (-0.5))
			r9 = fma(r12, r14, r6)
			r12 = (0.0 - r38)
			r6 = fma(r36, r12, r36)
			r36 = (r2 + (-0.5))
			r2 = fma(r20, r14, r25)
			r25 = (r7 + (-0.5))
			r7 = fma(r27, (-14.285715745420021), 14.285715745420021)
			r27 = fma(r33, 0, r32)
			r32 = fma(r11, r6, r9)
			r11 = (0.0 - r3)
			r9 = fma(r38, r11, r38)
			r11 = fma(r36, 0, r30)
			r30 = fma(r1, (-2.0), r17)
			r17 = fma(r25, 0, r15)
			r15 = fma(r22, r6, r10)
			r10 = fma(r23, r6, r2)
			r23 = fma(r34, r9, r32)
			r34 = (K[5] + D[2][4])
			r32 = fma(r16, r7, r11)
			r16 = A.ScaleAttr[2]
			r11 = fma(r30, r7, r17)
			r30 = fma(r35, r9, r15)
			r35 = fma(r37, r9, r10)
			K[17] = A.LocalVecAttr[1]
			K[37] = A.LocalVecAttr[2]
			K[31] = A.LocalVecAttr[3]
			r9 = fma(r28, r7, r27)
			r7 = fma(r3, 4.4099998474121094, r23)
			r23 = (r34 * r34)
			r27 = fma(r3, 1.7400000095367432, r30)
			r30 = cos(r32)
			r28 = fma(r3, 4.4099998474121094, r35)
			r3 = sin(r32)
			r32 = (r5 * r7)
			r7 = cos(r9)
			r5 = (r23 * 0)
			K[41] = sin(r9)
			r9 = (r28 * r29)
			r29 = sin(r11)
			r28 = cos(r11)
			K[38] = (r32 * D[3][2])
			r32 = (r5 * 0.5)
			r11 = (r32 * (-1))
			r32 = (r5 * 0.5)
			r23 = (r32 * 0)
			K[47] = (r9 * D[3][4])
			r9 = (r5 * 0.5)
			r5 = (r9 * 0)
			r9 = (r27 * r16)
			r27 = A.ScaleAttr[4]
			r16 = A.LocalPosAttr[1]
			r32 = A.LocalPosAttr[2]
			r35 = A.LocalPosAttr[3]
			r10 = (r3 * r28)
			K[34] = (r7 * r28)
			r37 = (r30 * r28)
			r28 = (r30 * r29)
			r15 = (r3 * r29)
			K[48] = (r9 * D[3][3])
			K[39] = (r7 * r30)
			K[42] = (r7 * r3)
			r3 = (r7 * r29)
			r29 = fma(r34, K[17], r5)
			K[46] = fma(K[41], r37, r15)
			r5 = (0.0 - r28)
			K[50] = fma(K[41], r10, r5)
			r5 = (0.0 - r10)
			r10 = fma(K[41], r28, r5)
			r5 = fma(r34, K[37], r11)
			K[9] = (0.0 - r3)
			r3 = fma(K[41], r15, r37)
			r37 = fma(r29, r27, r16)
			r16 = fma(r34, K[31], r23)
			K[11] = (0.0 - r10)
			r10 = fma(r5, r27, r32)
			r32 = (r37 * D[4][1])
			K[12] = (0.0 - r3)
			r3 = (r37 * D[6][1])
			r34 = (r37 * D[5][1])
			r37 = fma(r16, r27, r35)
			K[15] = fma(r10, D[4][2], r32)
			r32 = fma(r10, D[6][2], r3)
			r3 = fma(r10, D[5][2], r34)
			r34 = fma(r37, D[4][3], K[15])
			r10 = fma(r37, D[6][3], r32)
			r32 = fma(r37, D[5][3], r3)
			r3 = (K[5] * K[5])
			K[26] = (r34 + D[4][4])
			K[27] = (r10 + D[6][4])
			K[28] = (r32 + D[5][4])
			r32 = (r3 * 0)
			r3 = (K[5] < 0.0010000000474974513)
			r10 = (r32 * 0.5)
			r34 = (r10 * (-1))
			r10 = (r32 * 0.5)
			r37 = (r10 * 0)
			r10 = (r32 * 0.5)
			r32 = (r10 * 0)
			K[40] = (0.0 - K[26])
			r10 = fma(K[5], K[17], r32)
			r32 = fma(K[5], K[37], r34)
			K[43] = (0.0 - K[28])
			r34 = fma(K[5], K[31], r37)
			K[32] = r10
			K[25] = r32
			K[24] = r34
			if r3 then
				r3 = (K[17] * K[17])
				r34 = fma(K[37], K[37], r3)
				r3 = fma(K[31], K[31], r34)
				r34 = rsq(r3)
				r3 = (r34 * K[37])
				r32 = (r34 * K[17])
				r10 = (r34 * K[31])
				r34 = fma(r3, (-0.0010000000474974513), r5)
				r3 = fma(r32, (-0.0010000000474974513), r29)
				r32 = fma(r10, (-0.0010000000474974513), r16)
				K[32] = r3
				K[25] = r34
				K[24] = r32
			end
			K[33] = (0.0 - K[27])
			r32 = (0.0 - K[32])
			r34 = (r29 + r32)
			r29 = (0.0 - K[25])
			r32 = (r5 + r29)
			r29 = (0.0 - K[24])
			K[29] = (r16 + r29)
			r16 = (r34 * D[6][1])
			r29 = (r34 * D[5][1])
			r5 = (r34 * D[4][1])
			r34 = fma(r32, D[6][2], r16)
			r16 = fma(r32, D[5][2], r29)
			r29 = fma(r32, D[4][2], r5)
			r5 = fma(K[29], D[6][3], r34)
			K[23] = fma(K[29], D[5][3], r16)
			r16 = fma(K[29], D[4][3], r29)
			K[44] = (0.0 + r5)
			K[22] = (0.0 + K[23])
			K[21] = (0.0 + r16)
			r16 = (0.0 - W[17][1])
			r5 = (K[26] + r16)
			r16 = (0.0 - W[17][2])
			r29 = (K[28] + r16)
			K[20] = (0.0 - K[27])
			r16 = (r5 * r5)
			r5 = (0.0 - W[17][3])
			r34 = (K[27] + r5)
			r5 = fma(r29, r29, r16)
			K[19] = (0.0 - K[26])
			r16 = fma(r34, r34, r5)
			r5 = sqrt(r16)
			r16 = mn(r5, 3)
			K[18] = (r16 * 0.33333333333333331)
			K[16] = (0.0 - K[28])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27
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
		if K[6] then
			r1 = i2f(K[4])
		end
		if (not K[7]) then
			r2 = 0
			r4 = 1
			r3 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[47] * r7)
			r7 = (K[38] * r6)
			r6 = (0.0 - r5)
			r9 = (K[41] * r6)
			r6 = (K[48] * r8)
			r8 = (r5 * K[39])
			r10 = fma(r7, K[34], r9)
			r9 = (r5 * K[42])
			r11 = fma(r7, K[46], r8)
			r8 = fma(r6, K[9], r10)
			r10 = fma(r7, K[50], r9)
			r9 = fma(r6, K[11], r11)
			r11 = (0.0 + r8)
			r8 = (0.0 * r5)
			r5 = fma(r6, K[12], r10)
			r10 = (0.0 + r9)
			r9 = (r11 * K[8])
			r12 = (r11 * K[13])
			r13 = (r11 * K[45])
			r11 = fma(0.0, r7, r8)
			r8 = fma(r10, K[35], r9)
			r9 = (0.0 + r5)
			r5 = fma(r10, K[30], r13)
			r13 = fma(r10, K[14], r12)
			r12 = (0.0 - r6)
			r6 = fma(0.0, r12, r11)
			r11 = fma(r9, K[49], r8)
			r8 = fma(r9, K[10], r5)
			r5 = K[15]
			r12 = fma(r9, K[36], r13)
			r9 = (r6 + 1.0)
			r6 = fma(K[26], r9, r12)
			r12 = fma(K[27], r9, r11)
			r11 = fma(K[28], r9, r8)
			r8 = r12
			r9 = r6
			r13 = r11
			r10 = (K[40] + r6)
			r7 = (K[43] + r11)
			r14 = (r10 * r10)
			r15 = (K[33] + r12)
			r16 = fma(r7, r7, r14)
			r14 = fma(r15, r15, r16)
			r16 = sqrt(r14)
			r17 = (r16 > 0.0)
			r18 = K[29]
			r19 = K[23]
			r20 = r16
			r16 = K[21]
			r21 = K[22]
			r22 = K[44]
			if r17 then
				r17 = (0.0 < D[2][4])
				if r17 then
					r5 = D[2][4]
				end
				if r17 then
					r23 = (1.0 / r5)
					r18 = r23
				end
				r23 = r18
				if r17 then
					r5 = (K[21] * r18)
					r19 = r5
				end
				r5 = r19
				if r17 then
					r19 = (K[22] * r18)
					r20 = r19
				end
				r19 = r20
				if r17 then
					r20 = (K[44] * r18)
					r23 = r20
				end
				r20 = r23
				if (not r17) then
					r17 = (K[5] + 1.0)
					r23 = (r17 * r17)
					r18 = (r23 * 0)
					r23 = (r18 * 0.5)
					r24 = (r23 * (-1))
					r23 = (r18 * 0.5)
					r25 = (r23 * 0)
					r23 = (r18 * 0.5)
					r18 = (r23 * 0)
					r23 = fma(r17, K[17], r18)
					r18 = fma(r17, K[37], r24)
					r24 = (0.0 - K[32])
					r26 = (r23 + r24)
					r23 = fma(r17, K[31], r25)
					r25 = (0.0 - K[25])
					r17 = (r18 + r25)
					r25 = (r26 * D[6][1])
					r18 = (r26 * D[4][1])
					r24 = (r26 * D[5][1])
					r26 = (0.0 - K[24])
					r27 = (r23 + r26)
					r23 = fma(r17, D[6][2], r25)
					r25 = fma(r17, D[4][2], r18)
					r18 = fma(r17, D[5][2], r24)
					r17 = fma(r27, D[6][3], r23)
					r23 = fma(r27, D[4][3], r25)
					r25 = fma(r27, D[5][3], r18)
					r27 = (0.0 + r17)
					r17 = (0.0 + r23)
					r23 = (0.0 + r25)
					r16 = r17
					r21 = r23
					r22 = r27
					r5 = r17
					r20 = r27
					r19 = r23
				end
				r23 = (r16 * r16)
				r27 = rsq(r14)
				r14 = fma(r21, r21, r23)
				r23 = fma(r22, r22, r14)
				r14 = (r10 * r27)
				r10 = sqrt(r23)
				r17 = (r7 * r27)
				r7 = (r15 * r27)
				r15 = (r10 > 0.0)
				if r15 then
					r15 = (r5 * 0)
					r5 = rsq(r23)
					r23 = (r5 * r16)
					r16 = (r5 * r21)
					r21 = (r14 * r23)
					r23 = (r5 * r22)
					r22 = (r20 * 0)
					r20 = fma(r17, r16, r21)
					r17 = fma(r7, r23, r20)
					r7 = (r19 * 0)
					r19 = fma(r17, r15, r6)
					r6 = fma(r17, r7, r11)
					r11 = fma(r17, r22, r12)
					r8 = r11
					r9 = r19
					r13 = r6
				end
			end
			r6 = (K[20] + r8)
			r8 = (K[19] + r9)
			r9 = (K[16] + r13)
			r13 = fma(K[18], r8, K[26])
			r8 = fma(K[18], r9, K[28])
			r9 = fma(K[18], r6, K[27])
			r6 = (r13 * W[11][1])
			r19 = (r13 * W[10][1])
			r11 = (r13 * W[9][1])
			r12 = (r13 * W[8][1])
			r13 = fma(r8, W[11][2], r6)
			r6 = fma(r8, W[10][2], r19)
			r19 = fma(r8, W[9][2], r11)
			r11 = fma(r8, W[8][2], r12)
			r8 = fma(r9, W[11][3], r13)
			r13 = fma(r9, W[10][3], r6)
			r6 = fma(r9, W[9][3], r19)
			r19 = fma(r9, W[8][3], r11)
			r11 = (r8 + W[11][4])
			r8 = (r13 + W[10][4])
			r13 = (r6 + W[9][4])
			r6 = (r19 + W[8][4])
			r2 = r6
			r3 = r13
			r1 = r8
			r4 = r11
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

