-- oink.industries
-- lua source: lua/zarev/vp/za0370/ew0370_bullet__line_mdl.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43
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
			r3 = W[18][2]
		else
			r3 = 0
		end
		if K[5] then
			r2 = (r3 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[6]) then
		else
			r2 = A.RandomAttr[1]
			r3 = A.RandomAttr[2]
			r4 = A.RandomAttr[3]
			r5 = A.EmtMat2Attr[1]
			r6 = A.EmtMat2Attr[2]
			r7 = A.EmtMat2Attr[3]
			r8 = A.LocalPosAttr[1]
			r9 = A.LocalPosAttr[2]
			r10 = A.LocalPosAttr[3]
			r11 = A.EmtMat0Attr[1]
			r12 = A.EmtMat0Attr[2]
			r13 = A.EmtMat0Attr[3]
			r14 = A.EmtMat1Attr[1]
			r15 = A.EmtMat1Attr[2]
			r16 = A.EmtMat1Attr[3]
			r17 = (r2 + r3)
			r18 = A.ScaleAttr[1]
			r19 = A.ScaleAttr[2]
			r20 = A.ScaleAttr[3]
			r21 = (r3 + r4)
			r22 = (r2 + r4)
			r23 = mn(0.0, r2)
			r24 = fma(r17, 0.5, (-0.5))
			r17 = fma(r21, 0.5, (-0.5))
			r21 = fma(r22, 0.5, (-0.5))
			r22 = (r5 * r8)
			r25 = (r17 * 0)
			r17 = (r21 * 0)
			r21 = (r11 * r8)
			r26 = fma(r6, r9, r22)
			r22 = (r14 * r8)
			r8 = fma(r12, r9, r21)
			r21 = (r3 * 2.0)
			r27 = fma(r7, r10, r26)
			r26 = floor(r21)
			r21 = fma(r15, r9, r22)
			r22 = (r4 * 2.0)
			r9 = (r2 * 2.0)
			r28 = floor(r22)
			r22 = floor(r9)
			r9 = (r20 * 1)
			r20 = (r19 * 1)
			r19 = fma(r13, r10, r8)
			r8 = (r23 + (-0.0))
			r23 = clamp(r8, 0.0, 1.0)
			K[17] = (r9 * D[3][4])
			K[31] = (r20 * D[3][3])
			r20 = (r26 < 0.0)
			r9 = (r20 and 1.0 or 0.0)
			r20 = (r23 + r18)
			r23 = (r26 > 0.0)
			r26 = (r23 and 1.0 or 0.0)
			r23 = (r28 < 0.0)
			r18 = (r23 and 1.0 or 0.0)
			r23 = (r12 * r12)
			r8 = (r28 > 0.0)
			r28 = (r8 and 1.0 or 0.0)
			r8 = (r11 * r11)
			r29 = (r22 < 0.0)
			r30 = (r29 and 1.0 or 0.0)
			r29 = (r20 * 1)
			r20 = (r22 > 0.0)
			r22 = (r20 and 1.0 or 0.0)
			r20 = fma(r16, r10, r21)
			r21 = A.EmtMat2Attr[4]
			r10 = (0.0 - r9)
			r9 = (r10 + r26)
			r26 = A.EmtMat0Attr[4]
			r10 = (0.0 - r18)
			r18 = (r10 + r28)
			r10 = A.EmtMat1Attr[4]
			r28 = (r24 * 0)
			r24 = fma(r14, r14, r8)
			r8 = (0.0 - r30)
			r30 = (r8 + r22)
			r22 = (r9 * 0)
			r9 = (r18 * 0)
			r18 = fma(r5, r5, r24)
			r24 = r18
			r8 = r11
			r31 = r14
			r32 = r5
			r33 = r16
			r34 = r7
			r35 = r13
			r36 = r15
			r37 = r6
			r38 = r12
			r39 = sqrt(r18)
			r40 = fma(r15, r15, r23)
			r23 = A.InitRotateAttr[1]
			r41 = A.InitRotateAttr[2]
			r42 = A.InitRotateAttr[3]
			r43 = fma(r28, 2.0, 0)
			r28 = fma(r17, 2.0, 0)
			r17 = (r30 * 1)
			r30 = fma(r25, 2.0, 0)
			K[16] = (r27 + r21)
			r27 = fma(r6, r6, r40)
			K[26] = (r19 + r26)
			r19 = sqrt(r27)
			r26 = (r43 * r22)
			r40 = (r28 * r17)
			K[25] = (r20 + r10)
			r10 = (r13 * r13)
			r20 = r27
			r21 = fma(r26, (-2.0), r43)
			r43 = (r39 > 0.0)
			K[19] = (r29 * D[3][2])
			r29 = fma(r16, r16, r10)
			r10 = (r19 > 0.0)
			if r43 then
				r19 = rsq(r18)
				r24 = r19
			end
			r19 = (r22 * r23)
			r22 = fma(r7, r7, r29)
			r29 = fma(r40, (-2.0), r28)
			r28 = sqrt(r22)
			r40 = (r17 * r42)
			r17 = r22
			if r10 then
				r18 = rsq(r27)
				r20 = r18
			end
			r18 = (r9 * r41)
			r27 = fma(r19, (-2.0), r23)
			r23 = (r2 + (-0.5))
			r2 = (r30 * r9)
			r9 = fma(r40, (-2.0), r42)
			r42 = fma(r18, (-2.0), r41)
			r18 = (r4 + (-0.5))
			r4 = (r3 + (-0.5))
			r3 = fma(r23, 0, r27)
			r27 = fma(r2, (-2.0), r30)
			r30 = (r28 > 0.0)
			r28 = (0.0 - W[17][2])
			r2 = (K[25] + r28)
			r28 = fma(r18, 6.2831854820251465, r9)
			r9 = fma(r4, 0, r42)
			r4 = fma(r21, r1, r3)
			if r43 then
				r21 = (r24 * r11)
				r8 = r21
			end
			K[12] = r8
			if r30 then
				r8 = rsq(r22)
				r17 = r8
			end
			r8 = fma(r29, r1, r28)
			r28 = fma(r27, r1, r9)
			r27 = (0.0 - W[17][1])
			r9 = (K[26] + r27)
			if r43 then
				r27 = (r24 * r14)
				r31 = r27
			end
			r27 = cos(r4)
			r14 = sin(r4)
			K[21] = r31
			if r43 then
				r31 = (r24 * r5)
				r32 = r31
			end
			r31 = cos(r8)
			K[34] = sin(r8)
			r8 = (r9 * r9)
			r9 = cos(r28)
			K[14] = r32
			if r30 then
				r32 = (r17 * r16)
				r33 = r32
			end
			r32 = sin(r28)
			K[7] = r33
			if r30 then
				r33 = (r17 * r7)
				r34 = r33
			end
			K[32] = r34
			if r30 then
				r34 = (r17 * r13)
				r35 = r34
			end
			K[28] = r35
			if r10 then
				r35 = (r20 * r15)
				r36 = r35
			end
			K[30] = r36
			if r10 then
				r36 = (r20 * r6)
				r37 = r36
			end
			r36 = fma(r2, r2, r8)
			K[35] = r37
			if r10 then
				r37 = (r20 * r12)
				r38 = r37
			end
			K[9] = r38
			if (not r43) then
				K[14] = 0
			end
			if (not r43) then
				K[21] = 0
			end
			K[33] = (r31 * r27)
			if (not r10) then
				K[35] = 0
			end
			if (not r43) then
				K[12] = 0
			end
			r43 = (r14 * r9)
			r38 = (r27 * r9)
			K[20] = (r31 * r9)
			r9 = (r14 * r32)
			r37 = (r27 * r32)
			r27 = (r31 * r32)
			K[11] = (r31 * r14)
			K[13] = fma(K[34], r38, r9)
			r31 = (0.0 - r37)
			K[15] = fma(K[34], r43, r31)
			r31 = (0.0 - r43)
			r43 = fma(K[34], r37, r31)
			K[36] = (0.0 - r27)
			r27 = fma(K[34], r9, r38)
			r9 = (0.0 - W[17][3])
			r38 = (K[16] + r9)
			K[29] = (0.0 - r43)
			if (not r10) then
				K[30] = 0
			end
			if (not r10) then
				K[9] = 0
			end
			r10 = fma(r38, r38, r36)
			K[27] = (0.0 - r27)
			r27 = sqrt(r10)
			if (not r30) then
				K[28] = 0
			end
			r10 = (K[26] * W[10][1])
			r38 = (K[26] * W[11][1])
			if (not r30) then
				K[7] = 0
			end
			r36 = fma(K[25], W[10][2], r10)
			r10 = fma(K[25], W[11][2], r38)
			r38 = mn(r27, 6)
			if (not r30) then
				K[32] = 0
			end
			r30 = fma(K[16], W[10][3], r36)
			r36 = fma(K[16], W[11][3], r10)
			r10 = (r30 + W[10][4])
			r30 = (r36 + W[11][4])
			K[22] = (r38 * 0.16666666666666666)
			K[10] = (0.0 - K[26])
			r38 = fma(0.0, r10, r30)
			r36 = fma(0.0, r30, r10)
			r30 = (1.0 / r38)
			K[23] = (0.0 - K[25])
			K[24] = (0.0 - K[16])
			r38 = (r36 * r30)
			r30 = (0.0 - W[18][2])
			r36 = fma(r38, W[18][4], r30)
			r30 = (1.0 / r36)
			r36 = (0.0 - W[18][3])
			r38 = fma(r30, r36, (-3))
			r30 = (r38 * 0.33333333333333331)
			r38 = clamp(r30, 0.0, 1.0)
			K[18] = (r38 <= 0.0)
			if (not K[18]) then
			else
				K[8] = (W[18][2] * 5.0)
			end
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
			r8 = fma(0.5, (-0.5), r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[17] * r7)
			r7 = (K[31] * r5)
			r5 = (K[19] * r8)
			r8 = (0.0 - r6)
			r9 = (K[34] * r8)
			r8 = (K[33] * r6)
			r10 = fma(K[20], r5, r9)
			r9 = (0.0 * r6)
			r11 = (K[11] * r6)
			r6 = fma(r7, K[36], r10)
			r10 = fma(r5, K[13], r8)
			r8 = fma(0.0, r5, r9)
			r9 = fma(K[15], r5, r11)
			r5 = (0.0 + r6)
			r6 = fma(r7, K[29], r10)
			r10 = fma(r7, K[27], r9)
			r9 = (0.0 + r6)
			r6 = (r5 * K[14])
			r11 = (r5 * K[21])
			r12 = (r5 * K[12])
			r5 = (0.0 - r7)
			r7 = fma(0.0, r5, r8)
			r8 = (0.0 + r10)
			r10 = fma(r9, K[35], r6)
			r6 = fma(r9, K[30], r11)
			r11 = fma(r9, K[9], r12)
			r12 = fma(r8, K[28], r11)
			r11 = fma(r8, K[7], r6)
			r6 = (r7 + 1.0)
			r7 = fma(r8, K[32], r10)
			r10 = fma(K[26], r6, r12)
			r12 = fma(K[25], r6, r11)
			r11 = fma(K[16], r6, r7)
			r7 = (K[10] + r10)
			r10 = (K[23] + r12)
			r12 = (K[24] + r11)
			r11 = fma(K[22], r7, K[26])
			r7 = fma(K[22], r10, K[25])
			r10 = fma(K[22], r12, K[16])
			r12 = (r11 * W[11][1])
			r6 = (r11 * W[10][1])
			r8 = (r11 * W[9][1])
			r9 = (r11 * W[8][1])
			r11 = fma(r7, W[11][2], r12)
			r12 = fma(r7, W[10][2], r6)
			r6 = fma(r7, W[9][2], r8)
			r8 = fma(r7, W[8][2], r9)
			r7 = fma(r10, W[11][3], r11)
			r11 = fma(r10, W[10][3], r12)
			r12 = fma(r10, W[9][3], r6)
			r6 = fma(r10, W[8][3], r8)
			r10 = (r11 + W[10][4])
			r11 = (r7 + W[11][4])
			r7 = (r12 + W[9][4])
			r12 = (r6 + W[8][4])
			r3 = r12
			r4 = r7
			r1 = r10
			r2 = r11
			if (not K[18]) then
			else
				r1 = K[8]
				r3 = 0
				r4 = 0
			end
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

