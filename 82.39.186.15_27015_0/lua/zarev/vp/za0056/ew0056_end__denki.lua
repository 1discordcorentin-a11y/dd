-- oink.industries
-- lua source: lua/zarev/vp/za0056/ew0056_end__denki.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41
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
			r7 = sqrt(r8)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r9)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r7 > 0.0)
			r7 = (r5 > 0.0)
			if r10 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = mn(0.0, r4)
			r12 = r2
			if r11 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r10) then
				r12 = 0
			end
			K[25] = r12
			if r7 then
				r13 = rsq(r9)
				r9 = r13
			else
				r9 = 0
			end
			r13 = (r5 + (-0.0))
			r5 = clamp(r13, 0.0, 1.0)
			r13 = r9
			if r10 then
				r14 = (r12 * D[8][1])
				r15 = r14
			else
				r15 = 0
			end
			K[21] = r15
			if r10 then
				r15 = (r12 * D[9][1])
				K[27] = r15
			else
				K[27] = 0
			end
			if r11 then
				r15 = (r8 * D[8][2])
				r14 = r15
			else
				r14 = 0
			end
			K[23] = r14
			if r11 then
				r14 = (r8 * D[9][2])
				r15 = r14
			else
				r15 = 0
			end
			K[9] = r15
			if r10 then
				r15 = (r12 * D[10][1])
				K[25] = r15
			end
			r15 = (r5 + r6)
			if r11 then
				r5 = (r8 * D[10][2])
				r2 = r5
			end
			K[19] = r2
			if (not r10) then
				K[21] = 0
			end
			if (not r11) then
				K[19] = 0
			end
			if (not r11) then
				K[9] = 0
			end
			if (not r11) then
				K[23] = 0
			end
			if r7 then
				r11 = (r9 * D[8][3])
				r10 = r11
			else
				r10 = 0
			end
			K[20] = r10
			if r7 then
				r10 = (r9 * D[9][3])
				r11 = r10
			else
				r11 = 0
			end
			K[11] = r11
			if r7 then
				r11 = (r9 * D[10][3])
				r13 = r11
			end
			K[14] = r13
			if (not r7) then
				K[14] = 0
			end
			if (not r7) then
				K[11] = 0
			end
			if (not r7) then
				K[20] = 0
			end
			r7 = (1.0 / r3)
			r3 = (r1 * r7)
			r7 = A.RandomAttr[3]
			r13 = A.RandomAttr[2]
			r11 = (r4 * 2.0)
			r9 = floor(r11)
			r11 = (r9 < 0.0)
			r10 = (r11 and 1.0 or 0.0)
			r11 = (r3 + 0)
			r2 = (r3 + (-0.34000000357627869))
			r5 = (r9 > 0.0)
			r9 = (r5 and 1.0 or 0.0)
			r5 = fma(r11, (-4.1333332008785728), 2)
			r8 = fma(r11, 0, 1.0099999904632568)
			r6 = fma(r11, (-4.1333332008785728), 2)
			r11 = fma((-1.4210530856310275), r2, 0.85000002384185791)
			r12 = fma(0, r2, 1.0099999904632568)
			r14 = fma((-1.4210530856310275), r2, 0.85000002384185791)
			r2 = (r3 + (-0.52999997138977051))
			r16 = (r3 + (-0.87000000476837158))
			r17 = (0.0 - r10)
			r10 = (r17 + r9)
			r9 = (r13 * 2.0)
			r17 = floor(r9)
			r9 = fma((-0.82352924676916561), r2, 0.57999998331069946)
			r18 = fma(0, r2, 1.0099999904632568)
			r19 = fma((-0.82352924676916561), r2, 0.57999998331069946)
			r2 = fma(0, r16, 0.36000001430511475)
			r20 = fma(0, r16, 1.0099999904632568)
			r21 = fma(0, r16, 0.36000001430511475)
			r16 = (r3 + (-0.69999998807907104))
			r22 = (r3 >= 0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = (r3 >= 0.15000000596046448)
			r24 = (r22 and 1.0 or 0.0)
			r22 = fma((-0.47058809092301995), r16, 0.43999999761581421)
			r25 = fma(0, r16, 1.0099999904632568)
			r26 = fma((-0.47058809092301995), r16, 0.43999999761581421)
			r16 = fma(r23, (-2), 2)
			r27 = fma(r23, (-1.0099999904632568), 1.0099999904632568)
			r28 = fma(r23, (-2), 2)
			r29 = (0.0 - r24)
			r30 = fma(r23, r29, r23)
			r29 = (r7 * 2.0)
			r23 = floor(r29)
			r29 = (r4 + r13)
			r31 = (r13 + r7)
			r32 = (r3 + (-0.15000000596046448))
			r33 = fma(r5, r30, r16)
			r16 = fma(r29, 0.5, (-0.5))
			r29 = fma(r31, 0.5, (-0.5))
			r31 = fma((-2.7894735686336514), r32, 1.3799999952316284)
			r5 = (r17 < 0.0)
			r34 = (r5 and 1.0 or 0.0)
			r5 = fma(0, r32, 1.0099999904632568)
			r35 = fma((-2.7894735686336514), r32, 1.3799999952316284)
			r32 = (r16 * 0)
			r16 = (r29 * 0.034906584769487381)
			r29 = A.InitRotateAttr[1]
			r36 = A.InitRotateAttr[2]
			r37 = A.InitRotateAttr[3]
			r38 = (r4 + r7)
			r39 = (r23 < 0.0)
			r40 = (r39 and 1.0 or 0.0)
			r39 = (r23 > 0.0)
			r23 = (r39 and 1.0 or 0.0)
			r39 = (r1 * (-0.32192807338953117))
			r41 = (r17 > 0.0)
			r17 = (r41 and 1.0 or 0.0)
			r41 = fma(r38, 0.5, (-0.5))
			r38 = fma(r6, r30, r28)
			r6 = fma(r32, 2.0, 0)
			r32 = (0.0 - r40)
			r40 = (r32 + r23)
			r23 = fma(r8, r30, r27)
			r30 = (0.0 - r34)
			r34 = (r30 + r17)
			r17 = (r41 * 0)
			r41 = (r3 >= 0.34000000357627869)
			r30 = (r41 and 1.0 or 0.0)
			r41 = (r3 >= 0.52999997138977051)
			r8 = (r41 and 1.0 or 0.0)
			r41 = (r40 * 0)
			r40 = (r34 * 0)
			r34 = fma(r17, 2.0, 0)
			r17 = (0.0 - r30)
			r27 = fma(r24, r17, r24)
			r17 = (0.0 - r8)
			r24 = fma(r30, r17, r30)
			r17 = exp2(r39)
			r39 = (r6 * r40)
			r30 = fma(r35, r27, r38)
			r35 = (r10 * 0)
			r10 = (r40 * r29)
			r40 = fma(r31, r27, r33)
			r33 = fma(r5, r27, r23)
			r23 = fma(r16, 2.0, 0.052359879016876221)
			r16 = fma(r39, (-2.0), r6)
			r39 = (r3 >= 0.69999998807907104)
			r6 = (r39 and 1.0 or 0.0)
			r39 = (r34 * r35)
			r27 = (r35 * r37)
			r35 = fma(r10, (-2.0), r29)
			r29 = (r23 * r41)
			r10 = (r41 * r36)
			r41 = fma(r11, r24, r40)
			r40 = fma(r12, r24, r33)
			r12 = (0.0 - r6)
			r33 = fma(r8, r12, r8)
			r12 = fma(r39, (-2.0), r34)
			r39 = (r3 >= 0.87000000476837158)
			r34 = (r39 and 1.0 or 0.0)
			r39 = fma(r29, (-2.0), r23)
			r29 = fma(r10, (-2.0), r36)
			r10 = fma(r27, (-2.0), r37)
			r37 = (r7 + (-0.5))
			r7 = (r3 >= 1)
			r3 = (r7 and 1.0 or 0.0)
			r7 = A.ScaleAttr[2]
			r27 = fma(r14, r24, r30)
			r24 = fma(r9, r33, r41)
			r41 = A.ScaleAttr[4]
			r9 = fma(r18, r33, r40)
			r18 = (0.0 - r34)
			r40 = fma(r6, r18, r6)
			r18 = fma(r37, 0, r10)
			r37 = fma(r19, r33, r27)
			r27 = (0.0 - r3)
			r33 = fma(r34, r27, r34)
			r34 = (r13 + (-0.5))
			r13 = fma(r22, r40, r24)
			r22 = fma(r25, r40, r9)
			r9 = (r4 + (-0.5))
			r4 = fma(r26, r40, r37)
			r40 = A.ScaleAttr[3]
			r26 = fma(r17, (-5.0000002980232416), 5.0000002980232416)
			r17 = fma(r2, r33, r13)
			r13 = fma(r20, r33, r22)
			r20 = fma(r34, 6.2831854820251465, r29)
			r29 = fma(r9, 0, r35)
			r9 = fma(r21, r33, r4)
			r21 = fma(r3, 0.36000001430511475, r17)
			r17 = fma(r3, 1.0099999904632568, r13)
			r13 = (r1 + D[2][4])
			r1 = fma(r12, r26, r18)
			r18 = fma(r16, r26, r29)
			r29 = fma(r3, 0.36000001430511475, r9)
			r3 = A.LocalVecAttr[1]
			r9 = A.LocalVecAttr[2]
			r16 = A.LocalVecAttr[3]
			r12 = (r15 * r21)
			r15 = (r17 * r7)
			r17 = A.LocalPosAttr[1]
			r7 = A.LocalPosAttr[2]
			r21 = A.LocalPosAttr[3]
			r4 = fma(r39, r26, r20)
			r26 = (r13 * r13)
			r39 = cos(r1)
			r20 = (r26 * 0)
			r26 = sin(r1)
			r1 = cos(r18)
			K[18] = (r15 * D[3][3])
			r15 = sin(r18)
			r18 = (r29 * r40)
			r40 = cos(r4)
			K[22] = (r12 * D[3][2])
			r12 = sin(r4)
			r4 = (r20 * 0.5)
			r29 = (r4 * (-1))
			r4 = (r20 * 0.5)
			r33 = (r4 * 0)
			r4 = (r20 * 0.5)
			r20 = (r4 * 0)
			r4 = fma(r13, r3, r20)
			K[12] = (r18 * D[3][4])
			K[13] = (r39 * r40)
			K[15] = (0.0 - r26)
			r18 = (r1 * r40)
			r20 = (r15 * r12)
			K[24] = (r39 * r1)
			r3 = (r1 * r12)
			r1 = (r15 * r40)
			K[17] = fma(r26, r18, r20)
			K[29] = (r39 * r12)
			K[26] = (r39 * r15)
			r39 = fma(r13, r9, r29)
			r9 = fma(r13, r16, r33)
			r33 = (0.0 - r1)
			K[30] = fma(r26, r3, r33)
			r33 = fma(r4, r41, r17)
			r4 = (0.0 - r3)
			K[7] = fma(r26, r1, r4)
			r1 = fma(r39, r41, r7)
			r39 = fma(r9, r41, r21)
			K[10] = fma(r26, r20, r18)
			r26 = (r33 * D[4][1])
			r20 = (r33 * D[6][1])
			r18 = (r33 * D[5][1])
			r33 = fma(r1, D[4][2], r26)
			r26 = fma(r1, D[5][2], r18)
			r18 = fma(r39, D[4][3], r33)
			r33 = fma(r1, D[6][2], r20)
			r20 = fma(r39, D[5][3], r26)
			K[28] = (r18 + D[4][4])
			r18 = fma(r39, D[6][3], r33)
			K[8] = (r20 + D[5][4])
			K[16] = (r18 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[18] * r8)
			r8 = (K[22] * r6)
			r6 = (r5 * K[15])
			r9 = (K[12] * r7)
			r7 = fma(r8, K[13], r6)
			r6 = (r5 * K[24])
			r10 = fma(r8, K[17], r6)
			r6 = fma(K[29], r9, r7)
			r7 = (r5 * K[26])
			r11 = fma(K[30], r9, r10)
			r10 = (0.0 + r6)
			r6 = (0.0 * r5)
			r5 = fma(r8, K[7], r7)
			r7 = (0.0 + r11)
			r11 = (r10 * K[21])
			r12 = fma(0.0, r8, r6)
			r8 = fma(K[10], r9, r5)
			r5 = (r10 * K[27])
			r6 = fma(r7, K[23], r11)
			r11 = fma(0.0, r9, r12)
			r9 = (0.0 + r8)
			r8 = (r10 * K[25])
			r10 = fma(r7, K[9], r5)
			r5 = fma(r9, K[20], r6)
			r6 = (r11 + 1.0)
			r11 = fma(r7, K[19], r8)
			r7 = fma(r9, K[11], r10)
			r10 = fma(K[28], r6, r5)
			r5 = fma(r9, K[14], r11)
			r11 = fma(K[8], r6, r7)
			r7 = (r10 * W[0][1])
			r9 = (r10 * W[1][1])
			r8 = fma(K[16], r6, r5)
			r5 = (r10 * W[2][1])
			r6 = fma(r11, W[0][2], r7)
			r7 = fma(r11, W[1][2], r9)
			r9 = (r10 * W[3][1])
			r12 = (r10 * W[9][1])
			r13 = (r10 * W[8][1])
			r14 = fma(r11, W[2][2], r5)
			r5 = fma(r8, W[0][3], r6)
			r6 = fma(r8, W[1][3], r7)
			r7 = fma(r11, W[3][2], r9)
			r9 = fma(r11, W[9][2], r12)
			r12 = fma(r8, W[2][3], r14)
			r14 = (r5 + W[0][4])
			r5 = (r6 + W[1][4])
			r6 = fma(r8, W[3][3], r7)
			r7 = fma(r8, W[9][3], r9)
			r9 = (r12 + W[2][4])
			r12 = (r14 * W[7][1])
			r15 = (r14 * W[6][1])
			r14 = (r6 + W[3][4])
			r6 = (r7 + W[9][4])
			r7 = (r9 + 0.05000000074505806)
			r3 = r6
			r6 = fma(r5, W[7][2], r12)
			r12 = fma(r5, W[6][2], r15)
			r15 = (r10 * W[11][1])
			r10 = fma(r7, W[7][3], r6)
			r6 = fma(r7, W[6][3], r12)
			r12 = fma(r11, W[11][2], r15)
			r15 = fma(r11, W[8][2], r13)
			r13 = fma(r14, W[7][4], r10)
			r10 = fma(r14, W[6][4], r6)
			r14 = (1.0 / r13)
			r13 = fma(r8, W[11][3], r12)
			r12 = fma(r8, W[8][3], r15)
			r8 = (r13 + W[11][4])
			r13 = (r12 + W[8][4])
			r4 = r8
			r12 = (r10 * r14)
			r2 = r13
			r13 = (r12 * r8)
			r1 = r13
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

