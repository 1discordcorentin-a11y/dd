-- oink.industries
-- lua source: lua/zarev/vp/za0059/ew0059_blizzard__impact00.lua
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
			r5 = sqrt(r7)
			r8 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r8)
			r9 = fma(D[10][3], D[10][3], r2)
			r2 = A.ScaleAttr[1]
			r10 = (r5 > 0.0)
			r5 = sqrt(r9)
			r11 = (r6 > 0.0)
			r6 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = (r5 > 0.0)
			r5 = r7
			if r11 then
				r7 = rsq(r8)
				r8 = r7
			else
				r8 = 0
			end
			r7 = r8
			if (not r10) then
				r5 = 0
			end
			K[25] = r5
			r8 = (r6 + (-0.0))
			r6 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[23] = r7
			if r12 then
				r8 = rsq(r9)
				r9 = r8
			else
				r9 = 0
			end
			r8 = r9
			if r10 then
				r9 = (r5 * D[8][1])
				K[30] = r9
			else
				K[30] = 0
			end
			if r10 then
				r9 = (r5 * D[9][1])
				K[16] = r9
			else
				K[16] = 0
			end
			if r11 then
				r9 = (r7 * D[8][2])
				r13 = r9
			else
				r13 = 0
			end
			K[20] = r13
			if r11 then
				r13 = (r7 * D[9][2])
				r9 = r13
			else
				r9 = 0
			end
			r13 = (r6 + r2)
			K[18] = r9
			if r10 then
				r10 = (r5 * D[10][1])
				K[25] = r10
			end
			if r11 then
				r10 = (r7 * D[10][2])
				K[23] = r10
			end
			if (not r11) then
				K[18] = 0
			end
			if (not r11) then
				K[20] = 0
			end
			if (not r12) then
				r8 = 0
			end
			K[15] = r8
			if r12 then
				r11 = (r8 * D[8][3])
				K[24] = r11
			else
				K[24] = 0
			end
			if r12 then
				r11 = (r8 * D[9][3])
				K[22] = r11
			else
				K[22] = 0
			end
			if r12 then
				r12 = (r8 * D[10][3])
				K[15] = r12
			end
			r12 = (1.0 / r3)
			r3 = (r1 * r12)
			r12 = A.RandomAttr[3]
			r8 = A.RandomAttr[2]
			r11 = (r4 + r12)
			r10 = (r4 + r8)
			r7 = (r8 + r12)
			r5 = fma(r11, 0.5, (-0.5))
			r11 = fma(r10, 0.5, (-0.5))
			r10 = fma(r7, 0.5, (-0.5))
			r7 = (r4 * 2.0)
			r9 = floor(r7)
			r7 = (r3 + (-0.68999999761581421))
			r6 = (r3 + (-0.15999999642372131))
			r2 = (r9 > 0.0)
			r14 = (r2 and 1.0 or 0.0)
			r2 = (r9 < 0.0)
			r9 = (r2 and 1.0 or 0.0)
			r2 = (r3 + 0)
			r15 = fma(r2, 3.4444443340654769, 0.25999999046325684)
			r16 = fma(r2, 3.1313330346478474, 0.19697000086307526)
			r17 = fma(r2, 3.4444443340654769, 0.25999999046325684)
			r2 = (r3 + (-0.27000001072883606))
			r18 = (0.0 - r9)
			r9 = (r14 + r18)
			r14 = (r3 + (-0.40000000596046448))
			r18 = (r3 + (-0.090000003576278687))
			r19 = fma(0.53846150319251662, r2, 0.86000001430511475)
			r20 = fma(0.53615388636053107, r2, 0.82121002674102783)
			r21 = fma(0.53846150319251662, r2, 0.86000001430511475)
			r2 = (r8 * 2.0)
			r22 = fma(r14, 0.24137929262644278, 0.93000000715255737)
			r23 = floor(r2)
			r2 = fma(r14, 0.18806889680534511, 0.89091002941131592)
			r24 = fma(r14, 0.24137929262644278, 0.93000000715255737)
			r14 = (r12 * 2.0)
			r25 = fma(r7, 0, 1)
			r26 = floor(r14)
			r14 = fma(r7, 0.17596771504826919, 0.94545000791549683)
			r27 = fma(r7, 0, 1)
			r7 = fma(2.2857148939250087, r18, 0.56999999284744263)
			r28 = fma(2.9437144766924526, r18, 0.47878998517990112)
			r29 = fma(2.2857148939250087, r18, 0.56999999284744263)
			r18 = fma(1.1818179847780594, r6, 0.73000001907348633)
			r30 = fma(1.2396366501327016, r6, 0.68484997749328613)
			r31 = (r23 > 0.0)
			r32 = (r31 and 1.0 or 0.0)
			r31 = fma(1.1818179847780594, r6, 0.73000001907348633)
			r6 = (r23 < 0.0)
			r23 = (r6 and 1.0 or 0.0)
			r6 = (r3 >= 0)
			r33 = (r6 and 1.0 or 0.0)
			r6 = (r26 > 0.0)
			r34 = (r6 and 1.0 or 0.0)
			r6 = (r11 * 0)
			r11 = (r26 < 0.0)
			r26 = (r11 and 1.0 or 0.0)
			r11 = (0.0 - r23)
			r23 = (r32 + r11)
			r32 = (r3 >= 0.090000003576278687)
			r11 = (r32 and 1.0 or 0.0)
			r32 = (r5 * 0)
			r5 = fma(r33, (-0.19697000086307526), 0.19697000086307526)
			r35 = fma(r33, (-0.25999999046325684), 0.25999999046325684)
			r36 = (0.0 - r26)
			r26 = (r34 + r36)
			r34 = (r10 * 0.0087266461923718452)
			r10 = A.InitRotateAttr[1]
			r36 = A.InitRotateAttr[2]
			r37 = A.InitRotateAttr[3]
			r38 = fma(r33, (-0.25999999046325684), 0.25999999046325684)
			r39 = (0.0 - r11)
			r40 = fma(r33, r39, r33)
			r33 = (r3 >= 0.15999999642372131)
			r39 = (r33 and 1.0 or 0.0)
			r33 = (r23 * 0)
			r23 = fma(r15, r40, r38)
			r15 = fma(r16, r40, r5)
			r16 = (r3 >= 0.27000001072883606)
			r5 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r39)
			r38 = fma(r11, r16, r11)
			r11 = fma(r17, r40, r35)
			r35 = fma(r6, 2.0, 0)
			r6 = fma(r34, 2.0, 0.01745329238474369)
			r34 = fma(r32, 2.0, 0)
			r32 = (0.0 - r5)
			r40 = fma(r39, r32, r39)
			r32 = fma(r7, r38, r23)
			r7 = fma(r28, r38, r15)
			r28 = (r26 * 0)
			r26 = (r9 * 1)
			r9 = fma(r29, r38, r11)
			r29 = (r35 * r33)
			r38 = fma(r18, r40, r32)
			r32 = (r33 * r10)
			r33 = (r6 * r28)
			r18 = (r3 >= 0.40000000596046448)
			r11 = (r18 and 1.0 or 0.0)
			r18 = (r34 * r26)
			r15 = (r26 * r37)
			r26 = fma(r31, r40, r9)
			r9 = fma(r32, (-2.0), r10)
			r32 = (r28 * r36)
			r28 = fma(r33, (-2.0), r6)
			r33 = (0.0 - r11)
			r6 = fma(r5, r33, r5)
			r33 = (r3 >= 0.68999999761581421)
			r5 = (r33 and 1.0 or 0.0)
			r33 = fma(r15, (-2.0), r37)
			r15 = (r12 + (-0.5))
			r12 = fma(r30, r40, r7)
			r30 = fma(r32, (-2.0), r36)
			r32 = (r8 + (-0.5))
			r8 = (0.0 - r5)
			r36 = fma(r11, r8, r11)
			r8 = fma(r21, r6, r26)
			r26 = fma(r18, (-2.0), r34)
			r18 = fma(r15, 0, r33)
			r15 = A.ScaleAttr[2]
			r33 = fma(r19, r6, r38)
			r38 = fma(r20, r6, r12)
			r12 = (r3 >= 1)
			r3 = (r12 and 1.0 or 0.0)
			r12 = (r4 + (-0.5))
			r4 = fma(r32, 6.2831854820251465, r30)
			r32 = fma(r24, r36, r8)
			r8 = fma(r26, r1, r18)
			r26 = A.ScaleAttr[3]
			r18 = fma(r22, r36, r33)
			r22 = fma(r2, r36, r38)
			r36 = A.ScaleAttr[4]
			r38 = (0.0 - r3)
			r2 = fma(r5, r38, r5)
			r5 = fma(r29, (-2.0), r35)
			r29 = fma(r12, 0, r9)
			r9 = fma(r28, r1, r4)
			r28 = fma(r25, r2, r18)
			r25 = fma(r14, r2, r22)
			r22 = fma(r5, r1, r29)
			r5 = fma(r27, r2, r32)
			r2 = cos(r9)
			r32 = sin(r9)
			r9 = (r1 + D[2][4])
			r1 = cos(r8)
			r27 = fma(r3, 1, r28)
			r28 = sin(r8)
			r8 = fma(r3, 1, r25)
			r25 = fma(r3, 1, r5)
			r5 = A.LocalVecAttr[1]
			r3 = A.LocalVecAttr[2]
			r29 = A.LocalVecAttr[3]
			r14 = (r9 * r9)
			K[14] = sin(r22)
			r18 = (r13 * r27)
			r13 = cos(r22)
			r22 = (r8 * r15)
			r15 = A.LocalPosAttr[1]
			r8 = A.LocalPosAttr[2]
			r27 = A.LocalPosAttr[3]
			r4 = (r25 * r26)
			r26 = (r14 * 0)
			r14 = (r32 * r1)
			r25 = (r2 * r28)
			K[7] = (r22 * D[3][3])
			r22 = (r2 * r1)
			r12 = (r32 * r28)
			K[26] = (r18 * D[3][2])
			r18 = (r26 * 0.5)
			r35 = (r18 * 0)
			r18 = (0.0 - r25)
			K[9] = fma(K[14], r14, r18)
			K[12] = (r1 * r13)
			K[11] = (r4 * D[3][4])
			r4 = (r26 * 0.5)
			r1 = (r4 * (-1))
			K[13] = fma(K[14], r12, r22)
			r4 = (r26 * 0.5)
			r26 = (r4 * 0)
			K[17] = fma(K[14], r22, r12)
			r12 = fma(r9, r5, r35)
			K[21] = (r28 * r13)
			K[27] = (r32 * r13)
			r32 = fma(r9, r3, r1)
			r3 = fma(r9, r29, r26)
			r29 = (0.0 - r14)
			K[29] = fma(K[14], r25, r29)
			r29 = fma(r12, r36, r15)
			r15 = fma(r32, r36, r8)
			r8 = fma(r3, r36, r27)
			K[10] = (r2 * r13)
			r2 = (r29 * D[4][1])
			r13 = (r29 * D[6][1])
			r3 = (r29 * D[5][1])
			r29 = fma(r15, D[4][2], r2)
			r2 = fma(r15, D[5][2], r3)
			r3 = fma(r8, D[4][3], r29)
			r29 = fma(r15, D[6][2], r13)
			r13 = fma(r8, D[5][3], r2)
			K[28] = (r3 + D[4][4])
			r3 = fma(r8, D[6][3], r29)
			K[8] = (r13 + D[5][4])
			K[19] = (r3 + D[6][4])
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
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[7] * r5)
			r5 = (K[26] * r8)
			r8 = (K[9] * r6)
			r9 = (K[11] * r7)
			r7 = fma(K[13], r5, r8)
			r8 = (r6 * K[12])
			r10 = (K[17] * r6)
			r11 = fma(r5, K[21], r8)
			r8 = fma(K[27], r9, r7)
			r7 = (0.0 * r6)
			r6 = fma(r5, K[29], r10)
			r10 = (0.0 - r9)
			r12 = fma(K[14], r10, r11)
			r10 = (0.0 + r8)
			r8 = fma(0.0, r5, r7)
			r7 = fma(K[10], r9, r6)
			r6 = (0.0 + r12)
			r12 = (r10 * K[30])
			r5 = (r10 * K[16])
			r11 = (0.0 + r7)
			r7 = fma(0.0, r9, r8)
			r8 = fma(r6, K[20], r12)
			r12 = (r10 * K[25])
			r10 = fma(r6, K[18], r5)
			r5 = fma(r11, K[24], r8)
			r8 = (r7 + 1.0)
			r7 = fma(r6, K[23], r12)
			r12 = fma(r11, K[22], r10)
			r10 = fma(K[28], r8, r5)
			r5 = fma(r11, K[15], r7)
			r7 = fma(K[8], r8, r12)
			r12 = (r10 * W[0][1])
			r11 = (r10 * W[1][1])
			r6 = fma(K[19], r8, r5)
			r5 = (r10 * W[2][1])
			r8 = fma(r7, W[0][2], r12)
			r12 = fma(r7, W[1][2], r11)
			r11 = (r10 * W[3][1])
			r9 = (r10 * W[11][1])
			r13 = (r10 * W[9][1])
			r14 = fma(r7, W[2][2], r5)
			r5 = fma(r6, W[0][3], r8)
			r8 = fma(r6, W[1][3], r12)
			r12 = fma(r7, W[3][2], r11)
			r11 = (r10 * W[8][1])
			r10 = fma(r7, W[11][2], r9)
			r9 = fma(r6, W[2][3], r14)
			r14 = (r5 + W[0][4])
			r5 = (r8 + W[1][4])
			r8 = fma(r6, W[3][3], r12)
			r12 = fma(r7, W[8][2], r11)
			r11 = fma(r6, W[11][3], r10)
			r10 = (r9 + W[2][4])
			r9 = (r14 * W[7][1])
			r15 = (r14 * W[6][1])
			r14 = (r8 + W[3][4])
			r8 = fma(r6, W[8][3], r12)
			r12 = (r11 + W[11][4])
			r11 = (r10 + 0)
			r3 = r12
			r10 = fma(r5, W[7][2], r9)
			r9 = fma(r5, W[6][2], r15)
			r15 = fma(r7, W[9][2], r13)
			r13 = (r8 + W[8][4])
			r8 = fma(r11, W[7][3], r10)
			r4 = r13
			r13 = fma(r11, W[6][3], r9)
			r9 = fma(r6, W[9][3], r15)
			r15 = fma(r14, W[7][4], r8)
			r8 = fma(r14, W[6][4], r13)
			r13 = (1.0 / r15)
			r15 = (r9 + W[9][4])
			r2 = r15
			r15 = (r8 * r13)
			r13 = (r15 * r12)
			r1 = r13
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

