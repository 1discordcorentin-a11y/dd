-- oink.industries
-- lua source: lua/zarev/vp/za0126/ew0126_charge__core.lua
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
			if r13 then
				r17 = rsq(r9)
				r8 = r17
			end
			r17 = (r12 > 0.0)
			r12 = (r2 > 0.0)
			r2 = (r10 >= 0.5)
			r9 = (r2 and 1.0 or 0.0)
			r2 = fma(r10, (-0.20000000298023224), 1.0)
			if r17 then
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
				r6 = r5
			else
				r6 = 0
			end
			r5 = (r10 * 1)
			r10 = (0.0 - r14)
			r14 = (r10 + 1.0)
			K[27] = r6
			if r13 then
				r6 = (r8 * D[9][1])
				K[24] = r6
			else
				K[24] = 0
			end
			if r13 then
				r6 = (r8 * D[10][1])
				K[9] = r6
			else
				K[9] = 0
			end
			if r17 then
				r6 = (r15 * D[8][2])
				r8 = r6
			else
				r8 = 0
			end
			K[29] = r8
			if r17 then
				r8 = (r15 * D[9][2])
				r6 = r8
			else
				r6 = 0
			end
			r8 = fma(0, r2, r5)
			r2 = abs(r14)
			r14 = (r2 + (-0.0))
			K[18] = r6
			if r17 then
				r6 = (r15 * D[10][2])
				r15 = r6
			else
				r15 = 0
			end
			K[7] = r15
			if r12 then
				r15 = (r16 * D[8][3])
				r6 = r15
			else
				r6 = 0
			end
			K[11] = r6
			if r12 then
				r6 = (r16 * D[9][3])
				r15 = r6
			else
				r15 = 0
			end
			K[16] = r15
			if r12 then
				r15 = (r16 * D[10][3])
				r16 = r15
			else
				r16 = 1
			end
			K[19] = r16
			if (not r13) then
				K[27] = 0
			end
			r13 = fma(0, r14, r8)
			if (not r17) then
				K[7] = 0
			end
			if (not r17) then
				K[18] = 0
			end
			if (not r17) then
				K[29] = 0
			end
			if (not r12) then
				K[19] = 0
			end
			if (not r12) then
				K[16] = 0
			end
			if (not r12) then
				K[11] = 0
			end
			r12 = (1.0 / r3)
			r3 = (r1 * r12)
			r12 = A.RandomAttr[2]
			r17 = A.RandomAttr[3]
			r8 = (r4 + r12)
			r14 = (r12 + r17)
			r16 = (r4 + r17)
			r15 = fma(r8, 0.5, (-0.5))
			r8 = fma(r14, 0.5, (-0.5))
			r14 = fma(r16, 0.5, (-0.5))
			r16 = (r4 * 2.0)
			r6 = floor(r16)
			r16 = (r12 * 2.0)
			r2 = (r3 + 0)
			r5 = floor(r16)
			r16 = (r3 + (-0.12999999523162842))
			r10 = (r3 + (-0.20000000298023224))
			r7 = fma(r2, 12.666666790843014, 0)
			r11 = fma(r2, 12.666666790843014, 0)
			r18 = fma(r2, 12.666666790843014, 0)
			r2 = (r17 * 2.0)
			r19 = floor(r2)
			r2 = (r3 + (-0.059999998658895493))
			r20 = fma(1.1428567779307868, r16, 0.92000001668930054)
			r21 = fma(1.1428567779307868, r16, 0.92000001668930054)
			r22 = fma(1.1428567779307868, r16, 0.92000001668930054)
			r16 = (r6 < 0.0)
			r23 = (r16 and 1.0 or 0.0)
			r16 = fma(0.76666673786110417, r10, 1)
			r24 = (r5 < 0.0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = fma(2.2857147722828386, r2, 0.75999999046325684)
			r26 = (r5 > 0.0)
			r5 = (r26 and 1.0 or 0.0)
			r26 = (r3 + (-0.73000001907348633))
			r27 = (r6 > 0.0)
			r6 = (r27 and 1.0 or 0.0)
			r27 = fma(2.2857147722828386, r2, 0.75999999046325684)
			r28 = fma(2.2857147722828386, r2, 0.75999999046325684)
			r2 = (r3 + (-0.5))
			r29 = fma(0.76666673786110417, r10, 1)
			r30 = fma((-0.37500046566138445), r26, 1.3300000429153442)
			r31 = (0.0 - r23)
			r23 = (r31 + r6)
			r31 = fma((-0.37500046566138445), r26, 1.3300000429153442)
			r6 = fma((-0.37500046566138445), r26, 1.3300000429153442)
			r26 = (r3 + (-0.88999998569488525))
			r32 = fma(0.76666673786110417, r10, 1)
			r10 = (r19 < 0.0)
			r33 = (r10 and 1.0 or 0.0)
			r10 = fma(0.43478267630015865, r2, 1.2300000190734863)
			r34 = (r19 > 0.0)
			r19 = (r34 and 1.0 or 0.0)
			r34 = fma(0.43478267630015865, r2, 1.2300000190734863)
			r35 = fma(0.43478267630015865, r2, 1.2300000190734863)
			r2 = fma(r26, (-4.7272719391122378), 1.2699999809265137)
			r36 = fma(r26, (-4.7272719391122378), 1.2699999809265137)
			r37 = fma(r26, (-4.7272719391122378), 1.2699999809265137)
			r26 = (0.0 - r33)
			r33 = (r26 + r19)
			r26 = (0.0 - r25)
			r25 = (r26 + r5)
			r5 = (r23 * 0)
			r23 = (r3 >= 0)
			r26 = (r23 and 1.0 or 0.0)
			r23 = (r3 >= 0.059999998658895493)
			r19 = (r23 and 1.0 or 0.0)
			r23 = (r8 * 0)
			r8 = fma(r26, 0, 0)
			r38 = fma(r26, 0, 0)
			r39 = fma(r26, 0, 0)
			r40 = A.InitRotateAttr[1]
			r41 = A.InitRotateAttr[2]
			r42 = A.InitRotateAttr[3]
			r43 = (0.0 - r19)
			r44 = fma(r26, r43, r26)
			r26 = (r15 * 0)
			r15 = (r3 >= 0.12999999523162842)
			r43 = (r15 and 1.0 or 0.0)
			r15 = (r14 * 0)
			r14 = fma(r26, 2.0, 0)
			r26 = fma(r23, 2.0, 0.087266460061073303)
			r23 = fma(r7, r44, r8)
			r8 = (0.0 - r43)
			r7 = fma(r19, r8, r19)
			r19 = fma(r15, 2.0, 0)
			r15 = (r33 * 0)
			r33 = (r25 * 0)
			r25 = (r3 >= 0.20000000298023224)
			r8 = (r25 and 1.0 or 0.0)
			r25 = fma(r11, r44, r38)
			r38 = fma(r18, r44, r39)
			r44 = fma(r24, r7, r23)
			r24 = (r19 * r5)
			r23 = (r5 * r42)
			r5 = (0.0 - r8)
			r39 = fma(r43, r5, r43)
			r5 = fma(r27, r7, r25)
			r27 = fma(r28, r7, r38)
			r28 = fma(r20, r39, r44)
			r44 = fma(r21, r39, r5)
			r5 = (r26 * r15)
			r21 = fma(r23, (-2.0), r42)
			r42 = (r14 * r33)
			r23 = (r33 * r40)
			r33 = fma(r5, (-2.0), r26)
			r26 = fma(r22, r39, r27)
			r22 = (r15 * r41)
			r15 = fma(r42, (-2.0), r14)
			r14 = fma(r23, (-2.0), r40)
			r40 = (r17 + (-0.5))
			r17 = fma(r24, (-2.0), r19)
			r19 = (r1 + D[2][4])
			r24 = (r3 >= 0.5)
			r23 = (r24 and 1.0 or 0.0)
			r24 = fma(r22, (-2.0), r41)
			r22 = fma(r40, 0, r21)
			r40 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r41 = A.LocalVecAttr[3]
			r42 = (0.0 - r23)
			r27 = fma(r8, r42, r8)
			r8 = (r19 * r19)
			r42 = fma(r16, r27, r28)
			r16 = (r8 * 0)
			r8 = fma(r32, r27, r26)
			r32 = fma(r29, r27, r44)
			r27 = (r16 * 0.5)
			r29 = (r27 * 0)
			r27 = (r16 * 0.5)
			r44 = (r27 * (-1))
			r27 = (r4 + (-0.5))
			r4 = (r12 + (-0.5))
			r12 = (r16 * 0.5)
			r16 = (r12 * 0)
			r12 = (r3 >= 0.73000001907348633)
			r26 = (r12 and 1.0 or 0.0)
			r12 = A.ScaleAttr[4]
			r28 = fma(r4, 0, r24)
			r24 = fma(r27, 0, r14)
			r14 = A.LocalPosAttr[1]
			r27 = A.LocalPosAttr[2]
			r4 = A.LocalPosAttr[3]
			r39 = (0.0 - r26)
			r5 = fma(r23, r39, r23)
			r23 = fma(r17, r1, r22)
			r22 = fma(r19, r40, r29)
			r40 = fma(r19, r21, r44)
			r44 = fma(r10, r5, r42)
			r10 = fma(r34, r5, r32)
			r32 = fma(r35, r5, r8)
			r35 = (r3 >= 0.88999998569488525)
			r5 = (r35 and 1.0 or 0.0)
			r35 = (0.0 - r5)
			r8 = fma(r26, r35, r26)
			r26 = fma(r19, r41, r16)
			r41 = fma(r33, r1, r28)
			r28 = fma(r15, r1, r24)
			r1 = fma(r22, r12, r14)
			r14 = fma(r40, r12, r27)
			r27 = fma(r30, r8, r44)
			r44 = fma(r31, r8, r10)
			r31 = fma(r6, r8, r32)
			r8 = fma(r26, r12, r4)
			r26 = (r3 >= 1)
			r3 = (r26 and 1.0 or 0.0)
			r26 = (0.0 - r3)
			r12 = fma(r5, r26, r5)
			r26 = fma(r2, r12, r27)
			r27 = fma(r36, r12, r44)
			r36 = fma(r37, r12, r31)
			r31 = A.ScaleAttr[3]
			r37 = fma(r3, 0.75, r26)
			r26 = cos(r23)
			r12 = fma(r3, 0.75, r27)
			r27 = sin(r28)
			r44 = fma(r3, 0.75, r36)
			r3 = cos(r28)
			r28 = (r1 * D[4][1])
			r36 = cos(r41)
			r2 = sin(r41)
			r41 = (r1 * D[6][1])
			r5 = A.ScaleAttr[2]
			r4 = (r1 * D[5][1])
			r1 = fma(r14, D[4][2], r28)
			r28 = fma(r14, D[6][2], r41)
			r41 = fma(r14, D[5][2], r4)
			K[26] = (r26 * r3)
			r14 = (r3 * r36)
			r4 = (r3 * r2)
			K[21] = (r26 * r27)
			K[20] = (r26 * r36)
			K[22] = (r26 * r2)
			r26 = (r27 * r36)
			r36 = sin(r23)
			r23 = (r27 * r2)
			r2 = (r9 * r37)
			r37 = (r12 * r5)
			r12 = (r44 * r31)
			r44 = fma(r8, D[4][3], r1)
			r1 = (0.0 - r4)
			K[13] = fma(r36, r26, r1)
			K[14] = fma(r36, r14, r23)
			r1 = fma(r8, D[6][3], r28)
			r28 = (r13 * r37)
			r37 = (0.0 - r26)
			K[12] = fma(r36, r4, r37)
			r4 = (r13 * r12)
			r12 = (r13 * r2)
			r13 = fma(r8, D[5][3], r41)
			K[10] = fma(r36, r23, r14)
			K[30] = (r28 * D[3][3])
			K[23] = (r12 * D[3][2])
			K[25] = (r4 * D[3][4])
			K[28] = (0.0 - r36)
			K[15] = (r44 + D[4][4])
			K[17] = (r1 + D[6][4])
			K[8] = (r13 + D[5][4])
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
			r6 = (K[30] * r5)
			r5 = (K[23] * r8)
			r8 = (r6 * K[28])
			r9 = (K[25] * r7)
			r7 = (r6 * K[26])
			r10 = (r6 * K[21])
			r11 = fma(r5, K[20], r8)
			r8 = (0.0 * r6)
			r6 = fma(r5, K[14], r7)
			r7 = fma(r5, K[13], r10)
			r10 = fma(K[22], r9, r11)
			r11 = fma(K[12], r9, r6)
			r6 = fma(0.0, r5, r8)
			r5 = fma(K[10], r9, r7)
			r7 = (0.0 + r10)
			r10 = (0.0 + r11)
			r11 = (0.0 + r5)
			r5 = (r7 * K[27])
			r8 = (r7 * K[24])
			r12 = (r7 * K[9])
			r7 = fma(0.0, r9, r6)
			r6 = fma(r10, K[29], r5)
			r5 = fma(r10, K[18], r8)
			r8 = fma(r10, K[7], r12)
			r10 = (r7 + 1.0)
			r7 = fma(r11, K[11], r6)
			r6 = fma(r11, K[19], r8)
			r8 = fma(r11, K[16], r5)
			r5 = fma(K[15], r10, r7)
			r7 = fma(K[17], r10, r6)
			r6 = fma(K[8], r10, r8)
			r10 = (r5 * W[10][1])
			r8 = (r5 * W[8][1])
			r11 = (r5 * W[11][1])
			r12 = (r5 * W[9][1])
			r5 = fma(r6, W[10][2], r10)
			r10 = fma(r6, W[8][2], r8)
			r8 = fma(r6, W[11][2], r11)
			r11 = fma(r7, W[10][3], r5)
			r5 = fma(r6, W[9][2], r12)
			r6 = fma(r7, W[8][3], r10)
			r10 = fma(r7, W[11][3], r8)
			r8 = fma(r7, W[9][3], r5)
			r7 = (r11 + W[10][4])
			r11 = (r6 + W[8][4])
			r6 = (r10 + W[11][4])
			r10 = (r8 + W[9][4])
			r3 = r11
			r2 = r10
			r1 = r7
			r4 = r6
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

