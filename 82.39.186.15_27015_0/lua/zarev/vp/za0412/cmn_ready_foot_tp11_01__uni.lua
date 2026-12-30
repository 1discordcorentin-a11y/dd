-- oink.industries
-- lua source: lua/zarev/vp/za0412/cmn_ready_foot_tp11_01__uni.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48, r49, r50, r51, r52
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
			r23 = (r17 + r18)
			r26 = fma(r2, D[4][2], r24)
			r2 = (r4 + r18)
			r24 = fma(r8, 0.5, (-0.5))
			r8 = (r19 * D[6][1])
			r27 = (r19 * D[5][1])
			r28 = fma(r23, 0.5, (-0.5))
			r23 = (r19 * D[4][1])
			r19 = fma(r2, 0.5, (-0.5))
			r2 = fma(r20, D[6][2], r8)
			r8 = fma(r20, D[4][2], r23)
			r23 = fma(r20, D[5][2], r27)
			r20 = fma(r14, D[6][3], r25)
			r25 = fma(r14, D[5][3], r22)
			r22 = (r4 * 2.0)
			r27 = floor(r22)
			r22 = fma(r14, D[4][3], r26)
			r26 = (r18 * 2.0)
			r14 = floor(r26)
			r26 = (r17 * 2.0)
			r29 = floor(r26)
			r26 = (r3 + (-0.27000001072883606))
			r30 = (r27 < 0.0)
			r31 = (r30 and 1.0 or 0.0)
			r30 = (r14 < 0.0)
			r32 = (r30 and 1.0 or 0.0)
			r30 = fma((-0.63636357478858974), r26, 0.93000000715255737)
			r33 = (r27 > 0.0)
			r27 = (r33 and 1.0 or 0.0)
			r33 = fma((-0.63636357478858974), r26, 0.93000000715255737)
			r34 = (r14 > 0.0)
			r14 = (r34 and 1.0 or 0.0)
			r34 = fma((-0.59090907243657687), r26, 1)
			r26 = (r29 < 0.0)
			r35 = (r26 and 1.0 or 0.0)
			r26 = (r29 > 0.0)
			r29 = (r26 and 1.0 or 0.0)
			r26 = (0.0 - r31)
			r31 = (r26 + r27)
			r27 = (0.0 - r32)
			r32 = (r27 + r14)
			r27 = (r3 + (-0.059999998658895493))
			r14 = (0.0 - r35)
			r35 = (r14 + r29)
			r29 = fma((-0.33333328011490354), r27, 1)
			r14 = fma((-0.33333328011490354), r27, 1)
			r26 = fma(0, r27, 1)
			r27 = (r3 + 0)
			r36 = (r3 + (-0.69999998807907104))
			r37 = (r24 * 0)
			r24 = (r28 * 0.034906584769487381)
			r28 = (r3 + (-0.87000000476837158))
			r38 = (r19 * 0)
			r19 = fma(16.666667039195705, r27, 0)
			r39 = fma(16.666667039195705, r27, 0)
			r40 = fma(16.666667039195705, r27, 0)
			r27 = fma((-1.4117644480768214), r36, 0.57999998331069946)
			r41 = fma((-1.4117644480768214), r36, 0.57999998331069946)
			r42 = fma((-1), r36, 0.67000001668930054)
			r36 = fma(r37, 2.0, 0)
			r37 = fma(r24, 2.0, 0.069813169538974762)
			r24 = fma((-2.6153847388261919), r28, 0.34000000357627869)
			r43 = fma((-2.6153847388261919), r28, 0.34000000357627869)
			r44 = fma((-0.92307699361496676), r28, 0.5)
			r28 = fma(r38, 2.0, 0)
			r38 = (r3 >= 0)
			r45 = (r38 and 1.0 or 0.0)
			r38 = (r3 >= 0.059999998658895493)
			r46 = (r38 and 1.0 or 0.0)
			r38 = fma(r21, D[6][3], r2)
			r2 = fma(r21, D[4][3], r8)
			r8 = fma(r21, D[5][3], r23)
			r21 = fma(r45, 0, 0)
			r23 = fma(r45, 0, 0)
			r47 = fma(r45, 0, 0)
			r48 = (0.0 - r45)
			r49 = fma(r46, r48, r45)
			r45 = (r3 + (-0.49000000953674316))
			r48 = (r3 >= 0.27000001072883606)
			r50 = (r48 and 1.0 or 0.0)
			r48 = (r35 * 0)
			r35 = (r31 * 0)
			r31 = (0.0 + r20)
			r20 = fma(r40, r49, r23)
			r23 = fma((-1.0000002838316708), r45, 0.79000002145767212)
			r40 = fma((-1.0000002838316708), r45, 0.79000002145767212)
			r51 = fma((-0.95238099292833389), r45, 0.87000000476837158)
			r45 = fma(r19, r49, r47)
			r47 = fma(r39, r49, r21)
			r21 = (0.0 - r50)
			r39 = fma(r46, r21, r46)
			r21 = A.InitRotateAttr[1]
			r46 = A.InitRotateAttr[2]
			r49 = A.InitRotateAttr[3]
			r19 = (r3 >= 0.49000000953674316)
			r52 = (r19 and 1.0 or 0.0)
			r19 = (r32 * 0)
			r32 = (0.0 + r25)
			r25 = fma(r14, r39, r47)
			r14 = (0.0 - r52)
			r47 = fma(r50, r14, r50)
			r50 = fma(r26, r39, r20)
			r26 = (r28 * r35)
			r20 = fma(r29, r39, r45)
			r29 = (r31 + 9.99999997E-07)
			r31 = (r36 * r48)
			r39 = fma(r33, r47, r25)
			r25 = (r37 * r19)
			r33 = fma(r26, (-2.0), r28)
			r28 = fma(r30, r47, r20)
			r30 = (r19 * r46)
			r19 = (r32 * r11)
			r20 = (r29 * r13)
			r26 = fma(r25, (-2.0), r37)
			r25 = fma(r34, r47, r50)
			r34 = (r48 * r21)
			r48 = fma(r31, (-2.0), r36)
			r31 = (r20 == r19)
			r20 = fma(r34, (-2.0), r21)
			r21 = (r35 * r49)
			K[24] = (r2 + D[4][4])
			r2 = fma(r30, (-2.0), r46)
			r46 = fma(r21, (-2.0), r49)
			K[9] = (r8 + D[5][4])
			r8 = (r3 >= 0.69999998807907104)
			r21 = (r8 and 1.0 or 0.0)
			r8 = (0.0 - W[17][1])
			r49 = (K[24] + r8)
			r8 = (0.0 + r22)
			r22 = (0.0 - r21)
			r30 = fma(r52, r22, r52)
			if r31 then
				r22 = fma(r7, 0.0010000000474974513, r5)
				r10 = r22
			end
			if r31 then
				r22 = fma(r16, 0.0010000000474974513, r13)
				r12 = r22
			end
			if r31 then
				r31 = fma(r15, 0.0010000000474974513, r11)
				r6 = r31
			end
			r31 = (r3 >= 0.87000000476837158)
			r15 = (r31 and 1.0 or 0.0)
			r31 = (r8 * r8)
			r11 = fma(r40, r30, r39)
			r39 = (r18 + (-0.5))
			r18 = (r17 + (-0.5))
			r17 = (0.0 - r15)
			r40 = fma(r21, r17, r21)
			r17 = (r4 + (-0.5))
			r4 = fma(r32, r32, r31)
			r31 = fma(r51, r30, r25)
			r25 = fma(r23, r30, r28)
			r28 = fma(r17, 0, r20)
			r20 = fma(r29, r29, r4)
			r4 = rsq(r20)
			r20 = fma(r42, r40, r31)
			r42 = fma(r41, r40, r11)
			r11 = fma(r18, 6.2831854820251465, r2)
			r18 = fma(r27, r40, r25)
			r27 = (0.0 - W[17][2])
			r25 = (K[9] + r27)
			r27 = (r49 * r49)
			K[20] = (r38 + D[6][4])
			r38 = (r3 >= 1)
			r3 = (r38 and 1.0 or 0.0)
			r38 = fma(r26, r1, r11)
			r26 = fma(r25, r25, r27)
			r27 = (0.0 - W[17][3])
			r25 = (K[20] + r27)
			r27 = (0.0 - r3)
			r11 = fma(r15, r27, r15)
			r15 = A.ScaleAttr[3]
			r27 = fma(r39, 0, r46)
			r39 = (r32 * r4)
			r32 = fma(r25, r25, r26)
			r26 = sqrt(r32)
			r32 = fma(r24, r11, r18)
			r24 = fma(r43, r11, r42)
			r43 = fma(r44, r11, r20)
			r44 = (r29 * r4)
			r29 = A.ScaleAttr[2]
			r20 = (r8 * r4)
			r8 = (0.0 - r6)
			r4 = (r39 * r8)
			r8 = fma(r48, r1, r28)
			r48 = fma(r33, r1, r27)
			r1 = fma(r3, 0, r32)
			r32 = fma(r3, 0, r24)
			r24 = fma(r3, 0.37999999523162842, r43)
			r3 = (0.0 - r10)
			r43 = (r44 * r3)
			r3 = (0.0 - r12)
			r27 = (r20 * r3)
			r3 = (0.0 - r12)
			r12 = (0.0 - r4)
			r4 = fma(r44, r3, r12)
			r3 = cos(r38)
			r12 = sin(r48)
			r33 = (0.0 - r6)
			r6 = (0.0 - r43)
			r43 = fma(r20, r33, r6)
			r6 = cos(r48)
			K[17] = (r26 > 1)
			r48 = sin(r8)
			r33 = (0.0 - r10)
			r10 = (0.0 - r27)
			r27 = fma(r39, r33, r10)
			r10 = cos(r8)
			r8 = mn(r26, 1)
			r33 = (r24 * r15)
			r24 = sin(r38)
			r38 = (r32 * r29)
			r29 = (r9 * r1)
			K[23] = (r8 * 1)
			r8 = (r4 * r4)
			K[13] = (r33 * D[3][4])
			r33 = (r12 * r48)
			r1 = fma(r43, r43, r8)
			r8 = (r6 * r48)
			r9 = (r48 * r3)
			r32 = r48
			r48 = r26
			K[19] = r29
			if K[17] then
				r32 = 40
			end
			r15 = (r10 * r6)
			r28 = r32
			if K[17] then
				r11 = (1.0 / r32)
				r28 = r11
			end
			r11 = fma(r27, r27, r1)
			r1 = (r12 * r10)
			r32 = rsq(r11)
			r11 = (r10 * r3)
			r10 = (r12 * r3)
			r12 = (r6 * r3)
			r6 = fma(r24, r33, r15)
			r3 = fma(r24, r15, r33)
			r33 = (0.0 - r1)
			r15 = fma(r24, r8, r33)
			r33 = (0.0 - r8)
			r8 = fma(r24, r1, r33)
			if K[17] then
				r1 = mx(r26, 40)
				r48 = r1
			end
			K[7] = (r29 * D[3][2])
			K[8] = (r38 * D[3][3])
			if K[17] then
				r38 = (r48 * r28)
				K[19] = r38
			end
			r38 = (r4 * r32)
			r4 = (r43 * r32)
			r43 = (r6 * r20)
			r48 = (r6 * r39)
			r28 = (r27 * r32)
			r27 = (r6 * r44)
			r6 = (r10 * r39)
			r32 = (r10 * r20)
			r29 = (r10 * r44)
			r10 = fma(r15, r38, r43)
			r43 = fma(r15, r4, r48)
			r48 = fma(r15, r28, r27)
			r27 = fma(r12, r4, r6)
			r6 = (r39 * r28)
			r15 = fma(r12, r38, r32)
			r32 = fma(r12, r28, r29)
			r12 = (r8 * r39)
			r29 = (r8 * r20)
			r1 = (r8 * r44)
			r8 = (0.0 - r6)
			r6 = fma(r44, r4, r8)
			r8 = (r44 * r38)
			r44 = (r20 * r4)
			r26 = fma(r3, r4, r12)
			r4 = fma(r3, r38, r29)
			r29 = (0.0 - r8)
			r8 = fma(r20, r28, r29)
			r29 = fma(r3, r28, r1)
			r1 = (0.0 - r44)
			r44 = fma(r39, r38, r1)
			K[16] = fma(r9, r6, r10)
			K[18] = fma(r11, r6, r4)
			K[14] = fma(r9, r8, r43)
			r43 = (0.0 - r8)
			K[15] = fma(r24, r43, r27)
			K[21] = fma(r9, r44, r48)
			r48 = (0.0 - r6)
			K[12] = fma(r24, r48, r15)
			r48 = (0.0 - r44)
			K[10] = fma(r24, r48, r32)
			K[11] = fma(r11, r8, r26)
			K[22] = fma(r11, r44, r29)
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[13] * r7)
			r7 = (K[7] * r8)
			r8 = (K[8] * r5)
			r5 = (r8 * K[16])
			r9 = (r8 * K[14])
			r10 = (r8 * K[21])
			r8 = fma(r7, K[12], r5)
			r5 = fma(r7, K[15], r9)
			r9 = fma(r7, K[10], r10)
			r10 = fma(r6, K[18], r8)
			r8 = fma(r6, K[11], r5)
			r5 = fma(r6, K[22], r9)
			r6 = (0.0 + r10)
			r10 = (0.0 + r8)
			r8 = (0.0 + r5)
			r5 = fma(K[23], r6, K[24])
			r9 = r5
			if K[17] then
				r5 = fma(r6, K[19], K[24])
				r9 = r5
			end
			r5 = fma(K[23], r10, K[9])
			r6 = r5
			if K[17] then
				r5 = fma(r10, K[19], K[9])
				r6 = r5
			end
			r5 = fma(K[23], r8, K[20])
			r10 = r5
			if K[17] then
				r5 = fma(r8, K[19], K[20])
				r10 = r5
			end
			r5 = (r9 * W[0][1])
			r8 = (r9 * W[1][1])
			r7 = (r9 * W[2][1])
			r11 = fma(r6, W[0][2], r5)
			r5 = fma(r6, W[1][2], r8)
			r8 = fma(r6, W[2][2], r7)
			r7 = fma(r10, W[0][3], r11)
			r11 = fma(r10, W[2][3], r8)
			r8 = (r9 * W[3][1])
			r12 = fma(r10, W[1][3], r5)
			r5 = (r7 + W[0][4])
			r7 = (r11 + W[2][4])
			r11 = fma(r6, W[3][2], r8)
			r8 = (r12 + W[1][4])
			r12 = (r5 * W[7][1])
			r13 = (r5 * W[6][1])
			r5 = fma(r10, W[3][3], r11)
			r11 = (r7 + 0)
			r7 = fma(r8, W[7][2], r12)
			r12 = fma(r8, W[6][2], r13)
			r13 = (r5 + W[3][4])
			r5 = fma(r11, W[7][3], r7)
			r7 = (r9 * W[11][1])
			r8 = fma(r11, W[6][3], r12)
			r11 = fma(r13, W[7][4], r5)
			r5 = (r9 * W[9][1])
			r12 = (1.0 / r11)
			r11 = (r9 * W[8][1])
			r9 = fma(r6, W[11][2], r7)
			r7 = fma(r13, W[6][4], r8)
			r13 = fma(r6, W[9][2], r5)
			r5 = fma(r6, W[8][2], r11)
			r11 = fma(r10, W[11][3], r9)
			r9 = fma(r10, W[9][3], r13)
			r13 = fma(r10, W[8][3], r5)
			r5 = (r7 * r12)
			r7 = (r11 + W[11][4])
			r11 = (r13 + W[8][4])
			r13 = (r9 + W[9][4])
			r9 = (r7 * r5)
			r3 = r11
			r4 = r13
			r1 = r9
			r2 = r7
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

