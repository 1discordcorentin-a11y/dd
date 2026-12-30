-- oink.industries
-- lua source: lua/zarev/vp/za0430/cmn_impact_tp08_00__grain_stone.lua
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
			r4 = A.EmtMat0Attr[1]
			r2 = A.EmtMat0Attr[2]
			r5 = A.EmtMat0Attr[3]
			r6 = A.EmtMat1Attr[1]
			r7 = A.EmtMat1Attr[2]
			r8 = A.EmtMat1Attr[3]
			r9 = A.EmtMat2Attr[1]
			r10 = A.EmtMat2Attr[2]
			r11 = A.EmtMat2Attr[3]
			r12 = A.RandomAttr[1]
			r13 = (r2 * r2)
			r14 = (r4 * r4)
			r15 = (r5 * r5)
			r16 = fma(r7, r7, r13)
			r13 = fma(r6, r6, r14)
			r14 = fma(r8, r8, r15)
			r15 = fma(r10, r10, r16)
			r16 = fma(r9, r9, r13)
			r13 = sqrt(r15)
			r17 = fma(r11, r11, r14)
			r14 = sqrt(r16)
			r18 = sqrt(r17)
			r19 = (r13 > 0.0)
			r20 = (r14 > 0.0)
			r14 = A.ScaleAttr[1]
			r21 = (r18 > 0.0)
			r18 = mn(0.0, r12)
			r22 = r16
			r23 = r13
			if r19 then
				r13 = rsq(r15)
				r15 = r13
			else
				r15 = 0
			end
			r13 = r15
			if (not r19) then
				r13 = 0
			end
			r15 = r13
			if r20 then
				r24 = rsq(r16)
				r22 = r24
			end
			if r21 then
				r24 = rsq(r17)
				r23 = r24
			end
			r24 = (r18 + (-0.0))
			r18 = clamp(r24, 0.0, 1.0)
			if r19 then
				r24 = (r13 * r2)
				r17 = r24
			else
				r17 = 0
			end
			if r19 then
				r24 = (r13 * r7)
				r16 = r24
			else
				r16 = 0
			end
			r24 = (r18 + r14)
			if r20 then
				r18 = (r22 * r4)
				r14 = r18
			else
				r14 = 0
			end
			if r20 then
				r18 = (r22 * r6)
				r25 = r18
			else
				r25 = 0
			end
			if r20 then
				r20 = (r22 * r9)
				r22 = r20
			else
				r22 = 0
			end
			if r19 then
				r19 = (r13 * r10)
				r15 = r19
			end
			if r21 then
				r19 = (r23 * r5)
				r13 = r19
			else
				r13 = 0
			end
			if r21 then
				r19 = (r23 * r8)
				r20 = r19
			else
				r20 = 0
			end
			if r21 then
				r21 = (r23 * r11)
				r23 = r21
			else
				r23 = 0
			end
			r21 = (1.0 / r3)
			r3 = (r1 * r21)
			r21 = A.RandomAttr[2]
			r19 = A.RandomAttr[3]
			r18 = (r12 + r21)
			r26 = (r21 + r19)
			r27 = (r12 + r19)
			r28 = fma(r18, 0.5, (-0.5))
			r18 = fma(r26, 0.5, (-0.5))
			r26 = fma(r27, 0.5, (-0.5))
			r27 = (r12 * 2.0)
			r29 = floor(r27)
			r27 = (r19 * 2.0)
			r30 = (r21 * 2.0)
			r31 = floor(r27)
			r27 = floor(r30)
			r30 = (r3 + (-0.12999999523162842))
			r32 = (r29 < 0.0)
			r33 = (r32 and 1.0 or 0.0)
			r32 = (r3 + (-0.31000000238418579))
			r34 = (r29 > 0.0)
			r29 = (r34 and 1.0 or 0.0)
			r34 = fma(0, r30, 0.9943699836730957)
			r35 = fma(0, r30, 0.9943699836730957)
			r36 = fma(0, r30, 0.9943699836730957)
			r30 = (0.0 - r33)
			r33 = (r30 + r29)
			r30 = (r3 + 0)
			r29 = (r31 < 0.0)
			r37 = (r29 and 1.0 or 0.0)
			r29 = fma(r32, (-1.4411159233463533), 0.9943699836730957)
			r38 = (r31 > 0.0)
			r31 = (r38 and 1.0 or 0.0)
			r38 = fma(r32, (-1.4411159233463533), 0.9943699836730957)
			r39 = fma(r30, 7.6490001549720814, 0)
			r40 = (r27 < 0.0)
			r41 = (r40 and 1.0 or 0.0)
			r40 = fma(r30, 7.6490001549720814, 0)
			r42 = (r27 > 0.0)
			r27 = (r42 and 1.0 or 0.0)
			r42 = fma(r30, 7.6490001549720814, 0)
			r30 = fma(r32, (-1.4411159233463533), 0.9943699836730957)
			r32 = (0.0 - r37)
			r37 = (r32 + r31)
			r31 = (r3 >= 0)
			r32 = (r31 and 1.0 or 0.0)
			r31 = (r3 >= 0.12999999523162842)
			r43 = (r31 and 1.0 or 0.0)
			r31 = (r28 * 0)
			r28 = (r18 * 0)
			r18 = (r26 * 0)
			r26 = (0.0 - r41)
			r41 = (r26 + r27)
			r26 = fma(r32, 0, 0)
			r27 = fma(r32, 0, 0)
			r44 = fma(r32, 0, 0)
			r45 = (0.0 - r43)
			r46 = fma(r32, r45, r32)
			r45 = fma(r31, 2.0, 0.17453292012214661)
			r31 = fma(r28, 2.0, 0.17453292012214661)
			r28 = fma(r18, 2.0, 0.17453292012214661)
			r18 = fma(r42, r46, r44)
			r44 = fma(r39, r46, r26)
			r39 = fma(r40, r46, r27)
			r46 = (r41 * 1)
			r41 = (r3 >= 0.31000000238418579)
			r40 = (r41 and 1.0 or 0.0)
			r41 = (r1 + D[2][4])
			r27 = (r3 >= 1)
			r3 = (r27 and 1.0 or 0.0)
			r27 = (0.0 - r40)
			r26 = fma(r43, r27, r43)
			r43 = A.InitRotateAttr[1]
			r27 = A.InitRotateAttr[2]
			r42 = A.InitRotateAttr[3]
			r32 = (0.0 - r3)
			r47 = fma(r40, r32, r40)
			r40 = (r37 * 1)
			r37 = (r33 * 1)
			r33 = fma(r34, r26, r44)
			r34 = fma(r35, r26, r39)
			r35 = fma(r36, r26, r18)
			r36 = fma(r38, r47, r33)
			r33 = fma(r29, r47, r34)
			r34 = fma(r30, r47, r35)
			r30 = (r41 * (-0.074000599547213899))
			r47 = exp2(r30)
			r30 = fma((-19.495720694526682), r47, 19.495720694526682)
			r47 = (0.0 - r30)
			r30 = (r41 + r47)
			r47 = (r30 * 19.999995231629555)
			r30 = (r47 * 0.0023999998811632395)
			r47 = (r30 * 0)
			r35 = (r30 * (-1))
			r29 = (r30 * 0)
			r30 = (r45 * r46)
			r38 = (r31 * r40)
			r26 = (r28 * r37)
			r18 = (r35 * r16)
			r16 = (r35 * r25)
			r25 = (r35 * r20)
			r20 = fma(r30, (-2.0), r45)
			r45 = fma(r38, (-2.0), r31)
			r38 = fma(r26, (-2.0), r28)
			r26 = A.ScaleAttr[2]
			r28 = (r46 * r43)
			r46 = (r37 * r42)
			r37 = fma(r47, r17, r18)
			r17 = fma(r28, (-2.0), r43)
			r43 = (r40 * r27)
			r40 = fma(r46, (-2.0), r42)
			r46 = fma(r43, (-2.0), r27)
			r43 = fma(r47, r14, r16)
			r16 = fma(r47, r13, r25)
			r47 = (r41 * (-0.074000599547213899))
			r41 = exp2(r47)
			r47 = fma(r41, (-19.999995231629555), 19.999995231629555)
			r41 = (r12 + (-0.5))
			r12 = A.LocalVecAttr[1]
			r13 = A.LocalVecAttr[2]
			r25 = A.LocalVecAttr[3]
			r14 = (r19 + (-0.5))
			r19 = A.ScaleAttr[3]
			r27 = fma(r3, 0, r36)
			r36 = fma(r3, 0, r33)
			r33 = fma(r3, 0, r34)
			r34 = (r21 + (-0.5))
			r21 = fma(r14, 6.2831854820251465, r40)
			r14 = fma(r41, 6.2831854820251465, r17)
			r17 = fma(r34, 6.2831854820251465, r46)
			r46 = A.ScaleAttr[4]
			r34 = fma(r38, r1, r21)
			r38 = fma(r20, r1, r14)
			r20 = A.LocalPosAttr[1]
			r14 = A.LocalPosAttr[2]
			r21 = A.LocalPosAttr[3]
			r41 = fma(r29, r15, r37)
			r37 = fma(r29, r22, r43)
			r22 = fma(r29, r23, r16)
			r23 = fma(r45, r1, r17)
			r17 = (r24 * r27)
			r27 = (r36 * r26)
			r36 = fma(r47, r12, r37)
			r12 = (r33 * r19)
			r33 = fma(r47, r13, r41)
			r13 = fma(r47, r25, r22)
			r25 = fma(r36, r46, r20)
			r20 = fma(r33, r46, r14)
			r33 = A.EmtMat0Attr[4]
			r14 = fma(r13, r46, r21)
			r13 = A.EmtMat1Attr[4]
			r21 = (r25 * r4)
			r4 = A.EmtMat2Attr[4]
			r46 = (r25 * r6)
			K[24] = (r12 * D[3][4])
			K[29] = (r17 * D[3][2])
			r17 = fma(r20, r2, r21)
			r21 = fma(r20, r7, r46)
			r46 = (r25 * r9)
			r9 = fma(r14, r5, r17)
			r5 = fma(r14, r8, r21)
			r21 = fma(r20, r10, r46)
			K[8] = (r9 + r33)
			r33 = fma(r14, r11, r21)
			K[9] = (r5 + r13)
			r13 = (0.0 - K[8])
			r5 = (r13 + W[17][1])
			K[11] = (r33 + r4)
			r4 = (0.0 - K[9])
			r33 = (r4 + W[17][2])
			K[16] = (r27 * D[3][3])
			r27 = (r5 * r5)
			r4 = (0.0 - K[11])
			r13 = (r4 + W[17][3])
			r4 = cos(r23)
			r14 = fma(r33, r33, r27)
			r27 = sin(r23)
			r23 = cos(r34)
			r11 = cos(r38)
			r21 = fma(r13, r13, r14)
			r14 = sin(r38)
			r38 = rsq(r21)
			K[28] = (r13 * r38)
			K[26] = (r5 * r38)
			r5 = sqrt(r21)
			K[25] = (r33 * r38)
			K[21] = (r23 * r11)
			r33 = (0.0 - W[1][2])
			r38 = (K[28] * r33)
			r33 = (r4 * r11)
			r21 = (r11 * r27)
			r11 = (0.0 - W[1][3])
			r13 = (K[26] * r11)
			K[18] = (r23 * r14)
			K[17] = (r23 * r4)
			r11 = (0.0 - W[1][3])
			r9 = (0.0 - r38)
			r38 = fma(K[25], r11, r9)
			r9 = (r14 * r27)
			r11 = (r4 * r14)
			K[23] = (r23 * r27)
			K[12] = sin(r34)
			r34 = (0.0 - W[1][1])
			r23 = (K[25] * r34)
			r34 = (0.0 - W[1][1])
			r27 = (0.0 - r13)
			r13 = fma(K[28], r34, r27)
			r27 = (r38 * r38)
			r34 = (0.0 - W[1][2])
			r4 = (0.0 - r23)
			r23 = fma(K[26], r34, r4)
			r34 = fma(r13, r13, r27)
			K[7] = fma(K[12], r33, r9)
			K[30] = fma(K[12], r9, r33)
			r9 = (0.0 - r11)
			K[31] = fma(K[12], r21, r9)
			r9 = (0.0 - r21)
			K[27] = fma(K[12], r11, r9)
			r9 = fma(r23, r23, r34)
			r34 = rsq(r9)
			r9 = mn(r5, 4.5)
			K[22] = (r38 * r34)
			K[19] = (r13 * r34)
			K[20] = (r23 * r34)
			r34 = (K[25] * K[22])
			r23 = (K[28] * K[19])
			r13 = (K[26] * K[20])
			r38 = (0.0 - r34)
			K[13] = fma(K[26], K[19], r38)
			r38 = (0.0 - r23)
			K[14] = fma(K[25], K[20], r38)
			r38 = (0.0 - r13)
			K[10] = fma(K[28], K[22], r38)
			K[15] = (r9 * 0.22222222222222221)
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
			r6 = (K[24] * r7)
			r7 = (K[29] * r8)
			r8 = (K[16] * r5)
			r5 = (0.0 - r8)
			r9 = (K[12] * r5)
			r5 = (K[21] * r8)
			r10 = (K[18] * r8)
			r8 = fma(K[17], r7, r9)
			r9 = fma(K[7], r7, r5)
			r5 = fma(K[27], r7, r10)
			r10 = fma(K[23], r6, r8)
			r8 = fma(K[31], r6, r9)
			r9 = (K[20] * r10)
			r7 = (K[19] * r10)
			r11 = (K[22] * r10)
			r10 = fma(K[30], r6, r5)
			r6 = fma(K[13], r8, r9)
			r9 = fma(K[14], r8, r11)
			r11 = fma(K[10], r8, r7)
			r8 = fma(K[26], r10, r9)
			r9 = fma(K[25], r10, r11)
			r11 = (0.0 + r8)
			r8 = fma(K[28], r10, r6)
			r10 = (0.0 + r9)
			r9 = fma(r11, K[15], K[8])
			r11 = (0.0 + r8)
			r8 = fma(r10, K[15], K[9])
			r10 = fma(r11, K[15], K[11])
			r11 = (r9 * W[11][1])
			r6 = (r9 * W[10][1])
			r7 = (r9 * W[9][1])
			r5 = (r9 * W[8][1])
			r9 = fma(r8, W[11][2], r11)
			r11 = fma(r8, W[10][2], r6)
			r6 = fma(r8, W[9][2], r7)
			r7 = fma(r8, W[8][2], r5)
			r8 = fma(r10, W[11][3], r9)
			r9 = fma(r10, W[9][3], r6)
			r6 = fma(r10, W[10][3], r11)
			r11 = fma(r10, W[8][3], r7)
			r10 = (r6 + W[10][4])
			r6 = (r8 + W[11][4])
			r8 = (r9 + W[9][4])
			r9 = (r11 + W[8][4])
			r3 = r9
			r2 = r8
			r1 = r10
			r4 = r6
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

