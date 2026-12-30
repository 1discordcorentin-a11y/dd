-- oink.industries
-- lua source: lua/zarev/vp/za0056/ew0056_charge__core.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45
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
			r5 = A.ScaleAttr[1]
			r6 = (r4 * 0)
			r7 = mn(0.0, r4)
			r8 = fma(r2, 0.20000000000000001, r6)
			r6 = (D[8][1] * D[8][1])
			r2 = (r7 + (-0.0))
			r7 = clamp(r2, 0.0, 1.0)
			r2 = (D[9][1] * D[9][1])
			r9 = (D[10][1] * D[10][1])
			r10 = fma(D[8][2], D[8][2], r6)
			r6 = (r7 + r5)
			r7 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r9)
			r9 = (r8 * 6.28318548)
			r11 = fma(D[9][3], D[9][3], r7)
			r7 = floor(r8)
			r12 = sqrt(r11)
			r13 = fma(D[8][3], D[8][3], r10)
			r10 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r13)
			r14 = cos(r9)
			r9 = sqrt(r10)
			r15 = (0.0 - r7)
			r7 = (r8 + r15)
			r15 = (r12 > 0.0)
			r12 = (r2 > 0.0)
			r2 = r11
			r8 = r13
			r16 = r10
			r17 = r5
			if r15 then
				r5 = rsq(r11)
				r2 = r5
			end
			r5 = (r9 > 0.0)
			if r12 then
				r9 = rsq(r13)
				r8 = r9
			end
			r9 = fma(r14, 0.5, 0.5)
			r14 = (r7 >= 0.5)
			r13 = (r14 and 1.0 or 0.0)
			r14 = fma(r7, (-0.20000000298023224), 1.0)
			if r5 then
				r7 = rsq(r10)
				r16 = r7
			end
			r7 = fma(r9, (-0.20000000298023224), 1.0)
			r9 = fma(r13, (-0.20000000298023224), 0.20000000298023224)
			r13 = abs(r14)
			r14 = (r13 + (-0.0))
			if r12 then
				r13 = (r8 * D[8][1])
				r10 = r13
			else
				r10 = 0.20000000298023224
			end
			r13 = (r7 * 1)
			r7 = (0.0 - r9)
			r9 = (r7 + 1.0)
			K[24] = r10
			if r12 then
				r10 = (r8 * D[9][1])
				r17 = r10
			end
			K[34] = r17
			if r12 then
				r17 = (r8 * D[10][1])
				K[8] = r17
			else
				K[8] = 0
			end
			if r15 then
				r17 = (r2 * D[8][2])
				r8 = r17
			else
				r8 = 0
			end
			K[26] = r8
			if r15 then
				r8 = (r2 * D[9][2])
				r17 = r8
			else
				r17 = 1
			end
			r8 = fma(0, r14, r13)
			r13 = abs(r9)
			r9 = (r13 + (-0.0))
			K[21] = r17
			if r15 then
				r17 = (r2 * D[10][2])
				r2 = r17
			else
				r2 = 0
			end
			K[17] = r2
			if r5 then
				r2 = (r16 * D[8][3])
				r17 = r2
			else
				r17 = 0
			end
			K[18] = r17
			if r5 then
				r17 = (r16 * D[9][3])
				r2 = r17
			else
				r2 = 0
			end
			K[15] = r2
			if r5 then
				r2 = (r16 * D[10][3])
				r16 = r2
			else
				r16 = 0
			end
			K[14] = r16
			if (not r12) then
				K[34] = 0
			end
			r16 = fma(0, r9, r8)
			if (not r12) then
				K[24] = 0
			end
			if (not r15) then
				K[17] = 0
			end
			if (not r15) then
				K[21] = 0
			end
			if (not r15) then
				K[26] = 0
			end
			if (not r5) then
				K[14] = 0
			end
			if (not r5) then
				K[15] = 0
			end
			if (not r5) then
				K[18] = 0
			end
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[2]
			r15 = A.RandomAttr[3]
			r12 = (r5 + r15)
			r8 = (r4 + r5)
			r9 = (r4 + r15)
			r2 = fma(r12, 0.5, (-0.5))
			r12 = fma(r8, 0.5, (-0.5))
			r8 = fma(r9, 0.5, (-0.5))
			r9 = (r4 * 2.0)
			r17 = floor(r9)
			r9 = (r3 + (-0.059999998658895493))
			r13 = fma(2.2857147722828386, r9, 0.75999999046325684)
			r14 = fma(2.2857147722828386, r9, 0.75999999046325684)
			r10 = fma(2.2857147722828386, r9, 0.75999999046325684)
			r9 = (r17 < 0.0)
			r7 = (r9 and 1.0 or 0.0)
			r9 = (r5 * 2.0)
			r11 = (r17 > 0.0)
			r17 = (r11 and 1.0 or 0.0)
			r11 = floor(r9)
			r9 = (r15 * 2.0)
			r18 = (r3 + 0)
			r19 = floor(r9)
			r9 = (r3 + (-0.73000001907348633))
			r20 = (0.0 - r7)
			r7 = (r20 + r17)
			r20 = (r3 + (-0.20000000298023224))
			r17 = fma(r18, 12.666666790843014, 0)
			r21 = fma(r18, 12.666666790843014, 0)
			r22 = fma(r18, 12.666666790843014, 0)
			r18 = (r3 + (-0.12999999523162842))
			r23 = fma(0.76666673786110417, r20, 1)
			r24 = fma(0.76666673786110417, r20, 1)
			r25 = fma(0.76666673786110417, r20, 1)
			r20 = fma((-0.37499972060316933), r9, 1.2899999618530273)
			r26 = fma((-0.37499972060316933), r9, 1.2899999618530273)
			r27 = fma(1.1428567779307868, r18, 0.92000001668930054)
			r28 = fma(1.1428567779307868, r18, 0.92000001668930054)
			r29 = fma(1.1428567779307868, r18, 0.92000001668930054)
			r18 = fma((-0.37499972060316933), r9, 1.2899999618530273)
			r9 = (r3 + (-0.88999998569488525))
			r30 = (r11 < 0.0)
			r31 = (r30 and 1.0 or 0.0)
			r30 = (r3 + (-0.5))
			r32 = (r19 < 0.0)
			r33 = (r32 and 1.0 or 0.0)
			r32 = (r11 > 0.0)
			r11 = (r32 and 1.0 or 0.0)
			r32 = fma(r9, (-4.3636359695561184), 1.2300000190734863)
			r34 = (r19 > 0.0)
			r19 = (r34 and 1.0 or 0.0)
			r34 = fma(r9, (-4.3636359695561184), 1.2300000190734863)
			r35 = fma(r9, (-4.3636359695561184), 1.2300000190734863)
			r9 = fma(0.2608692947993656, r30, 1.2300000190734863)
			r36 = (0.0 - r31)
			r31 = (r36 + r11)
			r36 = fma(0.2608692947993656, r30, 1.2300000190734863)
			r11 = (0.0 - r33)
			r33 = (r11 + r19)
			r19 = A.InitRotateAttr[1]
			r11 = A.InitRotateAttr[2]
			r37 = A.InitRotateAttr[3]
			r38 = fma(0.2608692947993656, r30, 1.2300000190734863)
			r30 = (r3 >= 0)
			r39 = (r30 and 1.0 or 0.0)
			r30 = (r3 >= 0.059999998658895493)
			r40 = (r30 and 1.0 or 0.0)
			r30 = (r8 * 0)
			r8 = fma(r39, 0, 0)
			r41 = fma(r39, 0, 0)
			r42 = fma(r39, 0, 0)
			r43 = (r7 * 0)
			r7 = (0.0 - r40)
			r44 = fma(r39, r7, r39)
			r7 = fma(r30, 2.0, 0)
			r30 = (r3 >= 0.12999999523162842)
			r39 = (r30 and 1.0 or 0.0)
			r30 = (r12 * 0)
			r12 = (r2 * 0)
			r2 = (r31 * 0)
			r31 = fma(r17, r44, r8)
			r17 = fma(r21, r44, r41)
			r21 = (r3 >= 0.20000000298023224)
			r41 = (r21 and 1.0 or 0.0)
			r21 = (r7 * r43)
			r8 = (0.0 - r39)
			r45 = fma(r40, r8, r40)
			r8 = (r43 * r37)
			r43 = fma(r30, 2.0, 0)
			r30 = fma(r22, r44, r42)
			r22 = fma(r12, 2.0, 0.087266460061073303)
			r12 = (0.0 - r41)
			r44 = fma(r39, r12, r39)
			r12 = fma(r14, r45, r17)
			r17 = fma(r8, (-2.0), r37)
			r37 = fma(r13, r45, r31)
			r31 = fma(r10, r45, r30)
			r45 = A.ScaleAttr[4]
			r30 = (r43 * r2)
			r10 = A.LocalVecAttr[1]
			r13 = A.LocalVecAttr[2]
			r8 = A.LocalVecAttr[3]
			r14 = fma(r21, (-2.0), r7)
			r7 = (r33 * 0)
			r33 = fma(r27, r44, r37)
			r27 = fma(r28, r44, r12)
			r12 = fma(r29, r44, r31)
			r31 = fma(r30, (-2.0), r43)
			r30 = A.LocalPosAttr[1]
			r43 = A.LocalPosAttr[2]
			r44 = A.LocalPosAttr[3]
			r29 = (r1 + D[2][4])
			r28 = (r3 >= 0.5)
			r37 = (r28 and 1.0 or 0.0)
			r28 = (r22 * r7)
			r21 = (r2 * r19)
			r2 = (r7 * r11)
			r7 = (0.0 - r37)
			r39 = fma(r41, r7, r41)
			r41 = (r29 * r29)
			r7 = fma(r28, (-2.0), r22)
			r22 = fma(r21, (-2.0), r19)
			r21 = (r15 + (-0.5))
			r15 = (r3 >= 0.73000001907348633)
			r19 = (r15 and 1.0 or 0.0)
			r15 = fma(r2, (-2.0), r11)
			r11 = (r41 * 0)
			r41 = fma(r23, r39, r33)
			r33 = fma(r24, r39, r27)
			r27 = fma(r25, r39, r12)
			r12 = fma(r21, 0, r17)
			r17 = (r4 + (-0.5))
			r4 = (0.0 - r19)
			r21 = fma(r37, r4, r37)
			r4 = (r5 + (-0.5))
			r5 = (r11 * 0.5)
			r37 = (r5 * (-1))
			r5 = (r11 * 0.5)
			r25 = (r5 * 0)
			r5 = (r11 * 0.5)
			r11 = (r5 * 0)
			r5 = fma(r17, 0, r22)
			r17 = (r3 >= 0.88999998569488525)
			r22 = (r17 and 1.0 or 0.0)
			r17 = fma(r29, r10, r11)
			r10 = A.ScaleAttr[2]
			r11 = fma(r29, r13, r37)
			r13 = A.ScaleAttr[3]
			r37 = fma(r36, r21, r33)
			r33 = fma(r38, r21, r27)
			r38 = (0.0 - r22)
			r27 = fma(r19, r38, r19)
			r38 = (r3 >= 1)
			r3 = (r38 and 1.0 or 0.0)
			r38 = fma(r9, r21, r41)
			r9 = fma(r4, 0, r15)
			r4 = fma(r17, r45, r30)
			r17 = fma(r31, r1, r5)
			r5 = fma(r26, r27, r37)
			r26 = (0.0 - r3)
			r37 = fma(r22, r26, r22)
			r26 = fma(r18, r27, r33)
			r33 = fma(r20, r27, r38)
			r20 = fma(r7, r1, r9)
			r9 = fma(r29, r8, r25)
			r8 = (r4 * D[6][1])
			r25 = fma(r34, r37, r5)
			r34 = fma(r35, r37, r26)
			r35 = (r4 * D[4][1])
			r26 = fma(r14, r1, r12)
			r12 = fma(r11, r45, r43)
			r11 = (r4 * D[5][1])
			r4 = fma(r32, r37, r33)
			r32 = fma(r3, 0.75, r25)
			r25 = fma(r3, 0.75, r34)
			r34 = fma(r9, r45, r44)
			r45 = fma(r12, D[5][2], r11)
			r11 = sin(r17)
			r9 = cos(r17)
			r17 = fma(r3, 0.75, r4)
			r4 = sin(r20)
			r3 = cos(r20)
			r20 = fma(r12, D[6][2], r8)
			r8 = cos(r26)
			r44 = (r32 * r10)
			r10 = sin(r26)
			r26 = (r25 * r13)
			r25 = (r6 * r17)
			r6 = fma(r12, D[4][2], r35)
			r35 = fma(r34, D[5][3], r45)
			r45 = fma(r34, D[6][3], r20)
			r20 = (r16 * r44)
			r44 = (r16 * r26)
			r26 = (r16 * r25)
			r16 = (r11 * r4)
			r25 = (r9 * r3)
			r12 = (r4 * r9)
			K[22] = (r8 * r4)
			K[11] = (r20 * D[3][3])
			K[19] = (r8 * r9)
			K[25] = (r8 * r11)
			r9 = (r11 * r3)
			K[16] = (r8 * r3)
			K[29] = fma(r10, r25, r16)
			K[27] = fma(r10, r16, r25)
			K[28] = (r26 * D[3][2])
			r26 = fma(r34, D[4][3], r6)
			r34 = (0.0 - r12)
			K[30] = fma(r10, r9, r34)
			r34 = (0.0 - r9)
			K[31] = fma(r10, r12, r34)
			K[23] = (r44 * D[3][4])
			K[32] = (r26 + D[4][4])
			K[20] = (0.0 - r10)
			K[13] = (r35 + D[5][4])
			r35 = (0.0 - W[17][1])
			r10 = (K[32] + r35)
			r35 = (0.0 - W[17][2])
			r26 = (K[13] + r35)
			r35 = (r10 * r10)
			K[12] = (r45 + D[6][4])
			r45 = fma(r26, r26, r35)
			r26 = (0.0 - W[17][3])
			r35 = (K[12] + r26)
			r26 = fma(r35, r35, r45)
			r45 = sqrt(r26)
			r26 = mn(r45, 2)
			K[10] = (r26 * 0.5)
			K[9] = (0.0 - K[32])
			K[7] = (0.0 - K[13])
			K[33] = (0.0 - K[12])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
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
			r6 = (K[11] * r5)
			r5 = (K[28] * r8)
			r8 = (r6 * K[20])
			r9 = (K[23] * r7)
			r7 = (r6 * K[19])
			r10 = fma(r5, K[16], r8)
			r8 = (r6 * K[25])
			r11 = fma(r5, K[29], r7)
			r7 = fma(K[22], r9, r10)
			r10 = (0.0 * r6)
			r6 = fma(r5, K[30], r8)
			r8 = fma(K[31], r9, r11)
			r11 = (0.0 + r7)
			r7 = fma(0.0, r5, r10)
			r5 = fma(K[27], r9, r6)
			r6 = (0.0 + r8)
			r8 = (r11 * K[24])
			r10 = fma(0.0, r9, r7)
			r9 = (r11 * K[34])
			r7 = (0.0 + r5)
			r5 = fma(r6, K[26], r8)
			r8 = (r10 + 1.0)
			r10 = (r11 * K[8])
			r11 = fma(r6, K[21], r9)
			r9 = fma(r7, K[18], r5)
			r5 = fma(r6, K[17], r10)
			r10 = fma(r7, K[15], r11)
			r11 = fma(K[32], r8, r9)
			r9 = fma(r7, K[14], r5)
			r7 = fma(K[13], r8, r10)
			r10 = (K[9] + r11)
			r11 = fma(K[12], r8, r9)
			r8 = (K[7] + r7)
			r7 = fma(K[10], r10, K[32])
			r10 = (K[33] + r11)
			r11 = fma(K[10], r8, K[13])
			r8 = (r7 * W[9][1])
			r9 = (r7 * W[11][1])
			r5 = (r7 * W[10][1])
			r6 = (r7 * W[8][1])
			r7 = fma(K[10], r10, K[12])
			r10 = fma(r11, W[9][2], r8)
			r8 = fma(r11, W[11][2], r9)
			r9 = fma(r11, W[10][2], r5)
			r5 = fma(r11, W[8][2], r6)
			r11 = fma(r7, W[9][3], r10)
			r10 = fma(r7, W[11][3], r8)
			r8 = fma(r7, W[10][3], r9)
			r9 = fma(r7, W[8][3], r5)
			r7 = (r11 + W[9][4])
			r11 = (r10 + W[11][4])
			r10 = (r8 + W[10][4])
			r8 = (r9 + W[8][4])
			r2 = r8
			r3 = r7
			r1 = r10
			r4 = r11
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

