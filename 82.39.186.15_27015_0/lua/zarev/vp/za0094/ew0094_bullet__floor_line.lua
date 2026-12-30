-- oink.industries
-- lua source: lua/zarev/vp/za0094/ew0094_bullet__floor_line.lua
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
			r12 = A.RandomAttr[1]
			r13 = A.ScaleAttr[1]
			r14 = (r4 * r4)
			r15 = (r2 * r2)
			r16 = (r5 * r5)
			r17 = fma(r6, r6, r14)
			r14 = fma(r7, r7, r15)
			r15 = fma(r8, r8, r16)
			r16 = fma(r9, r9, r17)
			r17 = fma(r10, r10, r14)
			r14 = sqrt(r16)
			r18 = fma(r11, r11, r15)
			r15 = sqrt(r17)
			r19 = mn(0.0, r12)
			r20 = sqrt(r18)
			r21 = (r19 + (-0.0))
			r19 = clamp(r21, 0.0, 1.0)
			r21 = (r14 > 0.0)
			r22 = (r15 > 0.0)
			r23 = (r19 + r13)
			r19 = (r20 > 0.0)
			r20 = r16
			r13 = r15
			r15 = r14
			if r21 then
				r14 = rsq(r16)
				r20 = r14
			end
			r14 = r20
			if r22 then
				r16 = rsq(r17)
				r17 = r16
			else
				r17 = 0
			end
			r16 = r17
			if r19 then
				r17 = rsq(r18)
				r13 = r17
			end
			if (not r22) then
				r16 = 0
			end
			K[12] = r16
			if (not r19) then
				r15 = 0
			end
			K[11] = r15
			if r21 then
				r15 = (r20 * r4)
				K[24] = r15
			else
				K[24] = 0
			end
			if r21 then
				r15 = (r20 * r6)
				K[7] = r15
			else
				K[7] = 0
			end
			if r21 then
				r21 = (r20 * r9)
				K[31] = r21
			else
				K[31] = 0
			end
			if r22 then
				r21 = (r16 * r2)
				K[32] = r21
			else
				K[32] = 0
			end
			if r22 then
				r21 = (r16 * r7)
				K[28] = r21
			else
				K[28] = 0
			end
			if r22 then
				r22 = (r16 * r10)
				K[12] = r22
			end
			if r19 then
				r22 = (r13 * r5)
				K[15] = r22
			else
				K[15] = 0
			end
			if r19 then
				r22 = (r13 * r8)
				K[11] = r22
			end
			if r19 then
				r22 = (r13 * r11)
				r14 = r22
			end
			K[30] = r14
			if (not r19) then
				K[30] = 0
			end
			r19 = (1.0 / r3)
			r3 = (r1 * r19)
			r19 = A.RandomAttr[2]
			r14 = A.RandomAttr[3]
			r22 = (r12 * 2.0)
			r13 = floor(r22)
			r22 = (r12 + r19)
			r16 = (r19 + r14)
			r21 = (r12 + r14)
			r20 = fma(r22, 0.5, (-0.5))
			r22 = fma(r16, 0.5, (-0.5))
			r16 = fma(r21, 0.5, (-0.5))
			r21 = (r13 > 0.0)
			r15 = (r21 and 1.0 or 0.0)
			r21 = (r13 < 0.0)
			r13 = (r21 and 1.0 or 0.0)
			r21 = (r3 + 0)
			r17 = (r3 + (-0.27000001072883606))
			r18 = (r19 * 2.0)
			r24 = floor(r18)
			r18 = fma(r21, 2.7777776673988104, 0)
			r25 = fma(r21, 1.7037036669107146, 0)
			r26 = fma(r21, 2.7777776673988104, 0)
			r21 = fma(0.58904103269539354, r17, 0.75)
			r27 = fma(0.58904103269539354, r17, 0.75)
			r28 = (0.0 - r13)
			r13 = (r15 + r28)
			r15 = (r14 * 2.0)
			r28 = floor(r15)
			r15 = fma(0.41095888565440697, r17, 0.46000000834465027)
			r17 = (r24 > 0.0)
			r29 = (r17 and 1.0 or 0.0)
			r17 = (r24 < 0.0)
			r24 = (r17 and 1.0 or 0.0)
			r17 = (r3 >= 0)
			r30 = (r17 and 1.0 or 0.0)
			r17 = (0.0 - r24)
			r24 = (r29 + r17)
			r29 = (r3 >= 0.27000001072883606)
			r17 = (r29 and 1.0 or 0.0)
			r29 = fma(r30, 0, 0)
			r31 = (r28 > 0.0)
			r32 = (r31 and 1.0 or 0.0)
			r31 = fma(r30, 0, 0)
			r33 = (r28 < 0.0)
			r28 = (r33 and 1.0 or 0.0)
			r33 = fma(r30, 0, 0)
			r34 = (r20 * 0)
			r20 = (r22 * 0.0087266461923718452)
			r22 = (r16 * 0)
			r16 = (0.0 - r17)
			r35 = fma(r30, r16, r30)
			r16 = (0.0 - r28)
			r28 = (r32 + r16)
			r16 = fma(r34, 2.0, 0)
			r34 = fma(r20, 2.0, (-0.0087266461923718452))
			r20 = fma(r22, 2.0, 0)
			r22 = A.InitRotateAttr[1]
			r32 = A.InitRotateAttr[2]
			r30 = A.InitRotateAttr[3]
			r36 = fma(r18, r35, r29)
			r29 = (r3 >= 1)
			r3 = (r29 and 1.0 or 0.0)
			r29 = fma(r25, r35, r31)
			r31 = fma(r26, r35, r33)
			r26 = A.ScaleAttr[2]
			r33 = (r24 * 0)
			r24 = (0.0 - r3)
			r35 = fma(r17, r24, r17)
			r17 = A.ScaleAttr[3]
			r24 = (r28 * 0)
			r28 = A.ScaleAttr[4]
			r25 = (r13 * 0)
			r13 = A.LocalPosAttr[1]
			r18 = A.LocalPosAttr[2]
			r37 = A.LocalPosAttr[3]
			r38 = fma(r21, r35, r36)
			r21 = fma(r15, r35, r29)
			r15 = fma(r27, r35, r31)
			r27 = A.LocalVecAttr[1]
			r31 = A.LocalVecAttr[2]
			r35 = A.LocalVecAttr[3]
			r29 = (r1 + D[2][4])
			r36 = (r16 * r33)
			r39 = fma(r3, 1.1799999475479126, r38)
			r38 = fma(r3, 0.75999999046325684, r21)
			r21 = (r33 * r22)
			r33 = fma(r3, 1.1799999475479126, r15)
			r15 = fma(r36, (-2.0), r16)
			r36 = (r34 * r24)
			r16 = (r20 * r25)
			r3 = (r24 * r32)
			r24 = (r25 * r30)
			r25 = fma(r21, (-2.0), r22)
			r21 = fma(r36, (-2.0), r34)
			r36 = fma(r16, (-2.0), r20)
			r20 = fma(r3, (-2.0), r32)
			r32 = fma(r24, (-2.0), r30)
			r24 = (r29 * (-0.029146317580716615))
			r30 = exp2(r24)
			r24 = fma((-49.498363421199251), r30, 49.498363421199251)
			r30 = (0.0 - r24)
			r24 = (r29 + r30)
			r30 = (r24 * 50.000047683761295)
			r24 = (r30 * 0)
			r30 = (r24 * 0)
			r3 = (r24 * 1)
			r16 = (r24 * 0)
			r24 = (r29 * (-0.029146317580716615))
			r29 = exp2(r24)
			r24 = fma(r29, (-50.000047683761295), 50.000047683761295)
			r29 = (r19 + (-0.5))
			r19 = (r12 + (-0.5))
			r12 = (r14 + (-0.5))
			r14 = (r23 * r39)
			r23 = fma(r24, r27, r30)
			r30 = fma(r24, r31, r3)
			r3 = fma(r29, 6.2831854820251465, r20)
			r29 = fma(r19, 0, r25)
			r19 = fma(r12, 0, r32)
			K[9] = (r14 * D[3][2])
			r14 = fma(r23, r28, r13)
			r13 = (r38 * r26)
			r38 = fma(r21, r1, r3)
			r21 = fma(r15, r1, r29)
			r15 = fma(r36, r1, r19)
			r36 = A.EmtMat0Attr[4]
			r19 = (r33 * r17)
			r33 = fma(r24, r35, r16)
			r24 = fma(r30, r28, r18)
			r18 = (r14 * r9)
			r9 = cos(r21)
			r30 = sin(r21)
			K[26] = (r13 * D[3][3])
			r13 = cos(r15)
			r21 = sin(r15)
			K[23] = (r19 * D[3][4])
			r19 = sin(r38)
			r15 = fma(r33, r28, r37)
			r37 = cos(r38)
			r38 = (r14 * r6)
			r6 = A.EmtMat2Attr[4]
			r28 = (r14 * r4)
			r14 = fma(r24, r10, r18)
			r18 = A.EmtMat1Attr[4]
			r10 = fma(r24, r7, r38)
			K[13] = (r13 * r9)
			K[8] = (r13 * r30)
			r38 = fma(r24, r2, r28)
			r28 = (r9 * r19)
			r24 = (r9 * r37)
			r9 = (r30 * r37)
			K[17] = (r13 * r37)
			K[18] = (0.0 - r21)
			r37 = (r30 * r19)
			K[14] = (r13 * r19)
			r19 = fma(r15, r11, r14)
			r14 = fma(r15, r5, r38)
			K[25] = fma(r21, r24, r37)
			r38 = (0.0 - r28)
			K[19] = fma(r21, r9, r38)
			r38 = (0.0 - r9)
			K[21] = fma(r21, r28, r38)
			r28 = fma(r15, r8, r10)
			K[29] = (r14 + r36)
			K[27] = fma(r21, r37, r24)
			r21 = (K[29] * W[11][1])
			r37 = (K[29] * W[10][1])
			K[10] = (r28 + r18)
			K[22] = (r19 + r6)
			r6 = fma(K[10], W[11][2], r21)
			r21 = fma(K[10], W[10][2], r37)
			r37 = fma(K[22], W[11][3], r6)
			r6 = fma(K[22], W[10][3], r21)
			r21 = (r37 + W[11][4])
			r37 = (r6 + W[10][4])
			r6 = fma(0.0, r37, r21)
			r19 = (1.0 / r6)
			r6 = fma(0.0, r21, r37)
			r21 = (r6 * r19)
			r19 = (0.0 - W[18][2])
			r6 = fma(r21, W[18][4], r19)
			r21 = (1.0 / r6)
			r6 = (0.0 - W[18][3])
			r19 = fma(r21, r6, (-1))
			r21 = (r19 * 0.5)
			r19 = clamp(r21, 0.0, 1.0)
			K[20] = (r19 <= 0.0)
			if (not K[20]) then
			else
				K[16] = (W[18][2] * 5.0)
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
			r6 = (K[9] * r8)
			r8 = (K[26] * r5)
			r5 = (K[23] * r7)
			r7 = (r8 * K[18])
			r9 = (r8 * K[13])
			r10 = fma(r6, K[17], r7)
			r7 = (r8 * K[8])
			r11 = fma(r6, K[25], r9)
			r9 = fma(K[14], r5, r10)
			r10 = (0.0 * r8)
			r8 = fma(K[21], r5, r11)
			r11 = fma(r6, K[19], r7)
			r7 = (0.0 + r9)
			r9 = fma(0.0, r6, r10)
			r6 = (0.0 + r8)
			r8 = (r7 * K[24])
			r10 = fma(K[27], r5, r11)
			r11 = fma(0.0, r5, r9)
			r5 = (r7 * K[7])
			r9 = fma(r6, K[32], r8)
			r8 = (0.0 + r10)
			r10 = (r7 * K[31])
			r7 = (r11 + 1.0)
			r11 = fma(r6, K[28], r5)
			r5 = fma(r8, K[15], r9)
			r9 = fma(r6, K[12], r10)
			r10 = fma(r8, K[11], r11)
			r11 = fma(K[29], r7, r5)
			r5 = fma(r8, K[30], r9)
			r9 = fma(K[10], r7, r10)
			r10 = (r11 * W[9][1])
			r8 = (r11 * W[11][1])
			r6 = (r11 * W[10][1])
			r12 = (r11 * W[8][1])
			r11 = fma(K[22], r7, r5)
			r7 = fma(r9, W[9][2], r10)
			r10 = fma(r9, W[11][2], r8)
			r8 = fma(r9, W[10][2], r6)
			r6 = fma(r9, W[8][2], r12)
			r9 = fma(r11, W[9][3], r7)
			r7 = fma(r11, W[11][3], r10)
			r10 = fma(r11, W[10][3], r8)
			r8 = fma(r11, W[8][3], r6)
			r11 = (r9 + W[9][4])
			r9 = (r7 + W[11][4])
			r7 = (r10 + W[10][4])
			r10 = (r8 + W[8][4])
			r2 = r10
			r3 = r11
			r1 = r7
			r4 = r9
			if (not K[20]) then
			else
				r1 = K[16]
				r2 = 0
				r3 = 0
			end
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

