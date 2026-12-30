-- oink.industries
-- lua source: lua/zarev/vp/za0434/ew0434_impact__emitter1.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48, r49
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
			r2 = r5
			if r12 then
				r13 = rsq(r8)
				r8 = r13
			else
				r8 = 0
			end
			r13 = r8
			if r9 then
				r14 = rsq(r10)
				r10 = r14
			else
				r10 = 0
			end
			r14 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				r15 = r10
			else
				r15 = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				r16 = r10
			else
				r16 = 0
			end
			if r12 then
				r10 = (r8 * D[8][2])
				r17 = r10
			else
				r17 = 0
			end
			r10 = r17
			if r12 then
				r17 = (r8 * D[9][2])
				r18 = r17
			else
				r18 = 0
			end
			r17 = (r7 + r6)
			r6 = r18
			if r11 then
				r11 = (r5 * D[10][1])
				r2 = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r13 = r11
			end
			r11 = r13
			if (not r12) then
				r11 = 0
			end
			if (not r12) then
				r6 = 0
			end
			if (not r12) then
				r10 = 0
			end
			if (not r9) then
				r14 = 0
			end
			r12 = r14
			if r9 then
				r13 = (r14 * D[8][3])
				r8 = r13
			else
				r8 = 0
			end
			r13 = r8
			if r9 then
				r8 = (r14 * D[9][3])
				r5 = r8
			else
				r5 = 0
			end
			if r9 then
				r8 = (r14 * D[10][3])
				r12 = r8
			end
			if (not r9) then
				r13 = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r8 = A.RandomAttr[3]
			r14 = A.ScaleAttr[4]
			r18 = (r4 + r9)
			r7 = (r9 + r8)
			r19 = (r4 + r8)
			r20 = fma(r18, 0.5, (-0.5))
			r18 = fma(r7, 0.5, (-0.5))
			r7 = fma(r19, 0.5, (-0.5))
			r19 = (r4 * 2.0)
			r21 = floor(r19)
			r19 = (r9 * 2.0)
			r22 = floor(r19)
			r19 = (r3 + (-0.10999999940395355))
			r23 = (r3 + 0)
			r24 = fma(2.2857146506406805, r19, 1.1399999856948853)
			r25 = fma(2.2857146506406805, r19, 1.1399999856948853)
			r26 = fma(2.2857146506406805, r19, 1.1399999856948853)
			r19 = (r8 * 2.0)
			r27 = (r21 < 0.0)
			r28 = (r27 and 1.0 or 0.0)
			r27 = floor(r19)
			r19 = (r22 < 0.0)
			r29 = (r19 and 1.0 or 0.0)
			r19 = (r21 > 0.0)
			r21 = (r19 and 1.0 or 0.0)
			r19 = (r22 > 0.0)
			r22 = (r19 and 1.0 or 0.0)
			r19 = (r3 + (-0.60000002384185791))
			r30 = (0.0 - r28)
			r28 = (r30 + r21)
			r21 = fma(r23, 3.5454544346194616, 0.75)
			r30 = fma(r23, 3.5454544346194616, 0.75)
			r31 = fma(r23, 3.5454544346194616, 0.75)
			r23 = (0.0 - r29)
			r29 = (r23 + r22)
			r23 = (r27 < 0.0)
			r22 = (r23 and 1.0 or 0.0)
			r23 = (r3 + (-0.25))
			r32 = (r3 >= 0)
			r33 = (r32 and 1.0 or 0.0)
			r32 = (r3 >= 0.10999999940395355)
			r34 = (r32 and 1.0 or 0.0)
			r32 = (r27 > 0.0)
			r27 = (r32 and 1.0 or 0.0)
			r32 = fma(0.82500015646220182, r19, 1.8899999856948853)
			r35 = fma(0.82500015646220182, r19, 1.8899999856948853)
			r36 = fma(0.82500015646220182, r19, 1.8899999856948853)
			r19 = (r1 + D[2][4])
			r37 = fma(1.2285711950185507, r23, 1.4600000381469727)
			r38 = fma(1.2285711950185507, r23, 1.4600000381469727)
			r39 = fma(1.2285711950185507, r23, 1.4600000381469727)
			r23 = (0.0 - r22)
			r22 = (r23 + r27)
			r23 = A.LocalVecAttr[1]
			r27 = A.LocalVecAttr[2]
			r40 = A.LocalVecAttr[3]
			r41 = fma(r33, (-0.75), 0.75)
			r42 = fma(r33, (-0.75), 0.75)
			r43 = fma(r33, (-0.75), 0.75)
			r44 = (0.0 - r34)
			r45 = fma(r33, r44, r33)
			r33 = A.LocalPosAttr[1]
			r44 = A.LocalPosAttr[2]
			r46 = A.LocalPosAttr[3]
			r47 = (r1 * (-0.029146317580716615))
			r1 = (r18 * 0)
			r18 = (r7 * 0.01745329238474369)
			r7 = (r20 * 0)
			r20 = exp2(r47)
			r47 = fma(r1, 2.0, 0)
			r1 = fma(r7, 2.0, 0.10471975803375244)
			r7 = fma(r21, r45, r41)
			r41 = fma(r18, 2.0, 0.052359879016876221)
			r18 = ((-0.32192807338953117) * r19)
			r21 = exp2(r18)
			r18 = fma((-4.4814203520994171), r21, 4.4814203520994171)
			r21 = (0.0 - r18)
			r18 = (r21 + r19)
			r21 = (r18 * 5.0000002980232416)
			r18 = (r21 * 0)
			r21 = (r18 * 0)
			r48 = (r18 * 1)
			r49 = (r18 * 0)
			r18 = (r48 * r16)
			r16 = fma(r30, r45, r42)
			r30 = fma(r31, r45, r43)
			r31 = (r48 * r6)
			r6 = (r48 * r5)
			r5 = (r3 >= 0.25)
			r48 = (r5 and 1.0 or 0.0)
			r5 = fma(r21, r15, r18)
			r15 = fma(r20, (-50.000047683761295), 50.000047683761295)
			r20 = (r29 * 0)
			r29 = (r22 * 0)
			r22 = fma(r21, r13, r6)
			r13 = (r28 * 0)
			r28 = fma(r21, r10, r31)
			r31 = fma(r49, r2, r5)
			r2 = (0.0 - r48)
			r5 = fma(r34, r2, r34)
			r34 = ((-0.32192807338953117) * r19)
			r19 = exp2(r34)
			r34 = fma(r19, (-5.0000002980232416), 5.0000002980232416)
			r19 = fma(r49, r11, r28)
			r28 = fma(r34, r23, r31)
			r23 = A.InitRotateAttr[1]
			r31 = A.InitRotateAttr[2]
			r11 = A.InitRotateAttr[3]
			r2 = fma(r49, r12, r22)
			r22 = (r3 >= 0.60000002384185791)
			r12 = (r22 and 1.0 or 0.0)
			r22 = fma(r25, r5, r16)
			r16 = fma(r24, r5, r7)
			r24 = fma(r34, r27, r19)
			r19 = fma(r28, r14, r33)
			r33 = fma(r34, r40, r2)
			r40 = (0.0 - r12)
			r2 = fma(r48, r40, r48)
			r48 = fma(r26, r5, r30)
			r30 = (r47 * r29)
			r5 = fma(r24, r14, r44)
			r44 = (r19 * D[4][1])
			r24 = fma(r33, r14, r46)
			r46 = (r19 * D[5][1])
			r33 = (r19 * D[6][1])
			r19 = fma(r38, r2, r22)
			r22 = (r1 * r20)
			r38 = fma(r5, D[4][2], r44)
			r44 = fma(r37, r2, r16)
			r16 = fma(r5, D[5][2], r46)
			r46 = fma(r5, D[6][2], r33)
			r33 = fma(r39, r2, r48)
			r48 = A.ScaleAttr[3]
			r39 = fma(r22, (-2.0), r1)
			r22 = fma(r24, D[4][3], r38)
			r38 = (r20 * r23)
			r20 = fma(r24, D[5][3], r16)
			r16 = (r41 * r13)
			r1 = fma(r30, (-2.0), r47)
			r30 = A.ScaleAttr[2]
			r47 = (r29 * r31)
			K[20] = (r22 + D[4][4])
			r22 = fma(r38, (-2.0), r23)
			r38 = (r3 >= 1)
			r3 = (r38 and 1.0 or 0.0)
			r38 = fma(r24, D[6][3], r46)
			K[16] = (r20 + D[5][4])
			r20 = fma(r16, (-2.0), r41)
			r16 = (0.0 - K[20])
			r41 = (r16 + W[17][1])
			r16 = (r4 + (-0.5))
			r4 = (0.0 - r3)
			r46 = fma(r12, r4, r12)
			K[21] = (r38 + D[6][4])
			r38 = (0.0 - K[16])
			r12 = (r38 + W[17][2])
			r38 = fma(r47, (-2.0), r31)
			r31 = (r41 * r41)
			r47 = (r13 * r11)
			r13 = fma(r32, r46, r44)
			r44 = (0.0 - K[21])
			r32 = (r44 + W[17][3])
			r44 = fma(r35, r46, r19)
			r19 = fma(r36, r46, r33)
			r46 = fma(r12, r12, r31)
			r31 = (r9 + (-0.5))
			r9 = fma(r3, 2.2200000286102295, r13)
			r13 = fma(r16, 6.2831854820251465, r22)
			r16 = fma(r47, (-2.0), r11)
			r47 = (r8 + (-0.5))
			r8 = fma(r32, r32, r46)
			r46 = fma(r31, 0, r38)
			r31 = rsq(r8)
			r38 = (r17 * r9)
			r17 = sqrt(r8)
			r8 = fma(r39, r15, r13)
			r39 = fma(r3, 2.2200000286102295, r44)
			r44 = fma(r3, 2.2200000286102295, r19)
			r3 = fma(r47, 0, r16)
			r16 = fma(r1, r15, r46)
			K[19] = (r38 * D[3][2])
			r38 = (r39 * r30)
			r30 = sin(r8)
			r39 = (r44 * r48)
			K[23] = (r32 * r31)
			r32 = cos(r16)
			r44 = sin(r16)
			K[27] = (r41 * r31)
			K[14] = (r12 * r31)
			r12 = cos(r8)
			r8 = fma(r20, r15, r3)
			K[31] = (r39 * D[3][4])
			r39 = (0.0 - W[1][2])
			r15 = (K[23] * r39)
			K[10] = (r38 * D[3][3])
			r38 = (0.0 - W[1][3])
			r39 = (K[27] * r38)
			r38 = (0.0 - W[1][1])
			r20 = (K[14] * r38)
			r38 = cos(r8)
			r3 = (0.0 - W[1][3])
			r31 = (0.0 - r15)
			r15 = fma(K[14], r3, r31)
			r3 = sin(r8)
			r8 = (0.0 - W[1][1])
			r31 = (0.0 - r39)
			r39 = fma(K[23], r8, r31)
			r8 = (0.0 - W[1][2])
			r31 = (0.0 - r20)
			r20 = fma(K[27], r8, r31)
			r8 = (r30 * r32)
			r31 = (r30 * r44)
			r41 = (r15 * r15)
			r16 = (r12 * r44)
			r48 = (r12 * r32)
			r1 = fma(r39, r39, r41)
			K[25] = (r38 * r30)
			K[26] = (r38 * r12)
			K[28] = (r38 * r32)
			K[7] = (0.0 - r3)
			r32 = (0.0 - r16)
			K[9] = fma(r3, r8, r32)
			r32 = fma(r20, r20, r1)
			r1 = rsq(r32)
			K[29] = fma(r3, r48, r31)
			K[11] = (r38 * r44)
			r38 = (0.0 - r8)
			K[12] = fma(r3, r16, r38)
			K[13] = fma(r3, r31, r48)
			r3 = mn(r17, 3)
			K[15] = (r39 * r1)
			K[18] = (r15 * r1)
			K[17] = (r20 * r1)
			K[22] = (r3 * 0.33333333333333331)
			r3 = (K[23] * K[15])
			r20 = (K[27] * K[17])
			r1 = (K[14] * K[18])
			r15 = (0.0 - r3)
			K[30] = fma(K[14], K[17], r15)
			r15 = (0.0 - r20)
			K[24] = fma(K[23], K[18], r15)
			r15 = (0.0 - r1)
			K[8] = fma(K[27], K[15], r15)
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[19] * r6)
			r6 = (K[31] * r7)
			r7 = (K[10] * r8)
			r8 = (r7 * K[7])
			r9 = (r7 * K[25])
			r10 = (r7 * K[26])
			r7 = fma(r5, K[28], r8)
			r8 = fma(r5, K[9], r9)
			r9 = fma(r5, K[29], r10)
			r5 = fma(K[11], r6, r7)
			r7 = fma(K[12], r6, r9)
			r9 = fma(K[13], r6, r8)
			r8 = (K[18] * r5)
			r6 = (K[15] * r5)
			r10 = (K[17] * r5)
			r5 = fma(K[30], r7, r8)
			r8 = fma(K[24], r7, r6)
			r6 = fma(K[8], r7, r10)
			r10 = fma(K[27], r9, r5)
			r5 = fma(K[14], r9, r8)
			r8 = (0.0 + r10)
			r10 = (0.0 + r5)
			r5 = fma(K[23], r9, r6)
			r6 = fma(r8, K[22], K[20])
			r8 = fma(r10, K[22], K[16])
			r10 = (0.0 + r5)
			r5 = (r6 * W[0][1])
			r9 = (r6 * W[1][1])
			r7 = fma(r10, K[22], K[21])
			r10 = (r6 * W[2][1])
			r11 = fma(r8, W[0][2], r5)
			r5 = fma(r8, W[1][2], r9)
			r9 = fma(r8, W[2][2], r10)
			r10 = fma(r7, W[0][3], r11)
			r11 = (r6 * W[3][1])
			r12 = fma(r7, W[1][3], r5)
			r5 = fma(r7, W[2][3], r9)
			r9 = (r10 + W[0][4])
			r10 = fma(r8, W[3][2], r11)
			r11 = (r12 + W[1][4])
			r12 = (r5 + W[2][4])
			r5 = (r9 * W[7][1])
			r13 = fma(r7, W[3][3], r10)
			r10 = (r12 + 0)
			r12 = fma(r11, W[7][2], r5)
			r5 = (r9 * W[6][1])
			r9 = (r6 * W[11][1])
			r14 = (r6 * W[9][1])
			r15 = (r6 * W[8][1])
			r6 = (r13 + W[3][4])
			r13 = fma(r10, W[7][3], r12)
			r12 = fma(r11, W[6][2], r5)
			r11 = fma(r8, W[11][2], r9)
			r9 = fma(r8, W[9][2], r14)
			r14 = fma(r8, W[8][2], r15)
			r15 = fma(r6, W[7][4], r13)
			r13 = fma(r10, W[6][3], r12)
			r10 = (1.0 / r15)
			r15 = fma(r7, W[11][3], r11)
			r11 = fma(r7, W[9][3], r9)
			r9 = fma(r7, W[8][3], r14)
			r7 = fma(r6, W[6][4], r13)
			r6 = (r15 + W[11][4])
			r3 = r6
			r15 = (r11 + W[9][4])
			r11 = (r7 * r10)
			r2 = r15
			r15 = (r9 + W[8][4])
			r4 = r15
			r15 = (r11 * r6)
			r1 = r15
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

