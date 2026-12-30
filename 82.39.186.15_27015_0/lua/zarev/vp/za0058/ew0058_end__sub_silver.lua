-- oink.industries
-- lua source: lua/zarev/vp/za0058/ew0058_end__sub_silver.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38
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
			K[11] = r7
			if (not r2) then
				r5 = 0
			end
			K[22] = r5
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
				K[30] = r6
			else
				K[30] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[28] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[25] = r9
			else
				K[25] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[11] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[22] = r11
			end
			if (not r2) then
				K[28] = 0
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
			r10 = (r11 * 2.0)
			r6 = floor(r10)
			r10 = (r3 + (-0.15000000596046448))
			r13 = (r9 < 0.0)
			r14 = (r13 and 1.0 or 0.0)
			r13 = (r3 + 0)
			r15 = (r9 > 0.0)
			r9 = (r15 and 1.0 or 0.0)
			r15 = fma((-2.7894735686336514), r10, 1.3799999952316284)
			r16 = fma(0, r10, 1.0099999904632568)
			r17 = fma((-2.7894735686336514), r10, 1.3799999952316284)
			r10 = fma(r13, (-4.1333332008785728), 2)
			r18 = fma(r13, 0, 1.0099999904632568)
			r19 = fma(r13, (-4.1333332008785728), 2)
			r13 = (r2 * 2.0)
			r20 = (r3 + (-0.34000000357627869))
			r21 = floor(r13)
			r13 = (0.0 - r14)
			r14 = (r13 + r9)
			r13 = fma((-1.4210530856310275), r20, 0.85000002384185791)
			r9 = fma(0, r20, 1.0099999904632568)
			r22 = fma((-1.4210530856310275), r20, 0.85000002384185791)
			r20 = (r3 + (-0.69999998807907104))
			r23 = (r21 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = fma(r20, (-0.58823520130765572), 0.40000000596046448)
			r25 = fma(r20, 0, 1.0099999904632568)
			r26 = fma(r20, (-0.58823520130765572), 0.40000000596046448)
			r20 = (r21 > 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = (r6 < 0.0)
			r27 = (r20 and 1.0 or 0.0)
			r20 = (r6 > 0.0)
			r6 = (r20 and 1.0 or 0.0)
			r20 = (r3 >= 0)
			r28 = (r20 and 1.0 or 0.0)
			r20 = (r3 + (-0.87000000476837158))
			r29 = (r3 >= 0.15000000596046448)
			r30 = (r29 and 1.0 or 0.0)
			r29 = (0.0 - r24)
			r24 = (r29 + r21)
			r21 = (r3 + (-0.52999997138977051))
			r29 = (0.0 - r27)
			r27 = (r29 + r6)
			r6 = fma(r28, (-2), 2)
			r29 = fma(r28, (-2), 2)
			r31 = fma(r28, (-1.0099999904632568), 1.0099999904632568)
			r32 = fma(r20, (-0.46153861143180447), 0.30000001192092896)
			r33 = fma(r20, 0, 1.0099999904632568)
			r34 = fma(r20, (-0.46153861143180447), 0.30000001192092896)
			r20 = (0.0 - r30)
			r35 = fma(r28, r20, r28)
			r28 = (r3 >= 0.34000000357627869)
			r20 = (r28 and 1.0 or 0.0)
			r28 = fma((-1.0588232922306757), r21, 0.57999998331069946)
			r36 = fma(0, r21, 1.0099999904632568)
			r37 = fma((-1.0588232922306757), r21, 0.57999998331069946)
			r21 = (r12 * 0)
			r12 = fma(r18, r35, r31)
			r18 = (0.0 - r20)
			r31 = fma(r30, r18, r30)
			r30 = fma(r19, r35, r6)
			r19 = (r3 >= 0.52999997138977051)
			r6 = (r19 and 1.0 or 0.0)
			r19 = (r5 * 0)
			r5 = fma(r21, 2.0, 0)
			r21 = fma(r10, r35, r29)
			r10 = A.InitRotateAttr[1]
			r35 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r18 = (r24 * 0)
			r24 = (0.0 - r6)
			r38 = fma(r20, r24, r20)
			r20 = fma(r15, r31, r21)
			r21 = fma(r16, r31, r12)
			r12 = (r5 * r18)
			r16 = fma(r17, r31, r30)
			r17 = fma(r19, 2.0, 0.052359879016876221)
			r19 = (r27 * 0)
			r27 = (r14 * 0)
			r14 = (r7 * 0)
			r7 = fma(r13, r38, r20)
			r13 = fma(r9, r38, r21)
			r21 = fma(r12, (-2.0), r5)
			r12 = A.LocalVecAttr[1]
			r5 = A.LocalVecAttr[2]
			r9 = A.LocalVecAttr[3]
			r20 = (r1 + D[2][4])
			r31 = fma(r22, r38, r16)
			r16 = (r3 >= 0.69999998807907104)
			r38 = (r16 and 1.0 or 0.0)
			r16 = (r17 * r19)
			r22 = fma(r14, 2.0, 0)
			r14 = (r20 * r20)
			r30 = (r18 * r10)
			r18 = (0.0 - r38)
			r15 = fma(r6, r18, r6)
			r6 = fma(r16, (-2.0), r17)
			r17 = (r22 * r27)
			r16 = (r19 * r35)
			r19 = (r14 * 0)
			r14 = (r27 * r29)
			r27 = fma(r28, r15, r7)
			r7 = fma(r36, r15, r13)
			r13 = fma(r37, r15, r31)
			r31 = fma(r17, (-2.0), r22)
			r17 = (r19 * 0.5)
			r22 = (r17 * (-1))
			r17 = (r19 * 0.5)
			r15 = (r17 * 0)
			r17 = fma(r30, (-2.0), r10)
			r30 = fma(r16, (-2.0), r35)
			r35 = fma(r14, (-2.0), r29)
			r14 = (r3 >= 0.87000000476837158)
			r29 = (r14 and 1.0 or 0.0)
			r14 = (r19 * 0.5)
			r19 = (r14 * 0)
			r14 = (0.0 - r29)
			r16 = fma(r38, r14, r38)
			r14 = A.ScaleAttr[2]
			r38 = (r3 >= 1)
			r3 = (r38 and 1.0 or 0.0)
			r38 = A.ScaleAttr[4]
			r10 = (r4 + (-0.5))
			r4 = fma(r23, r16, r27)
			r27 = fma(r25, r16, r7)
			r25 = (r11 + (-0.5))
			r11 = (r2 + (-0.5))
			r2 = (0.0 - r3)
			r7 = fma(r29, r2, r29)
			r29 = fma(r10, 0, r17)
			r17 = fma(r26, r16, r13)
			r16 = fma(r20, r5, r22)
			r5 = fma(r25, 0, r35)
			r25 = fma(r11, 0, r30)
			r30 = A.LocalPosAttr[1]
			r11 = A.LocalPosAttr[2]
			r35 = A.LocalPosAttr[3]
			r22 = fma(r32, r7, r4)
			r4 = A.ScaleAttr[3]
			r32 = fma(r33, r7, r27)
			r27 = fma(r21, r1, r29)
			r21 = fma(r31, r1, r5)
			r31 = fma(r6, r1, r25)
			r6 = fma(r34, r7, r17)
			r17 = fma(r3, 0.23999999463558197, r22)
			r22 = fma(r3, 1.0099999904632568, r32)
			r32 = fma(r20, r12, r19)
			r12 = cos(r27)
			r19 = (r8 * r17)
			r17 = sin(r27)
			r27 = (r22 * r14)
			r22 = cos(r21)
			r14 = fma(r3, 0.23999999463558197, r6)
			r6 = sin(r21)
			r21 = fma(r20, r9, r15)
			r15 = cos(r31)
			K[12] = (r19 * D[3][2])
			r19 = sin(r31)
			K[17] = (r27 * D[3][3])
			r27 = fma(r32, r38, r30)
			r30 = fma(r16, r38, r11)
			r11 = (r14 * r4)
			K[18] = (r22 * r17)
			K[19] = (r22 * r12)
			r4 = fma(r21, r38, r35)
			r35 = (r17 * r15)
			K[20] = (r11 * D[3][4])
			r11 = (r12 * r15)
			K[26] = (r22 * r15)
			r15 = (r17 * r19)
			K[24] = (0.0 - r6)
			r17 = (r12 * r19)
			K[7] = (r22 * r19)
			K[9] = fma(r6, r11, r15)
			r19 = (0.0 - r17)
			K[10] = fma(r6, r35, r19)
			r19 = (0.0 - r35)
			K[14] = fma(r6, r17, r19)
			K[13] = fma(r6, r15, r11)
			r15 = (r27 * D[6][1])
			r11 = (r27 * D[5][1])
			r6 = (r27 * D[4][1])
			r27 = fma(r30, D[6][2], r15)
			r15 = fma(r30, D[4][2], r6)
			r6 = fma(r30, D[5][2], r11)
			r30 = fma(r4, D[4][3], r15)
			r15 = fma(r4, D[5][3], r6)
			r6 = fma(r4, D[6][3], r27)
			K[15] = (r30 + D[4][4])
			K[16] = (r15 + D[5][4])
			K[21] = (r6 + D[6][4])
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[17] * r5)
			r5 = (K[12] * r8)
			r8 = (r6 * K[24])
			r9 = (r6 * K[19])
			r10 = (K[20] * r7)
			r7 = fma(r5, K[26], r8)
			r8 = (r6 * K[18])
			r11 = fma(r5, K[9], r9)
			r9 = fma(K[7], r10, r7)
			r7 = (0.0 * r6)
			r6 = fma(r5, K[10], r8)
			r8 = fma(K[14], r10, r11)
			r11 = (0.0 + r9)
			r9 = fma(0.0, r5, r7)
			r7 = fma(K[13], r10, r6)
			r6 = (0.0 + r8)
			r8 = (r11 * K[8])
			r5 = (r11 * K[29])
			r12 = (0.0 + r7)
			r7 = fma(r6, K[30], r8)
			r8 = fma(r6, K[23], r5)
			r5 = fma(0.0, r10, r9)
			r10 = (r11 * K[27])
			r11 = fma(r12, K[28], r8)
			r8 = (r5 + 1.0)
			r5 = fma(r6, K[11], r10)
			r6 = fma(r12, K[25], r7)
			r7 = fma(K[15], r8, r11)
			r11 = fma(r12, K[22], r5)
			r12 = fma(K[16], r8, r6)
			r6 = (r7 * W[9][1])
			r5 = (r7 * W[8][1])
			r10 = fma(K[21], r8, r11)
			r8 = (r7 * W[10][1])
			r11 = (r7 * W[11][1])
			r7 = fma(r12, W[9][2], r6)
			r6 = fma(r12, W[8][2], r5)
			r5 = fma(r12, W[10][2], r8)
			r8 = fma(r12, W[11][2], r11)
			r12 = fma(r10, W[9][3], r7)
			r7 = fma(r10, W[8][3], r6)
			r6 = fma(r10, W[10][3], r5)
			r5 = fma(r10, W[11][3], r8)
			r10 = (r12 + W[9][4])
			r12 = (r7 + W[8][4])
			r7 = (r6 + W[10][4])
			r6 = (r5 + W[11][4])
			r2 = r12
			r4 = r10
			r1 = r7
			r3 = r6
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

