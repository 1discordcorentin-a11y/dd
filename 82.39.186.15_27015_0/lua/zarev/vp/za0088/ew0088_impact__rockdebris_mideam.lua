-- oink.industries
-- lua source: lua/zarev/vp/za0088/ew0088_impact__rockdebris_mideam.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44, r45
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
			r12 = (r4 * r4)
			r13 = (r2 * r2)
			r14 = (r5 * r5)
			r15 = fma(r6, r6, r12)
			r12 = fma(r7, r7, r13)
			r13 = A.RandomAttr[1]
			r16 = fma(r8, r8, r14)
			r14 = fma(r9, r9, r15)
			r15 = fma(r10, r10, r12)
			r12 = sqrt(r14)
			r17 = fma(r11, r11, r16)
			r16 = sqrt(r15)
			r18 = sqrt(r17)
			r19 = (r12 > 0.0)
			r12 = A.ScaleAttr[1]
			r20 = (r16 > 0.0)
			r21 = (r18 > 0.0)
			r22 = mn(0.0, r13)
			r23 = r14
			r24 = r18
			r18 = r16
			if r19 then
				r16 = rsq(r14)
				r23 = r16
			end
			if r20 then
				r16 = rsq(r15)
				r15 = r16
			else
				r15 = 0
			end
			r16 = r15
			if (not r19) then
				r24 = 0
			end
			K[15] = r24
			if r21 then
				r24 = rsq(r17)
				r17 = r24
			else
				r17 = 0
			end
			r24 = r17
			if (not r19) then
				r18 = 0
			end
			r17 = (r22 + (-0.0))
			r22 = clamp(r17, 0.0, 1.0)
			K[13] = r18
			if (not r20) then
				r16 = 0
			end
			K[25] = r16
			if (not r21) then
				r24 = 0
			end
			K[28] = r24
			r18 = (r22 + r12)
			if r19 then
				r22 = (r23 * r4)
				K[13] = r22
			end
			if r19 then
				r22 = (r23 * r6)
				K[15] = r22
			end
			if r20 then
				r22 = (r16 * r2)
				K[26] = r22
			else
				K[26] = 0
			end
			if r20 then
				r22 = (r16 * r7)
				K[18] = r22
			else
				K[18] = 0
			end
			if r21 then
				r22 = (r24 * r5)
				r12 = r22
			else
				r12 = 0
			end
			K[27] = r12
			if r21 then
				r12 = (r24 * r8)
				K[16] = r12
			else
				K[16] = 0
			end
			if r19 then
				r19 = (r23 * r9)
				K[30] = r19
			else
				K[30] = 0
			end
			if r20 then
				r20 = (r16 * r10)
				K[25] = r20
			end
			if r21 then
				r20 = (r24 * r11)
				K[28] = r20
			end
			if (not r21) then
				K[27] = 0
			end
			r21 = (1.0 / r3)
			r3 = (r1 * r21)
			r21 = A.RandomAttr[2]
			r20 = A.RandomAttr[3]
			r24 = (r13 + r21)
			r16 = (r21 + r20)
			r19 = (r13 + r20)
			r23 = fma(r24, 0.5, (-0.5))
			r24 = fma(r16, 0.5, (-0.5))
			r16 = fma(r19, 0.5, (-0.5))
			r19 = (r13 * 2.0)
			r12 = floor(r19)
			r19 = (r3 + 0)
			r22 = (r12 > 0.0)
			r17 = (r22 and 1.0 or 0.0)
			r22 = (r21 * 2.0)
			r15 = (r3 + (-0.86000001430511475))
			r14 = floor(r22)
			r22 = fma(r19, 7.4999999689559136, 0)
			r25 = (r12 < 0.0)
			r12 = (r25 and 1.0 or 0.0)
			r25 = (r20 * 2.0)
			r26 = fma(r19, 7.4999999689559136, 0)
			r27 = floor(r25)
			r25 = fma(r19, 7.4999999689559136, 0)
			r19 = (0.0 - r12)
			r12 = (r19 + r17)
			r17 = (r3 + (-0.059999998658895493))
			r19 = (r3 + (-0.34999999403953552))
			r28 = fma(0.24137928952572571, r17, 0.44999998807907104)
			r29 = fma(0.24137928952572571, r17, 0.44999998807907104)
			r30 = fma(0.24137928952572571, r17, 0.44999998807907104)
			r17 = fma((-0.20588232973867659), r19, 0.51999998092651367)
			r31 = fma((-0.20588232973867659), r19, 0.51999998092651367)
			r32 = fma((-0.20588232973867659), r19, 0.51999998092651367)
			r19 = (r14 < 0.0)
			r33 = (r19 and 1.0 or 0.0)
			r19 = (r3 + (-0.68999999761581421))
			r34 = (r14 > 0.0)
			r14 = (r34 and 1.0 or 0.0)
			r34 = (r27 < 0.0)
			r35 = (r34 and 1.0 or 0.0)
			r34 = (r27 > 0.0)
			r27 = (r34 and 1.0 or 0.0)
			r34 = fma((-1.1764704026153114), r19, 0.44999998807907104)
			r36 = fma((-1.1764704026153114), r19, 0.44999998807907104)
			r37 = fma((-1.1764704026153114), r19, 0.44999998807907104)
			r19 = (0.0 - r33)
			r33 = (r19 + r14)
			r14 = (0.0 - r35)
			r35 = (r14 + r27)
			r27 = (r3 >= 0)
			r14 = (r27 and 1.0 or 0.0)
			r27 = fma((-1.7857144681775026), r15, 0.25)
			r19 = (r3 >= 0.059999998658895493)
			r38 = (r19 and 1.0 or 0.0)
			r19 = fma((-1.7857144681775026), r15, 0.25)
			r39 = fma((-1.7857144681775026), r15, 0.25)
			r15 = (r1 * (-0.014499555797527194))
			r40 = fma(r14, 0, 0)
			r41 = (r24 * 0.069813169538974762)
			r24 = (r23 * 0.069813169538974762)
			r23 = fma(r14, 0, 0)
			r42 = fma(r14, 0, 0)
			r43 = (0.0 - r38)
			r44 = fma(r14, r43, r14)
			r43 = (r16 * 0.069813169538974762)
			r16 = fma(r41, 2.0, 0.069813169538974762)
			r41 = exp2(r15)
			r15 = fma(r24, 2.0, 0.069813169538974762)
			r24 = fma(r26, r44, r42)
			r42 = fma(r43, 2.0, 0.069813169538974762)
			r43 = fma(r22, r44, r23)
			r23 = fma(r25, r44, r40)
			r44 = A.InitRotateAttr[1]
			r25 = A.InitRotateAttr[2]
			r40 = A.InitRotateAttr[3]
			r22 = (r3 >= 0.34999999403953552)
			r26 = (r22 and 1.0 or 0.0)
			r22 = (r35 * 1)
			r35 = (r33 * 1)
			r33 = (0.0 - r26)
			r14 = fma(r38, r33, r38)
			r38 = (r3 >= 0.68999999761581421)
			r33 = (r38 and 1.0 or 0.0)
			r38 = fma(r41, (-100.00009536752259), 100.00009536752259)
			r41 = (r15 * r35)
			r45 = fma(r28, r14, r43)
			r28 = (0.0 - r33)
			r43 = fma(r26, r28, r26)
			r28 = fma(r29, r14, r24)
			r24 = fma(r30, r14, r23)
			r14 = (r12 * 1)
			r12 = fma(r17, r43, r45)
			r45 = (r16 * r22)
			r17 = fma(r31, r43, r28)
			r28 = fma(r32, r43, r24)
			r43 = (r1 + D[2][4])
			r1 = (r3 >= 0.86000001430511475)
			r24 = (r1 and 1.0 or 0.0)
			r1 = fma(r41, (-2.0), r15)
			r41 = fma(r45, (-2.0), r16)
			r45 = (r35 * r44)
			r35 = (r42 * r14)
			r16 = (r22 * r25)
			r22 = (0.0 - r24)
			r15 = fma(r33, r22, r33)
			r33 = (r14 * r40)
			r14 = fma(r45, (-2.0), r44)
			r45 = fma(r35, (-2.0), r42)
			r42 = fma(r16, (-2.0), r25)
			r16 = fma(r34, r15, r12)
			r34 = fma(r36, r15, r17)
			r36 = fma(r33, (-2.0), r40)
			r33 = fma(r37, r15, r28)
			r37 = (r43 * (-0.024736707014441341))
			r28 = exp2(r37)
			r37 = fma((-58.322032077986435), r28, 58.322032077986435)
			r28 = (0.0 - r37)
			r37 = (r43 + r28)
			r28 = (r37 * 58.823461763664348)
			r37 = (r28 * 0.0043000001460313797)
			r28 = (r37 * 0)
			r15 = (r37 * (-1))
			r40 = (r37 * 0)
			r37 = (r43 * (-0.024736707014441341))
			r43 = exp2(r37)
			r37 = fma(r43, (-58.823461763664348), 58.823461763664348)
			r43 = (r3 >= 1)
			r3 = (r43 and 1.0 or 0.0)
			r43 = A.LocalVecAttr[1]
			r17 = A.LocalVecAttr[2]
			r12 = A.LocalVecAttr[3]
			r25 = (r15 * K[16])
			r35 = A.ScaleAttr[4]
			r44 = (r15 * K[18])
			r22 = (r15 * K[15])
			r15 = (r13 + (-0.5))
			r13 = (r20 + (-0.5))
			r20 = (0.0 - r3)
			r32 = fma(r24, r20, r24)
			r20 = fma(r28, K[27], r25)
			r25 = (r21 + (-0.5))
			r21 = fma(r28, K[26], r44)
			r44 = fma(r28, K[13], r22)
			r22 = A.LocalPosAttr[1]
			r28 = A.LocalPosAttr[2]
			r24 = A.LocalPosAttr[3]
			r31 = fma(r13, 6.2831854820251465, r36)
			r36 = fma(r15, 6.2831854820251465, r14)
			r15 = fma(r27, r32, r16)
			r27 = A.ScaleAttr[2]
			r16 = fma(r25, 6.2831854820251465, r42)
			r25 = fma(r19, r32, r34)
			r19 = A.ScaleAttr[3]
			r34 = fma(r39, r32, r33)
			r33 = fma(r40, K[30], r44)
			r44 = fma(r40, K[25], r21)
			r21 = fma(r40, K[28], r20)
			r20 = fma(r45, r38, r31)
			r45 = fma(r1, r38, r36)
			r1 = fma(r41, r38, r16)
			r38 = fma(r37, r43, r33)
			r43 = fma(r37, r17, r44)
			r17 = fma(r37, r12, r21)
			r12 = fma(r3, 0, r15)
			r15 = fma(r3, 0, r25)
			r25 = cos(r45)
			r21 = fma(r3, 0, r34)
			r3 = cos(r1)
			r34 = sin(r1)
			r1 = fma(r38, r35, r22)
			r38 = cos(r20)
			r22 = fma(r43, r35, r28)
			r43 = sin(r20)
			r20 = fma(r17, r35, r24)
			r17 = (r15 * r27)
			r15 = (r18 * r12)
			r12 = (r21 * r19)
			r21 = (r1 * r9)
			r9 = (r1 * r6)
			K[9] = sin(r45)
			r45 = (r1 * r4)
			K[12] = (r17 * D[3][3])
			K[23] = (r25 * r3)
			K[10] = (r12 * D[3][4])
			r12 = (r3 * r38)
			r17 = (r34 * r38)
			K[14] = (r25 * r38)
			r38 = (r43 * r34)
			K[17] = (r25 * r43)
			r1 = (r25 * r34)
			r25 = fma(r22, r10, r21)
			r21 = A.EmtMat1Attr[4]
			K[21] = (r15 * D[3][2])
			r15 = (r3 * r43)
			r43 = A.EmtMat0Attr[4]
			r3 = fma(r22, r7, r9)
			r9 = A.EmtMat2Attr[4]
			r7 = (0.0 - r15)
			K[29] = fma(K[9], r17, r7)
			r7 = fma(r22, r2, r45)
			K[7] = fma(K[9], r12, r38)
			K[8] = fma(K[9], r38, r12)
			r38 = fma(r20, r8, r3)
			r3 = fma(r20, r5, r7)
			r7 = (0.0 - r17)
			K[11] = fma(K[9], r15, r7)
			r15 = fma(r20, r11, r25)
			K[19] = (0.0 - r1)
			K[20] = (r15 + r9)
			K[24] = (r3 + r43)
			K[22] = (r38 + r21)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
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
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[10] * r7)
			r7 = (K[21] * r8)
			r8 = (K[12] * r5)
			r5 = (K[29] * r6)
			r9 = (K[14] * r6)
			r10 = fma(K[8], r7, r5)
			r5 = (K[7] * r6)
			r11 = fma(r7, K[17], r9)
			r9 = fma(r8, K[19], r10)
			r10 = (0.0 * r6)
			r6 = fma(K[11], r7, r5)
			r5 = fma(K[9], r8, r11)
			r11 = (0.0 + r9)
			r9 = fma(0.0, r7, r10)
			r10 = (0.0 - r8)
			r7 = fma(K[23], r10, r6)
			r10 = (0.0 + r5)
			r5 = (r11 * K[13])
			r6 = (r11 * K[15])
			r12 = (0.0 - r8)
			r8 = fma(0.0, r12, r9)
			r9 = (0.0 + r7)
			r7 = fma(r10, K[26], r5)
			r5 = (r11 * K[30])
			r11 = fma(r10, K[18], r6)
			r6 = (r8 + 1.0)
			r8 = fma(r9, K[27], r7)
			r7 = fma(r10, K[25], r5)
			r10 = fma(r9, K[16], r11)
			r11 = fma(K[24], r6, r8)
			r8 = fma(r9, K[28], r7)
			r7 = fma(K[22], r6, r10)
			r10 = (r11 * W[9][1])
			r9 = (r11 * W[11][1])
			r5 = (r11 * W[10][1])
			r12 = (r11 * W[8][1])
			r11 = fma(K[20], r6, r8)
			r8 = fma(r7, W[9][2], r10)
			r10 = fma(r7, W[11][2], r9)
			r9 = fma(r7, W[10][2], r5)
			r5 = fma(r7, W[8][2], r12)
			r12 = fma(r11, W[9][3], r8)
			r8 = fma(r11, W[11][3], r10)
			r10 = fma(r11, W[10][3], r9)
			r9 = fma(r11, W[8][3], r5)
			r5 = (r12 + W[9][4])
			r12 = (r8 + W[11][4])
			r8 = (r10 + W[10][4])
			r10 = (r9 + W[8][4])
			r2 = r10
			r4 = r5
			r1 = r8
			r3 = r12
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

