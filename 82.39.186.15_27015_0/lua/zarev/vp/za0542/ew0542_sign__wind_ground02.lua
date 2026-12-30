-- oink.industries
-- lua source: lua/zarev/vp/za0542/ew0542_sign__wind_ground02.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27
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
			r5 = (D[8][1] * D[8][1])
			r6 = (D[9][1] * D[9][1])
			r7 = fma(D[8][2], D[8][2], r5)
			r5 = (D[10][1] * D[10][1])
			r8 = fma(D[9][2], D[9][2], r6)
			r6 = fma(D[10][2], D[10][2], r5)
			r5 = fma(D[8][3], D[8][3], r7)
			r7 = fma(D[9][3], D[9][3], r8)
			r8 = sqrt(r5)
			r9 = fma(D[10][3], D[10][3], r6)
			r6 = sqrt(r7)
			r10 = (r8 > 0.0)
			r11 = sqrt(r9)
			r12 = (r6 > 0.0)
			r13 = r8
			r8 = r7
			r14 = r6
			r6 = r5
			if r10 then
				r15 = rsq(r5)
				r5 = r15
			else
				r5 = 0
			end
			r15 = (r11 > 0.0)
			r11 = r5
			if (not r10) then
				r11 = 0
			end
			r5 = mn(0.0, r4)
			K[27] = r11
			if r12 then
				r16 = rsq(r7)
				r7 = r16
			else
				r7 = 0
			end
			r16 = (r5 + (-0.0))
			r5 = clamp(r16, 0.0, 1.0)
			r16 = r7
			if r15 then
				r7 = rsq(r9)
				r13 = r7
			end
			if r10 then
				r7 = (r11 * D[8][1])
				K[13] = r7
			else
				K[13] = 0
			end
			if r10 then
				r7 = (r11 * D[9][1])
				K[8] = r7
			else
				K[8] = 0
			end
			if r10 then
				r10 = (r11 * D[10][1])
				K[27] = r10
			end
			if (not r12) then
				r16 = 0
			end
			K[32] = r16
			r10 = (r5 + r2)
			if (not r15) then
				r8 = 0
			end
			K[9] = r8
			if (not r15) then
				r14 = 0
			end
			K[31] = r14
			if (not r15) then
				r6 = 0
			end
			K[19] = r6
			if r12 then
				r6 = (r16 * D[8][2])
				K[28] = r6
			else
				K[28] = 0
			end
			if r12 then
				r6 = (r16 * D[9][2])
				K[21] = r6
			else
				K[21] = 0
			end
			if r12 then
				r12 = (r16 * D[10][2])
				K[32] = r12
			end
			if r15 then
				r12 = (r13 * D[8][3])
				K[19] = r12
			end
			if r15 then
				r12 = (r13 * D[9][3])
				K[31] = r12
			end
			if r15 then
				r15 = (r13 * D[10][3])
				K[9] = r15
			end
			r15 = (1.0 / r3)
			r3 = (r1 * r15)
			r15 = A.RandomAttr[2]
			r13 = A.RandomAttr[3]
			r12 = (r3 + 0)
			r16 = (r4 + r15)
			r6 = (r15 + r13)
			r14 = (r4 + r13)
			r8 = fma(r16, 0.5, (-0.5))
			r16 = fma(r6, 0.5, (-0.5))
			r6 = fma(r14, 0.5, (-0.5))
			r14 = (r4 * 2.0)
			r2 = floor(r14)
			r14 = (r15 * 2.0)
			r5 = (r13 * 2.0)
			r11 = floor(r14)
			r14 = floor(r5)
			r5 = (r6 * 0)
			r6 = (r2 > 0.0)
			r7 = (r6 and 1.0 or 0.0)
			r6 = (r2 < 0.0)
			r2 = (r6 and 1.0 or 0.0)
			r6 = (r11 > 0.0)
			r9 = (r6 and 1.0 or 0.0)
			r6 = fma(r12, 0.5, 0.5)
			r17 = (r11 < 0.0)
			r11 = (r17 and 1.0 or 0.0)
			r17 = (0.0 - r2)
			r2 = (r7 + r17)
			r7 = fma(r12, 0.12000000476837158, 0.87999999523162842)
			r17 = fma(r12, 0.5, 0.5)
			r12 = (r3 >= 0)
			r18 = (r12 and 1.0 or 0.0)
			r12 = (0.0 - r11)
			r11 = (r9 + r12)
			r12 = (r14 > 0.0)
			r9 = (r12 and 1.0 or 0.0)
			r12 = (r14 < 0.0)
			r14 = (r12 and 1.0 or 0.0)
			r12 = (r8 * 0)
			r8 = A.ScaleAttr[3]
			r19 = (r3 >= 1)
			r3 = (r19 and 1.0 or 0.0)
			r19 = fma(r18, (-0.5), 0.5)
			r20 = fma(r18, (-0.87999999523162842), 0.87999999523162842)
			r21 = (r1 * (-0.029146317580716615))
			r22 = fma(r18, (-0.5), 0.5)
			r23 = A.ScaleAttr[2]
			r24 = (0.0 - r14)
			r14 = (r9 + r24)
			r9 = (r16 * 0.01745329238474369)
			r16 = (0.0 - r18)
			r24 = fma(r3, r16, r18)
			r18 = fma(r12, 2.0, 0)
			r12 = A.InitRotateAttr[1]
			r16 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r26 = exp2(r21)
			r21 = fma(r6, r24, r19)
			r19 = fma(r7, r24, r20)
			r7 = fma(r17, r24, r22)
			r24 = (r11 * 0)
			r11 = (r14 * 0)
			r14 = (r2 * 0)
			r2 = fma(r3, 1, r21)
			r21 = fma(r3, 1, r19)
			r19 = fma(r3, 1, r7)
			r3 = A.ScaleAttr[4]
			r7 = (r18 * r24)
			r17 = fma(r9, 2.0, (-0.034906584769487381))
			r9 = fma(r5, 2.0, 0)
			r5 = fma(r26, (-50.000047683761295), 50.000047683761295)
			r26 = (r10 * r2)
			r2 = A.LocalVecAttr[1]
			r10 = A.LocalVecAttr[2]
			r22 = A.LocalVecAttr[3]
			r20 = (r21 * r23)
			r23 = (r19 * r8)
			r8 = fma(r7, (-2.0), r18)
			r7 = A.LocalPosAttr[1]
			r18 = A.LocalPosAttr[2]
			r19 = A.LocalPosAttr[3]
			r21 = (r1 + D[2][4])
			r1 = (r24 * r12)
			r24 = (r17 * r11)
			r6 = (r9 * r14)
			r27 = (r11 * r16)
			r11 = (r14 * r25)
			r14 = fma(r1, (-2.0), r12)
			r1 = fma(r6, (-2.0), r9)
			r9 = fma(r27, (-2.0), r16)
			r16 = fma(r11, (-2.0), r25)
			r25 = fma(r24, (-2.0), r17)
			r17 = (r4 + (-0.5))
			r4 = (r15 + (-0.5))
			r15 = (r13 + (-0.5))
			r13 = (r21 * (-0.10469736757103847))
			r24 = exp2(r13)
			r13 = fma(r24, (-13.779668519565341), 13.779668519565341)
			r24 = (0.0 - r13)
			r13 = (r21 + r24)
			r24 = (r13 * 14.285715745420021)
			r13 = (r24 * 0)
			r24 = (r13 * 0)
			r11 = (r13 * 0)
			r27 = (r13 * 1)
			r13 = (r21 * (-0.10469736757103847))
			r21 = exp2(r13)
			r13 = fma(r21, (-14.285715745420021), 14.285715745420021)
			r21 = fma(r4, 6.2831854820251465, r9)
			r4 = fma(r15, 0, r16)
			r15 = fma(r17, 0.069813169538974762, r14)
			r17 = fma(r13, r2, r24)
			K[12] = (r20 * D[3][3])
			r20 = fma(r13, r10, r11)
			r11 = fma(r25, r5, r21)
			r25 = fma(r1, r5, r4)
			r1 = fma(r8, r5, r15)
			r8 = fma(r17, r3, r7)
			K[15] = (r26 * D[3][2])
			r26 = fma(r13, r22, r27)
			r13 = fma(r20, r3, r18)
			r18 = cos(r11)
			r20 = sin(r11)
			r11 = (r8 * D[6][1])
			r27 = cos(r25)
			r22 = sin(r25)
			r25 = (r8 * D[4][1])
			K[23] = sin(r1)
			r7 = cos(r1)
			r1 = (r8 * D[5][1])
			r8 = fma(r26, r3, r19)
			r19 = fma(r13, D[6][2], r11)
			K[7] = (r23 * D[3][4])
			r23 = fma(r13, D[4][2], r25)
			r25 = fma(r13, D[5][2], r1)
			r13 = (r27 * r20)
			r1 = (r18 * r22)
			r11 = (r18 * r27)
			r3 = (r20 * r22)
			K[14] = (r7 * r27)
			K[10] = (r7 * r22)
			r22 = (0.0 - r1)
			K[11] = fma(K[23], r13, r22)
			K[18] = (r7 * r18)
			K[17] = (r7 * r20)
			K[20] = fma(K[23], r3, r11)
			r20 = fma(r8, D[5][3], r25)
			K[16] = fma(K[23], r11, r3)
			r3 = fma(r8, D[4][3], r23)
			r23 = (0.0 - r13)
			K[24] = fma(K[23], r1, r23)
			r23 = fma(r8, D[6][3], r19)
			K[29] = (r3 + D[4][4])
			K[22] = (r20 + D[5][4])
			r20 = (K[29] * W[11][1])
			r3 = (K[29] * W[10][1])
			K[30] = (r23 + D[6][4])
			r23 = fma(K[22], W[11][2], r20)
			r20 = fma(K[22], W[10][2], r3)
			r3 = fma(K[30], W[11][3], r23)
			r23 = fma(K[30], W[10][3], r20)
			r20 = (r3 + W[11][4])
			r3 = (r23 + W[10][4])
			r23 = fma(0.0, r3, r20)
			r19 = fma(0.0, r20, r3)
			r3 = (1.0 / r23)
			r23 = (r19 * r3)
			r3 = (0.0 - W[18][2])
			r19 = fma(r23, W[18][4], r3)
			r3 = (1.0 / r19)
			r19 = (0.0 - W[18][3])
			r23 = fma(r3, r19, (-2))
			r3 = (r23 * 1)
			r23 = clamp(r3, 0.0, 1.0)
			K[26] = (r23 <= 0.0)
			if (not K[26]) then
			else
				K[25] = (W[18][2] * 5.0)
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
			r6 = (K[12] * r5)
			r5 = (K[15] * r8)
			r8 = (K[7] * r7)
			r7 = (r6 * K[14])
			r9 = (r6 * K[11])
			r10 = fma(r5, K[10], r7)
			r7 = fma(r5, K[20], r9)
			r9 = (r6 * K[16])
			r11 = (0.0 - r8)
			r12 = fma(K[23], r11, r10)
			r10 = (0.0 * r6)
			r6 = fma(K[17], r8, r7)
			r7 = fma(r5, K[24], r9)
			r9 = fma(0.0, r5, r10)
			r10 = (0.0 + r6)
			r6 = (0.0 + r12)
			r12 = fma(K[18], r8, r7)
			r7 = fma(0.0, r8, r9)
			r9 = (r10 * K[13])
			r8 = (r10 * K[8])
			r5 = (0.0 + r12)
			r12 = (r10 * K[27])
			r10 = fma(r6, K[28], r9)
			r9 = fma(r6, K[21], r8)
			r8 = (r7 + 1.0)
			r7 = fma(r6, K[32], r12)
			r6 = fma(r5, K[19], r10)
			r10 = fma(r5, K[31], r9)
			r9 = fma(K[29], r8, r6)
			r6 = fma(r5, K[9], r7)
			r7 = fma(K[22], r8, r10)
			r10 = (r9 * W[10][1])
			r5 = (r9 * W[9][1])
			r12 = (r9 * W[11][1])
			r11 = (r9 * W[8][1])
			r9 = fma(K[30], r8, r6)
			r6 = fma(r7, W[10][2], r10)
			r10 = fma(r7, W[9][2], r5)
			r5 = fma(r7, W[11][2], r12)
			r12 = fma(r7, W[8][2], r11)
			r11 = fma(r9, W[10][3], r6)
			r6 = fma(r9, W[9][3], r10)
			r10 = fma(r9, W[11][3], r5)
			r5 = fma(r9, W[8][3], r12)
			r9 = (r11 + W[10][4])
			r11 = (r6 + W[9][4])
			r6 = (r10 + W[11][4])
			r10 = (r5 + W[8][4])
			r2 = r10
			r3 = r11
			r1 = r9
			r4 = r6
			if (not K[26]) then
			else
				r1 = K[25]
				r2 = 0
				r3 = 0
			end
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

