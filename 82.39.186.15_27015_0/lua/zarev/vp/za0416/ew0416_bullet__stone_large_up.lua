-- oink.industries
-- lua source: lua/zarev/vp/za0416/ew0416_bullet__stone_large_up.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48, r49, r50, r51, r52, r53, r54, r55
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
				r11 = r9
			else
				r11 = 0
			end
			r9 = r11
			if r16 then
				r11 = rsq(r13)
				r17 = r11
			end
			if (not r15) then
				r9 = 0
			end
			r11 = r9
			r13 = (r14 + r12)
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
				r9 = (r17 * r8)
				r20 = r9
			else
				r20 = 0
			end
			if r16 then
				r9 = (r17 * r6)
				r21 = r9
			else
				r21 = 0
			end
			if r16 then
				r16 = (r17 * r2)
				r17 = r16
			else
				r17 = 0
			end
			r16 = (1.0 / r3)
			r3 = (r1 * r16)
			r16 = A.RandomAttr[2]
			r9 = A.RandomAttr[3]
			r22 = A.EmtMat2Attr[1]
			r23 = A.EmtMat1Attr[1]
			r24 = (r10 + r16)
			r25 = (r16 + r9)
			r26 = (r10 + r9)
			r27 = (r10 * 2.0)
			r28 = floor(r27)
			r27 = fma(r24, 0.5, (-0.5))
			r24 = fma(r25, 0.5, (-0.5))
			r25 = fma(r26, 0.5, (-0.5))
			r26 = (r1 + D[2][4])
			r29 = A.EmtMat0Attr[1]
			r30 = (r28 < 0.0)
			r31 = (r30 and 1.0 or 0.0)
			r30 = A.LocalVecAttr[1]
			r32 = A.LocalVecAttr[2]
			r33 = A.LocalVecAttr[3]
			r34 = (r28 > 0.0)
			r28 = (r34 and 1.0 or 0.0)
			r34 = (r16 * 2.0)
			r35 = (0.0 - r31)
			r31 = (r35 + r28)
			r28 = floor(r34)
			r34 = (r26 * (-0.036525840746621956))
			r35 = exp2(r34)
			r34 = fma((-39.49792778235846), r35, 39.49792778235846)
			r35 = (0.0 - r34)
			r34 = (r26 + r35)
			r35 = (r34 * 40.000038147009036)
			r34 = (r35 * 0.0044999998062849045)
			r35 = (r34 * 0)
			r36 = (r34 * (-1))
			r37 = (r34 * 0)
			r34 = (r26 * (-0.036525840746621956))
			r26 = exp2(r34)
			r34 = fma(r26, (-40.000038147009036), 40.000038147009036)
			r26 = (r9 * 2.0)
			r38 = (r1 < 0.0010000000474974513)
			r39 = floor(r26)
			r26 = fma(r34, r33, r37)
			r37 = fma(r34, r30, r35)
			r35 = fma(r34, r32, r36)
			r34 = (r28 < 0.0)
			r36 = (r34 and 1.0 or 0.0)
			r34 = (r1 * (-0.036525840746621956))
			r40 = exp2(r34)
			r34 = fma((-39.49792778235846), r40, 39.49792778235846)
			r40 = (0.0 - r34)
			r34 = (r1 + r40)
			r40 = (r34 * 40.000038147009036)
			r34 = (r40 * 0.0044999998062849045)
			r40 = (r34 * 0)
			r41 = (r34 * (-1))
			r42 = (r34 * 0)
			r34 = (r1 * (-0.036525840746621956))
			r43 = exp2(r34)
			r34 = fma(r43, (-40.000038147009036), 40.000038147009036)
			r43 = (r28 > 0.0)
			r28 = (r43 and 1.0 or 0.0)
			r43 = (r3 + 0)
			r44 = (r39 < 0.0)
			r45 = (r44 and 1.0 or 0.0)
			r44 = (r3 + (-0.25999999046325684))
			r46 = (r39 > 0.0)
			r39 = (r46 and 1.0 or 0.0)
			r46 = fma(r34, r32, r41)
			r41 = fma(r34, r33, r42)
			r42 = fma(r34, r30, r40)
			r40 = r42
			r42 = r46
			r46 = r41
			if r38 then
				r38 = (r30 * r30)
				r41 = fma(r32, r32, r38)
				r38 = fma(r33, r33, r41)
				r41 = rsq(r38)
				r38 = (r41 * r30)
				r30 = (r41 * r32)
				r32 = (r41 * r33)
				r33 = fma(r38, (-0.0010000000474974513), r37)
				r38 = fma(r30, (-0.0010000000474974513), r35)
				r30 = fma(r32, (-0.0010000000474974513), r26)
				r40 = r33
				r42 = r38
				r46 = r30
			end
			r30 = (0.0 - r40)
			r40 = (r37 + r30)
			r30 = (0.0 - r42)
			r42 = (r35 + r30)
			r30 = (0.0 - r46)
			r46 = (r26 + r30)
			r30 = fma(r43, 0, 1)
			r38 = fma(r43, 0, 1)
			r33 = fma(r43, 0, 1)
			r43 = (r40 * r29)
			r32 = (r40 * r23)
			r41 = (r40 * r22)
			r40 = (0.0 - r36)
			r36 = (r40 + r28)
			r28 = (0.0 - r45)
			r45 = (r28 + r39)
			r28 = fma((-1.3513513339358236), r44, 1)
			r39 = fma(r42, r4, r43)
			r43 = fma(r42, r5, r32)
			r32 = fma(r42, r7, r41)
			r42 = fma((-1.3513513339358236), r44, 1)
			r41 = fma(r46, r2, r39)
			r39 = fma(r46, r6, r43)
			r43 = fma((-1.3513513339358236), r44, 1)
			r44 = (r27 * 0)
			r27 = (0.0 + r41)
			r41 = fma(r46, r8, r32)
			r32 = (r25 * 0.034906584769487381)
			r25 = (0.0 + r39)
			r39 = A.ScaleAttr[2]
			r46 = (r24 * 0)
			r24 = (r3 >= 0)
			r40 = (r24 and 1.0 or 0.0)
			r24 = (r27 * r27)
			r34 = fma(r44, 2.0, 0)
			r44 = fma(r32, 2.0, 0.087266460061073303)
			r32 = (0.0 + r41)
			r41 = fma(r25, r25, r24)
			r24 = (r3 >= 0.25999999046325684)
			r47 = (r24 and 1.0 or 0.0)
			r24 = fma(r46, 2.0, 0)
			r46 = fma(r40, (-1), 1)
			r48 = r27
			r27 = r25
			r25 = r32
			r49 = A.ScaleAttr[3]
			r50 = fma(r32, r32, r41)
			r32 = fma(r40, (-1), 1)
			r41 = (0.0 - r47)
			r51 = fma(r40, r41, r40)
			r41 = sqrt(r50)
			r50 = (r3 >= 1)
			r3 = (r50 and 1.0 or 0.0)
			r50 = fma(r40, (-1), 1)
			r40 = A.InitRotateAttr[1]
			r52 = A.InitRotateAttr[2]
			r53 = A.InitRotateAttr[3]
			r54 = (r36 * 0)
			r36 = (r45 * 0)
			r45 = fma(r30, r51, r32)
			r30 = fma(r33, r51, r46)
			r33 = fma(r38, r51, r50)
			r51 = A.ScaleAttr[4]
			r38 = (0.0 - r3)
			r50 = fma(r47, r38, r47)
			r38 = A.LocalPosAttr[1]
			r47 = A.LocalPosAttr[2]
			r46 = A.LocalPosAttr[3]
			r32 = (r41 < 0.0010000000474974513)
			r41 = (r31 * 1)
			r31 = (r24 * r36)
			r55 = fma(r28, r50, r45)
			r45 = fma(r42, r50, r33)
			r42 = fma(r43, r50, r30)
			r50 = (r34 * r54)
			r30 = (r44 * r41)
			r43 = fma(r3, 0, r55)
			r55 = fma(r3, 0, r45)
			r45 = fma(r31, (-2.0), r24)
			r24 = fma(r3, 0, r42)
			r3 = fma(r50, (-2.0), r34)
			r34 = fma(r30, (-2.0), r44)
			r30 = (r54 * r40)
			r54 = (r36 * r52)
			r36 = (r41 * r53)
			if r32 then
				r32 = (r37 * r23)
				r41 = (r37 * r22)
				r44 = (r37 * r29)
				r50 = fma(r35, r5, r32)
				r32 = fma(r35, r7, r41)
				r41 = fma(r35, r4, r44)
				r44 = fma(r26, r6, r50)
				r50 = fma(r26, r8, r32)
				r32 = fma(r26, r2, r41)
				r41 = (0.0 + r44)
				r44 = (0.0 + r50)
				r50 = (0.0 + r32)
				r48 = r50
				r27 = r41
				r25 = r44
			end
			r44 = (r48 * r48)
			r41 = fma(r30, (-2.0), r40)
			r40 = (r10 + (-0.5))
			r10 = (r12 * r27)
			r30 = (r25 * r19)
			r50 = fma(r36, (-2.0), r53)
			r36 = fma(r27, r27, r44)
			r44 = (r9 + (-0.5))
			r9 = fma(r40, 0, r41)
			r41 = fma(r54, (-2.0), r52)
			r52 = (r16 + (-0.5))
			r16 = (r30 == r10)
			r30 = fma(r25, r25, r36)
			r36 = (r55 * r39)
			r39 = rsq(r30)
			r30 = fma(r44, 6.2831854820251465, r50)
			r44 = fma(r26, r51, r46)
			r46 = fma(r52, 0, r41)
			r41 = (r13 * r43)
			r13 = fma(r37, r51, r38)
			K[14] = (r36 * D[3][3])
			r36 = fma(r34, r1, r30)
			r30 = fma(r3, r1, r9)
			r9 = fma(r45, r1, r46)
			if r16 then
				r1 = fma(r20, 0.0010000000474974513, r12)
				r14 = r1
			end
			if r16 then
				r1 = fma(r17, 0.0010000000474974513, r11)
				r15 = r1
			end
			if r16 then
				r16 = fma(r21, 0.0010000000474974513, r19)
				r18 = r16
			end
			r16 = (r39 * r27)
			r27 = (r39 * r25)
			r25 = (r39 * r48)
			r48 = fma(r35, r51, r47)
			K[12] = (r41 * D[3][2])
			r41 = (0.0 - r14)
			r51 = (r16 * r41)
			r41 = (0.0 - r15)
			r35 = (r27 * r41)
			r41 = (r13 * r22)
			r22 = (r13 * r23)
			r23 = cos(r36)
			r47 = (0.0 - r18)
			r39 = (0.0 - r51)
			r51 = fma(r27, r47, r39)
			r47 = (0.0 - r14)
			r14 = (0.0 - r35)
			r35 = fma(r25, r47, r14)
			r47 = (0.0 - r18)
			r18 = (r25 * r47)
			r47 = (r24 * r49)
			r49 = sin(r30)
			r24 = (r51 * r51)
			r14 = cos(r30)
			r30 = cos(r9)
			r39 = fma(r48, r7, r41)
			r41 = sin(r9)
			r9 = (0.0 - r15)
			r15 = (0.0 - r18)
			r18 = fma(r16, r9, r15)
			r15 = sin(r36)
			r36 = fma(r35, r35, r24)
			K[7] = (r47 * D[3][4])
			r47 = (r13 * r29)
			r29 = A.EmtMat0Attr[4]
			r13 = fma(r48, r5, r22)
			r5 = fma(r44, r8, r39)
			r39 = fma(r18, r18, r36)
			r36 = rsq(r39)
			r39 = (r49 * r23)
			r8 = (r49 * r30)
			r22 = (r49 * r41)
			r49 = (r14 * r41)
			r24 = (r41 * r23)
			r41 = fma(r48, r4, r47)
			r4 = (r30 * r14)
			r47 = (r14 * r23)
			r14 = (r30 * r23)
			r30 = (0.0 - r49)
			r23 = fma(r15, r8, r30)
			r30 = (0.0 - r8)
			r8 = fma(r15, r49, r30)
			r49 = fma(r44, r2, r41)
			r41 = fma(r15, r4, r22)
			r2 = (r51 * r36)
			r51 = (r47 * r25)
			r30 = (r18 * r36)
			r18 = fma(r15, r22, r4)
			r22 = (r35 * r36)
			r35 = (r41 * r25)
			r36 = (r41 * r16)
			r4 = (r41 * r27)
			r41 = (0.0 - r2)
			r48 = fma(r15, r41, r51)
			r41 = (r16 * r30)
			r51 = fma(r44, r6, r13)
			r13 = A.EmtMat1Attr[4]
			r44 = fma(r14, r2, r35)
			r35 = fma(r14, r22, r36)
			r36 = (r47 * r16)
			r6 = (r47 * r27)
			r47 = A.EmtMat2Attr[4]
			r9 = fma(r14, r30, r4)
			r4 = (r27 * r2)
			r14 = (0.0 - r41)
			r41 = fma(r27, r22, r14)
			r14 = (r8 * r27)
			r27 = (0.0 - r22)
			r7 = fma(r15, r27, r36)
			r27 = (0.0 - r30)
			r36 = fma(r15, r27, r6)
			r15 = (r25 * r22)
			r27 = (r8 * r16)
			r6 = (r8 * r25)
			r8 = (0.0 - r4)
			r4 = fma(r25, r30, r8)
			K[18] = fma(r39, r41, r48)
			r48 = fma(r24, r30, r14)
			r14 = (0.0 - r15)
			r15 = fma(r16, r2, r14)
			r16 = fma(r24, r22, r27)
			r22 = fma(r24, r2, r6)
			K[8] = fma(r39, r4, r7)
			K[21] = fma(r23, r41, r44)
			K[20] = fma(r39, r15, r36)
			K[11] = (r49 + r29)
			K[19] = fma(r23, r4, r35)
			K[13] = fma(r18, r41, r22)
			K[17] = fma(r23, r15, r9)
			K[16] = fma(r18, r4, r16)
			K[15] = (r51 + r13)
			K[10] = fma(r18, r15, r48)
			K[9] = (r5 + r47)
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
			r5 = fma(0.5, 0, r6)
			r6 = (K[14] * r5)
			r5 = (K[12] * r8)
			r8 = (K[7] * r7)
			r7 = (r6 * K[18])
			r9 = (r6 * K[8])
			r10 = fma(r5, K[21], r7)
			r7 = (r6 * K[20])
			r6 = fma(r5, K[19], r9)
			r9 = fma(r8, K[13], r10)
			r10 = fma(r5, K[17], r7)
			r5 = fma(r8, K[16], r6)
			r6 = (K[11] + r9)
			r9 = fma(r8, K[10], r10)
			r10 = (K[15] + r5)
			r5 = (0.0 + r6)
			r6 = (K[9] + r9)
			r9 = (0.0 + r10)
			r10 = (r5 * W[0][1])
			r8 = (r5 * W[1][1])
			r7 = (0.0 + r6)
			r6 = (r5 * W[2][1])
			r11 = fma(r9, W[0][2], r10)
			r10 = fma(r9, W[1][2], r8)
			r8 = fma(r9, W[2][2], r6)
			r6 = fma(r7, W[0][3], r11)
			r11 = (r5 * W[3][1])
			r12 = fma(r7, W[1][3], r10)
			r10 = (r5 * W[11][1])
			r13 = fma(r7, W[2][3], r8)
			r8 = (r6 + W[0][4])
			r6 = fma(r9, W[3][2], r11)
			r11 = (r12 + W[1][4])
			r12 = (r5 * W[9][1])
			r14 = (r5 * W[8][1])
			r5 = (r13 + W[2][4])
			r13 = (r8 * W[7][1])
			r15 = fma(r7, W[3][3], r6)
			r6 = (r8 * W[6][1])
			r8 = fma(r9, W[11][2], r10)
			r10 = (r5 + 0)
			r5 = fma(r11, W[7][2], r13)
			r13 = (r15 + W[3][4])
			r15 = fma(r11, W[6][2], r6)
			r6 = fma(r9, W[9][2], r12)
			r12 = fma(r9, W[8][2], r14)
			r14 = fma(r7, W[11][3], r8)
			r8 = fma(r10, W[7][3], r5)
			r5 = fma(r10, W[6][3], r15)
			r15 = fma(r7, W[9][3], r6)
			r6 = fma(r13, W[7][4], r8)
			r8 = fma(r7, W[8][3], r12)
			r7 = (1.0 / r6)
			r6 = fma(r13, W[6][4], r5)
			r13 = (r14 + W[11][4])
			r4 = r13
			r14 = (r6 * r7)
			r6 = (r15 + W[9][4])
			r15 = (r8 + W[8][4])
			r2 = r6
			r6 = (r14 * r13)
			r3 = r15
			r1 = r6
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

