-- oink.industries
-- lua source: lua/zarev/vp/za0076/ew0076_end__core_add.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40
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
			r5 = (r4 * 0)
			r6 = mn(0.0, r4)
			r7 = fma(r2, 0.125, r5)
			r5 = (D[8][1] * D[8][1])
			r2 = (r6 + (-0.0))
			r6 = clamp(r2, 0.0, 1.0)
			r2 = (D[10][1] * D[10][1])
			r8 = fma(D[8][2], D[8][2], r5)
			r5 = (D[9][1] * D[9][1])
			r9 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r8)
			r8 = fma(D[9][2], D[9][2], r5)
			r5 = sqrt(r2)
			r10 = floor(r7)
			r11 = (r7 * 6.28318548)
			r12 = fma(D[9][3], D[9][3], r8)
			r8 = cos(r11)
			r11 = sqrt(r12)
			r13 = (0.0 - r10)
			r10 = (r7 + r13)
			r13 = (r5 > 0.0)
			r5 = A.ScaleAttr[1]
			r7 = fma(D[10][3], D[10][3], r9)
			r9 = sqrt(r7)
			r14 = fma(r8, 0.5, 0.5)
			r8 = r2
			r15 = r12
			r16 = r7
			r17 = r5
			if r13 then
				r18 = rsq(r2)
				r8 = r18
			end
			r18 = (r11 > 0.0)
			r11 = (r9 > 0.0)
			r9 = (r10 >= 0.5)
			r2 = (r9 and 1.0 or 0.0)
			r9 = fma(r10, (-0.15000000596046448), 1.0)
			if r18 then
				r10 = rsq(r12)
				r15 = r10
			end
			if r11 then
				r10 = rsq(r7)
				r16 = r10
			end
			r10 = fma(r14, (-0.15000000596046448), 1.0)
			r14 = fma(r2, (-0.15000000596046448), 0.15000000596046448)
			r2 = abs(r9)
			r9 = (r2 + (-0.0))
			r2 = (r6 + r5)
			r5 = r10
			if r13 then
				r6 = (r8 * D[10][1])
				r17 = r6
			end
			r6 = (r10 * 1)
			r10 = (0.0 - r14)
			r14 = (r10 + 1.0)
			K[20] = r17
			if r13 then
				r17 = (r8 * D[8][1])
				r5 = r17
			end
			K[30] = r5
			if r18 then
				r5 = (r15 * D[9][2])
				r17 = r5
			else
				r17 = 1
			end
			K[26] = r17
			if r18 then
				r17 = (r15 * D[10][2])
				r5 = r17
			else
				r5 = 0
			end
			K[25] = r5
			if r11 then
				r5 = (r16 * D[8][3])
				r17 = r5
			else
				r17 = 0.15000000596046448
			end
			r5 = fma(0, r9, r6)
			r9 = abs(r14)
			r14 = (r9 + (-0.0))
			r9 = r5
			K[21] = r17
			if r18 then
				r17 = (r15 * D[8][2])
				r15 = r17
			else
				r15 = 0
			end
			K[29] = r15
			if r11 then
				r15 = (r16 * D[9][3])
				r17 = r15
			else
				r17 = 0
			end
			K[10] = r17
			if r11 then
				r17 = (r16 * D[10][3])
				r16 = r17
			else
				r16 = 0
			end
			K[15] = r16
			if (not r13) then
				K[20] = 0
			end
			if (not r13) then
				K[30] = 0
			end
			r16 = fma(0, r14, r5)
			if r13 then
				r14 = (r8 * D[9][1])
				r9 = r14
			end
			K[22] = r9
			if (not r13) then
				K[22] = 0
			end
			if (not r18) then
				K[25] = 0
			end
			if (not r18) then
				K[26] = 0
			end
			if (not r18) then
				K[29] = 0
			end
			if (not r11) then
				K[15] = 0
			end
			if (not r11) then
				K[10] = 0
			end
			if (not r11) then
				K[21] = 0
			end
			r11 = (1.0 / r3)
			r3 = (r1 * r11)
			r11 = A.RandomAttr[3]
			r18 = A.RandomAttr[2]
			r13 = (r4 * 2.0)
			r9 = floor(r13)
			r13 = (r9 < 0.0)
			r14 = (r13 and 1.0 or 0.0)
			r13 = (r9 > 0.0)
			r9 = (r13 and 1.0 or 0.0)
			r13 = (0.0 - r14)
			r14 = (r13 + r9)
			r9 = (r3 + 0)
			r13 = (r18 * 2.0)
			r8 = (r11 * 2.0)
			r5 = floor(r13)
			r13 = (r3 + (-0.34000000357627869))
			r17 = floor(r8)
			r8 = (r14 * 0)
			r14 = (r4 + r18)
			r15 = (r18 + r11)
			r6 = (r4 + r11)
			r10 = fma(r9, (-4.1333332008785728), 2)
			r7 = fma(r9, 0, 1.0099999904632568)
			r12 = fma(r9, (-4.1333332008785728), 2)
			r9 = fma((-1.4210530856310275), r13, 0.85000002384185791)
			r19 = fma(0, r13, 1.0099999904632568)
			r20 = fma((-1.4210530856310275), r13, 0.85000002384185791)
			r13 = (r3 + (-0.52999997138977051))
			r21 = (r3 + (-0.87000000476837158))
			r22 = (r3 + (-0.15000000596046448))
			r23 = (r3 + (-0.69999998807907104))
			r24 = fma(r14, 0.5, (-0.5))
			r14 = fma(r15, 0.5, (-0.5))
			r15 = fma(r6, 0.5, (-0.5))
			r6 = fma((-1.0588232922306757), r13, 0.57999998331069946)
			r25 = fma(0, r13, 1.0099999904632568)
			r26 = fma((-1.0588232922306757), r13, 0.57999998331069946)
			r13 = fma(r21, (-0.46153861143180447), 0.30000001192092896)
			r27 = fma(r21, 0, 1.0099999904632568)
			r28 = fma(r21, (-0.46153861143180447), 0.30000001192092896)
			r21 = fma((-2.7894735686336514), r22, 1.3799999952316284)
			r29 = fma(0, r22, 1.0099999904632568)
			r30 = fma((-2.7894735686336514), r22, 1.3799999952316284)
			r22 = fma((-0.58823520130765572), r23, 0.40000000596046448)
			r31 = fma(0, r23, 1.0099999904632568)
			r32 = fma((-0.58823520130765572), r23, 0.40000000596046448)
			r23 = (r3 >= 0)
			r33 = (r23 and 1.0 or 0.0)
			r23 = (r5 < 0.0)
			r34 = (r23 and 1.0 or 0.0)
			r23 = (r17 < 0.0)
			r35 = (r23 and 1.0 or 0.0)
			r23 = (r24 * 0)
			r24 = (r3 >= 0.15000000596046448)
			r36 = (r24 and 1.0 or 0.0)
			r24 = (r14 * 0)
			r14 = (r15 * 0)
			r15 = (r5 > 0.0)
			r5 = (r15 and 1.0 or 0.0)
			r15 = fma(r33, (-2), 2)
			r37 = (r17 > 0.0)
			r17 = (r37 and 1.0 or 0.0)
			r37 = fma(r33, (-1.0099999904632568), 1.0099999904632568)
			r38 = fma(r33, (-2), 2)
			r39 = (0.0 - r36)
			r40 = fma(r33, r39, r33)
			r39 = fma(r23, 2.0, 0)
			r23 = fma(r24, 2.0, 0.052359879016876221)
			r24 = (0.0 - r34)
			r34 = (r24 + r5)
			r5 = (0.0 - r35)
			r35 = (r5 + r17)
			r17 = A.InitRotateAttr[1]
			r5 = A.InitRotateAttr[2]
			r24 = A.InitRotateAttr[3]
			r33 = fma(r7, r40, r37)
			r37 = fma(r14, 2.0, 0)
			r14 = fma(r10, r40, r15)
			r15 = (r3 >= 0.34000000357627869)
			r10 = (r15 and 1.0 or 0.0)
			r15 = fma(r12, r40, r38)
			r38 = (r3 >= 0.52999997138977051)
			r40 = (r38 and 1.0 or 0.0)
			r38 = (r34 * 0)
			r34 = (r37 * r8)
			r12 = (r35 * 0)
			r35 = (0.0 - r10)
			r7 = fma(r36, r35, r36)
			r36 = (0.0 - r40)
			r35 = fma(r10, r36, r10)
			r36 = fma(r34, (-2.0), r37)
			r34 = fma(r21, r7, r14)
			r21 = fma(r29, r7, r33)
			r29 = fma(r30, r7, r15)
			r7 = (r39 * r38)
			r30 = fma(r9, r35, r34)
			r34 = (r3 >= 0.69999998807907104)
			r9 = (r34 and 1.0 or 0.0)
			r34 = (r38 * r17)
			r38 = fma(r19, r35, r21)
			r21 = fma(r20, r35, r29)
			r20 = (r8 * r24)
			r8 = (r23 * r12)
			r35 = (0.0 - r9)
			r29 = fma(r40, r35, r40)
			r35 = fma(r34, (-2.0), r17)
			r34 = (r3 >= 0.87000000476837158)
			r17 = (r34 and 1.0 or 0.0)
			r34 = (r12 * r5)
			r12 = (r3 >= 1)
			r3 = (r12 and 1.0 or 0.0)
			r12 = fma(r7, (-2.0), r39)
			r39 = fma(r6, r29, r30)
			r30 = fma(r25, r29, r38)
			r38 = A.ScaleAttr[3]
			r25 = (0.0 - r17)
			r6 = fma(r9, r25, r9)
			r9 = A.ScaleAttr[2]
			r25 = fma(r26, r29, r21)
			r29 = (0.0 - r3)
			r21 = fma(r17, r29, r17)
			r29 = fma(r20, (-2.0), r24)
			r20 = (r11 + (-0.5))
			r11 = fma(r34, (-2.0), r5)
			r34 = fma(r22, r6, r39)
			r22 = fma(r31, r6, r30)
			r31 = fma(r32, r6, r25)
			r32 = (r18 + (-0.5))
			r18 = fma(r20, 0, r29)
			r20 = fma(r13, r21, r34)
			r34 = fma(r27, r21, r22)
			r27 = fma(r28, r21, r31)
			r21 = (r4 + (-0.5))
			r4 = fma(r32, 0, r11)
			r11 = fma(r8, (-2.0), r23)
			r23 = fma(r3, 0.23999999463558197, r20)
			r20 = A.ScaleAttr[4]
			r8 = fma(r3, 1.0099999904632568, r34)
			r34 = fma(r3, 0.23999999463558197, r27)
			r27 = fma(r21, 0, r35)
			r21 = (r1 + D[2][4])
			r35 = fma(r36, r1, r18)
			r18 = fma(r11, r1, r4)
			r4 = (r2 * r23)
			r2 = A.LocalVecAttr[1]
			r23 = A.LocalVecAttr[2]
			r11 = A.LocalVecAttr[3]
			r36 = (r8 * r9)
			r9 = (r34 * r38)
			r38 = A.LocalPosAttr[1]
			r34 = A.LocalPosAttr[2]
			r8 = A.LocalPosAttr[3]
			r3 = fma(r12, r1, r27)
			r12 = (r21 * r21)
			r27 = (r16 * r36)
			r36 = (r16 * r4)
			r4 = cos(r35)
			r1 = (r12 * 0)
			r12 = sin(r35)
			r35 = cos(r3)
			K[23] = (r27 * D[3][3])
			r27 = sin(r3)
			r3 = (r16 * r9)
			r16 = cos(r18)
			K[18] = (r36 * D[3][2])
			r36 = sin(r18)
			r18 = (r1 * 0.5)
			r9 = (r18 * (-1))
			r18 = (r1 * 0.5)
			r32 = (r18 * 0)
			r18 = (r1 * 0.5)
			r1 = (r18 * 0)
			r18 = fma(r21, r2, r1)
			K[7] = (r4 * r16)
			K[24] = (r3 * D[3][4])
			K[8] = (0.0 - r12)
			r3 = (r35 * r16)
			r1 = (r27 * r36)
			K[9] = (r4 * r35)
			r2 = fma(r21, r23, r9)
			r23 = (r35 * r36)
			r35 = (r27 * r16)
			K[11] = fma(r12, r3, r1)
			K[12] = (r4 * r36)
			K[13] = (r4 * r27)
			r27 = fma(r21, r11, r32)
			r32 = (0.0 - r35)
			K[14] = fma(r12, r23, r32)
			r32 = fma(r18, r20, r38)
			r38 = (0.0 - r23)
			K[16] = fma(r12, r35, r38)
			r38 = fma(r2, r20, r34)
			K[17] = fma(r12, r1, r3)
			r12 = (r32 * D[4][1])
			r1 = (r32 * D[6][1])
			r3 = (r32 * D[5][1])
			r32 = fma(r27, r20, r8)
			r27 = fma(r38, D[4][2], r12)
			r12 = fma(r38, D[5][2], r3)
			r3 = fma(r38, D[6][2], r1)
			r38 = fma(r32, D[4][3], r27)
			r27 = fma(r32, D[5][3], r12)
			r12 = fma(r32, D[6][3], r3)
			K[27] = (r38 + D[4][4])
			K[19] = (r27 + D[5][4])
			K[28] = (r12 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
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
			r5 = (K[23] * r8)
			r8 = (K[18] * r6)
			r6 = (r5 * K[8])
			r9 = fma(r8, K[7], r6)
			r6 = (r5 * K[9])
			r10 = (K[24] * r7)
			r7 = fma(r8, K[11], r6)
			r6 = fma(K[12], r10, r9)
			r9 = (r5 * K[13])
			r11 = fma(K[14], r10, r7)
			r7 = (0.0 + r6)
			r6 = (0.0 * r5)
			r5 = fma(r8, K[16], r9)
			r9 = (0.0 + r11)
			r11 = (r7 * K[30])
			r12 = fma(0.0, r8, r6)
			r8 = fma(K[17], r10, r5)
			r5 = (r7 * K[22])
			r6 = fma(r9, K[29], r11)
			r11 = (r7 * K[20])
			r7 = (0.0 + r8)
			r8 = fma(0.0, r10, r12)
			r10 = fma(r9, K[26], r5)
			r5 = fma(r9, K[25], r11)
			r11 = fma(r7, K[21], r6)
			r6 = (r8 + 1.0)
			r8 = fma(r7, K[15], r5)
			r5 = fma(r7, K[10], r10)
			r10 = fma(K[27], r6, r11)
			r11 = fma(K[28], r6, r8)
			r8 = fma(K[19], r6, r5)
			r6 = (r10 * W[10][1])
			r5 = (r10 * W[9][1])
			r7 = (r10 * W[8][1])
			r9 = (r10 * W[11][1])
			r10 = fma(r8, W[10][2], r6)
			r6 = fma(r8, W[9][2], r5)
			r5 = fma(r8, W[8][2], r7)
			r7 = fma(r8, W[11][2], r9)
			r8 = fma(r11, W[10][3], r10)
			r10 = fma(r11, W[9][3], r6)
			r6 = fma(r11, W[8][3], r5)
			r5 = fma(r11, W[11][3], r7)
			r7 = (r8 + W[10][4])
			r8 = (r10 + W[9][4])
			r10 = (r6 + W[8][4])
			r6 = (r5 + W[11][4])
			r2 = r10
			r4 = r8
			r1 = r7
			r3 = r6
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

