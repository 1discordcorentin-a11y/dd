-- oink.industries
-- lua source: lua/zarev/vp/za0183/ew0183_warp_main__c_shock_main01.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42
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
			r4 = A.ScaleAttr[1]
			r2 = (D[9][1] * D[9][1])
			r5 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r5)
			r5 = A.RandomAttr[1]
			r7 = fma(D[9][3], D[9][3], r6)
			K[10] = sqrt(r7)
			r6 = fma(D[10][3], D[10][3], r2)
			K[9] = sqrt(r6)
			r2 = (K[10] > 0.0)
			r8 = (K[9] > 0.0)
			r9 = mn(0.0, r5)
			if r2 then
				r10 = rsq(r7)
				r7 = r10
			else
				r7 = 0
			end
			r10 = r7
			if r8 then
				r7 = rsq(r6)
				r6 = r7
			else
				r6 = 0
			end
			r7 = r6
			r6 = (r9 + (-0.0))
			r9 = clamp(r6, 0.0, 1.0)
			if (not r2) then
				r10 = 0
			end
			r6 = r10
			if (not r8) then
				r7 = 0
			end
			r11 = r7
			if r2 then
				r12 = (r10 * D[10][2])
				r13 = r12
			else
				r13 = 0
			end
			r12 = r13
			if r2 then
				r14 = (r10 * D[9][2])
				r15 = r14
			else
				r15 = 0
			end
			r14 = (r9 + r4)
			r4 = r15
			if r8 then
				r9 = (r7 * D[10][3])
				r16 = r9
			else
				r16 = 0
			end
			if r8 then
				r9 = (r7 * D[9][3])
				r17 = r9
			else
				r17 = 0
			end
			if r2 then
				r2 = (r10 * D[8][2])
				r6 = r2
			end
			r2 = r6
			if r8 then
				r8 = (r7 * D[8][3])
				r11 = r8
			end
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = (r5 * 2.0)
			r7 = floor(r8)
			r8 = A.RandomAttr[2]
			r10 = (r7 < 0.0)
			r9 = (r10 and 1.0 or 0.0)
			r10 = A.RandomAttr[3]
			r18 = (r7 > 0.0)
			r7 = (r18 and 1.0 or 0.0)
			r18 = (r1 + D[2][4])
			r19 = (r8 * 2.0)
			r20 = floor(r19)
			r19 = (r3 + 0)
			r21 = (0.0 - r9)
			r9 = (r21 + r7)
			r7 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r22 = A.LocalVecAttr[3]
			r23 = (r3 + (-0.15000000596046448))
			r24 = (r3 + (-0.25999999046325684))
			r25 = fma(3.3333332008785725, r19, 0)
			r26 = fma(9.3333328035142902, r19, 0)
			r19 = (r20 < 0.0)
			r27 = (r19 and 1.0 or 0.0)
			r19 = (r20 > 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = fma(14.5454557276956, r23, 0.5)
			r28 = fma(6.3636366099365835, r23, 1.3999999761581421)
			r23 = fma((-0.46452685994680692), r24, 2.0999999046325684)
			r29 = fma(0.67567566696791181, r24, 2.0999999046325684)
			r24 = (0.0 - r27)
			r27 = (r24 + r20)
			r20 = (r18 * (-0.089267341756292667))
			r24 = exp2(r20)
			r20 = fma((-16.161509815523335), r24, 16.161509815523335)
			r24 = (0.0 - r20)
			r20 = (r18 + r24)
			r24 = (r20 * 16.666666004392862)
			r20 = (r24 * 0)
			r24 = (r20 * 0)
			r30 = (r20 * (-1))
			r31 = (r20 * 0)
			r20 = (r18 * (-0.089267341756292667))
			r18 = exp2(r20)
			r20 = fma(r18, (-16.666666004392862), 16.666666004392862)
			r18 = (r10 * 2.0)
			r32 = (r1 < 0.0010000000474974513)
			r33 = floor(r18)
			r18 = fma(r20, r7, r24)
			r24 = fma(r20, r21, r30)
			r30 = fma(r20, r22, r31)
			r31 = (r3 >= 0)
			r20 = (r31 and 1.0 or 0.0)
			r31 = (r1 * (-0.089267341756292667))
			r34 = exp2(r31)
			r31 = fma((-16.161509815523335), r34, 16.161509815523335)
			r34 = (0.0 - r31)
			r31 = (r1 + r34)
			r34 = (r31 * 16.666666004392862)
			r31 = (r34 * 0)
			r34 = (r31 * 0)
			r35 = (r31 * (-1))
			r36 = (r31 * 0)
			r31 = (r1 * (-0.089267341756292667))
			r37 = exp2(r31)
			r31 = fma(r37, (-16.666666004392862), 16.666666004392862)
			r37 = (r3 >= 0.15000000596046448)
			r38 = (r37 and 1.0 or 0.0)
			r37 = fma(r31, r21, r35)
			r35 = fma(r31, r22, r36)
			r36 = fma(r31, r7, r34)
			r31 = r36
			r36 = r37
			r37 = r35
			if r32 then
				r32 = (r7 * r7)
				r35 = fma(r21, r21, r32)
				r32 = fma(r22, r22, r35)
				r35 = rsq(r32)
				r32 = (r35 * r7)
				r7 = (r35 * r21)
				r21 = (r35 * r22)
				r35 = fma(r32, (-0.0010000000474974513), r18)
				r32 = fma(r7, (-0.0010000000474974513), r24)
				r7 = fma(r21, (-0.0010000000474974513), r30)
				r31 = r35
				r36 = r32
				r37 = r7
			end
			r7 = fma(r20, 0, 0)
			r32 = (0.0 - r31)
			r31 = (r18 + r32)
			r32 = fma(r20, 0, 0)
			r35 = (0.0 - r38)
			r21 = fma(r20, r35, r20)
			r35 = (0.0 - r36)
			r36 = (r24 + r35)
			r35 = (r33 < 0.0)
			r20 = (r35 and 1.0 or 0.0)
			r35 = (r31 * D[4][1])
			r22 = (r31 * D[6][1])
			r34 = fma(r25, r21, r7)
			r7 = (r31 * D[5][1])
			r31 = (0.0 - r37)
			r37 = (r30 + r31)
			r31 = fma(r26, r21, r32)
			r32 = fma(r36, D[4][2], r35)
			r35 = (r8 + r10)
			r21 = (r33 > 0.0)
			r33 = (r21 and 1.0 or 0.0)
			r21 = fma(r36, D[5][2], r7)
			r7 = (r5 + r10)
			r26 = fma(r37, D[4][3], r32)
			r32 = (0.0 - r20)
			r20 = (r32 + r33)
			r33 = fma(r36, D[6][2], r22)
			r22 = fma(r37, D[5][3], r21)
			r21 = (r27 * 0)
			r27 = (0.0 + r26)
			r26 = (r3 >= 0.25999999046325684)
			r36 = (r26 and 1.0 or 0.0)
			r26 = fma(r37, D[6][3], r33)
			r33 = (0.0 + r22)
			r22 = (r27 * r27)
			r37 = (r5 + r8)
			r32 = r27
			r27 = r33
			r25 = (0.0 + r26)
			r26 = fma(r35, 0.5, (-0.5))
			r35 = fma(r33, r33, r22)
			r22 = r25
			r33 = fma(r37, 0.5, (-0.5))
			r37 = A.InitRotateAttr[1]
			r39 = A.InitRotateAttr[2]
			r40 = A.InitRotateAttr[3]
			r41 = fma(r7, 0.5, (-0.5))
			r7 = (0.0 - r36)
			r42 = fma(r38, r7, r38)
			r7 = (r26 * 0)
			r26 = fma(r25, r25, r35)
			r25 = (r33 * 0)
			r33 = sqrt(r26)
			r26 = (r41 * 0)
			r41 = (r3 >= 1)
			r3 = (r41 and 1.0 or 0.0)
			r41 = fma(r7, 2.0, 0)
			r7 = fma(r19, r42, r34)
			r34 = fma(r25, 2.0, 0)
			r25 = fma(r26, 2.0, 0)
			r26 = (0.0 - r3)
			r19 = fma(r36, r26, r36)
			r36 = fma(r28, r42, r31)
			r42 = (r20 * 0)
			r20 = (r9 * 0)
			r9 = (r33 < 0.0010000000474974513)
			r33 = fma(r23, r19, r7)
			r23 = fma(r29, r19, r36)
			r29 = (r41 * r42)
			r19 = (r42 * r39)
			r42 = (r34 * r21)
			r36 = (r25 * r20)
			if r9 then
				r9 = (r18 * D[6][1])
				r7 = (r18 * D[5][1])
				r28 = (r18 * D[4][1])
				r31 = fma(r24, D[6][2], r9)
				r9 = fma(r24, D[5][2], r7)
				r7 = fma(r24, D[4][2], r28)
				r28 = fma(r30, D[6][3], r31)
				r31 = fma(r30, D[5][3], r9)
				r9 = fma(r30, D[4][3], r7)
				r7 = (0.0 + r28)
				r28 = (0.0 + r31)
				r31 = (0.0 + r9)
				r32 = r31
				r22 = r7
				r27 = r28
			end
			r28 = fma(r36, (-2.0), r25)
			r25 = (r32 * r32)
			r36 = fma(r42, (-2.0), r34)
			r34 = fma(r19, (-2.0), r39)
			r39 = (r22 * r15)
			r19 = (r13 * r27)
			r42 = (r21 * r37)
			r21 = A.ScaleAttr[2]
			r7 = fma(r27, r27, r25)
			r25 = (r8 + (-0.5))
			r8 = fma(r29, (-2.0), r41)
			r41 = (r5 + (-0.5))
			r5 = (r39 == r19)
			r39 = (r20 * r40)
			r20 = A.ScaleAttr[4]
			r19 = fma(r22, r22, r7)
			r7 = fma(r25, 0, r34)
			r34 = rsq(r19)
			r19 = fma(r42, (-2.0), r37)
			r37 = (r10 + (-0.5))
			r10 = fma(r39, (-2.0), r40)
			r40 = A.LocalPosAttr[1]
			r39 = A.LocalPosAttr[2]
			r42 = A.LocalPosAttr[3]
			r25 = fma(r3, 1.7562500238418579, r33)
			r33 = fma(r3, 2.5999999046325684, r23)
			r3 = fma(r8, r1, r7)
			r7 = fma(r41, 0, r19)
			if r5 then
				r19 = fma(r16, 0.0010000000474974513, r13)
				r12 = r19
			end
			if r5 then
				r19 = fma(r17, 0.0010000000474974513, r15)
				r4 = r19
			end
			if r5 then
				r5 = fma(r11, 0.0010000000474974513, r6)
				r2 = r5
			end
			r5 = fma(r37, 0, r10)
			r37 = (r34 * r27)
			r27 = (r34 * r32)
			r32 = (r34 * r22)
			r34 = (r14 * r25)
			r25 = fma(r36, r1, r7)
			r7 = fma(r28, r1, r5)
			r1 = (0.0 - r12)
			r28 = (r37 * r1)
			r1 = (0.0 - r4)
			r5 = (r27 * r1)
			r1 = (0.0 - r2)
			r36 = (r32 * r1)
			r1 = (r33 * r21)
			K[18] = (r34 * D[3][2])
			r34 = (0.0 - r4)
			r4 = (0.0 - r28)
			r28 = fma(r32, r34, r4)
			r34 = cos(r7)
			r4 = (0.0 - r12)
			r12 = (0.0 - r36)
			r36 = fma(r27, r4, r12)
			r4 = (0.0 - r2)
			r2 = (0.0 - r5)
			r5 = fma(r37, r4, r2)
			r2 = fma(r18, r20, r40)
			r18 = fma(r24, r20, r39)
			r39 = sin(r25)
			r24 = (r28 * r28)
			r40 = fma(r30, r20, r42)
			r30 = cos(r25)
			r25 = sin(r3)
			r42 = cos(r3)
			K[8] = (r1 * D[3][3])
			r1 = fma(r36, r36, r24)
			r24 = (r2 * D[5][1])
			r3 = (r2 * D[6][1])
			r20 = (r2 * D[4][1])
			r2 = sin(r7)
			r7 = fma(r5, r5, r1)
			r1 = fma(r18, D[5][2], r24)
			r24 = rsq(r7)
			r7 = fma(r18, D[6][2], r3)
			r3 = fma(r18, D[4][2], r20)
			r18 = (r39 * r25)
			r20 = (r39 * r42)
			r4 = (r39 * r34)
			r39 = (r42 * r30)
			r12 = (r42 * r34)
			r42 = (r25 * r30)
			r33 = (r25 * r34)
			r25 = (r30 * r34)
			r30 = fma(r40, D[4][3], r3)
			r3 = (r5 * r24)
			r5 = (r36 * r24)
			r36 = (r28 * r24)
			r24 = fma(r2, r39, r18)
			r28 = (r25 * r27)
			r34 = (r25 * r37)
			r21 = (r37 * r3)
			r14 = (r25 * r32)
			r25 = fma(r2, r18, r39)
			r18 = (0.0 - r20)
			r39 = fma(r2, r42, r18)
			r18 = (0.0 - r42)
			r42 = fma(r2, r20, r18)
			r18 = (0.0 - r5)
			r20 = fma(r2, r18, r34)
			r34 = (0.0 - r21)
			r21 = fma(r32, r5, r34)
			r34 = (0.0 - r36)
			r18 = fma(r2, r34, r28)
			r28 = (0.0 - r3)
			r34 = fma(r2, r28, r14)
			r14 = (r32 * r36)
			r2 = (r24 * r27)
			r28 = (r24 * r32)
			r22 = (r39 * r32)
			r32 = (r39 * r27)
			r10 = (r39 * r37)
			r39 = (r24 * r37)
			r24 = (r27 * r5)
			r6 = (0.0 - r14)
			r14 = fma(r27, r3, r6)
			r27 = fma(r12, r36, r2)
			K[14] = fma(r4, r21, r18)
			r18 = fma(r40, D[5][3], r1)
			r1 = fma(r12, r5, r39)
			r39 = (0.0 - r24)
			r24 = fma(r37, r36, r39)
			r37 = fma(r12, r3, r28)
			r28 = fma(r33, r5, r10)
			r10 = fma(r33, r36, r32)
			K[7] = fma(r42, r21, r27)
			K[19] = fma(r4, r14, r20)
			K[22] = fma(r4, r24, r34)
			K[21] = fma(r42, r14, r1)
			K[11] = fma(r25, r21, r10)
			K[20] = fma(r25, r14, r28)
			K[13] = (r30 + D[4][4])
			r30 = fma(r33, r3, r22)
			K[17] = fma(r42, r24, r37)
			K[16] = (r18 + D[5][4])
			r18 = fma(r40, D[6][3], r7)
			K[15] = fma(r25, r24, r30)
			K[12] = (r18 + D[6][4])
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
			r5 = i2f(vid)
			r6 = K[10]
			r7 = K[9]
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
			r6 = (K[8] * r8)
			r8 = (K[18] * r5)
			r5 = (r6 * K[14])
			r9 = (r6 * K[19])
			r7 = fma(r8, K[7], r5)
			r5 = (r6 * K[22])
			r6 = fma(r8, K[21], r9)
			r9 = fma(0.0, K[11], r7)
			r7 = fma(r8, K[17], r5)
			r8 = fma(0.0, K[20], r6)
			r6 = (K[13] + r9)
			r9 = fma(0.0, K[15], r7)
			r7 = (K[16] + r8)
			r8 = (0.0 + r6)
			r6 = (K[12] + r9)
			r9 = (0.0 + r7)
			r7 = (r8 * W[11][1])
			r5 = (r8 * W[10][1])
			r10 = (r8 * W[9][1])
			r11 = (r8 * W[8][1])
			r8 = (0.0 + r6)
			r6 = fma(r9, W[11][2], r7)
			r7 = fma(r9, W[10][2], r5)
			r5 = fma(r9, W[9][2], r10)
			r10 = fma(r9, W[8][2], r11)
			r11 = fma(r8, W[11][3], r6)
			r6 = fma(r8, W[10][3], r7)
			r7 = fma(r8, W[9][3], r5)
			r5 = fma(r8, W[8][3], r10)
			r10 = (r11 + W[11][4])
			r11 = (r6 + W[10][4])
			r6 = (r7 + W[9][4])
			r7 = (r5 + W[8][4])
			r4 = r7
			r3 = r6
			r1 = r11
			r2 = r10
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

