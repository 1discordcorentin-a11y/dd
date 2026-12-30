-- oink.industries
-- lua source: lua/zarev/vp/za0413/ew0413_bullet__fire_head_start.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48, r49, r50, r51, r52, r53, r54, r55, r56, r57, r58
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
			r12 = fma(r5, r5, r9)
			r9 = fma(r6, r6, r11)
			r11 = fma(r7, r7, r12)
			r12 = sqrt(r11)
			r13 = fma(r8, r8, r9)
			r9 = sqrt(r13)
			r14 = mn(0.0, r10)
			r15 = (r14 + (-0.0))
			r14 = clamp(r15, 0.0, 1.0)
			r15 = (r12 > 0.0)
			r12 = A.ScaleAttr[1]
			r16 = (r9 > 0.0)
			if r15 then
				r9 = rsq(r11)
				r11 = r9
			else
				r11 = 0
			end
			r9 = r11
			if r16 then
				r11 = rsq(r13)
				r13 = r11
			else
				r13 = 0
			end
			if (not r15) then
				r9 = 0
			end
			r11 = r9
			r17 = (r14 + r12)
			if r15 then
				r14 = (r9 * r7)
				r12 = r14
			else
				r12 = 0
			end
			r14 = r12
			if r15 then
				r18 = (r9 * r5)
				r19 = r18
			else
				r19 = 0
			end
			r18 = r19
			if r15 then
				r15 = (r9 * r4)
				r11 = r15
			end
			r15 = r11
			if r16 then
				r9 = (r13 * r8)
				r20 = r9
			else
				r20 = 0
			end
			if r16 then
				r9 = (r13 * r6)
				r21 = r9
			else
				r21 = 0
			end
			if r16 then
				r16 = (r13 * r2)
				r13 = r16
			else
				r13 = 0
			end
			r16 = (1.0 / r3)
			r3 = (r1 * r16)
			r16 = A.RandomAttr[2]
			r9 = A.RandomAttr[3]
			r22 = (r10 + r16)
			r23 = (r16 + r9)
			r24 = (r10 + r9)
			r25 = fma(r22, 0.5, (-0.5))
			r22 = fma(r23, 0.5, (-0.5))
			r23 = fma(r24, 0.5, (-0.5))
			r24 = (r10 * 2.0)
			r26 = floor(r24)
			r24 = (r16 * 2.0)
			r27 = floor(r24)
			r24 = (r9 * 2.0)
			r28 = floor(r24)
			r24 = (r26 < 0.0)
			r29 = (r24 and 1.0 or 0.0)
			r24 = (r26 > 0.0)
			r26 = (r24 and 1.0 or 0.0)
			r24 = A.EmtMat0Attr[1]
			r30 = (r3 + 0)
			r31 = A.EmtMat1Attr[1]
			r32 = (0.0 - r29)
			r29 = (r32 + r26)
			r32 = A.LocalVecAttr[1]
			r26 = A.LocalVecAttr[2]
			r33 = A.LocalVecAttr[3]
			r34 = (r1 + D[2][4])
			r35 = (r3 + (-0.23000000417232513))
			r36 = fma(r30, 3.4347826396810528, 0)
			r37 = fma(r30, 3.4347826396810528, 0)
			r38 = fma(r30, 3.4347826396810528, 0)
			r30 = (r27 < 0.0)
			r39 = (r30 and 1.0 or 0.0)
			r30 = (r34 * r34)
			r40 = (r27 > 0.0)
			r27 = (r40 and 1.0 or 0.0)
			r40 = fma(2.5217390121268886, r35, 0.79000002145767212)
			r41 = (r28 < 0.0)
			r42 = (r41 and 1.0 or 0.0)
			r41 = fma(2.5217390121268886, r35, 0.79000002145767212)
			r43 = fma(2.5217390121268886, r35, 0.79000002145767212)
			r35 = (r3 + (-0.46000000834465027))
			r44 = (r3 + (-0.67000001668930054))
			r45 = (r30 * 0)
			r30 = (r28 > 0.0)
			r28 = (r30 and 1.0 or 0.0)
			r30 = (0.0 - r39)
			r39 = (r30 + r27)
			r30 = fma(r35, 1.523809713030611, 1.3700000047683716)
			r27 = fma(r35, 1.523809713030611, 1.3700000047683716)
			r46 = fma(r35, 1.523809713030611, 1.3700000047683716)
			r35 = fma(r44, 0.96969681644351347, 1.690000057220459)
			r47 = fma(r44, 0.96969681644351347, 1.690000057220459)
			r48 = fma(r44, 0.96969681644351347, 1.690000057220459)
			r44 = (0.0 - r42)
			r42 = (r44 + r28)
			r44 = (r1 * r1)
			r28 = (r45 * 0.5)
			r49 = (r28 * (-1))
			r28 = (r45 * 0.5)
			r50 = (r28 * 0)
			r28 = (r45 * 0.5)
			r45 = (r28 * 0)
			r28 = (r1 < 0.0010000000474974513)
			r51 = (r44 * 0)
			r44 = fma(r34, r26, r49)
			r49 = fma(r34, r32, r45)
			r45 = fma(r34, r33, r50)
			r34 = (r51 * 0.5)
			r50 = (r34 * (-1))
			r34 = (r51 * 0.5)
			r52 = (r34 * 0)
			r34 = (r51 * 0.5)
			r51 = (r34 * 0)
			r34 = (r3 >= 0)
			r53 = (r34 and 1.0 or 0.0)
			r34 = (r3 >= 0.23000000417232513)
			r54 = (r34 and 1.0 or 0.0)
			r34 = fma(r1, r26, r50)
			r50 = fma(r1, r33, r52)
			r52 = fma(r1, r32, r51)
			r51 = r52
			r52 = r34
			r34 = r50
			if r28 then
				r28 = (r32 * r32)
				r50 = fma(r26, r26, r28)
				r28 = fma(r33, r33, r50)
				r50 = rsq(r28)
				r28 = (r50 * r32)
				r32 = (r50 * r26)
				r26 = (r50 * r33)
				r33 = fma(r28, (-0.0010000000474974513), r49)
				r28 = fma(r32, (-0.0010000000474974513), r44)
				r32 = fma(r26, (-0.0010000000474974513), r45)
				r51 = r33
				r52 = r28
				r34 = r32
			end
			r32 = A.EmtMat2Attr[1]
			r28 = fma(r53, 0, 0)
			r33 = (r25 * 0)
			r25 = (r22 * 0)
			r22 = (r23 * 0)
			r23 = (0.0 - r51)
			r51 = (r49 + r23)
			r23 = fma(r53, 0, 0)
			r26 = fma(r53, 0, 0)
			r50 = (0.0 - r54)
			r55 = fma(r53, r50, r53)
			r50 = fma(r33, 2.0, 0)
			r33 = fma(r25, 2.0, 0)
			r25 = fma(r22, 2.0, 0)
			r22 = (0.0 - r52)
			r52 = (r44 + r22)
			r22 = (r51 * r24)
			r53 = fma(r37, r55, r26)
			r26 = fma(r36, r55, r23)
			r23 = (r51 * r31)
			r36 = (0.0 - r34)
			r34 = (r45 + r36)
			r36 = fma(r38, r55, r28)
			r55 = fma(r52, r4, r22)
			r22 = A.ScaleAttr[3]
			r38 = (r51 * r32)
			r51 = fma(r52, r5, r23)
			r23 = (r3 >= 0.46000000834465027)
			r28 = (r23 and 1.0 or 0.0)
			r23 = (r39 * 0)
			r39 = fma(r34, r2, r55)
			r55 = A.InitRotateAttr[1]
			r37 = A.InitRotateAttr[2]
			r56 = A.InitRotateAttr[3]
			r57 = fma(r52, r7, r38)
			r52 = (r3 >= 0.67000001668930054)
			r38 = (r52 and 1.0 or 0.0)
			r52 = fma(r34, r6, r51)
			r51 = (0.0 - r28)
			r58 = fma(r54, r51, r54)
			r54 = (r42 * 0)
			r42 = (0.0 + r39)
			r39 = fma(r34, r8, r57)
			r34 = (0.0 - r38)
			r57 = fma(r28, r34, r28)
			r34 = (0.0 + r52)
			r52 = fma(r41, r58, r53)
			r53 = fma(r43, r58, r36)
			r43 = (r42 * r42)
			r36 = (0.0 + r39)
			r39 = fma(r40, r58, r26)
			r26 = A.ScaleAttr[2]
			r40 = (r29 * 0)
			r29 = fma(r27, r57, r52)
			r52 = fma(r46, r57, r53)
			r53 = fma(r34, r34, r43)
			r43 = r42
			r42 = r34
			r34 = r36
			r46 = fma(r30, r57, r39)
			r30 = A.ScaleAttr[4]
			r39 = (r50 * r23)
			r57 = (r33 * r54)
			r27 = fma(r36, r36, r53)
			r53 = A.LocalPosAttr[1]
			r36 = A.LocalPosAttr[2]
			r58 = A.LocalPosAttr[3]
			r41 = (r54 * r37)
			r54 = sqrt(r27)
			r27 = (r3 >= 1)
			r3 = (r27 and 1.0 or 0.0)
			r27 = (r40 * r56)
			r28 = fma(r39, (-2.0), r50)
			r50 = (r25 * r40)
			r40 = (r23 * r55)
			r23 = fma(r41, (-2.0), r37)
			r41 = (0.0 - r3)
			r37 = fma(r38, r41, r38)
			r38 = fma(r27, (-2.0), r56)
			r27 = (r9 + (-0.5))
			r9 = fma(r57, (-2.0), r33)
			r33 = fma(r50, (-2.0), r25)
			r50 = fma(r40, (-2.0), r55)
			r55 = (r54 < 0.0010000000474974513)
			r54 = (r16 + (-0.5))
			r16 = fma(r47, r37, r29)
			r47 = fma(r35, r37, r46)
			r35 = fma(r27, 0, r38)
			r27 = (r10 + (-0.5))
			r10 = fma(r54, 0, r23)
			if r55 then
				r55 = (r49 * r32)
				r23 = (r49 * r31)
				r54 = (r49 * r24)
				r38 = fma(r44, r7, r55)
				r55 = fma(r44, r5, r23)
				r23 = fma(r44, r4, r54)
				r54 = fma(r45, r8, r38)
				r38 = fma(r45, r6, r55)
				r55 = fma(r45, r2, r23)
				r23 = (0.0 + r54)
				r54 = (0.0 + r38)
				r38 = (0.0 + r55)
				r43 = r38
				r42 = r54
				r34 = r23
			end
			r23 = (r43 * r43)
			r54 = (r42 * r12)
			r38 = (r34 * r19)
			r55 = fma(r49, r30, r53)
			r53 = fma(r44, r30, r36)
			r36 = fma(r45, r30, r58)
			r58 = fma(r42, r42, r23)
			r23 = fma(r9, r1, r10)
			r9 = fma(r27, 0, r50)
			r27 = (r38 == r54)
			r54 = (r55 * r32)
			r32 = fma(r33, r1, r35)
			r35 = fma(r34, r34, r58)
			r58 = fma(r3, 2.0099999904632568, r47)
			r47 = rsq(r35)
			r35 = (r55 * r31)
			r31 = fma(r53, r7, r54)
			r7 = fma(r28, r1, r9)
			r9 = fma(r3, 2.0099999904632568, r16)
			r16 = fma(r48, r37, r52)
			r48 = (r17 * r58)
			if r27 then
				r17 = fma(r20, 0.0010000000474974513, r12)
				r14 = r17
			end
			if r27 then
				r17 = fma(r13, 0.0010000000474974513, r11)
				r15 = r17
			end
			if r27 then
				r27 = fma(r21, 0.0010000000474974513, r19)
				r18 = r27
			end
			r27 = (r55 * r24)
			r24 = fma(r53, r5, r35)
			r5 = (r47 * r42)
			r42 = (r47 * r34)
			r34 = (r47 * r43)
			r43 = (r9 * r26)
			r26 = fma(r3, 2.0099999904632568, r16)
			K[19] = (r48 * D[3][2])
			r48 = (0.0 - r14)
			r3 = (r5 * r48)
			r48 = (0.0 - r15)
			r16 = (r42 * r48)
			r48 = fma(r53, r4, r27)
			K[7] = (r43 * D[3][3])
			r43 = (r26 * r22)
			r26 = (0.0 - r18)
			r22 = (0.0 - r3)
			r3 = fma(r42, r26, r22)
			r22 = (0.0 - r14)
			r14 = (0.0 - r16)
			r16 = fma(r34, r22, r14)
			r22 = cos(r7)
			r14 = (0.0 - r18)
			r18 = (r34 * r14)
			r14 = cos(r32)
			r26 = (r3 * r3)
			r4 = sin(r32)
			r32 = (0.0 - r15)
			r15 = (0.0 - r18)
			r18 = fma(r5, r32, r15)
			K[16] = (r43 * D[3][4])
			r43 = fma(r36, r6, r24)
			r24 = sin(r23)
			r6 = fma(r16, r16, r26)
			r26 = cos(r23)
			r23 = fma(r36, r2, r48)
			r48 = sin(r7)
			r7 = fma(r36, r8, r31)
			K[20] = (r43 + D[5][4])
			r43 = fma(r18, r18, r6)
			r6 = (r14 * r22)
			r8 = rsq(r43)
			K[21] = (r23 + D[4][4])
			K[12] = (r7 + D[6][4])
			r7 = (r14 * r24)
			r23 = (r14 * r26)
			r14 = (r4 * r24)
			r43 = (r24 * r22)
			r24 = (r4 * r26)
			r31 = (r4 * r22)
			r4 = (r26 * r22)
			r26 = (r6 * r5)
			r22 = fma(r48, r14, r23)
			r36 = (r3 * r8)
			r3 = (r16 * r8)
			r16 = (r18 * r8)
			r8 = fma(r48, r23, r14)
			r14 = (0.0 - r7)
			r23 = fma(r48, r24, r14)
			r14 = (0.0 - r24)
			r24 = fma(r48, r7, r14)
			r7 = (r6 * r34)
			r14 = (r6 * r42)
			r6 = (r31 * r34)
			r18 = (r31 * r5)
			r2 = (r31 * r42)
			r31 = (r5 * r16)
			r32 = fma(r24, r36, r7)
			r7 = fma(r24, r3, r26)
			r26 = fma(r24, r16, r14)
			r24 = fma(r22, r36, r6)
			r6 = (r42 * r36)
			r14 = (0.0 - r31)
			r31 = fma(r42, r3, r14)
			r14 = (0.0 - r34)
			r15 = (r48 * r14)
			r14 = (r34 * r3)
			r27 = (0.0 - r42)
			r42 = (r48 * r27)
			r27 = (0.0 - r5)
			r53 = (r48 * r27)
			r48 = (0.0 - r6)
			r6 = fma(r34, r16, r48)
			K[18] = fma(r8, r31, r32)
			r32 = fma(r43, r36, r15)
			r15 = (0.0 - r14)
			r14 = fma(r5, r36, r15)
			r36 = fma(r22, r3, r18)
			K[14] = fma(r23, r31, r24)
			K[13] = fma(r8, r6, r7)
			r7 = fma(r43, r3, r53)
			r3 = fma(r22, r16, r2)
			K[15] = fma(r4, r31, r32)
			K[11] = fma(r8, r14, r26)
			K[10] = fma(r23, r6, r36)
			r36 = fma(r43, r16, r42)
			K[9] = fma(r23, r14, r3)
			K[8] = fma(r4, r6, r7)
			K[17] = fma(r4, r14, r36)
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
			r6 = (K[19] * r8)
			r8 = (K[7] * r5)
			r5 = (K[16] * r7)
			r7 = (r8 * K[18])
			r9 = (r8 * K[13])
			r10 = fma(r6, K[14], r7)
			r7 = (r8 * K[11])
			r8 = fma(r6, K[10], r9)
			r9 = fma(r5, K[15], r10)
			r10 = fma(r6, K[9], r7)
			r7 = fma(r5, K[8], r8)
			r8 = (K[21] + r9)
			r9 = fma(r5, K[17], r10)
			r10 = (K[20] + r7)
			r7 = (0.0 + r8)
			r8 = (K[12] + r9)
			r9 = (0.0 + r10)
			r10 = (r7 * W[0][1])
			r5 = (r7 * W[1][1])
			r6 = (r7 * W[2][1])
			r11 = (0.0 + r8)
			r8 = fma(r9, W[0][2], r10)
			r10 = fma(r9, W[1][2], r5)
			r5 = fma(r9, W[2][2], r6)
			r6 = (r7 * W[3][1])
			r12 = fma(r11, W[0][3], r8)
			r8 = fma(r11, W[1][3], r10)
			r10 = fma(r11, W[2][3], r5)
			r5 = fma(r9, W[3][2], r6)
			r6 = (r12 + W[0][4])
			r12 = (r8 + W[1][4])
			r8 = (r10 + W[2][4])
			r10 = fma(r11, W[3][3], r5)
			r5 = (r6 * W[7][1])
			r13 = (r6 * W[6][1])
			r6 = (r8 + 0.10000000149011612)
			r8 = (r10 + W[3][4])
			r10 = fma(r12, W[7][2], r5)
			r5 = fma(r12, W[6][2], r13)
			r13 = (r7 * W[9][1])
			r12 = fma(r6, W[7][3], r10)
			r10 = (r7 * W[11][1])
			r14 = (r7 * W[8][1])
			r7 = fma(r6, W[6][3], r5)
			r6 = fma(r9, W[9][2], r13)
			r13 = fma(r8, W[7][4], r12)
			r12 = fma(r9, W[11][2], r10)
			r10 = (1.0 / r13)
			r13 = fma(r9, W[8][2], r14)
			r9 = fma(r8, W[6][4], r7)
			r8 = fma(r11, W[9][3], r6)
			r6 = fma(r11, W[11][3], r12)
			r12 = fma(r11, W[8][3], r13)
			r13 = (r6 + W[11][4])
			r6 = (r9 * r10)
			r9 = (r8 + W[9][4])
			r8 = (r12 + W[8][4])
			r12 = (r6 * r13)
			r4 = r8
			r2 = r9
			r1 = r12
			r3 = r13
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

