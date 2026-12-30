-- oink.industries
-- lua source: lua/zarev/vp/za0094/ew0094_bullet__ring_02_copy1.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47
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
			r5 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r7 = (r4 + r5)
			r8 = (r5 + r2)
			r9 = (r4 + r2)
			r10 = fma(r7, 0.5, (-0.5))
			r7 = fma(r8, 0.5, (-0.5))
			r8 = fma(r9, 0.5, (-0.5))
			r9 = (r4 * 2.0)
			r11 = floor(r9)
			r9 = (r5 * 2.0)
			r12 = floor(r9)
			r9 = (r11 < 0.0)
			r13 = (r9 and 1.0 or 0.0)
			r9 = (r2 * 2.0)
			r14 = (r3 + (-0.37000000476837158))
			r15 = floor(r9)
			r9 = (r11 > 0.0)
			r11 = (r9 and 1.0 or 0.0)
			r9 = (r3 + (-0.18000000715255737))
			r16 = (r3 + 0)
			r17 = fma(1, r14, 3.0999999046325684)
			r18 = (r12 < 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = (0.0 - r13)
			r13 = (r18 + r11)
			r18 = (r12 > 0.0)
			r12 = (r18 and 1.0 or 0.0)
			r18 = (r3 + (-0.62000000476837158))
			r11 = fma(2.5789474509759636, r9, 2.6099998950958252)
			r20 = fma(2.5789474509759636, r9, 2.6099998950958252)
			r21 = (r15 < 0.0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = fma(2.5789474509759636, r9, 2.6099998950958252)
			r9 = (r15 > 0.0)
			r15 = (r9 and 1.0 or 0.0)
			r9 = fma(1, r14, 3.0999999046325684)
			r23 = fma(1, r14, 3.0999999046325684)
			r14 = fma(0.57894745097596334, r18, 3.3499999046325684)
			r24 = (r3 >= 0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = (0.0 - r22)
			r22 = (r24 + r15)
			r15 = fma(r16, 14.499998841020842, 0)
			r24 = fma(r16, 14.499998841020842, 0)
			r26 = fma(r16, 14.499998841020842, 0)
			r16 = fma(0.57894745097596334, r18, 3.3499999046325684)
			r27 = fma(0.57894745097596334, r18, 3.3499999046325684)
			r18 = fma(r25, 0, 0)
			r28 = fma(r25, 0, 0)
			r29 = fma(r25, 0, 0)
			r30 = (r3 >= 0.18000000715255737)
			r31 = (r30 and 1.0 or 0.0)
			r30 = (0.0 - r19)
			r19 = (r30 + r12)
			r12 = (r3 >= 0.37000000476837158)
			r30 = (r12 and 1.0 or 0.0)
			r12 = A.ScaleAttr[2]
			r32 = (0.0 - r31)
			r33 = fma(r25, r32, r25)
			r32 = (r10 * 0)
			r10 = (r7 * 0)
			r7 = (r8 * 0)
			r8 = (0.0 - r30)
			r25 = fma(r31, r8, r31)
			r31 = (r22 * 0)
			r22 = A.ScaleAttr[4]
			r8 = fma(r15, r33, r18)
			r18 = fma(r24, r33, r28)
			r28 = A.InitRotateAttr[1]
			r24 = A.InitRotateAttr[2]
			r15 = A.InitRotateAttr[3]
			r34 = fma(r32, 2.0, 0)
			r32 = fma(r10, 2.0, 0)
			r10 = fma(r7, 2.0, 0)
			r7 = fma(r26, r33, r29)
			r33 = A.ScaleAttr[3]
			r29 = (r3 >= 0.62000000476837158)
			r26 = (r29 and 1.0 or 0.0)
			r29 = (r19 * 0)
			r19 = fma(r11, r25, r8)
			r8 = A.LocalVecAttr[1]
			r11 = A.LocalVecAttr[2]
			r35 = A.LocalVecAttr[3]
			r36 = fma(r20, r25, r18)
			r20 = A.LocalPosAttr[1]
			r18 = A.LocalPosAttr[2]
			r37 = A.LocalPosAttr[3]
			r38 = (0.0 - r26)
			r39 = fma(r30, r38, r30)
			r30 = (r13 * 0)
			r13 = (r32 * r31)
			r38 = fma(r21, r25, r7)
			r25 = (r34 * r29)
			r21 = fma(r17, r39, r19)
			r17 = A.EmtMat2Attr[1]
			r19 = A.EmtMat2Attr[2]
			r7 = A.EmtMat2Attr[3]
			r40 = A.EmtMat2Attr[4]
			r41 = fma(r9, r39, r36)
			r9 = fma(r13, (-2.0), r32)
			r13 = (r3 >= 1)
			r3 = (r13 and 1.0 or 0.0)
			r13 = fma(r23, r39, r38)
			r38 = fma(r25, (-2.0), r34)
			r25 = A.EmtMat1Attr[1]
			r34 = A.EmtMat1Attr[2]
			r23 = A.EmtMat1Attr[3]
			r39 = A.EmtMat1Attr[4]
			r32 = (r1 + D[2][4])
			r36 = A.EmtMat0Attr[1]
			r42 = A.EmtMat0Attr[2]
			r43 = A.EmtMat0Attr[3]
			r44 = A.EmtMat0Attr[4]
			r45 = (r31 * r24)
			r31 = (r10 * r30)
			r46 = (0.0 - r3)
			r47 = fma(r26, r46, r26)
			r46 = (r29 * r28)
			r29 = (r30 * r15)
			r30 = fma(r45, (-2.0), r24)
			r45 = fma(r31, (-2.0), r10)
			r31 = fma(r16, r47, r21)
			r16 = fma(r14, r47, r41)
			r14 = fma(r27, r47, r13)
			r27 = fma(r46, (-2.0), r28)
			r46 = fma(r29, (-2.0), r15)
			r29 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = (r5 + (-0.5))
			r5 = (r32 * (-0.32192807338953117))
			r15 = exp2(r5)
			r5 = fma((-4.4814203520994171), r15, 4.4814203520994171)
			r15 = (0.0 - r5)
			r5 = (r32 + r15)
			r15 = (r5 * 5.0000002980232416)
			r5 = (r15 * 0)
			r15 = (r5 * 0)
			r28 = (r5 * 0)
			r47 = (r5 * 1)
			r5 = (r32 * (-0.32192807338953117))
			r32 = exp2(r5)
			r5 = fma(r32, (-5.0000002980232416), 5.0000002980232416)
			r32 = fma(r4, 0, r46)
			r4 = fma(r5, r8, r15)
			r8 = fma(r5, r11, r28)
			r28 = fma(r5, r35, r47)
			r5 = fma(r29, 0, r27)
			r29 = fma(r2, 0, r30)
			r2 = fma(r3, 3.5699999332427979, r31)
			r31 = fma(r4, r22, r20)
			r20 = fma(r8, r22, r18)
			r18 = fma(r28, r22, r37)
			r28 = fma(r3, 3.5699999332427979, r16)
			r16 = fma(r45, r1, r32)
			r45 = fma(r38, r1, r5)
			r38 = (r31 * r17)
			r17 = (r31 * r36)
			r36 = (r31 * r25)
			r31 = fma(r9, r1, r29)
			r29 = (r6 * r2)
			r2 = (r28 * r12)
			r28 = fma(r20, r19, r38)
			r38 = fma(r20, r42, r17)
			r42 = fma(r20, r34, r36)
			r20 = fma(r3, 3.5699999332427979, r14)
			K[14] = (r29 * D[3][2])
			r29 = cos(r16)
			r14 = fma(r18, r7, r28)
			r28 = sin(r45)
			r7 = cos(r45)
			r45 = fma(r18, r43, r38)
			r38 = sin(r16)
			K[7] = (r2 * D[3][3])
			r2 = cos(r31)
			r16 = fma(r18, r23, r42)
			r42 = sin(r31)
			r31 = (r20 * r33)
			K[9] = (r14 + r40)
			K[20] = (r45 + r44)
			K[12] = (r16 + r39)
			K[17] = (r31 * D[3][4])
			K[16] = (r29 * r28)
			r31 = (0.0 - W[17][1])
			r39 = (K[20] + r31)
			K[13] = (0.0 - r38)
			r31 = (r28 * r2)
			r16 = (r28 * r42)
			r28 = (r7 * r2)
			K[8] = (r29 * r2)
			K[19] = (r29 * r7)
			r2 = (0.0 - W[17][2])
			r44 = (K[12] + r2)
			r2 = (r39 * r39)
			r39 = (r7 * r42)
			K[15] = (r29 * r42)
			K[10] = fma(r38, r28, r16)
			r42 = fma(r44, r44, r2)
			r44 = (0.0 - W[17][3])
			r2 = (K[9] + r44)
			r44 = (0.0 - r39)
			K[22] = fma(r38, r31, r44)
			r44 = (0.0 - r31)
			K[18] = fma(r38, r39, r44)
			r44 = fma(r2, r2, r42)
			K[21] = fma(r38, r16, r28)
			r28 = sqrt(r44)
			r44 = mn(r28, 2)
			K[11] = (r44 * 0.5)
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, (-1), r6)
			r6 = (K[14] * r8)
			r8 = (K[7] * r5)
			r5 = (r8 * K[13])
			r9 = (K[17] * r7)
			r7 = fma(r6, K[8], r5)
			r5 = (r8 * K[19])
			r10 = (r8 * K[16])
			r8 = fma(r6, K[10], r5)
			r5 = fma(K[15], r9, r7)
			r7 = fma(r6, K[22], r10)
			r10 = fma(K[18], r9, r8)
			r8 = (r5 * W[12][1])
			r6 = (r5 * W[13][1])
			r11 = fma(K[21], r9, r7)
			r9 = fma(r10, W[12][2], r8)
			r8 = (r5 * W[14][1])
			r5 = fma(r10, W[13][2], r6)
			r6 = fma(r11, W[12][3], r9)
			r9 = fma(r10, W[14][2], r8)
			r10 = fma(r11, W[13][3], r5)
			r5 = (r6 + W[12][4])
			r6 = fma(r11, W[14][3], r9)
			r11 = (r10 + W[13][4])
			r10 = fma(r5, K[11], K[20])
			r5 = (r6 + W[14][4])
			r6 = fma(r11, K[11], K[12])
			r11 = (r10 * W[0][1])
			r9 = fma(r5, K[11], K[9])
			r5 = (r10 * W[1][1])
			r8 = (r10 * W[2][1])
			r7 = fma(r6, W[0][2], r11)
			r11 = (r10 * W[9][1])
			r12 = (r10 * W[8][1])
			r13 = fma(r6, W[1][2], r5)
			r5 = fma(r6, W[2][2], r8)
			r8 = fma(r9, W[0][3], r7)
			r7 = (r10 * W[3][1])
			r14 = fma(r6, W[9][2], r11)
			r11 = fma(r9, W[1][3], r13)
			r13 = fma(r9, W[2][3], r5)
			r5 = (r8 + W[0][4])
			r8 = fma(r6, W[3][2], r7)
			r7 = fma(r9, W[9][3], r14)
			r14 = (r11 + W[1][4])
			r11 = (r13 + W[2][4])
			r13 = (r5 * W[7][1])
			r15 = fma(r9, W[3][3], r8)
			r8 = (r5 * W[6][1])
			r5 = (r7 + W[9][4])
			r7 = (r11 + 0.20000000298023224)
			r11 = fma(r14, W[7][2], r13)
			r13 = (r15 + W[3][4])
			r15 = fma(r14, W[6][2], r8)
			r14 = (r10 * W[11][1])
			r10 = fma(r7, W[7][3], r11)
			r11 = fma(r7, W[6][3], r15)
			r7 = fma(r6, W[11][2], r14)
			r14 = fma(r6, W[8][2], r12)
			r12 = fma(r13, W[7][4], r10)
			r10 = (1.0 / r12)
			r12 = fma(r13, W[6][4], r11)
			r13 = fma(r9, W[11][3], r7)
			r7 = fma(r9, W[8][3], r14)
			r9 = (r13 + W[11][4])
			r13 = (r7 + W[8][4])
			r7 = (r12 * r10)
			r2 = r13
			r3 = r5
			r5 = (r7 * r9)
			r1 = r5
			r4 = r9
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

