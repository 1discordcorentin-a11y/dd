-- oink.industries
-- lua source: lua/zarev/vp/za0084/ew0084_bullet__core_shock_start.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35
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
			r5 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r7 = A.LocalPosAttr[3]
			r8 = A.EmtMat2Attr[1]
			r9 = A.EmtMat2Attr[2]
			r10 = A.EmtMat2Attr[3]
			r11 = A.EmtMat1Attr[1]
			r12 = A.EmtMat1Attr[2]
			r13 = A.EmtMat1Attr[3]
			r14 = A.EmtMat0Attr[1]
			r15 = A.EmtMat0Attr[2]
			r16 = A.EmtMat0Attr[3]
			r17 = A.RandomAttr[2]
			r18 = A.RandomAttr[3]
			r19 = (r5 * r8)
			r8 = (r5 * r11)
			r11 = fma(r2, r9, r19)
			r19 = (r5 * r14)
			r14 = fma(r2, r12, r8)
			r8 = fma(r7, r10, r11)
			r11 = fma(r2, r15, r19)
			r2 = fma(r7, r13, r14)
			r14 = fma(r7, r16, r11)
			r7 = (r4 + r17)
			r16 = (r17 + r18)
			r11 = (r4 + r18)
			r13 = (r3 + (-0.86000001430511475))
			r15 = (r4 * 2.0)
			r19 = (r3 + 0)
			r10 = floor(r15)
			r15 = fma((-14.15384662409978), r19, 7.5199999809265137)
			r12 = fma((-14.15384662409978), r19, 7.5199999809265137)
			r5 = (r18 * 2.0)
			r9 = fma((-14.15384662409978), r19, 7.5199999809265137)
			r19 = floor(r5)
			r5 = (r3 + (-0.38999998569488525))
			r20 = fma(r7, 0.5, (-0.5))
			r7 = fma(r16, 0.5, (-0.5))
			r16 = fma(r11, 0.5, (-0.5))
			r11 = fma((-4.642857659836257), r13, 0.74000000953674316)
			r21 = fma((-2.0357142477011236), r5, 2)
			r22 = fma((-2.0357142477011236), r5, 2)
			r23 = fma((-2.0357142477011236), r5, 2)
			r5 = fma((-4.642857659836257), r13, 0.74000000953674316)
			r24 = fma((-4.642857659836257), r13, 0.74000000953674316)
			r13 = (r20 * 0)
			r20 = (r19 < 0.0)
			r25 = (r20 and 1.0 or 0.0)
			r20 = (r7 * 0)
			r7 = (r19 > 0.0)
			r19 = (r7 and 1.0 or 0.0)
			r7 = (r16 * 0)
			r16 = (r3 >= 0)
			r26 = (r16 and 1.0 or 0.0)
			r16 = fma(r13, 2.0, 0)
			r13 = (0.0 - r25)
			r25 = (r13 + r19)
			r19 = fma(r20, 2.0, 0)
			r20 = fma(r7, 2.0, 0)
			r7 = (r3 >= 0.38999998569488525)
			r13 = (r7 and 1.0 or 0.0)
			r7 = (r17 * 2.0)
			r27 = fma(r26, (-7.5199999809265137), 7.5199999809265137)
			r28 = floor(r7)
			r7 = fma(r26, (-7.5199999809265137), 7.5199999809265137)
			r29 = fma(r26, (-7.5199999809265137), 7.5199999809265137)
			r30 = (0.0 - r13)
			r31 = fma(r26, r30, r26)
			r26 = (r10 < 0.0)
			r30 = (r26 and 1.0 or 0.0)
			r26 = (r10 > 0.0)
			r10 = (r26 and 1.0 or 0.0)
			r26 = fma(r15, r31, r27)
			r27 = (r3 >= 0.67000001668930054)
			r15 = (r27 and 1.0 or 0.0)
			r27 = fma(r12, r31, r7)
			r7 = A.InitRotateAttr[1]
			r12 = A.InitRotateAttr[2]
			r32 = A.InitRotateAttr[3]
			r33 = fma(r9, r31, r29)
			r9 = (r25 * 0)
			r25 = (0.0 - r30)
			r30 = (r25 + r10)
			r25 = (r3 + (-0.67000001668930054))
			r10 = (r28 < 0.0)
			r31 = (r10 and 1.0 or 0.0)
			r10 = (0.0 - r15)
			r29 = fma(r13, r10, r13)
			r13 = (r3 >= 0.86000001430511475)
			r10 = (r13 and 1.0 or 0.0)
			r13 = (r28 > 0.0)
			r28 = (r13 and 1.0 or 0.0)
			r13 = fma((-3.6315786666817251), r25, 1.4299999475479126)
			r34 = fma((-3.6315786666817251), r25, 1.4299999475479126)
			r35 = fma((-3.6315786666817251), r25, 1.4299999475479126)
			r25 = fma(r21, r29, r26)
			r26 = (0.0 - r10)
			r21 = fma(r15, r26, r15)
			r15 = (0.0 - r31)
			r31 = (r15 + r28)
			r28 = fma(r22, r29, r27)
			r27 = fma(r23, r29, r33)
			r29 = (r30 * 0)
			K[18] = (r14 + D[4][4])
			r14 = fma(r13, r21, r25)
			r13 = (r31 * 0)
			r31 = fma(r34, r21, r28)
			r34 = (r19 * r9)
			r28 = fma(r35, r21, r27)
			K[13] = (r2 + D[5][4])
			r2 = (r16 * r13)
			r35 = (r13 * r7)
			r13 = fma(r34, (-2.0), r19)
			r34 = (r20 * r29)
			r19 = (r29 * r32)
			r29 = (r9 * r12)
			r9 = fma(r2, (-2.0), r16)
			r16 = fma(r35, (-2.0), r7)
			r7 = (0.0 - W[17][1])
			r35 = (K[18] + r7)
			r7 = fma(r34, (-2.0), r20)
			r20 = fma(r29, (-2.0), r12)
			r12 = (0.0 - W[17][2])
			r29 = (K[13] + r12)
			r12 = (r35 * r35)
			r35 = (r3 >= 1)
			r3 = (r35 and 1.0 or 0.0)
			r35 = fma(r29, r29, r12)
			r29 = fma(r19, (-2.0), r32)
			r32 = (0.0 - r3)
			r19 = fma(r10, r32, r10)
			r10 = (r18 + (-0.5))
			r18 = (r17 + (-0.5))
			r17 = fma(r11, r19, r14)
			r14 = (r4 + (-0.5))
			r4 = A.ScaleAttr[2]
			r11 = fma(r5, r19, r31)
			K[11] = (r8 + D[6][4])
			r8 = fma(r10, 6.2831854820251465, r29)
			r10 = fma(r18, 6.2831854820251465, r20)
			r18 = fma(r14, 6.2831854820251465, r16)
			r14 = fma(r24, r19, r28)
			r28 = (0.0 - W[17][3])
			r19 = (K[11] + r28)
			r28 = fma(r7, r1, r8)
			r8 = fma(r19, r19, r35)
			r19 = fma(r9, r1, r18)
			r18 = sqrt(r8)
			r8 = A.ScaleAttr[3]
			r9 = fma(r3, 0.090000003576278687, r17)
			r17 = fma(r3, 0.090000003576278687, r14)
			r14 = fma(r13, r1, r10)
			r13 = fma(r3, 0.090000003576278687, r11)
			r11 = mn(r18, 2)
			r18 = (r6 * r9)
			r9 = (r17 * r8)
			K[17] = (r11 * 0.5)
			r11 = cos(r28)
			r17 = cos(r19)
			r8 = (r13 * r4)
			r4 = sin(r14)
			K[14] = (r18 * D[3][2])
			r18 = cos(r14)
			r14 = sin(r19)
			r19 = sin(r28)
			K[16] = (r9 * D[3][4])
			K[22] = (r8 * D[3][3])
			K[12] = (r11 * r17)
			r8 = (r17 * r4)
			r9 = (r17 * r18)
			r17 = (r14 * r18)
			K[19] = (r11 * r14)
			r28 = (r14 * r4)
			K[9] = (r11 * r18)
			K[8] = (r11 * r4)
			K[10] = fma(r19, r9, r28)
			K[15] = (0.0 - r19)
			r11 = (0.0 - r8)
			K[20] = fma(r19, r17, r11)
			r11 = (0.0 - r17)
			K[21] = fma(r19, r8, r11)
			K[7] = fma(r19, r28, r9)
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[14] * r8)
			r8 = (K[16] * r7)
			r7 = (K[22] * r5)
			r5 = (r7 * K[12])
			r9 = (r7 * K[19])
			r10 = (r7 * K[15])
			r7 = fma(r6, K[10], r5)
			r5 = fma(r6, K[9], r10)
			r10 = fma(r6, K[20], r9)
			r9 = fma(K[21], r8, r7)
			r7 = fma(K[8], r8, r5)
			r5 = fma(K[7], r8, r10)
			r10 = (r7 * W[13][1])
			r8 = (r7 * W[14][1])
			r6 = (r7 * W[12][1])
			r7 = fma(r9, W[13][2], r10)
			r10 = fma(r9, W[12][2], r6)
			r6 = fma(r9, W[14][2], r8)
			r8 = fma(r5, W[13][3], r7)
			r7 = fma(r5, W[12][3], r10)
			r10 = fma(r5, W[14][3], r6)
			r5 = (r7 + W[12][4])
			r7 = (r10 + W[14][4])
			r10 = fma(r5, K[17], K[18])
			r5 = (r8 + W[13][4])
			r8 = (r10 * W[0][1])
			r6 = fma(r5, K[17], K[13])
			r5 = fma(r7, K[17], K[11])
			r7 = (r10 * W[1][1])
			r9 = (r10 * W[2][1])
			r11 = fma(r6, W[0][2], r8)
			r8 = (r10 * W[3][1])
			r12 = fma(r6, W[1][2], r7)
			r7 = fma(r6, W[2][2], r9)
			r9 = fma(r5, W[0][3], r11)
			r11 = (r10 * W[11][1])
			r13 = fma(r5, W[1][3], r12)
			r12 = fma(r5, W[2][3], r7)
			r7 = (r9 + W[0][4])
			r9 = (r10 * W[8][1])
			r14 = (r10 * W[9][1])
			r10 = (r13 + W[1][4])
			r13 = (r12 + W[2][4])
			r12 = (r7 * W[6][1])
			r15 = fma(r6, W[3][2], r8)
			r8 = (r7 * W[7][1])
			r7 = fma(r6, W[11][2], r11)
			r11 = fma(r6, W[8][2], r9)
			r9 = (r13 + 0.5)
			r13 = fma(r10, W[6][2], r12)
			r12 = fma(r5, W[3][3], r15)
			r15 = fma(r10, W[7][2], r8)
			r10 = fma(r6, W[9][2], r14)
			r6 = fma(r5, W[8][3], r11)
			r11 = fma(r9, W[6][3], r13)
			r13 = (r12 + W[3][4])
			r12 = fma(r9, W[7][3], r15)
			r9 = fma(r5, W[11][3], r7)
			r7 = fma(r5, W[9][3], r10)
			r10 = fma(r13, W[7][4], r12)
			r12 = fma(r13, W[6][4], r11)
			r11 = (1.0 / r10)
			r10 = (r12 * r11)
			r12 = (r9 + W[11][4])
			r9 = (r6 + W[8][4])
			r6 = (r7 + W[9][4])
			r7 = (r12 * r10)
			r4 = r9
			r3 = r6
			r1 = r7
			r2 = r12
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

