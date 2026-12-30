-- oink.industries
-- lua source: lua/zarev/vp/za0209/ew0209_bullet__thunder_yellow_02.lua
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
			r2 = (D[9][1] * D[9][1])
			r5 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r7 = mn(0.0, r4)
			r8 = sqrt(r6)
			r9 = (r7 + (-0.0))
			r7 = clamp(r9, 0.0, 1.0)
			r9 = (r2 > 0.0)
			r2 = A.ScaleAttr[1]
			r10 = (r8 > 0.0)
			if r9 then
				r8 = rsq(r5)
				r5 = r8
			else
				r5 = 0
			end
			r8 = r5
			if r10 then
				r5 = rsq(r6)
				r6 = r5
			else
				r6 = 0
			end
			r5 = r6
			if (not r9) then
				r8 = 0
			end
			r6 = r8
			if (not r10) then
				r5 = 0
			end
			r11 = (r7 + r2)
			r2 = r5
			if r9 then
				r7 = (r8 * D[10][2])
				r12 = r7
			else
				r12 = 0
			end
			r7 = r12
			if r9 then
				r13 = (r8 * D[9][2])
				r14 = r13
			else
				r14 = 0
			end
			r13 = r14
			if r10 then
				r15 = (r5 * D[10][3])
				r16 = r15
			else
				r16 = 0
			end
			if r10 then
				r15 = (r5 * D[9][3])
				r17 = r15
			else
				r17 = 0
			end
			if r9 then
				r9 = (r8 * D[8][2])
				r6 = r9
			end
			if r10 then
				r10 = (r5 * D[8][3])
				r2 = r10
			end
			r10 = (1.0 / r3)
			r3 = (r1 * r10)
			r10 = A.RandomAttr[2]
			r5 = A.RandomAttr[3]
			r9 = (r4 + r10)
			r8 = (r10 + r5)
			r15 = (r4 + r5)
			r18 = fma(r9, 0.5, (-0.5))
			r9 = fma(r8, 0.5, (-0.5))
			r8 = fma(r15, 0.5, (-0.5))
			r15 = (r5 * 2.0)
			r19 = floor(r15)
			r15 = (r4 * 2.0)
			r20 = floor(r15)
			r15 = (r10 * 2.0)
			r21 = floor(r15)
			r15 = (r3 + (-0.23999999463558197))
			r22 = (r1 < 0.0010000000474974513)
			r23 = (r20 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (r1 + D[2][4])
			r25 = (r20 > 0.0)
			r20 = (r25 and 1.0 or 0.0)
			r25 = (r3 + 0)
			r26 = (r21 < 0.0)
			r27 = (r26 and 1.0 or 0.0)
			r26 = fma(r15, 1.2777777800773396, 1.4800000190734863)
			r28 = (r21 > 0.0)
			r21 = (r28 and 1.0 or 0.0)
			r28 = (r23 * r23)
			r29 = fma(r15, 0.44444431566898779, 0.6600000262260437)
			r30 = fma(r25, 2.0000001241763461, 1)
			r31 = fma(r25, 0.79166679860403433, 0.4699999988079071)
			r32 = fma(r25, 2.0000001241763461, 1)
			r25 = A.LocalVecAttr[1]
			r33 = A.LocalVecAttr[2]
			r34 = A.LocalVecAttr[3]
			r35 = fma(r15, 1.2777777800773396, 1.4800000190734863)
			r15 = (0.0 - r24)
			r24 = (r15 + r20)
			r20 = (r19 < 0.0)
			r15 = (r20 and 1.0 or 0.0)
			r20 = (r3 + (-0.60000002384185791))
			r36 = (r19 > 0.0)
			r19 = (r36 and 1.0 or 0.0)
			r36 = (r28 * 0)
			r28 = (0.0 - r27)
			r27 = (r28 + r21)
			r28 = fma(0.55000010430813462, r20, 1.940000057220459)
			r21 = fma(0.17499999254941895, r20, 0.81999999284744263)
			r37 = fma(0.55000010430813462, r20, 1.940000057220459)
			r20 = (0.0 - r15)
			r15 = (r20 + r19)
			r20 = (r1 * r1)
			r19 = (r36 * 0.5)
			r38 = (r19 * (-1))
			r19 = (r36 * 0.5)
			r39 = (r19 * 0)
			r19 = (r36 * 0.5)
			r36 = (r19 * 0)
			r19 = (r20 * 0)
			r20 = fma(r23, r33, r38)
			r38 = fma(r23, r25, r36)
			r36 = (r3 >= 0)
			r40 = (r36 and 1.0 or 0.0)
			r36 = fma(r23, r34, r39)
			r39 = (r19 * 0.5)
			r23 = (r39 * (-1))
			r39 = (r19 * 0.5)
			r41 = (r39 * 0)
			r39 = (r19 * 0.5)
			r19 = (r39 * 0)
			r39 = fma(r1, r33, r23)
			r23 = fma(r1, r34, r41)
			r41 = fma(r1, r25, r19)
			r19 = r41
			r41 = r39
			r39 = r23
			if r22 then
				r22 = (r25 * r25)
				r23 = fma(r33, r33, r22)
				r22 = fma(r34, r34, r23)
				r23 = rsq(r22)
				r22 = (r23 * r25)
				r25 = (r23 * r33)
				r33 = (r23 * r34)
				r23 = fma(r22, (-0.0010000000474974513), r38)
				r22 = fma(r25, (-0.0010000000474974513), r20)
				r25 = fma(r33, (-0.0010000000474974513), r36)
				r19 = r23
				r41 = r22
				r39 = r25
			end
			r25 = fma(r40, (-1), 1)
			r22 = (0.0 - r19)
			r19 = (r38 + r22)
			r22 = (0.0 - r41)
			r41 = (r20 + r22)
			r22 = (r3 >= 0.23999999463558197)
			r23 = (r22 and 1.0 or 0.0)
			r22 = fma(r40, (-1), 1)
			r33 = fma(r40, (-0.4699999988079071), 0.4699999988079071)
			r34 = (r19 * D[4][1])
			r42 = (r19 * D[5][1])
			r43 = (0.0 - r23)
			r44 = fma(r40, r43, r40)
			r43 = (0.0 - r39)
			r39 = (r36 + r43)
			r43 = fma(r41, D[4][2], r34)
			r34 = (r18 * 0)
			r18 = (r9 * 0)
			r9 = (r8 * 0)
			r8 = (r19 * D[6][1])
			r19 = fma(r41, D[5][2], r42)
			r42 = fma(r39, D[4][3], r43)
			r43 = fma(r34, 2.0, 0)
			r34 = fma(r18, 2.0, 0)
			r18 = fma(r9, 2.0, 0)
			r9 = fma(r30, r44, r22)
			r30 = fma(r41, D[6][2], r8)
			r8 = fma(r39, D[5][3], r19)
			r19 = (0.0 + r42)
			r42 = fma(r31, r44, r33)
			r31 = (r3 >= 0.60000002384185791)
			r33 = (r31 and 1.0 or 0.0)
			r31 = (r27 * 0)
			r27 = fma(r32, r44, r25)
			r25 = A.InitRotateAttr[1]
			r32 = A.InitRotateAttr[2]
			r44 = A.InitRotateAttr[3]
			r41 = fma(r39, D[6][3], r30)
			r30 = (0.0 + r8)
			r8 = (r19 * r19)
			r39 = (r15 * 0)
			r15 = r19
			r19 = r30
			r22 = (r3 >= 1)
			r3 = (r22 and 1.0 or 0.0)
			r22 = (0.0 + r41)
			r41 = (0.0 - r33)
			r40 = fma(r23, r41, r23)
			r41 = fma(r30, r30, r8)
			r8 = A.ScaleAttr[3]
			r30 = fma(r26, r40, r9)
			r9 = A.ScaleAttr[2]
			r26 = (0.0 - r3)
			r23 = fma(r33, r26, r33)
			r33 = fma(r22, r22, r41)
			r41 = fma(r35, r40, r27)
			r35 = sqrt(r33)
			r33 = (r24 * 0)
			r24 = fma(r29, r40, r42)
			r29 = (r43 * r31)
			r42 = fma(r28, r23, r30)
			r30 = (r34 * r39)
			r28 = (r39 * r32)
			r39 = (r18 * r33)
			r40 = (r31 * r25)
			r31 = (r33 * r44)
			r33 = fma(r29, (-2.0), r43)
			r43 = r22
			r22 = fma(r28, (-2.0), r32)
			r32 = fma(r39, (-2.0), r18)
			r18 = (r35 < 0.0010000000474974513)
			r35 = fma(r21, r23, r24)
			r21 = fma(r37, r23, r41)
			r41 = fma(r30, (-2.0), r34)
			r34 = fma(r40, (-2.0), r25)
			r25 = fma(r31, (-2.0), r44)
			r44 = (r4 + (-0.5))
			r4 = (r10 + (-0.5))
			if r18 then
				r18 = (r38 * D[6][1])
				r10 = (r38 * D[5][1])
				r31 = (r38 * D[4][1])
				r40 = fma(r20, D[6][2], r18)
				r18 = fma(r20, D[5][2], r10)
				r10 = fma(r20, D[4][2], r31)
				r31 = fma(r36, D[6][3], r40)
				r40 = fma(r36, D[5][3], r18)
				r18 = fma(r36, D[4][3], r10)
				r10 = (0.0 + r31)
				r31 = (0.0 + r40)
				r40 = (0.0 + r18)
				r15 = r40
				r19 = r31
				r43 = r10
			end
			r10 = (r15 * r15)
			r31 = A.ScaleAttr[4]
			r40 = (r19 * r12)
			r18 = (r43 * r14)
			r30 = fma(r3, 2.1600000858306885, r42)
			r42 = fma(r4, 3.1415927410125732, r22)
			r22 = (r5 + (-0.5))
			r5 = fma(r19, r19, r10)
			r10 = A.LocalPosAttr[1]
			r4 = A.LocalPosAttr[2]
			r23 = A.LocalPosAttr[3]
			r37 = fma(r3, 2.1600000858306885, r21)
			r21 = fma(r44, 0.01745329238474369, r34)
			r44 = (r18 == r40)
			r18 = (r11 * r30)
			r30 = fma(r43, r43, r5)
			r5 = fma(r22, 0.01745329238474369, r25)
			r22 = rsq(r30)
			r30 = (r37 * r8)
			r8 = fma(r41, r1, r42)
			r42 = fma(r33, r1, r21)
			K[10] = (r18 * D[3][2])
			r18 = fma(r3, 0.88999998569488525, r35)
			r3 = fma(r32, r1, r5)
			K[11] = (r30 * D[3][4])
			r30 = r6
			if r44 then
				r1 = fma(r16, 0.0010000000474974513, r12)
				r7 = r1
			end
			if r44 then
				r1 = fma(r17, 0.0010000000474974513, r14)
				r13 = r1
			end
			if r44 then
				r44 = fma(r2, 0.0010000000474974513, r6)
				r30 = r44
			end
			r44 = (r22 * r19)
			r19 = (r22 * r15)
			r15 = (r22 * r43)
			r22 = fma(r38, r31, r10)
			r38 = fma(r20, r31, r4)
			r20 = (0.0 - r7)
			r4 = (r44 * r20)
			r20 = sin(r8)
			r10 = (0.0 - r13)
			r43 = (r19 * r10)
			r10 = cos(r8)
			r8 = (0.0 - r30)
			r6 = (r15 * r8)
			r8 = fma(r36, r31, r23)
			r23 = (r22 * D[6][1])
			r31 = cos(r3)
			r36 = (0.0 - r13)
			r13 = (0.0 - r4)
			r4 = fma(r15, r36, r13)
			r36 = sin(r3)
			r3 = (0.0 - r7)
			r7 = (0.0 - r6)
			r6 = fma(r19, r3, r7)
			r3 = sin(r42)
			r7 = (0.0 - r30)
			r30 = (0.0 - r43)
			r43 = fma(r44, r7, r30)
			r7 = cos(r42)
			r42 = (r22 * D[5][1])
			r30 = (r18 * r9)
			r9 = (r4 * r4)
			r18 = fma(r38, D[6][2], r23)
			r23 = fma(r38, D[5][2], r42)
			K[14] = (r30 * D[3][3])
			r30 = fma(r6, r6, r9)
			r9 = (r22 * D[4][1])
			r22 = (r3 * r10)
			r42 = (r7 * r31)
			r13 = (r10 * r7)
			r2 = fma(r43, r43, r30)
			r30 = (r20 * r7)
			r7 = rsq(r2)
			r2 = (r3 * r20)
			r1 = (r3 * r31)
			r3 = (r10 * r31)
			r10 = (r20 * r31)
			r31 = fma(r38, D[4][2], r9)
			r9 = (0.0 - r30)
			r38 = fma(r36, r22, r9)
			r9 = (0.0 - r22)
			r22 = fma(r36, r30, r9)
			r9 = (r42 * r19)
			r30 = (r42 * r44)
			r20 = fma(r8, D[5][3], r23)
			r23 = fma(r8, D[4][3], r31)
			r31 = fma(r8, D[6][3], r18)
			r8 = (r4 * r7)
			r4 = (r43 * r7)
			r43 = (r6 * r7)
			r7 = (r42 * r15)
			r42 = fma(r36, r13, r2)
			r6 = fma(r36, r2, r13)
			r2 = (0.0 - r8)
			r13 = fma(r36, r2, r9)
			r2 = (r44 * r4)
			r9 = (0.0 - r43)
			r18 = fma(r36, r9, r30)
			r30 = (0.0 - r4)
			r9 = fma(r36, r30, r7)
			r7 = (r42 * r19)
			r30 = (r15 * r8)
			r36 = (r42 * r44)
			r14 = (0.0 - r2)
			r2 = fma(r15, r43, r14)
			r14 = (r42 * r15)
			r42 = (r22 * r15)
			r15 = (r22 * r19)
			r17 = (r19 * r43)
			r12 = (0.0 - r30)
			r30 = fma(r19, r4, r12)
			r12 = fma(r3, r8, r7)
			K[21] = fma(r1, r2, r13)
			r13 = (r22 * r44)
			r22 = fma(r3, r43, r36)
			r36 = fma(r3, r4, r14)
			r3 = fma(r10, r8, r15)
			r15 = (0.0 - r17)
			r17 = fma(r44, r8, r15)
			K[17] = fma(r1, r30, r18)
			K[20] = fma(r38, r2, r12)
			r12 = fma(r10, r43, r13)
			r13 = fma(r10, r4, r42)
			K[15] = fma(r1, r17, r9)
			K[18] = fma(r6, r2, r3)
			K[19] = fma(r38, r30, r22)
			K[12] = fma(r38, r17, r36)
			K[16] = fma(r6, r30, r12)
			K[13] = (r23 + D[4][4])
			K[9] = fma(r6, r17, r13)
			K[8] = (r20 + D[5][4])
			K[7] = (r31 + D[6][4])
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[10] * r6)
			r6 = (K[11] * r7)
			r7 = (K[14] * r8)
			r8 = (r7 * K[21])
			r9 = (r7 * K[17])
			r10 = fma(r5, K[20], r8)
			r8 = (r7 * K[15])
			r7 = fma(r5, K[19], r9)
			r9 = fma(r6, K[18], r10)
			r10 = fma(r5, K[12], r8)
			r5 = fma(r6, K[16], r7)
			r7 = (K[13] + r9)
			r9 = fma(r6, K[9], r10)
			r6 = (K[8] + r5)
			r5 = (0.0 + r7)
			r7 = (K[7] + r9)
			r9 = (0.0 + r6)
			r6 = (r5 * W[0][1])
			r10 = (r5 * W[1][1])
			r8 = (0.0 + r7)
			r7 = (r5 * W[2][1])
			r11 = fma(r9, W[0][2], r6)
			r6 = fma(r9, W[1][2], r10)
			r10 = fma(r9, W[2][2], r7)
			r7 = (r5 * W[3][1])
			r12 = fma(r8, W[0][3], r11)
			r11 = fma(r8, W[1][3], r6)
			r6 = fma(r8, W[2][3], r10)
			r10 = (r12 + W[0][4])
			r12 = fma(r9, W[3][2], r7)
			r7 = (r11 + W[1][4])
			r11 = (r6 + W[2][4])
			r6 = (r10 * W[7][1])
			r13 = fma(r8, W[3][3], r12)
			r12 = (r10 * W[6][1])
			r10 = (r11 + 0)
			r11 = fma(r7, W[7][2], r6)
			r6 = (r13 + W[3][4])
			r13 = fma(r7, W[6][2], r12)
			r12 = (r5 * W[11][1])
			r7 = fma(r10, W[7][3], r11)
			r11 = (r5 * W[9][1])
			r14 = (r5 * W[8][1])
			r5 = fma(r10, W[6][3], r13)
			r13 = fma(r9, W[11][2], r12)
			r12 = fma(r6, W[7][4], r7)
			r7 = fma(r9, W[9][2], r11)
			r11 = (1.0 / r12)
			r12 = fma(r9, W[8][2], r14)
			r14 = fma(r6, W[6][4], r5)
			r6 = fma(r8, W[11][3], r13)
			r13 = fma(r8, W[9][3], r7)
			r7 = fma(r8, W[8][3], r12)
			r8 = (r6 + W[11][4])
			r6 = (r13 + W[9][4])
			r13 = (r14 * r11)
			r14 = (r7 + W[8][4])
			r7 = (r13 * r8)
			r3 = r14
			r4 = r6
			r1 = r7
			r2 = r8
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

