-- oink.industries
-- lua source: lua/zarev/vp/za0473/ew0473_bullet__ring_child.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46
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
			r9 = (r10 * 0)
			r10 = (r8 * 0)
			r8 = (r5 * 2.0)
			r12 = (r7 * 0)
			r7 = floor(r8)
			r8 = (r1 + D[2][4])
			r13 = (r11 < 0.0)
			r14 = (r13 and 1.0 or 0.0)
			r13 = (r11 > 0.0)
			r11 = (r13 and 1.0 or 0.0)
			r13 = (r3 + (-0.28999999165534973))
			r15 = (r2 * 2.0)
			r16 = (r3 + (-0.5))
			r17 = floor(r15)
			r15 = (r7 < 0.0)
			r18 = (r15 and 1.0 or 0.0)
			r15 = fma(1.1904761431709188, r13, 0.77999997138977051)
			r19 = fma(1.1904761431709188, r13, 0.77999997138977051)
			r20 = fma(1.1904761431709188, r13, 0.77999997138977051)
			r13 = (r7 > 0.0)
			r7 = (r13 and 1.0 or 0.0)
			r13 = (0.0 - r14)
			r14 = (r13 + r11)
			r11 = (r3 + (-0.73000001907348633))
			r13 = fma(0.60869553949973576, r16, 1.0299999713897705)
			r21 = fma(0.60869553949973576, r16, 1.0299999713897705)
			r22 = fma(0.60869553949973576, r16, 1.0299999713897705)
			r16 = (0.0 - r18)
			r18 = (r16 + r7)
			r16 = fma(0.22222246750884356, r11, 1.1699999570846558)
			r7 = (r3 + 0)
			r23 = (r3 >= 0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = fma(0.22222246750884356, r11, 1.1699999570846558)
			r25 = (r14 * 0)
			r14 = (r17 < 0.0)
			r26 = (r14 and 1.0 or 0.0)
			r14 = fma(r7, 1.2413792926264429, 0.41999998688697815)
			r27 = (r17 > 0.0)
			r17 = (r27 and 1.0 or 0.0)
			r27 = fma(r24, (-0.41999998688697815), 0.41999998688697815)
			r28 = fma(r7, 1.2413792926264429, 0.41999998688697815)
			r29 = fma(r7, 1.2413792926264429, 0.41999998688697815)
			r7 = fma(0.22222246750884356, r11, 1.1699999570846558)
			r11 = (0.0 - r26)
			r26 = (r11 + r17)
			r17 = (r3 >= 0.28999999165534973)
			r11 = (r17 and 1.0 or 0.0)
			r17 = A.ScaleAttr[2]
			r30 = fma(r24, (-0.41999998688697815), 0.41999998688697815)
			r31 = (r3 >= 0.5)
			r32 = (r31 and 1.0 or 0.0)
			r31 = fma(r24, (-0.41999998688697815), 0.41999998688697815)
			r33 = (0.0 - r11)
			r34 = fma(r24, r33, r24)
			r24 = (r26 * 0)
			r26 = A.ScaleAttr[4]
			r33 = (0.0 - r32)
			r35 = fma(r11, r33, r11)
			r33 = fma(r14, r34, r27)
			r14 = fma(r28, r34, r31)
			r28 = A.InitRotateAttr[1]
			r31 = A.InitRotateAttr[2]
			r27 = A.InitRotateAttr[3]
			r11 = fma(r9, 2.0, 0)
			r9 = fma(r10, 2.0, 0)
			r10 = fma(r12, 2.0, 0)
			r12 = fma(r29, r34, r30)
			r34 = A.ScaleAttr[3]
			r30 = (r3 >= 0.73000001907348633)
			r29 = (r30 and 1.0 or 0.0)
			r30 = (r18 * 0)
			r18 = fma(r15, r35, r33)
			r33 = A.LocalVecAttr[1]
			r15 = A.LocalVecAttr[2]
			r36 = A.LocalVecAttr[3]
			r37 = fma(r19, r35, r14)
			r14 = A.LocalPosAttr[1]
			r19 = A.LocalPosAttr[2]
			r38 = A.LocalPosAttr[3]
			r39 = (0.0 - r29)
			r40 = fma(r32, r39, r32)
			r39 = fma(r20, r35, r12)
			r35 = (r11 * r30)
			r12 = (r10 * r24)
			r20 = (r3 >= 1)
			r3 = (r20 and 1.0 or 0.0)
			r20 = fma(r13, r40, r18)
			r18 = A.EmtMat2Attr[1]
			r13 = A.EmtMat2Attr[2]
			r32 = A.EmtMat2Attr[3]
			r41 = A.EmtMat2Attr[4]
			r42 = fma(r21, r40, r37)
			r37 = fma(r22, r40, r39)
			r40 = fma(r35, (-2.0), r11)
			r35 = A.EmtMat1Attr[1]
			r11 = A.EmtMat1Attr[2]
			r39 = A.EmtMat1Attr[3]
			r22 = A.EmtMat1Attr[4]
			r21 = fma(r12, (-2.0), r10)
			r10 = A.EmtMat0Attr[1]
			r12 = A.EmtMat0Attr[2]
			r43 = A.EmtMat0Attr[3]
			r44 = A.EmtMat0Attr[4]
			r45 = (r24 * r31)
			r24 = (r30 * r28)
			r30 = (0.0 - r3)
			r46 = fma(r29, r30, r29)
			r29 = (r9 * r25)
			r30 = (r25 * r27)
			r25 = fma(r45, (-2.0), r31)
			r45 = fma(r24, (-2.0), r28)
			r24 = fma(r23, r46, r20)
			r23 = fma(r29, (-2.0), r9)
			r29 = fma(r30, (-2.0), r27)
			r30 = fma(r16, r46, r42)
			r16 = fma(r7, r46, r37)
			r46 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = (r5 + (-0.5))
			r5 = (r8 * (-0.029146317580716615))
			r37 = exp2(r5)
			r5 = fma((-49.498363421199251), r37, 49.498363421199251)
			r37 = (0.0 - r5)
			r5 = (r8 + r37)
			r37 = (r5 * 50.000047683761295)
			r5 = (r37 * 0)
			r37 = (r5 * 0)
			r7 = (r5 * 0)
			r42 = (r5 * 1)
			r5 = (r8 * (-0.029146317580716615))
			r8 = exp2(r5)
			r5 = fma(r8, (-50.000047683761295), 50.000047683761295)
			r8 = fma(r4, 0, r29)
			r4 = fma(r2, 0, r25)
			r25 = fma(r5, r33, r37)
			r33 = fma(r5, r15, r7)
			r15 = fma(r5, r36, r42)
			r36 = fma(r3, 1.2300000190734863, r24)
			r24 = fma(r3, 1.2300000190734863, r30)
			r30 = fma(r46, 0, r45)
			r45 = fma(r25, r26, r14)
			r25 = fma(r33, r26, r19)
			r33 = fma(r15, r26, r38)
			r26 = (r6 * r36)
			r36 = (r24 * r17)
			r24 = fma(r23, r1, r8)
			r23 = (r45 * r18)
			r18 = (r45 * r35)
			r35 = (r45 * r10)
			r45 = fma(r40, r1, r30)
			r30 = fma(r21, r1, r4)
			r1 = fma(r25, r13, r23)
			r13 = cos(r24)
			r23 = fma(r25, r11, r18)
			r18 = fma(r25, r12, r35)
			K[17] = (r26 * D[3][2])
			K[16] = (r36 * D[3][3])
			r36 = fma(r3, 1.2300000190734863, r16)
			r16 = fma(r33, r39, r23)
			r39 = cos(r45)
			r23 = sin(r45)
			r45 = fma(r33, r43, r18)
			r43 = cos(r30)
			r18 = sin(r30)
			r30 = (r36 * r34)
			r34 = sin(r24)
			K[8] = (r16 + r22)
			r22 = fma(r33, r32, r1)
			K[11] = (r45 + r44)
			K[22] = (r30 * D[3][4])
			K[13] = (r13 * r39)
			K[12] = (r13 * r23)
			K[7] = (r22 + r41)
			r41 = (r39 * r43)
			r22 = (r39 * r18)
			r39 = (0.0 - W[17][1])
			r30 = (K[11] + r39)
			r39 = (r23 * r43)
			r44 = (r23 * r18)
			K[20] = (r13 * r43)
			K[14] = (r13 * r18)
			K[15] = (0.0 - r34)
			r13 = (0.0 - W[17][2])
			r18 = (K[8] + r13)
			r13 = (r30 * r30)
			K[21] = fma(r34, r41, r44)
			r30 = (0.0 - W[17][3])
			r43 = (K[7] + r30)
			r30 = fma(r18, r18, r13)
			r13 = (0.0 - r22)
			K[19] = fma(r34, r39, r13)
			r13 = (0.0 - r39)
			K[18] = fma(r34, r22, r13)
			r13 = fma(r43, r43, r30)
			K[10] = fma(r34, r44, r41)
			r41 = sqrt(r13)
			r13 = mn(r41, 3)
			K[9] = (r13 * 0.33333333333333331)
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[16] * r5)
			r5 = (K[17] * r8)
			r8 = (r6 * K[15])
			r9 = (K[22] * r7)
			r7 = (r6 * K[13])
			r10 = fma(r5, K[20], r8)
			r8 = (r6 * K[12])
			r6 = fma(r5, K[21], r7)
			r7 = fma(K[14], r9, r10)
			r10 = fma(r5, K[19], r8)
			r5 = fma(K[18], r9, r6)
			r6 = (r7 * W[12][1])
			r8 = (r7 * W[13][1])
			r11 = fma(K[10], r9, r10)
			r10 = fma(r5, W[12][2], r6)
			r6 = (r7 * W[14][1])
			r7 = fma(r11, W[12][3], r10)
			r10 = fma(r5, W[13][2], r8)
			r8 = fma(r5, W[14][2], r6)
			r5 = (r7 + W[12][4])
			r7 = fma(r11, W[13][3], r10)
			r10 = fma(r11, W[14][3], r8)
			r11 = fma(r5, K[9], K[11])
			r5 = (r7 + W[13][4])
			r7 = (r10 + W[14][4])
			r10 = (r11 * W[11][1])
			r8 = (r11 * W[10][1])
			r6 = (r11 * W[9][1])
			r9 = fma(r5, K[9], K[8])
			r5 = (r11 * W[8][1])
			r11 = fma(r7, K[9], K[7])
			r7 = fma(r9, W[11][2], r10)
			r10 = fma(r9, W[10][2], r8)
			r8 = fma(r9, W[9][2], r6)
			r6 = fma(r9, W[8][2], r5)
			r5 = fma(r11, W[11][3], r7)
			r7 = fma(r11, W[10][3], r10)
			r10 = fma(r11, W[9][3], r8)
			r8 = fma(r11, W[8][3], r6)
			r11 = (r5 + W[11][4])
			r5 = (r7 + W[10][4])
			r7 = (r10 + W[9][4])
			r10 = (r8 + W[8][4])
			r3 = r10
			r4 = r7
			r1 = r5
			r2 = r11
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

