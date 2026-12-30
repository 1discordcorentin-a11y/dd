-- oink.industries
-- lua source: lua/zarev/vp/za0425/ew0425_attack__ground_copy1.lua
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
			r24 = r19
			r19 = r14
			r14 = r13
			if r20 then
				r13 = rsq(r17)
				r24 = r13
			end
			r13 = r24
			if (not r20) then
				r13 = 0
			end
			K[33] = r13
			if r21 then
				r24 = rsq(r16)
				r16 = r24
			else
				r16 = 0
			end
			r24 = r16
			if (not r20) then
				r19 = 0
			end
			K[32] = r19
			if r22 then
				r19 = rsq(r18)
				r14 = r19
			end
			r19 = (r23 + (-0.0))
			r23 = clamp(r19, 0.0, 1.0)
			if (not r21) then
				r24 = 0
			end
			K[31] = r24
			r19 = (r23 + r12)
			if r20 then
				r23 = (r13 * r4)
				K[14] = r23
			else
				K[14] = 0
			end
			if r20 then
				r23 = (r13 * r6)
				K[32] = r23
			end
			if r21 then
				r23 = (r24 * r5)
				r12 = r23
			else
				r12 = 0
			end
			K[18] = r12
			if r21 then
				r12 = (r24 * r8)
				K[19] = r12
			else
				K[19] = 0
			end
			if r20 then
				r20 = (r13 * r9)
				K[33] = r20
			end
			if r22 then
				r20 = (r14 * r2)
				K[29] = r20
			else
				K[29] = 0
			end
			if r22 then
				r20 = (r14 * r7)
				K[25] = r20
			else
				K[25] = 0
			end
			if r22 then
				r22 = (r14 * r10)
				K[15] = r22
			else
				K[15] = 0
			end
			if r21 then
				r22 = (r24 * r11)
				K[31] = r22
			end
			if (not r21) then
				K[18] = 0
			end
			r21 = (1.0 / r3)
			r3 = (r1 * r21)
			r21 = A.RandomAttr[2]
			r22 = (r15 * 2.0)
			r24 = floor(r22)
			r22 = A.RandomAttr[3]
			r14 = (r21 * 2.0)
			r20 = floor(r14)
			r14 = (r24 < 0.0)
			r13 = (r14 and 1.0 or 0.0)
			r14 = (r24 > 0.0)
			r24 = (r14 and 1.0 or 0.0)
			r14 = (r22 * 2.0)
			r12 = floor(r14)
			r14 = (r3 + 0)
			r23 = (0.0 - r13)
			r13 = (r23 + r24)
			r23 = (r20 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (r20 > 0.0)
			r20 = (r23 and 1.0 or 0.0)
			r23 = (r3 + (-0.79000002145767212))
			r18 = fma(r14, 3.4285712461082247, 0.33000001311302185)
			r16 = fma(r14, 1.000000212873738, 0.77999997138977051)
			r17 = fma(r14, 3.4285712461082247, 0.33000001311302185)
			r14 = (r3 + (-0.20999999344348907))
			r25 = (r3 + (-0.60000002384185791))
			r26 = (r12 < 0.0)
			r27 = (r26 and 1.0 or 0.0)
			r26 = fma(r23, 0.61904765959500052, 1.2999999523162842)
			r28 = (r12 > 0.0)
			r12 = (r28 and 1.0 or 0.0)
			r28 = fma(r23, (-3.7142859575700036), 0.77999997138977051)
			r29 = fma(r23, 0.61904765959500052, 1.2999999523162842)
			r23 = fma(0.41025659835783862, r14, 1.0499999523162842)
			r30 = fma(0.15384599513557362, r14, 0.99000000953674316)
			r31 = fma(0.41025659835783862, r14, 1.0499999523162842)
			r14 = fma(r25, 0.47368376472979806, 1.2100000381469727)
			r32 = fma(r25, (-1.4210525490240367), 1.0499999523162842)
			r33 = fma(r25, 0.47368376472979806, 1.2100000381469727)
			r25 = (0.0 - r27)
			r27 = (r25 + r12)
			r12 = (r15 + r21)
			r25 = (r21 + r22)
			r34 = (r15 + r22)
			r35 = (0.0 - r24)
			r24 = (r35 + r20)
			r20 = fma(r12, 0.5, (-0.5))
			r12 = fma(r25, 0.5, (-0.5))
			r25 = fma(r34, 0.5, (-0.5))
			r34 = (r3 >= 0)
			r35 = (r34 and 1.0 or 0.0)
			r34 = (r20 * 0)
			r20 = (r3 >= 0.20999999344348907)
			r36 = (r20 and 1.0 or 0.0)
			r20 = (r12 * 0)
			r12 = (r25 * 0)
			r25 = fma(r35, (-0.33000001311302185), 0.33000001311302185)
			r37 = fma(r35, (-0.77999997138977051), 0.77999997138977051)
			r38 = fma(r35, (-0.33000001311302185), 0.33000001311302185)
			r39 = fma(r34, 2.0, 0)
			r34 = (0.0 - r36)
			r40 = fma(r35, r34, r35)
			r34 = fma(r20, 2.0, 0)
			r20 = fma(r12, 2.0, 0)
			r12 = (r3 >= 0.60000002384185791)
			r35 = (r12 and 1.0 or 0.0)
			r12 = fma(r18, r40, r25)
			r18 = fma(r16, r40, r37)
			r37 = A.InitRotateAttr[1]
			r16 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r41 = (0.0 - r35)
			r42 = fma(r36, r41, r36)
			r36 = fma(r17, r40, r38)
			r17 = (r3 >= 0.79000002145767212)
			r40 = (r17 and 1.0 or 0.0)
			r17 = (r24 * 0)
			r24 = (r13 * 0)
			r13 = A.ScaleAttr[4]
			r38 = (r1 + D[2][4])
			r41 = fma(r23, r42, r12)
			r12 = fma(r30, r42, r18)
			r30 = (0.0 - r40)
			r18 = fma(r35, r30, r35)
			r35 = (r27 * 0)
			r27 = fma(r31, r42, r36)
			r31 = (r39 * r17)
			r42 = fma(r14, r18, r41)
			r41 = (r34 * r35)
			r14 = fma(r33, r18, r27)
			r33 = fma(r32, r18, r12)
			r12 = fma(r31, (-2.0), r39)
			r31 = (r3 >= 1)
			r3 = (r31 and 1.0 or 0.0)
			r31 = A.LocalVecAttr[1]
			r39 = A.LocalVecAttr[2]
			r18 = A.LocalVecAttr[3]
			r32 = fma(r41, (-2.0), r34)
			r34 = A.LocalPosAttr[1]
			r41 = A.LocalPosAttr[2]
			r27 = A.LocalPosAttr[3]
			r36 = (r17 * r37)
			r17 = (0.0 - r3)
			r30 = fma(r40, r17, r40)
			r40 = (r20 * r24)
			r17 = (r35 * r16)
			r35 = (r38 * r38)
			r23 = (r24 * r25)
			r24 = fma(r36, (-2.0), r37)
			r37 = fma(r28, r30, r33)
			r28 = fma(r26, r30, r42)
			r42 = fma(r40, (-2.0), r20)
			r20 = (r35 * 0)
			r35 = fma(r29, r30, r14)
			r29 = fma(r17, (-2.0), r16)
			r16 = fma(r23, (-2.0), r25)
			r25 = (r15 + (-0.5))
			r15 = (r22 + (-0.5))
			r22 = (r21 + (-0.5))
			r21 = (r20 * 0.5)
			r23 = (r21 * (-1))
			r21 = (r20 * 0.5)
			r17 = (r21 * 0)
			r21 = (r20 * 0.5)
			r20 = (r21 * 0)
			r21 = fma(r15, 0, r16)
			r16 = fma(r22, 6.2831854820251465, r29)
			r22 = A.ScaleAttr[2]
			r29 = fma(r38, r31, r20)
			r31 = fma(r25, 0, r24)
			r24 = fma(r38, r39, r23)
			r23 = A.ScaleAttr[3]
			r39 = fma(r42, r1, r21)
			r21 = fma(r32, r1, r16)
			r16 = fma(r29, r13, r34)
			r29 = fma(r38, r18, r17)
			r38 = fma(r12, r1, r31)
			r31 = fma(r3, 0, r37)
			r37 = fma(r24, r13, r41)
			r41 = (r16 * r9)
			r9 = cos(r39)
			r24 = sin(r39)
			r39 = fma(r29, r13, r27)
			r27 = sin(r21)
			r29 = cos(r21)
			r21 = (r16 * r6)
			K[28] = sin(r38)
			r6 = (r16 * r4)
			r16 = cos(r38)
			r38 = fma(r3, 1.4299999475479126, r35)
			r35 = fma(r3, 1.4299999475479126, r28)
			r28 = (r31 * r22)
			r31 = fma(r37, r10, r41)
			r41 = fma(r37, r7, r21)
			r7 = fma(r37, r2, r6)
			r6 = (r38 * r23)
			r38 = (r19 * r35)
			r19 = (r24 * r27)
			r35 = (r29 * r9)
			r23 = (r9 * r27)
			r37 = (r24 * r29)
			r2 = fma(r39, r11, r31)
			r11 = fma(r39, r8, r41)
			r8 = fma(r39, r5, r7)
			K[17] = fma(K[28], r19, r35)
			K[16] = fma(K[28], r35, r19)
			K[23] = (r28 * D[3][3])
			K[22] = (r9 * r16)
			K[21] = (r6 * D[3][4])
			K[20] = (r27 * r16)
			K[27] = (r24 * r16)
			K[26] = (r29 * r16)
			r16 = (0.0 - r23)
			K[24] = fma(K[28], r37, r16)
			r16 = (0.0 - r37)
			K[30] = fma(K[28], r23, r16)
			K[13] = (r38 * D[3][2])
			K[11] = (r2 + D[6][4])
			K[8] = (r11 + D[5][4])
			K[7] = (r8 + D[4][4])
			r8 = (0.0 - K[7])
			r11 = (r8 + W[17][1])
			r8 = (0.0 - K[8])
			r2 = (r8 + W[17][2])
			r8 = (0.0 - K[11])
			r38 = (r8 + W[17][3])
			r8 = (r11 * r11)
			r16 = fma(r2, r2, r8)
			r8 = fma(r38, r38, r16)
			r16 = rsq(r8)
			r8 = (r11 * r16)
			r11 = (r2 * r16)
			r2 = (r38 * r16)
			K[12] = (r8 * 0.5)
			K[10] = (r11 * 0.5)
			K[9] = (r2 * 0.5)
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[23] * r8)
			r8 = (K[13] * r6)
			r6 = (K[21] * r7)
			r7 = (K[30] * r5)
			r9 = (K[22] * r5)
			r10 = fma(K[17], r8, r7)
			r7 = fma(K[27], r8, r9)
			r9 = fma(K[20], r6, r10)
			r10 = (K[16] * r5)
			r11 = (0.0 - r6)
			r12 = fma(K[28], r11, r7)
			r7 = (0.0 * r5)
			r5 = (0.0 + r9)
			r9 = fma(K[24], r8, r10)
			r10 = (0.0 + r12)
			r12 = fma(0.0, r8, r7)
			r8 = (r5 * K[14])
			r7 = fma(K[26], r6, r9)
			r9 = (r5 * K[32])
			r11 = fma(0.0, r6, r12)
			r12 = (r5 * K[33])
			r5 = fma(r10, K[29], r8)
			r8 = (0.0 + r7)
			r7 = fma(r10, K[25], r9)
			r9 = (r11 + 1.0)
			r11 = fma(r10, K[15], r12)
			r12 = fma(r8, K[18], r5)
			r5 = fma(r8, K[19], r7)
			r7 = fma(r8, K[31], r11)
			r8 = fma(K[7], r9, r12)
			r12 = fma(K[8], r9, r5)
			r5 = fma(K[11], r9, r7)
			r9 = (r8 + K[12])
			r8 = (r12 + K[10])
			r12 = (r5 + K[9])
			r5 = (r9 * W[11][1])
			r7 = (r9 * W[10][1])
			r11 = (r9 * W[9][1])
			r10 = (r9 * W[8][1])
			r9 = fma(r8, W[11][2], r5)
			r5 = fma(r8, W[10][2], r7)
			r7 = fma(r8, W[9][2], r11)
			r11 = fma(r8, W[8][2], r10)
			r8 = fma(r12, W[11][3], r9)
			r9 = fma(r12, W[10][3], r5)
			r5 = fma(r12, W[9][3], r7)
			r7 = fma(r12, W[8][3], r11)
			r12 = (r8 + W[11][4])
			r8 = (r9 + W[10][4])
			r9 = (r5 + W[9][4])
			r5 = (r7 + W[8][4])
			r2 = r5
			r4 = r9
			r1 = r8
			r3 = r12
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

