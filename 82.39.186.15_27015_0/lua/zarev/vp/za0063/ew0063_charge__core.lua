-- oink.industries
-- lua source: lua/zarev/vp/za0063/ew0063_charge__core.lua
local H = ...
local abs = H.abs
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
			r2 = (r1 + 0)
			r5 = (r4 * 0)
			r6 = mn(0.0, r4)
			r7 = fma(r2, 0.20000000000000001, r5)
			r5 = (D[8][1] * D[8][1])
			r2 = (r6 + (-0.0))
			r6 = clamp(r2, 0.0, 1.0)
			r2 = fma(D[8][2], D[8][2], r5)
			r5 = (D[10][1] * D[10][1])
			r8 = (D[9][1] * D[9][1])
			r9 = fma(D[8][3], D[8][3], r2)
			r2 = fma(D[10][2], D[10][2], r5)
			r5 = sqrt(r9)
			r10 = floor(r7)
			r11 = (r7 * 6.28318548)
			r12 = fma(D[9][2], D[9][2], r8)
			r8 = cos(r11)
			r11 = fma(D[9][3], D[9][3], r12)
			r12 = sqrt(r11)
			r13 = (0.0 - r10)
			r10 = (r7 + r13)
			r13 = (r5 > 0.0)
			r5 = A.ScaleAttr[1]
			r7 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r7)
			r14 = fma(r8, 0.5, 0.5)
			r8 = r9
			r15 = r11
			r16 = r7
			r17 = r5
			if r13 then
				r18 = rsq(r9)
				r8 = r18
			end
			r18 = (r12 > 0.0)
			r12 = (r2 > 0.0)
			r2 = (r10 >= 0.5)
			r9 = (r2 and 1.0 or 0.0)
			r2 = fma(r10, (-0.20000000298023224), 1.0)
			if r18 then
				r10 = rsq(r11)
				r15 = r10
			end
			if r12 then
				r10 = rsq(r7)
				r16 = r10
			end
			r10 = fma(r14, (-0.20000000298023224), 1.0)
			r14 = fma(r9, (-0.20000000298023224), 0.20000000298023224)
			r9 = abs(r2)
			r2 = (r9 + (-0.0))
			r9 = (r6 + r5)
			if r13 then
				r5 = (r8 * D[8][1])
				K[16] = r5
			else
				K[16] = 0
			end
			r5 = (r10 * 1)
			r10 = (0.0 - r14)
			r14 = (r10 + 1.0)
			if r13 then
				r10 = (r8 * D[9][1])
				r6 = r10
			else
				r6 = 1
			end
			K[31] = r6
			if r13 then
				r6 = (r8 * D[10][1])
				r8 = r6
			else
				r8 = 0.20000000298023224
			end
			K[14] = r8
			if r18 then
				r8 = (r15 * D[8][2])
				r6 = r8
			else
				r6 = 0
			end
			K[26] = r6
			if r18 then
				r6 = (r15 * D[9][2])
				r17 = r6
			end
			r6 = fma(0, r2, r5)
			r2 = abs(r14)
			r14 = (r2 + (-0.0))
			K[21] = r17
			if r18 then
				r17 = (r15 * D[10][2])
				r15 = r17
			else
				r15 = 0
			end
			K[27] = r15
			if r12 then
				r15 = (r16 * D[8][3])
				r17 = r15
			else
				r17 = 0
			end
			K[8] = r17
			if r12 then
				r17 = (r16 * D[9][3])
				r15 = r17
			else
				r15 = 0
			end
			K[15] = r15
			if r12 then
				r15 = (r16 * D[10][3])
				r16 = r15
			else
				r16 = 0
			end
			K[18] = r16
			if (not r13) then
				K[14] = 0
			end
			r16 = fma(0, r14, r6)
			if (not r13) then
				K[31] = 0
			end
			if (not r18) then
				K[27] = 0
			end
			if (not r18) then
				K[21] = 0
			end
			if (not r18) then
				K[26] = 0
			end
			if (not r12) then
				K[18] = 0
			end
			if (not r12) then
				K[15] = 0
			end
			if (not r12) then
				K[8] = 0
			end
			r12 = (1.0 / r3)
			r3 = (r1 * r12)
			r12 = A.RandomAttr[2]
			r18 = A.RandomAttr[3]
			r13 = (r4 + r12)
			r14 = (r12 + r18)
			r6 = (r4 + r18)
			r15 = fma(r13, 0.5, (-0.5))
			r13 = fma(r14, 0.5, (-0.5))
			r14 = fma(r6, 0.5, (-0.5))
			r6 = (r4 * 2.0)
			r17 = floor(r6)
			r6 = (r17 < 0.0)
			r2 = (r6 and 1.0 or 0.0)
			r6 = (r17 > 0.0)
			r17 = (r6 and 1.0 or 0.0)
			r6 = (r3 + 0)
			r5 = (0.0 - r2)
			r2 = (r5 + r17)
			r5 = (r18 * 2.0)
			r17 = floor(r5)
			r5 = (r12 * 2.0)
			r8 = fma(r6, 12.666666790843014, 0)
			r10 = floor(r5)
			r5 = fma(r6, 12.666666790843014, 0)
			r7 = fma(r6, 12.666666790843014, 0)
			r6 = (r3 + (-0.12999999523162842))
			r11 = (r3 + (-0.20000000298023224))
			r19 = (r3 + (-0.059999998658895493))
			r20 = (r3 + (-0.5))
			r21 = fma(1.1428567779307868, r6, 0.92000001668930054)
			r22 = fma(1.1428567779307868, r6, 0.92000001668930054)
			r23 = fma(1.1428567779307868, r6, 0.92000001668930054)
			r6 = fma(0.76666673786110417, r11, 1)
			r24 = (r17 < 0.0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = fma(0.76666673786110417, r11, 1)
			r26 = (r10 < 0.0)
			r27 = (r26 and 1.0 or 0.0)
			r26 = fma(0.76666673786110417, r11, 1)
			r11 = (r10 > 0.0)
			r10 = (r11 and 1.0 or 0.0)
			r11 = (r3 + (-0.88999998569488525))
			r28 = (r17 > 0.0)
			r17 = (r28 and 1.0 or 0.0)
			r28 = (r2 * 0)
			r2 = fma(0.2608692947993656, r20, 1.2300000190734863)
			r29 = (0.0 - r27)
			r27 = (r29 + r10)
			r10 = fma(0.2608692947993656, r20, 1.2300000190734863)
			r29 = (0.0 - r25)
			r25 = (r29 + r17)
			r29 = (r3 >= 0)
			r17 = (r29 and 1.0 or 0.0)
			r29 = (r3 >= 0.059999998658895493)
			r30 = (r29 and 1.0 or 0.0)
			r29 = fma(0.2608692947993656, r20, 1.2300000190734863)
			r20 = fma(r11, (-4.3636359695561184), 1.2300000190734863)
			r31 = fma(r11, (-4.3636359695561184), 1.2300000190734863)
			r32 = fma(r11, (-4.3636359695561184), 1.2300000190734863)
			r11 = fma(2.2857147722828386, r19, 0.75999999046325684)
			r33 = fma(2.2857147722828386, r19, 0.75999999046325684)
			r34 = fma(2.2857147722828386, r19, 0.75999999046325684)
			r19 = fma(r17, 0, 0)
			r35 = fma(r17, 0, 0)
			r36 = fma(r17, 0, 0)
			r37 = (r3 + (-0.73000001907348633))
			r38 = (0.0 - r30)
			r39 = fma(r17, r38, r17)
			r17 = (r14 * 0)
			r14 = (r15 * 0)
			r15 = (r13 * 0)
			r13 = fma((-0.37499972060316933), r37, 1.2899999618530273)
			r38 = fma(r8, r39, r19)
			r8 = fma((-0.37499972060316933), r37, 1.2899999618530273)
			r19 = fma((-0.37499972060316933), r37, 1.2899999618530273)
			r37 = A.InitRotateAttr[1]
			r40 = A.InitRotateAttr[2]
			r41 = A.InitRotateAttr[3]
			r42 = (r3 >= 0.12999999523162842)
			r43 = (r42 and 1.0 or 0.0)
			r42 = fma(r14, 2.0, 0)
			r14 = fma(r15, 2.0, 0.087266460061073303)
			r15 = fma(r17, 2.0, 0)
			r17 = fma(r5, r39, r35)
			r5 = (r27 * 0)
			r27 = (0.0 - r43)
			r35 = fma(r30, r27, r30)
			r30 = fma(r7, r39, r36)
			r39 = (r25 * 0)
			r25 = (r15 * r28)
			r7 = (r3 >= 0.5)
			r36 = (r7 and 1.0 or 0.0)
			r7 = (r4 + (-0.5))
			r4 = fma(r33, r35, r17)
			r17 = fma(r11, r35, r38)
			r38 = (r3 >= 0.20000000298023224)
			r11 = (r38 and 1.0 or 0.0)
			r38 = fma(r25, (-2.0), r15)
			r25 = fma(r34, r35, r30)
			r35 = (r28 * r41)
			r28 = (0.0 - r11)
			r30 = fma(r43, r28, r43)
			r28 = (r5 * r37)
			r43 = fma(r35, (-2.0), r41)
			r41 = fma(r21, r30, r17)
			r17 = fma(r22, r30, r4)
			r4 = fma(r23, r30, r25)
			r25 = (r42 * r5)
			r5 = fma(r25, (-2.0), r42)
			r42 = (r14 * r39)
			r25 = fma(r28, (-2.0), r37)
			r37 = (r39 * r40)
			r39 = fma(r42, (-2.0), r14)
			r14 = (r18 + (-0.5))
			r18 = (r1 + D[2][4])
			r42 = fma(r37, (-2.0), r40)
			r37 = fma(r14, 0, r43)
			r14 = A.LocalVecAttr[1]
			r43 = A.LocalVecAttr[2]
			r40 = A.LocalVecAttr[3]
			r28 = (r18 * r18)
			r23 = (0.0 - r36)
			r30 = fma(r11, r23, r11)
			r11 = (r28 * 0)
			r28 = fma(r6, r30, r41)
			r6 = fma(r24, r30, r17)
			r24 = fma(r26, r30, r4)
			r26 = (r11 * 0.5)
			r30 = (r26 * (-1))
			r26 = (r11 * 0.5)
			r4 = (r26 * 0)
			r26 = (r11 * 0.5)
			r11 = (r26 * 0)
			r26 = fma(r7, 0, r25)
			r7 = A.ScaleAttr[4]
			r25 = (r12 + (-0.5))
			r12 = A.LocalPosAttr[1]
			r17 = A.LocalPosAttr[2]
			r41 = A.LocalPosAttr[3]
			r23 = fma(r38, r1, r37)
			r38 = (r3 >= 0.73000001907348633)
			r37 = (r38 and 1.0 or 0.0)
			r38 = fma(r18, r14, r11)
			r11 = fma(r25, 0, r42)
			r25 = fma(r18, r43, r30)
			r43 = fma(r18, r40, r4)
			r40 = (0.0 - r37)
			r18 = fma(r36, r40, r36)
			r36 = fma(r5, r1, r26)
			r26 = (r3 >= 0.88999998569488525)
			r5 = (r26 and 1.0 or 0.0)
			r26 = fma(r39, r1, r11)
			r11 = fma(r2, r18, r28)
			r2 = (0.0 - r5)
			r28 = fma(r37, r2, r37)
			r37 = fma(r10, r18, r6)
			r6 = fma(r29, r18, r24)
			r24 = fma(r8, r28, r11)
			r11 = fma(r19, r28, r37)
			r37 = fma(r43, r7, r41)
			r43 = fma(r13, r28, r6)
			r28 = fma(r38, r7, r12)
			r38 = fma(r25, r7, r17)
			r17 = (r3 >= 1)
			r3 = (r17 and 1.0 or 0.0)
			r17 = (0.0 - r3)
			r25 = fma(r5, r17, r5)
			r5 = fma(r20, r25, r24)
			r24 = fma(r32, r25, r43)
			r32 = fma(r31, r25, r11)
			r11 = fma(r3, 0.75, r32)
			r32 = A.ScaleAttr[2]
			r25 = (r28 * D[6][1])
			r31 = (r28 * D[4][1])
			r43 = (r28 * D[5][1])
			r28 = fma(r3, 0.75, r5)
			r5 = cos(r23)
			r20 = fma(r38, D[6][2], r25)
			r25 = cos(r26)
			r17 = fma(r38, D[4][2], r31)
			r31 = sin(r36)
			r7 = fma(r38, D[5][2], r43)
			r38 = cos(r36)
			r36 = sin(r26)
			r26 = fma(r3, 0.75, r24)
			r3 = A.ScaleAttr[3]
			r24 = fma(r37, D[4][3], r17)
			K[7] = (r5 * r25)
			r17 = (r9 * r28)
			r28 = (r25 * r31)
			r9 = (r25 * r38)
			K[33] = (r5 * r38)
			r25 = (r38 * r36)
			K[34] = (r5 * r31)
			r38 = (r31 * r36)
			K[25] = (r5 * r36)
			r5 = sin(r23)
			r23 = (r11 * r32)
			r11 = fma(r37, D[5][3], r7)
			r7 = (r26 * r3)
			r3 = fma(r37, D[6][3], r20)
			K[17] = (r24 + D[4][4])
			K[23] = (r11 + D[5][4])
			r11 = (0.0 - r25)
			K[19] = fma(r5, r28, r11)
			r11 = (0.0 - r28)
			K[20] = fma(r5, r25, r11)
			r25 = (r16 * r23)
			r23 = (r16 * r17)
			K[9] = fma(r5, r9, r38)
			r17 = (r16 * r7)
			K[11] = fma(r5, r38, r9)
			K[28] = (r25 * D[3][3])
			K[29] = (r23 * D[3][2])
			K[32] = (r17 * D[3][4])
			K[30] = (0.0 - r5)
			r5 = (0.0 - W[17][1])
			r17 = (K[17] + r5)
			r5 = (0.0 - W[17][2])
			r23 = (K[23] + r5)
			r5 = (r17 * r17)
			K[22] = (r3 + D[6][4])
			r3 = fma(r23, r23, r5)
			r23 = (0.0 - W[17][3])
			r5 = (K[22] + r23)
			r23 = fma(r5, r5, r3)
			r5 = sqrt(r23)
			r23 = mn(r5, 3)
			K[12] = (r23 * 0.33333333333333331)
			K[24] = (0.0 - K[17])
			K[13] = (0.0 - K[23])
			K[10] = (0.0 - K[22])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13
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
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[28] * r8)
			r8 = (K[29] * r6)
			r6 = (r5 * K[30])
			r9 = (K[32] * r7)
			r7 = (r5 * K[33])
			r10 = fma(r8, K[7], r6)
			r6 = (r5 * K[34])
			r11 = fma(r8, K[9], r7)
			r7 = fma(K[25], r9, r10)
			r10 = (0.0 * r5)
			r5 = fma(r8, K[19], r6)
			r6 = fma(K[20], r9, r11)
			r11 = (0.0 + r7)
			r7 = fma(0.0, r8, r10)
			r10 = fma(K[11], r9, r5)
			r5 = (0.0 + r6)
			r6 = (r11 * K[16])
			r8 = (r11 * K[14])
			r12 = fma(0.0, r9, r7)
			r9 = (r11 * K[31])
			r11 = fma(r5, K[26], r6)
			r6 = (0.0 + r10)
			r10 = fma(r5, K[21], r9)
			r9 = fma(r6, K[8], r11)
			r11 = (r12 + 1.0)
			r12 = fma(r5, K[27], r8)
			r5 = fma(r6, K[15], r10)
			r10 = fma(K[17], r11, r9)
			r9 = fma(r6, K[18], r12)
			r12 = fma(K[23], r11, r5)
			r5 = (K[24] + r10)
			r10 = fma(K[22], r11, r9)
			r11 = (K[13] + r12)
			r12 = fma(K[12], r5, K[17])
			r5 = (K[10] + r10)
			r10 = fma(K[12], r11, K[23])
			r11 = (r12 * W[0][1])
			r9 = fma(K[12], r5, K[22])
			r5 = (r12 * W[1][1])
			r6 = fma(r10, W[0][2], r11)
			r11 = (r12 * W[2][1])
			r8 = fma(r10, W[1][2], r5)
			r5 = fma(r9, W[0][3], r6)
			r6 = fma(r9, W[1][3], r8)
			r8 = fma(r10, W[2][2], r11)
			r11 = (r5 + W[0][4])
			r5 = (r6 + W[1][4])
			r6 = fma(r9, W[2][3], r8)
			r8 = (r6 + W[2][4])
			r6 = (r12 * W[3][1])
			r7 = (r11 * W[6][1])
			r13 = (r11 * W[7][1])
			r11 = fma(r10, W[3][2], r6)
			r6 = (r8 + 0.30000001192092896)
			r8 = fma(r5, W[6][2], r7)
			r7 = fma(r5, W[7][2], r13)
			r13 = fma(r9, W[3][3], r11)
			r11 = fma(r6, W[6][3], r8)
			r8 = fma(r6, W[7][3], r7)
			r7 = (r13 + W[3][4])
			r13 = fma(r7, W[7][4], r8)
			r8 = (1.0 / r13)
			r13 = fma(r7, W[6][4], r11)
			r7 = (r12 * W[11][1])
			r11 = (r12 * W[9][1])
			r6 = (r12 * W[8][1])
			r12 = fma(r10, W[11][2], r7)
			r7 = fma(r10, W[9][2], r11)
			r11 = fma(r10, W[8][2], r6)
			r10 = fma(r9, W[11][3], r12)
			r12 = fma(r9, W[9][3], r7)
			r7 = fma(r9, W[8][3], r11)
			r9 = (r13 * r8)
			r13 = (r10 + W[11][4])
			r3 = r13
			r10 = (r12 + W[9][4])
			r12 = (r7 + W[8][4])
			r4 = r10
			r10 = (r13 * r9)
			r2 = r12
			r1 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

