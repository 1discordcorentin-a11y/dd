-- oink.industries
-- lua source: lua/zarev/vp/za0542/ew0542_bullet__wind_mini_02.lua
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r9 > 0.0)
			r9 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r10) then
				r12 = 0
			end
			K[27] = r12
			if r11 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r9 + (-0.0))
			r9 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[12] = r7
			if (not r2) then
				r5 = 0
			end
			K[21] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[28] = r6
			else
				K[28] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[8] = r6
			else
				K[8] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[23] = r6
			else
				K[23] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[7] = r6
			else
				K[7] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[20] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[13] = r9
			else
				K[13] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[12] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[21] = r11
			end
			if (not r2) then
				K[20] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r4 + r2)
			r7 = (r2 + r11)
			r10 = (r4 + r11)
			r12 = fma(r5, 0.5, (-0.5))
			r5 = fma(r7, 0.5, (-0.5))
			r7 = fma(r10, 0.5, (-0.5))
			r10 = (r4 * 2.0)
			r9 = floor(r10)
			r10 = (r3 + 0)
			r6 = (r3 + (-0.17000000178813934))
			r13 = (r9 < 0.0)
			r14 = (r13 and 1.0 or 0.0)
			r13 = (r3 + (-0.37999999523162842))
			r15 = fma(r10, 2.4117648347851302, 0.43999999761581421)
			r16 = fma(r10, 0.99999991234611163, 0.18000000715255737)
			r17 = fma(r10, 2.4117648347851302, 0.43999999761581421)
			r10 = (r9 > 0.0)
			r9 = (r10 and 1.0 or 0.0)
			r10 = fma(1.4285712461082247, r6, 0.85000002384185791)
			r18 = fma(0.42857145898196258, r6, 0.34999999403953552)
			r19 = fma(1.4285712461082247, r6, 0.85000002384185791)
			r6 = (r2 * 2.0)
			r20 = floor(r6)
			r6 = fma(r13, 0.86666660043928623, 1.1499999761581421)
			r21 = fma(r13, 0.2333333002196431, 0.43999999761581421)
			r22 = fma(r13, 0.86666660043928623, 1.1499999761581421)
			r13 = (r3 >= 0)
			r23 = (r13 and 1.0 or 0.0)
			r13 = (0.0 - r14)
			r14 = (r13 + r9)
			r13 = (r11 * 2.0)
			r9 = (r3 >= 0.17000000178813934)
			r24 = (r9 and 1.0 or 0.0)
			r9 = floor(r13)
			r13 = fma(r23, (-0.43999999761581421), 0.43999999761581421)
			r25 = (r3 + (-0.68000000715255737))
			r26 = (r7 * 0.034906584769487381)
			r7 = (r20 < 0.0)
			r27 = (r7 and 1.0 or 0.0)
			r7 = (r5 * 0)
			r5 = (r20 > 0.0)
			r20 = (r5 and 1.0 or 0.0)
			r5 = (r14 * 0)
			r14 = fma(r23, (-0.18000000715255737), 0.18000000715255737)
			r28 = fma(r23, (-0.43999999761581421), 0.43999999761581421)
			r29 = (0.0 - r24)
			r30 = fma(r23, r29, r23)
			r29 = (r1 * (-0.029146317580716615))
			r23 = fma(r25, 0.4062499941792338, 1.4099999666213989)
			r31 = (r9 < 0.0)
			r32 = (r31 and 1.0 or 0.0)
			r31 = fma(r25, 0, 0.50999999046325684)
			r33 = fma(r15, r30, r13)
			r13 = A.InitRotateAttr[1]
			r15 = A.InitRotateAttr[2]
			r34 = A.InitRotateAttr[3]
			r35 = fma(r25, 0.4062499941792338, 1.4099999666213989)
			r25 = (r9 > 0.0)
			r9 = (r25 and 1.0 or 0.0)
			r25 = (0.0 - r27)
			r27 = (r25 + r20)
			r25 = (r3 >= 0.37999999523162842)
			r20 = (r25 and 1.0 or 0.0)
			r25 = fma(r16, r30, r14)
			r16 = A.ScaleAttr[2]
			r14 = fma(r17, r30, r28)
			r17 = exp2(r29)
			r29 = (0.0 - r32)
			r32 = (r29 + r9)
			r9 = (0.0 - r20)
			r29 = fma(r24, r9, r24)
			r9 = (r27 * 0)
			r27 = (r12 * 0)
			r12 = (r3 >= 0.68000000715255737)
			r24 = (r12 and 1.0 or 0.0)
			r12 = (r32 * 0)
			r32 = fma(r26, 2.0, 0.17453292012214661)
			r26 = fma(r7, 2.0, 0)
			r7 = fma(r18, r29, r25)
			r25 = fma(r19, r29, r14)
			r19 = (0.0 - r24)
			r14 = fma(r20, r19, r20)
			r20 = fma(r27, 2.0, 0)
			r27 = (r32 * r5)
			r19 = (r26 * r12)
			r18 = (r5 * r34)
			r5 = (r12 * r15)
			r12 = (r3 >= 1)
			r3 = (r12 and 1.0 or 0.0)
			r12 = (r2 + (-0.5))
			r2 = fma(r27, (-2.0), r32)
			r32 = (r11 + (-0.5))
			r11 = fma(r18, (-2.0), r34)
			r34 = (r9 * r13)
			r18 = fma(r5, (-2.0), r15)
			r15 = A.ScaleAttr[3]
			r5 = fma(r22, r14, r25)
			r25 = fma(r17, (-50.000047683761295), 50.000047683761295)
			r17 = fma(r19, (-2.0), r26)
			r26 = fma(r34, (-2.0), r13)
			r13 = (r20 * r9)
			r9 = (r4 + (-0.5))
			r4 = fma(r32, 6.2831854820251465, r11)
			r32 = fma(r12, 0, r18)
			r18 = fma(r10, r29, r33)
			r29 = (0.0 - r3)
			r10 = fma(r24, r29, r24)
			r24 = fma(r13, (-2.0), r20)
			r13 = fma(r9, 0, r26)
			r26 = fma(r2, r25, r4)
			r4 = fma(r17, r25, r32)
			r32 = fma(r6, r14, r18)
			r18 = A.ScaleAttr[4]
			r6 = fma(r35, r10, r5)
			r5 = fma(r24, r25, r13)
			r13 = fma(r21, r14, r7)
			r21 = cos(r26)
			r7 = sin(r26)
			r26 = fma(r23, r10, r32)
			r23 = sin(r4)
			r32 = fma(r3, 1.5399999618530273, r6)
			r6 = cos(r4)
			r4 = fma(r31, r10, r13)
			r31 = A.LocalPosAttr[1]
			r13 = A.LocalPosAttr[2]
			r10 = A.LocalPosAttr[3]
			r14 = (r1 + D[2][4])
			r1 = fma(r3, 1.5399999618530273, r26)
			K[30] = sin(r5)
			r26 = (r32 * r15)
			r15 = A.LocalVecAttr[1]
			r32 = A.LocalVecAttr[2]
			r24 = A.LocalVecAttr[3]
			r25 = fma(r3, 0.50999999046325684, r4)
			r3 = cos(r5)
			r5 = (r8 * r1)
			K[15] = (r26 * D[3][4])
			r26 = (r21 * r23)
			r8 = (r6 * r7)
			r1 = (r21 * r6)
			K[18] = (r5 * D[3][2])
			r5 = (r7 * r23)
			r4 = (0.0 - r8)
			K[25] = fma(K[30], r26, r4)
			r4 = (r25 * r16)
			K[9] = fma(K[30], r5, r1)
			r25 = (r14 * (-0.10469736757103847))
			r16 = exp2(r25)
			r25 = fma((-13.779668519565341), r16, 13.779668519565341)
			r16 = (0.0 - r25)
			r25 = (r14 + r16)
			r16 = (r25 * 14.285715745420021)
			r25 = (r16 * 0.004999999888241291)
			r16 = (r25 * 0)
			r35 = (r25 * 0)
			r17 = (r25 * 1)
			r25 = (r14 * (-0.10469736757103847))
			r14 = exp2(r25)
			r25 = fma(r14, (-14.285715745420021), 14.285715745420021)
			K[11] = (r3 * r21)
			K[10] = (r4 * D[3][3])
			K[14] = (r3 * r7)
			r7 = (r3 * r23)
			r23 = fma(r25, r15, r16)
			K[16] = fma(K[30], r1, r5)
			r5 = fma(r25, r32, r35)
			r32 = (0.0 - r26)
			K[26] = fma(K[30], r8, r32)
			r8 = fma(r23, r18, r31)
			K[17] = (0.0 - r7)
			r7 = fma(r25, r24, r17)
			r24 = fma(r5, r18, r13)
			r13 = (r3 * r6)
			r6 = (r8 * D[4][1])
			r3 = (r8 * D[6][1])
			r5 = fma(r7, r18, r10)
			K[29] = (0.0 - r13)
			r13 = (r8 * D[5][1])
			r8 = fma(r24, D[4][2], r6)
			r6 = fma(r24, D[5][2], r13)
			r13 = fma(r5, D[4][3], r8)
			r8 = fma(r24, D[6][2], r3)
			r24 = fma(r5, D[5][3], r6)
			K[24] = (r13 + D[4][4])
			r13 = fma(r5, D[6][3], r8)
			K[22] = (r24 + D[5][4])
			K[19] = (r13 + D[6][4])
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
			r5 = fma(0.5, (-1), r6)
			r6 = (K[15] * r7)
			r7 = (K[18] * r8)
			r8 = (K[25] * r6)
			r9 = fma(r7, K[9], r8)
			r8 = (K[11] * r6)
			r10 = (K[10] * r5)
			r5 = fma(r7, K[14], r8)
			r8 = fma(r10, K[17], r9)
			r9 = (K[16] * r6)
			r11 = (0.0 * r6)
			r6 = fma(K[30], r10, r5)
			r5 = (0.0 + r8)
			r8 = fma(K[26], r7, r9)
			r9 = fma(0.0, r7, r11)
			r11 = (0.0 + r6)
			r6 = (r5 * K[28])
			r7 = fma(r10, K[29], r8)
			r8 = fma(r11, K[23], r6)
			r6 = (r5 * K[8])
			r12 = (0.0 - r10)
			r10 = fma(0.0, r12, r9)
			r9 = (0.0 + r7)
			r7 = (r5 * K[27])
			r5 = fma(r11, K[7], r6)
			r6 = fma(r9, K[20], r8)
			r8 = (r10 + 1.0)
			r10 = fma(r11, K[12], r7)
			r7 = fma(r9, K[13], r5)
			r5 = fma(K[24], r8, r6)
			r6 = fma(r9, K[21], r10)
			r9 = fma(K[22], r8, r7)
			r7 = (r5 * W[10][1])
			r10 = (r5 * W[9][1])
			r11 = fma(K[19], r8, r6)
			r6 = (r5 * W[8][1])
			r8 = (r5 * W[11][1])
			r5 = fma(r9, W[10][2], r7)
			r7 = fma(r9, W[9][2], r10)
			r10 = fma(r9, W[8][2], r6)
			r6 = fma(r9, W[11][2], r8)
			r8 = fma(r11, W[10][3], r5)
			r5 = fma(r11, W[9][3], r7)
			r7 = fma(r11, W[8][3], r10)
			r10 = fma(r11, W[11][3], r6)
			r11 = (r8 + W[10][4])
			r8 = (r5 + W[9][4])
			r5 = (r7 + W[8][4])
			r7 = (r10 + W[11][4])
			r2 = r5
			r3 = r8
			r1 = r11
			r4 = r7
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

