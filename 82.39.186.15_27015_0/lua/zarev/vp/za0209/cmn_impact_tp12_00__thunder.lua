-- oink.industries
-- lua source: lua/zarev/vp/za0209/cmn_impact_tp12_00__thunder.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39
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
			r14 = (r5 * r5)
			r15 = (r2 * r2)
			r16 = fma(r6, r6, r13)
			r13 = fma(r8, r8, r14)
			r14 = fma(r7, r7, r15)
			r15 = A.RandomAttr[1]
			r17 = fma(r9, r9, r16)
			r16 = fma(r11, r11, r13)
			r13 = sqrt(r17)
			r18 = fma(r10, r10, r14)
			r14 = sqrt(r16)
			r19 = sqrt(r18)
			r20 = (r13 > 0.0)
			r21 = (r14 > 0.0)
			r22 = (r19 > 0.0)
			r23 = mn(0.0, r15)
			r24 = r17
			r25 = r14
			r14 = r13
			r13 = r19
			if r20 then
				r19 = rsq(r17)
				r24 = r19
			end
			if r21 then
				r19 = rsq(r16)
				r16 = r19
			else
				r16 = 0
			end
			r19 = r16
			if (not r20) then
				r25 = 0
			end
			K[17] = r25
			if r22 then
				r25 = rsq(r18)
				r14 = r25
			end
			if (not r20) then
				r13 = 0
			end
			r25 = (r23 + (-0.0))
			r23 = clamp(r25, 0.0, 1.0)
			K[15] = r13
			if (not r21) then
				r19 = 0
			end
			K[32] = r19
			r13 = (r23 + r12)
			if r20 then
				r23 = (r24 * r4)
				K[15] = r23
			end
			if r20 then
				r23 = (r24 * r6)
				K[17] = r23
			end
			if r21 then
				r23 = (r19 * r5)
				r12 = r23
			else
				r12 = 0
			end
			K[19] = r12
			if r21 then
				r12 = (r19 * r8)
				K[20] = r12
			else
				K[20] = 0
			end
			if r20 then
				r20 = (r24 * r9)
				K[26] = r20
			else
				K[26] = 0
			end
			if r22 then
				r20 = (r14 * r2)
				K[30] = r20
			else
				K[30] = 0
			end
			if r22 then
				r20 = (r14 * r7)
				K[22] = r20
			else
				K[22] = 0
			end
			if r22 then
				r22 = (r14 * r10)
				K[29] = r22
			else
				K[29] = 0
			end
			if r21 then
				r22 = (r19 * r11)
				K[32] = r22
			end
			if (not r21) then
				K[19] = 0
			end
			r21 = (1.0 / r3)
			r3 = (r1 * r21)
			r21 = A.RandomAttr[2]
			r22 = A.RandomAttr[3]
			r19 = (r15 + r21)
			r14 = (r15 * 2.0)
			r20 = (r21 + r22)
			r24 = floor(r14)
			r14 = (r15 + r22)
			r12 = fma(r19, 0.5, (-0.5))
			r19 = fma(r20, 0.5, (-0.5))
			r20 = fma(r14, 0.5, (-0.5))
			r14 = (r21 * 2.0)
			r23 = floor(r14)
			r14 = (r24 < 0.0)
			r25 = (r14 and 1.0 or 0.0)
			r14 = (r24 > 0.0)
			r24 = (r14 and 1.0 or 0.0)
			r14 = (0.0 - r25)
			r25 = (r14 + r24)
			r24 = (r3 + 0)
			r14 = (r23 < 0.0)
			r18 = (r14 and 1.0 or 0.0)
			r14 = (r23 > 0.0)
			r23 = (r14 and 1.0 or 0.0)
			r14 = fma(r24, 10.625000162981454, 0.15000000596046448)
			r16 = fma(r24, 10.625000162981454, 0.15000000596046448)
			r17 = fma(r24, 10.625000162981454, 0.15000000596046448)
			r24 = (0.0 - r18)
			r18 = (r24 + r23)
			r23 = (r22 * 2.0)
			r24 = (r3 + (-0.079999998211860657))
			r26 = floor(r23)
			r23 = (r3 >= 0)
			r27 = (r23 and 1.0 or 0.0)
			r23 = (r3 >= 0.079999998211860657)
			r28 = (r23 and 1.0 or 0.0)
			r23 = (r12 * 0)
			r12 = fma(r24, 0, 1)
			r29 = fma(r24, 2.7065217442359839, 1)
			r30 = fma(r24, 0, 1)
			r24 = fma(r27, (-0.15000000596046448), 0.15000000596046448)
			r31 = (r26 < 0.0)
			r32 = (r31 and 1.0 or 0.0)
			r31 = A.ScaleAttr[3]
			r33 = fma(r27, (-0.15000000596046448), 0.15000000596046448)
			r34 = (r20 * 0)
			r20 = fma(r27, (-0.15000000596046448), 0.15000000596046448)
			r35 = (r26 > 0.0)
			r26 = (r35 and 1.0 or 0.0)
			r35 = (r19 * 0)
			r19 = (0.0 - r28)
			r36 = fma(r27, r19, r27)
			r27 = A.ScaleAttr[2]
			r19 = fma(r23, 2.0, 0)
			r23 = fma(r34, 2.0, 0)
			r34 = (r18 * 0)
			r18 = (0.0 - r32)
			r32 = (r18 + r26)
			r26 = fma(r35, 2.0, 0)
			r35 = fma(r14, r36, r24)
			r14 = A.InitRotateAttr[1]
			r24 = A.InitRotateAttr[2]
			r18 = A.InitRotateAttr[3]
			r37 = fma(r16, r36, r20)
			r20 = fma(r17, r36, r33)
			r33 = (r3 >= 1)
			r3 = (r33 and 1.0 or 0.0)
			r33 = (r32 * 0)
			r32 = A.ScaleAttr[4]
			r17 = (r25 * 0)
			r25 = A.LocalPosAttr[1]
			r36 = A.LocalPosAttr[2]
			r16 = A.LocalPosAttr[3]
			r38 = (0.0 - r3)
			r39 = fma(r28, r38, r28)
			r38 = (r19 * r34)
			r28 = fma(r12, r39, r35)
			r12 = fma(r29, r39, r37)
			r29 = fma(r30, r39, r20)
			r39 = A.LocalVecAttr[1]
			r20 = A.LocalVecAttr[2]
			r30 = A.LocalVecAttr[3]
			r37 = (r1 + D[2][4])
			r35 = fma(r38, (-2.0), r19)
			r38 = (r26 * r33)
			r19 = fma(r3, 1, r28)
			r28 = fma(r3, 3.4900000095367432, r12)
			r12 = fma(r3, 1, r29)
			r29 = (r34 * r14)
			r34 = (r33 * r24)
			r33 = (r23 * r17)
			r3 = (r17 * r18)
			r17 = fma(r38, (-2.0), r26)
			r26 = fma(r29, (-2.0), r14)
			r29 = fma(r34, (-2.0), r24)
			r34 = fma(r33, (-2.0), r23)
			r23 = fma(r3, (-2.0), r18)
			r18 = (r37 * (-0.11247471066569367))
			r3 = exp2(r18)
			r18 = fma((-12.826839130869992), r3, 12.826839130869992)
			r3 = (0.0 - r18)
			r18 = (r37 + r3)
			r3 = (r18 * 13.333335452609928)
			r18 = (r3 * 0)
			r3 = (r18 * 0)
			r33 = (r18 * (-1))
			r24 = (r18 * 0)
			r18 = (r37 * (-0.11247471066569367))
			r37 = exp2(r18)
			r18 = fma(r37, (-13.333335452609928), 13.333335452609928)
			r37 = (r15 + (-0.5))
			r15 = (r21 + (-0.5))
			r21 = (r22 + (-0.5))
			r22 = fma(r18, r39, r3)
			r3 = fma(r18, r20, r33)
			r20 = fma(r18, r30, r24)
			r18 = fma(r37, 0, r26)
			r37 = fma(r15, 6.2831854820251465, r29)
			r15 = fma(r21, 6.2831854820251465, r23)
			r21 = fma(r22, r32, r25)
			r25 = fma(r3, r32, r36)
			r36 = fma(r20, r32, r16)
			r32 = fma(r35, r1, r18)
			r35 = fma(r17, r1, r37)
			r37 = fma(r34, r1, r15)
			r15 = (r21 * r9)
			r9 = A.EmtMat0Attr[4]
			r34 = (r28 * r27)
			r28 = (r21 * r4)
			r4 = A.EmtMat1Attr[4]
			r27 = (r21 * r6)
			r21 = cos(r32)
			r6 = sin(r32)
			r32 = (r13 * r19)
			r19 = cos(r35)
			r13 = sin(r35)
			K[25] = (r34 * D[3][3])
			r34 = cos(r37)
			r35 = fma(r25, r2, r28)
			r28 = sin(r37)
			r37 = fma(r25, r10, r15)
			r15 = fma(r25, r7, r27)
			r27 = A.EmtMat2Attr[4]
			r7 = (r12 * r31)
			K[33] = (r32 * D[3][2])
			r32 = fma(r36, r5, r35)
			r5 = fma(r36, r11, r37)
			r11 = fma(r36, r8, r15)
			r36 = (r21 * r19)
			r8 = (r6 * r19)
			K[8] = (r7 * D[3][4])
			K[10] = (r34 * r21)
			K[31] = (r34 * r19)
			K[18] = (0.0 - r28)
			r19 = (r6 * r13)
			K[13] = (r32 + r9)
			r9 = (r21 * r13)
			K[16] = (r34 * r13)
			K[27] = fma(r28, r36, r19)
			K[28] = (r34 * r6)
			K[21] = (r11 + r4)
			r4 = (0.0 - W[17][1])
			r11 = (K[13] + r4)
			K[24] = fma(r28, r19, r36)
			r19 = (0.0 - r9)
			K[34] = fma(r28, r8, r19)
			r19 = (0.0 - r8)
			K[7] = fma(r28, r9, r19)
			r28 = (0.0 - W[17][2])
			r9 = (K[21] + r28)
			r28 = (r11 * r11)
			K[23] = (r5 + r27)
			r27 = fma(r9, r9, r28)
			r9 = (0.0 - W[17][3])
			r28 = (K[23] + r9)
			r9 = fma(r28, r28, r27)
			r28 = sqrt(r9)
			r9 = mn(r28, 4.5)
			K[9] = (r9 * 0.22222222222222221)
			K[14] = (0.0 - K[13])
			K[11] = (0.0 - K[23])
			K[12] = (0.0 - K[21])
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[25] * r5)
			r5 = (K[33] * r8)
			r8 = (r6 * K[18])
			r9 = (K[8] * r7)
			r7 = fma(r5, K[31], r8)
			r8 = (r6 * K[10])
			r10 = fma(K[16], r9, r7)
			r7 = fma(r5, K[27], r8)
			r8 = (r6 * K[28])
			r11 = (0.0 + r10)
			r10 = fma(K[7], r9, r7)
			r7 = fma(r5, K[34], r8)
			r8 = (0.0 * r6)
			r6 = (r11 * K[15])
			r12 = (0.0 + r10)
			r10 = fma(K[24], r9, r7)
			r7 = fma(0.0, r5, r8)
			r5 = (r11 * K[26])
			r8 = fma(r12, K[30], r6)
			r6 = (r11 * K[17])
			r11 = (0.0 + r10)
			r10 = fma(0.0, r9, r7)
			r9 = fma(r12, K[29], r5)
			r5 = fma(r12, K[22], r6)
			r12 = fma(r11, K[19], r8)
			r8 = (r10 + 1.0)
			r10 = fma(r11, K[32], r9)
			r9 = fma(r11, K[20], r5)
			r5 = fma(K[13], r8, r12)
			r12 = fma(K[23], r8, r10)
			r10 = fma(K[21], r8, r9)
			r8 = (K[14] + r5)
			r5 = (K[11] + r12)
			r12 = (K[12] + r10)
			r10 = fma(K[9], r8, K[13])
			r8 = fma(K[9], r5, K[23])
			r5 = fma(K[9], r12, K[21])
			r12 = (r10 * W[11][1])
			r9 = (r10 * W[10][1])
			r11 = (r10 * W[8][1])
			r6 = (r10 * W[9][1])
			r10 = fma(r5, W[11][2], r12)
			r12 = fma(r5, W[10][2], r9)
			r9 = fma(r5, W[8][2], r11)
			r11 = fma(r5, W[9][2], r6)
			r6 = fma(r8, W[11][3], r10)
			r10 = fma(r8, W[10][3], r12)
			r12 = fma(r8, W[8][3], r9)
			r9 = fma(r8, W[9][3], r11)
			r8 = (r6 + W[11][4])
			r6 = (r10 + W[10][4])
			r10 = (r12 + W[8][4])
			r12 = (r9 + W[9][4])
			r3 = r10
			r4 = r12
			r1 = r6
			r2 = r8
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

