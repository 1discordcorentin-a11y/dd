-- oink.industries
-- lua source: lua/zarev/vp/za0442/ew0442_head__rock01.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43, r44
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
			r12 = A.ScaleAttr[1]
			r13 = (r4 * r4)
			r14 = (r2 * r2)
			r15 = (r5 * r5)
			r16 = fma(r6, r6, r13)
			r13 = fma(r7, r7, r14)
			r14 = A.RandomAttr[1]
			r17 = fma(r8, r8, r15)
			r15 = fma(r9, r9, r16)
			r16 = fma(r10, r10, r13)
			r13 = sqrt(r15)
			r18 = fma(r11, r11, r17)
			r17 = sqrt(r16)
			r19 = sqrt(r18)
			r20 = (r13 > 0.0)
			r21 = (r17 > 0.0)
			r17 = (r19 > 0.0)
			r22 = mn(0.0, r14)
			r23 = r15
			r24 = r13
			r13 = r19
			if r20 then
				r19 = rsq(r15)
				r23 = r19
			end
			if r21 then
				r19 = rsq(r16)
				r16 = r19
			else
				r16 = 0
			end
			r19 = r16
			if r17 then
				r16 = rsq(r18)
				r24 = r16
			end
			if (not r20) then
				r13 = 0
			end
			r16 = (r22 + (-0.0))
			r22 = clamp(r16, 0.0, 1.0)
			K[23] = r13
			if (not r21) then
				r19 = 0
			end
			K[9] = r19
			r13 = (r22 + r12)
			if r20 then
				r22 = (r23 * r4)
				K[23] = r22
			end
			if r20 then
				r22 = (r23 * r6)
				K[14] = r22
			else
				K[14] = 0
			end
			if r21 then
				r22 = (r19 * r2)
				K[26] = r22
			else
				K[26] = 0
			end
			if r21 then
				r22 = (r19 * r7)
				K[19] = r22
			else
				K[19] = 0
			end
			if r20 then
				r20 = (r23 * r9)
				K[30] = r20
			else
				K[30] = 0
			end
			if r21 then
				r21 = (r19 * r10)
				K[9] = r21
			end
			if r17 then
				r21 = (r24 * r5)
				r19 = r21
			else
				r19 = 0
			end
			K[24] = r19
			if r17 then
				r19 = (r24 * r8)
				K[20] = r19
			else
				K[20] = 0
			end
			if r17 then
				r19 = (r24 * r11)
				K[28] = r19
			else
				K[28] = 0
			end
			if (not r17) then
				K[24] = 0
			end
			r17 = (1.0 / r3)
			r3 = (r1 * r17)
			r17 = A.RandomAttr[3]
			r19 = A.RandomAttr[2]
			r24 = (r14 + r17)
			r21 = fma(r24, 0.5, (-0.5))
			r24 = (r14 + r19)
			r20 = (r19 + r17)
			r23 = fma(r24, 0.5, (-0.5))
			r24 = fma(r20, 0.5, (-0.5))
			r20 = (r3 >= 0)
			r22 = (r20 and 1.0 or 0.0)
			r20 = fma(r22, (-0.5), 0.5)
			r12 = (r14 * 2.0)
			r16 = floor(r12)
			r12 = (r16 < 0.0)
			r18 = (r12 and 1.0 or 0.0)
			r12 = (r16 > 0.0)
			r16 = (r12 and 1.0 or 0.0)
			r12 = (r3 + 0)
			r15 = (0.0 - r18)
			r18 = (r15 + r16)
			r15 = (r19 * 2.0)
			r16 = (r3 + (-0.05000000074505806))
			r25 = fma(r12, 9.9999998509883898, 0.5)
			r26 = fma(r12, 9.9999998509883898, 0.5)
			r27 = fma(r12, 9.9999998509883898, 0.5)
			r12 = floor(r15)
			r15 = (r17 * 2.0)
			r28 = fma((-0.22727277114494573), r16, 1)
			r29 = floor(r15)
			r15 = fma((-0.22727277114494573), r16, 1)
			r30 = fma((-0.22727277114494573), r16, 1)
			r16 = (r3 + (-0.40000000596046448))
			r31 = (r3 + (-0.27000001072883606))
			r32 = fma((-0.7532571810187132), r16, 0.36364001035690308)
			r33 = fma((-0.7532571810187132), r16, 0.36364001035690308)
			r34 = fma((-0.7532571810187132), r16, 0.36364001035690308)
			r16 = fma(r22, (-0.5), 0.5)
			r35 = (r12 < 0.0)
			r36 = (r35 and 1.0 or 0.0)
			r35 = fma((-4.5104615325363424), r31, 0.94999998807907104)
			r37 = (r12 > 0.0)
			r12 = (r37 and 1.0 or 0.0)
			r37 = fma((-4.5104615325363424), r31, 0.94999998807907104)
			r38 = fma((-4.5104615325363424), r31, 0.94999998807907104)
			r31 = (r3 + (-0.75))
			r39 = (r29 < 0.0)
			r40 = (r39 and 1.0 or 0.0)
			r39 = (0.0 - r36)
			r36 = (r39 + r12)
			r12 = (r29 > 0.0)
			r29 = (r12 and 1.0 or 0.0)
			r12 = fma(r31, (-0.40000000596046448), 0.10000000149011612)
			r39 = fma(r31, (-0.40000000596046448), 0.10000000149011612)
			r41 = fma(r31, (-0.40000000596046448), 0.10000000149011612)
			r31 = (r3 >= 0.05000000074505806)
			r42 = (r31 and 1.0 or 0.0)
			r31 = (r21 * 0.034906584769487381)
			r21 = (0.0 - r40)
			r40 = (r21 + r29)
			r29 = (r1 * (-0.014499555797527194))
			r21 = fma(r22, (-0.5), 0.5)
			r43 = (r24 * 0.034906584769487381)
			r24 = (0.0 - r42)
			r44 = fma(r22, r24, r22)
			r22 = (r23 * 0.034906584769487381)
			r23 = fma(r31, 2.0, 0.10471975803375244)
			r31 = fma(r25, r44, r20)
			r25 = exp2(r29)
			r29 = (r3 >= 0.27000001072883606)
			r20 = (r29 and 1.0 or 0.0)
			r29 = fma(r22, 2.0, 0.10471975803375244)
			r22 = fma(r43, 2.0, 0.10471975803375244)
			r43 = fma(r26, r44, r16)
			r26 = fma(r27, r44, r21)
			r44 = A.InitRotateAttr[1]
			r21 = A.InitRotateAttr[2]
			r27 = A.InitRotateAttr[3]
			r16 = (r36 * 1)
			r36 = (0.0 - r20)
			r24 = fma(r42, r36, r42)
			r42 = (r3 >= 0.40000000596046448)
			r36 = (r42 and 1.0 or 0.0)
			r42 = (r40 * 1)
			r40 = fma(r25, (-100.00009536752259), 100.00009536752259)
			r25 = fma(r28, r24, r31)
			r28 = (0.0 - r36)
			r31 = fma(r20, r28, r20)
			r28 = fma(r15, r24, r43)
			r15 = fma(r30, r24, r26)
			r30 = (r29 * r16)
			r24 = (r18 * 1)
			r18 = fma(r35, r31, r25)
			r25 = fma(r37, r31, r28)
			r37 = fma(r38, r31, r15)
			r38 = (r1 + D[2][4])
			r1 = fma(r30, (-2.0), r29)
			r30 = (r3 >= 0.75)
			r29 = (r30 and 1.0 or 0.0)
			r30 = (r23 * r24)
			r15 = (r22 * r42)
			r31 = (r16 * r44)
			r16 = (r24 * r27)
			r24 = (0.0 - r29)
			r28 = fma(r36, r24, r36)
			r24 = (r42 * r21)
			r42 = fma(r30, (-2.0), r23)
			r30 = fma(r31, (-2.0), r44)
			r31 = fma(r15, (-2.0), r22)
			r15 = fma(r32, r28, r18)
			r32 = fma(r33, r28, r25)
			r33 = fma(r34, r28, r37)
			r37 = fma(r24, (-2.0), r21)
			r21 = fma(r16, (-2.0), r27)
			r27 = (r3 >= 1)
			r3 = (r27 and 1.0 or 0.0)
			r27 = (r38 * (-0.18442457895482067))
			r16 = exp2(r27)
			r27 = fma((-7.8226830077428211), r16, 7.8226830077428211)
			r16 = (0.0 - r27)
			r27 = (r38 + r16)
			r16 = (r27 * 8.3333330021964311)
			r27 = (r16 * 0.0010000000474974513)
			r16 = (r27 * 0)
			r24 = (r27 * (-1))
			r34 = (r27 * 0)
			r27 = (r38 * (-0.18442457895482067))
			r38 = exp2(r27)
			r27 = fma(r38, (-8.3333330021964311), 8.3333330021964311)
			r38 = (r24 * K[19])
			r28 = A.LocalVecAttr[1]
			r25 = A.LocalVecAttr[2]
			r18 = A.LocalVecAttr[3]
			r22 = (r24 * K[20])
			r44 = A.ScaleAttr[2]
			r23 = (r24 * K[14])
			r24 = (r14 + (-0.5))
			r14 = (0.0 - r3)
			r36 = fma(r29, r14, r29)
			r29 = A.ScaleAttr[3]
			r14 = (r17 + (-0.5))
			r17 = (r19 + (-0.5))
			r19 = fma(r16, K[26], r38)
			r38 = A.ScaleAttr[4]
			r35 = fma(r24, 6.2831854820251465, r30)
			r24 = fma(r12, r36, r15)
			r12 = fma(r39, r36, r32)
			r39 = fma(r41, r36, r33)
			r36 = A.LocalPosAttr[1]
			r41 = A.LocalPosAttr[2]
			r33 = A.LocalPosAttr[3]
			r32 = fma(r14, 6.2831854820251465, r21)
			r14 = fma(r17, 6.2831854820251465, r37)
			r37 = fma(r16, K[23], r23)
			r23 = fma(r16, K[24], r22)
			r16 = fma(r34, K[9], r19)
			r19 = fma(r1, r40, r35)
			r1 = fma(r42, r40, r32)
			r42 = fma(r31, r40, r14)
			r31 = fma(r34, K[30], r37)
			r37 = fma(r3, 0, r24)
			r24 = fma(r3, 0, r12)
			r12 = fma(r3, 0, r39)
			r3 = fma(r34, K[28], r23)
			r23 = fma(r27, r28, r31)
			r28 = cos(r42)
			r31 = sin(r42)
			r42 = fma(r27, r25, r16)
			r16 = sin(r1)
			r25 = cos(r1)
			r1 = (r13 * r37)
			K[7] = sin(r19)
			r37 = (r24 * r44)
			r44 = fma(r23, r38, r36)
			r23 = fma(r42, r38, r41)
			r42 = (r12 * r29)
			r29 = cos(r19)
			r19 = fma(r27, r18, r3)
			K[11] = (r1 * D[3][2])
			K[12] = (r37 * D[3][3])
			r37 = (r28 * r16)
			r1 = (r31 * r25)
			K[13] = (r42 * D[3][4])
			r42 = (r28 * r25)
			r3 = (r16 * r31)
			r27 = (0.0 - r37)
			K[18] = fma(K[7], r1, r27)
			r27 = fma(r19, r38, r33)
			K[16] = fma(K[7], r42, r3)
			K[17] = fma(K[7], r3, r42)
			K[22] = (r29 * r25)
			r25 = (r44 * r6)
			K[21] = (r29 * r31)
			K[27] = (r29 * r16)
			r16 = (r44 * r9)
			r9 = A.EmtMat0Attr[4]
			r31 = (r44 * r4)
			r44 = (0.0 - r1)
			K[29] = fma(K[7], r37, r44)
			r44 = fma(r23, r10, r16)
			K[10] = (r29 * r28)
			r28 = A.EmtMat1Attr[4]
			r29 = A.EmtMat2Attr[4]
			r16 = fma(r23, r2, r31)
			r2 = fma(r23, r7, r25)
			r25 = fma(r27, r5, r16)
			r5 = fma(r27, r8, r2)
			K[25] = (r25 + r9)
			r9 = fma(r27, r11, r44)
			K[15] = (r5 + r28)
			K[8] = (r9 + r29)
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[12] * r8)
			r8 = (K[11] * r6)
			r6 = (K[13] * r7)
			r7 = (r5 * K[18])
			r9 = (r5 * K[22])
			r10 = fma(r8, K[17], r7)
			r7 = (r5 * K[16])
			r11 = fma(r8, K[27], r9)
			r9 = fma(K[21], r6, r10)
			r10 = (0.0 * r5)
			r5 = fma(r8, K[29], r7)
			r7 = (0.0 - r6)
			r12 = fma(K[7], r7, r11)
			r7 = (0.0 + r9)
			r9 = fma(0.0, r8, r10)
			r10 = fma(K[10], r6, r5)
			r5 = (0.0 + r12)
			r12 = (r7 * K[23])
			r8 = fma(0.0, r6, r9)
			r9 = (r7 * K[14])
			r6 = (0.0 + r10)
			r10 = fma(r5, K[26], r12)
			r12 = (r7 * K[30])
			r7 = (r8 + 1.0)
			r8 = fma(r5, K[19], r9)
			r9 = fma(r6, K[24], r10)
			r10 = fma(r5, K[9], r12)
			r12 = fma(r6, K[20], r8)
			r8 = fma(K[25], r7, r9)
			r9 = fma(r6, K[28], r10)
			r10 = fma(K[15], r7, r12)
			r12 = (r8 * W[0][1])
			r6 = (r8 * W[2][1])
			r5 = fma(K[8], r7, r9)
			r7 = (r8 * W[1][1])
			r9 = fma(r10, W[0][2], r12)
			r12 = fma(r10, W[2][2], r6)
			r6 = (r8 * W[3][1])
			r11 = fma(r10, W[1][2], r7)
			r7 = fma(r5, W[0][3], r9)
			r9 = fma(r5, W[2][3], r12)
			r12 = fma(r5, W[1][3], r11)
			r11 = fma(r10, W[3][2], r6)
			r6 = (r7 + W[0][4])
			r7 = (r9 + W[2][4])
			r9 = (r12 + W[1][4])
			r12 = fma(r5, W[3][3], r11)
			r11 = (r6 * W[7][1])
			r13 = (r7 + 0.20000000298023224)
			r7 = (r6 * W[6][1])
			r6 = fma(r9, W[7][2], r11)
			r11 = (r12 + W[3][4])
			r12 = fma(r9, W[6][2], r7)
			r9 = fma(r13, W[7][3], r6)
			r6 = (r8 * W[11][1])
			r7 = (r8 * W[9][1])
			r14 = (r8 * W[8][1])
			r8 = fma(r13, W[6][3], r12)
			r12 = fma(r11, W[7][4], r9)
			r9 = fma(r10, W[11][2], r6)
			r6 = (1.0 / r12)
			r12 = fma(r11, W[6][4], r8)
			r8 = fma(r10, W[9][2], r7)
			r7 = fma(r10, W[8][2], r14)
			r14 = fma(r5, W[11][3], r9)
			r9 = fma(r5, W[9][3], r8)
			r8 = fma(r5, W[8][3], r7)
			r7 = (r14 + W[11][4])
			r14 = (r12 * r6)
			r4 = r7
			r12 = (r9 + W[9][4])
			r9 = (r14 * r7)
			r7 = (r8 + W[8][4])
			r2 = r7
			r3 = r12
			r1 = r9
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

