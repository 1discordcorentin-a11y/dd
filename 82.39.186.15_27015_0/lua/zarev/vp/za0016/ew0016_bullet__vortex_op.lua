-- oink.industries
-- lua source: lua/zarev/vp/za0016/ew0016_bullet__vortex_op.lua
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
			K[13] = r5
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
				K[18] = r10
			else
				K[18] = 0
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
			K[28] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[13] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[26] = r2
			if (not r12) then
				K[26] = 0
			end
			if (not r12) then
				K[28] = 0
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
			K[11] = r2
			if r9 then
				r2 = (r13 * D[9][3])
				K[25] = r2
			else
				K[25] = 0
			end
			if r9 then
				r2 = (r13 * D[10][3])
				K[20] = r2
			end
			if (not r9) then
				K[11] = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r13 = (r4 + r9)
			r12 = (r9 + r2)
			r11 = (r4 + r2)
			r8 = fma(r13, 0.5, (-0.5))
			r13 = fma(r12, 0.5, (-0.5))
			r12 = fma(r11, 0.5, (-0.5))
			r11 = (r4 * 2.0)
			r5 = floor(r11)
			r11 = (r3 + (-0.15999999642372131))
			r10 = (r5 < 0.0)
			r7 = (r10 and 1.0 or 0.0)
			r10 = (r3 + (-0.33000001311302185))
			r6 = (r5 > 0.0)
			r5 = (r6 and 1.0 or 0.0)
			r6 = (r3 + 0)
			r15 = fma(r6, 9.500000093132261, 0)
			r16 = fma(r6, 1.0499999161809666, 1)
			r17 = fma(r6, 9.500000093132261, 0)
			r6 = (r3 + (-0.25999999046325684))
			r18 = (r2 * 2.0)
			r19 = floor(r18)
			r18 = (0.0 - r7)
			r7 = (r18 + r5)
			r5 = (r9 * 2.0)
			r18 = fma(1.1428573861413285, r6, 1.3799999952316284)
			r20 = floor(r5)
			r5 = fma(0.2194284682760767, r6, 1.2319999933242798)
			r21 = fma(1.1428573861413285, r6, 1.3799999952316284)
			r6 = (r3 + (-0.079999998211860657))
			r22 = fma(3.1600000357627889, r11, 1.0640000104904175)
			r23 = fma(0.65999988675116816, r11, 1.1660000085830688)
			r24 = (r3 + (-0.38999998569488525))
			r25 = fma(3.1600000357627889, r11, 1.0640000104904175)
			r11 = fma(2.0000009934112, r10, 1.4600000381469727)
			r26 = fma(0.34400041723270408, r10, 1.2473599910736084)
			r27 = fma(2.0000009934112, r10, 1.4600000381469727)
			r10 = fma(r24, 1, 1.5800000429153442)
			r28 = fma(r24, 0.065307436184055476, 1.2680000066757202)
			r29 = fma(r24, 1, 1.5800000429153442)
			r24 = (r19 < 0.0)
			r30 = (r24 and 1.0 or 0.0)
			r24 = (r3 + (-0.51999998092651367))
			r31 = (r19 > 0.0)
			r19 = (r31 and 1.0 or 0.0)
			r31 = fma(3.8000003352761347, r6, 0.75999999046325684)
			r32 = fma(1.025000237487262, r6, 1.0839999914169312)
			r33 = fma(3.8000003352761347, r6, 0.75999999046325684)
			r6 = (r20 < 0.0)
			r34 = (r6 and 1.0 or 0.0)
			r6 = (r1 * (-0.014499555797527194))
			r35 = (r20 > 0.0)
			r20 = (r35 and 1.0 or 0.0)
			r35 = (r3 >= 0)
			r36 = (r35 and 1.0 or 0.0)
			r35 = (0.0 - r30)
			r30 = (r35 + r19)
			r35 = fma(0.56249993791183084, r24, 1.7100000381469727)
			r19 = fma(0.16147915874007707, r24, 1.2764899730682373)
			r37 = fma(0.56249993791183084, r24, 1.7100000381469727)
			r24 = (0.0 - r34)
			r34 = (r24 + r20)
			r20 = (r3 >= 0.079999998211860657)
			r24 = (r20 and 1.0 or 0.0)
			r20 = fma(r36, 0, 0)
			r38 = exp2(r6)
			r6 = (r13 * 0)
			r13 = (r12 * 0)
			r12 = fma(r36, 0, 0)
			r39 = fma(r36, (-1), 1)
			r40 = (r8 * 0)
			r8 = (0.0 - r24)
			r41 = fma(r36, r8, r36)
			r8 = fma(r6, 2.0, 0.069813169538974762)
			r6 = fma(r13, 2.0, 0)
			r13 = (r34 * 0)
			r34 = (r3 >= 0.15999999642372131)
			r36 = (r34 and 1.0 or 0.0)
			r34 = fma(r40, 2.0, 0)
			r40 = fma(r15, r41, r12)
			r15 = fma(r16, r41, r39)
			r16 = fma(r17, r41, r20)
			r41 = A.InitRotateAttr[1]
			r20 = A.InitRotateAttr[2]
			r17 = A.InitRotateAttr[3]
			r39 = (0.0 - r36)
			r12 = fma(r24, r39, r24)
			r39 = fma(r38, (-100.00009536752259), 100.00009536752259)
			r38 = (r3 >= 0.25999999046325684)
			r24 = (r38 and 1.0 or 0.0)
			r38 = (r7 * 0)
			r7 = A.ScaleAttr[2]
			r42 = (r1 + D[2][4])
			r1 = fma(r31, r12, r40)
			r40 = (r34 * r13)
			r31 = (0.0 - r24)
			r43 = fma(r36, r31, r36)
			r31 = fma(r32, r12, r15)
			r32 = fma(r33, r12, r16)
			r12 = (r30 * 0)
			r30 = fma(r40, (-2.0), r34)
			r34 = fma(r22, r43, r1)
			r1 = fma(r23, r43, r31)
			r31 = (r3 >= 0.33000001311302185)
			r23 = (r31 and 1.0 or 0.0)
			r31 = fma(r25, r43, r32)
			r43 = (r8 * r12)
			r25 = (r6 * r38)
			r32 = (r12 * r20)
			r12 = (r42 * r42)
			r22 = (r38 * r17)
			r38 = (0.0 - r23)
			r40 = fma(r24, r38, r24)
			r24 = (r13 * r41)
			r13 = fma(r25, (-2.0), r6)
			r6 = fma(r32, (-2.0), r20)
			r20 = (r12 * 0.00039999998989515007)
			r12 = fma(r22, (-2.0), r17)
			r17 = fma(r5, r40, r1)
			r5 = fma(r43, (-2.0), r8)
			r8 = fma(r24, (-2.0), r41)
			r41 = fma(r18, r40, r34)
			r18 = (r3 >= 0.38999998569488525)
			r34 = (r18 and 1.0 or 0.0)
			r18 = (r20 * 0.5)
			r24 = (r18 * 1)
			r18 = (r20 * 0.5)
			r43 = (r18 * 0)
			r18 = (r20 * 0.5)
			r20 = (r18 * 0)
			r18 = (r24 * K[28])
			r1 = (0.0 - r34)
			r22 = fma(r23, r1, r23)
			r23 = (r24 * K[25])
			r1 = (r24 * K[18])
			r24 = fma(r21, r40, r31)
			r21 = (r3 >= 0.51999998092651367)
			r40 = (r21 and 1.0 or 0.0)
			r21 = fma(r20, K[14], r18)
			r18 = fma(r26, r22, r17)
			r26 = fma(r20, K[11], r23)
			r23 = fma(r20, K[22], r1)
			r20 = fma(r11, r22, r41)
			r11 = fma(r27, r22, r24)
			r27 = (0.0 - r40)
			r24 = fma(r34, r27, r34)
			r34 = (r3 >= 1)
			r3 = (r34 and 1.0 or 0.0)
			r34 = fma(r10, r24, r20)
			r20 = (0.0 - r3)
			r10 = fma(r40, r20, r40)
			r20 = fma(r28, r24, r18)
			r28 = fma(r29, r24, r11)
			r29 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r4 = (r9 + (-0.5))
			r9 = fma(r35, r10, r34)
			r34 = A.ScaleAttr[3]
			r35 = fma(r19, r10, r20)
			r19 = fma(r37, r10, r28)
			r37 = fma(r29, 0, r12)
			r12 = fma(r2, 0.087266460061073303, r8)
			r8 = fma(r4, 6.2831854820251465, r6)
			r6 = A.LocalVecAttr[1]
			r4 = A.LocalVecAttr[2]
			r2 = A.LocalVecAttr[3]
			r29 = fma(r3, 1.9800000190734863, r9)
			r9 = fma(r3, 1.3539999723434448, r35)
			r35 = fma(r43, K[13], r23)
			r23 = fma(r13, r39, r37)
			r13 = fma(r30, r39, r12)
			r12 = fma(r5, r39, r8)
			r39 = fma(r3, 1.9800000190734863, r19)
			r3 = A.ScaleAttr[4]
			r19 = (r9 * r7)
			r9 = (r14 * r29)
			r14 = A.LocalPosAttr[1]
			r29 = A.LocalPosAttr[2]
			r7 = A.LocalPosAttr[3]
			r8 = fma(r43, K[26], r21)
			r21 = cos(r23)
			r5 = sin(r23)
			K[9] = (r19 * D[3][3])
			r19 = cos(r12)
			r23 = sin(r12)
			r12 = (r39 * r34)
			r39 = cos(r13)
			K[12] = (r9 * D[3][2])
			r9 = sin(r13)
			r13 = fma(r43, K[20], r26)
			r26 = fma(r42, r6, r35)
			K[29] = (r12 * D[3][4])
			r12 = fma(r42, r4, r8)
			K[15] = (0.0 - r5)
			K[16] = (r21 * r19)
			r4 = fma(r42, r2, r13)
			r2 = (r39 * r19)
			r13 = (r9 * r23)
			K[21] = (r21 * r39)
			r42 = (r39 * r23)
			r39 = (r9 * r19)
			K[30] = (r21 * r23)
			K[24] = (r21 * r9)
			K[27] = fma(r5, r2, r13)
			r21 = fma(r26, r3, r14)
			r14 = (0.0 - r39)
			K[7] = fma(r5, r42, r14)
			r14 = (0.0 - r42)
			K[8] = fma(r5, r39, r14)
			r14 = fma(r12, r3, r29)
			r12 = fma(r4, r3, r7)
			K[10] = fma(r5, r13, r2)
			r5 = (r21 * D[4][1])
			r2 = (r21 * D[6][1])
			r13 = (r21 * D[5][1])
			r21 = fma(r14, D[4][2], r5)
			r5 = fma(r14, D[6][2], r2)
			r2 = fma(r14, D[5][2], r13)
			r13 = fma(r12, D[4][3], r21)
			r21 = fma(r12, D[5][3], r2)
			K[23] = (r13 + D[4][4])
			K[17] = (r21 + D[5][4])
			r21 = fma(r12, D[6][3], r5)
			K[19] = (r21 + D[6][4])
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
			r6 = (K[9] * r5)
			r5 = (K[12] * r8)
			r8 = (r6 * K[15])
			r9 = (K[29] * r7)
			r7 = fma(r5, K[16], r8)
			r8 = (r6 * K[21])
			r10 = (r6 * K[24])
			r11 = fma(K[30], r9, r7)
			r7 = fma(r5, K[27], r8)
			r8 = fma(r5, K[8], r10)
			r10 = (0.0 + r11)
			r11 = fma(K[7], r9, r7)
			r7 = (0.0 * r6)
			r6 = fma(K[10], r9, r8)
			r8 = (0.0 + r11)
			r11 = (r10 * K[22])
			r12 = fma(0.0, r5, r7)
			r5 = (r10 * K[18])
			r7 = fma(r8, K[14], r11)
			r11 = (0.0 + r6)
			r6 = fma(0.0, r9, r12)
			r12 = (r10 * K[13])
			r10 = fma(r8, K[28], r5)
			r5 = fma(r11, K[11], r7)
			r7 = (r6 + 1.0)
			r6 = fma(r8, K[26], r12)
			r12 = fma(r11, K[25], r10)
			r10 = fma(K[23], r7, r5)
			r5 = fma(r11, K[20], r6)
			r11 = fma(K[17], r7, r12)
			r12 = (r10 * W[10][1])
			r6 = (r10 * W[9][1])
			r8 = (r10 * W[8][1])
			r9 = (r10 * W[11][1])
			r10 = fma(K[19], r7, r5)
			r7 = fma(r11, W[10][2], r12)
			r12 = fma(r11, W[9][2], r6)
			r6 = fma(r11, W[8][2], r8)
			r8 = fma(r11, W[11][2], r9)
			r9 = fma(r10, W[10][3], r7)
			r7 = fma(r10, W[9][3], r12)
			r12 = fma(r10, W[8][3], r6)
			r6 = fma(r10, W[11][3], r8)
			r10 = (r9 + W[10][4])
			r9 = (r7 + W[9][4])
			r7 = (r12 + W[8][4])
			r12 = (r6 + W[11][4])
			r2 = r7
			r3 = r9
			r1 = r10
			r4 = r12
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

