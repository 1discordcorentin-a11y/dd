-- oink.industries
-- lua source: lua/zarev/vp/za0542/ew0542_sign__wind_ground02_copy1.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29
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
			r3 = W[18][2]
		else
			r3 = 0
		end
		if K[5] then
			r2 = (r3 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[6]) then
		else
			r2 = A.RandomAttr[2]
			r3 = A.RandomAttr[3]
			r4 = A.RandomAttr[1]
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[9][2], D[9][2], r5)
			r5 = (D[10][1] * D[10][1])
			r7 = (r2 * 2.0)
			r8 = floor(r7)
			r7 = (r3 * 2.0)
			r9 = floor(r7)
			r7 = fma(D[10][2], D[10][2], r5)
			r5 = (r1 * (-0.029146317580716615))
			r10 = (r4 + r3)
			r11 = (D[8][1] * D[8][1])
			r12 = (r4 * 2.0)
			r13 = fma(r10, 0.5, (-0.5))
			r10 = floor(r12)
			r12 = (r3 + (-0.5))
			r14 = fma(D[8][2], D[8][2], r11)
			r11 = fma(D[9][3], D[9][3], r6)
			r6 = (r9 < 0.0)
			r15 = (r6 and 1.0 or 0.0)
			r6 = (r2 + r3)
			r3 = (r8 < 0.0)
			r16 = (r3 and 1.0 or 0.0)
			r3 = (r13 * 0)
			r13 = (r8 > 0.0)
			r8 = (r13 and 1.0 or 0.0)
			r13 = fma(r6, 0.5, (-0.5))
			r6 = (r9 > 0.0)
			r9 = (r6 and 1.0 or 0.0)
			r6 = fma(D[8][3], D[8][3], r14)
			r14 = (r10 < 0.0)
			r17 = (r14 and 1.0 or 0.0)
			r14 = (r2 + (-0.5))
			r18 = (r10 > 0.0)
			r10 = (r18 and 1.0 or 0.0)
			r18 = (0.0 - r16)
			r16 = (r18 + r8)
			r18 = (0.0 - r15)
			r15 = (r18 + r9)
			r9 = A.InitRotateAttr[1]
			r18 = A.InitRotateAttr[2]
			r8 = A.InitRotateAttr[3]
			r19 = (r4 + r2)
			r2 = (r13 * 0.01745329238474369)
			r13 = exp2(r5)
			r5 = (0.0 - r17)
			r17 = (r5 + r10)
			r5 = r6
			r10 = r11
			r20 = sqrt(r11)
			r21 = fma(r19, 0.5, (-0.5))
			r19 = sqrt(r6)
			r22 = (r15 * 0)
			r15 = (r21 * 0)
			r21 = fma(r3, 2.0, 0)
			r3 = (r16 * 0)
			r16 = fma(r2, 2.0, (-0.034906584769487381))
			r2 = A.ScaleAttr[1]
			r23 = A.ScaleAttr[2]
			r24 = A.ScaleAttr[3]
			r25 = fma(r15, 2.0, 0)
			r15 = fma(r13, (-50.000047683761295), 50.000047683761295)
			r13 = (r17 * 0)
			r17 = (r19 > 0.0)
			r19 = (r3 * r9)
			r26 = (r22 * r18)
			r27 = (r25 * r3)
			r3 = (r16 * r22)
			K[29] = (r20 > 0.0)
			r20 = fma(r19, (-2.0), r9)
			r9 = (r13 * r8)
			r19 = fma(r26, (-2.0), r18)
			r18 = (r21 * r13)
			r13 = fma(r27, (-2.0), r25)
			r25 = mn(0.0, r4)
			r27 = fma(r9, (-2.0), r8)
			r8 = (r4 + (-0.5))
			r4 = fma(r18, (-2.0), r21)
			r18 = fma(r3, (-2.0), r16)
			r3 = A.ScaleAttr[4]
			r16 = (r25 + (-0.0))
			r25 = clamp(r16, 0.0, 1.0)
			r16 = fma(r12, 0, r27)
			r12 = fma(r8, 0.17453292012214661, r20)
			r8 = fma(r14, 6.2831854820251465, r19)
			r14 = (r1 + D[2][4])
			r1 = (r23 * 1)
			r23 = (r25 + r2)
			r2 = fma(r4, r15, r16)
			r4 = fma(r13, r15, r12)
			r13 = A.LocalVecAttr[1]
			r12 = A.LocalVecAttr[2]
			r16 = A.LocalVecAttr[3]
			r25 = fma(r18, r15, r8)
			r8 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r18 = A.LocalPosAttr[3]
			r19 = r8
			r20 = r16
			r27 = (r23 * 1)
			r23 = cos(r2)
			K[22] = sin(r4)
			r21 = cos(r4)
			r4 = sin(r25)
			r9 = (r24 * 1)
			r24 = cos(r25)
			K[7] = fma(D[10][3], D[10][3], r7)
			r7 = sin(r2)
			K[28] = (r1 * D[3][3])
			r1 = (r14 * (-0.10469736757103847))
			r2 = exp2(r1)
			r1 = fma((-13.779668519565341), r2, 13.779668519565341)
			r2 = (0.0 - r1)
			r1 = (r14 + r2)
			r2 = (r1 * 14.285715745420021)
			r1 = (r2 * 0)
			r2 = (r1 * 0)
			r25 = (r1 * 0)
			r26 = (r1 * 1)
			r1 = (r14 * (-0.10469736757103847))
			r14 = exp2(r1)
			r1 = fma(r14, (-14.285715745420021), 14.285715745420021)
			r14 = (r4 * r23)
			r22 = sqrt(K[7])
			r28 = (r7 * r24)
			if r17 then
				r29 = rsq(r6)
				r5 = r29
			end
			r29 = fma(r1, r13, r2)
			r13 = r5
			if K[29] then
				r2 = rsq(r11)
				r10 = r2
			end
			K[14] = (r27 * D[3][2])
			r27 = (r23 * r24)
			r2 = (r4 * r7)
			r11 = (0.0 - r28)
			K[30] = fma(K[22], r14, r11)
			K[9] = (r9 * D[3][4])
			K[11] = (r21 * r23)
			K[24] = (r21 * r7)
			K[26] = fma(K[22], r2, r27)
			K[16] = (r21 * r4)
			r4 = fma(r1, r12, r25)
			r25 = fma(r1, r16, r26)
			K[18] = fma(K[22], r27, r2)
			r2 = fma(r29, r3, r8)
			K[12] = (r22 > 0.0)
			r22 = (0.0 - r14)
			K[13] = fma(K[22], r28, r22)
			r28 = r10
			if r17 then
				r22 = (r5 * D[8][1])
				r19 = r22
			end
			K[8] = r19
			if (not r17) then
				K[8] = 0
			end
			K[10] = (r21 * r24)
			r21 = K[8]
			if K[12] then
				K[31] = rsq(K[7])
			end
			if K[29] then
				r24 = (r10 * D[8][2])
				r20 = r24
			end
			K[27] = r20
			if (not K[29]) then
				K[27] = 0
			end
			r20 = fma(r4, r3, r15)
			r4 = (r2 * D[5][1])
			r15 = fma(r25, r3, r18)
			r18 = (r2 * D[6][1])
			r3 = (r2 * D[4][1])
			if r17 then
				r2 = (r5 * D[10][1])
				r21 = r2
			end
			K[15] = r21
			if r17 then
				r21 = (r5 * D[9][1])
				r13 = r21
			end
			K[21] = r13
			if (not r17) then
				K[21] = 0
			end
			r13 = fma(r20, D[5][2], r4)
			r4 = fma(r20, D[6][2], r18)
			r18 = fma(r20, D[4][2], r3)
			if (not r17) then
				K[15] = 0
			end
			if K[29] then
				K[25] = (r10 * D[9][2])
			end
			r17 = fma(r15, D[4][3], r18)
			if K[29] then
				r18 = (r10 * D[10][2])
				r28 = r18
			end
			K[17] = r28
			if (not K[29]) then
				K[17] = 0
			end
			r28 = fma(r15, D[5][3], r13)
			K[23] = (r17 + D[4][4])
			K[20] = (r28 + D[5][4])
			r28 = fma(r15, D[6][3], r4)
			K[19] = (r28 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16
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
			r6 = K[7]
			r9 = (K[28] * r5)
			r5 = (K[14] * r8)
			r8 = (r9 * K[30])
			r10 = (K[9] * r7)
			r7 = (r9 * K[11])
			r11 = fma(r5, K[26], r8)
			r8 = fma(r5, K[24], r7)
			r7 = fma(K[16], r10, r11)
			r11 = r7
			r12 = r10
			r13 = (r9 * K[18])
			r14 = (0.0 - r10)
			r15 = fma(K[22], r14, r8)
			r14 = (0.0 + r7)
			if K[12] then
				r11 = K[31]
			end
			r7 = fma(r5, K[13], r13)
			r13 = (0.0 + r15)
			r15 = (0.0 * r9)
			r9 = (r14 * K[8])
			r8 = fma(r10, K[10], r7)
			r7 = fma(0.0, r5, r15)
			r5 = fma(r13, K[27], r9)
			r9 = fma(0.0, r10, r7)
			r10 = K[15]
			if K[29] then
				r12 = K[25]
			end
			r7 = r12
			if (not K[29]) then
				r7 = 0
			end
			r12 = (r14 * K[21])
			if K[12] then
				r15 = (r11 * D[8][3])
				r6 = r15
			end
			r15 = r6
			if (not K[12]) then
				r15 = 0
			end
			r6 = (0.0 + r8)
			r8 = (r14 * K[15])
			r14 = r15
			if K[12] then
				r16 = (r11 * D[9][3])
				r10 = r16
			end
			r16 = fma(r13, r7, r12)
			r7 = r10
			if (not K[12]) then
				r7 = 0
			end
			r10 = fma(r6, r15, r5)
			r5 = (r9 + 1.0)
			if K[12] then
				r9 = (r11 * D[10][3])
				r14 = r9
			end
			r9 = fma(r13, K[17], r8)
			r13 = r14
			if (not K[12]) then
				r13 = 0
			end
			r14 = fma(r6, r7, r16)
			r16 = fma(K[23], r5, r10)
			r10 = fma(r6, r13, r9)
			r6 = fma(K[20], r5, r14)
			r14 = (r16 * W[10][1])
			r9 = (r16 * W[9][1])
			r13 = (r16 * W[8][1])
			r7 = (r16 * W[11][1])
			r16 = fma(K[19], r5, r10)
			r5 = fma(r6, W[10][2], r14)
			r14 = fma(r6, W[9][2], r9)
			r9 = fma(r6, W[8][2], r13)
			r13 = fma(r6, W[11][2], r7)
			r6 = fma(r16, W[10][3], r5)
			r5 = fma(r16, W[9][3], r14)
			r14 = fma(r16, W[8][3], r9)
			r9 = fma(r16, W[11][3], r13)
			r16 = (r6 + W[10][4])
			r6 = (r5 + W[9][4])
			r5 = (r14 + W[8][4])
			r14 = (r9 + W[11][4])
			r2 = r5
			r3 = r6
			r1 = r16
			r4 = r14
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

