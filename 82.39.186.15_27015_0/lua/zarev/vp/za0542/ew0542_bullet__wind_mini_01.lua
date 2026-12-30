-- oink.industries
-- lua source: lua/zarev/vp/za0542/ew0542_bullet__wind_mini_01.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32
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
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = mn(0.0, r4)
			r9 = sqrt(r6)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			r5 = D[10][3]
			if r11 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = r2
			if (not r11) then
				r13 = 0
			end
			K[9] = r13
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r12) then
				r2 = 0
			end
			K[26] = r2
			if r9 then
				r6 = rsq(r10)
				r5 = r6
			end
			r6 = r5
			if r11 then
				r5 = (r13 * D[8][1])
				K[22] = r5
			else
				K[22] = 0
			end
			if r11 then
				r5 = (r13 * D[9][1])
				K[14] = r5
			else
				K[14] = 0
			end
			if r12 then
				r5 = (r2 * D[8][2])
				r10 = r5
			else
				r10 = 0
			end
			K[10] = r10
			if r12 then
				r10 = (r2 * D[9][2])
				r5 = r10
			else
				r5 = 0
			end
			r10 = (r8 + r7)
			K[19] = r5
			if r11 then
				r11 = (r13 * D[10][1])
				K[9] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[26] = r11
			end
			if (not r12) then
				K[19] = 0
			end
			if (not r12) then
				K[10] = 0
			end
			if (not r9) then
				r6 = 0
			end
			K[25] = r6
			if r9 then
				r12 = (r6 * D[8][3])
				K[27] = r12
			else
				K[27] = 0
			end
			if r9 then
				r12 = (r6 * D[9][3])
				K[7] = r12
			else
				K[7] = 0
			end
			if r9 then
				r9 = (r6 * D[10][3])
				K[25] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r12 = (r4 + r9)
			r11 = (r9 + r6)
			r2 = (r4 + r6)
			r13 = fma(r12, 0.5, (-0.5))
			r12 = fma(r11, 0.5, (-0.5))
			r11 = fma(r2, 0.5, (-0.5))
			r2 = (r4 * 2.0)
			r5 = floor(r2)
			r2 = (r9 * 2.0)
			r7 = floor(r2)
			r2 = (r3 + 0)
			r8 = (r6 * 2.0)
			r14 = (r5 < 0.0)
			r15 = (r14 and 1.0 or 0.0)
			r14 = floor(r8)
			r8 = (r5 > 0.0)
			r5 = (r8 and 1.0 or 0.0)
			r8 = fma(r2, 1.9411765273054573, 0.34000000357627869)
			r16 = fma(r2, 1.9411765273054573, 0.34000000357627869)
			r17 = fma(r2, 1.9411765273054573, 0.34000000357627869)
			r2 = (r7 < 0.0)
			r18 = (r2 and 1.0 or 0.0)
			r2 = (r7 > 0.0)
			r7 = (r2 and 1.0 or 0.0)
			r2 = (r3 >= 0)
			r19 = (r2 and 1.0 or 0.0)
			r2 = (0.0 - r15)
			r15 = (r2 + r5)
			r5 = (r3 + (-0.17000000178813934))
			r2 = (r12 * 0)
			r12 = (r14 < 0.0)
			r20 = (r12 and 1.0 or 0.0)
			r12 = (0.0 - r18)
			r18 = (r12 + r7)
			r7 = (r14 > 0.0)
			r14 = (r7 and 1.0 or 0.0)
			r7 = (r1 * (-0.029146317580716615))
			r12 = fma(r19, (-0.34000000357627869), 0.34000000357627869)
			r21 = (r13 * 0)
			r13 = fma(r5, 0.79999996594020106, 0.67000001668930054)
			r22 = fma(r5, 0.79999996594020106, 0.67000001668930054)
			r23 = A.InitRotateAttr[1]
			r24 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r26 = fma(r5, 0.79999996594020106, 0.67000001668930054)
			r5 = (0.0 - r20)
			r20 = (r5 + r14)
			r5 = (r3 + (-0.51999998092651367))
			r14 = (r3 >= 0.17000000178813934)
			r27 = (r14 and 1.0 or 0.0)
			r14 = (r15 * 0)
			r15 = fma(r19, (-0.34000000357627869), 0.34000000357627869)
			r28 = fma(r19, (-0.34000000357627869), 0.34000000357627869)
			r29 = fma(0.10416668736272305, r5, 0.94999998807907104)
			r30 = fma(0.10416668736272305, r5, 0.94999998807907104)
			r31 = fma(0.10416668736272305, r5, 0.94999998807907104)
			r5 = (0.0 - r27)
			r32 = fma(r19, r5, r19)
			r5 = (r11 * 0.034906584769487381)
			r11 = (r3 >= 0.51999998092651367)
			r19 = (r11 and 1.0 or 0.0)
			r11 = fma(r21, 2.0, 0)
			r21 = (r3 >= 1)
			r3 = (r21 and 1.0 or 0.0)
			r21 = (r18 * 0)
			r18 = fma(r8, r32, r15)
			r8 = fma(r16, r32, r28)
			r28 = (0.0 - r19)
			r16 = fma(r27, r28, r27)
			r28 = fma(r17, r32, r12)
			r12 = (r20 * 0)
			r20 = fma(r2, 2.0, 0)
			r2 = (0.0 - r3)
			r32 = fma(r19, r2, r19)
			r19 = exp2(r7)
			r7 = fma(r13, r16, r18)
			r13 = fma(r22, r16, r8)
			r8 = fma(r26, r16, r28)
			r28 = (r14 * r25)
			r16 = fma(r5, 2.0, 0.17453292012214661)
			r5 = (r11 * r21)
			r26 = (r12 * r24)
			r22 = (r21 * r23)
			r21 = fma(r29, r32, r7)
			r7 = fma(r28, (-2.0), r25)
			r25 = (r20 * r12)
			r12 = (r16 * r14)
			r14 = fma(r26, (-2.0), r24)
			r24 = (r6 + (-0.5))
			r6 = (r9 + (-0.5))
			r9 = fma(r22, (-2.0), r23)
			r22 = A.ScaleAttr[3]
			r23 = fma(r30, r32, r13)
			r13 = fma(r19, (-50.000047683761295), 50.000047683761295)
			r19 = (r4 + (-0.5))
			r4 = fma(r25, (-2.0), r20)
			r25 = fma(r12, (-2.0), r16)
			r12 = A.ScaleAttr[2]
			r16 = fma(r24, 6.2831854820251465, r7)
			r24 = fma(r6, 0, r14)
			r14 = fma(r5, (-2.0), r11)
			r11 = fma(r19, 0, r9)
			r19 = A.ScaleAttr[4]
			r9 = fma(r31, r32, r8)
			r8 = fma(r25, r13, r16)
			r16 = fma(r4, r13, r24)
			r4 = fma(r3, 1, r21)
			r21 = fma(r14, r13, r11)
			r11 = (r1 + D[2][4])
			r1 = fma(r3, 1, r9)
			r9 = fma(r3, 1, r23)
			r3 = cos(r8)
			r23 = sin(r8)
			r8 = sin(r16)
			r14 = (r10 * r4)
			r4 = cos(r16)
			r16 = (r1 * r22)
			K[16] = sin(r21)
			r22 = A.LocalVecAttr[1]
			r1 = A.LocalVecAttr[2]
			r10 = A.LocalVecAttr[3]
			r13 = (r9 * r12)
			r12 = cos(r21)
			K[18] = (r14 * D[3][2])
			r14 = A.LocalPosAttr[1]
			r21 = A.LocalPosAttr[2]
			r9 = A.LocalPosAttr[3]
			K[28] = (r16 * D[3][4])
			K[23] = (r13 * D[3][3])
			r13 = (r3 * r8)
			r16 = (r4 * r23)
			r24 = (r3 * r4)
			r25 = (r23 * r8)
			r32 = (0.0 - r16)
			K[13] = fma(K[16], r13, r32)
			K[15] = (r12 * r3)
			K[11] = fma(K[16], r25, r24)
			r3 = (r11 * (-0.10469736757103847))
			r32 = exp2(r3)
			r3 = fma((-13.779668519565341), r32, 13.779668519565341)
			r32 = (0.0 - r3)
			r3 = (r11 + r32)
			r32 = (r3 * 14.285715745420021)
			r3 = (r32 * 0.004999999888241291)
			r32 = (r3 * 0)
			r31 = (r3 * 0)
			r5 = (r3 * 1)
			r3 = (r11 * (-0.10469736757103847))
			r11 = exp2(r3)
			r3 = fma(r11, (-14.285715745420021), 14.285715745420021)
			r11 = (r12 * r8)
			K[17] = (r12 * r23)
			r23 = fma(r3, r22, r32)
			K[29] = fma(K[16], r24, r25)
			r24 = fma(r3, r10, r5)
			K[24] = (0.0 - r11)
			r11 = fma(r3, r1, r31)
			r31 = fma(r23, r19, r14)
			r23 = (0.0 - r13)
			K[30] = fma(K[16], r16, r23)
			r23 = fma(r11, r19, r21)
			r11 = (r12 * r4)
			r4 = (r31 * D[4][1])
			r12 = (r31 * D[6][1])
			r21 = fma(r24, r19, r9)
			K[12] = (0.0 - r11)
			r11 = (r31 * D[5][1])
			r31 = fma(r23, D[4][2], r4)
			r4 = fma(r23, D[5][2], r11)
			r11 = fma(r21, D[4][3], r31)
			r31 = fma(r23, D[6][2], r12)
			r23 = fma(r21, D[5][3], r4)
			K[21] = (r11 + D[4][4])
			r11 = fma(r21, D[6][3], r31)
			K[8] = (r23 + D[5][4])
			K[20] = (r11 + D[6][4])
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
			r6 = (K[28] * r7)
			r7 = (K[18] * r8)
			r8 = (K[13] * r6)
			r9 = fma(r7, K[11], r8)
			r8 = (K[23] * r5)
			r5 = (K[15] * r6)
			r10 = fma(r8, K[24], r9)
			r9 = fma(r7, K[17], r5)
			r5 = (K[29] * r6)
			r11 = (0.0 + r10)
			r10 = (0.0 * r6)
			r6 = fma(K[16], r8, r9)
			r9 = fma(K[30], r7, r5)
			r5 = (r11 * K[22])
			r12 = (0.0 + r6)
			r6 = fma(0.0, r7, r10)
			r7 = fma(r8, K[12], r9)
			r9 = fma(r12, K[10], r5)
			r5 = (r11 * K[14])
			r10 = (0.0 - r8)
			r8 = fma(0.0, r10, r6)
			r6 = (0.0 + r7)
			r7 = (r11 * K[9])
			r11 = fma(r12, K[19], r5)
			r5 = fma(r6, K[27], r9)
			r9 = (r8 + 1.0)
			r8 = fma(r12, K[26], r7)
			r12 = fma(r6, K[7], r11)
			r11 = fma(K[21], r9, r5)
			r5 = fma(r6, K[25], r8)
			r6 = fma(K[8], r9, r12)
			r12 = (r11 * W[10][1])
			r8 = (r11 * W[9][1])
			r7 = (r11 * W[8][1])
			r10 = (r11 * W[11][1])
			r11 = fma(K[20], r9, r5)
			r9 = fma(r6, W[10][2], r12)
			r12 = fma(r6, W[9][2], r8)
			r8 = fma(r6, W[8][2], r7)
			r7 = fma(r6, W[11][2], r10)
			r6 = fma(r11, W[10][3], r9)
			r9 = fma(r11, W[9][3], r12)
			r12 = fma(r11, W[8][3], r8)
			r8 = fma(r11, W[11][3], r7)
			r7 = (r6 + W[10][4])
			r6 = (r9 + W[9][4])
			r9 = (r12 + W[8][4])
			r12 = (r8 + W[11][4])
			r2 = r9
			r3 = r6
			r1 = r7
			r4 = r12
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

