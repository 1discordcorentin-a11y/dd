-- oink.industries
-- lua source: lua/zarev/vp/za0408/ew0408_end__core_add.lua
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r9 > 0.0)
			r9 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r10) then
				r12 = 0
			end
			K[27] = r12
			if r11 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r9 + (-0.0))
			r9 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[12] = r7
			if (not r2) then
				r5 = 0
			end
			K[10] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[29] = r6
			else
				K[29] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[8] = r6
			else
				K[8] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[23] = r6
			else
				K[23] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[7] = r6
			else
				K[7] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[20] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[26] = r9
			else
				K[26] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[12] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[10] = r11
			end
			if (not r2) then
				K[20] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r4 + r2)
			r7 = (r2 + r11)
			r10 = (r4 + r11)
			r12 = fma(r5, 0.5, (-0.5))
			r5 = fma(r7, 0.5, (-0.5))
			r7 = fma(r10, 0.5, (-0.5))
			r10 = (r4 * 2.0)
			r9 = floor(r10)
			r10 = (r9 < 0.0)
			r6 = (r10 and 1.0 or 0.0)
			r10 = (r9 > 0.0)
			r9 = (r10 and 1.0 or 0.0)
			r10 = (r2 * 2.0)
			r13 = (r3 + 0)
			r14 = (0.0 - r6)
			r6 = (r14 + r9)
			r9 = floor(r10)
			r10 = (r3 + (-0.15000000596046448))
			r14 = (r3 + (-0.34000000357627869))
			r15 = fma(r13, (-4.1333332008785728), 2)
			r16 = fma(r13, 0, 1.0099999904632568)
			r17 = fma(r13, (-4.1333332008785728), 2)
			r13 = (r3 + (-0.52999997138977051))
			r18 = fma((-2.7894735686336514), r10, 1.3799999952316284)
			r19 = fma(0, r10, 1.0099999904632568)
			r20 = fma((-2.7894735686336514), r10, 1.3799999952316284)
			r10 = fma((-1.4210530856310275), r14, 0.85000002384185791)
			r21 = fma((-1.0588232922306757), r13, 0.57999998331069946)
			r22 = fma(0, r13, 1.0099999904632568)
			r23 = fma((-1.0588232922306757), r13, 0.57999998331069946)
			r13 = fma(0, r14, 1.0099999904632568)
			r24 = fma((-1.4210530856310275), r14, 0.85000002384185791)
			r14 = (r11 * 2.0)
			r25 = (r3 + (-0.69999998807907104))
			r26 = floor(r14)
			r14 = (r9 < 0.0)
			r27 = (r14 and 1.0 or 0.0)
			r14 = (r9 > 0.0)
			r9 = (r14 and 1.0 or 0.0)
			r14 = (r3 + (-0.87000000476837158))
			r28 = fma((-0.58823520130765572), r25, 0.40000000596046448)
			r29 = fma(0, r25, 1.0099999904632568)
			r30 = fma((-0.58823520130765572), r25, 0.40000000596046448)
			r25 = (0.0 - r27)
			r27 = (r25 + r9)
			r9 = (r3 >= 0)
			r25 = (r9 and 1.0 or 0.0)
			r9 = (r7 * 0)
			r7 = (r3 >= 0.15000000596046448)
			r31 = (r7 and 1.0 or 0.0)
			r7 = fma((-0.46153861143180447), r14, 0.30000001192092896)
			r32 = fma(0, r14, 1.0099999904632568)
			r33 = fma((-0.46153861143180447), r14, 0.30000001192092896)
			r14 = fma(r25, (-2), 2)
			r34 = fma(r25, (-1.0099999904632568), 1.0099999904632568)
			r35 = fma(r25, (-2), 2)
			r36 = fma(r9, 2.0, 0)
			r9 = (0.0 - r31)
			r37 = fma(r25, r9, r25)
			r25 = (r26 < 0.0)
			r9 = (r25 and 1.0 or 0.0)
			r25 = (r5 * 0)
			r5 = (r3 >= 0.34000000357627869)
			r38 = (r5 and 1.0 or 0.0)
			r5 = (r12 * 0)
			r12 = (r26 > 0.0)
			r26 = (r12 and 1.0 or 0.0)
			r12 = fma(r15, r37, r14)
			r15 = fma(r16, r37, r34)
			r16 = fma(r25, 2.0, 0)
			r25 = A.InitRotateAttr[1]
			r34 = A.InitRotateAttr[2]
			r14 = A.InitRotateAttr[3]
			r39 = (0.0 - r38)
			r40 = fma(r31, r39, r31)
			r31 = fma(r17, r37, r35)
			r17 = (r3 >= 0.52999997138977051)
			r35 = (r17 and 1.0 or 0.0)
			r17 = (0.0 - r9)
			r9 = (r17 + r26)
			r26 = fma(r5, 2.0, 0)
			r5 = (r27 * 0)
			r27 = fma(r18, r40, r12)
			r12 = (0.0 - r35)
			r18 = fma(r38, r12, r38)
			r38 = (r6 * 0)
			r6 = (r9 * 0)
			r9 = fma(r20, r40, r31)
			r31 = (r26 * r5)
			r20 = fma(r10, r18, r27)
			r10 = fma(r19, r40, r15)
			r15 = (r16 * r6)
			r40 = fma(r24, r18, r9)
			r9 = fma(r31, (-2.0), r26)
			r31 = (r36 * r38)
			r26 = fma(r13, r18, r10)
			r10 = fma(r15, (-2.0), r16)
			r15 = A.LocalVecAttr[1]
			r16 = A.LocalVecAttr[2]
			r18 = A.LocalVecAttr[3]
			r13 = (r1 + D[2][4])
			r24 = (r38 * r14)
			r38 = (r3 >= 0.69999998807907104)
			r19 = (r38 and 1.0 or 0.0)
			r38 = fma(r31, (-2.0), r36)
			r31 = (r5 * r25)
			r5 = (r6 * r34)
			r6 = (r13 * r13)
			r36 = (0.0 - r19)
			r27 = fma(r35, r36, r35)
			r35 = fma(r24, (-2.0), r14)
			r14 = fma(r31, (-2.0), r25)
			r31 = fma(r5, (-2.0), r34)
			r5 = (r11 + (-0.5))
			r11 = (r6 * 0)
			r6 = fma(r21, r27, r20)
			r20 = fma(r22, r27, r26)
			r26 = fma(r23, r27, r40)
			r40 = (r4 + (-0.5))
			r4 = (r3 >= 0.87000000476837158)
			r23 = (r4 and 1.0 or 0.0)
			r4 = (r2 + (-0.5))
			r2 = (r11 * 0.5)
			r27 = (r2 * (-1))
			r2 = (r11 * 0.5)
			r22 = (r2 * 0)
			r2 = (r11 * 0.5)
			r11 = (r2 * 0)
			r2 = fma(r40, 0, r14)
			r40 = (0.0 - r23)
			r14 = fma(r19, r40, r19)
			r40 = A.ScaleAttr[2]
			r19 = fma(r5, 0, r35)
			r5 = (r3 >= 1)
			r3 = (r5 and 1.0 or 0.0)
			r5 = A.ScaleAttr[4]
			r35 = fma(r4, 0, r31)
			r4 = A.LocalPosAttr[1]
			r31 = A.LocalPosAttr[2]
			r21 = A.LocalPosAttr[3]
			r34 = fma(r9, r1, r2)
			r9 = fma(r29, r14, r20)
			r20 = (0.0 - r3)
			r29 = fma(r23, r20, r23)
			r20 = fma(r30, r14, r26)
			r30 = A.ScaleAttr[3]
			r26 = fma(r28, r14, r6)
			r28 = fma(r13, r15, r11)
			r15 = fma(r38, r1, r19)
			r38 = fma(r10, r1, r35)
			r1 = fma(r32, r29, r9)
			r32 = fma(r13, r16, r27)
			r16 = fma(r7, r29, r26)
			r7 = fma(r33, r29, r20)
			r33 = fma(r13, r18, r22)
			r18 = fma(r3, 1.0099999904632568, r1)
			r1 = cos(r15)
			r22 = fma(r3, 0.23999999463558197, r16)
			r16 = sin(r15)
			r15 = fma(r3, 0.23999999463558197, r7)
			r7 = sin(r34)
			r3 = cos(r34)
			r34 = (r18 * r40)
			r18 = cos(r38)
			r40 = fma(r28, r5, r4)
			r28 = sin(r38)
			r38 = (r8 * r22)
			r8 = fma(r33, r5, r21)
			r33 = fma(r32, r5, r31)
			r32 = (r15 * r30)
			K[14] = (r34 * D[3][3])
			K[16] = (r38 * D[3][2])
			K[15] = (r1 * r7)
			r38 = (r7 * r18)
			r34 = (r7 * r28)
			r7 = (r3 * r18)
			K[17] = (r1 * r18)
			K[22] = (r32 * D[3][4])
			K[28] = (r1 * r3)
			K[21] = (0.0 - r16)
			r32 = (r3 * r28)
			K[24] = (r1 * r28)
			K[30] = fma(r16, r7, r34)
			r28 = (0.0 - r32)
			K[9] = fma(r16, r38, r28)
			r28 = (0.0 - r38)
			K[11] = fma(r16, r32, r28)
			K[13] = fma(r16, r34, r7)
			r34 = (r40 * D[4][1])
			r7 = (r40 * D[6][1])
			r16 = (r40 * D[5][1])
			r40 = fma(r33, D[4][2], r34)
			r34 = fma(r33, D[6][2], r7)
			r7 = fma(r33, D[5][2], r16)
			r33 = fma(r8, D[4][3], r40)
			r40 = fma(r8, D[6][3], r34)
			r34 = fma(r8, D[5][3], r7)
			K[25] = (r33 + D[4][4])
			K[19] = (r34 + D[5][4])
			K[18] = (r40 + D[6][4])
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[14] * r5)
			r5 = (K[16] * r8)
			r8 = (r6 * K[21])
			r9 = (K[22] * r7)
			r7 = (r6 * K[28])
			r10 = fma(r5, K[17], r8)
			r8 = (r6 * K[15])
			r11 = (0.0 * r6)
			r6 = fma(r5, K[30], r7)
			r7 = fma(K[24], r9, r10)
			r10 = fma(r5, K[9], r8)
			r8 = fma(K[11], r9, r6)
			r6 = (0.0 + r7)
			r7 = fma(0.0, r5, r11)
			r11 = fma(r9, K[13], r10)
			r10 = (0.0 + r8)
			r8 = (r6 * K[29])
			r5 = fma(0.0, r9, r7)
			r7 = (r6 * K[8])
			r9 = (0.0 + r11)
			r11 = fma(r10, K[23], r8)
			r8 = (r6 * K[27])
			r6 = fma(r10, K[7], r7)
			r7 = fma(r9, K[20], r11)
			r11 = (r5 + 1.0)
			r5 = fma(r10, K[12], r8)
			r10 = fma(r9, K[26], r6)
			r6 = fma(K[25], r11, r7)
			r7 = fma(r9, K[10], r5)
			r9 = fma(K[19], r11, r10)
			r10 = (r6 * W[0][1])
			r5 = fma(K[18], r11, r7)
			r7 = (r6 * W[1][1])
			r11 = (r6 * W[2][1])
			r8 = fma(r9, W[0][2], r10)
			r10 = (r6 * W[9][1])
			r12 = (r6 * W[8][1])
			r13 = fma(r9, W[1][2], r7)
			r7 = fma(r9, W[2][2], r11)
			r11 = fma(r5, W[0][3], r8)
			r8 = (r6 * W[3][1])
			r14 = fma(r9, W[8][2], r12)
			r12 = fma(r5, W[1][3], r13)
			r13 = fma(r5, W[2][3], r7)
			r7 = (r11 + W[0][4])
			r11 = fma(r9, W[3][2], r8)
			r8 = fma(r5, W[8][3], r14)
			r14 = (r12 + W[1][4])
			r12 = (r13 + W[2][4])
			r13 = (r7 * W[7][1])
			r15 = (r7 * W[6][1])
			r7 = fma(r5, W[3][3], r11)
			r11 = (r12 + 0.019999999552965164)
			r12 = fma(r14, W[7][2], r13)
			r13 = (r6 * W[11][1])
			r6 = (r8 + W[8][4])
			r8 = fma(r14, W[6][2], r15)
			r4 = r6
			r6 = (r7 + W[3][4])
			r7 = fma(r11, W[7][3], r12)
			r12 = fma(r9, W[9][2], r10)
			r10 = fma(r11, W[6][3], r8)
			r8 = fma(r9, W[11][2], r13)
			r13 = fma(r6, W[7][4], r7)
			r7 = fma(r5, W[9][3], r12)
			r12 = (1.0 / r13)
			r13 = fma(r6, W[6][4], r10)
			r10 = fma(r5, W[11][3], r8)
			r8 = (r7 + W[9][4])
			r7 = (r10 + W[11][4])
			r3 = r8
			r8 = (r13 * r12)
			r2 = r7
			r12 = (r8 * r7)
			r1 = r12
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

