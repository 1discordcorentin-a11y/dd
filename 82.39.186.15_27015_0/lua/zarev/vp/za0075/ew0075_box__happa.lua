-- oink.industries
-- lua source: lua/zarev/vp/za0075/ew0075_box__happa.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48, r49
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
			r2 = r5
			if r12 then
				r13 = rsq(r8)
				r8 = r13
			else
				r8 = 0
			end
			r13 = r8
			if r9 then
				r14 = rsq(r10)
				r10 = r14
			else
				r10 = 0
			end
			r14 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				r15 = r10
			else
				r15 = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				r16 = r10
			else
				r16 = 0
			end
			if r12 then
				r10 = (r8 * D[8][2])
				r17 = r10
			else
				r17 = 0
			end
			r10 = r17
			if r12 then
				r17 = (r8 * D[9][2])
				r18 = r17
			else
				r18 = 0
			end
			r17 = (r7 + r6)
			r6 = r18
			if r11 then
				r11 = (r5 * D[10][1])
				r2 = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r13 = r11
			end
			r11 = r13
			if (not r12) then
				r11 = 0
			end
			r13 = r11
			if (not r12) then
				r6 = 0
			end
			if (not r12) then
				r10 = 0
			end
			r12 = r10
			if (not r9) then
				r14 = 0
			end
			r8 = r14
			if r9 then
				r5 = (r14 * D[8][3])
				r18 = r5
			else
				r18 = 0
			end
			r5 = r18
			if r9 then
				r18 = (r14 * D[9][3])
				r7 = r18
			else
				r7 = 0
			end
			if r9 then
				r18 = (r14 * D[10][3])
				r8 = r18
			end
			if (not r9) then
				r5 = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r18 = A.RandomAttr[3]
			r14 = (r9 + r18)
			r19 = (r4 + r9)
			r20 = (r4 + r18)
			r21 = (r4 * 2.0)
			r22 = floor(r21)
			r21 = fma(r19, 0.5, (-0.5))
			r19 = fma(r14, 0.5, (-0.5))
			r14 = fma(r20, 0.5, (-0.5))
			r20 = (r22 < 0.0)
			r23 = (r20 and 1.0 or 0.0)
			r20 = (r22 > 0.0)
			r22 = (r20 and 1.0 or 0.0)
			r20 = (0.0 - r23)
			r23 = (r20 + r22)
			r22 = (r18 * 2.0)
			r20 = floor(r22)
			r22 = (r9 * 2.0)
			r24 = floor(r22)
			r22 = (r3 + (-0.87000000476837158))
			r25 = (r3 + (-0.27000001072883606))
			r26 = (r3 + 0)
			r27 = (r3 + (-0.059999998658895493))
			r28 = (r20 < 0.0)
			r29 = (r28 and 1.0 or 0.0)
			r28 = fma(r22, (-2.6153847388261919), 0.34000000357627869)
			r30 = (r20 > 0.0)
			r20 = (r30 and 1.0 or 0.0)
			r30 = fma(r22, (-2.6153847388261919), 0.34000000357627869)
			r31 = fma(r22, (-0.92307699361496676), 0.5)
			r22 = fma((-0.63636357478858974), r25, 0.93000000715255737)
			r32 = fma((-0.63636357478858974), r25, 0.93000000715255737)
			r33 = fma((-0.59090907243657687), r25, 1)
			r25 = fma(r26, 16.666667039195705, 0)
			r34 = fma(r26, 16.666667039195705, 0)
			r35 = fma(r26, 16.666667039195705, 0)
			r26 = (r24 < 0.0)
			r36 = (r26 and 1.0 or 0.0)
			r26 = fma((-0.33333328011490354), r27, 1)
			r37 = (r24 > 0.0)
			r24 = (r37 and 1.0 or 0.0)
			r37 = fma((-0.33333328011490354), r27, 1)
			r38 = fma(0, r27, 1)
			r27 = (r3 + (-0.69999998807907104))
			r39 = (0.0 - r29)
			r29 = (r39 + r20)
			r39 = (r14 * 0)
			r14 = fma(r27, (-1.4117644480768214), 0.57999998331069946)
			r20 = fma(r27, (-1.4117644480768214), 0.57999998331069946)
			r40 = fma(r27, (-1), 0.67000001668930054)
			r27 = (0.0 - r36)
			r36 = (r27 + r24)
			r27 = (r3 >= 0)
			r24 = (r27 and 1.0 or 0.0)
			r27 = fma(r39, 2.0, 0)
			r39 = (r3 >= 0.059999998658895493)
			r41 = (r39 and 1.0 or 0.0)
			r39 = (r3 + (-0.49000000953674316))
			r42 = fma(r24, 0, 0)
			r43 = fma(r24, 0, 0)
			r44 = fma(r24, 0, 0)
			r45 = (0.0 - r41)
			r46 = fma(r24, r45, r24)
			r45 = (r21 * 0)
			r21 = (r19 * 0.034906584769487381)
			r19 = fma(r35, r46, r44)
			r35 = fma(r25, r46, r42)
			r25 = (r3 >= 0.27000001072883606)
			r42 = (r25 and 1.0 or 0.0)
			r25 = fma((-1.0000002838316708), r39, 0.79000002145767212)
			r44 = fma((-1.0000002838316708), r39, 0.79000002145767212)
			r24 = fma((-0.95238099292833389), r39, 0.87000000476837158)
			r39 = fma(r45, 2.0, 0)
			r45 = fma(r21, 2.0, 0.069813169538974762)
			r21 = (r36 * 0)
			r36 = (r23 * 0)
			r23 = (0.0 - r42)
			r47 = fma(r41, r23, r41)
			r41 = A.InitRotateAttr[1]
			r23 = A.InitRotateAttr[2]
			r48 = A.InitRotateAttr[3]
			r49 = fma(r34, r46, r43)
			r34 = (r29 * 0)
			r29 = fma(r26, r47, r35)
			r35 = fma(r37, r47, r49)
			r37 = (r3 >= 0.49000000953674316)
			r49 = (r37 and 1.0 or 0.0)
			r37 = fma(r38, r47, r19)
			r19 = (r45 * r34)
			r38 = (0.0 - r49)
			r47 = fma(r42, r38, r42)
			r38 = A.ScaleAttr[4]
			r42 = (r39 * r21)
			r26 = fma(r22, r47, r29)
			r22 = fma(r19, (-2.0), r45)
			r19 = (r27 * r36)
			r45 = fma(r32, r47, r35)
			r32 = fma(r33, r47, r37)
			r33 = fma(r42, (-2.0), r39)
			r42 = (r21 * r41)
			r21 = A.LocalVecAttr[1]
			r39 = A.LocalVecAttr[2]
			r47 = A.LocalVecAttr[3]
			r37 = (r1 + D[2][4])
			r35 = fma(r19, (-2.0), r27)
			r19 = (r3 >= 0.69999998807907104)
			r27 = (r19 and 1.0 or 0.0)
			r19 = (r34 * r23)
			r34 = (r36 * r48)
			r36 = fma(r42, (-2.0), r41)
			r42 = (r37 * r37)
			r41 = (0.0 - r27)
			r29 = fma(r49, r41, r49)
			r49 = fma(r19, (-2.0), r23)
			r23 = (r42 * 0)
			r42 = fma(r34, (-2.0), r48)
			r34 = fma(r25, r29, r26)
			r26 = (r23 * 0.5)
			r25 = (r26 * (-1))
			r26 = (r23 * 0.5)
			r48 = (r26 * 0)
			r26 = (r23 * 0.5)
			r23 = (r26 * 0)
			r26 = (r25 * r6)
			r19 = (r25 * r16)
			r41 = fma(r24, r29, r32)
			r24 = (r25 * r7)
			r25 = (r1 * r1)
			r32 = fma(r44, r29, r45)
			r44 = fma(r10, r23, r26)
			r26 = fma(r23, r15, r19)
			r19 = (r4 + (-0.5))
			r4 = fma(r23, r5, r24)
			r23 = (r18 + (-0.5))
			r18 = (r9 + (-0.5))
			r9 = (r25 * 0)
			r25 = fma(r18, 6.2831854820251465, r49)
			r49 = fma(r23, 0, r42)
			r42 = fma(r19, 0, r36)
			r19 = (r9 * 0.5)
			r36 = (r19 * (-1))
			r19 = (r9 * 0.5)
			r23 = (r19 * 0)
			r19 = fma(r48, r11, r44)
			r44 = (r9 * 0.5)
			r9 = (r44 * 0)
			r44 = (r36 * r16)
			r16 = (r36 * r6)
			r18 = (r36 * r7)
			r36 = fma(r48, r2, r26)
			r26 = fma(r48, r8, r4)
			r48 = (r1 < 0.0010000000474974513)
			r4 = fma(r9, r15, r44)
			r15 = fma(r10, r9, r16)
			r16 = fma(r9, r5, r18)
			r9 = fma(r37, r21, r36)
			r36 = fma(r37, r39, r19)
			r19 = fma(r37, r47, r26)
			r26 = fma(r23, r2, r4)
			r4 = fma(r23, r11, r15)
			r15 = fma(r23, r8, r16)
			r23 = (r3 >= 0.87000000476837158)
			r16 = (r23 and 1.0 or 0.0)
			r23 = fma(r1, r39, r4)
			r4 = (0.0 - r16)
			r2 = fma(r27, r4, r27)
			r27 = fma(r1, r47, r15)
			r15 = fma(r1, r21, r26)
			r26 = r15
			r15 = r23
			r23 = r27
			if r48 then
				r48 = (r21 * r21)
				r27 = fma(r39, r39, r48)
				r48 = fma(r47, r47, r27)
				r27 = rsq(r48)
				r48 = (r27 * r21)
				r21 = (r27 * r39)
				r39 = (r27 * r47)
				r27 = fma(r48, (-0.0010000000474974513), r9)
				r48 = fma(r21, (-0.0010000000474974513), r36)
				r21 = fma(r39, (-0.0010000000474974513), r19)
				r26 = r27
				r15 = r48
				r23 = r21
			end
			r21 = (0.0 - r26)
			r26 = (r9 + r21)
			r21 = A.LocalPosAttr[1]
			r48 = A.LocalPosAttr[2]
			r27 = A.LocalPosAttr[3]
			r39 = fma(r20, r2, r32)
			r20 = (0.0 - r15)
			r15 = (r36 + r20)
			r20 = (r3 >= 1)
			r3 = (r20 and 1.0 or 0.0)
			r20 = fma(r33, r1, r42)
			r42 = (0.0 - r23)
			r23 = (r19 + r42)
			r42 = (r26 * D[4][1])
			r33 = (r26 * D[5][1])
			r32 = fma(r14, r2, r34)
			r14 = (0.0 - r3)
			r34 = fma(r16, r14, r16)
			r16 = fma(r40, r2, r41)
			r2 = (r26 * D[6][1])
			r26 = fma(r15, D[4][2], r42)
			r42 = fma(r15, D[5][2], r33)
			r33 = fma(r28, r34, r32)
			r32 = fma(r30, r34, r39)
			r39 = fma(r23, D[4][3], r26)
			r26 = fma(r15, D[6][2], r2)
			r15 = fma(r31, r34, r16)
			r31 = fma(r23, D[5][3], r42)
			r42 = fma(r35, r1, r49)
			r35 = (0.0 + r39)
			r39 = fma(r9, r38, r21)
			r21 = fma(r23, D[6][3], r26)
			r23 = (0.0 + r31)
			r31 = fma(r36, r38, r48)
			r48 = fma(r22, r1, r25)
			r22 = (r35 * r35)
			r1 = (r39 * D[4][1])
			r25 = (0.0 + r21)
			r21 = fma(r19, r38, r27)
			r38 = (r39 * D[5][1])
			r27 = fma(r23, r23, r22)
			r22 = fma(r31, D[4][2], r1)
			r1 = A.ScaleAttr[2]
			r26 = fma(r31, D[5][2], r38)
			r38 = fma(r3, 0, r33)
			r33 = A.ScaleAttr[3]
			r49 = fma(r25, r25, r27)
			r27 = fma(r21, D[4][3], r22)
			r22 = sqrt(r49)
			r49 = fma(r21, D[5][3], r26)
			r26 = fma(r3, 0, r32)
			r32 = fma(r3, 0.37999999523162842, r15)
			r3 = (r39 * D[6][1])
			r39 = (r17 * r38)
			K[14] = (r27 + D[4][4])
			K[13] = (r49 + D[5][4])
			r49 = fma(r31, D[6][2], r3)
			r31 = (0.0 - W[17][1])
			r3 = (K[14] + r31)
			r31 = (r22 < 0.0010000000474974513)
			r22 = (0.0 - W[17][2])
			r27 = (K[13] + r22)
			r22 = (r26 * r1)
			r1 = (r3 * r3)
			r3 = fma(r21, D[6][3], r49)
			r21 = fma(r27, r27, r1)
			r27 = r23
			r23 = r25
			r25 = r35
			if r31 then
				r31 = (r9 * D[6][1])
				r35 = (r9 * D[5][1])
				r1 = (r9 * D[4][1])
				r9 = fma(r36, D[6][2], r31)
				r31 = fma(r36, D[5][2], r35)
				r35 = fma(r36, D[4][2], r1)
				r36 = fma(r19, D[6][3], r9)
				r9 = fma(r19, D[5][3], r31)
				r31 = fma(r19, D[4][3], r35)
				r19 = (0.0 + r36)
				r36 = (0.0 + r9)
				r9 = (0.0 + r31)
				r27 = r36
				r23 = r19
				r25 = r9
			end
			K[21] = (r3 + D[6][4])
			r3 = sin(r42)
			r9 = cos(r48)
			r19 = cos(r42)
			r42 = sin(r20)
			r36 = cos(r20)
			r20 = (r32 * r33)
			r33 = (0.0 - W[17][3])
			r32 = (K[21] + r33)
			r33 = (r27 * r11)
			r31 = (r23 * r6)
			K[17] = (r22 * D[3][3])
			r22 = fma(r32, r32, r21)
			r32 = sin(r48)
			r48 = (r3 * r9)
			r21 = (r31 == r33)
			r33 = sqrt(r22)
			r22 = (r3 * r42)
			r31 = (r3 * r36)
			r3 = (r19 * r36)
			r35 = (r19 * r9)
			r1 = (r42 * r9)
			r49 = (r36 * r9)
			K[15] = (r39 * D[3][2])
			r39 = (r42 * r19)
			r42 = fma(r32, r22, r3)
			r19 = fma(r32, r3, r22)
			r22 = (r25 * r25)
			r3 = (0.0 - r31)
			r9 = fma(r32, r39, r3)
			r3 = (0.0 - r39)
			r39 = fma(r32, r31, r3)
			K[12] = (r33 > 1)
			r31 = fma(r27, r27, r22)
			K[11] = (r20 * D[3][4])
			r20 = fma(r23, r23, r31)
			r31 = rsq(r20)
			r20 = r33
			if r21 then
				r22 = fma(r8, 0.0010000000474974513, r11)
				r13 = r22
			end
			r22 = r6
			if K[12] then
				r8 = 40
			else
				r8 = 0
			end
			r11 = r8
			if K[12] then
				r3 = (1.0 / r8)
				r11 = r3
			end
			if r21 then
				r3 = fma(r5, 0.0010000000474974513, r10)
				r12 = r3
			end
			r3 = mn(r33, 1)
			r10 = (r31 * r27)
			r27 = (r31 * r23)
			K[18] = r3
			if r21 then
				r21 = fma(r7, 0.0010000000474974513, r6)
				r22 = r21
			end
			r21 = (r31 * r25)
			if K[12] then
				r31 = mx(r33, 40)
				r20 = r31
			end
			r31 = (0.0 - r13)
			r33 = (r10 * r31)
			K[16] = (r3 * 1)
			r3 = (0.0 - r12)
			r31 = (r27 * r3)
			r3 = (0.0 - r22)
			r25 = (r21 * r3)
			if K[12] then
				r3 = (r20 * r11)
				K[18] = r3
			end
			r3 = (0.0 - r22)
			r22 = (0.0 - r33)
			r33 = fma(r27, r3, r22)
			r3 = (0.0 - r13)
			r13 = (0.0 - r31)
			r31 = fma(r21, r3, r13)
			r3 = (0.0 - r12)
			r12 = (0.0 - r25)
			r25 = fma(r10, r3, r12)
			r3 = (r33 * r33)
			r12 = fma(r31, r31, r3)
			r3 = fma(r25, r25, r12)
			r12 = rsq(r3)
			r3 = (r31 * r12)
			r31 = (r33 * r12)
			r33 = (r25 * r12)
			r25 = (r42 * r21)
			r12 = (r42 * r10)
			r13 = (r48 * r21)
			r22 = (r42 * r27)
			r42 = (r21 * r3)
			r20 = (r10 * r33)
			r11 = (r39 * r21)
			r6 = fma(r35, r31, r13)
			r13 = fma(r9, r33, r22)
			r22 = (0.0 - r42)
			r42 = fma(r10, r31, r22)
			r22 = (r27 * r31)
			r7 = (r48 * r10)
			r23 = fma(r9, r3, r12)
			r12 = (r39 * r10)
			r10 = (r48 * r27)
			r48 = (r39 * r27)
			r39 = fma(r9, r31, r25)
			r25 = (0.0 - r20)
			r20 = fma(r27, r3, r25)
			r27 = (0.0 - r22)
			r22 = fma(r21, r33, r27)
			r21 = fma(r35, r3, r7)
			r7 = fma(r35, r33, r10)
			K[8] = fma(r1, r42, r13)
			r13 = fma(r19, r31, r11)
			K[7] = fma(r1, r20, r39)
			K[24] = fma(r1, r22, r23)
			r23 = (0.0 - r20)
			K[23] = fma(r32, r23, r6)
			r23 = fma(r19, r3, r12)
			r3 = (0.0 - r22)
			K[10] = fma(r32, r3, r21)
			r21 = fma(r19, r33, r48)
			r19 = (0.0 - r42)
			K[9] = fma(r32, r19, r7)
			K[19] = fma(r49, r20, r13)
			K[22] = fma(r49, r22, r23)
			K[20] = fma(r49, r42, r21)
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[15] * r6)
			r6 = (K[17] * r8)
			r8 = (K[11] * r7)
			r7 = (r6 * K[7])
			r9 = (r6 * K[24])
			r10 = (r6 * K[8])
			r6 = fma(r5, K[23], r7)
			r7 = fma(r5, K[10], r9)
			r9 = fma(r5, K[9], r10)
			r5 = fma(r8, K[19], r6)
			r6 = fma(r8, K[22], r7)
			r7 = fma(r8, K[20], r9)
			r8 = (0.0 + r5)
			r5 = (0.0 + r6)
			r6 = (0.0 + r7)
			r7 = fma(K[16], r8, K[14])
			r9 = r7
			if K[12] then
				r7 = fma(r8, K[18], K[14])
				r9 = r7
			end
			r7 = fma(K[16], r5, K[13])
			r8 = r7
			if K[12] then
				r7 = fma(r5, K[18], K[13])
				r8 = r7
			end
			r7 = fma(K[16], r6, K[21])
			r5 = r7
			if K[12] then
				r7 = fma(r6, K[18], K[21])
				r5 = r7
			end
			r7 = (r9 * W[0][1])
			r6 = (r9 * W[1][1])
			r10 = fma(r8, W[0][2], r7)
			r7 = fma(r8, W[1][2], r6)
			r6 = fma(r5, W[0][3], r10)
			r10 = fma(r5, W[1][3], r7)
			r7 = (r6 + W[0][4])
			r6 = (r9 * W[2][1])
			r11 = (r10 + W[1][4])
			r10 = (r7 * W[6][1])
			r12 = (r7 * W[7][1])
			r7 = fma(r8, W[2][2], r6)
			r6 = fma(r11, W[6][2], r10)
			r10 = fma(r11, W[7][2], r12)
			r11 = (r9 * W[3][1])
			r12 = fma(r5, W[2][3], r7)
			r7 = fma(r8, W[3][2], r11)
			r11 = (r12 + W[2][4])
			r12 = fma(r5, W[3][3], r7)
			r7 = (r11 + 0)
			r11 = (r12 + W[3][4])
			r12 = fma(r7, W[7][3], r10)
			r10 = (r9 * W[11][1])
			r13 = (r9 * W[9][1])
			r14 = (r9 * W[8][1])
			r9 = fma(r7, W[6][3], r6)
			r7 = fma(r11, W[7][4], r12)
			r12 = (1.0 / r7)
			r7 = fma(r8, W[11][2], r10)
			r10 = fma(r8, W[9][2], r13)
			r13 = fma(r8, W[8][2], r14)
			r14 = fma(r11, W[6][4], r9)
			r9 = fma(r5, W[11][3], r7)
			r7 = fma(r5, W[9][3], r10)
			r10 = fma(r5, W[8][3], r13)
			r5 = (r14 * r12)
			r12 = (r9 + W[11][4])
			r9 = (r7 + W[9][4])
			r7 = (r10 + W[8][4])
			r10 = (r12 * r5)
			r2 = r7
			r4 = r9
			r1 = r10
			r3 = r12
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

