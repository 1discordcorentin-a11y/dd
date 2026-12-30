-- oink.industries
-- lua source: lua/zarev/vp/za0087/ew0087_bullet__core_black.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local sin = H.sin
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42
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
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r7 = (r4 + r5)
			r8 = (r5 + r2)
			r9 = (r4 + r2)
			r10 = fma(r7, 0.5, (-0.5))
			r7 = fma(r8, 0.5, (-0.5))
			r8 = fma(r9, 0.5, (-0.5))
			r9 = (r4 * 2.0)
			r11 = floor(r9)
			r9 = (r3 + (-0.10000000149011612))
			r12 = (r11 < 0.0)
			r13 = (r12 and 1.0 or 0.0)
			r12 = (r11 > 0.0)
			r11 = (r12 and 1.0 or 0.0)
			r12 = (r3 + 0)
			r14 = fma(0, r12, 1)
			r15 = fma(0, r12, 1)
			r16 = fma(0, r12, 1)
			r12 = (r5 * 2.0)
			r17 = floor(r12)
			r12 = (r3 + (-0.18000000715255737))
			r18 = (0.0 - r13)
			r13 = (r18 + r11)
			r11 = (r2 * 2.0)
			r18 = (r3 + (-0.029999999329447746))
			r19 = floor(r11)
			r11 = (r3 + (-0.23999999463558197))
			r20 = fma(0, r9, 1.9299999475479126)
			r21 = fma(0, r9, 1.9299999475479126)
			r22 = fma(0, r9, 1.9299999475479126)
			r9 = fma((-8.1666665424902973), r12, 1.9299999475479126)
			r23 = fma((-8.1666665424902973), r12, 1.9299999475479126)
			r24 = fma((-8.1666665424902973), r12, 1.9299999475479126)
			r12 = (r3 + (-0.8399999737739563))
			r25 = fma(13.28571312631275, r18, 1)
			r26 = fma(13.28571312631275, r18, 1)
			r27 = fma(13.28571312631275, r18, 1)
			r18 = (r3 + (-0.6600000262260437))
			r28 = fma(0, r11, 1.440000057220459)
			r29 = fma(0, r11, 1.440000057220459)
			r30 = fma(0, r11, 1.440000057220459)
			r11 = (r17 < 0.0)
			r31 = (r11 and 1.0 or 0.0)
			r11 = fma((-3.1249993015081836), r12, 0.5899999737739563)
			r32 = (r17 > 0.0)
			r17 = (r32 and 1.0 or 0.0)
			r32 = fma((-3.1249993015081836), r12, 0.5899999737739563)
			r33 = fma((-3.1249993015081836), r12, 0.5899999737739563)
			r12 = fma((-4.7222240618722884), r18, 1.440000057220459)
			r34 = (r3 >= 0)
			r35 = (r34 and 1.0 or 0.0)
			r34 = fma((-4.7222240618722884), r18, 1.440000057220459)
			r36 = fma((-4.7222240618722884), r18, 1.440000057220459)
			r18 = (r19 < 0.0)
			r37 = (r18 and 1.0 or 0.0)
			r18 = (0.0 - r31)
			r31 = (r18 + r17)
			r18 = (r3 >= 0.029999999329447746)
			r17 = (r18 and 1.0 or 0.0)
			r18 = (r19 > 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = fma(r35, (-1), 1)
			r38 = (r10 * 0)
			r10 = (r7 * 0)
			r7 = fma(r35, (-1), 1)
			r39 = (0.0 - r17)
			r40 = fma(r35, r39, r35)
			r39 = (r8 * 0)
			r8 = (0.0 - r37)
			r37 = (r8 + r19)
			r8 = fma(r35, (-1), 1)
			r35 = fma(r38, 2.0, 0)
			r38 = fma(r10, 2.0, 0)
			r10 = fma(r39, 2.0, 0)
			r39 = fma(r14, r40, r7)
			r7 = A.InitRotateAttr[1]
			r14 = A.InitRotateAttr[2]
			r19 = A.InitRotateAttr[3]
			r41 = (r3 >= 0.10000000149011612)
			r42 = (r41 and 1.0 or 0.0)
			r41 = fma(r15, r40, r18)
			r18 = (r3 >= 0.18000000715255737)
			r15 = (r18 and 1.0 or 0.0)
			r18 = fma(r16, r40, r8)
			r40 = (r31 * 0)
			r31 = (r13 * 0)
			r13 = (0.0 - r42)
			r8 = fma(r17, r13, r17)
			r17 = (r37 * 0)
			r37 = (0.0 - r15)
			r13 = fma(r42, r37, r42)
			r42 = (r3 >= 0.23999999463558197)
			r37 = (r42 and 1.0 or 0.0)
			r42 = fma(r26, r8, r41)
			r41 = fma(r25, r8, r39)
			r25 = fma(r27, r8, r18)
			r18 = (r35 * r40)
			r8 = fma(r21, r13, r42)
			r42 = fma(r20, r13, r41)
			r41 = (r10 * r31)
			r20 = fma(r22, r13, r25)
			r25 = (0.0 - r37)
			r13 = fma(r15, r25, r15)
			r15 = (r3 >= 0.6600000262260437)
			r25 = (r15 and 1.0 or 0.0)
			r15 = (r38 * r17)
			r22 = fma(r18, (-2.0), r35)
			r35 = fma(r41, (-2.0), r10)
			r10 = (r17 * r14)
			r17 = fma(r9, r13, r42)
			r9 = (0.0 - r25)
			r42 = fma(r37, r9, r37)
			r37 = (r40 * r7)
			r40 = (r3 >= 0.8399999737739563)
			r9 = (r40 and 1.0 or 0.0)
			r40 = fma(r23, r13, r8)
			r23 = fma(r10, (-2.0), r14)
			r14 = (r31 * r19)
			r31 = fma(r28, r42, r17)
			r17 = fma(r37, (-2.0), r7)
			r7 = A.ScaleAttr[2]
			r37 = (0.0 - r9)
			r28 = fma(r25, r37, r25)
			r25 = fma(r29, r42, r40)
			r29 = A.ScaleAttr[3]
			r40 = (r3 >= 1)
			r3 = (r40 and 1.0 or 0.0)
			r40 = fma(r24, r13, r20)
			r13 = fma(r12, r28, r31)
			r31 = fma(r14, (-2.0), r19)
			r19 = (r4 + (-0.5))
			r4 = fma(r34, r28, r25)
			r34 = (0.0 - r3)
			r25 = fma(r9, r34, r9)
			r34 = (r2 + (-0.5))
			r2 = (r5 + (-0.5))
			r5 = fma(r30, r42, r40)
			r42 = fma(r15, (-2.0), r38)
			r15 = fma(r11, r25, r13)
			r13 = fma(r32, r25, r4)
			r4 = fma(r19, 6.2831854820251465, r17)
			r17 = fma(r34, 6.2831854820251465, r31)
			r34 = fma(r2, 6.2831854820251465, r23)
			r2 = fma(r36, r28, r5)
			r36 = fma(r3, 0.090000003576278687, r15)
			r15 = fma(r3, 0.090000003576278687, r13)
			r13 = fma(r22, r1, r4)
			r22 = fma(r35, r1, r17)
			r35 = fma(r42, r1, r34)
			r42 = fma(r33, r25, r2)
			r2 = (r6 * r36)
			r36 = (r15 * r7)
			r15 = A.LocalPosAttr[1]
			r7 = A.LocalPosAttr[2]
			r6 = A.LocalPosAttr[3]
			r25 = cos(r13)
			r33 = fma(r3, 0.090000003576278687, r42)
			r42 = sin(r13)
			r13 = cos(r22)
			K[7] = (r2 * D[3][2])
			r2 = sin(r22)
			K[21] = (r36 * D[3][3])
			r36 = cos(r35)
			r22 = sin(r35)
			r35 = (r33 * r29)
			r33 = A.EmtMat0Attr[1]
			r29 = A.EmtMat0Attr[2]
			r3 = A.EmtMat0Attr[3]
			K[10] = (r35 * D[3][4])
			K[9] = (r13 * r25)
			K[14] = (0.0 - r2)
			r35 = (r25 * r36)
			r1 = (r42 * r36)
			K[8] = (r13 * r36)
			r36 = A.EmtMat1Attr[1]
			r34 = A.EmtMat1Attr[2]
			r17 = A.EmtMat1Attr[3]
			r4 = (r42 * r22)
			K[19] = (r13 * r42)
			r42 = A.EmtMat2Attr[1]
			r5 = A.EmtMat2Attr[2]
			r28 = A.EmtMat2Attr[3]
			r23 = (r25 * r22)
			K[18] = (r13 * r22)
			K[12] = fma(r2, r35, r4)
			r22 = (0.0 - r23)
			K[11] = fma(r2, r1, r22)
			r22 = (0.0 - r1)
			K[17] = fma(r2, r23, r22)
			K[20] = fma(r2, r4, r35)
			r35 = (r15 * r33)
			r33 = fma(r7, r29, r35)
			r35 = (r15 * r36)
			r36 = (r15 * r42)
			r15 = fma(r7, r34, r35)
			r35 = fma(r6, r3, r33)
			r33 = fma(r7, r5, r36)
			r7 = fma(r6, r17, r15)
			K[15] = (r35 + D[4][4])
			r35 = fma(r6, r28, r33)
			K[13] = (r7 + D[5][4])
			K[16] = (r35 + D[6][4])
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
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[7] * r8)
			r8 = (K[21] * r5)
			r5 = (r8 * K[14])
			r9 = (K[10] * r7)
			r7 = (r8 * K[9])
			r10 = fma(r6, K[8], r5)
			r5 = (r8 * K[19])
			r8 = fma(r6, K[12], r7)
			r7 = fma(K[18], r9, r10)
			r10 = fma(r6, K[11], r5)
			r6 = fma(K[17], r9, r8)
			r8 = (r7 * W[12][1])
			r5 = fma(K[20], r9, r10)
			r10 = (r7 * W[13][1])
			r9 = fma(r6, W[12][2], r8)
			r8 = (r7 * W[14][1])
			r7 = fma(r6, W[13][2], r10)
			r10 = fma(r5, W[12][3], r9)
			r9 = fma(r6, W[14][2], r8)
			r6 = fma(r5, W[13][3], r7)
			r7 = (r10 + W[12][4])
			r10 = fma(r5, W[14][3], r9)
			r5 = (r6 + W[13][4])
			r6 = (K[15] + r7)
			r7 = (r10 + W[14][4])
			r10 = (K[13] + r5)
			r5 = (r6 * W[0][1])
			r9 = (r6 * W[1][1])
			r8 = (K[16] + r7)
			r7 = (r6 * W[2][1])
			r11 = (r6 * W[9][1])
			r12 = fma(r10, W[0][2], r5)
			r5 = fma(r10, W[1][2], r9)
			r9 = (r6 * W[3][1])
			r13 = fma(r10, W[2][2], r7)
			r7 = fma(r8, W[0][3], r12)
			r12 = fma(r8, W[1][3], r5)
			r5 = fma(r10, W[3][2], r9)
			r9 = fma(r8, W[2][3], r13)
			r13 = (r7 + W[0][4])
			r7 = (r12 + W[1][4])
			r12 = fma(r8, W[3][3], r5)
			r5 = (r9 + W[2][4])
			r9 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r12 + W[3][4])
			r12 = (r5 + (-0.5))
			r5 = fma(r7, W[7][2], r9)
			r9 = fma(r7, W[6][2], r14)
			r14 = (r6 * W[11][1])
			r7 = (r6 * W[8][1])
			r6 = fma(r12, W[7][3], r5)
			r5 = fma(r12, W[6][3], r9)
			r9 = fma(r10, W[11][2], r14)
			r14 = fma(r10, W[9][2], r11)
			r11 = fma(r10, W[8][2], r7)
			r10 = fma(r13, W[7][4], r6)
			r6 = fma(r13, W[6][4], r5)
			r13 = (1.0 / r10)
			r10 = fma(r8, W[11][3], r9)
			r9 = fma(r8, W[9][3], r14)
			r14 = fma(r8, W[8][3], r11)
			r11 = (r10 + W[11][4])
			r10 = (r9 + W[9][4])
			r9 = (r14 + W[8][4])
			r14 = (r6 * r13)
			r13 = (r14 * r11)
			r2 = r9
			r4 = r10
			r1 = r13
			r3 = r11
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

