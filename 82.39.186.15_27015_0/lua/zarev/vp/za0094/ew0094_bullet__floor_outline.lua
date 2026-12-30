-- oink.industries
-- lua source: lua/zarev/vp/za0094/ew0094_bullet__floor_outline.lua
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
			r12 = (r2 * r2)
			r13 = (r5 * r5)
			r14 = (r4 * r4)
			r15 = fma(r7, r7, r12)
			r12 = fma(r8, r8, r13)
			r13 = fma(r6, r6, r14)
			r14 = fma(r10, r10, r15)
			r15 = fma(r11, r11, r12)
			r12 = sqrt(r14)
			r16 = fma(r9, r9, r13)
			r13 = A.RandomAttr[1]
			r17 = sqrt(r15)
			r18 = sqrt(r16)
			r19 = (r12 > 0.0)
			r20 = (r17 > 0.0)
			r21 = (r18 > 0.0)
			r18 = A.ScaleAttr[1]
			r22 = mn(0.0, r13)
			r23 = r16
			r24 = r17
			r17 = r12
			if r19 then
				r12 = rsq(r14)
				r14 = r12
			else
				r14 = 0
			end
			r12 = r14
			if (not r19) then
				r12 = 0
			end
			K[25] = r12
			if r20 then
				r14 = rsq(r15)
				r15 = r14
			else
				r15 = 0
			end
			r14 = r15
			if r21 then
				r15 = rsq(r16)
				r23 = r15
			end
			r15 = (r22 + (-0.0))
			r22 = clamp(r15, 0.0, 1.0)
			if (not r21) then
				r24 = 0
			end
			K[30] = r24
			if (not r21) then
				r17 = 0
			end
			K[18] = r17
			if (not r20) then
				r14 = 0
			end
			K[28] = r14
			if r19 then
				r17 = (r12 * r2)
				K[26] = r17
			else
				K[26] = 0
			end
			if r19 then
				r17 = (r12 * r7)
				K[27] = r17
			else
				K[27] = 0
			end
			if r20 then
				r17 = (r14 * r5)
				K[24] = r17
			else
				K[24] = 0
			end
			if r20 then
				r17 = (r14 * r8)
				K[17] = r17
			else
				K[17] = 0
			end
			r17 = (r22 + r18)
			if r21 then
				r22 = (r23 * r4)
				K[18] = r22
			end
			if r21 then
				r22 = (r23 * r6)
				K[30] = r22
			end
			if r21 then
				r21 = (r23 * r9)
				K[21] = r21
			else
				K[21] = 0
			end
			if r19 then
				r19 = (r12 * r10)
				K[25] = r19
			end
			if r20 then
				r20 = (r14 * r11)
				K[28] = r20
			end
			r20 = (1.0 / r3)
			r3 = (r1 * r20)
			r20 = A.RandomAttr[2]
			r14 = A.RandomAttr[3]
			r19 = (r13 * 2.0)
			r12 = floor(r19)
			r19 = (r3 + 0)
			r21 = (r20 * 2.0)
			r23 = (r14 * 2.0)
			r22 = floor(r21)
			r21 = floor(r23)
			r23 = (r13 + r20)
			r18 = (r20 + r14)
			r24 = (r13 + r14)
			r15 = fma(r19, 1.7037036669107146, 0)
			r16 = fma(r23, 0.5, (-0.5))
			r23 = fma(r18, 0.5, (-0.5))
			r18 = fma(r24, 0.5, (-0.5))
			r24 = (r3 + (-0.27000001072883606))
			r25 = (r12 < 0.0)
			r26 = (r25 and 1.0 or 0.0)
			r25 = (r12 > 0.0)
			r12 = (r25 and 1.0 or 0.0)
			r25 = fma(r19, 2.7777776673988104, 0)
			r27 = fma(r24, 0.58904103269539354, 0.75)
			r28 = A.ScaleAttr[3]
			r29 = (0.0 - r26)
			r26 = (r29 + r12)
			r12 = fma(r24, 0.41095888565440697, 0.46000000834465027)
			r29 = fma(r19, 2.7777776673988104, 0)
			r19 = fma(r24, 0.58904103269539354, 0.75)
			r24 = (r22 < 0.0)
			r30 = (r24 and 1.0 or 0.0)
			r24 = (r22 > 0.0)
			r22 = (r24 and 1.0 or 0.0)
			r24 = (r21 < 0.0)
			r31 = (r24 and 1.0 or 0.0)
			r24 = (r3 >= 0)
			r32 = (r24 and 1.0 or 0.0)
			r24 = (r21 > 0.0)
			r21 = (r24 and 1.0 or 0.0)
			r24 = (0.0 - r30)
			r30 = (r24 + r22)
			r22 = fma(r32, 0, 0)
			r24 = (0.0 - r31)
			r31 = (r24 + r21)
			r21 = (r23 * 0.0087266461923718452)
			r23 = A.InitRotateAttr[1]
			r24 = A.InitRotateAttr[2]
			r33 = A.InitRotateAttr[3]
			r34 = fma(r32, 0, 0)
			r35 = (r3 >= 0.27000001072883606)
			r36 = (r35 and 1.0 or 0.0)
			r35 = (r18 * 0)
			r18 = fma(r32, 0, 0)
			r37 = (r16 * 0)
			r16 = (r3 >= 1)
			r3 = (r16 and 1.0 or 0.0)
			r16 = (r30 * 0)
			r30 = A.ScaleAttr[2]
			r38 = (0.0 - r36)
			r39 = fma(r32, r38, r32)
			r32 = fma(r35, 2.0, 0)
			r35 = fma(r37, 2.0, 0)
			r37 = fma(r21, 2.0, (-0.0087266461923718452))
			r21 = fma(r25, r39, r34)
			r34 = fma(r15, r39, r18)
			r18 = (0.0 - r3)
			r15 = fma(r36, r18, r36)
			r36 = fma(r29, r39, r22)
			r22 = (r35 * r16)
			r29 = (r31 * 0)
			r31 = (r1 + D[2][4])
			r39 = fma(r27, r15, r21)
			r21 = A.ScaleAttr[4]
			r27 = fma(r12, r15, r34)
			r12 = fma(r19, r15, r36)
			r15 = (r26 * 0)
			r26 = (r16 * r23)
			r16 = fma(r3, 1.1799999475479126, r39)
			r39 = fma(r3, 0.75999999046325684, r27)
			r27 = fma(r3, 1.1799999475479126, r12)
			r12 = A.LocalVecAttr[1]
			r3 = A.LocalVecAttr[2]
			r19 = A.LocalVecAttr[3]
			r36 = fma(r22, (-2.0), r35)
			r35 = A.LocalPosAttr[1]
			r22 = A.LocalPosAttr[2]
			r34 = A.LocalPosAttr[3]
			r18 = (r15 * r33)
			r25 = (r29 * r24)
			r38 = fma(r26, (-2.0), r23)
			r26 = (r37 * r29)
			r29 = (r14 + (-0.5))
			r14 = fma(r18, (-2.0), r33)
			r18 = (r13 + (-0.5))
			r13 = fma(r25, (-2.0), r24)
			r25 = (r20 + (-0.5))
			r20 = (r32 * r15)
			r15 = fma(r26, (-2.0), r37)
			r37 = fma(r18, 0, r38)
			r18 = fma(r29, 0, r14)
			r14 = fma(r25, 6.2831854820251465, r13)
			r13 = fma(r20, (-2.0), r32)
			r20 = (r31 * (-0.029146317580716615))
			r32 = exp2(r20)
			r20 = fma((-49.498363421199251), r32, 49.498363421199251)
			r32 = (0.0 - r20)
			r20 = (r31 + r32)
			r32 = (r20 * 50.000047683761295)
			r20 = (r32 * 0)
			r32 = (r20 * 0)
			r25 = (r20 * 1)
			r29 = (r20 * 0)
			r20 = (r31 * (-0.029146317580716615))
			r31 = exp2(r20)
			r20 = fma(r31, (-50.000047683761295), 50.000047683761295)
			r31 = fma(r13, r1, r18)
			r18 = fma(r36, r1, r37)
			r36 = fma(r15, r1, r14)
			r15 = (r39 * r30)
			r30 = fma(r20, r12, r32)
			r32 = fma(r20, r3, r25)
			r25 = fma(r20, r19, r29)
			r19 = (r17 * r16)
			r17 = cos(r31)
			r16 = sin(r31)
			K[14] = (r15 * D[3][3])
			r15 = cos(r18)
			r31 = sin(r18)
			r18 = fma(r30, r21, r35)
			r35 = sin(r36)
			K[22] = (r19 * D[3][2])
			r19 = cos(r36)
			r36 = (r27 * r28)
			r28 = A.EmtMat0Attr[4]
			r27 = fma(r32, r21, r22)
			r22 = fma(r25, r21, r34)
			K[8] = (r36 * D[3][4])
			K[7] = (0.0 - r16)
			K[29] = (r17 * r15)
			r36 = (r31 * r35)
			r21 = (r15 * r19)
			K[12] = (r17 * r19)
			r34 = (r31 * r19)
			r19 = (r15 * r35)
			K[9] = fma(r16, r21, r36)
			K[10] = (r17 * r35)
			K[15] = (r17 * r31)
			r17 = (0.0 - r19)
			K[16] = fma(r16, r34, r17)
			r17 = (0.0 - r34)
			K[13] = fma(r16, r19, r17)
			r19 = (r18 * r4)
			r4 = A.EmtMat1Attr[4]
			K[23] = fma(r16, r36, r21)
			r36 = (r18 * r6)
			r6 = A.EmtMat2Attr[4]
			r21 = (r18 * r9)
			r9 = fma(r27, r2, r19)
			r19 = fma(r27, r7, r36)
			r36 = fma(r22, r5, r9)
			r5 = fma(r27, r10, r21)
			r21 = fma(r22, r8, r19)
			K[11] = (r36 + r28)
			r36 = fma(r22, r11, r5)
			K[20] = (r21 + r4)
			K[19] = (r36 + r6)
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
			r6 = (K[14] * r5)
			r5 = (K[22] * r8)
			r8 = (r6 * K[7])
			r9 = (K[8] * r7)
			r7 = (r6 * K[29])
			r10 = fma(r5, K[12], r8)
			r8 = fma(r5, K[9], r7)
			r7 = fma(K[10], r9, r10)
			r10 = (r6 * K[15])
			r11 = (0.0 * r6)
			r6 = fma(K[13], r9, r8)
			r8 = (0.0 + r7)
			r7 = fma(r5, K[16], r10)
			r10 = (0.0 + r6)
			r6 = fma(0.0, r5, r11)
			r5 = (r8 * K[18])
			r11 = fma(K[23], r9, r7)
			r7 = (r8 * K[30])
			r12 = fma(0.0, r9, r6)
			r9 = fma(r10, K[26], r5)
			r5 = (0.0 + r11)
			r11 = (r8 * K[21])
			r8 = fma(r10, K[27], r7)
			r7 = fma(r5, K[24], r9)
			r9 = (r12 + 1.0)
			r12 = fma(r10, K[25], r11)
			r11 = fma(r5, K[17], r8)
			r8 = fma(K[11], r9, r7)
			r7 = fma(r5, K[28], r12)
			r12 = fma(K[20], r9, r11)
			r11 = (r8 * W[11][1])
			r5 = (r8 * W[10][1])
			r10 = (r8 * W[8][1])
			r6 = (r8 * W[9][1])
			r8 = fma(K[19], r9, r7)
			r9 = fma(r12, W[11][2], r11)
			r11 = fma(r12, W[10][2], r5)
			r5 = fma(r12, W[8][2], r10)
			r10 = fma(r12, W[9][2], r6)
			r12 = fma(r8, W[11][3], r9)
			r9 = fma(r8, W[10][3], r11)
			r11 = fma(r8, W[8][3], r5)
			r5 = fma(r8, W[9][3], r10)
			r8 = (r12 + W[11][4])
			r12 = (r9 + W[10][4])
			r9 = (r11 + W[8][4])
			r11 = (r5 + W[9][4])
			r2 = r9
			r3 = r11
			r1 = r12
			r4 = r8
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

