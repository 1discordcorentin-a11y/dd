-- oink.industries
-- lua source: lua/zarev/vp/za0412/ew0412_impact__happa.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45, r46, r47, r48, r49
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
			r10 = (r2 * r2)
			r11 = fma(r5, r5, r9)
			r9 = fma(r6, r6, r10)
			r10 = fma(r7, r7, r11)
			r11 = A.RandomAttr[1]
			r12 = fma(r8, r8, r9)
			r9 = sqrt(r10)
			r13 = sqrt(r12)
			r14 = (r9 > 0.0)
			r9 = A.ScaleAttr[1]
			r15 = (r13 > 0.0)
			r13 = mn(0.0, r11)
			if r14 then
				r16 = rsq(r10)
				r10 = r16
			else
				r10 = 0
			end
			r16 = r10
			if r15 then
				r10 = rsq(r12)
				r12 = r10
			else
				r12 = 0
			end
			r10 = r12
			if (not r14) then
				r16 = 0
			end
			r12 = r16
			r17 = (r13 + (-0.0))
			r13 = clamp(r17, 0.0, 1.0)
			if (not r15) then
				r10 = 0
			end
			r17 = (r13 + r9)
			r9 = r10
			if r14 then
				r13 = (r16 * r7)
				r18 = r13
			else
				r18 = 0
			end
			r13 = r18
			if r14 then
				r19 = (r16 * r5)
				r20 = r19
			else
				r20 = 0
			end
			if r15 then
				r19 = (r10 * r8)
				r21 = r19
			else
				r21 = 0
			end
			if r15 then
				r19 = (r10 * r6)
				r22 = r19
			else
				r22 = 0
			end
			if r14 then
				r14 = (r16 * r4)
				r12 = r14
			end
			r14 = r12
			if r15 then
				r15 = (r10 * r2)
				r9 = r15
			end
			r15 = (1.0 / r3)
			r3 = (r1 * r15)
			r15 = A.EmtMat2Attr[1]
			r10 = A.EmtMat1Attr[1]
			r16 = A.LocalDiffAttr[1]
			r19 = A.LocalDiffAttr[2]
			r23 = A.LocalDiffAttr[3]
			r24 = A.EmtMat0Attr[1]
			r25 = A.RandomAttr[2]
			r26 = A.RandomAttr[3]
			r27 = (r16 * r15)
			r28 = (r16 * r10)
			r29 = (r11 * 2.0)
			r30 = (r16 * r24)
			r16 = floor(r29)
			r29 = fma(r7, r19, r27)
			r27 = fma(r5, r19, r28)
			r28 = fma(r4, r19, r30)
			r30 = (r11 + r25)
			r19 = (r25 + r26)
			r31 = (r11 + r26)
			r32 = fma(r30, 0.5, (-0.5))
			r30 = fma(r19, 0.5, (-0.5))
			r19 = fma(r31, 0.5, (-0.5))
			r31 = (r16 < 0.0)
			r33 = (r31 and 1.0 or 0.0)
			r31 = (r16 > 0.0)
			r16 = (r31 and 1.0 or 0.0)
			r31 = (r25 * 2.0)
			r34 = floor(r31)
			r31 = fma(r8, r23, r29)
			r29 = (r3 + 0)
			r35 = fma(r6, r23, r27)
			r27 = fma(r2, r23, r28)
			r28 = (r3 + (-0.05000000074505806))
			r23 = fma(13.599999940395355, r29, 0)
			r36 = fma(13.599999940395355, r29, 0)
			r37 = fma(13.599999940395355, r29, 0)
			r29 = (r26 * 2.0)
			r38 = floor(r29)
			r29 = (r34 < 0.0)
			r39 = (r29 and 1.0 or 0.0)
			r29 = fma(r28, 3.1999997615814331, 0.68000000715255737)
			r40 = (r34 > 0.0)
			r34 = (r40 and 1.0 or 0.0)
			r40 = fma(r28, 3.1999997615814331, 0.68000000715255737)
			r41 = fma(r28, 3.1999997615814331, 0.68000000715255737)
			r28 = (r32 * 0)
			r32 = (r30 * 0)
			r30 = (0.0 - r33)
			r33 = (r30 + r16)
			r16 = (r3 >= 0)
			r30 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r39)
			r39 = (r16 + r34)
			r16 = (r19 * 0)
			r19 = (r3 + (-0.15000000596046448))
			r34 = (r3 >= 0.05000000074505806)
			r42 = (r34 and 1.0 or 0.0)
			r34 = fma(r28, 2.0, 0.052359879016876221)
			r28 = fma(r32, 2.0, 0.052359879016876221)
			r32 = fma(r30, 0, 0)
			r43 = fma(r30, 0, 0)
			r44 = (r1 * (-0.014499555797527194))
			r1 = fma(r30, 0, 0)
			r45 = fma(r16, 2.0, 0.052359879016876221)
			r16 = fma((-1.1764705964850719), r19, 1)
			r46 = fma((-1.1764705964850719), r19, 1)
			r47 = fma((-1.1764705964850719), r19, 1)
			r19 = (0.0 - r30)
			r48 = fma(r42, r19, r30)
			r19 = (r3 >= 0.15000000596046448)
			r30 = (r19 and 1.0 or 0.0)
			r19 = (r39 * 1)
			r39 = (r38 < 0.0)
			r49 = (r39 and 1.0 or 0.0)
			r39 = (0.0 + r31)
			r31 = (r38 > 0.0)
			r38 = (r31 and 1.0 or 0.0)
			r31 = fma(r23, r48, r1)
			r1 = exp2(r44)
			r44 = fma(r36, r48, r32)
			r32 = (0.0 - r30)
			r36 = fma(r42, r32, r42)
			r42 = fma(r37, r48, r43)
			r48 = A.InitRotateAttr[1]
			r43 = A.InitRotateAttr[2]
			r37 = A.InitRotateAttr[3]
			r32 = (r3 >= 1)
			r3 = (r32 and 1.0 or 0.0)
			r32 = (0.0 - r49)
			r49 = (r32 + r38)
			K[27] = (0.0 + r35)
			K[14] = (r39 + 9.99999997E-07)
			K[15] = (0.0 + r27)
			r27 = fma(r29, r36, r31)
			r29 = fma(r40, r36, r44)
			r44 = fma(r41, r36, r42)
			r42 = (r49 * 1)
			r49 = (r34 * r19)
			r36 = (r18 * K[27])
			r41 = (K[14] * r20)
			r40 = (K[15] * K[15])
			r31 = (r33 * 1)
			r33 = fma(r1, (-100.00009536752259), 100.00009536752259)
			r1 = fma(r49, (-2.0), r34)
			r34 = (0.0 - r3)
			r49 = fma(r30, r34, r30)
			r30 = (r41 == r36)
			r36 = fma(K[27], K[27], r40)
			r40 = (r45 * r31)
			r41 = fma(r47, r49, r44)
			r44 = fma(r46, r49, r29)
			K[24] = fma(K[14], K[14], r36)
			r36 = fma(r40, (-2.0), r45)
			r40 = rsq(K[24])
			r45 = (r28 * r42)
			r29 = (r19 * r48)
			r19 = (r31 * r37)
			r31 = fma(r16, r49, r27)
			r27 = (r42 * r43)
			r42 = fma(r3, 0, r41)
			r41 = fma(r45, (-2.0), r28)
			r28 = fma(r29, (-2.0), r48)
			r48 = A.ScaleAttr[2]
			r29 = fma(r19, (-2.0), r37)
			r37 = fma(r3, 0, r31)
			r31 = fma(r3, 0, r44)
			r3 = fma(r27, (-2.0), r43)
			r43 = A.ScaleAttr[3]
			r27 = (r25 + (-0.5))
			r25 = (r26 + (-0.5))
			r26 = r20
			if r30 then
				r44 = fma(r21, 0.0010000000474974513, r18)
				r13 = r44
			end
			K[25] = (K[27] * r40)
			if r30 then
				r44 = fma(r9, 0.0010000000474974513, r12)
				r14 = r44
			end
			r44 = fma(r27, 6.2831854820251465, r3)
			r3 = fma(r25, 6.2831854820251465, r29)
			if r30 then
				r30 = fma(r22, 0.0010000000474974513, r20)
				r26 = r30
			end
			K[8] = (K[14] * r40)
			r30 = (0.0 - r13)
			r22 = (K[25] * r30)
			r30 = (r11 + (-0.5))
			r11 = fma(r41, r33, r44)
			K[18] = (K[15] * r40)
			r40 = (r17 * r37)
			r17 = (0.0 - r14)
			r37 = (K[8] * r17)
			r17 = (0.0 - r26)
			r41 = (0.0 - r22)
			r22 = fma(K[8], r17, r41)
			r41 = fma(r30, 6.2831854820251465, r28)
			r30 = fma(r36, r33, r3)
			r3 = (0.0 - r26)
			r26 = (K[18] * r3)
			r3 = (r31 * r48)
			r31 = (0.0 - r13)
			r13 = (0.0 - r37)
			r37 = fma(K[18], r31, r13)
			r31 = (r22 * r22)
			r13 = fma(r1, r33, r41)
			r33 = (r42 * r43)
			r43 = (0.0 - r14)
			r14 = (0.0 - r26)
			r26 = fma(K[25], r43, r14)
			K[12] = (r3 * D[3][3])
			r3 = fma(r37, r37, r31)
			r31 = cos(r30)
			r43 = sin(r30)
			K[9] = (r33 * D[3][4])
			r33 = cos(r13)
			r30 = sin(r13)
			K[10] = (r40 * D[3][2])
			r40 = cos(r11)
			r13 = fma(r26, r26, r3)
			r3 = sin(r11)
			r11 = rsq(r13)
			r13 = (r33 * r31)
			r14 = (r40 * r33)
			r42 = (r30 * r3)
			r41 = (r40 * r30)
			r1 = (r22 * r11)
			r22 = (r37 * r11)
			r37 = (r13 * K[25])
			r48 = (r26 * r11)
			r26 = (r3 * r33)
			r33 = (r3 * r31)
			r3 = (r13 * K[18])
			r11 = (r40 * r31)
			r40 = (r13 * K[8])
			r13 = (0.0 - r22)
			r36 = fma(r43, r13, r37)
			r13 = fma(r43, r14, r42)
			r37 = (K[25] * r48)
			r28 = (0.0 - r26)
			r17 = fma(r43, r41, r28)
			r28 = (0.0 - r41)
			r41 = fma(r43, r26, r28)
			r26 = fma(r43, r42, r14)
			r42 = (0.0 - r1)
			r14 = fma(r43, r42, r3)
			r3 = (0.0 - r48)
			r42 = fma(r43, r3, r40)
			r3 = (K[8] * r1)
			r43 = (r30 * r31)
			r31 = (r13 * K[18])
			r30 = (0.0 - r37)
			r37 = fma(K[8], r22, r30)
			r30 = (r13 * K[25])
			r40 = (r13 * K[8])
			r13 = (K[18] * r22)
			r28 = (0.0 - r3)
			r3 = fma(K[18], r48, r28)
			r28 = (r41 * K[18])
			r44 = fma(r11, r1, r31)
			K[28] = fma(r43, r37, r14)
			r14 = (r41 * K[25])
			r31 = fma(r11, r22, r30)
			r30 = (0.0 - r13)
			r13 = fma(K[25], r1, r30)
			K[7] = fma(r43, r3, r36)
			r36 = fma(r33, r1, r28)
			K[23] = fma(r17, r37, r44)
			r44 = fma(r11, r48, r40)
			r40 = fma(r33, r22, r14)
			r22 = A.LocalPosAttr[1]
			r14 = A.LocalPosAttr[2]
			r11 = A.LocalPosAttr[3]
			r1 = (r41 * K[8])
			K[13] = fma(r43, r13, r42)
			K[22] = fma(r26, r37, r36)
			K[11] = fma(r17, r3, r31)
			r31 = fma(r33, r48, r1)
			K[26] = fma(r17, r13, r44)
			K[17] = fma(r26, r3, r40)
			K[20] = fma(r26, r13, r31)
			r13 = A.EmtMat2Attr[4]
			r31 = A.EmtMat1Attr[4]
			r26 = (r15 * r22)
			r15 = (r10 * r22)
			r10 = A.EmtMat0Attr[4]
			r40 = (r24 * r22)
			r22 = fma(r7, r14, r26)
			r7 = fma(r5, r14, r15)
			r5 = fma(r4, r14, r40)
			r40 = fma(r8, r11, r22)
			r22 = fma(r6, r11, r7)
			r6 = fma(r2, r11, r5)
			K[16] = (r40 + r13)
			K[19] = (r22 + r31)
			K[21] = (r6 + r10)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21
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
			r6 = K[15]
			r9 = K[27]
			r10 = K[14]
			r11 = (K[12] * r5)
			r5 = (K[10] * r8)
			r8 = (K[9] * r7)
			r7 = (r11 * K[28])
			r12 = (r11 * K[7])
			r13 = fma(r5, K[23], r7)
			r7 = (r11 * K[13])
			r11 = fma(r5, K[11], r12)
			r12 = fma(r8, K[22], r13)
			r13 = fma(r5, K[26], r7)
			r7 = fma(r8, K[17], r11)
			r11 = (0.0 + r12)
			r12 = fma(r8, K[20], r13)
			r8 = (0.0 + r7)
			r7 = (r11 * r11)
			r13 = (0.0 + r12)
			r12 = fma(r8, r8, r7)
			r7 = fma(r13, r13, r12)
			r12 = sqrt(r7)
			r5 = (K[16] + r13)
			r14 = (r12 > 0.0)
			r12 = (K[19] + r8)
			r15 = (K[21] + r11)
			r16 = r15
			r17 = r12
			r18 = r5
			if r14 then
				r14 = (0.0 < D[2][4])
				r19 = sqrt(K[24])
				r20 = rsq(r7)
				r7 = (r19 > 0.0)
				r19 = (r11 * r20)
				r11 = (r8 * r20)
				r8 = (r13 * r20)
				if (not r14) then
					r14 = A.LocalVecAttr[1]
					r13 = A.LocalVecAttr[2]
					r20 = A.LocalVecAttr[3]
					r21 = (r14 * r14)
					r14 = fma(r13, r13, r21)
					r21 = fma(r20, r20, r14)
					r14 = sqrt(r21)
					r21 = (K[18] * r14)
					r20 = (K[25] * r14)
					r13 = (K[8] * r14)
					r6 = r21
					r9 = r20
					r10 = r13
				end
				if r7 then
					r7 = (K[18] * r19)
					r19 = (r6 * 0.5)
					r6 = (r9 * 0.5)
					r9 = (r10 * 0.5)
					r10 = fma(K[25], r11, r7)
					r7 = fma(K[8], r8, r10)
					r10 = fma(r7, r19, r15)
					r19 = fma(r7, r6, r12)
					r12 = fma(r7, r9, r5)
					r16 = r10
					r17 = r19
					r18 = r12
				end
			end
			r12 = (r16 * W[0][1])
			r19 = (r16 * W[2][1])
			r10 = (r16 * W[1][1])
			r5 = (r16 * W[9][1])
			r9 = (r16 * W[8][1])
			r7 = fma(r17, W[0][2], r12)
			r12 = fma(r17, W[2][2], r19)
			r19 = fma(r17, W[1][2], r10)
			r10 = (r16 * W[3][1])
			r6 = fma(r17, W[9][2], r5)
			r5 = fma(r17, W[8][2], r9)
			r9 = fma(r18, W[0][3], r7)
			r7 = fma(r18, W[2][3], r12)
			r12 = fma(r18, W[1][3], r19)
			r19 = fma(r17, W[3][2], r10)
			r10 = fma(r18, W[8][3], r5)
			r5 = (r9 + W[0][4])
			r9 = (r7 + W[2][4])
			r7 = (r12 + W[1][4])
			r12 = fma(r18, W[3][3], r19)
			r19 = (r5 * W[7][1])
			r15 = (r9 + 0.5)
			r9 = (r12 + W[3][4])
			r12 = fma(r7, W[7][2], r19)
			r19 = (r5 * W[6][1])
			r5 = fma(r15, W[7][3], r12)
			r12 = fma(r7, W[6][2], r19)
			r19 = (r16 * W[11][1])
			r16 = fma(r9, W[7][4], r5)
			r5 = fma(r15, W[6][3], r12)
			r12 = (1.0 / r16)
			r16 = fma(r17, W[11][2], r19)
			r19 = fma(r18, W[9][3], r6)
			r6 = fma(r9, W[6][4], r5)
			r5 = fma(r18, W[11][3], r16)
			r18 = (r19 + W[9][4])
			r19 = (r6 * r12)
			r12 = (r5 + W[11][4])
			r5 = (r10 + W[8][4])
			r10 = (r19 * r12)
			r3 = r5
			r4 = r18
			r1 = r10
			r2 = r12
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

