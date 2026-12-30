-- oink.industries
-- lua source: lua/zarev/vp/za0443/ew0443_1_bullet__flash.lua
local H = ...
local band = H.band
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30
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
			r7 = (r4 * 2.0)
			r8 = floor(r7)
			r7 = (r5 * 2.0)
			r9 = floor(r7)
			r7 = (r2 * 2.0)
			r10 = floor(r7)
			r7 = (r8 < 0.0)
			r11 = (r7 and 1.0 or 0.0)
			r7 = (r8 > 0.0)
			r8 = (r7 and 1.0 or 0.0)
			r7 = (r3 + (-0.12999999523162842))
			r12 = (r3 + (-0.43999999761581421))
			r13 = (r3 + 0)
			r14 = fma((-1.0645161150769562), r7, 0.5)
			r15 = fma((-1.0645161150769562), r7, 0.5)
			r7 = (r9 < 0.0)
			r16 = (r7 and 1.0 or 0.0)
			r7 = (r9 > 0.0)
			r9 = (r7 and 1.0 or 0.0)
			r7 = fma((-0.30357143047208685), r12, 0.17000000178813934)
			r17 = fma(r13, (-2.3076924840374171), 0.80000001192092896)
			r18 = fma(r13, (-2.3076924840374171), 0.80000001192092896)
			r13 = (r10 < 0.0)
			r19 = (r13 and 1.0 or 0.0)
			r13 = fma((-0.30357143047208685), r12, 0.17000000178813934)
			r12 = (0.0 - r16)
			r16 = (r12 + r9)
			r12 = (r10 > 0.0)
			r10 = (r12 and 1.0 or 0.0)
			r12 = (r4 + r5)
			r9 = (r5 + r2)
			r20 = (r4 + r2)
			r21 = (0.0 - r11)
			r11 = (r21 + r8)
			r8 = (r3 >= 0)
			r21 = (r8 and 1.0 or 0.0)
			r8 = fma(r12, 0.5, (-0.5))
			r12 = fma(r9, 0.5, (-0.5))
			r9 = fma(r20, 0.5, (-0.5))
			r20 = (r3 >= 0.12999999523162842)
			r22 = (r20 and 1.0 or 0.0)
			r20 = (0.0 - r19)
			r19 = (r20 + r10)
			r20 = fma(r21, (-0.80000001192092896), 0.80000001192092896)
			r10 = fma(r21, (-0.80000001192092896), 0.80000001192092896)
			r23 = (r8 * 0)
			r8 = (r12 * 0)
			r12 = (0.0 - r22)
			r24 = fma(r21, r12, r21)
			r12 = (r9 * 0)
			r9 = (r16 * 0)
			r16 = fma(r23, 2.0, 0)
			r23 = fma(r8, 2.0, 0)
			r8 = fma(r12, 2.0, 0)
			r12 = fma(r18, r24, r10)
			r10 = A.InitRotateAttr[1]
			r18 = A.InitRotateAttr[2]
			r21 = A.InitRotateAttr[3]
			r25 = (r3 >= 0.43999999761581421)
			r26 = (r25 and 1.0 or 0.0)
			r25 = fma(r17, r24, r20)
			r17 = (r3 >= 1)
			r3 = (r17 and 1.0 or 0.0)
			r17 = (r19 * 0)
			r19 = (0.0 - r26)
			r24 = fma(r22, r19, r22)
			r22 = (r1 + D[2][4])
			r19 = (0.0 - r3)
			r20 = fma(r26, r19, r26)
			r26 = fma(r15, r24, r12)
			r15 = A.ScaleAttr[2]
			r12 = fma(r14, r24, r25)
			r25 = A.ScaleAttr[4]
			r14 = (r16 * r9)
			r24 = (r11 * 0)
			r11 = fma(r13, r20, r26)
			r13 = A.LocalVecAttr[1]
			r26 = A.LocalVecAttr[2]
			r19 = A.LocalVecAttr[3]
			r27 = (r23 * r17)
			r28 = fma(r7, r20, r12)
			r20 = fma(r14, (-2.0), r16)
			r14 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r12 = A.LocalPosAttr[3]
			r7 = (r9 * r10)
			r9 = (r22 * r22)
			r29 = (r8 * r24)
			r30 = (r17 * r18)
			r17 = (r24 * r21)
			r24 = fma(r27, (-2.0), r23)
			r23 = fma(r7, (-2.0), r10)
			r7 = (r9 * 0)
			r9 = fma(r29, (-2.0), r8)
			r29 = fma(r30, (-2.0), r18)
			r30 = (r2 + (-0.5))
			r2 = fma(r17, (-2.0), r21)
			r17 = (r4 + (-0.5))
			r4 = (r7 * 0.5)
			r21 = (r4 * 0)
			r4 = (r7 * 0.5)
			r18 = (r4 * (-1))
			r4 = (r5 + (-0.5))
			r5 = (r7 * 0.5)
			r7 = (r5 * 0)
			r5 = fma(r22, r13, r21)
			r21 = fma(r22, r26, r18)
			r26 = fma(r3, 0, r28)
			r28 = fma(r22, r19, r7)
			r22 = fma(r30, 6.2831854820251465, r2)
			r2 = fma(r17, 0, r23)
			r17 = fma(r5, r25, r14)
			r5 = fma(r21, r25, r16)
			r21 = fma(r4, 0, r29)
			r4 = (r6 * r26)
			r6 = fma(r28, r25, r12)
			r12 = fma(r3, 0, r11)
			r11 = (r17 * D[4][1])
			r3 = (r17 * D[5][1])
			r25 = fma(r9, r1, r22)
			r22 = fma(r20, r1, r2)
			r2 = fma(r24, r1, r21)
			r24 = fma(r5, D[4][2], r11)
			r11 = (r17 * D[6][1])
			K[14] = (r4 * D[3][2])
			r4 = fma(r5, D[5][2], r3)
			r3 = (r12 * r15)
			r15 = fma(r6, D[4][3], r24)
			r24 = cos(r22)
			r12 = sin(r22)
			r22 = fma(r5, D[6][2], r11)
			r11 = sin(r2)
			r5 = cos(r2)
			r2 = cos(r25)
			r17 = fma(r6, D[5][3], r4)
			K[15] = (r15 + D[4][4])
			r15 = sin(r25)
			K[17] = (r3 * D[3][3])
			r3 = fma(r6, D[6][3], r22)
			K[12] = (r17 + D[5][4])
			r17 = (0.0 - W[17][1])
			r6 = (K[15] + r17)
			r17 = (r24 * r11)
			r22 = (r12 * r11)
			K[20] = (r2 * r24)
			r11 = (r24 * r5)
			r24 = (r12 * r5)
			K[19] = (r2 * r5)
			K[16] = (0.0 - r15)
			r5 = (0.0 - W[17][2])
			r25 = (K[12] + r5)
			r5 = (r6 * r6)
			K[13] = (r3 + D[6][4])
			K[10] = (r2 * r12)
			K[11] = fma(r15, r11, r22)
			r22 = fma(r25, r25, r5)
			r25 = (0.0 - W[17][3])
			r5 = (K[13] + r25)
			r25 = (0.0 - r17)
			K[18] = fma(r15, r24, r25)
			r15 = fma(r5, r5, r22)
			r5 = sqrt(r15)
			r15 = (K[15] * W[10][1])
			r22 = (K[15] * W[11][1])
			r24 = mx(r5, 15)
			r5 = fma(K[12], W[10][2], r15)
			r15 = fma(K[12], W[11][2], r22)
			K[7] = (r24 * 0.066666666666666666)
			r24 = fma(K[13], W[10][3], r5)
			r5 = fma(K[13], W[11][3], r15)
			r15 = (r24 + W[10][4])
			r24 = (r5 + W[11][4])
			r5 = fma(0.0, r15, r24)
			r22 = fma(0.0, r24, r15)
			r24 = (1.0 / r5)
			r5 = (r22 * r24)
			r24 = (0.0 - W[18][2])
			r22 = fma(r5, W[18][4], r24)
			r24 = (1.0 / r22)
			r22 = (0.0 - W[18][3])
			r5 = fma(r24, r22, (-0.10000000149011612))
			r24 = (r5 * 0.20408163271512353)
			r5 = clamp(r24, 0.0, 1.0)
			K[9] = (r5 <= 0.0)
			if (not K[9]) then
			else
				K[8] = (W[18][2] * 5.0)
			end
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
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
			r4 = 1
			r2 = 0
			r3 = 0
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, 0, r8)
			r8 = (K[14] * r5)
			r5 = fma(0.5, 0, r9)
			r9 = (K[17] * r5)
			r5 = (r9 * K[16])
			r7 = (r9 * K[20])
			r6 = fma(r8, K[19], r5)
			r5 = (r9 * K[10])
			r9 = fma(r8, K[11], r7)
			r7 = (0.0 + r6)
			r6 = fma(r8, K[18], r5)
			r5 = (0.0 + r9)
			r9 = (r7 * W[12][1])
			r8 = (r7 * W[13][1])
			r10 = (r7 * W[14][1])
			r7 = (0.0 + r6)
			r6 = fma(r5, W[12][2], r9)
			r9 = fma(r5, W[13][2], r8)
			r8 = fma(r5, W[14][2], r10)
			r5 = fma(r7, W[12][3], r6)
			r6 = fma(r7, W[13][3], r9)
			r9 = fma(r7, W[14][3], r8)
			r8 = (r5 + W[12][4])
			r5 = (r6 + W[13][4])
			r6 = (r9 + W[14][4])
			r9 = fma(r8, K[7], K[15])
			r8 = fma(r5, K[7], K[12])
			r5 = fma(r6, K[7], K[13])
			r6 = (r9 * W[9][1])
			r7 = (r9 * W[8][1])
			r10 = (r9 * W[10][1])
			r11 = (r9 * W[11][1])
			r9 = fma(r8, W[9][2], r6)
			r6 = fma(r8, W[8][2], r7)
			r7 = fma(r8, W[10][2], r10)
			r10 = fma(r8, W[11][2], r11)
			r11 = fma(r5, W[9][3], r9)
			r9 = fma(r5, W[8][3], r6)
			r6 = fma(r5, W[10][3], r7)
			r7 = (r11 + W[9][4])
			r11 = (r9 + W[8][4])
			r9 = fma(r5, W[11][3], r10)
			r5 = (r6 + W[10][4])
			r6 = (r9 + W[11][4])
			r2 = r11
			r3 = r7
			r1 = r5
			r4 = r6
			if (not K[9]) then
			else
				r1 = K[8]
				r2 = 0
				r3 = 0
			end
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

