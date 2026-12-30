-- oink.industries
-- lua source: lua/zarev/vp/za0542/ew0542_bullet__fb_ura.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44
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
			r9 = A.ScaleAttr[1]
			r10 = sqrt(r8)
			r11 = (r6 > 0.0)
			r6 = (r2 > 0.0)
			r2 = (r10 > 0.0)
			r10 = mn(0.0, r4)
			if r11 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r11) then
				r12 = 0
			end
			K[28] = r12
			if r6 then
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
			r8 = (r10 + (-0.0))
			r10 = clamp(r8, 0.0, 1.0)
			if (not r6) then
				r7 = 0
			end
			K[11] = r7
			if (not r2) then
				r5 = 0
			end
			K[17] = r5
			r8 = (r10 + r9)
			if r11 then
				r10 = (r12 * D[8][1])
				K[30] = r10
			else
				K[30] = 0
			end
			if r11 then
				r10 = (r12 * D[9][1])
				K[31] = r10
			else
				K[31] = 0
			end
			if r6 then
				r10 = (r7 * D[8][2])
				K[24] = r10
			else
				K[24] = 0
			end
			if r6 then
				r10 = (r7 * D[9][2])
				K[7] = r10
			else
				K[7] = 0
			end
			if r2 then
				r10 = (r5 * D[8][3])
				r9 = r10
			else
				r9 = 0
			end
			K[21] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[12] = r9
			else
				K[12] = 0
			end
			if r11 then
				r11 = (r12 * D[10][1])
				K[28] = r11
			end
			if r6 then
				r6 = (r7 * D[10][2])
				K[11] = r6
			end
			if r2 then
				r6 = (r5 * D[10][3])
				K[17] = r6
			end
			if (not r2) then
				K[21] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r5 = (r4 + r2)
			r7 = (r2 + r6)
			r11 = (r4 + r6)
			r12 = fma(r5, 0.5, (-0.5))
			r5 = fma(r7, 0.5, (-0.5))
			r7 = fma(r11, 0.5, (-0.5))
			r11 = (r3 + 0)
			r9 = (r4 * 2.0)
			r10 = floor(r9)
			r9 = fma(r11, 9.500000093132261, 0)
			r13 = fma(r11, 1.0499999161809666, 1)
			r14 = fma(r11, 9.500000093132261, 0)
			r11 = (r2 * 2.0)
			r15 = (r10 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = (r10 > 0.0)
			r10 = (r15 and 1.0 or 0.0)
			r15 = (r3 + (-0.079999998211860657))
			r17 = fma(3.8000003352761347, r15, 0.75999999046325684)
			r18 = fma(1.025000237487262, r15, 1.0839999914169312)
			r19 = fma(3.8000003352761347, r15, 0.75999999046325684)
			r15 = floor(r11)
			r11 = (0.0 - r16)
			r16 = (r11 + r10)
			r11 = (r3 + (-0.15999999642372131))
			r10 = (r3 + (-0.27000001072883606))
			r20 = fma(0, r11, 1.0640000104904175)
			r21 = fma(0.59999978325586534, r11, 1.1660000085830688)
			r22 = fma(0, r11, 1.0640000104904175)
			r11 = fma((-2.0666667991214274), r10, 1.0640000104904175)
			r23 = fma(0.25599995231628608, r10, 1.2319999933242798)
			r24 = fma((-2.0666667991214274), r10, 1.0640000104904175)
			r10 = (r6 * 2.0)
			r25 = (r15 < 0.0)
			r26 = (r25 and 1.0 or 0.0)
			r25 = floor(r10)
			r10 = (r15 > 0.0)
			r15 = (r10 and 1.0 or 0.0)
			r10 = (r3 + (-0.37000000476837158))
			r27 = (r3 + (-0.33000001311302185))
			r28 = (r3 + (-0.43999999761581421))
			r29 = fma((-1.2857140424299964), r10, 0.70999997854232788)
			r30 = fma(0.1212852465716682, r10, 1.2680000066757202)
			r31 = fma((-1.2857140424299964), r10, 0.70999997854232788)
			r10 = fma((-5.7500016763809843), r27, 0.93999999761581421)
			r32 = fma(0.51600049769888767, r27, 1.2473599910736084)
			r33 = fma((-5.7500016763809843), r27, 0.93999999761581421)
			r27 = (r3 >= 0)
			r34 = (r27 and 1.0 or 0.0)
			r27 = fma(r28, 0.97500000266092157, 0.62000000476837158)
			r35 = fma(r28, 0.13841071240216191, 1.2764899730682373)
			r36 = fma(r28, 0.97500000266092157, 0.62000000476837158)
			r28 = (r25 < 0.0)
			r37 = (r28 and 1.0 or 0.0)
			r28 = (r25 > 0.0)
			r25 = (r28 and 1.0 or 0.0)
			r28 = (r3 >= 0.079999998211860657)
			r38 = (r28 and 1.0 or 0.0)
			r28 = fma(r34, (-1), 1)
			r39 = (0.0 - r26)
			r26 = (r39 + r15)
			r15 = fma(r34, 0, 0)
			r39 = (0.0 - r37)
			r37 = (r39 + r25)
			r39 = fma(r34, 0, 0)
			r25 = (0.0 - r38)
			r40 = fma(r34, r25, r34)
			r34 = (r5 * 0)
			r5 = (r12 * 0)
			r12 = (r7 * 0)
			r7 = (r3 >= 0.15999999642372131)
			r25 = (r7 and 1.0 or 0.0)
			r7 = fma(r13, r40, r28)
			r28 = fma(r14, r40, r15)
			r14 = fma(r34, 2.0, 0.087266460061073303)
			r34 = fma(r5, 2.0, 0)
			r5 = fma(r9, r40, r39)
			r9 = A.InitRotateAttr[1]
			r39 = A.InitRotateAttr[2]
			r40 = A.InitRotateAttr[3]
			r15 = (0.0 - r25)
			r13 = fma(r38, r15, r38)
			r15 = (r26 * 0)
			r26 = (r3 >= 0.27000001072883606)
			r38 = (r26 and 1.0 or 0.0)
			r26 = (r37 * 0)
			r37 = fma(r17, r13, r5)
			r17 = (0.0 - r38)
			r5 = fma(r25, r17, r25)
			r17 = fma(r18, r13, r7)
			r7 = (r16 * 0)
			r16 = fma(r19, r13, r28)
			r13 = (r34 * r15)
			r28 = (r14 * r26)
			r19 = fma(r12, 2.0, 0)
			r12 = fma(r20, r5, r37)
			r37 = fma(r21, r5, r17)
			r21 = A.ScaleAttr[4]
			r17 = fma(r22, r5, r16)
			r16 = fma(r13, (-2.0), r34)
			r13 = A.LocalVecAttr[1]
			r34 = A.LocalVecAttr[2]
			r5 = A.LocalVecAttr[3]
			r22 = fma(r28, (-2.0), r14)
			r28 = A.LocalPosAttr[1]
			r14 = A.LocalPosAttr[2]
			r20 = A.LocalPosAttr[3]
			r18 = (r1 + D[2][4])
			r25 = (r3 >= 0.33000001311302185)
			r41 = (r25 and 1.0 or 0.0)
			r25 = (r19 * r7)
			r42 = (r7 * r40)
			r7 = (r26 * r39)
			r26 = (r15 * r9)
			r15 = (r18 * r18)
			r43 = (0.0 - r41)
			r44 = fma(r38, r43, r38)
			r38 = fma(r25, (-2.0), r19)
			r19 = fma(r42, (-2.0), r40)
			r40 = fma(r7, (-2.0), r39)
			r39 = (r3 >= 0.37000000476837158)
			r7 = (r39 and 1.0 or 0.0)
			r39 = (r15 * 0)
			r15 = fma(r11, r44, r12)
			r12 = fma(r24, r44, r17)
			r24 = fma(r23, r44, r37)
			r44 = fma(r26, (-2.0), r9)
			r9 = (r4 + (-0.5))
			r4 = (r39 * 0.5)
			r26 = (r4 * (-1))
			r4 = (r39 * 0.5)
			r23 = (r4 * 0)
			r4 = (0.0 - r7)
			r37 = fma(r41, r4, r41)
			r41 = (r2 + (-0.5))
			r2 = (r6 + (-0.5))
			r6 = (r39 * 0.5)
			r39 = (r6 * 0)
			r6 = fma(r9, 0, r44)
			r9 = (r3 >= 0.43999999761581421)
			r44 = (r9 and 1.0 or 0.0)
			r9 = fma(r18, r13, r39)
			r39 = fma(r18, r34, r26)
			r34 = A.ScaleAttr[2]
			r26 = fma(r32, r37, r24)
			r32 = A.ScaleAttr[3]
			r24 = (0.0 - r44)
			r13 = fma(r7, r24, r7)
			r24 = (r3 >= 1)
			r3 = (r24 and 1.0 or 0.0)
			r24 = fma(r10, r37, r15)
			r10 = fma(r33, r37, r12)
			r33 = fma(r41, 6.2831854820251465, r40)
			r40 = fma(r2, 0, r19)
			r2 = fma(r30, r13, r26)
			r26 = (0.0 - r3)
			r30 = fma(r44, r26, r44)
			r26 = fma(r29, r13, r24)
			r24 = fma(r31, r13, r10)
			r31 = fma(r9, r21, r28)
			r9 = fma(r22, r1, r33)
			r33 = fma(r16, r1, r6)
			r6 = fma(r35, r30, r2)
			r35 = fma(r27, r30, r26)
			r27 = fma(r38, r1, r40)
			r38 = fma(r18, r5, r23)
			r23 = fma(r36, r30, r24)
			r24 = (r31 * D[6][1])
			r30 = fma(r3, 1.3539999723434448, r6)
			r6 = (r31 * D[4][1])
			r36 = fma(r39, r21, r14)
			r39 = (r31 * D[5][1])
			r31 = fma(r3, 1.1660000085830688, r35)
			r35 = fma(r3, 1.1660000085830688, r23)
			r23 = (r30 * r34)
			r30 = fma(r38, r21, r20)
			r38 = fma(r36, D[6][2], r24)
			r24 = cos(r27)
			r20 = sin(r27)
			r27 = fma(r36, D[4][2], r6)
			r6 = sin(r33)
			r21 = fma(r36, D[5][2], r39)
			r39 = cos(r33)
			r33 = (r8 * r31)
			r31 = cos(r9)
			K[13] = (r23 * D[3][3])
			r23 = sin(r9)
			r9 = (r35 * r32)
			K[16] = (r33 * D[3][2])
			K[18] = (r9 * D[3][4])
			r9 = fma(r30, D[6][3], r38)
			K[20] = (r24 * r6)
			K[19] = (r24 * r39)
			r38 = (r39 * r31)
			r33 = (r6 * r23)
			K[27] = (r24 * r31)
			K[26] = (0.0 - r20)
			r35 = (r6 * r31)
			r31 = (r39 * r23)
			r39 = fma(r30, D[4][3], r27)
			K[29] = (r24 * r23)
			r24 = fma(r30, D[5][3], r21)
			K[8] = fma(r20, r38, r33)
			K[25] = fma(r20, r33, r38)
			r38 = (0.0 - r35)
			K[9] = fma(r20, r31, r38)
			r38 = (0.0 - r31)
			K[10] = fma(r20, r35, r38)
			K[23] = (r39 + D[4][4])
			K[22] = (r24 + D[5][4])
			K[15] = (r9 + D[6][4])
			K[14] = (0.0 - W[19][3])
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[13] * r5)
			r5 = (K[16] * r8)
			r8 = (r6 * K[26])
			r9 = (K[18] * r7)
			r7 = (r6 * K[19])
			r10 = fma(r5, K[27], r8)
			r8 = (r6 * K[20])
			r11 = fma(r5, K[8], r7)
			r7 = fma(K[29], r9, r10)
			r10 = (0.0 * r6)
			r6 = fma(r5, K[10], r8)
			r8 = fma(K[9], r9, r11)
			r11 = (0.0 + r7)
			r7 = fma(0.0, r5, r10)
			r10 = fma(K[25], r9, r6)
			r6 = (0.0 + r8)
			r8 = (r11 * K[30])
			r5 = (r11 * K[31])
			r12 = fma(0.0, r9, r7)
			r9 = (0.0 + r10)
			r10 = fma(r6, K[24], r8)
			r8 = fma(r6, K[7], r5)
			r5 = (r11 * K[28])
			r11 = (r12 + 1.0)
			r12 = fma(r9, K[21], r10)
			r10 = fma(r9, K[12], r8)
			r8 = fma(r6, K[11], r5)
			r5 = fma(K[23], r11, r12)
			r12 = fma(K[22], r11, r10)
			r10 = fma(r9, K[17], r8)
			r9 = (r5 * W[10][1])
			r8 = (r5 * W[9][1])
			r6 = (r5 * W[11][1])
			r7 = (r5 * W[8][1])
			r5 = fma(K[15], r11, r10)
			r10 = fma(r12, W[10][2], r9)
			r9 = fma(r12, W[9][2], r8)
			r8 = fma(r12, W[11][2], r6)
			r6 = fma(r12, W[8][2], r7)
			r12 = fma(r5, W[10][3], r10)
			r10 = fma(r5, W[9][3], r9)
			r9 = fma(r5, W[11][3], r8)
			r8 = fma(r5, W[8][3], r6)
			r6 = (r12 + W[10][4])
			r12 = (r10 + W[9][4])
			r10 = (r9 + W[11][4])
			r9 = (r8 + W[8][4])
			r8 = (r6 + K[14])
			r2 = r9
			r3 = r12
			r1 = r8
			r4 = r10
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

