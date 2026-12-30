-- oink.industries
-- lua source: lua/zarev/vp/za0542/ew0542_bullet__wind_ground02.lua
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = A.RandomAttr[1]
			r7 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r4)
			r8 = sqrt(r5)
			r9 = sqrt(r7)
			r10 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r8 > 0.0)
			r8 = (r9 > 0.0)
			r9 = mn(0.0, r6)
			if r11 then
				r12 = rsq(r4)
				r4 = r12
			else
				r4 = 0
			end
			r12 = r4
			if (not r11) then
				r12 = 0
			end
			K[29] = r12
			if r2 then
				r4 = rsq(r5)
				r5 = r4
			else
				r5 = 0
			end
			r4 = r5
			if r8 then
				r5 = rsq(r7)
				r7 = r5
			else
				r7 = 0
			end
			r5 = r7
			r7 = (r9 + (-0.0))
			r9 = clamp(r7, 0.0, 1.0)
			if (not r2) then
				r4 = 0
			end
			K[28] = r4
			if (not r8) then
				r5 = 0
			end
			K[26] = r5
			r7 = (r9 + r10)
			if r11 then
				r9 = (r12 * D[8][1])
				K[31] = r9
			else
				K[31] = 0
			end
			if r11 then
				r9 = (r12 * D[9][1])
				K[8] = r9
			else
				K[8] = 0
			end
			if r2 then
				r9 = (r4 * D[8][2])
				K[25] = r9
			else
				K[25] = 0
			end
			if r2 then
				r9 = (r4 * D[9][2])
				K[7] = r9
			else
				K[7] = 0
			end
			if r8 then
				r9 = (r5 * D[8][3])
				r10 = r9
			else
				r10 = 0
			end
			K[22] = r10
			if r8 then
				r10 = (r5 * D[9][3])
				K[13] = r10
			else
				K[13] = 0
			end
			if r11 then
				r11 = (r12 * D[10][1])
				K[29] = r11
			end
			if r2 then
				r2 = (r4 * D[10][2])
				K[28] = r2
			end
			if r8 then
				r2 = (r5 * D[10][3])
				K[26] = r2
			end
			if (not r8) then
				K[22] = 0
			end
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r5 = (r3 + 0)
			r4 = (r6 + r8)
			r11 = (r8 * 2.0)
			r12 = floor(r11)
			r11 = (r8 + r2)
			r10 = (r6 + r2)
			r9 = fma(r4, 0.5, (-0.5))
			r4 = (r6 * 2.0)
			r13 = fma(r11, 0.5, (-0.5))
			r11 = fma(r10, 0.5, (-0.5))
			r10 = floor(r4)
			r4 = (r2 * 2.0)
			r14 = floor(r4)
			r4 = (r9 * 0)
			r9 = (r13 * 0)
			r13 = (r10 > 0.0)
			r15 = (r13 and 1.0 or 0.0)
			r13 = (r10 < 0.0)
			r10 = (r13 and 1.0 or 0.0)
			r13 = (r12 > 0.0)
			r16 = (r13 and 1.0 or 0.0)
			r13 = (r11 * 0)
			r11 = (r12 < 0.0)
			r12 = (r11 and 1.0 or 0.0)
			r11 = fma(r5, 0, 0.87999999523162842)
			r17 = (r3 >= 0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = fma(r5, 0.59999999403953552, 0.40000000596046448)
			r19 = fma(r5, 0.59999999403953552, 0.40000000596046448)
			r5 = (0.0 - r12)
			r12 = (r16 + r5)
			r5 = (r3 >= 1)
			r3 = (r5 and 1.0 or 0.0)
			r5 = A.ScaleAttr[3]
			r16 = (0.0 - r10)
			r10 = (r15 + r16)
			r15 = (r1 * (-0.029146317580716615))
			r16 = fma(r18, (-0.40000000596046448), 0.40000000596046448)
			r20 = (r14 > 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = fma(r18, (-0.87999999523162842), 0.87999999523162842)
			r22 = (r14 < 0.0)
			r14 = (r22 and 1.0 or 0.0)
			r22 = fma(r18, (-0.40000000596046448), 0.40000000596046448)
			r23 = (0.0 - r3)
			r24 = fma(r18, r23, r18)
			r18 = exp2(r15)
			r15 = fma(r4, 2.0, 0)
			r4 = (0.0 - r14)
			r14 = (r21 + r4)
			r21 = A.ScaleAttr[2]
			r4 = fma(r9, 2.0, 0)
			r9 = fma(r13, 2.0, 0)
			r13 = A.InitRotateAttr[1]
			r23 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r26 = fma(r17, r24, r16)
			r16 = fma(r11, r24, r20)
			r20 = fma(r19, r24, r22)
			r24 = (r12 * 0)
			r12 = fma(r18, (-50.000047683761295), 50.000047683761295)
			r18 = (r14 * 0)
			r14 = fma(r3, 1, r26)
			r26 = A.ScaleAttr[4]
			r22 = fma(r3, 1, r20)
			r20 = fma(r3, 0.87999999523162842, r16)
			r16 = (r15 * r24)
			r3 = (r10 * 0)
			r10 = (r7 * r14)
			r14 = A.LocalVecAttr[1]
			r7 = A.LocalVecAttr[2]
			r19 = A.LocalVecAttr[3]
			r11 = (r1 + D[2][4])
			r1 = (r22 * r5)
			r5 = A.LocalPosAttr[1]
			r22 = A.LocalPosAttr[2]
			r17 = A.LocalPosAttr[3]
			r27 = fma(r16, (-2.0), r15)
			r15 = (r20 * r21)
			r21 = (r9 * r3)
			r20 = (r4 * r18)
			r16 = (r24 * r13)
			r24 = (r3 * r25)
			r3 = (r18 * r23)
			r18 = fma(r21, (-2.0), r9)
			r9 = fma(r20, (-2.0), r4)
			r20 = fma(r16, (-2.0), r13)
			r13 = fma(r24, (-2.0), r25)
			r24 = fma(r3, (-2.0), r23)
			r3 = (r6 + (-0.5))
			r6 = (r8 + (-0.5))
			r8 = (r2 + (-0.5))
			r2 = (r11 * (-0.10469736757103847))
			r23 = exp2(r2)
			r2 = fma(r23, (-13.779668519565341), 13.779668519565341)
			r23 = (0.0 - r2)
			r2 = (r11 + r23)
			r23 = (r2 * 14.285715745420021)
			r2 = (r23 * 0)
			r23 = (r2 * 0)
			r25 = (r2 * 0)
			r16 = (r2 * 1)
			r2 = (r11 * (-0.10469736757103847))
			r11 = exp2(r2)
			r2 = fma(r11, (-14.285715745420021), 14.285715745420021)
			r11 = fma(r8, 0, r13)
			r8 = fma(r6, 6.2831854820251465, r24)
			r24 = fma(r3, 0.034906584769487381, r20)
			K[11] = (r10 * D[3][2])
			K[12] = (r1 * D[3][4])
			r1 = fma(r2, r14, r23)
			r23 = fma(r18, r12, r11)
			r18 = fma(r9, r12, r8)
			r9 = fma(r27, r12, r24)
			K[17] = (r15 * D[3][3])
			r15 = fma(r2, r7, r25)
			r25 = fma(r1, r26, r5)
			r1 = sin(r23)
			r5 = cos(r23)
			r23 = fma(r2, r19, r16)
			r2 = sin(r18)
			r16 = cos(r18)
			r18 = fma(r15, r26, r22)
			K[23] = sin(r9)
			r15 = cos(r9)
			r9 = (r25 * D[6][1])
			r22 = (r25 * D[4][1])
			r19 = (r25 * D[5][1])
			r25 = fma(r23, r26, r17)
			r26 = fma(r18, D[6][2], r9)
			r9 = fma(r18, D[4][2], r22)
			r22 = (r2 * r5)
			r23 = (r1 * r16)
			r17 = fma(r18, D[5][2], r19)
			r19 = (r16 * r5)
			r18 = (r1 * r2)
			K[10] = (r15 * r5)
			K[9] = (r15 * r1)
			r1 = (0.0 - r23)
			K[32] = fma(K[23], r22, r1)
			K[20] = (r15 * r16)
			K[16] = (r15 * r2)
			K[19] = fma(K[23], r18, r19)
			r2 = fma(r25, D[4][3], r9)
			K[15] = fma(K[23], r19, r18)
			r19 = fma(r25, D[5][3], r17)
			r17 = (0.0 - r22)
			K[24] = fma(K[23], r23, r17)
			r17 = fma(r25, D[6][3], r26)
			K[18] = (r2 + D[4][4])
			K[21] = (r19 + D[5][4])
			r19 = (K[18] * W[11][1])
			r2 = (K[18] * W[10][1])
			K[30] = (r17 + D[6][4])
			r17 = fma(K[21], W[11][2], r19)
			r19 = fma(K[21], W[10][2], r2)
			r2 = fma(K[30], W[11][3], r17)
			r17 = fma(K[30], W[10][3], r19)
			r19 = (r2 + W[11][4])
			r2 = (r17 + W[10][4])
			r17 = fma(0.0, r2, r19)
			r26 = fma(0.0, r19, r2)
			r2 = (1.0 / r17)
			r17 = (r26 * r2)
			r2 = (0.0 - W[18][2])
			r26 = fma(r17, W[18][4], r2)
			r2 = (1.0 / r26)
			r26 = (0.0 - W[18][3])
			r17 = fma(r2, r26, (-5))
			r26 = (r17 * 0.20000000000000001)
			r17 = clamp(r26, 0.0, 1.0)
			K[14] = (r17 <= 0.0)
			if (not K[14]) then
			else
				K[27] = (W[18][2] * 5.0)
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
			r6 = (K[11] * r8)
			r8 = (K[12] * r7)
			r7 = (K[17] * r5)
			r5 = (r7 * K[32])
			r9 = (r7 * K[10])
			r10 = (r7 * K[15])
			r11 = fma(r6, K[19], r5)
			r5 = fma(r6, K[9], r9)
			r9 = (0.0 * r7)
			r7 = fma(r6, K[24], r10)
			r10 = fma(K[16], r8, r11)
			r11 = (0.0 - r8)
			r12 = fma(K[23], r11, r5)
			r5 = fma(0.0, r6, r9)
			r9 = (0.0 + r10)
			r10 = fma(K[20], r8, r7)
			r7 = (0.0 + r12)
			r12 = fma(0.0, r8, r5)
			r8 = (r9 * K[31])
			r5 = (r9 * K[8])
			r6 = (0.0 + r10)
			r10 = (r9 * K[29])
			r9 = fma(r7, K[25], r8)
			r8 = fma(r7, K[7], r5)
			r5 = (r12 + 1.0)
			r12 = fma(r7, K[28], r10)
			r10 = fma(r6, K[22], r9)
			r9 = fma(r6, K[13], r8)
			r8 = fma(K[18], r5, r10)
			r10 = fma(r6, K[26], r12)
			r12 = fma(K[21], r5, r9)
			r9 = (r8 * W[10][1])
			r6 = (r8 * W[9][1])
			r7 = (r8 * W[11][1])
			r11 = (r8 * W[8][1])
			r8 = fma(K[30], r5, r10)
			r10 = fma(r12, W[10][2], r9)
			r9 = fma(r12, W[9][2], r6)
			r6 = fma(r12, W[11][2], r7)
			r7 = fma(r12, W[8][2], r11)
			r12 = fma(r8, W[10][3], r10)
			r10 = fma(r8, W[9][3], r9)
			r9 = fma(r8, W[11][3], r6)
			r6 = fma(r8, W[8][3], r7)
			r8 = (r12 + W[10][4])
			r12 = (r10 + W[9][4])
			r10 = (r9 + W[11][4])
			r9 = (r6 + W[8][4])
			r2 = r9
			r3 = r12
			r1 = r8
			r4 = r10
			if (not K[14]) then
			else
				r1 = K[27]
				r2 = 0
				r3 = 0
			end
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

