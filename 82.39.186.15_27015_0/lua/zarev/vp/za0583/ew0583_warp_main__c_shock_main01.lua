-- oink.industries
-- lua source: lua/zarev/vp/za0583/ew0583_warp_main__c_shock_main01.lua
local H = ...
local band = H.band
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
		r4 = i2f(K[4])
		if (not K[6]) then
		else
			r2 = A.RandomAttr[1]
			r5 = A.ScaleAttr[1]
			r6 = (D[9][1] * D[9][1])
			r7 = (D[10][1] * D[10][1])
			r8 = fma(D[9][2], D[9][2], r6)
			r6 = fma(D[10][2], D[10][2], r7)
			r7 = fma(D[9][3], D[9][3], r8)
			r8 = fma(D[10][3], D[10][3], r6)
			K[8] = sqrt(r7)
			r6 = sqrt(r8)
			r9 = (K[8] > 0.0)
			r10 = (r6 > 0.0)
			r6 = r5
			if r9 then
				r11 = rsq(r7)
				r7 = r11
			else
				r7 = 0
			end
			r11 = r7
			if (not r9) then
				r4 = 0
			end
			r7 = r4
			if r10 then
				r4 = rsq(r8)
				r8 = r4
			else
				r8 = 0
			end
			r4 = r8
			if (not r9) then
				r11 = 0
			end
			r8 = mn(0.0, r2)
			r12 = r11
			if (not r10) then
				r4 = 0
			end
			r13 = (r8 + (-0.0))
			r8 = clamp(r13, 0.0, 1.0)
			r13 = r4
			if r9 then
				r14 = (r11 * D[9][2])
				r7 = r14
			end
			if r10 then
				r14 = (r4 * D[10][3])
				r15 = r14
			else
				r15 = 0
			end
			if r10 then
				r14 = (r4 * D[9][3])
				r16 = r14
			else
				r16 = 0
			end
			r14 = (r8 + r5)
			if r9 then
				r8 = (r11 * D[10][2])
				r6 = r8
			end
			r8 = r6
			if r9 then
				r6 = (r11 * D[8][2])
				r12 = r6
			end
			r6 = r12
			if r10 then
				r10 = (r4 * D[8][3])
				r13 = r10
			end
			if (not r9) then
				r8 = 0
			end
			r9 = r8
			r10 = (1.0 / r3)
			r3 = (r1 * r10)
			r10 = A.RandomAttr[2]
			r4 = (r2 * 2.0)
			r11 = floor(r4)
			r4 = (r10 * 2.0)
			r5 = floor(r4)
			r4 = A.RandomAttr[3]
			r17 = (r1 + D[2][4])
			r18 = (r11 < 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = (r11 > 0.0)
			r11 = (r18 and 1.0 or 0.0)
			r18 = A.LocalVecAttr[1]
			r20 = A.LocalVecAttr[2]
			r21 = A.LocalVecAttr[3]
			r22 = (r3 + 0)
			r23 = (0.0 - r19)
			r19 = (r23 + r11)
			r11 = (r3 + (-0.15000000596046448))
			r23 = (r5 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (r3 + (-0.25999999046325684))
			r25 = fma(3.3333332008785725, r22, 0)
			r26 = fma(9.3333328035142902, r22, 0)
			r22 = (r5 > 0.0)
			r5 = (r22 and 1.0 or 0.0)
			r22 = fma(14.5454557276956, r11, 0.5)
			r27 = fma(6.3636366099365835, r11, 1.3999999761581421)
			r11 = fma((-0.46452685994680692), r23, 2.0999999046325684)
			r28 = fma(0.67567566696791181, r23, 2.0999999046325684)
			r23 = (0.0 - r24)
			r24 = (r23 + r5)
			r23 = (r17 * (-0.089267341756292667))
			r5 = exp2(r23)
			r23 = fma((-16.161509815523335), r5, 16.161509815523335)
			r5 = (0.0 - r23)
			r23 = (r17 + r5)
			r5 = (r23 * 16.666666004392862)
			r23 = (r5 * 0)
			r5 = (r23 * 0)
			r29 = (r23 * (-1))
			r30 = (r23 * 0)
			r23 = (r17 * (-0.089267341756292667))
			r17 = exp2(r23)
			r23 = fma(r17, (-16.666666004392862), 16.666666004392862)
			r17 = (r4 * 2.0)
			r31 = (r1 < 0.0010000000474974513)
			r32 = floor(r17)
			r17 = fma(r23, r18, r5)
			r5 = fma(r23, r20, r29)
			r29 = fma(r23, r21, r30)
			r30 = (r3 >= 0)
			r23 = (r30 and 1.0 or 0.0)
			r30 = (r1 * (-0.089267341756292667))
			r33 = exp2(r30)
			r30 = fma((-16.161509815523335), r33, 16.161509815523335)
			r33 = (0.0 - r30)
			r30 = (r1 + r33)
			r33 = (r30 * 16.666666004392862)
			r30 = (r33 * 0)
			r33 = (r30 * 0)
			r34 = (r30 * (-1))
			r35 = (r30 * 0)
			r30 = (r1 * (-0.089267341756292667))
			r36 = exp2(r30)
			r30 = fma(r36, (-16.666666004392862), 16.666666004392862)
			r36 = (r3 >= 0.15000000596046448)
			r37 = (r36 and 1.0 or 0.0)
			r36 = fma(r30, r20, r34)
			r34 = fma(r30, r21, r35)
			r35 = fma(r30, r18, r33)
			r30 = r35
			r35 = r36
			r36 = r34
			if r31 then
				r31 = (r18 * r18)
				r34 = fma(r20, r20, r31)
				r31 = fma(r21, r21, r34)
				r34 = rsq(r31)
				r31 = (r34 * r18)
				r18 = (r34 * r20)
				r20 = (r34 * r21)
				r21 = fma(r31, (-0.0010000000474974513), r17)
				r31 = fma(r18, (-0.0010000000474974513), r5)
				r18 = fma(r20, (-0.0010000000474974513), r29)
				r30 = r21
				r35 = r31
				r36 = r18
			end
			r18 = fma(r23, 0, 0)
			r31 = (0.0 - r30)
			r30 = (r17 + r31)
			r31 = fma(r23, 0, 0)
			r21 = (0.0 - r37)
			r20 = fma(r23, r21, r23)
			r21 = (0.0 - r35)
			r35 = (r5 + r21)
			r21 = (r10 + r4)
			r23 = (r30 * D[4][1])
			r34 = (r30 * D[6][1])
			r33 = fma(r25, r20, r18)
			r25 = (r30 * D[5][1])
			r30 = (0.0 - r36)
			r36 = (r29 + r30)
			r30 = fma(r26, r20, r31)
			r31 = fma(r35, D[4][2], r23)
			r23 = fma(r35, D[6][2], r34)
			r34 = fma(r35, D[5][2], r25)
			r35 = (r32 < 0.0)
			r25 = (r35 and 1.0 or 0.0)
			r35 = (r2 + r4)
			r20 = fma(r36, D[4][3], r31)
			r31 = fma(r36, D[6][3], r23)
			r23 = (r32 > 0.0)
			r32 = (r23 and 1.0 or 0.0)
			r23 = fma(r36, D[5][3], r34)
			r36 = (r2 + r10)
			r34 = (0.0 + r20)
			r20 = (0.0 + r31)
			r31 = (0.0 + r23)
			r23 = (0.0 - r25)
			r25 = (r23 + r32)
			r32 = (r34 * r34)
			r23 = r20
			r26 = r31
			r18 = r34
			r34 = fma(r36, 0.5, (-0.5))
			r36 = A.InitRotateAttr[1]
			r38 = A.InitRotateAttr[2]
			r39 = A.InitRotateAttr[3]
			r40 = fma(r31, r31, r32)
			r31 = fma(r21, 0.5, (-0.5))
			r21 = fma(r35, 0.5, (-0.5))
			r35 = (r25 * 0)
			r25 = (r3 >= 0.25999999046325684)
			r32 = (r25 and 1.0 or 0.0)
			r25 = (r34 * 0)
			r34 = fma(r20, r20, r40)
			r20 = (r31 * 0)
			r31 = sqrt(r34)
			r34 = (r21 * 0)
			r21 = (0.0 - r32)
			r40 = fma(r37, r21, r37)
			r37 = fma(r25, 2.0, 0)
			r25 = (r3 >= 1)
			r3 = (r25 and 1.0 or 0.0)
			r25 = fma(r20, 2.0, 0)
			r20 = fma(r34, 2.0, 0)
			r34 = fma(r27, r40, r30)
			r30 = fma(r22, r40, r33)
			r33 = (0.0 - r3)
			r22 = fma(r32, r33, r32)
			r32 = (r24 * 0)
			r24 = (r19 * 0)
			r19 = (r31 < 0.0010000000474974513)
			r31 = (r35 * r38)
			r33 = fma(r28, r22, r34)
			r34 = fma(r11, r22, r30)
			r30 = (r25 * r35)
			r35 = (r37 * r32)
			r11 = (r20 * r24)
			if r19 then
				r19 = (r17 * D[6][1])
				r22 = (r17 * D[5][1])
				r28 = (r17 * D[4][1])
				r40 = fma(r5, D[6][2], r19)
				r19 = fma(r5, D[5][2], r22)
				r22 = fma(r5, D[4][2], r28)
				r28 = fma(r29, D[6][3], r40)
				r40 = fma(r29, D[5][3], r19)
				r19 = fma(r29, D[4][3], r22)
				r22 = (0.0 + r28)
				r28 = (0.0 + r40)
				r40 = (0.0 + r19)
				r23 = r22
				r26 = r28
				r18 = r40
			end
			r40 = (r23 * r7)
			r28 = (r8 * r26)
			r22 = fma(r35, (-2.0), r37)
			r37 = (r18 * r18)
			r35 = (r32 * r36)
			r32 = (r24 * r39)
			r24 = (r40 == r28)
			r40 = A.ScaleAttr[2]
			r28 = fma(r30, (-2.0), r25)
			r25 = fma(r26, r26, r37)
			r37 = fma(r11, (-2.0), r20)
			r20 = A.ScaleAttr[4]
			r11 = fma(r31, (-2.0), r38)
			r31 = fma(r35, (-2.0), r36)
			r35 = fma(r32, (-2.0), r39)
			r32 = A.LocalPosAttr[1]
			r39 = A.LocalPosAttr[2]
			r36 = A.LocalPosAttr[3]
			r38 = fma(r23, r23, r25)
			r25 = (r10 + (-0.5))
			r10 = rsq(r38)
			r38 = (r2 + (-0.5))
			r2 = r7
			if r24 then
				r30 = fma(r15, 0.0010000000474974513, r8)
				r9 = r30
			end
			if r24 then
				r30 = fma(r13, 0.0010000000474974513, r12)
				r6 = r30
			end
			if r24 then
				r24 = fma(r16, 0.0010000000474974513, r7)
				r2 = r24
			end
			r24 = fma(r3, 2.5999999046325684, r33)
			r33 = fma(r25, 0, r11)
			r25 = (r4 + (-0.5))
			r4 = fma(r38, 0, r31)
			r38 = fma(r3, 1.7562500238418579, r34)
			r3 = fma(r28, r1, r33)
			r33 = (r10 * r26)
			r26 = (r10 * r23)
			r23 = (r10 * r18)
			r18 = fma(r25, 0, r35)
			r25 = (r14 * r38)
			r38 = fma(r22, r1, r4)
			r22 = (0.0 - r9)
			r4 = (r33 * r22)
			r22 = (0.0 - r6)
			r14 = (r26 * r22)
			r22 = (0.0 - r2)
			r35 = (r23 * r22)
			r22 = fma(r37, r1, r18)
			r37 = (r24 * r40)
			K[13] = (r25 * D[3][2])
			r25 = (0.0 - r2)
			r2 = (0.0 - r4)
			r4 = fma(r26, r25, r2)
			r2 = (0.0 - r9)
			r9 = (0.0 - r14)
			r14 = fma(r23, r2, r9)
			r2 = (0.0 - r6)
			r6 = (0.0 - r35)
			r35 = fma(r33, r2, r6)
			r6 = fma(r17, r20, r32)
			r32 = fma(r5, r20, r39)
			r5 = fma(r29, r20, r36)
			r29 = (r4 * r4)
			K[17] = (r37 * D[3][3])
			r37 = cos(r38)
			r36 = sin(r38)
			r38 = fma(r14, r14, r29)
			r29 = sin(r3)
			r20 = cos(r3)
			r3 = cos(r22)
			r39 = (r6 * D[5][1])
			r17 = (r6 * D[6][1])
			r2 = fma(r35, r35, r38)
			r38 = (r6 * D[4][1])
			r6 = rsq(r2)
			r2 = sin(r22)
			r22 = fma(r32, D[5][2], r39)
			r39 = fma(r32, D[6][2], r17)
			r17 = (r29 * r37)
			r9 = (r20 * r37)
			r25 = (r36 * r29)
			r24 = (r37 * r3)
			r37 = (r36 * r20)
			r40 = fma(r32, D[4][2], r38)
			r32 = (r36 * r3)
			r36 = (r29 * r3)
			r29 = (r35 * r6)
			r35 = (r20 * r3)
			r3 = (r4 * r6)
			r4 = (r14 * r6)
			r14 = fma(r2, r9, r25)
			r6 = (r24 * r33)
			r20 = fma(r2, r25, r9)
			r25 = (r24 * r23)
			r9 = (0.0 - r17)
			r38 = fma(r2, r37, r9)
			r9 = (0.0 - r37)
			r37 = fma(r2, r17, r9)
			r17 = (r33 * r29)
			r9 = (r24 * r26)
			r24 = (0.0 - r4)
			r1 = fma(r2, r24, r6)
			r24 = (0.0 - r3)
			r6 = fma(r2, r24, r25)
			r24 = (r14 * r23)
			r25 = (r14 * r33)
			r18 = (r14 * r26)
			r14 = (r37 * r26)
			r10 = (0.0 - r17)
			r17 = fma(r26, r4, r10)
			r10 = (r26 * r3)
			r26 = (r37 * r23)
			r28 = (r37 * r33)
			r37 = fma(r35, r3, r24)
			r24 = (r23 * r4)
			K[15] = fma(r32, r17, r6)
			r6 = (0.0 - r10)
			r10 = fma(r23, r29, r6)
			r6 = fma(r36, r3, r26)
			r26 = (0.0 - r29)
			r23 = fma(r2, r26, r9)
			r26 = fma(r35, r4, r25)
			r25 = (0.0 - r24)
			r24 = fma(r33, r3, r25)
			K[19] = fma(r38, r17, r37)
			K[16] = fma(r32, r10, r1)
			r1 = fma(r35, r29, r18)
			r18 = fma(r36, r4, r28)
			K[21] = fma(r32, r24, r23)
			K[10] = fma(r20, r17, r6)
			K[20] = fma(r38, r10, r26)
			r26 = fma(r5, D[4][3], r40)
			r40 = fma(r36, r29, r14)
			K[18] = fma(r38, r24, r1)
			K[9] = fma(r20, r10, r18)
			r10 = fma(r5, D[5][3], r22)
			K[7] = (r26 + D[4][4])
			r26 = fma(r5, D[6][3], r39)
			K[14] = fma(r20, r24, r40)
			K[12] = (r10 + D[5][4])
			K[11] = (r26 + D[6][4])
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
			r5 = i2f(vid)
			r6 = D[10][3]
			r7 = K[8]
			r8 = band(f2i(r5), 1)
			r9 = (r8 ~= 0)
			r8 = band(f2i(r5), 2)
			r5 = (r8 ~= 0)
			if r9 then
				r6 = 0.5
			end
			r8 = r6
			if r5 then
				r7 = 0.5
			end
			r6 = r7
			if (not r9) then
				r8 = (-0.5)
			end
			if (not r5) then
				r6 = (-0.5)
			end
			r5 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0.5, r6)
			r6 = (K[17] * r8)
			r8 = (K[13] * r5)
			r5 = (r6 * K[15])
			r9 = (r6 * K[16])
			r7 = fma(r8, K[19], r5)
			r5 = (r6 * K[21])
			r6 = fma(r8, K[20], r9)
			r9 = fma(0.0, K[10], r7)
			r7 = fma(r8, K[18], r5)
			r5 = fma(0.0, K[9], r6)
			r6 = (K[7] + r9)
			r9 = fma(0.0, K[14], r7)
			r7 = (K[12] + r5)
			r5 = (0.0 + r6)
			r6 = (K[11] + r9)
			r9 = (0.0 + r7)
			r7 = (r5 * W[11][1])
			r8 = (r5 * W[10][1])
			r10 = (r5 * W[9][1])
			r11 = (r5 * W[8][1])
			r5 = (0.0 + r6)
			r6 = fma(r9, W[11][2], r7)
			r7 = fma(r9, W[10][2], r8)
			r8 = fma(r9, W[9][2], r10)
			r10 = fma(r9, W[8][2], r11)
			r11 = fma(r5, W[11][3], r6)
			r6 = fma(r5, W[10][3], r7)
			r7 = fma(r5, W[9][3], r8)
			r8 = fma(r5, W[8][3], r10)
			r10 = (r11 + W[11][4])
			r11 = (r6 + W[10][4])
			r6 = (r7 + W[9][4])
			r7 = (r8 + W[8][4])
			r2 = r7
			r4 = r6
			r1 = r11
			r3 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

