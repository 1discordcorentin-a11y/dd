-- oink.industries
-- lua source: lua/zarev/vp/za0060/ew0060_muzzle_impact__ring__end.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48, r49, r50, r51, r52, r53, r54, r55, r56, r57, r58, r59, r60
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
		r4 = i2f(K[4])
		if (not K[6]) then
		else
			r2 = A.EmtMat0Attr[2]
			r5 = A.EmtMat0Attr[3]
			r6 = A.EmtMat1Attr[2]
			r7 = A.EmtMat1Attr[3]
			r8 = A.EmtMat2Attr[2]
			r9 = A.EmtMat2Attr[3]
			r10 = (r2 * r2)
			r11 = A.RandomAttr[1]
			r12 = (r5 * r5)
			r13 = fma(r6, r6, r10)
			r10 = fma(r7, r7, r12)
			r12 = fma(r8, r8, r13)
			r13 = sqrt(r12)
			r14 = fma(r9, r9, r10)
			r10 = sqrt(r14)
			r15 = mn(0.0, r11)
			r16 = (r15 + (-0.0))
			r15 = clamp(r16, 0.0, 1.0)
			r16 = (r13 > 0.0)
			r13 = A.ScaleAttr[1]
			r17 = (r10 > 0.0)
			r18 = r10
			r10 = r13
			if r16 then
				r19 = rsq(r12)
				r4 = r19
			end
			r19 = r4
			if r17 then
				r4 = rsq(r14)
				r18 = r4
			end
			if (not r16) then
				r19 = 0
			end
			r4 = r19
			r14 = (r15 + r13)
			if (not r17) then
				r10 = 0
			end
			r13 = r10
			if r16 then
				r10 = (r19 * r8)
				r15 = r10
			else
				r15 = 0
			end
			r10 = r15
			if r16 then
				r12 = (r19 * r6)
				r20 = r12
			else
				r20 = 0
			end
			r12 = r20
			if r16 then
				r16 = (r19 * r2)
				r4 = r16
			end
			r16 = r4
			if r17 then
				r19 = (r18 * r9)
				r21 = r19
			else
				r21 = 0
			end
			if r17 then
				r19 = (r18 * r7)
				r22 = r19
			else
				r22 = 0
			end
			if r17 then
				r17 = (r18 * r5)
				r13 = r17
			end
			r17 = (1.0 / r3)
			r3 = (r1 * r17)
			r17 = A.RandomAttr[2]
			r18 = A.RandomAttr[3]
			r19 = (r11 + r17)
			r23 = (r17 + r18)
			r24 = (r11 + r18)
			r25 = fma(r19, 0.5, (-0.5))
			r19 = fma(r23, 0.5, (-0.5))
			r23 = fma(r24, 0.5, (-0.5))
			r24 = (r11 * 2.0)
			r26 = floor(r24)
			r24 = (r17 * 2.0)
			r27 = (r26 > 0.0)
			r28 = (r27 and 1.0 or 0.0)
			r27 = floor(r24)
			r24 = (r26 < 0.0)
			r26 = (r24 and 1.0 or 0.0)
			r24 = (r18 * 2.0)
			r29 = (r3 + 0)
			r30 = floor(r24)
			r24 = (r3 + (-0.17000000178813934))
			r31 = (0.0 - r26)
			r26 = (r28 + r31)
			r31 = (r3 + (-0.070000000298023224))
			r28 = fma(r29, 12.28571443776695, 1)
			r32 = fma(r29, 12.28571443776695, 1)
			r33 = fma(r29, 12.28571443776695, 1)
			r29 = (r3 + (-0.33000001311302185))
			r34 = (r3 + (-0.61000001430511475))
			r35 = fma(5.9000002458691556, r31, 1.8600000143051147)
			r36 = fma(5.9000002458691556, r31, 1.8600000143051147)
			r37 = fma(5.9000002458691556, r31, 1.8600000143051147)
			r31 = fma(1.8124996332917622, r24, 2.4500000476837158)
			r38 = (r27 > 0.0)
			r39 = (r38 and 1.0 or 0.0)
			r38 = fma(1.8124996332917622, r24, 2.4500000476837158)
			r40 = (r27 < 0.0)
			r27 = (r40 and 1.0 or 0.0)
			r40 = A.EmtMat0Attr[1]
			r41 = fma(1.8124996332917622, r24, 2.4500000476837158)
			r24 = fma(r29, 0.42857101802923414, 2.7400000095367432)
			r42 = fma(r29, 0.42857101802923414, 2.7400000095367432)
			r43 = fma(r29, 0.42857101802923414, 2.7400000095367432)
			r29 = fma(0.35897464112653399, r34, 2.8599998950958252)
			r44 = fma(0.35897464112653399, r34, 2.8599998950958252)
			r45 = fma(0.35897464112653399, r34, 2.8599998950958252)
			r34 = A.LocalVecAttr[1]
			r46 = A.LocalVecAttr[2]
			r47 = A.LocalVecAttr[3]
			r48 = (r1 + D[2][4])
			r49 = (0.0 - r27)
			r27 = (r39 + r49)
			r49 = (r30 > 0.0)
			r39 = (r49 and 1.0 or 0.0)
			r49 = (r30 < 0.0)
			r30 = (r49 and 1.0 or 0.0)
			r49 = (r25 * 0)
			r25 = (r19 * 0)
			r19 = (r23 * 0)
			r23 = (0.0 - r30)
			r30 = (r39 + r23)
			r23 = (r1 < 0.0010000000474974513)
			r39 = fma(r49, 2.0, 0)
			r49 = fma(r25, 2.0, 0)
			r25 = fma(r19, 2.0, 0)
			r19 = (r48 * (-0.32192807338953117))
			r50 = exp2(r19)
			r19 = fma((-4.4814203520994171), r50, 4.4814203520994171)
			r50 = (0.0 - r19)
			r19 = (r48 + r50)
			r50 = (r19 * 5.0000002980232416)
			r19 = (r50 * 0.00050000002374872565)
			r50 = (r19 * 0)
			r51 = (r19 * 0)
			r52 = (r19 * 1)
			r19 = (r48 * (-0.32192807338953117))
			r48 = exp2(r19)
			r19 = fma(r48, (-5.0000002980232416), 5.0000002980232416)
			r48 = fma(r19, r46, r51)
			r51 = fma(r19, r47, r52)
			r52 = fma(r19, r34, r50)
			r19 = (r1 * (-0.32192807338953117))
			r50 = exp2(r19)
			r19 = fma((-4.4814203520994171), r50, 4.4814203520994171)
			r50 = (0.0 - r19)
			r19 = (r1 + r50)
			r50 = (r19 * 5.0000002980232416)
			r19 = (r50 * 0.00050000002374872565)
			r50 = (r19 * 0)
			r53 = (r19 * 0)
			r54 = (r19 * 1)
			r19 = (r1 * (-0.32192807338953117))
			r55 = exp2(r19)
			r19 = fma(r55, (-5.0000002980232416), 5.0000002980232416)
			r55 = fma(r19, r46, r53)
			r53 = fma(r19, r47, r54)
			r54 = fma(r19, r34, r50)
			r19 = r54
			r54 = r55
			r55 = r53
			if r23 then
				r23 = (r34 * r34)
				r53 = fma(r46, r46, r23)
				r23 = fma(r47, r47, r53)
				r53 = rsq(r23)
				r23 = (r53 * r34)
				r34 = (r53 * r46)
				r46 = (r53 * r47)
				r47 = fma(r23, (-0.0010000000474974513), r52)
				r23 = fma(r34, (-0.0010000000474974513), r48)
				r34 = fma(r46, (-0.0010000000474974513), r51)
				r19 = r47
				r54 = r23
				r55 = r34
			end
			r34 = (r3 >= 0)
			r23 = (r34 and 1.0 or 0.0)
			r34 = A.EmtMat1Attr[1]
			r47 = (r3 >= 0.070000000298023224)
			r46 = (r47 and 1.0 or 0.0)
			r47 = A.EmtMat2Attr[1]
			r53 = (0.0 - r19)
			r19 = (r52 + r53)
			r53 = (0.0 - r54)
			r54 = (r48 + r53)
			r53 = fma(r23, (-1), 1)
			r50 = fma(r23, (-1), 1)
			r56 = fma(r23, (-1), 1)
			r57 = (0.0 - r46)
			r58 = fma(r23, r57, r23)
			r23 = (r19 * r40)
			r57 = (0.0 - r55)
			r55 = (r51 + r57)
			r57 = fma(r28, r58, r53)
			r53 = fma(r54, r2, r23)
			r23 = (r3 >= 0.17000000178813934)
			r28 = (r23 and 1.0 or 0.0)
			r23 = (r26 * 0)
			r26 = (r3 >= 0.33000001311302185)
			r59 = (r26 and 1.0 or 0.0)
			r26 = fma(r32, r58, r50)
			r50 = fma(r55, r5, r53)
			r53 = (r19 * r34)
			r32 = (0.0 - r28)
			r60 = fma(r46, r32, r46)
			r46 = (0.0 - r59)
			r32 = fma(r28, r46, r28)
			r46 = (r19 * r47)
			r19 = fma(r33, r58, r56)
			r58 = (0.0 + r50)
			r50 = fma(r54, r6, r53)
			r53 = fma(r35, r60, r57)
			r35 = (r27 * 0)
			r27 = fma(r54, r8, r46)
			r54 = (r30 * 0)
			r30 = A.InitRotateAttr[1]
			r46 = A.InitRotateAttr[2]
			r57 = A.InitRotateAttr[3]
			r56 = fma(r36, r60, r26)
			r26 = fma(r55, r7, r50)
			r50 = fma(r31, r32, r53)
			r53 = r58
			r31 = fma(r55, r9, r27)
			r27 = (r58 * r58)
			r58 = fma(r37, r60, r19)
			r19 = A.ScaleAttr[4]
			r60 = (0.0 + r26)
			r26 = (r39 * r35)
			r37 = (r49 * r54)
			r55 = (0.0 + r31)
			r31 = (r25 * r23)
			r36 = r60
			r33 = r55
			r28 = fma(r60, r60, r27)
			r27 = fma(r38, r32, r56)
			r56 = A.ScaleAttr[2]
			r38 = fma(r41, r32, r58)
			r58 = fma(r26, (-2.0), r39)
			r39 = A.ScaleAttr[3]
			r26 = fma(r55, r55, r28)
			r28 = A.LocalPosAttr[1]
			r55 = A.LocalPosAttr[2]
			r41 = A.LocalPosAttr[3]
			r32 = (r3 >= 0.61000001430511475)
			r60 = (r32 and 1.0 or 0.0)
			r32 = sqrt(r26)
			r26 = (r35 * r30)
			r35 = fma(r37, (-2.0), r49)
			r37 = (r23 * r57)
			r23 = (r54 * r46)
			r54 = fma(r31, (-2.0), r25)
			r31 = (0.0 - r60)
			r25 = fma(r59, r31, r59)
			r59 = fma(r26, (-2.0), r30)
			r30 = (r3 >= 1)
			r3 = (r30 and 1.0 or 0.0)
			r30 = fma(r37, (-2.0), r57)
			r57 = fma(r23, (-2.0), r46)
			r46 = (r17 + (-0.5))
			r17 = fma(r24, r25, r50)
			r50 = (r11 + (-0.5))
			r11 = (r32 < 0.0010000000474974513)
			r32 = (r18 + (-0.5))
			r18 = (0.0 - r3)
			r24 = fma(r60, r18, r60)
			r18 = fma(r42, r25, r27)
			r27 = fma(r43, r25, r38)
			r38 = fma(r46, 0, r57)
			r57 = fma(r50, 0, r59)
			r50 = fma(r32, 0, r30)
			r32 = fma(r29, r24, r17)
			if r11 then
				r11 = (r52 * r47)
				r29 = (r52 * r34)
				r17 = (r52 * r40)
				r30 = fma(r48, r8, r11)
				r11 = fma(r48, r6, r29)
				r29 = fma(r48, r2, r17)
				r17 = fma(r51, r9, r30)
				r30 = fma(r51, r7, r11)
				r11 = fma(r51, r5, r29)
				r29 = (0.0 + r17)
				r17 = (0.0 + r30)
				r30 = (0.0 + r11)
				r53 = r30
				r36 = r17
				r33 = r29
			end
			r29 = (r53 * r53)
			r17 = fma(r45, r24, r27)
			r45 = (r15 * r36)
			r27 = fma(r44, r24, r18)
			r44 = fma(r54, r1, r50)
			r50 = fma(r3, 3, r32)
			r32 = fma(r36, r36, r29)
			r29 = (r33 * r20)
			r54 = fma(r52, r19, r28)
			r28 = fma(r3, 3, r27)
			r27 = fma(r3, 3, r17)
			r17 = fma(r48, r19, r55)
			r48 = fma(r33, r33, r32)
			r32 = (r29 == r45)
			r29 = A.EmtMat0Attr[4]
			r45 = (r54 * r34)
			r34 = rsq(r48)
			r48 = (r54 * r40)
			r40 = (r27 * r39)
			r27 = (r54 * r47)
			r54 = fma(r58, r1, r57)
			r58 = fma(r35, r1, r38)
			r1 = fma(r17, r6, r45)
			r6 = fma(r51, r19, r41)
			r51 = sin(r44)
			r19 = fma(r17, r8, r27)
			r27 = fma(r17, r2, r48)
			if r32 then
				r17 = fma(r21, 0.0010000000474974513, r15)
				r10 = r17
			end
			r17 = (r34 * r36)
			if r32 then
				r36 = fma(r13, 0.0010000000474974513, r4)
				r16 = r36
			end
			r36 = (r34 * r33)
			if r32 then
				r32 = fma(r22, 0.0010000000474974513, r20)
				r12 = r32
			end
			r32 = (r34 * r53)
			r34 = (r14 * r50)
			r50 = cos(r44)
			r44 = (0.0 - r10)
			r14 = (r17 * r44)
			r44 = (r28 * r56)
			r56 = (0.0 - r16)
			r28 = (r36 * r56)
			r56 = fma(r6, r7, r1)
			K[18] = (r34 * D[3][2])
			r34 = cos(r54)
			r7 = (0.0 - r12)
			r1 = (0.0 - r14)
			r14 = fma(r36, r7, r1)
			r1 = sin(r54)
			r54 = (0.0 - r12)
			r12 = (r32 * r54)
			r54 = (0.0 - r10)
			r10 = (0.0 - r28)
			r28 = fma(r32, r54, r10)
			K[19] = (r44 * D[3][3])
			r44 = cos(r58)
			r54 = (r14 * r14)
			r10 = sin(r58)
			r58 = (0.0 - r16)
			r16 = (0.0 - r12)
			r12 = fma(r17, r58, r16)
			K[15] = (r40 * D[3][4])
			r40 = fma(r6, r9, r19)
			r9 = fma(r28, r28, r54)
			r54 = (r34 * r50)
			r19 = fma(r12, r12, r9)
			r9 = fma(r6, r5, r27)
			r6 = rsq(r19)
			r19 = (r44 * r34)
			r27 = (r1 * r10)
			r5 = (r10 * r34)
			r34 = (r44 * r1)
			r58 = (r44 * r50)
			r44 = (r10 * r50)
			r10 = (r1 * r50)
			r1 = fma(r51, r19, r27)
			r50 = fma(r51, r27, r19)
			r19 = (r54 * r17)
			r27 = (0.0 - r5)
			r16 = fma(r51, r34, r27)
			r27 = (0.0 - r34)
			r34 = fma(r51, r5, r27)
			r27 = (r14 * r6)
			r14 = (r54 * r32)
			r5 = (r12 * r6)
			r12 = (r28 * r6)
			r6 = (r54 * r36)
			r54 = (r1 * r32)
			r28 = (r1 * r17)
			r7 = (0.0 - r27)
			r53 = fma(r51, r7, r14)
			r14 = (r17 * r5)
			r7 = (r1 * r36)
			r1 = (0.0 - r12)
			r20 = fma(r51, r1, r19)
			r19 = (r36 * r27)
			r1 = (0.0 - r5)
			r22 = fma(r51, r1, r6)
			r6 = fma(r58, r27, r54)
			r54 = (0.0 - r14)
			r14 = fma(r36, r12, r54)
			r54 = fma(r58, r12, r28)
			r28 = fma(r58, r5, r7)
			r58 = A.EmtMat2Attr[4]
			r7 = (r34 * r32)
			K[8] = (r9 + r29)
			r9 = A.EmtMat1Attr[4]
			r29 = (0.0 - r19)
			r19 = fma(r32, r5, r29)
			r29 = (r32 * r12)
			K[21] = fma(r10, r14, r53)
			r53 = fma(r44, r27, r7)
			r7 = (r34 * r17)
			K[20] = fma(r16, r14, r6)
			K[17] = fma(r10, r19, r20)
			r20 = (0.0 - r29)
			r29 = fma(r17, r27, r20)
			r20 = (r34 * r36)
			r36 = fma(r44, r12, r7)
			K[14] = fma(r50, r14, r53)
			K[16] = fma(r16, r19, r54)
			K[13] = fma(r10, r29, r22)
			r10 = fma(r44, r5, r20)
			K[11] = fma(r16, r29, r28)
			K[12] = fma(r50, r19, r36)
			K[9] = fma(r50, r29, r10)
			K[10] = (r56 + r9)
			K[7] = (r40 + r58)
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, (-1), r6)
			r6 = (K[18] * r8)
			r8 = (K[19] * r5)
			r5 = (K[15] * r7)
			r7 = (r8 * K[21])
			r9 = (r8 * K[17])
			r10 = fma(r6, K[20], r7)
			r7 = (r8 * K[13])
			r8 = fma(r6, K[16], r9)
			r9 = fma(r5, K[14], r10)
			r10 = fma(r6, K[11], r7)
			r6 = fma(r5, K[12], r8)
			r8 = (K[8] + r9)
			r9 = fma(r5, K[9], r10)
			r10 = (K[10] + r6)
			r6 = (0.0 + r8)
			r8 = (K[7] + r9)
			r9 = (0.0 + r10)
			r10 = (r6 * W[0][1])
			r5 = (r6 * W[1][1])
			r7 = (r6 * W[2][1])
			r11 = (r6 * W[9][1])
			r12 = (0.0 + r8)
			r8 = (r6 * W[8][1])
			r13 = fma(r9, W[0][2], r10)
			r10 = fma(r9, W[1][2], r5)
			r5 = fma(r9, W[2][2], r7)
			r7 = (r6 * W[3][1])
			r14 = fma(r9, W[9][2], r11)
			r11 = fma(r9, W[8][2], r8)
			r8 = fma(r12, W[0][3], r13)
			r13 = fma(r12, W[1][3], r10)
			r10 = fma(r12, W[2][3], r5)
			r5 = fma(r9, W[3][2], r7)
			r7 = fma(r12, W[9][3], r14)
			r14 = fma(r12, W[8][3], r11)
			r11 = (r8 + W[0][4])
			r8 = (r13 + W[1][4])
			r13 = (r10 + W[2][4])
			r10 = fma(r12, W[3][3], r5)
			r5 = (r7 + W[9][4])
			r7 = (r14 + W[8][4])
			r14 = (r11 * W[7][1])
			r4 = r7
			r3 = r5
			r5 = (r13 + 0.20000000298023224)
			r13 = (r11 * W[6][1])
			r11 = (r10 + W[3][4])
			r10 = fma(r8, W[7][2], r14)
			r14 = fma(r8, W[6][2], r13)
			r8 = (r6 * W[11][1])
			r6 = fma(r5, W[7][3], r10)
			r10 = fma(r5, W[6][3], r14)
			r14 = fma(r9, W[11][2], r8)
			r8 = fma(r11, W[7][4], r6)
			r6 = (1.0 / r8)
			r8 = fma(r11, W[6][4], r10)
			r10 = fma(r12, W[11][3], r14)
			r14 = (r10 + W[11][4])
			r10 = (r8 * r6)
			r8 = (r10 * r14)
			r1 = r8
			r2 = r14
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

