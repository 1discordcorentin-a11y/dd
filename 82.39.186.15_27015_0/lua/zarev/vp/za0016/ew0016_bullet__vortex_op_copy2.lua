-- oink.industries
-- lua source: lua/zarev/vp/za0016/ew0016_bullet__vortex_op_copy2.lua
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
			K[29] = r12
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
				K[31] = r6
			else
				K[31] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[27] = r6
			else
				K[27] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[25] = r6
			else
				K[25] = 0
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
			K[22] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[12] = r9
			else
				K[12] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[29] = r10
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
				K[22] = 0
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
			r10 = (r12 * 0)
			r12 = (r4 * 2.0)
			r9 = floor(r12)
			r12 = (r3 >= 0)
			r6 = (r12 and 1.0 or 0.0)
			r12 = (r5 * 0)
			r5 = (r7 * 0)
			r7 = (r9 < 0.0)
			r13 = (r7 and 1.0 or 0.0)
			r7 = (r9 > 0.0)
			r9 = (r7 and 1.0 or 0.0)
			r7 = (r3 + 0)
			r14 = fma(r6, 0, 0)
			r15 = fma(r7, 9.500000093132261, 0)
			r16 = fma(r7, 1.0499999161809666, 1)
			r17 = fma(r7, 9.500000093132261, 0)
			r7 = (r3 + (-0.25999999046325684))
			r18 = (r2 * 2.0)
			r19 = floor(r18)
			r18 = fma(1.1428573861413285, r7, 1.3799999952316284)
			r20 = fma(0.2194284682760767, r7, 1.2319999933242798)
			r21 = fma(1.1428573861413285, r7, 1.3799999952316284)
			r7 = (0.0 - r13)
			r13 = (r7 + r9)
			r7 = (r11 * 2.0)
			r9 = (r3 + (-0.079999998211860657))
			r22 = floor(r7)
			r7 = (r3 + (-0.15999999642372131))
			r23 = fma(r6, (-1), 1)
			r24 = (r19 < 0.0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = fma(3.8000003352761347, r9, 0.75999999046325684)
			r26 = fma(1.025000237487262, r9, 1.0839999914169312)
			r27 = fma(3.8000003352761347, r9, 0.75999999046325684)
			r9 = fma(3.1600000357627889, r7, 1.0640000104904175)
			r28 = fma(0.65999988675116816, r7, 1.1660000085830688)
			r29 = fma(3.1600000357627889, r7, 1.0640000104904175)
			r7 = (r3 + (-0.33000001311302185))
			r30 = (r3 + (-0.38999998569488525))
			r31 = (r3 + (-0.51999998092651367))
			r32 = (r1 * (-0.014499555797527194))
			r33 = (r19 > 0.0)
			r19 = (r33 and 1.0 or 0.0)
			r33 = fma(2.0000009934112, r7, 1.4600000381469727)
			r34 = fma(0.34400041723270408, r7, 1.2473599910736084)
			r35 = fma(2.0000009934112, r7, 1.4600000381469727)
			r7 = fma(r30, 1, 1.5800000429153442)
			r36 = fma(r30, 0.065307436184055476, 1.2680000066757202)
			r37 = fma(r30, 1, 1.5800000429153442)
			r30 = fma(0.56249993791183084, r31, 1.7100000381469727)
			r38 = (r22 < 0.0)
			r39 = (r38 and 1.0 or 0.0)
			r38 = fma(0.16147915874007707, r31, 1.2764899730682373)
			r40 = (r22 > 0.0)
			r22 = (r40 and 1.0 or 0.0)
			r40 = fma(0.56249993791183084, r31, 1.7100000381469727)
			r31 = (0.0 - r25)
			r25 = (r31 + r19)
			r19 = (r3 >= 0.079999998211860657)
			r31 = (r19 and 1.0 or 0.0)
			r19 = exp2(r32)
			r32 = (0.0 - r39)
			r39 = (r32 + r22)
			r32 = fma(r10, 2.0, 0)
			r10 = fma(r6, 0, 0)
			r22 = fma(r12, 2.0, 0.061086524277925491)
			r12 = fma(r5, 2.0, 0)
			r5 = (0.0 - r31)
			r41 = fma(r6, r5, r6)
			r6 = (r3 >= 0.15999999642372131)
			r5 = (r6 and 1.0 or 0.0)
			r6 = (r3 >= 0.25999999046325684)
			r42 = (r6 and 1.0 or 0.0)
			r6 = (r25 * 0)
			r25 = fma(r15, r41, r14)
			r15 = fma(r16, r41, r23)
			r16 = A.InitRotateAttr[1]
			r23 = A.InitRotateAttr[2]
			r14 = A.InitRotateAttr[3]
			r43 = (0.0 - r5)
			r44 = fma(r31, r43, r31)
			r43 = fma(r19, (-100.00009536752259), 100.00009536752259)
			r19 = (0.0 - r42)
			r31 = fma(r5, r19, r5)
			r19 = fma(r17, r41, r10)
			r41 = (r39 * 0)
			r39 = fma(r24, r44, r25)
			r24 = fma(r26, r44, r15)
			r26 = (r13 * 0)
			r13 = (r32 * r6)
			r15 = (r1 + D[2][4])
			r1 = fma(r27, r44, r19)
			r27 = fma(r9, r31, r39)
			r39 = A.LocalVecAttr[1]
			r9 = A.LocalVecAttr[2]
			r19 = A.LocalVecAttr[3]
			r44 = (r22 * r41)
			r25 = fma(r28, r31, r24)
			r24 = fma(r13, (-2.0), r32)
			r13 = (r15 * r15)
			r32 = (r3 >= 0.33000001311302185)
			r28 = (r32 and 1.0 or 0.0)
			r32 = fma(r29, r31, r1)
			r1 = fma(r44, (-2.0), r22)
			r22 = (r12 * r26)
			r44 = (r13 * 0.00039999998989515007)
			r13 = (r6 * r16)
			r6 = (r41 * r23)
			r41 = (r26 * r14)
			r26 = (0.0 - r28)
			r31 = fma(r42, r26, r42)
			r42 = fma(r22, (-2.0), r12)
			r12 = (r44 * 0.5)
			r22 = (r12 * 1)
			r12 = fma(r13, (-2.0), r16)
			r16 = fma(r6, (-2.0), r23)
			r23 = fma(r41, (-2.0), r14)
			r41 = fma(r18, r31, r27)
			r18 = (r44 * 0.5)
			r27 = (r18 * 0)
			r18 = (r44 * 0.5)
			r44 = (r18 * 0)
			r18 = (r22 * K[12])
			r14 = (r3 >= 0.38999998569488525)
			r6 = (r14 and 1.0 or 0.0)
			r14 = (r22 * K[7])
			r13 = (r22 * K[27])
			r22 = fma(r20, r31, r25)
			r20 = fma(r21, r31, r32)
			r31 = fma(r44, K[22], r18)
			r18 = (0.0 - r6)
			r21 = fma(r28, r18, r28)
			r28 = fma(r44, K[25], r14)
			r14 = fma(r44, K[31], r13)
			r44 = (r4 + (-0.5))
			r4 = (r11 + (-0.5))
			r11 = (r2 + (-0.5))
			r2 = fma(r44, 0.087266460061073303, r12)
			r12 = fma(r4, 0, r23)
			r4 = fma(r11, 6.2831854820251465, r16)
			r16 = (r3 >= 0.51999998092651367)
			r11 = (r16 and 1.0 or 0.0)
			r16 = fma(r33, r21, r41)
			r41 = fma(r35, r21, r20)
			r20 = A.ScaleAttr[4]
			r35 = fma(r34, r21, r22)
			r34 = fma(r42, r43, r12)
			r42 = fma(r1, r43, r4)
			r4 = A.LocalPosAttr[1]
			r1 = A.LocalPosAttr[2]
			r12 = A.LocalPosAttr[3]
			r21 = fma(r27, K[11], r28)
			r28 = fma(r27, K[29], r14)
			r14 = fma(r27, K[10], r31)
			r27 = A.ScaleAttr[2]
			r31 = (0.0 - r11)
			r22 = fma(r6, r31, r6)
			r31 = (r3 >= 1)
			r3 = (r31 and 1.0 or 0.0)
			r31 = fma(r24, r43, r2)
			r43 = fma(r36, r22, r35)
			r35 = sin(r42)
			r36 = (0.0 - r3)
			r24 = fma(r11, r36, r11)
			r36 = fma(r7, r22, r16)
			r16 = fma(r37, r22, r41)
			r22 = A.ScaleAttr[3]
			r41 = fma(r15, r39, r28)
			r28 = fma(r15, r9, r21)
			r21 = fma(r38, r24, r43)
			r43 = sin(r31)
			r38 = fma(r15, r19, r14)
			r15 = cos(r34)
			r14 = fma(r30, r24, r36)
			r36 = cos(r31)
			r31 = fma(r40, r24, r16)
			r24 = cos(r42)
			r42 = fma(r28, r20, r1)
			r28 = fma(r41, r20, r4)
			r4 = fma(r3, 1.3539999723434448, r21)
			r21 = fma(r38, r20, r12)
			r38 = sin(r34)
			r34 = fma(r3, 1.9800000190734863, r14)
			r14 = fma(r3, 1.9800000190734863, r31)
			r3 = (r4 * r27)
			K[14] = (r15 * r43)
			K[16] = (r15 * r36)
			r27 = (r36 * r35)
			r4 = (r43 * r24)
			r31 = (r36 * r24)
			r36 = (r43 * r35)
			r43 = (r8 * r34)
			K[21] = (r3 * D[3][3])
			K[20] = (r15 * r24)
			K[23] = (r15 * r35)
			r35 = (r28 * D[4][1])
			r15 = (r14 * r22)
			K[24] = (r43 * D[3][2])
			r43 = (r28 * D[6][1])
			r22 = (0.0 - r27)
			K[28] = fma(r38, r4, r22)
			r22 = (r28 * D[5][1])
			r28 = fma(r42, D[4][2], r35)
			r35 = (0.0 - r4)
			K[32] = fma(r38, r27, r35)
			K[8] = fma(r38, r31, r36)
			K[30] = fma(r38, r36, r31)
			K[9] = (r15 * D[3][4])
			K[26] = (0.0 - r38)
			r38 = fma(r42, D[5][2], r22)
			r22 = fma(r21, D[4][3], r28)
			r28 = fma(r42, D[6][2], r43)
			r42 = fma(r21, D[5][3], r38)
			K[19] = (r22 + D[4][4])
			r22 = fma(r21, D[6][3], r28)
			K[13] = (r42 + D[5][4])
			r42 = (K[19] * W[11][1])
			r21 = (K[19] * W[10][1])
			K[15] = (r22 + D[6][4])
			r22 = fma(K[13], W[11][2], r42)
			r42 = fma(K[13], W[10][2], r21)
			r21 = fma(K[15], W[11][3], r22)
			r22 = fma(K[15], W[10][3], r42)
			r42 = (r21 + W[11][4])
			r21 = (r22 + W[10][4])
			r22 = fma(0.0, r21, r42)
			r28 = (1.0 / r22)
			r22 = fma(0.0, r42, r21)
			r42 = (r22 * r28)
			r28 = (0.0 - W[18][2])
			r22 = fma(r42, W[18][4], r28)
			r28 = (1.0 / r22)
			r22 = (0.0 - W[18][3])
			r42 = fma(r28, r22, (-0.80000001192092896))
			r28 = (r42 * 1.4285714528998554)
			r42 = clamp(r28, 0.0, 1.0)
			K[18] = (r42 <= 0.0)
			if (not K[18]) then
			else
				K[17] = (W[18][2] * 5.0)
			end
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
			r6 = (K[21] * r5)
			r5 = (K[24] * r8)
			r8 = (r6 * K[26])
			r9 = (r6 * K[16])
			r10 = (K[9] * r7)
			r7 = fma(r5, K[20], r8)
			r8 = (r6 * K[14])
			r11 = fma(r5, K[8], r9)
			r9 = fma(K[23], r10, r7)
			r7 = fma(r5, K[28], r8)
			r8 = (0.0 * r6)
			r6 = fma(K[32], r10, r11)
			r11 = (0.0 + r9)
			r9 = fma(0.0, r5, r8)
			r8 = (0.0 + r6)
			r6 = (r11 * K[31])
			r5 = fma(K[30], r10, r7)
			r7 = fma(0.0, r10, r9)
			r9 = (r11 * K[27])
			r10 = fma(r8, K[25], r6)
			r6 = (0.0 + r5)
			r5 = (r11 * K[29])
			r11 = fma(r8, K[7], r9)
			r9 = (r7 + 1.0)
			r7 = fma(r6, K[22], r10)
			r10 = fma(r8, K[11], r5)
			r8 = fma(r6, K[12], r11)
			r11 = fma(K[19], r9, r7)
			r7 = fma(r6, K[10], r10)
			r10 = fma(K[13], r9, r8)
			r8 = (r11 * W[9][1])
			r6 = (r11 * W[8][1])
			r5 = (r11 * W[11][1])
			r12 = (r11 * W[10][1])
			r11 = fma(K[15], r9, r7)
			r7 = fma(r10, W[9][2], r8)
			r8 = fma(r10, W[8][2], r6)
			r6 = fma(r10, W[11][2], r5)
			r5 = fma(r10, W[10][2], r12)
			r10 = fma(r11, W[9][3], r7)
			r7 = fma(r11, W[8][3], r8)
			r8 = fma(r11, W[11][3], r6)
			r6 = fma(r11, W[10][3], r5)
			r5 = (r10 + W[9][4])
			r10 = (r7 + W[8][4])
			r7 = (r8 + W[11][4])
			r8 = (r6 + W[10][4])
			r2 = r10
			r3 = r5
			r1 = r8
			r4 = r7
			if (not K[18]) then
			else
				r1 = K[17]
				r2 = 0
				r3 = 0
			end
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

