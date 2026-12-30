-- oink.industries
-- lua source: lua/zarev/vp/za0094/ew0094_bullet__ring_02.lua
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
			r14 = (r11 > 0.0)
			r11 = (r14 and 1.0 or 0.0)
			r14 = floor(r9)
			r9 = (r3 + (-0.28999999165534973))
			r15 = (r3 + 0)
			r16 = (0.0 - r13)
			r13 = (r16 + r11)
			r11 = (r3 + (-0.5))
			r16 = (r12 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = fma(1.1904761431709188, r9, 0.77999997138977051)
			r18 = (r12 > 0.0)
			r12 = (r18 and 1.0 or 0.0)
			r18 = (r3 + (-0.73000001907348633))
			r19 = fma(1.1904761431709188, r9, 0.77999997138977051)
			r20 = fma(1.1904761431709188, r9, 0.77999997138977051)
			r9 = (r14 < 0.0)
			r21 = (r9 and 1.0 or 0.0)
			r9 = fma(r15, 2.6896551511517313, 0)
			r22 = (r14 > 0.0)
			r14 = (r22 and 1.0 or 0.0)
			r22 = fma(r15, 2.6896551511517313, 0)
			r23 = fma(r15, 2.6896551511517313, 0)
			r15 = fma(0.60869553949973576, r11, 1.0299999713897705)
			r24 = fma(0.60869553949973576, r11, 1.0299999713897705)
			r25 = fma(0.60869553949973576, r11, 1.0299999713897705)
			r11 = fma(0.22222246750884356, r18, 1.1699999570846558)
			r26 = fma(0.22222246750884356, r18, 1.1699999570846558)
			r27 = (0.0 - r21)
			r21 = (r27 + r14)
			r14 = (r3 >= 0)
			r27 = (r14 and 1.0 or 0.0)
			r14 = (r3 >= 0.28999999165534973)
			r28 = (r14 and 1.0 or 0.0)
			r14 = fma(0.22222246750884356, r18, 1.1699999570846558)
			r18 = fma(r27, 0, 0)
			r29 = fma(r27, 0, 0)
			r30 = A.ScaleAttr[2]
			r31 = fma(r27, 0, 0)
			r32 = (0.0 - r28)
			r33 = fma(r27, r32, r27)
			r27 = (0.0 - r17)
			r17 = (r27 + r12)
			r27 = (r3 >= 0.5)
			r12 = (r27 and 1.0 or 0.0)
			r27 = (r10 * 0)
			r10 = (r8 * 0)
			r8 = (r7 * 0)
			r7 = fma(r9, r33, r18)
			r18 = fma(r22, r33, r29)
			r22 = (0.0 - r12)
			r29 = fma(r28, r22, r28)
			r22 = A.InitRotateAttr[1]
			r28 = A.InitRotateAttr[2]
			r9 = A.InitRotateAttr[3]
			r32 = fma(r27, 2.0, 0)
			r27 = fma(r10, 2.0, 0)
			r10 = fma(r8, 2.0, 0)
			r8 = fma(r23, r33, r31)
			r23 = A.ScaleAttr[3]
			r33 = (r21 * 0)
			r21 = A.ScaleAttr[4]
			r31 = (r3 >= 0.73000001907348633)
			r34 = (r31 and 1.0 or 0.0)
			r31 = (r17 * 0)
			r17 = fma(r16, r29, r7)
			r7 = A.LocalVecAttr[1]
			r16 = A.LocalVecAttr[2]
			r35 = A.LocalVecAttr[3]
			r36 = fma(r19, r29, r18)
			r19 = A.LocalPosAttr[1]
			r18 = A.LocalPosAttr[2]
			r37 = A.LocalPosAttr[3]
			r38 = (0.0 - r34)
			r39 = fma(r12, r38, r12)
			r12 = (r13 * 0)
			r13 = (r10 * r33)
			r38 = fma(r20, r29, r8)
			r29 = (r32 * r31)
			r20 = fma(r15, r39, r17)
			r17 = A.EmtMat2Attr[1]
			r15 = A.EmtMat2Attr[2]
			r8 = A.EmtMat2Attr[3]
			r40 = A.EmtMat2Attr[4]
			r41 = fma(r24, r39, r36)
			r24 = fma(r13, (-2.0), r10)
			r13 = (r3 >= 1)
			r3 = (r13 and 1.0 or 0.0)
			r13 = fma(r25, r39, r38)
			r25 = fma(r29, (-2.0), r32)
			r32 = A.EmtMat1Attr[1]
			r29 = A.EmtMat1Attr[2]
			r38 = A.EmtMat1Attr[3]
			r39 = A.EmtMat1Attr[4]
			r10 = (r1 + D[2][4])
			r36 = A.EmtMat0Attr[1]
			r42 = A.EmtMat0Attr[2]
			r43 = A.EmtMat0Attr[3]
			r44 = A.EmtMat0Attr[4]
			r45 = (r33 * r28)
			r33 = (r27 * r12)
			r46 = (0.0 - r3)
			r47 = fma(r34, r46, r34)
			r46 = (r31 * r22)
			r31 = (r12 * r9)
			r12 = fma(r45, (-2.0), r28)
			r28 = fma(r33, (-2.0), r27)
			r33 = fma(r26, r47, r20)
			r26 = fma(r11, r47, r41)
			r41 = fma(r14, r47, r13)
			r13 = fma(r46, (-2.0), r22)
			r22 = fma(r31, (-2.0), r9)
			r31 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = (r5 + (-0.5))
			r5 = (r10 * (-0.029146317580716615))
			r9 = exp2(r5)
			r5 = fma((-49.498363421199251), r9, 49.498363421199251)
			r9 = (0.0 - r5)
			r5 = (r10 + r9)
			r9 = (r5 * 50.000047683761295)
			r5 = (r9 * 0)
			r9 = (r5 * 0)
			r46 = (r5 * 0)
			r47 = (r5 * 1)
			r5 = (r10 * (-0.029146317580716615))
			r10 = exp2(r5)
			r5 = fma(r10, (-50.000047683761295), 50.000047683761295)
			r10 = fma(r4, 0, r22)
			r4 = fma(r5, r7, r9)
			r7 = fma(r5, r16, r46)
			r16 = fma(r5, r35, r47)
			r35 = fma(r31, 0, r13)
			r31 = fma(r2, 0, r12)
			r2 = fma(r3, 1.2300000190734863, r33)
			r33 = fma(r4, r21, r19)
			r19 = fma(r7, r21, r18)
			r18 = fma(r16, r21, r37)
			r21 = fma(r28, r1, r10)
			r28 = fma(r25, r1, r35)
			r25 = fma(r24, r1, r31)
			r1 = (r33 * r17)
			r17 = (r33 * r36)
			r36 = (r33 * r32)
			r33 = fma(r3, 1.2300000190734863, r26)
			r26 = (r6 * r2)
			r2 = fma(r3, 1.2300000190734863, r41)
			r41 = fma(r19, r15, r1)
			r1 = fma(r19, r42, r17)
			r42 = fma(r19, r29, r36)
			r19 = (r33 * r30)
			K[14] = (r26 * D[3][2])
			r26 = cos(r21)
			r33 = fma(r18, r43, r1)
			r1 = sin(r21)
			r21 = sin(r28)
			r43 = fma(r18, r8, r41)
			r41 = cos(r28)
			K[7] = (r19 * D[3][3])
			r19 = cos(r25)
			r28 = fma(r18, r38, r42)
			r38 = sin(r25)
			r25 = (r2 * r23)
			K[12] = (r33 + r44)
			K[20] = (r43 + r40)
			K[8] = (r28 + r39)
			K[17] = (r25 * D[3][4])
			K[22] = (r26 * r21)
			K[10] = (0.0 - r1)
			r25 = (r21 * r19)
			r39 = (r21 * r38)
			r21 = (0.0 - W[17][1])
			r28 = (K[12] + r21)
			r21 = (r41 * r19)
			K[19] = (r26 * r19)
			K[18] = (r26 * r41)
			r19 = (0.0 - W[17][2])
			r43 = (K[8] + r19)
			r19 = (r41 * r38)
			r41 = (r28 * r28)
			K[15] = (r26 * r38)
			K[11] = fma(r1, r21, r39)
			r38 = fma(r43, r43, r41)
			r43 = (0.0 - W[17][3])
			r41 = (K[20] + r43)
			r43 = (0.0 - r19)
			K[21] = fma(r1, r25, r43)
			r43 = (0.0 - r25)
			K[9] = fma(r1, r19, r43)
			r43 = fma(r41, r41, r38)
			K[16] = fma(r1, r39, r21)
			r1 = sqrt(r43)
			r43 = mn(r1, 2)
			K[13] = (r43 * 0.5)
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
			r5 = fma(0.5, 0, r6)
			r6 = (K[14] * r8)
			r8 = (K[7] * r5)
			r5 = (r8 * K[10])
			r9 = (K[17] * r7)
			r7 = fma(r6, K[19], r5)
			r5 = (r8 * K[18])
			r10 = (r8 * K[22])
			r8 = fma(r6, K[11], r5)
			r5 = fma(K[15], r9, r7)
			r7 = fma(r6, K[21], r10)
			r6 = fma(K[9], r9, r8)
			r8 = (r5 * W[12][1])
			r10 = (r5 * W[14][1])
			r11 = fma(K[16], r9, r7)
			r7 = (r5 * W[13][1])
			r5 = fma(r6, W[12][2], r8)
			r8 = fma(r6, W[14][2], r10)
			r10 = fma(r6, W[13][2], r7)
			r7 = fma(r11, W[12][3], r5)
			r5 = fma(r11, W[14][3], r8)
			r8 = fma(r11, W[13][3], r10)
			r11 = (r7 + W[12][4])
			r7 = (r5 + W[14][4])
			r5 = (r8 + W[13][4])
			r8 = fma(r11, K[13], K[12])
			r11 = fma(r7, K[13], K[20])
			r7 = fma(r5, K[13], K[8])
			r5 = (r8 * W[11][1])
			r10 = (r8 * W[10][1])
			r6 = (r8 * W[9][1])
			r9 = (r8 * W[8][1])
			r8 = fma(r7, W[11][2], r5)
			r5 = fma(r7, W[10][2], r10)
			r10 = fma(r7, W[9][2], r6)
			r6 = fma(r7, W[8][2], r9)
			r7 = fma(r11, W[11][3], r8)
			r8 = fma(r11, W[10][3], r5)
			r5 = fma(r11, W[9][3], r10)
			r10 = fma(r11, W[8][3], r6)
			r11 = (r7 + W[11][4])
			r7 = (r8 + W[10][4])
			r8 = (r5 + W[9][4])
			r5 = (r10 + W[8][4])
			r2 = r5
			r3 = r8
			r1 = r7
			r4 = r11
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

