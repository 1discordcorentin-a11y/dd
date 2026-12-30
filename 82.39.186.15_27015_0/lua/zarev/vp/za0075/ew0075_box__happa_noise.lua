-- oink.industries
-- lua source: lua/zarev/vp/za0075/ew0075_box__happa_noise.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48, r49, r50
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
			r2 = (D[9][1] * D[9][1])
			r5 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = fma(D[10][3], D[10][3], r2)
			r2 = A.ScaleAttr[1]
			r7 = mn(0.0, r4)
			r8 = sqrt(r5)
			r9 = (r7 + (-0.0))
			r7 = clamp(r9, 0.0, 1.0)
			r9 = sqrt(r6)
			r10 = (r8 > 0.0)
			r8 = (r9 > 0.0)
			if r10 then
				r9 = rsq(r5)
				r5 = r9
			else
				r5 = 0
			end
			r9 = (r7 + r2)
			r7 = r5
			if (not r10) then
				r7 = 0
			end
			r5 = r7
			if r8 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if r10 then
				r6 = (r7 * D[10][2])
				r11 = r6
			else
				r11 = 0
			end
			r6 = r11
			if r10 then
				r12 = (r7 * D[9][2])
				r13 = r12
			else
				r13 = 0
			end
			r12 = r13
			if r10 then
				r10 = (r7 * D[8][2])
				r5 = r10
			end
			r10 = r5
			if (not r8) then
				r2 = 0
			end
			r7 = r2
			if r8 then
				r14 = (r2 * D[10][3])
				r15 = r14
			else
				r15 = 0
			end
			if r8 then
				r14 = (r2 * D[9][3])
				r16 = r14
			else
				r16 = 0
			end
			if r8 then
				r8 = (r2 * D[8][3])
				r7 = r8
			end
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = A.LocalDiffAttr[1]
			r2 = A.LocalDiffAttr[2]
			r14 = A.LocalDiffAttr[3]
			r17 = A.RandomAttr[2]
			r18 = A.RandomAttr[3]
			r19 = A.LocalPosAttr[1]
			r20 = A.LocalPosAttr[2]
			r21 = A.LocalPosAttr[3]
			r22 = (r8 * D[6][1])
			r23 = (r8 * D[5][1])
			r24 = (r8 * D[4][1])
			r8 = (r4 + r17)
			r25 = fma(r2, D[6][2], r22)
			r22 = fma(r2, D[5][2], r23)
			r23 = fma(r2, D[4][2], r24)
			r24 = (r17 + r18)
			r2 = (r4 + r18)
			r26 = fma(r8, 0.5, (-0.5))
			r8 = fma(r24, 0.5, (-0.5))
			r24 = fma(r2, 0.5, (-0.5))
			r2 = (r19 * D[6][1])
			r27 = (r19 * D[4][1])
			r28 = (r19 * D[5][1])
			r19 = fma(r20, D[4][2], r27)
			r27 = fma(r20, D[6][2], r2)
			r2 = fma(r20, D[5][2], r28)
			r28 = (r4 * 2.0)
			r20 = floor(r28)
			r28 = fma(r14, D[4][3], r23)
			r23 = (r17 * 2.0)
			r29 = floor(r23)
			r23 = (r20 < 0.0)
			r30 = (r23 and 1.0 or 0.0)
			r23 = fma(r14, D[5][3], r22)
			r22 = (r20 > 0.0)
			r20 = (r22 and 1.0 or 0.0)
			r22 = fma(r14, D[6][3], r25)
			r14 = (r3 + 0)
			r25 = fma(r21, D[4][3], r19)
			r19 = (r18 * 2.0)
			r31 = fma(r21, D[6][3], r27)
			r27 = floor(r19)
			r19 = fma(r21, D[5][3], r2)
			r21 = fma(16.666667039195705, r14, 0)
			r2 = fma(16.666667039195705, r14, 0)
			r32 = fma(16.666667039195705, r14, 0)
			r14 = (r3 + (-0.059999998658895493))
			r33 = (r29 < 0.0)
			r34 = (r33 and 1.0 or 0.0)
			r33 = (r3 + (-0.69999998807907104))
			r35 = (r29 > 0.0)
			r29 = (r35 and 1.0 or 0.0)
			r35 = (r3 + (-0.27000001072883606))
			r36 = (0.0 - r34)
			r34 = (r36 + r29)
			r29 = fma((-0.33333328011490354), r14, 1)
			r36 = fma((-0.33333328011490354), r14, 1)
			r37 = fma(0, r14, 1)
			r14 = fma((-0.63636357478858974), r35, 0.93000000715255737)
			r38 = fma((-0.63636357478858974), r35, 0.93000000715255737)
			r39 = fma((-0.59090907243657687), r35, 1)
			r35 = (r27 < 0.0)
			r40 = (r35 and 1.0 or 0.0)
			r35 = fma((-1.4117644480768214), r33, 0.57999998331069946)
			r41 = (r27 > 0.0)
			r27 = (r41 and 1.0 or 0.0)
			r41 = fma((-1.4117644480768214), r33, 0.57999998331069946)
			r42 = fma((-1), r33, 0.67000001668930054)
			r33 = (r3 + (-0.87000000476837158))
			r43 = (r26 * 0)
			r26 = (r3 >= 0)
			r44 = (r26 and 1.0 or 0.0)
			r26 = fma((-2.6153847388261919), r33, 0.34000000357627869)
			r45 = fma((-2.6153847388261919), r33, 0.34000000357627869)
			r46 = fma((-0.92307699361496676), r33, 0.5)
			r33 = (r3 >= 0.059999998658895493)
			r47 = (r33 and 1.0 or 0.0)
			r33 = (0.0 - r30)
			r30 = (r33 + r20)
			r33 = fma(r43, 2.0, 0)
			r43 = fma(r44, 0, 0)
			r20 = fma(r44, 0, 0)
			r48 = fma(r44, 0, 0)
			r49 = (0.0 - r44)
			r50 = fma(r47, r49, r44)
			r49 = (r8 * 0.034906584769487381)
			r8 = (r24 * 0)
			r24 = fma(r32, r50, r20)
			r32 = (r3 >= 0.27000001072883606)
			r20 = (r32 and 1.0 or 0.0)
			r32 = (0.0 - r40)
			r40 = (r32 + r27)
			r32 = fma(r49, 2.0, 0.034906584769487381)
			r49 = fma(r8, 2.0, 0)
			r8 = fma(r21, r50, r48)
			r21 = fma(r2, r50, r43)
			r2 = (0.0 - r20)
			r50 = fma(r47, r2, r47)
			r47 = (r3 >= 0.49000000953674316)
			r2 = (r47 and 1.0 or 0.0)
			r47 = (0.0 + r22)
			r22 = (r40 * 0)
			r40 = fma(r29, r50, r8)
			r29 = fma(r36, r50, r21)
			r36 = A.InitRotateAttr[1]
			r21 = A.InitRotateAttr[2]
			r8 = A.InitRotateAttr[3]
			r43 = (0.0 - r2)
			r48 = fma(r20, r43, r20)
			r20 = fma(r37, r50, r24)
			r37 = (r30 * 0)
			r30 = (r34 * 0)
			r34 = fma(r39, r48, r20)
			r39 = (r49 * r37)
			r20 = fma(r38, r48, r29)
			r29 = (r32 * r22)
			r38 = fma(r39, (-2.0), r49)
			r49 = (r33 * r30)
			r39 = (r30 * r36)
			r30 = fma(r29, (-2.0), r32)
			r32 = (r22 * r21)
			r22 = (r47 + 9.99999997E-07)
			r47 = (0.0 + r23)
			r23 = (r37 * r8)
			r37 = fma(r14, r48, r40)
			r48 = fma(r49, (-2.0), r33)
			r33 = (r47 * r11)
			r49 = (r22 * r13)
			r40 = fma(r23, (-2.0), r8)
			r23 = fma(r39, (-2.0), r36)
			r39 = (r3 + (-0.49000000953674316))
			K[7] = (r25 + D[4][4])
			r25 = fma(r32, (-2.0), r21)
			r32 = (r49 == r33)
			K[9] = (r19 + D[5][4])
			r19 = fma((-1.0000002838316708), r39, 0.79000002145767212)
			r33 = fma((-1.0000002838316708), r39, 0.79000002145767212)
			r49 = fma((-0.95238099292833389), r39, 0.87000000476837158)
			r39 = (r3 >= 0.69999998807907104)
			r21 = (r39 and 1.0 or 0.0)
			r39 = (0.0 - W[17][1])
			r36 = (K[7] + r39)
			r39 = (r4 + (-0.5))
			r4 = (r17 + (-0.5))
			if r32 then
				r17 = fma(r16, 0.0010000000474974513, r13)
				r12 = r17
			end
			r17 = (0.0 + r28)
			r28 = fma(r39, 0, r23)
			r39 = fma(r4, 1.5707963705062866, r25)
			r25 = (0.0 - W[17][2])
			r4 = (K[9] + r25)
			r25 = (r36 * r36)
			K[8] = (r31 + D[6][4])
			if r32 then
				r31 = fma(r15, 0.0010000000474974513, r11)
				r6 = r31
			end
			r31 = (r17 * r17)
			r15 = fma(r4, r4, r25)
			r4 = (0.0 - W[17][3])
			r25 = (K[8] + r4)
			if r32 then
				r32 = fma(r7, 0.0010000000474974513, r5)
				r10 = r32
			end
			r32 = (0.0 - r21)
			r7 = fma(r2, r32, r2)
			r32 = (r3 >= 0.87000000476837158)
			r2 = (r32 and 1.0 or 0.0)
			r32 = fma(r47, r47, r31)
			r31 = fma(r25, r25, r15)
			r15 = sqrt(r31)
			r31 = fma(r19, r7, r37)
			r37 = (0.0 - r2)
			r19 = fma(r21, r37, r21)
			r37 = (r3 >= 1)
			r3 = (r37 and 1.0 or 0.0)
			r37 = fma(r22, r22, r32)
			r32 = (r18 + (-0.5))
			r18 = rsq(r37)
			r37 = fma(r33, r7, r20)
			r20 = fma(r35, r19, r31)
			r31 = (0.0 - r3)
			r35 = fma(r2, r31, r2)
			r31 = fma(r49, r7, r34)
			r7 = fma(r48, r1, r28)
			r48 = fma(r32, 0, r40)
			r40 = fma(r41, r19, r37)
			r37 = fma(r30, r1, r39)
			r39 = fma(r26, r35, r20)
			r20 = fma(r42, r19, r31)
			r19 = fma(r38, r1, r48)
			r38 = fma(r45, r35, r40)
			r40 = (r17 * r18)
			r17 = (r47 * r18)
			r47 = fma(r3, 0, r39)
			r39 = A.ScaleAttr[2]
			r45 = (r22 * r18)
			r22 = A.ScaleAttr[3]
			r18 = fma(r46, r35, r20)
			r46 = (0.0 - r10)
			r20 = (r45 * r46)
			r46 = fma(r3, 0.37999999523162842, r18)
			r18 = fma(r3, 0, r38)
			r3 = (0.0 - r6)
			r38 = (0.0 - r20)
			r20 = fma(r40, r3, r38)
			r3 = (0.0 - r6)
			r6 = (r17 * r3)
			r3 = (0.0 - r12)
			r38 = (r40 * r3)
			r3 = sin(r19)
			r35 = cos(r19)
			r19 = (0.0 - r12)
			r12 = (0.0 - r6)
			r6 = fma(r45, r19, r12)
			r12 = sin(r7)
			r19 = mn(r15, 1)
			r1 = cos(r7)
			r7 = (0.0 - r10)
			r10 = (0.0 - r38)
			r38 = fma(r17, r7, r10)
			r10 = cos(r37)
			r7 = sin(r37)
			K[20] = (r19 * 1)
			r19 = (r18 * r39)
			r39 = (r6 * r6)
			K[23] = (r15 > 1)
			r18 = (r9 * r47)
			r9 = (r3 * r12)
			r47 = (r1 * r35)
			r37 = fma(r20, r20, r39)
			r39 = (r3 * r1)
			r48 = (r35 * r12)
			r31 = (r46 * r22)
			r46 = (r3 * r10)
			r22 = (r35 * r10)
			r35 = (r12 * r10)
			r12 = (r1 * r10)
			r10 = fma(r7, r9, r47)
			r1 = fma(r7, r47, r9)
			r9 = fma(r38, r38, r37)
			r37 = (0.0 - r39)
			r47 = fma(r7, r48, r37)
			r37 = (0.0 - r48)
			r48 = fma(r7, r39, r37)
			r39 = rsq(r9)
			r9 = r3
			r3 = r15
			if K[23] then
				r9 = 40
			end
			r37 = r9
			if K[23] then
				r42 = (1.0 / r9)
				r37 = r42
			end
			K[12] = (r31 * D[3][4])
			K[21] = (r19 * D[3][3])
			K[10] = (r18 * D[3][2])
			if K[23] then
				r18 = mx(r15, 40)
				r3 = r18
			end
			r18 = (r6 * r39)
			r6 = (r20 * r39)
			r20 = (r38 * r39)
			r39 = (r10 * r40)
			r38 = (r10 * r17)
			r15 = (r10 * r45)
			r10 = (r46 * r40)
			if K[23] then
				r19 = (r3 * r37)
				K[14] = r19
			else
				K[14] = 0
			end
			r19 = (r46 * r17)
			r37 = (r46 * r45)
			r46 = fma(r47, r18, r39)
			r39 = fma(r47, r6, r38)
			r38 = fma(r47, r20, r15)
			r15 = fma(r22, r18, r10)
			r10 = fma(r22, r6, r19)
			r19 = fma(r22, r20, r37)
			r22 = (r17 * r20)
			r37 = (r48 * r40)
			r47 = (r48 * r17)
			r3 = (r45 * r18)
			r31 = (r48 * r45)
			r48 = (r40 * r6)
			r42 = (0.0 - r22)
			r22 = fma(r45, r6, r42)
			r45 = fma(r1, r18, r37)
			r37 = (0.0 - r3)
			r3 = fma(r40, r20, r37)
			r37 = fma(r1, r20, r31)
			r31 = (0.0 - r48)
			r48 = fma(r17, r18, r31)
			r17 = fma(r1, r6, r47)
			K[18] = fma(r35, r22, r46)
			r46 = (0.0 - r22)
			K[19] = fma(r7, r46, r15)
			K[22] = fma(r35, r3, r39)
			r39 = (0.0 - r3)
			K[16] = fma(r7, r39, r10)
			K[17] = fma(r35, r48, r38)
			r35 = (0.0 - r48)
			K[15] = fma(r7, r35, r19)
			K[13] = fma(r12, r22, r45)
			K[11] = fma(r12, r48, r37)
			K[24] = fma(r12, r3, r17)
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[21] * r5)
			r5 = (K[12] * r7)
			r7 = (K[10] * r8)
			r8 = (r6 * K[18])
			r9 = (r6 * K[22])
			r10 = (r6 * K[17])
			r6 = fma(r7, K[19], r8)
			r8 = fma(r7, K[16], r9)
			r9 = fma(r7, K[15], r10)
			r7 = fma(r5, K[13], r6)
			r6 = fma(r5, K[24], r8)
			r8 = fma(r5, K[11], r9)
			r9 = (0.0 + r7)
			r7 = (0.0 + r6)
			r6 = (0.0 + r8)
			r8 = fma(K[20], r9, K[7])
			r5 = r8
			if K[23] then
				r8 = fma(r9, K[14], K[7])
				r5 = r8
			end
			r8 = fma(K[20], r7, K[9])
			r9 = r8
			if K[23] then
				r8 = fma(r7, K[14], K[9])
				r9 = r8
			end
			r8 = fma(K[20], r6, K[8])
			r7 = (r5 * W[0][1])
			r10 = r8
			if K[23] then
				r8 = fma(r6, K[14], K[8])
				r10 = r8
			end
			r8 = (r5 * W[1][1])
			r6 = fma(r9, W[0][2], r7)
			r7 = fma(r9, W[1][2], r8)
			r8 = fma(r10, W[0][3], r6)
			r6 = fma(r10, W[1][3], r7)
			r7 = (r5 * W[2][1])
			r11 = (r8 + W[0][4])
			r8 = (r6 + W[1][4])
			r6 = fma(r9, W[2][2], r7)
			r7 = (r11 * W[6][1])
			r12 = (r11 * W[7][1])
			r11 = (r5 * W[3][1])
			r13 = fma(r10, W[2][3], r6)
			r6 = fma(r8, W[6][2], r7)
			r7 = fma(r8, W[7][2], r12)
			r12 = fma(r9, W[3][2], r11)
			r11 = (r13 + W[2][4])
			r13 = fma(r10, W[3][3], r12)
			r12 = (r11 + 0)
			r11 = (r5 * W[9][1])
			r8 = (r13 + W[3][4])
			r13 = fma(r12, W[7][3], r7)
			r7 = (r5 * W[11][1])
			r14 = fma(r12, W[6][3], r6)
			r6 = fma(r9, W[9][2], r11)
			r11 = fma(r8, W[7][4], r13)
			r13 = (r5 * W[8][1])
			r5 = (1.0 / r11)
			r11 = fma(r9, W[11][2], r7)
			r7 = fma(r8, W[6][4], r14)
			r8 = fma(r9, W[8][2], r13)
			r9 = fma(r10, W[11][3], r11)
			r11 = fma(r10, W[9][3], r6)
			r6 = fma(r10, W[8][3], r8)
			r8 = (r7 * r5)
			r5 = (r9 + W[11][4])
			r9 = (r6 + W[8][4])
			r6 = (r11 + W[9][4])
			r11 = (r5 * r8)
			r2 = r9
			r4 = r6
			r1 = r11
			r3 = r5
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

