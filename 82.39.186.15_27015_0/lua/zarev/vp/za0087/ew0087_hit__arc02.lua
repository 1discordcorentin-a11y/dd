-- oink.industries
-- lua source: lua/zarev/vp/za0087/ew0087_hit__arc02.lua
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
			r10 = (r5 * 2.0)
			r15 = floor(r10)
			r10 = (r5 + r9)
			r18 = (r9 + r2)
			r19 = (r5 + r2)
			r20 = fma(r10, 0.5, (-0.5))
			r10 = fma(r18, 0.5, (-0.5))
			r18 = fma(r19, 0.5, (-0.5))
			r19 = (r15 > 0.0)
			r21 = (r19 and 1.0 or 0.0)
			r19 = (r3 + 0)
			r22 = (r15 < 0.0)
			r15 = (r22 and 1.0 or 0.0)
			r22 = (r9 * 2.0)
			r23 = (r2 * 2.0)
			r24 = floor(r22)
			r22 = fma(0.088235296695702611, r19, 0.47999998927116394)
			r25 = floor(r23)
			r23 = fma(0.088235296695702611, r19, 0.47999998927116394)
			r26 = A.LocalVecAttr[1]
			r27 = A.LocalVecAttr[2]
			r28 = A.LocalVecAttr[3]
			r29 = (r1 + D[2][4])
			r30 = (0.0 - r15)
			r15 = (r21 + r30)
			r21 = (r3 + (-0.34000000357627869))
			r30 = fma(0.088235296695702611, r19, 0.47999998927116394)
			r19 = (r3 + (-0.81999999284744263))
			r31 = (r24 > 0.0)
			r32 = (r31 and 1.0 or 0.0)
			r31 = fma(r21, 0.062500065968683849, 0.50999999046325684)
			r33 = (r24 < 0.0)
			r24 = (r33 and 1.0 or 0.0)
			r33 = fma(r21, 0.062500065968683849, 0.50999999046325684)
			r34 = (r25 > 0.0)
			r35 = (r34 and 1.0 or 0.0)
			r34 = fma(r21, 0.062500065968683849, 0.50999999046325684)
			r21 = (r25 < 0.0)
			r25 = (r21 and 1.0 or 0.0)
			r21 = (r1 < 0.0010000000474974513)
			r36 = fma(r19, 0, 0.54000002145767212)
			r37 = fma(r19, 0, 0.54000002145767212)
			r38 = (0.0 - r24)
			r24 = (r32 + r38)
			r32 = fma(r19, 0, 0.54000002145767212)
			r19 = (0.0 - r25)
			r25 = (r35 + r19)
			r35 = (r3 >= 0)
			r19 = (r35 and 1.0 or 0.0)
			r35 = (r29 * (-3.3219280733895316))
			r38 = exp2(r35)
			r35 = fma(r38, (-0.43429447842558044), 0.43429447842558044)
			r38 = (0.0 - r35)
			r35 = (r29 + r38)
			r38 = (r35 * 1.1111111129507607)
			r35 = (r38 * 0)
			r38 = (r35 * 0)
			r39 = (r35 * (-1))
			r40 = (r35 * 0)
			r35 = (r29 * (-3.3219280733895316))
			r29 = exp2(r35)
			r35 = fma(r29, (-1.1111111129507607), 1.1111111129507607)
			r29 = fma(r35, r28, r40)
			r40 = fma(r35, r27, r39)
			r39 = fma(r35, r26, r38)
			r35 = (r1 * (-3.3219280733895316))
			r38 = exp2(r35)
			r35 = fma((-0.43429447842558044), r38, 0.43429447842558044)
			r38 = (0.0 - r35)
			r35 = (r1 + r38)
			r38 = (r35 * 1.1111111129507607)
			r35 = (r38 * 0)
			r38 = (r35 * 0)
			r41 = (r35 * (-1))
			r42 = (r35 * 0)
			r35 = (r1 * (-3.3219280733895316))
			r43 = exp2(r35)
			r35 = fma(r43, (-1.1111111129507607), 1.1111111129507607)
			r43 = fma(r35, r26, r38)
			r38 = fma(r35, r27, r41)
			r41 = fma(r35, r28, r42)
			r35 = r43
			r43 = r38
			r38 = r41
			if r21 then
				r21 = (r26 * r26)
				r41 = fma(r27, r27, r21)
				r21 = fma(r28, r28, r41)
				r41 = rsq(r21)
				r21 = (r41 * r26)
				r26 = (r41 * r27)
				r27 = (r41 * r28)
				r28 = fma(r21, (-0.0010000000474974513), r39)
				r21 = fma(r26, (-0.0010000000474974513), r40)
				r26 = fma(r27, (-0.0010000000474974513), r29)
				r35 = r28
				r43 = r21
				r38 = r26
			end
			r26 = (r3 >= 0.34000000357627869)
			r21 = (r26 and 1.0 or 0.0)
			r26 = fma(r19, (-0.47999998927116394), 0.47999998927116394)
			r28 = (0.0 - r35)
			r35 = (r39 + r28)
			r28 = fma(r19, (-0.47999998927116394), 0.47999998927116394)
			r27 = fma(r19, (-0.47999998927116394), 0.47999998927116394)
			r41 = (0.0 - r19)
			r42 = fma(r21, r41, r19)
			r19 = (r20 * 0)
			r20 = (0.0 - r43)
			r43 = (r40 + r20)
			r20 = (r35 * D[4][1])
			r41 = (r18 * 0)
			r18 = (r35 * D[5][1])
			r44 = (0.0 - r38)
			r38 = (r29 + r44)
			r44 = fma(r43, D[4][2], r20)
			r20 = fma(r19, 2.0, 0)
			r19 = (r35 * D[6][1])
			r35 = fma(r41, 2.0, 0)
			r41 = fma(r43, D[5][2], r18)
			r18 = fma(r22, r42, r26)
			r26 = fma(r38, D[4][3], r44)
			r44 = fma(r23, r42, r27)
			r23 = fma(r43, D[6][2], r19)
			r43 = fma(r30, r42, r28)
			r30 = A.InitRotateAttr[1]
			r42 = A.InitRotateAttr[2]
			r28 = A.InitRotateAttr[3]
			r19 = fma(r38, D[5][3], r41)
			r41 = (r3 >= 0.81999999284744263)
			r27 = (r41 and 1.0 or 0.0)
			r41 = (0.0 + r26)
			r26 = r41
			r22 = fma(r38, D[6][3], r23)
			r38 = A.ScaleAttr[3]
			r23 = (0.0 + r19)
			r19 = (r41 * r41)
			r41 = (0.0 - r27)
			r45 = fma(r21, r41, r21)
			r21 = (r3 >= 1)
			r3 = (r21 and 1.0 or 0.0)
			r21 = (r10 * 0)
			r10 = (0.0 + r22)
			r22 = (r25 * 1)
			r25 = A.ScaleAttr[2]
			r41 = fma(r23, r23, r19)
			r19 = fma(r34, r45, r43)
			r34 = (0.0 - r3)
			r43 = fma(r27, r34, r27)
			r34 = (r15 * 1)
			r15 = fma(r21, 2.0, 0)
			r21 = (r24 * 1)
			r24 = fma(r10, r10, r41)
			r41 = fma(r31, r45, r18)
			r31 = sqrt(r24)
			r24 = fma(r32, r43, r19)
			r19 = (r35 * r34)
			r32 = (r20 * r21)
			r18 = (r15 * r22)
			r27 = (r34 * r28)
			r34 = fma(r33, r45, r44)
			r45 = (r21 * r30)
			r21 = (r22 * r42)
			r22 = fma(r19, (-2.0), r35)
			r35 = r23
			r23 = r10
			r10 = fma(r27, (-2.0), r28)
			r27 = fma(r37, r43, r41)
			r37 = fma(r36, r43, r34)
			r36 = (r31 < 0.0010000000474974513)
			r31 = fma(r32, (-2.0), r20)
			r20 = fma(r18, (-2.0), r15)
			r18 = fma(r45, (-2.0), r30)
			r30 = fma(r21, (-2.0), r42)
			r42 = (r2 + (-0.5))
			r2 = (r9 + (-0.5))
			if r36 then
				r36 = (r39 * D[6][1])
				r9 = (r39 * D[5][1])
				r21 = (r39 * D[4][1])
				r45 = fma(r40, D[6][2], r36)
				r36 = fma(r40, D[5][2], r9)
				r9 = fma(r40, D[4][2], r21)
				r21 = fma(r29, D[6][3], r45)
				r45 = fma(r29, D[5][3], r36)
				r36 = fma(r29, D[4][3], r9)
				r9 = (0.0 + r21)
				r21 = (0.0 + r45)
				r45 = (0.0 + r36)
				r26 = r45
				r35 = r21
				r23 = r9
			end
			r9 = (r26 * r26)
			r21 = A.ScaleAttr[4]
			r45 = (r35 * r12)
			r36 = (r23 * r14)
			r15 = fma(r42, 0.52359879016876221, r10)
			r42 = fma(r2, 0.52359879016876221, r30)
			r2 = fma(r3, 0.54000002145767212, r27)
			r27 = fma(r35, r35, r9)
			r9 = A.LocalPosAttr[1]
			r30 = A.LocalPosAttr[2]
			r10 = A.LocalPosAttr[3]
			r32 = fma(r3, 0.54000002145767212, r37)
			r37 = fma(r3, 0.54000002145767212, r24)
			r3 = (r36 == r45)
			r36 = (r5 + (-0.5))
			r5 = (r11 * r2)
			r2 = fma(r23, r23, r27)
			r27 = fma(r22, r1, r15)
			r15 = rsq(r2)
			r2 = fma(r20, r1, r42)
			r42 = fma(r36, 0.52359879016876221, r18)
			r36 = (r32 * r25)
			r32 = (r37 * r38)
			if r3 then
				r37 = fma(r16, 0.0010000000474974513, r12)
				r4 = r37
			end
			if r3 then
				r37 = fma(r7, 0.0010000000474974513, r6)
				r8 = r37
			end
			K[19] = (r5 * D[3][2])
			if r3 then
				r3 = fma(r17, 0.0010000000474974513, r14)
				r13 = r3
			end
			r3 = fma(r31, r1, r42)
			r1 = (r15 * r35)
			r35 = (r15 * r23)
			r23 = (r15 * r26)
			r26 = fma(r39, r21, r9)
			r9 = fma(r40, r21, r30)
			r40 = fma(r29, r21, r10)
			r29 = (0.0 - r4)
			r10 = (r1 * r29)
			r29 = (0.0 - r8)
			r21 = (r35 * r29)
			r29 = (0.0 - r13)
			r30 = (r23 * r29)
			K[21] = (r36 * D[3][3])
			r36 = cos(r3)
			r29 = (0.0 - r13)
			r13 = (0.0 - r10)
			r10 = fma(r35, r29, r13)
			r29 = (0.0 - r4)
			r4 = (0.0 - r21)
			r21 = fma(r23, r29, r4)
			r29 = sin(r27)
			r4 = (0.0 - r8)
			r8 = (0.0 - r30)
			r30 = fma(r1, r4, r8)
			r4 = cos(r27)
			r27 = (r26 * D[6][1])
			r8 = sin(r2)
			r13 = (r10 * r10)
			r39 = cos(r2)
			r2 = (r26 * D[4][1])
			r15 = sin(r3)
			K[12] = (r32 * D[3][4])
			r32 = fma(r9, D[6][2], r27)
			r27 = fma(r21, r21, r13)
			r13 = (r26 * D[5][1])
			r26 = (r29 * r36)
			r3 = (r4 * r36)
			r31 = fma(r40, D[6][3], r32)
			r32 = fma(r30, r30, r27)
			r27 = (r29 * r8)
			r42 = rsq(r32)
			r32 = (r29 * r39)
			r29 = (r4 * r8)
			r17 = fma(r9, D[4][2], r2)
			r2 = (r8 * r36)
			r8 = fma(r9, D[5][2], r13)
			r9 = (r39 * r4)
			r4 = (r39 * r36)
			r36 = (0.0 - r32)
			r39 = fma(r15, r29, r36)
			r36 = (r3 * r23)
			r13 = fma(r40, D[4][3], r17)
			r17 = fma(r40, D[5][3], r8)
			r8 = fma(r15, r27, r9)
			r40 = (r10 * r42)
			r10 = (r21 * r42)
			r21 = (r30 * r42)
			r42 = fma(r15, r9, r27)
			r9 = (0.0 - r29)
			r29 = fma(r15, r32, r9)
			r32 = (r26 * r1)
			r9 = fma(r39, r40, r36)
			r36 = (r26 * r35)
			r27 = (r26 * r23)
			r26 = (r3 * r1)
			r30 = (r3 * r35)
			r3 = (r1 * r21)
			r14 = (0.0 - r1)
			r5 = (r15 * r14)
			r14 = fma(r8, r10, r32)
			r32 = (r35 * r40)
			r37 = fma(r39, r10, r26)
			r26 = fma(r39, r21, r30)
			r30 = (0.0 - r3)
			r3 = fma(r35, r10, r30)
			r30 = fma(r8, r21, r36)
			r36 = fma(r8, r40, r27)
			r27 = fma(r2, r10, r5)
			r5 = (r23 * r10)
			r10 = (0.0 - r23)
			r8 = (r15 * r10)
			r10 = (0.0 - r32)
			r32 = fma(r23, r21, r10)
			K[20] = fma(r42, r3, r9)
			r9 = (0.0 - r35)
			r35 = (r15 * r9)
			r15 = fma(r2, r40, r8)
			K[17] = fma(r42, r32, r37)
			r37 = (0.0 - r5)
			r5 = fma(r1, r40, r37)
			K[15] = fma(r29, r3, r36)
			K[14] = fma(r29, r32, r14)
			K[18] = fma(r4, r3, r15)
			K[13] = fma(r42, r5, r26)
			r26 = fma(r2, r21, r35)
			K[11] = fma(r4, r32, r27)
			K[7] = (r13 + D[4][4])
			K[10] = fma(r29, r5, r30)
			K[9] = fma(r4, r5, r26)
			K[16] = (r17 + D[5][4])
			K[8] = (r31 + D[6][4])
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
			r6 = (K[19] * r8)
			r8 = (K[21] * r5)
			r5 = (K[12] * r7)
			r7 = (r8 * K[20])
			r9 = (r8 * K[17])
			r10 = fma(r6, K[15], r7)
			r7 = fma(r6, K[14], r9)
			r9 = (r8 * K[13])
			r8 = fma(r5, K[18], r10)
			r10 = fma(r5, K[11], r7)
			r7 = (K[7] + r8)
			r8 = fma(r6, K[10], r9)
			r9 = (K[16] + r10)
			r10 = (0.0 + r7)
			r7 = fma(r5, K[9], r8)
			r5 = (0.0 + r9)
			r9 = (r10 * W[11][1])
			r8 = (r10 * W[10][1])
			r6 = (r10 * W[9][1])
			r11 = (K[8] + r7)
			r7 = (r10 * W[8][1])
			r10 = fma(r5, W[11][2], r9)
			r9 = fma(r5, W[10][2], r8)
			r8 = fma(r5, W[9][2], r6)
			r6 = (0.0 + r11)
			r11 = fma(r5, W[8][2], r7)
			r5 = fma(r6, W[11][3], r10)
			r10 = fma(r6, W[10][3], r9)
			r9 = fma(r6, W[9][3], r8)
			r8 = fma(r6, W[8][3], r11)
			r11 = (r5 + W[11][4])
			r5 = (r10 + W[10][4])
			r10 = (r9 + W[9][4])
			r9 = (r8 + W[8][4])
			r2 = r9
			r4 = r10
			r1 = r5
			r3 = r11
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

