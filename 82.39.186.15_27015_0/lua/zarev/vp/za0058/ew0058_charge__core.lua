-- oink.industries
-- lua source: lua/zarev/vp/za0058/ew0058_charge__core.lua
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
				r6 = 0.20000000298023224
			end
			r5 = (r10 * 1)
			r10 = (0.0 - r14)
			r14 = (r10 + 1.0)
			K[32] = r6
			if r13 then
				r6 = (r8 * D[9][1])
				K[28] = r6
			else
				K[28] = 0
			end
			if r13 then
				r6 = (r8 * D[10][1])
				K[19] = r6
			else
				K[19] = 0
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
			r5 = abs(r14)
			r14 = (r5 + (-0.0))
			K[25] = r6
			if r17 then
				r6 = (r15 * D[10][2])
				r15 = r6
			else
				r15 = 0
			end
			K[21] = r15
			if r12 then
				r15 = (r16 * D[8][3])
				r6 = r15
			else
				r6 = 0
			end
			K[10] = r6
			if r12 then
				r6 = (r16 * D[9][3])
				r15 = r6
			else
				r15 = 0
			end
			K[17] = r15
			if r12 then
				r15 = (r16 * D[10][3])
				r16 = r15
			else
				r16 = 0
			end
			K[23] = r16
			if (not r13) then
				K[32] = 0
			end
			r13 = fma(0, r14, r8)
			if (not r17) then
				K[21] = 0
			end
			if (not r17) then
				K[25] = 0
			end
			if (not r17) then
				K[29] = 0
			end
			if (not r12) then
				K[23] = 0
			end
			if (not r12) then
				K[17] = 0
			end
			if (not r12) then
				K[10] = 0
			end
			r12 = (1.0 / r3)
			r3 = (r1 * r12)
			r12 = A.RandomAttr[2]
			r17 = A.RandomAttr[3]
			r8 = (r12 + r17)
			r14 = (r4 + r17)
			r16 = (r4 + r12)
			r15 = fma(r16, 0.5, (-0.5))
			r16 = fma(r8, 0.5, (-0.5))
			r8 = fma(r14, 0.5, (-0.5))
			r14 = (r4 * 2.0)
			r6 = floor(r14)
			r14 = (r3 + (-0.12999999523162842))
			r5 = (r3 + (-0.20000000298023224))
			r2 = (r3 + 0)
			r10 = (r12 * 2.0)
			r7 = floor(r10)
			r10 = fma(r2, 12.666666790843014, 0)
			r11 = fma(r2, 12.666666790843014, 0)
			r18 = fma(r2, 12.666666790843014, 0)
			r2 = (r17 * 2.0)
			r19 = (r6 < 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = floor(r2)
			r2 = (r6 > 0.0)
			r6 = (r2 and 1.0 or 0.0)
			r2 = fma(1.1428567779307868, r14, 0.92000001668930054)
			r21 = fma(1.1428567779307868, r14, 0.92000001668930054)
			r22 = fma(1.1428567779307868, r14, 0.92000001668930054)
			r14 = fma(0.76666673786110417, r5, 1)
			r23 = fma(0.76666673786110417, r5, 1)
			r24 = (0.0 - r20)
			r20 = (r24 + r6)
			r6 = fma(0.76666673786110417, r5, 1)
			r5 = (r7 < 0.0)
			r24 = (r5 and 1.0 or 0.0)
			r5 = (r3 + (-0.73000001907348633))
			r25 = (r7 > 0.0)
			r7 = (r25 and 1.0 or 0.0)
			r25 = (r3 + (-0.88999998569488525))
			r26 = (r19 < 0.0)
			r27 = (r26 and 1.0 or 0.0)
			r26 = (r3 + (-0.5))
			r28 = (r19 > 0.0)
			r19 = (r28 and 1.0 or 0.0)
			r28 = fma((-0.37499972060316933), r5, 1.2899999618530273)
			r29 = fma((-0.37499972060316933), r5, 1.2899999618530273)
			r30 = fma(r25, (-4.3636359695561184), 1.2300000190734863)
			r31 = fma(r25, (-4.3636359695561184), 1.2300000190734863)
			r32 = (0.0 - r24)
			r24 = (r32 + r7)
			r7 = (0.0 - r27)
			r27 = (r7 + r19)
			r7 = fma(0.2608692947993656, r26, 1.2300000190734863)
			r19 = fma(0.2608692947993656, r26, 1.2300000190734863)
			r32 = fma(0.2608692947993656, r26, 1.2300000190734863)
			r26 = fma((-0.37499972060316933), r5, 1.2899999618530273)
			r5 = fma(r25, (-4.3636359695561184), 1.2300000190734863)
			r25 = (r3 >= 0)
			r33 = (r25 and 1.0 or 0.0)
			r25 = (r3 >= 0.059999998658895493)
			r34 = (r25 and 1.0 or 0.0)
			r25 = (r20 * 0)
			r20 = fma(r33, 0, 0)
			r35 = fma(r33, 0, 0)
			r36 = fma(r33, 0, 0)
			r37 = (r15 * 0)
			r15 = A.InitRotateAttr[1]
			r38 = A.InitRotateAttr[2]
			r39 = A.InitRotateAttr[3]
			r40 = (0.0 - r34)
			r41 = fma(r33, r40, r33)
			r33 = (r16 * 0)
			r16 = fma(r10, r41, r20)
			r10 = (r8 * 0)
			r8 = (r3 + (-0.059999998658895493))
			r20 = (r3 >= 0.12999999523162842)
			r40 = (r20 and 1.0 or 0.0)
			r20 = (r24 * 0)
			r24 = fma(r37, 2.0, 0)
			r37 = fma(r33, 2.0, 0.087266460061073303)
			r33 = fma(r10, 2.0, 0)
			r10 = fma(2.2857147722828386, r8, 0.75999999046325684)
			r42 = fma(2.2857147722828386, r8, 0.75999999046325684)
			r43 = fma(2.2857147722828386, r8, 0.75999999046325684)
			r8 = (0.0 - r40)
			r44 = fma(r34, r8, r34)
			r34 = fma(r11, r41, r35)
			r11 = fma(r18, r41, r36)
			r41 = (r27 * 0)
			r27 = (r3 >= 0.20000000298023224)
			r18 = (r27 and 1.0 or 0.0)
			r27 = (r33 * r25)
			r36 = fma(r10, r44, r16)
			r10 = fma(r42, r44, r34)
			r34 = fma(r43, r44, r11)
			r44 = (r25 * r39)
			r25 = (0.0 - r18)
			r11 = fma(r40, r25, r40)
			r25 = fma(r27, (-2.0), r33)
			r27 = (r20 * r15)
			r33 = fma(r44, (-2.0), r39)
			r44 = fma(r2, r11, r36)
			r36 = fma(r21, r11, r10)
			r10 = fma(r22, r11, r34)
			r11 = (r24 * r20)
			r20 = fma(r27, (-2.0), r15)
			r27 = (r41 * r38)
			r15 = (r17 + (-0.5))
			r17 = fma(r11, (-2.0), r24)
			r24 = (r37 * r41)
			r41 = fma(r27, (-2.0), r38)
			r27 = fma(r15, 0, r33)
			r15 = fma(r24, (-2.0), r37)
			r37 = (r1 + D[2][4])
			r24 = (r3 >= 0.5)
			r33 = (r24 and 1.0 or 0.0)
			r24 = A.LocalVecAttr[1]
			r38 = A.LocalVecAttr[2]
			r11 = A.LocalVecAttr[3]
			r34 = (r37 * r37)
			r22 = (r34 * 0)
			r34 = (0.0 - r33)
			r21 = fma(r18, r34, r18)
			r18 = (r22 * 0.5)
			r34 = (r18 * (-1))
			r18 = fma(r14, r21, r44)
			r44 = fma(r6, r21, r10)
			r6 = fma(r23, r21, r36)
			r36 = (r22 * 0.5)
			r23 = (r36 * 0)
			r36 = (r12 + (-0.5))
			r12 = (r22 * 0.5)
			r22 = (r12 * 0)
			r12 = fma(r25, r1, r27)
			r25 = A.ScaleAttr[4]
			r27 = (r3 >= 0.73000001907348633)
			r21 = (r27 and 1.0 or 0.0)
			r27 = A.LocalPosAttr[1]
			r10 = A.LocalPosAttr[2]
			r14 = A.LocalPosAttr[3]
			r2 = fma(r36, 0, r41)
			r41 = (r4 + (-0.5))
			r4 = fma(r37, r11, r22)
			r22 = (0.0 - r21)
			r11 = fma(r33, r22, r33)
			r33 = fma(r41, 0, r20)
			r41 = (r3 >= 0.88999998569488525)
			r20 = (r41 and 1.0 or 0.0)
			r41 = fma(r7, r11, r18)
			r18 = fma(r19, r11, r6)
			r6 = fma(r32, r11, r44)
			r32 = (0.0 - r20)
			r44 = fma(r21, r32, r21)
			r21 = fma(r37, r24, r23)
			r24 = fma(r26, r44, r6)
			r26 = fma(r4, r25, r14)
			r14 = fma(r37, r38, r34)
			r38 = fma(r28, r44, r41)
			r28 = fma(r29, r44, r18)
			r29 = fma(r21, r25, r27)
			r27 = fma(r15, r1, r2)
			r15 = fma(r17, r1, r33)
			r1 = fma(r14, r25, r10)
			r25 = (r3 >= 1)
			r3 = (r25 and 1.0 or 0.0)
			r25 = (0.0 - r3)
			r10 = fma(r20, r25, r20)
			r25 = fma(r30, r10, r38)
			r38 = fma(r31, r10, r28)
			r31 = fma(r5, r10, r24)
			r24 = fma(r3, 0.75, r38)
			r38 = A.ScaleAttr[3]
			r10 = fma(r3, 0.75, r25)
			r25 = cos(r12)
			r5 = fma(r3, 0.75, r31)
			r3 = A.ScaleAttr[2]
			r31 = sin(r15)
			r28 = (r29 * D[6][1])
			r30 = cos(r15)
			r15 = (r29 * D[4][1])
			r20 = cos(r27)
			r14 = (r29 * D[5][1])
			r29 = sin(r27)
			r27 = fma(r1, D[6][2], r28)
			r28 = fma(r1, D[4][2], r15)
			r15 = fma(r1, D[5][2], r14)
			K[26] = (r31 * r25)
			K[8] = sin(r12)
			r12 = (r31 * r20)
			r1 = (r29 * r30)
			r14 = (r31 * r29)
			K[30] = (r25 * r29)
			r29 = (r9 * r10)
			r9 = (r5 * r38)
			r5 = fma(r26, D[6][3], r27)
			r27 = fma(r26, D[4][3], r28)
			r28 = fma(r26, D[5][3], r15)
			r15 = (r20 * r30)
			K[22] = (r25 * r20)
			r20 = (r24 * r3)
			K[24] = (r25 * r30)
			r30 = (r13 * r20)
			r20 = (r13 * r9)
			r9 = (r13 * r29)
			r29 = (0.0 - r1)
			K[15] = fma(K[8], r12, r29)
			K[31] = fma(K[8], r15, r14)
			K[16] = fma(K[8], r14, r15)
			K[9] = (r9 * D[3][2])
			r9 = (0.0 - r12)
			K[33] = fma(K[8], r1, r9)
			K[34] = (r20 * D[3][4])
			K[7] = (r30 * D[3][3])
			K[20] = (r27 + D[4][4])
			K[27] = (r28 + D[5][4])
			r28 = (0.0 - W[17][1])
			r27 = (K[20] + r28)
			K[18] = (r5 + D[6][4])
			r5 = (0.0 - W[17][2])
			r28 = (K[27] + r5)
			r5 = (r27 * r27)
			r27 = (0.0 - W[17][3])
			r30 = (K[18] + r27)
			r27 = fma(r28, r28, r5)
			r5 = fma(r30, r30, r27)
			r30 = sqrt(r5)
			r5 = mn(r30, 3)
			K[12] = (r5 * 0.33333333333333331)
			K[13] = (0.0 - K[20])
			K[14] = (0.0 - K[27])
			K[11] = (0.0 - K[18])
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
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[9] * r8)
			r8 = (K[34] * r7)
			r7 = (K[7] * r5)
			r5 = (0.0 - r7)
			r9 = (K[8] * r5)
			r5 = (K[24] * r7)
			r10 = fma(K[22], r6, r9)
			r9 = (K[26] * r7)
			r11 = fma(K[31], r6, r5)
			r5 = fma(K[30], r8, r10)
			r10 = (0.0 * r7)
			r7 = fma(K[15], r6, r9)
			r9 = fma(K[33], r8, r11)
			r11 = (0.0 + r5)
			r5 = fma(0.0, r6, r10)
			r10 = fma(K[16], r8, r7)
			r7 = (0.0 + r9)
			r9 = (r11 * K[32])
			r6 = (r11 * K[28])
			r12 = (r11 * K[19])
			r11 = fma(0.0, r8, r5)
			r8 = fma(r7, K[29], r9)
			r9 = (0.0 + r10)
			r10 = fma(r7, K[25], r6)
			r6 = fma(r7, K[21], r12)
			r7 = (r11 + 1.0)
			r11 = fma(r9, K[10], r8)
			r8 = fma(r9, K[17], r10)
			r10 = fma(r9, K[23], r6)
			r9 = fma(K[20], r7, r11)
			r11 = fma(K[27], r7, r8)
			r8 = (K[13] + r9)
			r9 = (K[14] + r11)
			r11 = fma(K[18], r7, r10)
			r10 = fma(K[12], r8, K[20])
			r8 = fma(K[12], r9, K[27])
			r9 = (K[11] + r11)
			r11 = fma(K[12], r9, K[18])
			r9 = (r10 * W[9][1])
			r7 = (r10 * W[8][1])
			r6 = (r10 * W[11][1])
			r12 = (r10 * W[10][1])
			r10 = fma(r8, W[9][2], r9)
			r9 = fma(r8, W[8][2], r7)
			r7 = fma(r8, W[11][2], r6)
			r6 = fma(r8, W[10][2], r12)
			r8 = fma(r11, W[9][3], r10)
			r10 = fma(r11, W[8][3], r9)
			r9 = fma(r11, W[11][3], r7)
			r7 = fma(r11, W[10][3], r6)
			r11 = (r8 + W[9][4])
			r8 = (r10 + W[8][4])
			r2 = r8
			r4 = r11
			r11 = (r9 + W[11][4])
			r9 = (r7 + W[10][4])
			r1 = r9
			r3 = r11
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

