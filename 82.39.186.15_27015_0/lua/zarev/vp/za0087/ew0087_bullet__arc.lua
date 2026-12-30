-- oink.industries
-- lua source: lua/zarev/vp/za0087/ew0087_bullet__arc.lua
local H = ...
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48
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
			r18 = (r9 * 2.0)
			r22 = floor(r18)
			r18 = (r3 + 0)
			r23 = (0.0 - r20)
			r20 = (r21 + r23)
			r21 = (r3 + (-0.15000000596046448))
			r23 = (r2 * 2.0)
			r24 = floor(r23)
			r23 = fma(0.73333320087857246, r18, 0.37000000476837158)
			r25 = fma(0.73333320087857246, r18, 0.37000000476837158)
			r26 = fma(0.73333320087857246, r18, 0.37000000476837158)
			r18 = fma(0.15789474509759635, r21, 0.47999998927116394)
			r27 = fma(0.15789474509759635, r21, 0.47999998927116394)
			r28 = fma(0.15789474509759635, r21, 0.47999998927116394)
			r21 = A.LocalVecAttr[1]
			r29 = A.LocalVecAttr[2]
			r30 = A.LocalVecAttr[3]
			r31 = (r1 + D[2][4])
			r32 = (r3 + (-0.34000000357627869))
			r33 = (r3 + (-0.81999999284744263))
			r34 = (r22 > 0.0)
			r35 = (r34 and 1.0 or 0.0)
			r34 = (r22 < 0.0)
			r22 = (r34 and 1.0 or 0.0)
			r34 = (r31 * r31)
			r36 = (r24 > 0.0)
			r37 = (r36 and 1.0 or 0.0)
			r36 = fma(r32, 0.062500065968683849, 0.50999999046325684)
			r38 = fma(r32, 0.062500065968683849, 0.50999999046325684)
			r39 = fma(r32, 0.062500065968683849, 0.50999999046325684)
			r32 = (r24 < 0.0)
			r24 = (r32 and 1.0 or 0.0)
			r32 = (r1 * r1)
			r40 = (r1 < 0.0010000000474974513)
			r41 = (r34 * 0)
			r34 = fma(r33, 0, 0.54000002145767212)
			r42 = fma(r33, 0, 0.54000002145767212)
			r43 = (0.0 - r24)
			r24 = (r37 + r43)
			r43 = (0.0 - r22)
			r22 = (r35 + r43)
			r35 = (r32 * 0)
			r32 = fma(r33, 0, 0.54000002145767212)
			r33 = (r41 * 0.5)
			r43 = (r33 * 0)
			r33 = (r41 * 0.5)
			r37 = (r33 * (-1))
			r33 = (r41 * 0.5)
			r41 = (r33 * 0)
			r33 = fma(r31, r29, r37)
			r37 = fma(r31, r30, r41)
			r41 = fma(r31, r21, r43)
			r43 = (r35 * 0.5)
			r31 = (r43 * 0)
			r43 = (r35 * 0.5)
			r44 = (r43 * (-1))
			r43 = (r35 * 0.5)
			r35 = (r43 * 0)
			r43 = (r3 >= 0)
			r45 = (r43 and 1.0 or 0.0)
			r43 = (r3 >= 0.15000000596046448)
			r46 = (r43 and 1.0 or 0.0)
			r43 = fma(r1, r21, r31)
			r31 = fma(r1, r29, r44)
			r44 = fma(r1, r30, r35)
			r35 = r43
			r43 = r31
			r31 = r44
			if r40 then
				r40 = (r21 * r21)
				r44 = fma(r29, r29, r40)
				r40 = fma(r30, r30, r44)
				r44 = rsq(r40)
				r40 = (r44 * r21)
				r21 = (r44 * r29)
				r29 = (r44 * r30)
				r30 = fma(r40, (-0.0010000000474974513), r41)
				r40 = fma(r21, (-0.0010000000474974513), r33)
				r21 = fma(r29, (-0.0010000000474974513), r37)
				r35 = r30
				r43 = r40
				r31 = r21
			end
			r21 = (r19 * 0)
			r19 = (r10 * 0)
			r10 = (r15 * 0)
			r15 = (0.0 - r35)
			r35 = (r41 + r15)
			r15 = fma(r45, (-0.37000000476837158), 0.37000000476837158)
			r40 = fma(r45, (-0.37000000476837158), 0.37000000476837158)
			r30 = fma(r45, (-0.37000000476837158), 0.37000000476837158)
			r29 = (0.0 - r45)
			r44 = fma(r46, r29, r45)
			r45 = fma(r21, 2.0, 0)
			r21 = fma(r19, 2.0, 0.0043633230961859226)
			r19 = fma(r10, 2.0, 0)
			r10 = (0.0 - r43)
			r43 = (r33 + r10)
			r10 = (r35 * D[4][1])
			r29 = fma(r25, r44, r30)
			r25 = (r35 * D[5][1])
			r30 = (0.0 - r31)
			r31 = (r37 + r30)
			r30 = (r35 * D[6][1])
			r35 = fma(r43, D[4][2], r10)
			r10 = fma(r26, r44, r40)
			r26 = fma(r23, r44, r15)
			r23 = fma(r43, D[5][2], r25)
			r25 = fma(r43, D[6][2], r30)
			r30 = (r24 * 1)
			r24 = fma(r31, D[4][3], r35)
			r35 = fma(r31, D[5][3], r23)
			r23 = (0.0 + r24)
			r24 = fma(r31, D[6][3], r25)
			r25 = A.InitRotateAttr[1]
			r31 = A.InitRotateAttr[2]
			r43 = A.InitRotateAttr[3]
			r44 = (r22 * 0)
			r22 = (r3 >= 0.34000000357627869)
			r15 = (r22 and 1.0 or 0.0)
			r22 = (0.0 + r35)
			r35 = (r3 >= 0.81999999284744263)
			r40 = (r35 and 1.0 or 0.0)
			r35 = (r23 * r23)
			r47 = (0.0 + r24)
			r24 = (0.0 - r15)
			r48 = fma(r46, r24, r46)
			r24 = (0.0 - r40)
			r46 = fma(r15, r24, r15)
			r15 = fma(r22, r22, r35)
			r35 = r23
			r23 = r22
			r22 = r47
			r24 = fma(r18, r48, r26)
			r26 = fma(r27, r48, r29)
			r29 = fma(r47, r47, r15)
			r15 = fma(r28, r48, r10)
			r48 = A.LocalPosAttr[1]
			r10 = A.LocalPosAttr[2]
			r28 = A.LocalPosAttr[3]
			r47 = (r45 * r44)
			r27 = sqrt(r29)
			r29 = fma(r36, r46, r24)
			r36 = A.ScaleAttr[4]
			r24 = (r21 * r30)
			r18 = fma(r39, r46, r15)
			r39 = fma(r38, r46, r26)
			r38 = (r44 * r25)
			r44 = (r20 * 0)
			r20 = (r30 * r31)
			r30 = (r3 >= 1)
			r3 = (r30 and 1.0 or 0.0)
			r30 = fma(r47, (-2.0), r45)
			r45 = (r27 < 0.0010000000474974513)
			r27 = fma(r24, (-2.0), r21)
			r24 = (r19 * r44)
			r21 = (r44 * r43)
			r44 = (0.0 - r3)
			r47 = fma(r40, r44, r40)
			r44 = fma(r38, (-2.0), r25)
			r25 = fma(r20, (-2.0), r31)
			r20 = fma(r24, (-2.0), r19)
			r24 = fma(r21, (-2.0), r43)
			r43 = fma(r34, r47, r29)
			r29 = fma(r42, r47, r39)
			r39 = (r9 + (-0.5))
			if r45 then
				r45 = (r41 * D[6][1])
				r9 = (r41 * D[5][1])
				r42 = (r41 * D[4][1])
				r34 = fma(r33, D[6][2], r45)
				r45 = fma(r33, D[5][2], r9)
				r9 = fma(r33, D[4][2], r42)
				r42 = fma(r37, D[6][3], r34)
				r34 = fma(r37, D[5][3], r45)
				r45 = fma(r37, D[4][3], r9)
				r9 = (0.0 + r42)
				r42 = (0.0 + r34)
				r34 = (0.0 + r45)
				r35 = r34
				r23 = r42
				r22 = r9
			end
			r9 = (r35 * r35)
			r42 = A.ScaleAttr[2]
			r34 = (r23 * r12)
			r45 = (r5 + (-0.5))
			r5 = (r2 + (-0.5))
			r2 = fma(r39, 0.52359879016876221, r25)
			r39 = fma(r3, 0.54000002145767212, r43)
			r43 = fma(r23, r23, r9)
			r9 = (r22 * r14)
			r25 = fma(r45, 0.52359879016876221, r44)
			r44 = A.ScaleAttr[3]
			r45 = fma(r5, 0.52359879016876221, r24)
			r24 = fma(r41, r36, r48)
			r41 = fma(r32, r47, r18)
			r32 = fma(r22, r22, r43)
			r43 = (r9 == r34)
			r9 = rsq(r32)
			r32 = fma(r27, r1, r2)
			r27 = fma(r33, r36, r10)
			r10 = fma(r30, r1, r25)
			r30 = fma(r20, r1, r45)
			r20 = (r11 * r39)
			r11 = fma(r3, 0.54000002145767212, r41)
			r41 = fma(r37, r36, r28)
			r36 = fma(r3, 0.54000002145767212, r29)
			K[8] = (r20 * D[3][2])
			if r43 then
				r20 = fma(r16, 0.0010000000474974513, r12)
				r4 = r20
			end
			r20 = sin(r32)
			r12 = (r9 * r23)
			r23 = cos(r10)
			if r43 then
				r16 = fma(r7, 0.0010000000474974513, r6)
				r8 = r16
			end
			r16 = (r9 * r22)
			if r43 then
				r43 = fma(r17, 0.0010000000474974513, r14)
				r13 = r43
			end
			r43 = (r9 * r35)
			r9 = (r24 * D[6][1])
			r35 = (0.0 - r4)
			r17 = (r12 * r35)
			r35 = (r11 * r44)
			r11 = sin(r10)
			r10 = (0.0 - r8)
			r44 = (r16 * r10)
			r10 = (r36 * r42)
			r42 = (0.0 - r13)
			r36 = (r43 * r42)
			r42 = fma(r27, D[6][2], r9)
			r9 = (0.0 - r13)
			r13 = (0.0 - r17)
			r17 = fma(r16, r9, r13)
			r13 = (r24 * D[4][1])
			r9 = (0.0 - r4)
			r4 = (0.0 - r44)
			r44 = fma(r43, r9, r4)
			K[7] = (r10 * D[3][3])
			r10 = (0.0 - r8)
			r8 = (0.0 - r36)
			r36 = fma(r12, r10, r8)
			r8 = cos(r30)
			r10 = (r24 * D[5][1])
			r24 = cos(r32)
			r32 = (r17 * r17)
			r4 = sin(r30)
			r30 = fma(r27, D[4][2], r13)
			r13 = fma(r41, D[6][3], r42)
			r42 = fma(r27, D[5][2], r10)
			r27 = fma(r44, r44, r32)
			K[14] = (r35 * D[3][4])
			K[9] = (r13 + D[6][4])
			r13 = (r23 * r8)
			r35 = fma(r36, r36, r27)
			r27 = rsq(r35)
			r35 = (r23 * r20)
			r32 = (r24 * r23)
			r23 = (r11 * r24)
			r10 = (r24 * r8)
			r24 = (r11 * r20)
			r9 = (r11 * r8)
			r11 = (r20 * r8)
			r8 = fma(r41, D[4][3], r30)
			r30 = fma(r41, D[5][3], r42)
			r42 = (r13 * r43)
			r41 = (r13 * r12)
			r20 = (r13 * r16)
			r13 = (r44 * r27)
			r44 = fma(r4, r32, r24)
			r14 = (r17 * r27)
			r17 = (r36 * r27)
			r27 = fma(r4, r24, r32)
			r24 = (0.0 - r35)
			r32 = fma(r4, r23, r24)
			r24 = (0.0 - r23)
			r23 = fma(r4, r35, r24)
			r35 = (0.0 - r13)
			r24 = fma(r4, r35, r41)
			r41 = (r44 * r12)
			r35 = (r44 * r16)
			r36 = (r44 * r43)
			r44 = (0.0 - r14)
			r22 = fma(r4, r44, r42)
			r42 = (r12 * r17)
			r44 = (0.0 - r17)
			r6 = fma(r4, r44, r20)
			r20 = (r23 * r12)
			r4 = fma(r10, r13, r41)
			r41 = fma(r10, r14, r36)
			r36 = (r16 * r14)
			r44 = (0.0 - r42)
			r42 = fma(r16, r13, r44)
			r44 = (r43 * r13)
			r7 = fma(r11, r13, r20)
			r20 = (r23 * r43)
			r13 = fma(r10, r17, r35)
			r10 = (0.0 - r36)
			r36 = fma(r43, r17, r10)
			K[18] = fma(r9, r42, r22)
			r22 = (0.0 - r44)
			r44 = fma(r12, r14, r22)
			r22 = fma(r11, r14, r20)
			K[16] = fma(r32, r42, r41)
			r41 = (r23 * r16)
			K[15] = fma(r9, r36, r24)
			K[21] = fma(r9, r44, r6)
			K[20] = fma(r27, r42, r22)
			K[13] = fma(r32, r36, r4)
			K[19] = fma(r27, r36, r7)
			r7 = fma(r11, r17, r41)
			K[17] = fma(r32, r44, r13)
			K[12] = (r8 + D[4][4])
			K[10] = (r30 + D[5][4])
			K[11] = fma(r27, r44, r7)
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
			r5 = fma(0.5, (-1.5), r6)
			r6 = (K[8] * r8)
			r8 = (K[7] * r5)
			r5 = (K[14] * r7)
			r7 = (r8 * K[18])
			r9 = (r8 * K[15])
			r10 = fma(r6, K[16], r7)
			r7 = (r8 * K[21])
			r8 = fma(r6, K[13], r9)
			r9 = fma(r5, K[20], r10)
			r10 = fma(r6, K[17], r7)
			r7 = fma(r5, K[19], r8)
			r8 = (K[12] + r9)
			r9 = fma(r5, K[11], r10)
			r5 = (K[10] + r7)
			r7 = (0.0 + r8)
			r8 = (K[9] + r9)
			r9 = (0.0 + r5)
			r5 = (r7 * W[11][1])
			r10 = (r7 * W[10][1])
			r6 = (r7 * W[9][1])
			r11 = (r7 * W[8][1])
			r7 = (0.0 + r8)
			r8 = fma(r9, W[11][2], r5)
			r5 = fma(r9, W[10][2], r10)
			r10 = fma(r9, W[9][2], r6)
			r6 = fma(r9, W[8][2], r11)
			r9 = fma(r7, W[11][3], r8)
			r8 = fma(r7, W[10][3], r5)
			r5 = fma(r7, W[9][3], r10)
			r10 = fma(r7, W[8][3], r6)
			r7 = (r9 + W[11][4])
			r9 = (r8 + W[10][4])
			r8 = (r5 + W[9][4])
			r5 = (r10 + W[8][4])
			r2 = r5
			r4 = r8
			r1 = r9
			r3 = r7
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

