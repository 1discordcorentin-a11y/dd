-- oink.industries
-- lua source: lua/zarev/vp/za0584/ew0584_whirlpool__vortex_op.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43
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
				K[28] = r6
			else
				K[28] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[22] = r6
			else
				K[22] = 0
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
			K[21] = r9
			if r2 then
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
				r11 = (r7 * D[10][2])
				K[11] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[10] = r11
			end
			if (not r2) then
				K[21] = 0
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
			r10 = (r3 + (-0.15999999642372131))
			r6 = (r9 < 0.0)
			r13 = (r6 and 1.0 or 0.0)
			r6 = (r9 > 0.0)
			r9 = (r6 and 1.0 or 0.0)
			r6 = (r3 + 0)
			r14 = (r2 * 2.0)
			r15 = floor(r14)
			r14 = (0.0 - r13)
			r13 = (r14 + r9)
			r9 = (r3 + (-0.079999998211860657))
			r14 = (r3 + (-0.33000001311302185))
			r16 = fma(r6, 9.500000093132261, 0)
			r17 = fma(r6, 1.0499999161809666, 1)
			r18 = fma(r6, 9.500000093132261, 0)
			r6 = (r11 * 2.0)
			r19 = (r3 + (-0.38999998569488525))
			r20 = floor(r6)
			r6 = fma(3.8000003352761347, r9, 0.75999999046325684)
			r21 = fma(1.025000237487262, r9, 1.0839999914169312)
			r22 = fma(3.8000003352761347, r9, 0.75999999046325684)
			r9 = (r3 + (-0.25999999046325684))
			r23 = fma(2.0000009934112, r14, 1.4600000381469727)
			r24 = fma(0.34400041723270408, r14, 1.2473599910736084)
			r25 = fma(2.0000009934112, r14, 1.4600000381469727)
			r14 = fma(1, r19, 1.5800000429153442)
			r26 = fma(0.065307436184055476, r19, 1.2680000066757202)
			r27 = fma(1, r19, 1.5800000429153442)
			r19 = fma(1.1428573861413285, r9, 1.3799999952316284)
			r28 = fma(0.2194284682760767, r9, 1.2319999933242798)
			r29 = fma(1.1428573861413285, r9, 1.3799999952316284)
			r9 = (r15 < 0.0)
			r30 = (r9 and 1.0 or 0.0)
			r9 = fma(3.1600000357627889, r10, 1.0640000104904175)
			r31 = (r15 > 0.0)
			r15 = (r31 and 1.0 or 0.0)
			r31 = (r3 + (-0.51999998092651367))
			r32 = fma(0.65999988675116816, r10, 1.1660000085830688)
			r33 = (r20 < 0.0)
			r34 = (r33 and 1.0 or 0.0)
			r33 = fma(3.1600000357627889, r10, 1.0640000104904175)
			r10 = (r20 > 0.0)
			r20 = (r10 and 1.0 or 0.0)
			r10 = fma(r31, 0.56249993791183084, 1.7100000381469727)
			r35 = fma(r31, 0.16147915874007707, 1.2764899730682373)
			r36 = fma(r31, 0.56249993791183084, 1.7100000381469727)
			r31 = (0.0 - r30)
			r30 = (r31 + r15)
			r31 = (r1 * (-0.014499555797527194))
			r15 = (r3 >= 0)
			r37 = (r15 and 1.0 or 0.0)
			r15 = (0.0 - r34)
			r34 = (r15 + r20)
			r20 = (r3 >= 0.079999998211860657)
			r15 = (r20 and 1.0 or 0.0)
			r20 = fma(r37, 0, 0)
			r38 = (r12 * 0)
			r12 = exp2(r31)
			r31 = fma(r37, 0, 0)
			r39 = fma(r37, (-1), 1)
			r40 = (0.0 - r15)
			r41 = fma(r37, r40, r37)
			r40 = (r5 * 0)
			r5 = (r7 * 0)
			r7 = fma(r38, 2.0, 0)
			r38 = (r30 * 0)
			r30 = fma(r16, r41, r31)
			r16 = fma(r40, 2.0, 0.069813169538974762)
			r40 = (r3 >= 0.15999999642372131)
			r31 = (r40 and 1.0 or 0.0)
			r40 = fma(r5, 2.0, 0)
			r5 = fma(r17, r41, r39)
			r39 = fma(r12, (-100.00009536752259), 100.00009536752259)
			r12 = (r3 >= 0.25999999046325684)
			r17 = (r12 and 1.0 or 0.0)
			r12 = (0.0 - r31)
			r37 = fma(r15, r12, r15)
			r12 = A.InitRotateAttr[1]
			r15 = A.InitRotateAttr[2]
			r42 = A.InitRotateAttr[3]
			r43 = fma(r18, r41, r20)
			r41 = (r34 * 0)
			r34 = (0.0 - r17)
			r18 = fma(r31, r34, r31)
			r34 = fma(r6, r37, r30)
			r6 = fma(r21, r37, r5)
			r5 = (r13 * 0)
			r13 = fma(r22, r37, r43)
			r37 = (r7 * r38)
			r22 = (r1 + D[2][4])
			r1 = fma(r9, r18, r34)
			r34 = fma(r32, r18, r6)
			r32 = A.LocalVecAttr[1]
			r6 = A.LocalVecAttr[2]
			r9 = A.LocalVecAttr[3]
			r43 = (r16 * r41)
			r21 = fma(r33, r18, r13)
			r13 = fma(r37, (-2.0), r7)
			r37 = (r3 >= 0.33000001311302185)
			r7 = (r37 and 1.0 or 0.0)
			r37 = (r22 * r22)
			r33 = fma(r43, (-2.0), r16)
			r16 = (r40 * r5)
			r43 = (0.0 - r7)
			r18 = fma(r17, r43, r17)
			r17 = (r41 * r15)
			r41 = (r38 * r12)
			r38 = (r5 * r42)
			r5 = (r37 * 0.00039999998989515007)
			r37 = fma(r16, (-2.0), r40)
			r40 = fma(r19, r18, r1)
			r19 = fma(r17, (-2.0), r15)
			r15 = fma(r41, (-2.0), r12)
			r12 = fma(r38, (-2.0), r42)
			r42 = (r5 * 0.5)
			r38 = (r42 * 1)
			r42 = (r5 * 0.5)
			r41 = (r42 * 0)
			r42 = (r5 * 0.5)
			r5 = (r42 * 0)
			r42 = (r38 * K[7])
			r17 = (r38 * K[28])
			r1 = (r38 * K[12])
			r38 = (r3 >= 0.38999998569488525)
			r16 = (r38 and 1.0 or 0.0)
			r38 = fma(r28, r18, r34)
			r28 = fma(r29, r18, r21)
			r29 = fma(r5, K[22], r42)
			r42 = fma(r5, K[29], r17)
			r17 = fma(r5, K[21], r1)
			r5 = (r4 + (-0.5))
			r4 = (0.0 - r16)
			r1 = fma(r7, r4, r7)
			r4 = (r11 + (-0.5))
			r11 = (r2 + (-0.5))
			r2 = fma(r5, 0.087266460061073303, r15)
			r5 = (r3 >= 0.51999998092651367)
			r15 = (r5 and 1.0 or 0.0)
			r5 = fma(r11, 6.2831854820251465, r19)
			r19 = fma(r23, r1, r40)
			r23 = fma(r24, r1, r38)
			r24 = A.ScaleAttr[2]
			r38 = fma(r25, r1, r28)
			r25 = A.ScaleAttr[4]
			r1 = (r3 >= 1)
			r3 = (r1 and 1.0 or 0.0)
			r1 = (0.0 - r15)
			r28 = fma(r16, r1, r16)
			r1 = fma(r4, 0, r12)
			r12 = fma(r33, r39, r5)
			r33 = A.LocalPosAttr[1]
			r5 = A.LocalPosAttr[2]
			r4 = A.LocalPosAttr[3]
			r16 = fma(r13, r39, r2)
			r2 = fma(r41, K[27], r42)
			r42 = (0.0 - r3)
			r13 = fma(r15, r42, r15)
			r15 = fma(r26, r28, r23)
			r23 = A.ScaleAttr[3]
			r26 = fma(r14, r28, r19)
			r14 = fma(r37, r39, r1)
			r39 = fma(r27, r28, r38)
			r27 = fma(r41, K[11], r29)
			r29 = fma(r41, K[10], r17)
			r41 = fma(r35, r13, r15)
			r15 = fma(r10, r13, r26)
			r10 = fma(r22, r32, r2)
			r2 = fma(r36, r13, r39)
			r39 = cos(r14)
			r13 = fma(r3, 1.3539999723434448, r41)
			r41 = fma(r3, 1.9800000190734863, r15)
			r15 = cos(r16)
			r36 = sin(r16)
			r16 = fma(r22, r6, r27)
			r27 = cos(r12)
			r6 = (r13 * r24)
			r13 = sin(r12)
			r12 = fma(r22, r9, r29)
			r9 = sin(r14)
			r14 = fma(r3, 1.9800000190734863, r2)
			r2 = fma(r10, r25, r33)
			r10 = (r8 * r41)
			r8 = fma(r16, r25, r5)
			K[13] = (r6 * D[3][3])
			r6 = fma(r12, r25, r4)
			r25 = (r14 * r23)
			K[14] = (r39 * r15)
			K[16] = (r10 * D[3][2])
			K[15] = (r39 * r36)
			r10 = (r15 * r27)
			r23 = (r36 * r27)
			r14 = (r36 * r13)
			r36 = (r15 * r13)
			K[20] = (r39 * r27)
			K[23] = (r39 * r13)
			K[25] = (r25 * D[3][4])
			K[18] = (0.0 - r9)
			K[24] = fma(r9, r10, r14)
			K[30] = fma(r9, r14, r10)
			r14 = (0.0 - r36)
			K[8] = fma(r9, r23, r14)
			r14 = (0.0 - r23)
			K[9] = fma(r9, r36, r14)
			r36 = (r2 * D[6][1])
			r9 = (r2 * D[5][1])
			r14 = (r2 * D[4][1])
			r2 = fma(r8, D[6][2], r36)
			r36 = fma(r8, D[5][2], r9)
			r9 = fma(r8, D[4][2], r14)
			r14 = fma(r6, D[4][3], r9)
			r9 = fma(r6, D[5][3], r36)
			r36 = fma(r6, D[6][3], r2)
			K[19] = (r14 + D[4][4])
			K[26] = (r9 + D[5][4])
			K[17] = (r36 + D[6][4])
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
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[13] * r5)
			r5 = (K[16] * r8)
			r8 = (r6 * K[18])
			r9 = (r6 * K[14])
			r10 = (r6 * K[15])
			r11 = (K[25] * r7)
			r7 = fma(r5, K[20], r8)
			r8 = fma(r5, K[24], r9)
			r9 = (0.0 * r6)
			r6 = fma(K[23], r11, r7)
			r7 = fma(K[9], r11, r8)
			r8 = fma(r5, K[8], r10)
			r10 = (0.0 + r6)
			r6 = fma(0.0, r5, r9)
			r5 = (0.0 + r7)
			r7 = (r10 * K[28])
			r9 = (r10 * K[29])
			r12 = fma(K[30], r11, r8)
			r8 = fma(0.0, r11, r6)
			r11 = fma(r5, K[7], r7)
			r7 = (r10 * K[27])
			r10 = fma(r5, K[22], r9)
			r9 = (0.0 + r12)
			r12 = fma(r5, K[11], r7)
			r7 = (r8 + 1.0)
			r8 = fma(r9, K[21], r10)
			r10 = fma(r9, K[12], r11)
			r11 = fma(r9, K[10], r12)
			r12 = fma(K[19], r7, r8)
			r8 = fma(K[26], r7, r10)
			r10 = fma(K[17], r7, r11)
			r11 = (r12 * W[10][1])
			r7 = (r12 * W[9][1])
			r9 = (r12 * W[8][1])
			r5 = (r12 * W[11][1])
			r12 = fma(r8, W[10][2], r11)
			r11 = fma(r8, W[9][2], r7)
			r7 = fma(r8, W[8][2], r9)
			r9 = fma(r8, W[11][2], r5)
			r8 = fma(r10, W[10][3], r12)
			r12 = fma(r10, W[9][3], r11)
			r11 = fma(r10, W[8][3], r7)
			r7 = fma(r10, W[11][3], r9)
			r9 = (r8 + W[10][4])
			r8 = (r12 + W[9][4])
			r12 = (r11 + W[8][4])
			r11 = (r7 + W[11][4])
			r4 = r12
			r2 = r8
			r1 = r9
			r3 = r11
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

