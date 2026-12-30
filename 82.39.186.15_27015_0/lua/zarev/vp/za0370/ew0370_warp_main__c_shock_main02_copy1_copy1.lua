-- oink.industries
-- lua source: lua/zarev/vp/za0370/ew0370_warp_main__c_shock_main02_copy1_copy1.lua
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
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = mn(0.0, r4)
			r9 = sqrt(r6)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = A.ScaleAttr[1]
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = sqrt(r10)
			r12 = (r7 > 0.0)
			r7 = (r9 > 0.0)
			r9 = (r11 > 0.0)
			if r12 then
				r11 = rsq(r2)
				r2 = r11
			else
				r2 = 0
			end
			r11 = (r8 + r5)
			r5 = r2
			if r7 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r12) then
				r5 = 0
			end
			K[30] = r5
			if r9 then
				r8 = rsq(r10)
				r10 = r8
			else
				r10 = 0
			end
			r8 = r10
			if r12 then
				r10 = (r5 * D[8][1])
				K[17] = r10
			else
				K[17] = 0
			end
			if r12 then
				r10 = (r5 * D[9][1])
				K[12] = r10
			else
				K[12] = 0
			end
			if r7 then
				r10 = (r6 * D[8][2])
				r13 = r10
			else
				r13 = 0
			end
			K[18] = r13
			if r7 then
				r13 = (r6 * D[9][2])
				r10 = r13
			else
				r10 = 0
			end
			K[14] = r10
			if r12 then
				r12 = (r5 * D[10][1])
				K[30] = r12
			end
			if r7 then
				r12 = (r6 * D[10][2])
				r2 = r12
			end
			K[22] = r2
			if (not r7) then
				K[22] = 0
			end
			if (not r7) then
				K[14] = 0
			end
			if (not r7) then
				K[18] = 0
			end
			if (not r9) then
				r8 = 0
			end
			K[24] = r8
			if r9 then
				r7 = (r8 * D[8][3])
				K[27] = r7
			else
				K[27] = 0
			end
			if r9 then
				r7 = (r8 * D[9][3])
				K[7] = r7
			else
				K[7] = 0
			end
			if r9 then
				r9 = (r8 * D[10][3])
				K[24] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r8 = (r4 * 2.0)
			r7 = floor(r8)
			r8 = A.RandomAttr[3]
			r2 = (r7 < 0.0)
			r12 = (r2 and 1.0 or 0.0)
			r2 = (r7 > 0.0)
			r7 = (r2 and 1.0 or 0.0)
			r2 = (r9 * 2.0)
			r6 = floor(r2)
			r2 = (r3 + (-0.15000000596046448))
			r5 = (0.0 - r12)
			r12 = (r5 + r7)
			r5 = (r3 + 0)
			r7 = (r3 + (-0.27000001072883606))
			r10 = fma(2.5933334194289279, r2, 1.0271400213241577)
			r13 = fma(0, r2, 0.20223000645637512)
			r14 = fma(2.5933334194289279, r2, 1.0271400213241577)
			r2 = (r3 + (-0.40000000596046448))
			r15 = (r8 * 2.0)
			r16 = fma(r5, 5.1111332531319755, 0.26047000288963318)
			r17 = floor(r15)
			r15 = fma(1.8077999858140894, r2, 1.516759991645813)
			r18 = fma(1.9694001565218531, r2, 1.9015300273895264)
			r19 = fma(1.8077999858140894, r2, 1.516759991645813)
			r2 = fma(r5, 0.68466670574082111, 0.099529996514320374)
			r20 = fma(r5, 5.1111332531319755, 0.26047000288963318)
			r5 = fma(1.3724611859123959, r7, 1.3383400440216064)
			r21 = fma(13.071539102023898, r7, 0.20223000645637512)
			r22 = fma(1.3724611859123959, r7, 1.3383400440216064)
			r7 = (r3 >= 0)
			r23 = (r7 and 1.0 or 0.0)
			r7 = (r3 + (-0.56999999284744263))
			r24 = (r6 < 0.0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = (r4 + r8)
			r26 = (r6 > 0.0)
			r6 = (r26 and 1.0 or 0.0)
			r26 = fma(r23, (-0.26047000288963318), 0.26047000288963318)
			r27 = (r3 >= 0.15000000596046448)
			r28 = (r27 and 1.0 or 0.0)
			r27 = fma(r23, (-0.099529996514320374), 0.099529996514320374)
			r29 = fma(r23, (-0.26047000288963318), 0.26047000288963318)
			r30 = fma(r7, 0.65455823741028629, 1.7185399532318115)
			r31 = fma(r7, 0.44962749176866795, 2.1696500778198242)
			r32 = fma(r7, 0.65455823741028629, 1.7185399532318115)
			r7 = (0.0 - r25)
			r25 = (r7 + r6)
			r7 = (0.0 - r28)
			r6 = fma(r23, r7, r23)
			r7 = (r4 + r9)
			r23 = (r3 + (-0.44999998807907104))
			r33 = (r17 < 0.0)
			r34 = (r33 and 1.0 or 0.0)
			r33 = fma(r16, r6, r26)
			r16 = (r17 > 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = fma(r7, 0.5, (-0.5))
			r7 = fma(r24, 0.5, (-0.5))
			r24 = fma(r23, 0.92824991829196934, 1.6071499586105347)
			r26 = fma(r23, 1.413750592321134, 2)
			r35 = fma(r23, 0.92824991829196934, 1.6071499586105347)
			r23 = (0.0 - r34)
			r34 = (r23 + r17)
			r17 = (r9 + r8)
			r23 = (r16 * 0)
			r16 = (r7 * 0)
			r7 = A.InitRotateAttr[1]
			r36 = A.InitRotateAttr[2]
			r37 = A.InitRotateAttr[3]
			r38 = (r25 * 0)
			r25 = (r3 >= 0.27000001072883606)
			r39 = (r25 and 1.0 or 0.0)
			r25 = fma(r17, 0.5, (-0.5))
			r17 = (r34 * 0)
			r34 = fma(r23, 2.0, 0)
			r23 = fma(r16, 2.0, 0)
			r16 = (r25 * 0)
			r25 = fma(r2, r6, r27)
			r27 = (0.0 - r39)
			r2 = fma(r28, r27, r28)
			r28 = (r3 >= 0.40000000596046448)
			r27 = (r28 and 1.0 or 0.0)
			r28 = (r34 * r38)
			r40 = fma(r20, r6, r29)
			r6 = fma(r16, 2.0, 0)
			r16 = (r12 * 0)
			r12 = fma(r10, r2, r33)
			r33 = fma(r28, (-2.0), r34)
			r28 = (0.0 - r27)
			r34 = fma(r39, r28, r39)
			r28 = (r6 * r17)
			r39 = fma(r13, r2, r25)
			r13 = fma(r14, r2, r40)
			r14 = (r3 >= 0.44999998807907104)
			r2 = (r14 and 1.0 or 0.0)
			r14 = (r17 * r36)
			r17 = (r23 * r16)
			r40 = (r16 * r37)
			r16 = fma(r5, r34, r12)
			r5 = fma(r21, r34, r39)
			r21 = fma(r22, r34, r13)
			r22 = A.ScaleAttr[3]
			r13 = (r38 * r7)
			r38 = (0.0 - r2)
			r34 = fma(r27, r38, r27)
			r38 = fma(r14, (-2.0), r36)
			r36 = (r3 >= 0.56999999284744263)
			r14 = (r36 and 1.0 or 0.0)
			r36 = fma(r13, (-2.0), r7)
			r7 = fma(r15, r34, r16)
			r15 = fma(r18, r34, r5)
			r18 = fma(r19, r34, r21)
			r19 = A.ScaleAttr[2]
			r34 = fma(r40, (-2.0), r37)
			r37 = (0.0 - r14)
			r40 = fma(r2, r37, r2)
			r2 = (r3 >= 1)
			r3 = (r2 and 1.0 or 0.0)
			r2 = (r8 + (-0.5))
			r8 = fma(r28, (-2.0), r6)
			r6 = fma(r17, (-2.0), r23)
			r17 = A.ScaleAttr[4]
			r23 = (r4 + (-0.5))
			r4 = fma(r26, r40, r15)
			r15 = (0.0 - r3)
			r26 = fma(r14, r15, r14)
			r14 = fma(r2, 0, r34)
			r2 = fma(r24, r40, r7)
			r7 = fma(r35, r40, r18)
			r40 = fma(r31, r26, r4)
			r31 = (r9 + (-0.5))
			r9 = fma(r23, 0, r36)
			r36 = fma(r30, r26, r2)
			r30 = fma(r32, r26, r7)
			r32 = fma(r3, 2.3629899024963379, r40)
			r40 = fma(r31, 0, r38)
			r38 = (r1 + D[2][4])
			r31 = fma(r33, r1, r9)
			r33 = A.LocalVecAttr[1]
			r9 = A.LocalVecAttr[2]
			r7 = A.LocalVecAttr[3]
			r26 = fma(r6, r1, r14)
			r6 = fma(r3, 2, r36)
			r36 = fma(r3, 2, r30)
			r3 = (r32 * r19)
			r19 = A.LocalPosAttr[1]
			r32 = A.LocalPosAttr[2]
			r30 = A.LocalPosAttr[3]
			r14 = fma(r8, r1, r40)
			r40 = (r38 * r38)
			r8 = cos(r31)
			r1 = sin(r31)
			r31 = sin(r26)
			K[16] = (r3 * D[3][3])
			r3 = cos(r14)
			r2 = (r40 * 0)
			r40 = cos(r26)
			r26 = (r11 * r6)
			r6 = sin(r14)
			r14 = (r36 * r22)
			r22 = (r2 * 0.5)
			r36 = (r22 * (-1))
			r22 = (r2 * 0.5)
			r11 = (r22 * 0)
			K[9] = (r26 * D[3][2])
			r26 = (r2 * 0.5)
			r2 = (r26 * 0)
			r26 = fma(r38, r33, r2)
			K[15] = (r14 * D[3][4])
			K[13] = (r40 * r3)
			K[29] = (0.0 - r31)
			r14 = (r8 * r3)
			r33 = (r1 * r6)
			K[19] = (r40 * r8)
			r2 = (r8 * r6)
			r8 = (r1 * r3)
			K[23] = fma(r31, r14, r33)
			K[21] = (r40 * r6)
			K[26] = (r40 * r1)
			r40 = fma(r38, r9, r36)
			r9 = fma(r38, r7, r11)
			r7 = fma(r26, r17, r19)
			r26 = (0.0 - r8)
			K[28] = fma(r31, r2, r26)
			r26 = (0.0 - r2)
			K[8] = fma(r31, r8, r26)
			r8 = fma(r9, r17, r30)
			K[11] = fma(r31, r33, r14)
			r33 = fma(r40, r17, r32)
			r32 = (r7 * D[4][1])
			r40 = (r7 * D[6][1])
			r17 = (r7 * D[5][1])
			r7 = fma(r33, D[4][2], r32)
			r32 = fma(r33, D[5][2], r17)
			r17 = fma(r8, D[4][3], r7)
			r7 = fma(r8, D[5][3], r32)
			K[25] = (r17 + D[4][4])
			r17 = fma(r33, D[6][2], r40)
			K[20] = (r7 + D[5][4])
			r7 = fma(r8, D[6][3], r17)
			K[10] = (r7 + D[6][4])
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
			r5 = (K[16] * r8)
			r8 = (K[9] * r6)
			r6 = (r5 * K[29])
			r9 = (K[15] * r7)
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
			r11 = (r10 * K[17])
			r12 = fma(0.0, r8, r6)
			r6 = fma(K[11], r9, r5)
			r5 = (r10 * K[12])
			r8 = fma(r7, K[18], r11)
			r11 = fma(0.0, r9, r12)
			r12 = (0.0 + r6)
			r6 = (r10 * K[30])
			r10 = fma(r7, K[14], r5)
			r5 = (r11 + 1.0)
			r11 = fma(r12, K[27], r8)
			r8 = fma(r7, K[22], r6)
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
			r6 = fma(K[10], r5, r11)
			r11 = fma(r8, W[8][2], r9)
			r9 = fma(r6, W[11][3], r10)
			r10 = fma(r6, W[10][3], r7)
			r7 = fma(r6, W[9][3], r12)
			r12 = fma(r6, W[8][3], r11)
			r11 = (r9 + W[11][4])
			r9 = (r10 + W[10][4])
			r10 = (r7 + W[9][4])
			r7 = (r12 + W[8][4])
			r3 = r7
			r4 = r10
			r1 = r9
			r2 = r11
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

