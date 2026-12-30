-- oink.industries
-- lua source: lua/zarev/vp/za0089/ew0089_charge__rock_fly.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37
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
			r12 = A.RandomAttr[1]
			r13 = (r2 * r2)
			r14 = (r5 * r5)
			r15 = (r4 * r4)
			r16 = fma(r7, r7, r13)
			r13 = fma(r8, r8, r14)
			r14 = fma(r6, r6, r15)
			r15 = fma(r10, r10, r16)
			r16 = fma(r11, r11, r13)
			r13 = sqrt(r15)
			r17 = fma(r9, r9, r14)
			r14 = sqrt(r16)
			r18 = mn(0.0, r12)
			r19 = sqrt(r17)
			r20 = (r18 + (-0.0))
			r18 = clamp(r20, 0.0, 1.0)
			r20 = (r13 > 0.0)
			r13 = (r14 > 0.0)
			r14 = (r19 > 0.0)
			r19 = A.ScaleAttr[1]
			r21 = r17
			if r20 then
				r22 = rsq(r15)
				r15 = r22
			else
				r15 = 0
			end
			K[21] = r15
			if r13 then
				r22 = rsq(r16)
				r16 = r22
			else
				r16 = 0
			end
			r22 = r16
			if r14 then
				r16 = rsq(r17)
				r21 = r16
			end
			if (not r13) then
				r22 = 0
			end
			K[20] = r22
			if r20 then
				r16 = (r15 * r2)
				K[25] = r16
			else
				K[25] = 0
			end
			if r20 then
				r16 = (r15 * r7)
				K[29] = r16
			else
				K[29] = 0
			end
			if r13 then
				r16 = (r22 * r5)
				K[24] = r16
			else
				K[24] = 0
			end
			if r13 then
				r16 = (r22 * r8)
				K[23] = r16
			else
				K[23] = 0
			end
			r16 = (r18 + r19)
			if r14 then
				r19 = (r21 * r4)
				K[26] = r19
			else
				K[26] = 0
			end
			if r14 then
				r19 = (r21 * r6)
				K[18] = r19
			else
				K[18] = 0
			end
			if r14 then
				r14 = (r21 * r9)
				K[30] = r14
			else
				K[30] = 0
			end
			if r20 then
				r20 = (r15 * r10)
				K[21] = r20
			end
			if r13 then
				r13 = (r22 * r11)
				K[20] = r13
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[2]
			r22 = A.RandomAttr[3]
			r20 = (r12 + r13)
			r15 = (r13 + r22)
			r14 = (r12 + r22)
			r21 = fma(r20, 0.5, (-0.5))
			r20 = fma(r15, 0.5, (-0.5))
			r15 = fma(r14, 0.5, (-0.5))
			r14 = (r12 * 2.0)
			r19 = floor(r14)
			r14 = (r13 * 2.0)
			r18 = (r19 < 0.0)
			r17 = (r18 and 1.0 or 0.0)
			r18 = (r19 > 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = floor(r14)
			r14 = (r22 * 2.0)
			r23 = floor(r14)
			r14 = (0.0 - r17)
			r17 = (r14 + r19)
			r19 = (r3 + 0)
			r14 = (r3 + (-0.090000003576278687))
			r24 = fma(r19, 11.111110669595242, 0)
			r25 = fma(0, r14, 1)
			r26 = (r18 < 0.0)
			r27 = (r26 and 1.0 or 0.0)
			r26 = fma(0, r14, 1)
			r28 = (r18 > 0.0)
			r18 = (r28 and 1.0 or 0.0)
			r28 = (r3 + (-0.92000001668930054))
			r29 = fma(0, r14, 1)
			r14 = fma(r19, 11.111110669595242, 0)
			r30 = (r21 * 0)
			r21 = (r20 * 0)
			r20 = fma(r19, 11.111110669595242, 0)
			r19 = (r15 * 0.27925267815589905)
			r15 = (r23 < 0.0)
			r31 = (r15 and 1.0 or 0.0)
			r15 = (r23 > 0.0)
			r23 = (r15 and 1.0 or 0.0)
			r15 = fma(r28, (-12.500002607703752), 1)
			r32 = fma(r28, (-12.500002607703752), 1)
			r33 = fma(r28, (-12.500002607703752), 1)
			r28 = fma(r30, 2.0, 0)
			r30 = fma(r21, 2.0, 0)
			r21 = (0.0 - r27)
			r27 = (r21 + r18)
			r21 = fma(r19, 2.0, 0)
			r19 = (0.0 - r31)
			r31 = (r19 + r23)
			r23 = (r3 >= 0)
			r19 = (r23 and 1.0 or 0.0)
			r23 = (r3 >= 0.090000003576278687)
			r18 = (r23 and 1.0 or 0.0)
			r23 = fma(r19, 0, 0)
			r34 = fma(r19, 0, 0)
			r35 = (0.0 - r18)
			r36 = fma(r19, r35, r19)
			r35 = fma(r19, 0, 0)
			r19 = fma(r20, r36, r35)
			r20 = fma(r24, r36, r23)
			r24 = fma(r14, r36, r34)
			r36 = (r3 >= 0.92000001668930054)
			r14 = (r36 and 1.0 or 0.0)
			r36 = (r31 * 0)
			r31 = (r27 * 0)
			r27 = A.InitRotateAttr[1]
			r34 = A.InitRotateAttr[2]
			r23 = A.InitRotateAttr[3]
			r35 = (0.0 - r14)
			r37 = fma(r18, r35, r18)
			r18 = (r3 >= 1)
			r3 = (r18 and 1.0 or 0.0)
			r18 = (r17 * 0)
			r17 = fma(r25, r37, r20)
			r25 = (0.0 - r3)
			r20 = fma(r14, r25, r14)
			r14 = fma(r26, r37, r24)
			r24 = fma(r29, r37, r19)
			r19 = fma(r15, r20, r17)
			r15 = (r21 * r18)
			r17 = fma(r33, r20, r24)
			r33 = fma(r32, r20, r14)
			r32 = (r30 * r36)
			r14 = (r31 * r27)
			r20 = (r28 * r31)
			r31 = (r1 + D[2][4])
			r24 = fma(r15, (-2.0), r21)
			r15 = (r18 * r23)
			r18 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r29 = A.LocalVecAttr[3]
			r37 = (r36 * r34)
			r36 = fma(r32, (-2.0), r30)
			r32 = fma(r14, (-2.0), r27)
			r27 = fma(r20, (-2.0), r28)
			r20 = fma(r37, (-2.0), r34)
			r37 = fma(r15, (-2.0), r23)
			r15 = (r12 + (-0.5))
			r12 = (r31 * (-0.036525840746621956))
			r23 = exp2(r12)
			r12 = fma((-39.49792778235846), r23, 39.49792778235846)
			r23 = (0.0 - r12)
			r12 = (r31 + r23)
			r23 = (r12 * 40.000038147009036)
			r12 = (r23 * 0.0044999998062849045)
			r23 = (r12 * 0)
			r34 = (r12 * (-1))
			r28 = (r12 * 0)
			r12 = (r31 * (-0.036525840746621956))
			r31 = exp2(r12)
			r12 = fma(r31, (-40.000038147009036), 40.000038147009036)
			r31 = fma(r3, 0, r19)
			r19 = fma(r3, 0, r33)
			r33 = fma(r3, 0, r17)
			r17 = fma(r15, 0, r32)
			r15 = A.ScaleAttr[2]
			r32 = A.ScaleAttr[3]
			r3 = (r22 + (-0.5))
			r22 = (r13 + (-0.5))
			r13 = fma(r3, 6.2831840515136719, r37)
			r3 = fma(r27, r1, r17)
			r27 = fma(r22, 0, r20)
			r20 = fma(r12, r21, r34)
			r34 = fma(r12, r18, r23)
			r23 = A.ScaleAttr[4]
			r18 = fma(r12, r29, r28)
			r28 = A.LocalPosAttr[1]
			r29 = A.LocalPosAttr[2]
			r12 = A.LocalPosAttr[3]
			r21 = fma(r24, r1, r13)
			r24 = fma(r36, r1, r27)
			r36 = (r16 * r31)
			r16 = (r19 * r15)
			r15 = (r33 * r32)
			r33 = fma(r20, r23, r29)
			r29 = fma(r34, r23, r28)
			r28 = fma(r18, r23, r12)
			K[17] = (r15 * D[3][4])
			r15 = (r29 * r9)
			r9 = (r29 * r6)
			K[15] = (r16 * D[3][3])
			r16 = (r29 * r4)
			r29 = cos(r21)
			K[27] = sin(r21)
			r21 = cos(r3)
			r4 = sin(r24)
			K[11] = (r36 * D[3][2])
			r36 = cos(r24)
			r24 = sin(r3)
			r3 = fma(r33, r2, r16)
			r16 = fma(r33, r10, r15)
			r15 = fma(r33, r7, r9)
			r33 = (r21 * r4)
			K[7] = (r29 * r21)
			r9 = (r21 * r36)
			r21 = (r24 * r36)
			r7 = A.EmtMat0Attr[4]
			r10 = fma(r28, r8, r15)
			r15 = (0.0 - r33)
			K[22] = fma(K[27], r21, r15)
			r15 = (0.0 - r21)
			r21 = fma(K[27], r33, r15)
			r15 = A.EmtMat1Attr[4]
			r33 = A.EmtMat2Attr[4]
			K[19] = (r29 * r24)
			r8 = (r24 * r4)
			K[16] = (r29 * r36)
			r36 = fma(r28, r11, r16)
			r16 = fma(r28, r5, r3)
			K[12] = fma(K[27], r9, r8)
			r28 = fma(K[27], r8, r9)
			r9 = (r29 * r4)
			K[14] = (r10 + r15)
			K[10] = (0.0 - r9)
			K[9] = (r36 + r33)
			K[8] = (0.0 - r28)
			K[13] = (r16 + r7)
			K[28] = (0.0 - r21)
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
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[17] * r7)
			r7 = (K[15] * r5)
			r5 = (K[11] * r8)
			r8 = (0.0 - r6)
			r9 = (K[27] * r8)
			r8 = fma(r5, K[16], r9)
			r9 = (0.0 * r6)
			r10 = (K[7] * r6)
			r11 = (K[19] * r6)
			r6 = fma(0.0, r5, r9)
			r9 = fma(r5, K[12], r10)
			r10 = fma(r5, K[22], r11)
			r11 = fma(r7, K[10], r8)
			r8 = fma(r7, K[8], r10)
			r10 = (0.0 - r7)
			r5 = fma(0.0, r10, r6)
			r10 = fma(r7, K[28], r9)
			r9 = (0.0 + r11)
			r11 = (r9 * K[18])
			r7 = (r9 * K[26])
			r6 = (r9 * K[30])
			r9 = (0.0 + r10)
			r10 = fma(r9, K[29], r11)
			r11 = fma(r9, K[25], r7)
			r7 = fma(r9, K[21], r6)
			r6 = (0.0 + r8)
			r8 = fma(r6, K[23], r10)
			r10 = fma(r6, K[24], r11)
			r11 = fma(r6, K[20], r7)
			r6 = (r5 + 1.0)
			r5 = fma(K[14], r6, r8)
			r8 = fma(K[13], r6, r10)
			r10 = fma(K[9], r6, r11)
			r11 = (r8 * W[0][1])
			r6 = (r8 * W[1][1])
			r7 = (r8 * W[3][1])
			r9 = (r8 * W[9][1])
			r12 = (r8 * W[2][1])
			r13 = (r8 * W[11][1])
			r14 = (r8 * W[8][1])
			r8 = fma(r5, W[1][2], r6)
			r6 = fma(r5, W[0][2], r11)
			r11 = fma(r5, W[3][2], r7)
			r7 = fma(r5, W[9][2], r9)
			r9 = fma(r5, W[2][2], r12)
			r12 = fma(r5, W[11][2], r13)
			r13 = fma(r5, W[8][2], r14)
			r5 = fma(r10, W[0][3], r6)
			r6 = fma(r10, W[3][3], r11)
			r11 = fma(r10, W[1][3], r8)
			r8 = fma(r10, W[2][3], r9)
			r9 = (r5 + W[0][4])
			r5 = fma(r10, W[9][3], r7)
			r7 = (r11 + W[1][4])
			r11 = (r9 * W[7][1])
			r14 = (r8 + W[2][4])
			r8 = fma(r10, W[11][3], r12)
			r12 = fma(r10, W[8][3], r13)
			r13 = (r9 * W[6][1])
			r9 = fma(r7, W[7][2], r11)
			r11 = (r14 + 0)
			r14 = fma(r7, W[6][2], r13)
			r13 = fma(r11, W[7][3], r9)
			r9 = (r6 + W[3][4])
			r6 = fma(r11, W[6][3], r14)
			r11 = fma(r9, W[7][4], r13)
			r13 = (1.0 / r11)
			r11 = fma(r9, W[6][4], r6)
			r6 = (r11 * r13)
			r13 = (r8 + W[11][4])
			r8 = (r12 + W[8][4])
			r12 = (r5 + W[9][4])
			r5 = (r6 * r13)
			r3 = r8
			r4 = r12
			r1 = r5
			r2 = r13
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

