-- oink.industries
-- lua source: lua/zarev/vp/za0416/cmn_warp_main__c_shock_main02.lua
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
			K[14] = r5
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
				K[18] = r10
			else
				K[18] = 0
			end
			if r12 then
				r10 = (r8 * D[8][2])
				r14 = r10
			else
				r14 = 0
			end
			K[15] = r14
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
				K[14] = r11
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
				K[15] = 0
			end
			if (not r9) then
				r13 = 0
			end
			K[24] = r13
			if r9 then
				r12 = (r13 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[10] = r2
			if r9 then
				r2 = (r13 * D[9][3])
				K[7] = r2
			else
				K[7] = 0
			end
			if r9 then
				r2 = (r13 * D[10][3])
				K[24] = r2
			end
			if (not r9) then
				K[10] = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r2 = (r4 * 2.0)
			r13 = floor(r2)
			r2 = A.RandomAttr[3]
			r12 = (r13 < 0.0)
			r11 = (r12 and 1.0 or 0.0)
			r12 = (r13 > 0.0)
			r13 = (r12 and 1.0 or 0.0)
			r12 = (r9 * 2.0)
			r8 = floor(r12)
			r12 = (r3 + (-0.15000000596046448))
			r5 = (0.0 - r11)
			r11 = (r5 + r13)
			r5 = (r3 + 0)
			r13 = (r3 + (-0.27000001072883606))
			r10 = fma(2.5933334194289279, r12, 1.0271400213241577)
			r7 = fma(0, r12, 0.20223000645637512)
			r6 = fma(2.5933334194289279, r12, 1.0271400213241577)
			r12 = (r3 + (-0.38999998569488525))
			r15 = (r2 * 2.0)
			r16 = fma(r5, 5.1111332531319755, 0.26047000288963318)
			r17 = floor(r15)
			r15 = fma(r5, 0.68466670574082111, 0.099529996514320374)
			r18 = fma(0.45100128298929054, r12, 1.516759991645813)
			r19 = fma(9.0747426943371146, r12, 2)
			r20 = fma(0.45100128298929054, r12, 1.516759991645813)
			r12 = fma(r5, 5.1111332531319755, 0.26047000288963318)
			r5 = fma(1.4868332070459658, r13, 1.3383400440216064)
			r21 = fma(14.981419738231246, r13, 0.20223000645637512)
			r22 = fma(1.4868332070459658, r13, 1.3383400440216064)
			r13 = (r3 >= 0)
			r23 = (r13 and 1.0 or 0.0)
			r13 = (r3 + (-0.56000000238418579))
			r24 = (r8 < 0.0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = (r8 > 0.0)
			r8 = (r24 and 1.0 or 0.0)
			r24 = fma(r23, (-0.26047000288963318), 0.26047000288963318)
			r26 = (r3 >= 0.15000000596046448)
			r27 = (r26 and 1.0 or 0.0)
			r26 = fma(r23, (-0.099529996514320374), 0.099529996514320374)
			r28 = fma(r23, (-0.26047000288963318), 0.26047000288963318)
			r29 = fma(r13, 0.46227276575713139, 1.5528500080108643)
			r30 = fma(r13, 0, 2.3629899024963379)
			r31 = fma(r13, 0.46227276575713139, 1.5528500080108643)
			r13 = (0.0 - r25)
			r25 = (r13 + r8)
			r13 = (0.0 - r27)
			r8 = fma(r23, r13, r23)
			r23 = (r4 + r9)
			r13 = (r4 + r2)
			r32 = (r3 + (-0.43000000715255737))
			r33 = fma(r16, r8, r24)
			r16 = (r17 < 0.0)
			r24 = (r16 and 1.0 or 0.0)
			r16 = fma(r23, 0.5, (-0.5))
			r23 = (r17 > 0.0)
			r17 = (r23 and 1.0 or 0.0)
			r23 = fma(r13, 0.5, (-0.5))
			r13 = fma(r32, 0.1388458156162341, 1.5348000526428223)
			r34 = fma(r32, 0, 2.3629899024963379)
			r35 = fma(r32, 0.1388458156162341, 1.5348000526428223)
			r32 = (r16 * 0)
			r16 = (0.0 - r24)
			r24 = (r16 + r17)
			r17 = (r9 + r2)
			r16 = (r23 * 0)
			r23 = A.InitRotateAttr[1]
			r36 = A.InitRotateAttr[2]
			r37 = A.InitRotateAttr[3]
			r38 = (r25 * 0)
			r25 = (r3 >= 0.27000001072883606)
			r39 = (r25 and 1.0 or 0.0)
			r25 = fma(r17, 0.5, (-0.5))
			r17 = fma(r32, 2.0, 0)
			r32 = fma(r16, 2.0, 0)
			r16 = fma(r15, r8, r26)
			r15 = (r24 * 0)
			r24 = (r3 >= 0.38999998569488525)
			r26 = (r24 and 1.0 or 0.0)
			r24 = (r25 * 0)
			r25 = (r17 * r38)
			r40 = (0.0 - r39)
			r41 = fma(r27, r40, r27)
			r27 = fma(r12, r8, r28)
			r12 = (r11 * 0)
			r11 = fma(r24, 2.0, 0)
			r24 = fma(r25, (-2.0), r17)
			r25 = fma(r10, r41, r33)
			r10 = (0.0 - r26)
			r33 = fma(r39, r10, r39)
			r10 = fma(r7, r41, r16)
			r7 = fma(r6, r41, r27)
			r6 = (r11 * r15)
			r41 = (r3 >= 0.43000000715255737)
			r27 = (r41 and 1.0 or 0.0)
			r41 = (r15 * r36)
			r15 = (r32 * r12)
			r16 = (r12 * r37)
			r12 = fma(r5, r33, r25)
			r25 = fma(r21, r33, r10)
			r10 = fma(r22, r33, r7)
			r22 = A.ScaleAttr[3]
			r7 = (r38 * r23)
			r38 = (0.0 - r27)
			r33 = fma(r26, r38, r26)
			r26 = fma(r41, (-2.0), r36)
			r36 = (r3 >= 0.56000000238418579)
			r41 = (r36 and 1.0 or 0.0)
			r36 = fma(r7, (-2.0), r23)
			r23 = fma(r18, r33, r12)
			r12 = fma(r19, r33, r25)
			r19 = fma(r20, r33, r10)
			r20 = A.ScaleAttr[2]
			r10 = fma(r16, (-2.0), r37)
			r37 = (0.0 - r41)
			r16 = fma(r27, r37, r27)
			r27 = (r3 >= 1)
			r3 = (r27 and 1.0 or 0.0)
			r27 = (r2 + (-0.5))
			r2 = fma(r6, (-2.0), r11)
			r6 = fma(r15, (-2.0), r32)
			r15 = A.ScaleAttr[4]
			r32 = (r4 + (-0.5))
			r4 = fma(r34, r16, r12)
			r12 = (0.0 - r3)
			r34 = fma(r41, r12, r41)
			r41 = fma(r27, 0, r10)
			r27 = fma(r13, r16, r23)
			r23 = fma(r35, r16, r19)
			r16 = fma(r30, r34, r4)
			r30 = (r9 + (-0.5))
			r9 = fma(r32, 0, r36)
			r36 = fma(r29, r34, r27)
			r29 = fma(r31, r34, r23)
			r31 = fma(r3, 2.3629899024963379, r16)
			r16 = fma(r30, 0, r26)
			r30 = (r1 + D[2][4])
			r26 = fma(r24, r1, r9)
			r24 = A.LocalVecAttr[1]
			r9 = A.LocalVecAttr[2]
			r23 = A.LocalVecAttr[3]
			r34 = fma(r6, r1, r41)
			r6 = fma(r3, 1.7562500238418579, r36)
			r36 = fma(r3, 1.7562500238418579, r29)
			r3 = (r31 * r20)
			r20 = A.LocalPosAttr[1]
			r31 = A.LocalPosAttr[2]
			r29 = A.LocalPosAttr[3]
			r41 = fma(r2, r1, r16)
			r2 = (r30 * r30)
			r1 = cos(r26)
			r16 = sin(r26)
			r26 = sin(r34)
			K[16] = (r3 * D[3][3])
			r3 = cos(r41)
			r27 = (r2 * 0)
			r2 = cos(r34)
			r34 = (r14 * r6)
			r14 = sin(r41)
			r41 = (r36 * r22)
			r22 = (r27 * 0.5)
			r36 = (r22 * (-1))
			r22 = (r27 * 0.5)
			r6 = (r22 * 0)
			K[9] = (r34 * D[3][2])
			r34 = (r27 * 0.5)
			r27 = (r34 * 0)
			r34 = fma(r30, r24, r27)
			K[30] = (r41 * D[3][4])
			K[13] = (r2 * r3)
			K[17] = (0.0 - r26)
			r41 = (r1 * r3)
			r24 = (r16 * r14)
			K[19] = (r2 * r1)
			r27 = (r1 * r14)
			r1 = (r16 * r3)
			K[23] = fma(r26, r41, r24)
			K[21] = (r2 * r14)
			K[26] = (r2 * r16)
			r2 = fma(r30, r9, r36)
			r9 = fma(r30, r23, r6)
			r23 = fma(r34, r15, r20)
			r34 = (0.0 - r1)
			K[28] = fma(r26, r27, r34)
			r34 = (0.0 - r27)
			K[8] = fma(r26, r1, r34)
			r1 = fma(r9, r15, r29)
			K[12] = fma(r26, r24, r41)
			r24 = fma(r2, r15, r31)
			r2 = (r23 * D[4][1])
			r31 = (r23 * D[6][1])
			r15 = (r23 * D[5][1])
			r23 = fma(r24, D[4][2], r2)
			r2 = fma(r24, D[5][2], r15)
			r15 = fma(r1, D[4][3], r23)
			r23 = fma(r1, D[5][3], r2)
			K[25] = (r15 + D[4][4])
			r15 = fma(r24, D[6][2], r31)
			K[20] = (r23 + D[5][4])
			r23 = fma(r1, D[6][3], r15)
			K[11] = (r23 + D[6][4])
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
			r5 = (K[16] * r8)
			r8 = (K[9] * r6)
			r6 = (r5 * K[17])
			r9 = (K[30] * r7)
			r7 = fma(r8, K[13], r6)
			r6 = (r5 * K[19])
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
			r6 = fma(K[12], r9, r5)
			r5 = (r10 * K[18])
			r8 = fma(r7, K[15], r11)
			r11 = fma(0.0, r9, r12)
			r12 = (0.0 + r6)
			r6 = (r10 * K[14])
			r10 = fma(r7, K[29], r5)
			r5 = (r11 + 1.0)
			r11 = fma(r12, K[10], r8)
			r8 = fma(r7, K[27], r6)
			r7 = fma(r12, K[7], r10)
			r10 = fma(K[25], r5, r11)
			r11 = fma(r12, K[24], r8)
			r8 = fma(K[20], r5, r7)
			r7 = (r10 * W[11][1])
			r12 = (r10 * W[10][1])
			r6 = (r10 * W[9][1])
			r9 = (r10 * W[8][1])
			r10 = fma(r8, W[11][2], r7)
			r7 = fma(r8, W[10][2], r12)
			r12 = fma(r8, W[9][2], r6)
			r6 = fma(K[11], r5, r11)
			r11 = fma(r8, W[8][2], r9)
			r9 = fma(r6, W[11][3], r10)
			r10 = fma(r6, W[10][3], r7)
			r7 = fma(r6, W[9][3], r12)
			r12 = fma(r6, W[8][3], r11)
			r6 = (r9 + W[11][4])
			r9 = (r10 + W[10][4])
			r10 = (r7 + W[9][4])
			r7 = (r12 + W[8][4])
			r3 = r7
			r2 = r10
			r1 = r9
			r4 = r6
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

