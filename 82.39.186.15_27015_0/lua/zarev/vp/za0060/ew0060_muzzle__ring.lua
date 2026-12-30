-- oink.industries
-- lua source: lua/zarev/vp/za0060/ew0060_muzzle__ring.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48, r49, r50, r51, r52, r53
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
			r17 = r9
			if r15 then
				r9 = rsq(r11)
				r17 = r9
			end
			if r16 then
				r9 = rsq(r13)
				r13 = r9
			else
				r13 = 0
			end
			r9 = (r14 + r12)
			if r15 then
				r12 = (r17 * r7)
				r14 = r12
			else
				r14 = 0
			end
			r12 = r14
			if r15 then
				r11 = (r17 * r5)
				r18 = r11
			else
				r18 = 0
			end
			if r15 then
				r15 = (r17 * r4)
				r17 = r15
			else
				r17 = 0
			end
			r15 = r17
			if r16 then
				r11 = (r13 * r8)
				r19 = r11
			else
				r19 = 0
			end
			if r16 then
				r11 = (r13 * r6)
				r20 = r11
			else
				r20 = 0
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
			r11 = A.RandomAttr[3]
			r21 = A.EmtMat1Attr[1]
			r22 = (r10 + r16)
			r23 = (r10 * 2.0)
			r24 = (r16 + r11)
			r25 = (r10 + r11)
			r26 = floor(r23)
			r23 = A.EmtMat0Attr[1]
			r27 = fma(r22, 0.5, (-0.5))
			r22 = fma(r24, 0.5, (-0.5))
			r24 = fma(r25, 0.5, (-0.5))
			r25 = A.EmtMat2Attr[1]
			r28 = (r1 + D[2][4])
			r29 = A.LocalVecAttr[1]
			r30 = A.LocalVecAttr[2]
			r31 = A.LocalVecAttr[3]
			r32 = (r28 * r28)
			r33 = (r3 + 0)
			r34 = (r26 < 0.0)
			r35 = (r34 and 1.0 or 0.0)
			r34 = (r26 > 0.0)
			r26 = (r34 and 1.0 or 0.0)
			r34 = (r16 * 2.0)
			r36 = floor(r34)
			r34 = (r32 * 0)
			r32 = (0.0 - r35)
			r35 = (r32 + r26)
			r26 = fma(r33, 2.9444444996339283, 0.12999999523162842)
			r32 = fma(r33, 2.9444444996339283, 0.12999999523162842)
			r37 = fma(r33, 2.9444444996339283, 0.12999999523162842)
			r33 = (r1 * r1)
			r38 = (r34 * 0.5)
			r39 = (r38 * (-1))
			r38 = (r34 * 0.5)
			r40 = (r38 * 0)
			r38 = (r34 * 0.5)
			r34 = (r38 * 0)
			r38 = (r11 * 2.0)
			r41 = (r1 < 0.0010000000474974513)
			r42 = floor(r38)
			r38 = (r33 * 0)
			r33 = fma(r28, r29, r34)
			r34 = fma(r28, r30, r39)
			r39 = fma(r28, r31, r40)
			r40 = (r36 < 0.0)
			r28 = (r40 and 1.0 or 0.0)
			r40 = (r38 * 0.5)
			r43 = (r40 * (-1))
			r40 = (r36 > 0.0)
			r36 = (r40 and 1.0 or 0.0)
			r40 = (r38 * 0.5)
			r44 = (r40 * 0)
			r40 = (r38 * 0.5)
			r38 = (r40 * 0)
			r40 = (r42 < 0.0)
			r45 = (r40 and 1.0 or 0.0)
			r40 = (r3 + (-0.18000000715255737))
			r46 = (r42 > 0.0)
			r42 = (r46 and 1.0 or 0.0)
			r46 = fma(r1, r30, r43)
			r43 = fma(r1, r31, r44)
			r44 = fma(r1, r29, r38)
			r38 = r44
			r44 = r46
			r46 = r43
			if r41 then
				r41 = (r29 * r29)
				r43 = fma(r30, r30, r41)
				r41 = fma(r31, r31, r43)
				r43 = rsq(r41)
				r41 = (r43 * r29)
				r29 = (r43 * r30)
				r30 = (r43 * r31)
				r31 = fma(r41, (-0.0010000000474974513), r33)
				r41 = fma(r29, (-0.0010000000474974513), r34)
				r29 = fma(r30, (-0.0010000000474974513), r39)
				r38 = r31
				r44 = r41
				r46 = r29
			end
			r29 = (0.0 - r38)
			r38 = (r33 + r29)
			r29 = fma(0.41463411797518368, r40, 0.6600000262260437)
			r41 = fma(0.41463411797518368, r40, 0.6600000262260437)
			r31 = fma(0.41463411797518368, r40, 0.6600000262260437)
			r40 = (0.0 - r28)
			r28 = (r40 + r36)
			r40 = A.ScaleAttr[3]
			r36 = (0.0 - r44)
			r44 = (r34 + r36)
			r36 = (r38 * r23)
			r30 = (r38 * r25)
			r43 = (r38 * r21)
			r38 = (0.0 - r45)
			r45 = (r38 + r42)
			r38 = (r27 * 0)
			r27 = (r22 * 0)
			r22 = fma(r44, r4, r36)
			r36 = (0.0 - r46)
			r46 = (r39 + r36)
			r36 = fma(r44, r7, r30)
			r30 = fma(r44, r5, r43)
			r44 = (r3 >= 0)
			r43 = (r44 and 1.0 or 0.0)
			r44 = fma(r46, r2, r22)
			r22 = fma(r27, 2.0, 0)
			r27 = fma(r46, r8, r36)
			r36 = fma(r46, r6, r30)
			r46 = (0.0 + r44)
			r44 = (r24 * 0)
			r24 = (0.0 + r27)
			r27 = fma(r38, 2.0, 0)
			r38 = fma(r43, (-0.12999999523162842), 0.12999999523162842)
			r30 = (0.0 + r36)
			r36 = (r46 * r46)
			r42 = fma(r44, 2.0, 0)
			r44 = (r3 >= 0.18000000715255737)
			r47 = (r44 and 1.0 or 0.0)
			r44 = fma(r30, r30, r36)
			r36 = (r3 >= 1)
			r3 = (r36 and 1.0 or 0.0)
			r36 = (r45 * 0)
			r45 = r46
			r46 = r30
			r30 = r24
			r48 = fma(r24, r24, r44)
			r24 = fma(r43, (-0.12999999523162842), 0.12999999523162842)
			r44 = sqrt(r48)
			r48 = fma(r43, (-0.12999999523162842), 0.12999999523162842)
			r49 = (0.0 - r47)
			r50 = fma(r43, r49, r43)
			r43 = A.InitRotateAttr[1]
			r49 = A.InitRotateAttr[2]
			r51 = A.InitRotateAttr[3]
			r52 = (0.0 - r3)
			r53 = fma(r47, r52, r47)
			r52 = (r28 * 0)
			r28 = (r22 * r36)
			r47 = (r35 * 0)
			r35 = fma(r26, r50, r38)
			r38 = A.ScaleAttr[2]
			r26 = fma(r32, r50, r24)
			r24 = fma(r37, r50, r48)
			r50 = (r44 < 0.0010000000474974513)
			r44 = fma(r29, r53, r35)
			r29 = fma(r41, r53, r26)
			r26 = (r27 * r52)
			r41 = fma(r31, r53, r24)
			r24 = fma(r3, 1, r44)
			r44 = fma(r3, 1, r29)
			r29 = fma(r26, (-2.0), r27)
			r26 = fma(r3, 1, r41)
			r3 = fma(r28, (-2.0), r22)
			r28 = (r52 * r43)
			r52 = (r36 * r49)
			r36 = (r47 * r51)
			if r50 then
				r50 = (r33 * r25)
				r22 = (r33 * r21)
				r41 = (r33 * r23)
				r27 = fma(r34, r7, r50)
				r50 = fma(r34, r5, r22)
				r22 = fma(r34, r4, r41)
				r41 = fma(r39, r8, r27)
				r27 = fma(r39, r6, r50)
				r50 = fma(r39, r2, r22)
				r22 = (0.0 + r41)
				r41 = (0.0 + r27)
				r27 = (0.0 + r50)
				r45 = r27
				r46 = r41
				r30 = r22
			end
			r22 = (r45 * r45)
			r41 = A.ScaleAttr[4]
			r27 = (r14 * r46)
			r50 = A.LocalPosAttr[1]
			r31 = A.LocalPosAttr[2]
			r53 = A.LocalPosAttr[3]
			r35 = (r30 * r18)
			r48 = fma(r46, r46, r22)
			r22 = fma(r36, (-2.0), r51)
			r36 = fma(r52, (-2.0), r49)
			r49 = fma(r28, (-2.0), r43)
			r43 = (r16 + (-0.5))
			r16 = (r10 + (-0.5))
			r10 = fma(r30, r30, r48)
			r48 = (r42 * r47)
			r47 = rsq(r10)
			r10 = (r35 == r27)
			r27 = (r11 + (-0.5))
			r11 = fma(r43, 0, r36)
			r36 = fma(r16, 0, r49)
			r16 = (r26 * r40)
			r40 = fma(r48, (-2.0), r42)
			r48 = (r44 * r38)
			r38 = A.EmtMat0Attr[4]
			r44 = fma(r27, 0, r22)
			r27 = fma(r3, r1, r11)
			r11 = fma(r29, r1, r36)
			r36 = (r9 * r24)
			K[17] = (r16 * D[3][4])
			r16 = (r47 * r46)
			r46 = fma(r33, r41, r50)
			if r10 then
				r50 = fma(r19, 0.0010000000474974513, r14)
				r12 = r50
			end
			r50 = r18
			if r10 then
				r19 = fma(r13, 0.0010000000474974513, r17)
				r15 = r19
			end
			r19 = (r47 * r30)
			r30 = (r47 * r45)
			r47 = fma(r40, r1, r44)
			r40 = (0.0 - r12)
			r1 = (r16 * r40)
			if r10 then
				r10 = fma(r20, 0.0010000000474974513, r18)
				r50 = r10
			end
			r10 = (0.0 - r15)
			r18 = (r19 * r10)
			r10 = fma(r34, r41, r31)
			r34 = cos(r27)
			r31 = (r46 * r25)
			r25 = (0.0 - r50)
			r20 = (0.0 - r1)
			r1 = fma(r19, r25, r20)
			r25 = cos(r11)
			r20 = (0.0 - r50)
			r50 = (r30 * r20)
			r20 = (0.0 - r12)
			r12 = (0.0 - r18)
			r18 = fma(r30, r20, r12)
			r20 = sin(r27)
			r27 = (r46 * r21)
			r21 = (r46 * r23)
			r23 = fma(r39, r41, r53)
			r41 = sin(r11)
			r11 = (r1 * r1)
			r53 = (0.0 - r15)
			r15 = (0.0 - r50)
			r50 = fma(r16, r53, r15)
			r15 = fma(r10, r7, r31)
			r31 = cos(r47)
			r7 = fma(r10, r4, r21)
			r21 = fma(r18, r18, r11)
			r11 = fma(r10, r5, r27)
			r27 = sin(r47)
			r47 = (r34 * r25)
			r10 = (r20 * r25)
			r5 = fma(r23, r2, r7)
			r2 = fma(r50, r50, r21)
			r21 = (r41 * r20)
			r7 = rsq(r2)
			r2 = (r34 * r41)
			r4 = fma(r23, r6, r11)
			r6 = (r25 * r31)
			r25 = (r34 * r31)
			r34 = (r41 * r31)
			r41 = (r20 * r31)
			r31 = fma(r27, r47, r21)
			r20 = fma(r27, r21, r47)
			r47 = (r6 * r16)
			r21 = (0.0 - r10)
			r11 = fma(r27, r2, r21)
			r21 = (0.0 - r2)
			r2 = fma(r27, r10, r21)
			r10 = fma(r23, r8, r15)
			r23 = (r18 * r7)
			r18 = (r50 * r7)
			r50 = (r1 * r7)
			r1 = (r6 * r30)
			r7 = (r6 * r19)
			r6 = (r31 * r30)
			r8 = (r31 * r19)
			r15 = (0.0 - r23)
			r21 = fma(r27, r15, r47)
			r47 = (r16 * r18)
			r15 = (r31 * r16)
			r31 = (0.0 - r50)
			r53 = fma(r27, r31, r1)
			r31 = (0.0 - r18)
			r1 = fma(r27, r31, r7)
			r7 = fma(r25, r50, r6)
			r6 = (r19 * r50)
			r27 = fma(r25, r18, r8)
			K[11] = (r48 * D[3][3])
			r48 = (0.0 - r47)
			r47 = fma(r19, r23, r48)
			r48 = fma(r25, r23, r15)
			K[13] = (r36 * D[3][2])
			r36 = (0.0 - r6)
			r6 = fma(r30, r18, r36)
			r36 = (r2 * r30)
			r15 = (r30 * r23)
			r30 = A.EmtMat1Attr[4]
			K[18] = fma(r34, r47, r53)
			r53 = (r2 * r16)
			r25 = fma(r41, r50, r36)
			r36 = (0.0 - r15)
			r15 = fma(r16, r50, r36)
			r50 = A.EmtMat2Attr[4]
			K[12] = fma(r11, r47, r7)
			K[21] = fma(r34, r6, r21)
			r21 = (r2 * r19)
			r2 = fma(r41, r23, r53)
			K[20] = fma(r34, r15, r1)
			K[10] = fma(r20, r47, r25)
			K[19] = fma(r11, r6, r48)
			r48 = fma(r41, r18, r21)
			K[9] = fma(r11, r15, r27)
			K[16] = fma(r20, r6, r2)
			K[15] = (r5 + r38)
			K[14] = fma(r20, r15, r48)
			K[8] = (r4 + r30)
			K[7] = (r10 + r50)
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
			r6 = (K[17] * r7)
			r7 = (K[11] * r5)
			r5 = (K[13] * r8)
			r8 = (r7 * K[18])
			r9 = (r7 * K[21])
			r10 = fma(r5, K[12], r8)
			r8 = (r7 * K[20])
			r7 = fma(r5, K[19], r9)
			r9 = fma(r6, K[10], r10)
			r10 = fma(r5, K[9], r8)
			r5 = fma(r6, K[16], r7)
			r7 = (K[15] + r9)
			r9 = fma(r6, K[14], r10)
			r10 = (K[8] + r5)
			r5 = (0.0 + r7)
			r7 = (K[7] + r9)
			r9 = (0.0 + r10)
			r10 = (r5 * W[0][1])
			r6 = (r5 * W[1][1])
			r8 = (r5 * W[2][1])
			r11 = (0.0 + r7)
			r7 = fma(r9, W[0][2], r10)
			r10 = fma(r9, W[1][2], r6)
			r6 = fma(r9, W[2][2], r8)
			r8 = (r5 * W[3][1])
			r12 = fma(r11, W[0][3], r7)
			r7 = fma(r11, W[1][3], r10)
			r10 = fma(r11, W[2][3], r6)
			r6 = fma(r9, W[3][2], r8)
			r8 = (r5 * W[11][1])
			r13 = (r12 + W[0][4])
			r12 = (r7 + W[1][4])
			r7 = (r10 + W[2][4])
			r10 = fma(r11, W[3][3], r6)
			r6 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r7 + 0.20000000298023224)
			r7 = (r10 + W[3][4])
			r10 = fma(r12, W[7][2], r6)
			r6 = fma(r12, W[6][2], r14)
			r14 = (r5 * W[9][1])
			r12 = (r5 * W[8][1])
			r5 = fma(r13, W[7][3], r10)
			r10 = fma(r13, W[6][3], r6)
			r6 = fma(r9, W[11][2], r8)
			r8 = fma(r9, W[9][2], r14)
			r14 = fma(r9, W[8][2], r12)
			r12 = fma(r7, W[7][4], r5)
			r5 = fma(r7, W[6][4], r10)
			r10 = (1.0 / r12)
			r12 = fma(r11, W[11][3], r6)
			r6 = fma(r11, W[9][3], r8)
			r8 = fma(r11, W[8][3], r14)
			r14 = (r12 + W[11][4])
			r12 = (r6 + W[9][4])
			r6 = (r8 + W[8][4])
			r8 = (r5 * r10)
			r5 = (r8 * r14)
			r4 = r6
			r3 = r12
			r1 = r5
			r2 = r14
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

