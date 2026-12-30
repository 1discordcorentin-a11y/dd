-- oink.industries
-- lua source: lua/zarev/vp/za0413/ew0413_bullet__fire_head.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48, r49, r50, r51, r52, r53, r54, r55, r56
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
			r4 = A.EmtMat0Attr[2]
			r2 = A.EmtMat0Attr[3]
			r5 = A.EmtMat1Attr[2]
			r6 = A.EmtMat1Attr[3]
			r7 = A.EmtMat2Attr[2]
			r8 = A.EmtMat2Attr[3]
			r9 = (r4 * r4)
			r10 = A.RandomAttr[1]
			r11 = (r2 * r2)
			r12 = A.ScaleAttr[1]
			r13 = fma(r5, r5, r9)
			r9 = fma(r6, r6, r11)
			r11 = fma(r7, r7, r13)
			r13 = sqrt(r11)
			r14 = fma(r8, r8, r9)
			r9 = sqrt(r14)
			r15 = mn(0.0, r10)
			r16 = (r15 + (-0.0))
			r15 = clamp(r16, 0.0, 1.0)
			r16 = (r13 > 0.0)
			r17 = (r9 > 0.0)
			r9 = (r15 + r12)
			r15 = r13
			if r16 then
				r13 = rsq(r11)
				r15 = r13
			end
			if r17 then
				r13 = rsq(r14)
				r14 = r13
			else
				r14 = 0
			end
			if r16 then
				r13 = (r15 * r7)
				r11 = r13
			else
				r11 = 0
			end
			r13 = r11
			if r16 then
				r12 = (r15 * r5)
				r18 = r12
			else
				r18 = 0
			end
			r12 = r18
			if r16 then
				r16 = (r15 * r4)
				r15 = r16
			else
				r15 = 0
			end
			r16 = r15
			if r17 then
				r19 = (r14 * r8)
				r20 = r19
			else
				r20 = 0
			end
			if r17 then
				r19 = (r14 * r6)
				r21 = r19
			else
				r21 = 0
			end
			if r17 then
				r17 = (r14 * r2)
				r14 = r17
			else
				r14 = 0
			end
			r17 = (1.0 / r3)
			r3 = (r1 * r17)
			r17 = A.RandomAttr[2]
			r19 = (r10 * 2.0)
			r22 = A.RandomAttr[3]
			r23 = floor(r19)
			r19 = (r10 + r17)
			r24 = (r17 + r22)
			r25 = (r10 + r22)
			r26 = fma(r19, 0.5, (-0.5))
			r19 = fma(r24, 0.5, (-0.5))
			r24 = fma(r25, 0.5, (-0.5))
			r25 = (r23 < 0.0)
			r27 = (r25 and 1.0 or 0.0)
			r25 = (r17 * 2.0)
			r28 = floor(r25)
			r25 = (r23 > 0.0)
			r23 = (r25 and 1.0 or 0.0)
			r25 = (r3 + 0)
			r29 = A.EmtMat2Attr[1]
			r30 = A.LocalVecAttr[1]
			r31 = A.LocalVecAttr[2]
			r32 = A.LocalVecAttr[3]
			r33 = A.EmtMat0Attr[1]
			r34 = A.EmtMat1Attr[1]
			r35 = (0.0 - r27)
			r27 = (r35 + r23)
			r23 = (r1 + D[2][4])
			r35 = fma(r25, 0.50746272374537782, 1.3500000238418579)
			r36 = fma(r25, 0.50746272374537782, 1.3500000238418579)
			r37 = fma(r25, 0.50746272374537782, 1.3500000238418579)
			r25 = (r22 * 2.0)
			r38 = (r3 + (-0.67000001668930054))
			r39 = (r23 * r23)
			r40 = (r1 * r1)
			r41 = (r28 < 0.0)
			r42 = (r41 and 1.0 or 0.0)
			r41 = (r28 > 0.0)
			r28 = (r41 and 1.0 or 0.0)
			r41 = floor(r25)
			r25 = fma(r38, (-2.0303033641766315), 1.690000057220459)
			r43 = (r1 < 0.0010000000474974513)
			r44 = (r39 * 0)
			r39 = fma(r38, (-2.0303033641766315), 1.690000057220459)
			r45 = fma(r38, (-2.0303033641766315), 1.690000057220459)
			r38 = (0.0 - r42)
			r42 = (r38 + r28)
			r28 = (r40 * 0)
			r40 = (r44 * 0.5)
			r38 = (r40 * (-1))
			r40 = (r44 * 0.5)
			r46 = (r40 * 0)
			r40 = (r44 * 0.5)
			r44 = (r40 * 0)
			r40 = fma(r23, r30, r44)
			r44 = fma(r23, r31, r38)
			r38 = fma(r23, r32, r46)
			r23 = (r28 * 0.5)
			r46 = (r23 * (-1))
			r23 = (r28 * 0.5)
			r47 = (r23 * 0)
			r23 = (r28 * 0.5)
			r28 = (r23 * 0)
			r23 = (r41 < 0.0)
			r48 = (r23 and 1.0 or 0.0)
			r23 = (r41 > 0.0)
			r41 = (r23 and 1.0 or 0.0)
			r23 = (r26 * 0)
			r26 = (r19 * 0)
			r19 = fma(r1, r31, r46)
			r46 = fma(r1, r32, r47)
			r47 = fma(r1, r30, r28)
			r28 = r47
			r47 = r19
			r19 = r46
			if r43 then
				r43 = (r30 * r30)
				r46 = fma(r31, r31, r43)
				r43 = fma(r32, r32, r46)
				r46 = rsq(r43)
				r43 = (r46 * r30)
				r30 = (r46 * r31)
				r31 = (r46 * r32)
				r32 = fma(r43, (-0.0010000000474974513), r40)
				r43 = fma(r30, (-0.0010000000474974513), r44)
				r30 = fma(r31, (-0.0010000000474974513), r38)
				r28 = r32
				r47 = r43
				r19 = r30
			end
			r30 = (0.0 - r28)
			r28 = (r40 + r30)
			r30 = (0.0 - r47)
			r47 = (r44 + r30)
			r30 = (r24 * 0)
			r24 = fma(r23, 2.0, 0)
			r23 = fma(r26, 2.0, 0)
			r26 = (0.0 - r19)
			r19 = (r38 + r26)
			r26 = (r28 * r33)
			r43 = (r28 * r29)
			r32 = (r28 * r34)
			r28 = fma(r30, 2.0, 0)
			r30 = (0.0 - r48)
			r48 = (r30 + r41)
			r30 = fma(r47, r4, r26)
			r26 = fma(r47, r7, r43)
			r43 = fma(r47, r5, r32)
			r32 = (r3 >= 0)
			r47 = (r32 and 1.0 or 0.0)
			r32 = fma(r19, r2, r30)
			r30 = fma(r19, r8, r26)
			r26 = fma(r19, r6, r43)
			r43 = (r3 >= 0.67000001668930054)
			r19 = (r43 and 1.0 or 0.0)
			r43 = (0.0 + r32)
			r32 = (0.0 + r26)
			r26 = (0.0 + r30)
			r30 = r43
			r41 = r32
			r31 = r26
			r46 = fma(r47, (-1.3500000238418579), 1.3500000238418579)
			r49 = (r43 * r43)
			r43 = A.InitRotateAttr[1]
			r50 = A.InitRotateAttr[2]
			r51 = A.InitRotateAttr[3]
			r52 = fma(r47, (-1.3500000238418579), 1.3500000238418579)
			r53 = fma(r47, (-1.3500000238418579), 1.3500000238418579)
			r54 = (0.0 - r19)
			r55 = fma(r47, r54, r47)
			r54 = fma(r32, r32, r49)
			r49 = (r3 >= 1)
			r3 = (r49 and 1.0 or 0.0)
			r49 = (r48 * 0)
			r48 = (r42 * 0)
			r42 = (r27 * 0)
			r27 = fma(r35, r55, r46)
			r35 = A.ScaleAttr[2]
			r46 = fma(r26, r26, r54)
			r54 = fma(r36, r55, r52)
			r36 = sqrt(r46)
			r46 = fma(r37, r55, r53)
			r37 = A.ScaleAttr[3]
			r55 = A.ScaleAttr[4]
			r53 = (0.0 - r3)
			r52 = fma(r19, r53, r19)
			r53 = A.LocalPosAttr[1]
			r19 = A.LocalPosAttr[2]
			r26 = A.LocalPosAttr[3]
			r32 = (r24 * r48)
			r47 = (r48 * r43)
			r48 = (r36 < 0.0010000000474974513)
			r36 = (r28 * r42)
			r56 = fma(r25, r52, r27)
			r25 = fma(r39, r52, r54)
			r39 = fma(r45, r52, r46)
			r52 = (r23 * r49)
			r46 = (r49 * r50)
			r49 = fma(r32, (-2.0), r24)
			r24 = fma(r3, 1.0199999809265137, r56)
			r56 = fma(r3, 1.0199999809265137, r25)
			r25 = fma(r3, 1.0199999809265137, r39)
			r3 = fma(r52, (-2.0), r23)
			r23 = fma(r36, (-2.0), r28)
			r28 = fma(r47, (-2.0), r43)
			r43 = fma(r46, (-2.0), r50)
			r50 = (r42 * r51)
			if r48 then
				r48 = (r40 * r29)
				r42 = (r40 * r34)
				r46 = (r40 * r33)
				r47 = fma(r44, r7, r48)
				r48 = fma(r44, r5, r42)
				r42 = fma(r44, r4, r46)
				r46 = fma(r38, r8, r47)
				r47 = fma(r38, r6, r48)
				r48 = fma(r38, r2, r42)
				r42 = (0.0 + r46)
				r46 = (0.0 + r47)
				r47 = (0.0 + r48)
				r30 = r47
				r41 = r46
				r31 = r42
			end
			r42 = (r30 * r30)
			r46 = (r17 + (-0.5))
			r17 = (r41 * r11)
			r47 = (r31 * r18)
			r48 = fma(r50, (-2.0), r51)
			r50 = (r22 + (-0.5))
			r22 = fma(r41, r41, r42)
			r42 = (r9 * r24)
			r9 = fma(r46, 0, r43)
			r46 = (r47 == r17)
			r47 = fma(r44, r55, r19)
			r44 = fma(r50, 0, r48)
			r48 = fma(r31, r31, r22)
			r22 = (r10 + (-0.5))
			r10 = rsq(r48)
			r48 = fma(r3, r1, r9)
			K[10] = (r42 * D[3][2])
			r42 = fma(r23, r1, r44)
			r44 = (r25 * r37)
			r37 = fma(r38, r55, r26)
			r26 = fma(r22, 0, r28)
			r22 = (r56 * r35)
			if r46 then
				r35 = fma(r20, 0.0010000000474974513, r11)
				r13 = r35
			end
			if r46 then
				r35 = fma(r14, 0.0010000000474974513, r15)
				r16 = r35
			end
			if r46 then
				r46 = fma(r21, 0.0010000000474974513, r18)
				r12 = r46
			end
			r46 = fma(r49, r1, r26)
			r1 = (r10 * r41)
			r41 = fma(r40, r55, r53)
			r55 = (r10 * r31)
			r31 = (r10 * r30)
			K[9] = (r44 * D[3][4])
			r44 = (0.0 - r13)
			r10 = (r1 * r44)
			r44 = (r41 * r33)
			r33 = (0.0 - r16)
			r30 = (r55 * r33)
			r33 = (0.0 - r12)
			r40 = (r31 * r33)
			r33 = (r41 * r29)
			r29 = cos(r46)
			r53 = (0.0 - r12)
			r12 = (0.0 - r10)
			r10 = fma(r55, r53, r12)
			r12 = cos(r42)
			r53 = (0.0 - r13)
			r13 = (0.0 - r30)
			r30 = fma(r31, r53, r13)
			r13 = (0.0 - r16)
			r16 = (0.0 - r40)
			r40 = fma(r1, r13, r16)
			r13 = sin(r46)
			r46 = (r41 * r34)
			r34 = sin(r42)
			r42 = fma(r47, r4, r44)
			r4 = sin(r48)
			r44 = (r10 * r10)
			r41 = cos(r48)
			r48 = fma(r47, r7, r33)
			r7 = fma(r47, r5, r46)
			K[7] = (r22 * D[3][3])
			r22 = fma(r37, r2, r42)
			r42 = fma(r30, r30, r44)
			r44 = (r12 * r29)
			r2 = (0.0 - r31)
			r46 = (r13 * r2)
			r2 = (r34 * r29)
			r5 = fma(r37, r6, r7)
			r7 = fma(r40, r40, r42)
			r42 = (r12 * r4)
			r6 = rsq(r7)
			r7 = (r34 * r41)
			r47 = (r34 * r4)
			r34 = (r12 * r41)
			r12 = (r41 * r29)
			r41 = (r4 * r29)
			r4 = (r44 * r1)
			r29 = (0.0 - r42)
			r33 = fma(r13, r7, r29)
			r29 = (0.0 - r7)
			r7 = fma(r13, r42, r29)
			r42 = fma(r13, r47, r34)
			r29 = fma(r13, r34, r47)
			r34 = (r44 * r55)
			r47 = (r2 * r1)
			r16 = (r30 * r6)
			r30 = (r10 * r6)
			r10 = (r44 * r31)
			r44 = (r40 * r6)
			r40 = (r2 * r31)
			r6 = (r2 * r55)
			r2 = fma(r7, r16, r4)
			K[13] = (r22 + D[4][4])
			r22 = fma(r7, r30, r10)
			r10 = (r1 * r44)
			r4 = fma(r7, r44, r34)
			r34 = fma(r42, r16, r47)
			r47 = (r55 * r30)
			r7 = fma(r42, r30, r40)
			r40 = fma(r42, r44, r6)
			r6 = (0.0 - r10)
			r10 = fma(r55, r16, r6)
			r6 = (r31 * r16)
			r42 = fma(r37, r8, r48)
			r37 = (0.0 - r47)
			r47 = fma(r31, r44, r37)
			r37 = (0.0 - r55)
			r55 = (r13 * r37)
			r37 = (0.0 - r1)
			r31 = (r13 * r37)
			K[16] = fma(r29, r10, r22)
			r22 = fma(r41, r30, r46)
			r46 = (0.0 - r6)
			r6 = fma(r1, r30, r46)
			K[14] = fma(r33, r10, r7)
			K[18] = fma(r29, r47, r2)
			r2 = fma(r41, r16, r31)
			K[11] = fma(r12, r10, r22)
			K[20] = fma(r29, r6, r4)
			K[21] = fma(r33, r47, r34)
			r34 = fma(r41, r44, r55)
			K[15] = fma(r33, r6, r40)
			K[19] = fma(r12, r47, r2)
			K[12] = fma(r12, r6, r34)
			K[17] = (r5 + D[5][4])
			K[8] = (r42 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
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
			r5 = fma(0.5, 1, r6)
			r6 = (K[10] * r8)
			r8 = (K[9] * r7)
			r7 = (K[7] * r5)
			r5 = (r7 * K[16])
			r9 = (r7 * K[18])
			r10 = fma(r6, K[14], r5)
			r5 = (r7 * K[20])
			r7 = fma(r6, K[21], r9)
			r9 = fma(r8, K[11], r10)
			r10 = fma(r6, K[15], r5)
			r5 = fma(r8, K[19], r7)
			r7 = (K[13] + r9)
			r9 = fma(r8, K[12], r10)
			r8 = (K[17] + r5)
			r5 = (0.0 + r7)
			r7 = (K[8] + r9)
			r9 = (0.0 + r8)
			r8 = (r5 * W[0][1])
			r10 = (r5 * W[1][1])
			r6 = (0.0 + r7)
			r7 = (r5 * W[2][1])
			r11 = (r5 * W[9][1])
			r12 = fma(r9, W[0][2], r8)
			r8 = fma(r9, W[1][2], r10)
			r10 = fma(r9, W[2][2], r7)
			r7 = (r5 * W[3][1])
			r13 = fma(r9, W[9][2], r11)
			r11 = fma(r6, W[0][3], r12)
			r12 = fma(r6, W[1][3], r8)
			r8 = fma(r6, W[2][3], r10)
			r10 = fma(r9, W[3][2], r7)
			r7 = fma(r6, W[9][3], r13)
			r13 = (r11 + W[0][4])
			r11 = (r12 + W[1][4])
			r12 = (r8 + W[2][4])
			r8 = fma(r6, W[3][3], r10)
			r10 = (r7 + W[9][4])
			r7 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r12 + 0.10000000149011612)
			r12 = (r8 + W[3][4])
			r8 = fma(r11, W[7][2], r7)
			r7 = fma(r11, W[6][2], r14)
			r11 = fma(r13, W[7][3], r8)
			r8 = (r5 * W[11][1])
			r14 = (r5 * W[8][1])
			r5 = fma(r13, W[6][3], r7)
			r13 = fma(r12, W[7][4], r11)
			r11 = fma(r9, W[11][2], r8)
			r8 = (1.0 / r13)
			r13 = fma(r9, W[8][2], r14)
			r14 = fma(r12, W[6][4], r5)
			r5 = fma(r6, W[11][3], r11)
			r11 = fma(r6, W[8][3], r13)
			r13 = (r5 + W[11][4])
			r5 = (r14 * r8)
			r8 = (r11 + W[8][4])
			r11 = (r5 * r13)
			r4 = r8
			r2 = r10
			r1 = r11
			r3 = r13
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

