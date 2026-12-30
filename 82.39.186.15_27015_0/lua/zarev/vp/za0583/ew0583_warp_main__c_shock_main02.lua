-- oink.industries
-- lua source: lua/zarev/vp/za0583/ew0583_warp_main__c_shock_main02.lua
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
			r7 = mn(0.0, r4)
			r9 = sqrt(r8)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r7 + (-0.0))
			r7 = clamp(r11, 0.0, 1.0)
			r11 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			if r11 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = r2
			if (not r11) then
				r5 = 0
			end
			K[15] = r5
			if r12 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if r9 then
				r13 = rsq(r10)
				r10 = r13
			else
				r10 = 0
			end
			r13 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[22] = r10
			else
				K[22] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[19] = r10
			else
				K[19] = 0
			end
			if r12 then
				r10 = (r8 * D[8][2])
				r14 = r10
			else
				r14 = 0
			end
			K[16] = r14
			if r12 then
				r14 = (r8 * D[9][2])
				r10 = r14
			else
				r10 = 0
			end
			r14 = (r7 + r6)
			K[29] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[15] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[27] = r2
			if (not r12) then
				K[27] = 0
			end
			if (not r12) then
				K[29] = 0
			end
			if (not r12) then
				K[16] = 0
			end
			if (not r9) then
				r13 = 0
			end
			K[17] = r13
			if r9 then
				r12 = (r13 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[9] = r2
			if r9 then
				r2 = (r13 * D[9][3])
				K[7] = r2
			else
				K[7] = 0
			end
			if r9 then
				r2 = (r13 * D[10][3])
				K[17] = r2
			end
			if (not r9) then
				K[9] = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = (r4 * 2.0)
			r2 = floor(r9)
			r9 = A.RandomAttr[2]
			r13 = A.RandomAttr[3]
			r12 = (r2 < 0.0)
			r11 = (r12 and 1.0 or 0.0)
			r12 = (r2 > 0.0)
			r2 = (r12 and 1.0 or 0.0)
			r12 = (r3 + (-0.15000000596046448))
			r8 = (0.0 - r11)
			r11 = (r8 + r2)
			r2 = (r3 + 0)
			r8 = (r3 + (-0.27000001072883606))
			r5 = fma(2.5933334194289279, r12, 1.0271400213241577)
			r10 = fma(0, r12, 0.20223000645637512)
			r7 = fma(2.5933334194289279, r12, 1.0271400213241577)
			r12 = (r3 + (-0.38999998569488525))
			r6 = fma(r2, 5.1111332531319755, 0.26047000288963318)
			r15 = fma(r2, 0.68466670574082111, 0.099529996514320374)
			r16 = fma(r2, 5.1111332531319755, 0.26047000288963318)
			r2 = fma(0.45100128298929054, r12, 1.516759991645813)
			r17 = fma(9.0747426943371146, r12, 2)
			r18 = fma(0.45100128298929054, r12, 1.516759991645813)
			r12 = fma(1.4868332070459658, r8, 1.3383400440216064)
			r19 = fma(14.981419738231246, r8, 0.20223000645637512)
			r20 = fma(1.4868332070459658, r8, 1.3383400440216064)
			r8 = (r3 >= 0)
			r21 = (r8 and 1.0 or 0.0)
			r8 = (r3 + (-0.43000000715255737))
			r22 = (r3 + (-0.56000000238418579))
			r23 = (r9 * 2.0)
			r24 = (r3 >= 0.15000000596046448)
			r25 = (r24 and 1.0 or 0.0)
			r24 = floor(r23)
			r23 = fma(r21, (-0.26047000288963318), 0.26047000288963318)
			r26 = fma(r21, (-0.099529996514320374), 0.099529996514320374)
			r27 = fma(r21, (-0.26047000288963318), 0.26047000288963318)
			r28 = fma(0.1388458156162341, r8, 1.5348000526428223)
			r29 = fma(0, r8, 2.3629899024963379)
			r30 = fma(0.1388458156162341, r8, 1.5348000526428223)
			r8 = fma(r22, 0.46227276575713139, 1.5528500080108643)
			r31 = fma(r22, 0, 2.3629899024963379)
			r32 = fma(r22, 0.46227276575713139, 1.5528500080108643)
			r22 = (0.0 - r25)
			r33 = fma(r21, r22, r21)
			r21 = (r4 + r9)
			r22 = (r4 + r13)
			r34 = (r13 * 2.0)
			r35 = floor(r34)
			r34 = fma(r6, r33, r23)
			r23 = fma(r21, 0.5, (-0.5))
			r21 = fma(r22, 0.5, (-0.5))
			r22 = (r24 < 0.0)
			r6 = (r22 and 1.0 or 0.0)
			r22 = fma(r16, r33, r27)
			r16 = (r24 > 0.0)
			r24 = (r16 and 1.0 or 0.0)
			r16 = (r9 + r13)
			r27 = (r23 * 0)
			r23 = (r21 * 0)
			r21 = A.InitRotateAttr[1]
			r36 = A.InitRotateAttr[2]
			r37 = A.InitRotateAttr[3]
			r38 = (r11 * 0)
			r11 = (r35 < 0.0)
			r39 = (r11 and 1.0 or 0.0)
			r11 = (0.0 - r6)
			r6 = (r11 + r24)
			r24 = (r35 > 0.0)
			r35 = (r24 and 1.0 or 0.0)
			r24 = fma(r16, 0.5, (-0.5))
			r16 = fma(r27, 2.0, 0)
			r27 = fma(r23, 2.0, 0)
			r23 = fma(r15, r33, r26)
			r26 = (r6 * 0)
			r6 = (0.0 - r39)
			r39 = (r6 + r35)
			r35 = (r24 * 0)
			r24 = (r3 >= 0.27000001072883606)
			r6 = (r24 and 1.0 or 0.0)
			r24 = (r27 * r38)
			r15 = (r3 >= 0.38999998569488525)
			r33 = (r15 and 1.0 or 0.0)
			r15 = (r16 * r26)
			r11 = (r39 * 0)
			r39 = fma(r35, 2.0, 0)
			r35 = (0.0 - r6)
			r40 = fma(r25, r35, r25)
			r35 = (0.0 - r33)
			r25 = fma(r6, r35, r6)
			r35 = fma(r15, (-2.0), r16)
			r15 = (r3 >= 0.43000000715255737)
			r16 = (r15 and 1.0 or 0.0)
			r15 = (r39 * r11)
			r6 = fma(r5, r40, r34)
			r34 = fma(r10, r40, r23)
			r10 = fma(r7, r40, r22)
			r22 = (r11 * r36)
			r11 = (r38 * r37)
			r38 = fma(r12, r25, r6)
			r6 = fma(r19, r25, r34)
			r19 = fma(r20, r25, r10)
			r20 = A.ScaleAttr[3]
			r10 = (r26 * r21)
			r26 = (0.0 - r16)
			r25 = fma(r33, r26, r33)
			r26 = fma(r22, (-2.0), r36)
			r36 = (r3 >= 0.56000000238418579)
			r22 = (r36 and 1.0 or 0.0)
			r36 = fma(r11, (-2.0), r37)
			r37 = (r3 >= 1)
			r3 = (r37 and 1.0 or 0.0)
			r37 = fma(r10, (-2.0), r21)
			r10 = fma(r2, r25, r38)
			r2 = fma(r17, r25, r6)
			r6 = fma(r18, r25, r19)
			r19 = A.ScaleAttr[2]
			r18 = (0.0 - r22)
			r25 = fma(r16, r18, r16)
			r16 = (r13 + (-0.5))
			r13 = (0.0 - r3)
			r18 = fma(r22, r13, r22)
			r22 = fma(r29, r25, r2)
			r29 = fma(r15, (-2.0), r39)
			r39 = (r9 + (-0.5))
			r9 = fma(r24, (-2.0), r27)
			r24 = A.ScaleAttr[4]
			r27 = fma(r16, 0, r36)
			r36 = fma(r30, r25, r6)
			r30 = (r4 + (-0.5))
			r4 = fma(r28, r25, r10)
			r28 = fma(r31, r18, r22)
			r31 = fma(r39, 0, r26)
			r39 = fma(r32, r18, r36)
			r32 = fma(r30, 0, r37)
			r37 = fma(r8, r18, r4)
			r8 = fma(r3, 2.3629899024963379, r28)
			r28 = fma(r9, r1, r27)
			r27 = fma(r3, 1.7562500238418579, r39)
			r39 = fma(r35, r1, r32)
			r35 = A.LocalVecAttr[1]
			r32 = A.LocalVecAttr[2]
			r9 = A.LocalVecAttr[3]
			r18 = fma(r3, 1.7562500238418579, r37)
			r37 = (r1 + D[2][4])
			r3 = (r8 * r19)
			r19 = A.LocalPosAttr[1]
			r8 = A.LocalPosAttr[2]
			r4 = A.LocalPosAttr[3]
			r30 = fma(r29, r1, r31)
			r31 = (r14 * r18)
			r14 = cos(r39)
			r18 = (r37 * r37)
			r29 = sin(r39)
			K[30] = (r3 * D[3][3])
			r3 = sin(r28)
			r39 = cos(r30)
			r1 = (r18 * 0)
			r18 = sin(r30)
			r30 = (r27 * r20)
			r20 = cos(r28)
			r28 = (r1 * 0.5)
			r27 = (r28 * (-1))
			r28 = (r1 * 0.5)
			r36 = (r28 * 0)
			r28 = (r1 * 0.5)
			r1 = (r28 * 0)
			K[12] = (r31 * D[3][2])
			r31 = fma(r37, r35, r1)
			K[13] = (r30 * D[3][4])
			K[14] = (r20 * r39)
			K[18] = (0.0 - r3)
			r30 = (r14 * r39)
			r35 = (r29 * r18)
			K[20] = (r20 * r14)
			r1 = (r14 * r18)
			r14 = (r29 * r39)
			K[23] = fma(r3, r30, r35)
			K[21] = (r20 * r18)
			K[26] = (r20 * r29)
			r20 = fma(r37, r32, r27)
			r27 = fma(r37, r9, r36)
			r9 = fma(r31, r24, r19)
			r31 = (0.0 - r14)
			K[28] = fma(r3, r1, r31)
			r31 = (0.0 - r1)
			K[8] = fma(r3, r14, r31)
			r14 = fma(r27, r24, r4)
			K[11] = fma(r3, r35, r30)
			r3 = fma(r20, r24, r8)
			r20 = (r9 * D[4][1])
			r8 = (r9 * D[6][1])
			r24 = (r9 * D[5][1])
			r9 = fma(r3, D[4][2], r20)
			r20 = fma(r3, D[5][2], r24)
			r24 = fma(r14, D[4][3], r9)
			r9 = fma(r14, D[5][3], r20)
			K[25] = (r24 + D[4][4])
			r24 = fma(r3, D[6][2], r8)
			K[24] = (r9 + D[5][4])
			r9 = fma(r14, D[6][3], r24)
			K[10] = (r9 + D[6][4])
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
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[30] * r8)
			r8 = (K[12] * r6)
			r6 = (r5 * K[18])
			r9 = (K[13] * r7)
			r7 = fma(r8, K[14], r6)
			r6 = (r5 * K[20])
			r10 = fma(r8, K[23], r6)
			r6 = fma(K[21], r9, r7)
			r7 = (r5 * K[26])
			r11 = fma(K[28], r9, r10)
			r10 = (0.0 + r6)
			r6 = (0.0 * r5)
			r5 = fma(r8, K[8], r7)
			r7 = (0.0 + r11)
			r11 = (r10 * K[22])
			r12 = fma(0.0, r8, r6)
			r8 = fma(K[11], r9, r5)
			r5 = (r10 * K[19])
			r6 = fma(r7, K[16], r11)
			r11 = fma(0.0, r9, r12)
			r12 = (0.0 + r8)
			r8 = (r10 * K[15])
			r10 = fma(r7, K[29], r5)
			r5 = (r11 + 1.0)
			r11 = fma(r12, K[9], r6)
			r6 = fma(r7, K[27], r8)
			r7 = fma(r12, K[7], r10)
			r10 = fma(K[25], r5, r11)
			r11 = fma(r12, K[17], r6)
			r6 = fma(K[24], r5, r7)
			r7 = (r10 * W[11][1])
			r12 = (r10 * W[10][1])
			r8 = (r10 * W[9][1])
			r9 = (r10 * W[8][1])
			r10 = fma(r6, W[11][2], r7)
			r7 = fma(r6, W[10][2], r12)
			r12 = fma(r6, W[9][2], r8)
			r8 = fma(K[10], r5, r11)
			r11 = fma(r6, W[8][2], r9)
			r9 = fma(r8, W[11][3], r10)
			r10 = fma(r8, W[10][3], r7)
			r7 = fma(r8, W[9][3], r12)
			r12 = fma(r8, W[8][3], r11)
			r11 = (r9 + W[11][4])
			r9 = (r10 + W[10][4])
			r10 = (r7 + W[9][4])
			r7 = (r12 + W[8][4])
			r2 = r7
			r4 = r10
			r1 = r9
			r3 = r11
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

