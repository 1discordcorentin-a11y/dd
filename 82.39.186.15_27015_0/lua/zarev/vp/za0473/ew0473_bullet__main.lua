-- oink.industries
-- lua source: lua/zarev/vp/za0473/ew0473_bullet__main.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48, r49, r50, r51, r52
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
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[3]
			r2 = A.RandomAttr[2]
			r7 = A.ScaleAttr[4]
			r8 = A.LocalPosAttr[1]
			r9 = A.LocalPosAttr[2]
			r10 = A.LocalPosAttr[3]
			r11 = (r4 * 2.0)
			r12 = floor(r11)
			r11 = (r12 < 0.0)
			r13 = (r11 and 1.0 or 0.0)
			r11 = (r3 + 0)
			r14 = (r12 > 0.0)
			r12 = (r14 and 1.0 or 0.0)
			r14 = (r5 * 2.0)
			r15 = floor(r14)
			r14 = (r2 * 2.0)
			r16 = floor(r14)
			r14 = fma(r11, 2.6818183480708075, 0.63999998569488525)
			r17 = fma(r11, 2.6818183480708075, 0.63999998569488525)
			r18 = fma(r11, 2.6818183480708075, 0.63999998569488525)
			r11 = (r3 + (-0.2199999988079071))
			r19 = (r3 + (-0.41999998688697815))
			r20 = fma(1.2000001192092966, r11, 1.2300000190734863)
			r21 = fma(1.2000001192092966, r11, 1.2300000190734863)
			r22 = fma(1.2000001192092966, r11, 1.2300000190734863)
			r11 = fma(0.78571438454851761, r19, 1.4700000286102295)
			r23 = fma(0.78571438454851761, r19, 1.4700000286102295)
			r24 = fma(0.78571438454851761, r19, 1.4700000286102295)
			r19 = A.LocalVecAttr[1]
			r25 = A.LocalVecAttr[2]
			r26 = A.LocalVecAttr[3]
			r27 = (r4 + r2)
			r28 = (r2 + r5)
			r29 = (r4 + r5)
			r30 = (0.0 - r13)
			r13 = (r30 + r12)
			r30 = (r15 < 0.0)
			r12 = (r30 and 1.0 or 0.0)
			r30 = (r3 + (-0.69999998807907104))
			r31 = (r16 < 0.0)
			r32 = (r31 and 1.0 or 0.0)
			r31 = fma(r27, 0.5, (-0.5))
			r27 = (r16 > 0.0)
			r16 = (r27 and 1.0 or 0.0)
			r27 = fma(r28, 0.5, (-0.5))
			r28 = (r15 > 0.0)
			r15 = (r28 and 1.0 or 0.0)
			r28 = fma(r29, 0.5, (-0.5))
			r29 = fma(0.59999980131785868, r30, 1.690000057220459)
			r33 = fma(0.59999980131785868, r30, 1.690000057220459)
			r34 = fma(0.59999980131785868, r30, 1.690000057220459)
			r30 = A.EmtMat1Attr[1]
			r35 = A.EmtMat1Attr[2]
			r36 = A.EmtMat1Attr[3]
			r37 = A.EmtMat1Attr[4]
			r38 = (0.0 - r32)
			r32 = (r38 + r16)
			r16 = (0.0 - r12)
			r12 = (r16 + r15)
			r15 = A.EmtMat2Attr[1]
			r16 = A.EmtMat2Attr[2]
			r38 = A.EmtMat2Attr[3]
			r39 = A.EmtMat2Attr[4]
			r40 = (r1 + D[2][4])
			r41 = (r31 * 0)
			r31 = (r27 * 0)
			r27 = (r28 * 0)
			r28 = A.EmtMat0Attr[1]
			r42 = A.EmtMat0Attr[2]
			r43 = A.EmtMat0Attr[3]
			r44 = A.EmtMat0Attr[4]
			r45 = (r3 >= 0)
			r46 = (r45 and 1.0 or 0.0)
			r45 = (r3 >= 0.2199999988079071)
			r47 = (r45 and 1.0 or 0.0)
			r45 = (r40 * r40)
			r48 = fma(r46, (-0.63999998569488525), 0.63999998569488525)
			r49 = fma(r46, (-0.63999998569488525), 0.63999998569488525)
			r50 = fma(r46, (-0.63999998569488525), 0.63999998569488525)
			r51 = (0.0 - r47)
			r52 = fma(r46, r51, r46)
			r46 = (r45 * 0)
			r45 = fma(r14, r52, r48)
			r48 = fma(r17, r52, r49)
			r17 = fma(r18, r52, r50)
			r52 = fma(r41, 2.0, 0)
			r41 = fma(r31, 2.0, 0)
			r31 = (r46 * 0.5)
			r18 = (r31 * 0)
			r31 = (r46 * 0.5)
			r50 = (r31 * (-1))
			r31 = fma(r27, 2.0, 0)
			r27 = (r3 >= 0.41999998688697815)
			r49 = (r27 and 1.0 or 0.0)
			r27 = (r46 * 0.5)
			r46 = (r27 * 0)
			r27 = fma(r40, r19, r18)
			r18 = fma(r40, r25, r50)
			r25 = fma(r40, r26, r46)
			r26 = (r32 * 0)
			r32 = (r13 * 0)
			r13 = (r12 * 0)
			r12 = fma(r27, r7, r8)
			r8 = fma(r18, r7, r9)
			r18 = fma(r25, r7, r10)
			r10 = A.InitRotateAttr[1]
			r7 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r9 = (0.0 - r49)
			r27 = fma(r47, r9, r47)
			r47 = (r3 >= 0.69999998807907104)
			r9 = (r47 and 1.0 or 0.0)
			r47 = (r12 * r28)
			r28 = (r12 * r30)
			r30 = (r12 * r15)
			r12 = (r41 * r13)
			r15 = fma(r20, r27, r45)
			r20 = fma(r21, r27, r48)
			r48 = fma(r8, r42, r47)
			r42 = fma(r8, r35, r28)
			r35 = fma(r8, r16, r30)
			r8 = fma(r12, (-2.0), r41)
			r41 = (0.0 - r9)
			r12 = fma(r49, r41, r49)
			r49 = fma(r22, r27, r17)
			r17 = fma(r18, r43, r48)
			r43 = (r52 * r26)
			r48 = fma(r18, r36, r42)
			r36 = (r31 * r32)
			r42 = fma(r18, r38, r35)
			r38 = fma(r11, r12, r15)
			K[29] = (r17 + r44)
			r44 = fma(r43, (-2.0), r52)
			K[12] = (r48 + r37)
			r48 = fma(r36, (-2.0), r31)
			r31 = A.ScaleAttr[3]
			K[11] = (r42 + r39)
			r39 = fma(r23, r12, r20)
			r23 = (0.0 - K[29])
			r20 = (r23 + W[17][1])
			r23 = fma(r24, r12, r49)
			r24 = A.ScaleAttr[2]
			r12 = (0.0 - K[12])
			r49 = (r12 + W[17][2])
			r12 = (r3 >= 1)
			r3 = (r12 and 1.0 or 0.0)
			r12 = (0.0 - K[11])
			r42 = (r12 + W[17][3])
			r12 = (r26 * r10)
			r26 = (r20 * r20)
			r36 = (r13 * r7)
			r13 = (r32 * r25)
			r32 = (0.0 - r3)
			r37 = fma(r9, r32, r9)
			r32 = (r4 + (-0.5))
			r4 = fma(r12, (-2.0), r10)
			r12 = fma(r49, r49, r26)
			r26 = fma(r36, (-2.0), r7)
			r36 = (r2 + (-0.5))
			r2 = fma(r29, r37, r38)
			r29 = fma(r33, r37, r39)
			r39 = fma(r34, r37, r23)
			r34 = fma(r42, r42, r12)
			r12 = fma(r13, (-2.0), r25)
			r13 = rsq(r34)
			r25 = (r5 + (-0.5))
			r5 = sqrt(r34)
			r34 = fma(r36, 6.2831854820251465, r26)
			r36 = fma(r3, 1.8700000047683716, r29)
			r29 = fma(r32, 0, r4)
			r32 = fma(r3, 1.8700000047683716, r2)
			r2 = fma(r3, 1.8700000047683716, r39)
			r39 = fma(r25, 0, r12)
			r25 = fma(r8, r1, r34)
			r8 = (r36 * r24)
			r24 = fma(r44, r1, r29)
			r44 = (r2 * r31)
			K[19] = (r42 * r13)
			K[26] = (r20 * r13)
			K[22] = (r49 * r13)
			r49 = fma(r48, r1, r39)
			K[20] = (r8 * D[3][3])
			r8 = (0.0 - W[1][2])
			r48 = (K[19] * r8)
			r8 = (0.0 - W[1][3])
			r1 = (K[26] * r8)
			r8 = (r6 * r32)
			r32 = cos(r24)
			r6 = sin(r24)
			r24 = (0.0 - W[1][3])
			r39 = (0.0 - r48)
			r48 = fma(K[22], r24, r39)
			r24 = cos(r49)
			r39 = (0.0 - W[1][1])
			r13 = (K[22] * r39)
			r39 = (0.0 - W[1][1])
			r20 = (0.0 - r1)
			r1 = fma(K[19], r39, r20)
			K[8] = sin(r49)
			r49 = sin(r25)
			r20 = (r48 * r48)
			r39 = cos(r25)
			r25 = (0.0 - W[1][2])
			r42 = (0.0 - r13)
			r13 = fma(K[26], r25, r42)
			K[31] = (r44 * D[3][4])
			K[25] = (r8 * D[3][2])
			r8 = mn(r5, 3)
			r5 = fma(r1, r1, r20)
			K[24] = (r24 * r32)
			r20 = fma(r13, r13, r5)
			r5 = (r32 * r49)
			r44 = rsq(r20)
			r20 = (r32 * r39)
			r32 = (r6 * r39)
			K[27] = (r24 * r6)
			K[28] = (r24 * r39)
			r39 = (r6 * r49)
			K[9] = (r24 * r49)
			r24 = (0.0 - r5)
			K[7] = fma(K[8], r32, r24)
			K[10] = fma(K[8], r20, r39)
			r24 = (0.0 - r32)
			K[15] = fma(K[8], r5, r24)
			K[14] = (r1 * r44)
			K[13] = (r13 * r44)
			K[16] = (r48 * r44)
			r48 = (K[19] * K[14])
			K[21] = fma(K[8], r39, r20)
			r39 = (K[26] * K[13])
			r20 = (0.0 - r48)
			K[23] = fma(K[22], K[13], r20)
			r20 = (0.0 - r39)
			K[17] = fma(K[19], K[16], r20)
			r20 = (K[22] * K[16])
			r39 = (0.0 - r20)
			K[30] = fma(K[26], K[14], r39)
			K[18] = (r8 * 0.33333333333333331)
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
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, (-1.5), r6)
			r6 = (K[20] * r8)
			r8 = fma(0.5, 0, r5)
			r5 = (K[31] * r7)
			r7 = (K[25] * r8)
			r8 = (0.0 - r6)
			r9 = (K[8] * r8)
			r8 = (r6 * K[24])
			r10 = (r6 * K[27])
			r6 = fma(r7, K[28], r9)
			r9 = fma(r7, K[7], r10)
			r10 = fma(K[9], r5, r6)
			r6 = fma(r7, K[10], r8)
			r8 = fma(K[15], r5, r6)
			r6 = (K[16] * r10)
			r7 = fma(K[21], r5, r9)
			r5 = (K[14] * r10)
			r9 = (K[13] * r10)
			r10 = fma(K[23], r8, r6)
			r6 = fma(K[17], r8, r5)
			r5 = fma(K[26], r7, r10)
			r10 = fma(K[30], r8, r9)
			r9 = fma(K[22], r7, r6)
			r6 = (0.0 + r5)
			r5 = fma(K[19], r7, r10)
			r7 = (0.0 + r9)
			r9 = fma(K[18], r6, K[29])
			r6 = (0.0 + r5)
			r5 = fma(r7, K[18], K[12])
			r7 = (r9 * W[11][1])
			r10 = (r9 * W[10][1])
			r8 = (r9 * W[9][1])
			r11 = (r9 * W[8][1])
			r9 = fma(r6, K[18], K[11])
			r6 = fma(r5, W[11][2], r7)
			r7 = fma(r5, W[10][2], r10)
			r10 = fma(r5, W[9][2], r8)
			r8 = fma(r5, W[8][2], r11)
			r11 = fma(r9, W[11][3], r6)
			r6 = fma(r9, W[10][3], r7)
			r7 = fma(r9, W[9][3], r10)
			r10 = fma(r9, W[8][3], r8)
			r9 = (r11 + W[11][4])
			r11 = (r6 + W[10][4])
			r6 = (r7 + W[9][4])
			r7 = (r10 + W[8][4])
			r3 = r7
			r4 = r6
			r1 = r11
			r2 = r9
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

