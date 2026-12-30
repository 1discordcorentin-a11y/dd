-- oink.industries
-- lua source: lua/zarev/vp/za0087/ew0087_sign__arc_outside.lua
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
			r4 = (D[9][1] * D[9][1])
			r2 = (D[10][1] * D[10][1])
			r5 = fma(D[9][2], D[9][2], r4)
			r4 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[9][3], D[9][3], r5)
			r5 = A.RandomAttr[1]
			r6 = fma(D[10][3], D[10][3], r4)
			r4 = sqrt(r2)
			r7 = sqrt(r6)
			r8 = (r4 > 0.0)
			r4 = A.ScaleAttr[1]
			r9 = (r7 > 0.0)
			r7 = mn(0.0, r5)
			if r8 then
				r10 = rsq(r2)
				r2 = r10
			else
				r2 = 0
			end
			r10 = r2
			if r9 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r8) then
				r10 = 0
			end
			r6 = r10
			r11 = (r7 + (-0.0))
			r7 = clamp(r11, 0.0, 1.0)
			if (not r9) then
				r2 = 0
			end
			r11 = (r7 + r4)
			r7 = r2
			if r8 then
				r4 = (r10 * D[10][2])
				r12 = r4
			else
				r12 = 0
			end
			r4 = r12
			if r8 then
				r13 = (r10 * D[9][2])
				r14 = r13
			else
				r14 = 0
			end
			r13 = r14
			if r9 then
				r15 = (r2 * D[10][3])
				r16 = r15
			else
				r16 = 0
			end
			if r9 then
				r15 = (r2 * D[9][3])
				r17 = r15
			else
				r17 = 0
			end
			if r8 then
				r8 = (r10 * D[8][2])
				r6 = r8
			end
			r8 = r6
			if r9 then
				r9 = (r2 * D[8][3])
				r7 = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r10 = (r5 + r9)
			r15 = (r9 + r2)
			r18 = (r5 + r2)
			r19 = fma(r10, 0.5, (-0.5))
			r10 = fma(r15, 0.5, (-0.5))
			r15 = fma(r18, 0.5, (-0.5))
			r18 = (r5 * 2.0)
			r20 = floor(r18)
			r18 = (r20 > 0.0)
			r21 = (r18 and 1.0 or 0.0)
			r18 = (r20 < 0.0)
			r20 = (r18 and 1.0 or 0.0)
			r18 = (r3 + 0)
			r22 = (r3 + (-0.15000000596046448))
			r23 = (r9 * 2.0)
			r24 = (0.0 - r20)
			r20 = (r21 + r24)
			r21 = floor(r23)
			r23 = (r2 * 2.0)
			r24 = fma(0.73333320087857246, r18, 0.37000000476837158)
			r25 = floor(r23)
			r23 = fma(0.73333320087857246, r18, 0.37000000476837158)
			r26 = fma(0.73333320087857246, r18, 0.37000000476837158)
			r18 = fma(0.15789474509759635, r22, 0.47999998927116394)
			r27 = A.LocalVecAttr[1]
			r28 = A.LocalVecAttr[2]
			r29 = A.LocalVecAttr[3]
			r30 = (r1 + D[2][4])
			r31 = fma(0.15789474509759635, r22, 0.47999998927116394)
			r32 = (r3 + (-0.34000000357627869))
			r33 = fma(0.15789474509759635, r22, 0.47999998927116394)
			r22 = (r21 > 0.0)
			r34 = (r22 and 1.0 or 0.0)
			r22 = (r3 + (-0.81999999284744263))
			r35 = (r21 < 0.0)
			r21 = (r35 and 1.0 or 0.0)
			r35 = fma(r32, 0.062500065968683849, 0.50999999046325684)
			r36 = (r1 < 0.0010000000474974513)
			r37 = (r25 > 0.0)
			r38 = (r37 and 1.0 or 0.0)
			r37 = (r25 < 0.0)
			r25 = (r37 and 1.0 or 0.0)
			r37 = fma(r32, 0.062500065968683849, 0.50999999046325684)
			r39 = fma(r32, 0.062500065968683849, 0.50999999046325684)
			r32 = fma(r22, 0, 0.54000002145767212)
			r40 = fma(r22, 0, 0.54000002145767212)
			r41 = (0.0 - r21)
			r21 = (r34 + r41)
			r41 = fma(r22, 0, 0.54000002145767212)
			r22 = (0.0 - r25)
			r25 = (r38 + r22)
			r38 = (r30 * (-0.15200313166341733))
			r22 = exp2(r38)
			r38 = fma(r22, (-9.4912190572137671), 9.4912190572137671)
			r22 = (0.0 - r38)
			r38 = (r30 + r22)
			r22 = (r38 * 9.9999976158147774)
			r38 = (r22 * 0)
			r22 = (r38 * 0)
			r34 = (r38 * (-1))
			r42 = (r38 * 0)
			r38 = (r30 * (-0.15200313166341733))
			r30 = exp2(r38)
			r38 = fma(r30, (-9.9999976158147774), 9.9999976158147774)
			r30 = fma(r38, r28, r34)
			r34 = fma(r38, r29, r42)
			r42 = fma(r38, r27, r22)
			r38 = (r1 * (-0.15200313166341733))
			r22 = exp2(r38)
			r38 = fma((-9.4912190572137671), r22, 9.4912190572137671)
			r22 = (0.0 - r38)
			r38 = (r1 + r22)
			r22 = (r38 * 9.9999976158147774)
			r38 = (r22 * 0)
			r22 = (r38 * 0)
			r43 = (r38 * (-1))
			r44 = (r38 * 0)
			r38 = (r1 * (-0.15200313166341733))
			r45 = exp2(r38)
			r38 = fma(r45, (-9.9999976158147774), 9.9999976158147774)
			r45 = (r3 >= 0)
			r46 = (r45 and 1.0 or 0.0)
			r45 = (r3 >= 0.15000000596046448)
			r47 = (r45 and 1.0 or 0.0)
			r45 = fma(r38, r27, r22)
			r22 = fma(r38, r28, r43)
			r43 = fma(r38, r29, r44)
			r38 = r45
			r45 = r22
			r22 = r43
			if r36 then
				r36 = (r27 * r27)
				r43 = fma(r28, r28, r36)
				r36 = fma(r29, r29, r43)
				r43 = rsq(r36)
				r36 = (r43 * r27)
				r27 = (r43 * r28)
				r28 = (r43 * r29)
				r29 = fma(r36, (-0.0010000000474974513), r42)
				r36 = fma(r27, (-0.0010000000474974513), r30)
				r27 = fma(r28, (-0.0010000000474974513), r34)
				r38 = r29
				r45 = r36
				r22 = r27
			end
			r27 = (r19 * 0)
			r19 = (r10 * 0)
			r10 = (r15 * 0)
			r15 = (0.0 - r38)
			r38 = (r42 + r15)
			r15 = fma(r46, (-0.37000000476837158), 0.37000000476837158)
			r36 = fma(r46, (-0.37000000476837158), 0.37000000476837158)
			r29 = fma(r46, (-0.37000000476837158), 0.37000000476837158)
			r28 = (0.0 - r46)
			r43 = fma(r47, r28, r46)
			r46 = fma(r27, 2.0, 0)
			r27 = fma(r19, 2.0, 0)
			r19 = fma(r10, 2.0, 0)
			r10 = (0.0 - r45)
			r45 = (r30 + r10)
			r10 = (r38 * D[4][1])
			r28 = fma(r23, r43, r29)
			r23 = (r38 * D[5][1])
			r29 = (0.0 - r22)
			r22 = (r34 + r29)
			r29 = (r38 * D[6][1])
			r38 = fma(r45, D[4][2], r10)
			r10 = fma(r26, r43, r36)
			r26 = fma(r24, r43, r15)
			r43 = fma(r45, D[5][2], r23)
			r23 = fma(r45, D[6][2], r29)
			r29 = fma(r22, D[4][3], r38)
			r38 = (r25 * 0)
			r25 = fma(r22, D[5][3], r43)
			r43 = fma(r22, D[6][3], r23)
			r22 = A.InitRotateAttr[1]
			r23 = A.InitRotateAttr[2]
			r45 = A.InitRotateAttr[3]
			r24 = (0.0 + r29)
			r29 = (r21 * 0)
			r21 = (r3 >= 0.34000000357627869)
			r15 = (r21 and 1.0 or 0.0)
			r21 = (0.0 + r25)
			r25 = r24
			r36 = r21
			r44 = (r24 * r24)
			r24 = (0.0 + r43)
			r43 = (0.0 - r15)
			r48 = fma(r47, r43, r47)
			r47 = r24
			r43 = (r3 >= 0.81999999284744263)
			r49 = (r43 and 1.0 or 0.0)
			r43 = fma(r21, r21, r44)
			r21 = (r3 >= 1)
			r3 = (r21 and 1.0 or 0.0)
			r21 = fma(r18, r48, r26)
			r26 = fma(r31, r48, r28)
			r31 = fma(r33, r48, r10)
			r10 = A.LocalPosAttr[1]
			r33 = A.LocalPosAttr[2]
			r48 = A.LocalPosAttr[3]
			r28 = (0.0 - r49)
			r18 = fma(r15, r28, r15)
			r28 = fma(r24, r24, r43)
			r43 = sqrt(r28)
			r28 = (r20 * 0)
			r20 = A.ScaleAttr[4]
			r24 = (r27 * r38)
			r15 = fma(r35, r18, r26)
			r35 = (r46 * r29)
			r26 = fma(r39, r18, r31)
			r39 = fma(r37, r18, r21)
			r37 = (r29 * r22)
			r29 = fma(r24, (-2.0), r27)
			r27 = (r19 * r28)
			r24 = (r38 * r23)
			r38 = (r28 * r45)
			r28 = (0.0 - r3)
			r18 = fma(r49, r28, r49)
			r28 = fma(r35, (-2.0), r46)
			r46 = (r43 < 0.0010000000474974513)
			r43 = fma(r27, (-2.0), r19)
			r19 = fma(r37, (-2.0), r22)
			r37 = fma(r24, (-2.0), r23)
			r23 = fma(r38, (-2.0), r45)
			r45 = fma(r40, r18, r39)
			r40 = fma(r32, r18, r15)
			r32 = fma(r41, r18, r26)
			if r46 then
				r46 = (r42 * D[6][1])
				r18 = (r42 * D[5][1])
				r26 = (r42 * D[4][1])
				r41 = fma(r30, D[6][2], r46)
				r46 = fma(r30, D[5][2], r18)
				r18 = fma(r30, D[4][2], r26)
				r26 = fma(r34, D[6][3], r41)
				r41 = fma(r34, D[5][3], r46)
				r46 = fma(r34, D[4][3], r18)
				r18 = (0.0 + r26)
				r26 = (0.0 + r41)
				r41 = (0.0 + r46)
				r25 = r41
				r36 = r26
				r47 = r18
			end
			r18 = (r25 * r25)
			r26 = A.ScaleAttr[2]
			r41 = (r5 + (-0.5))
			r5 = (r36 * r12)
			r46 = (r47 * r14)
			r15 = (r9 + (-0.5))
			r9 = fma(r42, r20, r10)
			r10 = fma(r36, r36, r18)
			r18 = fma(r41, 0, r19)
			r19 = (r2 + (-0.5))
			r2 = (r46 == r5)
			r5 = fma(r15, 0, r37)
			r37 = A.ScaleAttr[3]
			r15 = fma(r34, r20, r48)
			r34 = fma(r47, r47, r10)
			r10 = fma(r3, 0.54000002145767212, r40)
			r40 = rsq(r34)
			r34 = fma(r19, 0, r23)
			r23 = fma(r29, r1, r5)
			r29 = fma(r28, r1, r18)
			r28 = fma(r3, 0.54000002145767212, r32)
			r32 = fma(r3, 0.54000002145767212, r45)
			r45 = fma(r43, r1, r34)
			if r2 then
				r34 = fma(r16, 0.0010000000474974513, r12)
				r4 = r34
			end
			if r2 then
				r34 = fma(r7, 0.0010000000474974513, r6)
				r8 = r34
			end
			if r2 then
				r2 = fma(r17, 0.0010000000474974513, r14)
				r13 = r2
			end
			r2 = fma(r30, r20, r33)
			r20 = (r10 * r26)
			r10 = (r40 * r36)
			r36 = (r40 * r47)
			r47 = (r40 * r25)
			r25 = (r11 * r32)
			r32 = (0.0 - r4)
			r11 = (r10 * r32)
			r32 = (0.0 - r8)
			r40 = (r36 * r32)
			r32 = (0.0 - r13)
			r26 = (r47 * r32)
			r32 = (r28 * r37)
			r28 = cos(r29)
			K[14] = (r20 * D[3][3])
			r20 = sin(r23)
			r37 = (0.0 - r13)
			r13 = (0.0 - r11)
			r11 = fma(r36, r37, r13)
			r37 = cos(r23)
			r23 = (0.0 - r4)
			r4 = (0.0 - r40)
			r40 = fma(r47, r23, r4)
			r23 = cos(r45)
			r4 = (0.0 - r8)
			r8 = (0.0 - r26)
			r26 = fma(r10, r4, r8)
			K[21] = (r25 * D[3][2])
			K[13] = (r32 * D[3][4])
			r32 = sin(r45)
			r45 = (r11 * r11)
			r25 = (r9 * D[6][1])
			r4 = (r9 * D[4][1])
			r8 = (r9 * D[5][1])
			r9 = fma(r40, r40, r45)
			r45 = sin(r29)
			r29 = fma(r2, D[6][2], r25)
			r25 = fma(r2, D[4][2], r4)
			r4 = fma(r2, D[5][2], r8)
			r8 = (r28 * r20)
			r2 = (r28 * r23)
			r13 = fma(r26, r26, r9)
			r9 = (r37 * r28)
			r28 = rsq(r13)
			r13 = (r37 * r23)
			r30 = (r20 * r23)
			r33 = fma(r15, D[4][3], r25)
			r25 = fma(r15, D[5][3], r4)
			r4 = (r45 * r37)
			r37 = (r45 * r20)
			r20 = (r45 * r23)
			r45 = (r2 * r47)
			r23 = (r2 * r10)
			r17 = (r2 * r36)
			r2 = (0.0 - r8)
			r14 = fma(r32, r4, r2)
			r2 = (0.0 - r4)
			r4 = fma(r32, r8, r2)
			r2 = (r26 * r28)
			r26 = (r40 * r28)
			r40 = (r11 * r28)
			r28 = fma(r32, r9, r37)
			r11 = fma(r32, r37, r9)
			r37 = (r4 * r10)
			r9 = (r10 * r2)
			r8 = (0.0 - r26)
			r34 = fma(r32, r8, r23)
			r23 = (0.0 - r40)
			r8 = fma(r32, r23, r45)
			r45 = (r28 * r10)
			r23 = (r28 * r47)
			r6 = (r28 * r36)
			r28 = (r36 * r40)
			r7 = (0.0 - r9)
			r9 = fma(r36, r26, r7)
			r7 = (0.0 - r2)
			r16 = fma(r32, r7, r17)
			r32 = (r4 * r36)
			r36 = fma(r13, r26, r45)
			r45 = fma(r30, r26, r37)
			r37 = (r47 * r26)
			r26 = (r4 * r47)
			r4 = (0.0 - r28)
			r28 = fma(r47, r2, r4)
			r4 = fma(r13, r40, r23)
			K[8] = fma(r20, r9, r8)
			r8 = fma(r13, r2, r6)
			r6 = (0.0 - r37)
			r37 = fma(r10, r40, r6)
			r10 = fma(r30, r40, r26)
			K[12] = fma(r20, r28, r34)
			K[18] = fma(r14, r9, r4)
			K[20] = fma(r14, r28, r36)
			K[19] = fma(r20, r37, r16)
			K[9] = fma(r11, r9, r10)
			r9 = fma(r30, r2, r32)
			K[17] = fma(r11, r28, r45)
			K[16] = fma(r14, r37, r8)
			K[15] = (r33 + D[4][4])
			K[7] = fma(r11, r37, r9)
			r11 = fma(r15, D[6][3], r29)
			K[11] = (r25 + D[5][4])
			K[10] = (r11 + D[6][4])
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
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, (-2), r6)
			r6 = (K[14] * r5)
			r5 = (K[21] * r8)
			r8 = (K[13] * r7)
			r7 = (r6 * K[8])
			r9 = (r6 * K[12])
			r10 = fma(r5, K[18], r7)
			r7 = (r6 * K[19])
			r6 = fma(r5, K[20], r9)
			r9 = fma(r8, K[9], r10)
			r10 = fma(r5, K[16], r7)
			r5 = fma(r8, K[17], r6)
			r6 = (K[15] + r9)
			r9 = fma(r8, K[7], r10)
			r10 = (K[11] + r5)
			r5 = (0.0 + r6)
			r6 = (K[10] + r9)
			r9 = (0.0 + r10)
			r10 = (r5 * W[0][1])
			r8 = (r5 * W[1][1])
			r7 = (0.0 + r6)
			r6 = (r5 * W[2][1])
			r11 = (r5 * W[9][1])
			r12 = fma(r9, W[0][2], r10)
			r10 = fma(r9, W[1][2], r8)
			r8 = (r5 * W[3][1])
			r13 = fma(r9, W[2][2], r6)
			r6 = fma(r9, W[9][2], r11)
			r11 = fma(r7, W[0][3], r12)
			r12 = fma(r7, W[1][3], r10)
			r10 = fma(r7, W[2][3], r13)
			r13 = fma(r7, W[9][3], r6)
			r6 = (r11 + W[0][4])
			r11 = fma(r9, W[3][2], r8)
			r8 = (r12 + W[1][4])
			r12 = (r10 + W[2][4])
			r10 = (r6 * W[7][1])
			r14 = fma(r7, W[3][3], r11)
			r11 = (r6 * W[6][1])
			r6 = (r12 + 0)
			r12 = fma(r8, W[7][2], r10)
			r10 = (r14 + W[3][4])
			r14 = fma(r8, W[6][2], r11)
			r11 = fma(r6, W[7][3], r12)
			r12 = (r5 * W[11][1])
			r8 = (r5 * W[8][1])
			r5 = fma(r6, W[6][3], r14)
			r14 = fma(r10, W[7][4], r11)
			r11 = fma(r9, W[11][2], r12)
			r12 = (1.0 / r14)
			r14 = fma(r9, W[8][2], r8)
			r8 = fma(r10, W[6][4], r5)
			r10 = fma(r7, W[11][3], r11)
			r11 = fma(r7, W[8][3], r14)
			r7 = (r10 + W[11][4])
			r10 = (r8 * r12)
			r12 = (r13 + W[9][4])
			r13 = (r11 + W[8][4])
			r11 = (r10 * r7)
			r2 = r13
			r4 = r12
			r1 = r11
			r3 = r7
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

