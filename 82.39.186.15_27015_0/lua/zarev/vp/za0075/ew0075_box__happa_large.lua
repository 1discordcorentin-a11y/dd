-- oink.industries
-- lua source: lua/zarev/vp/za0075/ew0075_box__happa_large.lua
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
			if (not r8) then
				r2 = 0
			end
			r10 = r2
			if r8 then
				r7 = (r2 * D[10][3])
				r14 = r7
			else
				r14 = 0
			end
			if r8 then
				r7 = (r2 * D[9][3])
				r15 = r7
			else
				r15 = 0
			end
			if r8 then
				r8 = (r2 * D[8][3])
				r10 = r8
			end
			K[12] = r10
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = A.RandomAttr[3]
			r2 = A.RandomAttr[2]
			r7 = (r4 * 2.0)
			r16 = floor(r7)
			r7 = (r4 + r8)
			r17 = (r4 + r2)
			r18 = (r2 + r8)
			r19 = fma(r17, 0.5, (-0.5))
			r17 = fma(r18, 0.5, (-0.5))
			r18 = fma(r7, 0.5, (-0.5))
			r7 = (r16 < 0.0)
			r20 = (r7 and 1.0 or 0.0)
			r7 = (r16 > 0.0)
			r16 = (r7 and 1.0 or 0.0)
			r7 = (r8 * 2.0)
			r21 = floor(r7)
			r7 = (0.0 - r20)
			r20 = (r7 + r16)
			r16 = (r2 * 2.0)
			r7 = floor(r16)
			r16 = (r3 + (-0.72000002861022949))
			r22 = (r3 + (-0.059999998658895493))
			r23 = (r21 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (r3 + (-0.27000001072883606))
			r25 = (r21 > 0.0)
			r21 = (r25 and 1.0 or 0.0)
			r25 = fma((-1.4117649430635253), r16, 0.57999998331069946)
			r26 = fma((-1.4117649430635253), r16, 0.57999998331069946)
			r27 = fma((-1.1764709904120647), r16, 0.67000001668930054)
			r16 = (r19 * 0)
			r19 = (0.0 - r24)
			r24 = (r19 + r21)
			r21 = (r17 * 0)
			r17 = (r7 < 0.0)
			r19 = (r17 and 1.0 or 0.0)
			r17 = fma((-0.33333328011490354), r22, 1)
			r28 = (r7 > 0.0)
			r7 = (r28 and 1.0 or 0.0)
			r28 = fma((-0.33333328011490354), r22, 1)
			r29 = fma((-0.28571428064586385), r22, 1)
			r22 = fma((-0.66666666666666663), r23, 0.93000000715255737)
			r30 = fma((-0.66666666666666663), r23, 0.93000000715255737)
			r31 = fma((-0.47619063838000231), r23, 0.93999999761581421)
			r23 = (r18 * 0)
			r18 = fma(r16, 2.0, 0)
			r16 = (0.0 - r19)
			r19 = (r16 + r7)
			r16 = (r3 >= 0)
			r7 = (r16 and 1.0 or 0.0)
			r16 = (r3 + 0)
			r32 = (r3 >= 0.059999998658895493)
			r33 = (r32 and 1.0 or 0.0)
			r32 = fma(r21, 2.0, 0)
			r21 = fma(r23, 2.0, 0)
			r23 = (r3 + (-0.88999998569488525))
			r34 = fma(r7, 0, 0)
			r35 = fma(r7, 0, 0)
			r36 = fma(r7, 0, 0)
			r37 = fma(r16, 16.666667039195705, 0)
			r38 = fma(r16, 16.666667039195705, 0)
			r39 = fma(r16, 16.666667039195705, 0)
			r16 = (0.0 - r33)
			r40 = fma(r7, r16, r7)
			r7 = fma((-3.0909087214588613), r23, 0.34000000357627869)
			r16 = fma((-3.0909087214588613), r23, 0.34000000357627869)
			r41 = fma((-1.9999997290698317), r23, 0.4699999988079071)
			r23 = fma(r37, r40, r34)
			r37 = fma(r38, r40, r35)
			r35 = fma(r39, r40, r36)
			r39 = A.InitRotateAttr[1]
			r40 = A.InitRotateAttr[2]
			r36 = A.InitRotateAttr[3]
			r38 = (r19 * 0)
			r19 = (r3 + (-0.47999998927116394))
			r34 = (r3 >= 0.27000001072883606)
			r42 = (r34 and 1.0 or 0.0)
			r34 = fma((-0.87500001552204032), r19, 0.79000002145767212)
			r43 = fma((-0.87500001552204032), r19, 0.79000002145767212)
			r44 = fma((-0.7083330384145663), r19, 0.8399999737739563)
			r19 = (0.0 - r42)
			r45 = fma(r33, r19, r33)
			r33 = (r20 * 0)
			r20 = (r24 * 0)
			r24 = (r3 >= 0.47999998927116394)
			r19 = (r24 and 1.0 or 0.0)
			r24 = fma(r17, r45, r23)
			r17 = fma(r28, r45, r37)
			r28 = (0.0 - r19)
			r37 = fma(r42, r28, r42)
			r42 = fma(r29, r45, r35)
			r45 = fma(r22, r37, r24)
			r22 = fma(r30, r37, r17)
			r30 = (r32 * r20)
			r17 = fma(r31, r37, r42)
			r31 = (r38 * r39)
			r42 = (r18 * r38)
			r38 = (r21 * r33)
			r37 = (r3 >= 0.72000002861022949)
			r24 = (r37 and 1.0 or 0.0)
			r37 = fma(r30, (-2.0), r32)
			r30 = fma(r31, (-2.0), r39)
			r39 = (r1 + D[2][4])
			r31 = fma(r42, (-2.0), r18)
			r18 = (r20 * r40)
			r20 = fma(r38, (-2.0), r21)
			r38 = (0.0 - r24)
			r21 = fma(r19, r38, r19)
			r38 = (r33 * r36)
			r33 = (r39 * r39)
			r19 = fma(r18, (-2.0), r40)
			r18 = fma(r34, r21, r45)
			r34 = (r33 * 0)
			r33 = fma(r38, (-2.0), r36)
			r38 = fma(r43, r21, r22)
			r43 = fma(r44, r21, r17)
			r44 = (r3 >= 0.88999998569488525)
			r21 = (r44 and 1.0 or 0.0)
			r44 = (r4 + (-0.5))
			r4 = (r34 * 0.5)
			r17 = (r4 * 0)
			r4 = (r34 * 0.5)
			r22 = (r4 * (-1))
			r4 = (r34 * 0.5)
			r34 = (r4 * 0)
			r4 = (r2 + (-0.5))
			r2 = A.LocalVecAttr[1]
			r36 = A.LocalVecAttr[2]
			r45 = A.LocalVecAttr[3]
			r40 = (r8 + (-0.5))
			r8 = (0.0 - r21)
			r42 = fma(r24, r8, r24)
			r8 = A.ScaleAttr[3]
			r24 = fma(r44, 0, r30)
			r30 = A.ScaleAttr[2]
			r44 = fma(r4, 6.2831854820251465, r19)
			r19 = fma(r40, 0, r33)
			r33 = A.ScaleAttr[4]
			r40 = fma(r25, r42, r18)
			r18 = fma(r26, r42, r38)
			r38 = fma(r31, r1, r24)
			r31 = (r3 >= 1)
			r3 = (r31 and 1.0 or 0.0)
			r31 = A.LocalPosAttr[1]
			r24 = A.LocalPosAttr[2]
			r26 = A.LocalPosAttr[3]
			r25 = (r1 * r1)
			r4 = fma(r20, r1, r19)
			r20 = fma(r37, r1, r44)
			r44 = fma(r27, r42, r43)
			r43 = (0.0 - r3)
			r27 = fma(r21, r43, r21)
			r21 = (r1 < 0.0010000000474974513)
			r43 = (r25 * 0)
			r25 = fma(r39, r2, r34)
			r34 = fma(r39, r36, r17)
			r17 = fma(r39, r45, r22)
			r39 = fma(r16, r27, r18)
			r16 = fma(r41, r27, r44)
			r41 = fma(r7, r27, r40)
			r7 = (r43 * 0.5)
			r27 = (r7 * 0)
			r7 = (r43 * 0.5)
			r40 = (r7 * (-1))
			r7 = (r43 * 0.5)
			r43 = (r7 * 0)
			r7 = fma(r1, r36, r27)
			r27 = fma(r1, r45, r40)
			r40 = fma(r1, r2, r43)
			r43 = r40
			r40 = r7
			r7 = r27
			if r21 then
				r21 = (r2 * r2)
				r27 = fma(r36, r36, r21)
				r21 = fma(r45, r45, r27)
				r27 = rsq(r21)
				r21 = (r27 * r2)
				r2 = (r27 * r36)
				r36 = (r27 * r45)
				r27 = fma(r21, (-0.0010000000474974513), r25)
				r21 = fma(r2, (-0.0010000000474974513), r34)
				r2 = fma(r36, (-0.0010000000474974513), r17)
				r43 = r27
				r40 = r21
				r7 = r2
			end
			r2 = (0.0 - r43)
			r43 = (r25 + r2)
			r2 = fma(r3, 0, r41)
			r41 = (0.0 - r40)
			r40 = (r34 + r41)
			r41 = fma(r3, 0, r39)
			r39 = fma(r3, 0.25, r16)
			r3 = (0.0 - r7)
			r7 = (r17 + r3)
			r3 = (r43 * D[4][1])
			r16 = (r9 * r2)
			r2 = (r43 * D[5][1])
			r9 = fma(r25, r33, r31)
			r31 = (r43 * D[6][1])
			r43 = fma(r34, r33, r24)
			r24 = fma(r40, D[4][2], r3)
			r3 = fma(r40, D[5][2], r2)
			r2 = (r9 * D[6][1])
			r21 = (r9 * D[5][1])
			r27 = fma(r7, D[4][3], r24)
			r24 = (r9 * D[4][1])
			r9 = fma(r40, D[6][2], r31)
			r40 = fma(r7, D[5][3], r3)
			r3 = fma(r43, D[6][2], r2)
			r2 = (0.0 + r27)
			r27 = fma(r43, D[5][2], r21)
			r21 = fma(r43, D[4][2], r24)
			r43 = fma(r7, D[6][3], r9)
			r7 = (0.0 + r40)
			r40 = fma(r17, r33, r26)
			r26 = (r2 * r2)
			r33 = (0.0 + r43)
			r43 = fma(r40, D[4][3], r21)
			r21 = fma(r7, r7, r26)
			r26 = fma(r40, D[5][3], r27)
			r27 = fma(r40, D[6][3], r3)
			K[9] = (r43 + D[4][4])
			r43 = sin(r4)
			r3 = fma(r33, r33, r21)
			r21 = sqrt(r3)
			K[8] = (r26 + D[5][4])
			r26 = sin(r38)
			r3 = cos(r38)
			r38 = cos(r4)
			r4 = (0.0 - W[17][1])
			r40 = (K[9] + r4)
			r4 = cos(r20)
			r9 = (r39 * r8)
			r39 = sin(r20)
			r20 = (0.0 - W[17][2])
			r8 = (K[8] + r20)
			r20 = (r41 * r30)
			r30 = (r40 * r40)
			r40 = (r21 < 0.0010000000474974513)
			K[13] = (r27 + D[6][4])
			r27 = (r43 * r26)
			r21 = (r3 * r38)
			r41 = fma(r8, r8, r30)
			r8 = (0.0 - W[17][3])
			r30 = (K[13] + r8)
			r8 = (r38 * r26)
			r24 = (r38 * r4)
			r38 = (r43 * r3)
			r31 = (r26 * r4)
			r26 = (r3 * r4)
			r3 = fma(r39, r27, r21)
			r36 = fma(r39, r21, r27)
			r21 = (r43 * r4)
			r43 = fma(r30, r30, r41)
			r41 = r2
			r2 = r7
			r7 = r33
			if r40 then
				r40 = (r25 * D[6][1])
				r33 = (r25 * D[5][1])
				r30 = (r25 * D[4][1])
				r25 = fma(r34, D[6][2], r40)
				r40 = fma(r34, D[5][2], r33)
				r33 = fma(r34, D[4][2], r30)
				r30 = fma(r17, D[6][3], r25)
				r25 = fma(r17, D[5][3], r40)
				r40 = fma(r17, D[4][3], r33)
				r17 = (0.0 + r30)
				r30 = (0.0 + r25)
				r25 = (0.0 + r40)
				r41 = r25
				r2 = r30
				r7 = r17
			end
			K[10] = (r16 * D[3][2])
			r16 = sqrt(r43)
			r43 = (0.0 - r38)
			r17 = fma(r39, r8, r43)
			r43 = (0.0 - r8)
			r8 = fma(r39, r38, r43)
			r38 = (r41 * r41)
			r43 = (r2 * r11)
			r30 = (r7 * r13)
			r25 = fma(r2, r2, r38)
			K[7] = (r20 * D[3][3])
			K[24] = (r9 * D[3][4])
			r9 = (r30 == r43)
			r30 = fma(r7, r7, r25)
			r25 = rsq(r30)
			K[20] = (r16 > 1)
			r30 = mn(r16, 1)
			r20 = r5
			r38 = r43
			r43 = r16
			if r9 then
				r40 = fma(r14, 0.0010000000474974513, r11)
				r6 = r40
			end
			if r9 then
				r40 = fma(r15, 0.0010000000474974513, r13)
				r12 = r40
			end
			r40 = (r25 * r2)
			if r9 then
				r9 = fma(r10, 0.0010000000474974513, r5)
				r20 = r9
			end
			r9 = (r25 * r7)
			if K[20] then
				r38 = 40
			end
			r7 = (r25 * r41)
			r25 = r38
			if K[20] then
				r41 = (1.0 / r38)
				r25 = r41
			end
			r41 = (0.0 - r6)
			r38 = (r40 * r41)
			if K[20] then
				r41 = mx(r16, 40)
				r43 = r41
			end
			r41 = (0.0 - r20)
			r16 = (r9 * r41)
			r41 = (0.0 - r12)
			r5 = (r7 * r41)
			r41 = (0.0 - r12)
			r12 = (0.0 - r38)
			r38 = fma(r9, r41, r12)
			K[11] = (r30 * 1)
			r30 = (0.0 - r6)
			r6 = (0.0 - r16)
			r16 = fma(r7, r30, r6)
			r6 = (0.0 - r20)
			r20 = (0.0 - r5)
			r5 = fma(r40, r6, r20)
			r6 = (r38 * r38)
			if K[20] then
				r20 = (r43 * r25)
				K[12] = r20
			end
			r20 = fma(r16, r16, r6)
			r6 = fma(r5, r5, r20)
			r20 = rsq(r6)
			r6 = (r3 * r7)
			r43 = (r38 * r20)
			r38 = (r16 * r20)
			r16 = (r5 * r20)
			r20 = (r3 * r40)
			r5 = (r3 * r9)
			r3 = fma(r17, r43, r6)
			r6 = (r21 * r7)
			r25 = (r8 * r7)
			r30 = (r7 * r38)
			r41 = fma(r17, r38, r20)
			r20 = fma(r17, r16, r5)
			r17 = (r21 * r40)
			r5 = fma(r24, r43, r6)
			r6 = fma(r36, r43, r25)
			r25 = (0.0 - r30)
			r30 = fma(r40, r43, r25)
			r25 = (r40 * r16)
			r12 = (r9 * r43)
			r43 = (r21 * r9)
			r21 = (r8 * r40)
			r40 = (r8 * r9)
			r8 = fma(r24, r38, r17)
			r17 = (0.0 - r25)
			r25 = fma(r9, r38, r17)
			r17 = (0.0 - r12)
			r12 = fma(r7, r16, r17)
			r7 = fma(r24, r16, r43)
			r24 = fma(r36, r38, r21)
			r38 = fma(r36, r16, r40)
			K[18] = fma(r31, r30, r20)
			K[17] = fma(r31, r25, r3)
			K[23] = fma(r31, r12, r41)
			r31 = (0.0 - r25)
			K[16] = fma(r39, r31, r5)
			r31 = (0.0 - r12)
			K[15] = fma(r39, r31, r8)
			r31 = (0.0 - r30)
			K[22] = fma(r39, r31, r7)
			K[21] = fma(r26, r25, r6)
			K[14] = fma(r26, r12, r24)
			K[19] = fma(r26, r30, r38)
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
			r6 = (K[7] * r5)
			r5 = (K[24] * r7)
			r7 = (K[10] * r8)
			r8 = (r6 * K[17])
			r9 = (r6 * K[23])
			r10 = (r6 * K[18])
			r6 = fma(r7, K[16], r8)
			r8 = fma(r7, K[15], r9)
			r9 = fma(r7, K[22], r10)
			r7 = fma(r5, K[21], r6)
			r6 = fma(r5, K[14], r8)
			r8 = fma(r5, K[19], r9)
			r5 = (0.0 + r7)
			r7 = (0.0 + r6)
			r6 = (0.0 + r8)
			r8 = fma(K[11], r5, K[9])
			r9 = r8
			if K[20] then
				r8 = fma(r5, K[12], K[9])
				r9 = r8
			end
			r8 = fma(K[11], r7, K[8])
			r5 = r8
			if K[20] then
				r8 = fma(r7, K[12], K[8])
				r5 = r8
			end
			r8 = (r9 * W[0][1])
			r7 = fma(K[11], r6, K[13])
			r10 = r7
			if K[20] then
				r7 = fma(r6, K[12], K[13])
				r10 = r7
			end
			r7 = fma(r5, W[0][2], r8)
			r8 = (r9 * W[1][1])
			r6 = fma(r10, W[0][3], r7)
			r7 = fma(r5, W[1][2], r8)
			r8 = (r9 * W[2][1])
			r11 = (r6 + W[0][4])
			r6 = fma(r10, W[1][3], r7)
			r7 = fma(r5, W[2][2], r8)
			r8 = (r11 * W[6][1])
			r12 = (r6 + W[1][4])
			r6 = (r11 * W[7][1])
			r11 = fma(r10, W[2][3], r7)
			r7 = fma(r12, W[6][2], r8)
			r8 = fma(r12, W[7][2], r6)
			r12 = (r9 * W[3][1])
			r6 = (r11 + W[2][4])
			r11 = fma(r5, W[3][2], r12)
			r12 = (r9 * W[8][1])
			r13 = (r6 + 0)
			r6 = fma(r10, W[3][3], r11)
			r11 = (r9 * W[11][1])
			r14 = fma(r13, W[7][3], r8)
			r8 = fma(r13, W[6][3], r7)
			r7 = fma(r5, W[8][2], r12)
			r12 = (r6 + W[3][4])
			r6 = (r9 * W[9][1])
			r9 = fma(r5, W[11][2], r11)
			r11 = fma(r12, W[7][4], r14)
			r14 = fma(r12, W[6][4], r8)
			r12 = (1.0 / r11)
			r11 = fma(r5, W[9][2], r6)
			r5 = fma(r10, W[11][3], r9)
			r9 = fma(r10, W[9][3], r11)
			r11 = fma(r10, W[8][3], r7)
			r7 = (r5 + W[11][4])
			r5 = (r14 * r12)
			r12 = (r9 + W[9][4])
			r9 = (r11 + W[8][4])
			r11 = (r7 * r5)
			r2 = r9
			r4 = r12
			r1 = r11
			r3 = r7
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

