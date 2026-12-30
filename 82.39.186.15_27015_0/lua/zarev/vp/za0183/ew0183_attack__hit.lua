-- oink.industries
-- lua source: lua/zarev/vp/za0183/ew0183_attack__hit.lua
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
			r5 = A.RandomAttr[3]
			r2 = (r4 * 2.0)
			r7 = A.RandomAttr[2]
			r8 = floor(r2)
			r2 = (r5 * 2.0)
			r9 = floor(r2)
			r2 = (r8 > 0.0)
			r10 = (r2 and 1.0 or 0.0)
			r2 = (r7 * 2.0)
			r11 = floor(r2)
			r2 = (r8 < 0.0)
			r8 = (r2 and 1.0 or 0.0)
			r2 = (r3 + 0)
			r12 = (r3 + (-0.12999999523162842))
			r13 = (r3 + (-0.43999999761581421))
			r14 = fma(r2, (-2.3076924840374171), 0.80000001192092896)
			r15 = fma(r2, (-2.3076924840374171), 0.80000001192092896)
			r2 = (0.0 - r8)
			r8 = (r10 + r2)
			r10 = (r9 > 0.0)
			r2 = (r10 and 1.0 or 0.0)
			r10 = fma((-1.0645161150769562), r12, 0.5)
			r16 = (r9 < 0.0)
			r9 = (r16 and 1.0 or 0.0)
			r16 = fma((-1.0645161150769562), r12, 0.5)
			r12 = fma((-0.30357143047208685), r13, 0.17000000178813934)
			r17 = (r4 + r7)
			r18 = (r11 > 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = fma((-0.30357143047208685), r13, 0.17000000178813934)
			r13 = (r11 < 0.0)
			r11 = (r13 and 1.0 or 0.0)
			r13 = (0.0 - r9)
			r9 = (r2 + r13)
			r13 = (r3 >= 0)
			r2 = (r13 and 1.0 or 0.0)
			r13 = (r7 + r5)
			r20 = (r3 >= 0.12999999523162842)
			r21 = (r20 and 1.0 or 0.0)
			r20 = fma(r17, 0.5, (-0.5))
			r17 = (0.0 - r11)
			r11 = (r19 + r17)
			r19 = (r4 + r5)
			r17 = fma(r2, (-0.80000001192092896), 0.80000001192092896)
			r22 = fma(r2, (-0.80000001192092896), 0.80000001192092896)
			r23 = fma(r13, 0.5, (-0.5))
			r13 = (0.0 - r21)
			r24 = fma(r2, r13, r2)
			r13 = (r20 * 0)
			r20 = fma(r19, 0.5, (-0.5))
			r19 = (r3 >= 0.43999999761581421)
			r2 = (r19 and 1.0 or 0.0)
			r19 = (r23 * 0)
			r23 = fma(r13, 2.0, 0)
			r13 = fma(r14, r24, r17)
			r17 = A.InitRotateAttr[1]
			r14 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r26 = (r3 >= 1)
			r3 = (r26 and 1.0 or 0.0)
			r26 = (r20 * 0)
			r20 = (0.0 - r2)
			r27 = fma(r21, r20, r21)
			r21 = fma(r15, r24, r22)
			r15 = (r11 * 0)
			r11 = fma(r19, 2.0, 0)
			r19 = fma(r26, 2.0, 0)
			r26 = (0.0 - r3)
			r22 = fma(r2, r26, r2)
			r2 = fma(r10, r27, r13)
			r10 = A.ScaleAttr[2]
			r13 = fma(r16, r27, r21)
			r21 = A.ScaleAttr[4]
			r16 = (r23 * r15)
			r27 = fma(r18, r22, r2)
			r18 = (r9 * 0)
			r9 = (r8 * 0)
			r8 = A.LocalVecAttr[1]
			r2 = A.LocalVecAttr[2]
			r26 = A.LocalVecAttr[3]
			r24 = fma(r12, r22, r13)
			r12 = (r7 + (-0.5))
			r7 = fma(r16, (-2.0), r23)
			r16 = (r1 + D[2][4])
			r23 = A.LocalPosAttr[1]
			r13 = A.LocalPosAttr[2]
			r22 = A.LocalPosAttr[3]
			r20 = (r11 * r18)
			r28 = (r15 * r17)
			r15 = (r18 * r14)
			r18 = (r19 * r9)
			r29 = (r9 * r25)
			r9 = (r16 * r16)
			r30 = fma(r20, (-2.0), r11)
			r11 = fma(r28, (-2.0), r17)
			r28 = fma(r15, (-2.0), r14)
			r15 = fma(r18, (-2.0), r19)
			r19 = fma(r29, (-2.0), r25)
			r29 = (r9 * 0)
			r9 = (r4 + (-0.5))
			r4 = (r5 + (-0.5))
			r5 = (r29 * 0.5)
			r25 = (r5 * 0)
			r5 = (r29 * 0.5)
			r18 = (r5 * (-1))
			r5 = (r29 * 0.5)
			r29 = (r5 * 0)
			r5 = fma(r16, r8, r25)
			r25 = fma(r3, 0, r27)
			r27 = fma(r16, r2, r18)
			r18 = fma(r9, 0, r11)
			r11 = fma(r12, 0, r28)
			r12 = fma(r4, 6.2831854820251465, r19)
			r19 = fma(r5, r21, r23)
			r5 = (r6 * r25)
			r25 = fma(r27, r21, r13)
			r13 = fma(r16, r26, r29)
			r16 = fma(r3, 0, r24)
			r3 = fma(r7, r1, r18)
			r18 = (r19 * D[4][1])
			r7 = fma(r30, r1, r11)
			K[18] = (r5 * D[3][2])
			r5 = fma(r15, r1, r12)
			r15 = (r19 * D[6][1])
			r12 = (r19 * D[5][1])
			r19 = fma(r13, r21, r22)
			r21 = fma(r25, D[4][2], r18)
			r18 = (r16 * r10)
			r16 = fma(r25, D[6][2], r15)
			r15 = fma(r25, D[5][2], r12)
			r12 = sin(r3)
			r25 = cos(r3)
			r3 = fma(r19, D[4][3], r21)
			r21 = cos(r7)
			r10 = sin(r7)
			r7 = cos(r5)
			r22 = sin(r5)
			K[13] = (r18 * D[3][3])
			r18 = fma(r19, D[6][3], r16)
			r16 = fma(r19, D[5][3], r15)
			K[11] = (r3 + D[4][4])
			K[9] = (r18 + D[6][4])
			K[12] = (r16 + D[5][4])
			r16 = (r25 * r10)
			r18 = (r12 * r10)
			r10 = (0.0 - W[17][1])
			r3 = (K[11] + r10)
			r10 = (r12 * r21)
			r19 = (r25 * r21)
			K[16] = (r7 * r12)
			K[17] = (r7 * r25)
			K[14] = (r7 * r21)
			K[15] = (0.0 - r22)
			r7 = (0.0 - W[17][2])
			r21 = (K[12] + r7)
			r7 = (r3 * r3)
			r3 = (0.0 - r16)
			K[10] = fma(r22, r10, r3)
			K[8] = fma(r22, r19, r18)
			r22 = (0.0 - W[17][3])
			r18 = (K[9] + r22)
			r22 = fma(r21, r21, r7)
			r7 = fma(r18, r18, r22)
			r22 = sqrt(r7)
			r7 = mx(r22, 15)
			K[7] = (r7 * 0.066666666666666666)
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
			r8 = (K[18] * r5)
			r5 = fma(0.5, 0, r9)
			r9 = (K[13] * r5)
			r5 = (r9 * K[15])
			r7 = (r9 * K[17])
			r6 = fma(r8, K[14], r5)
			r5 = (r9 * K[16])
			r9 = fma(r8, K[8], r7)
			r7 = (0.0 + r6)
			r6 = fma(r8, K[10], r5)
			r5 = (0.0 + r9)
			r9 = (r7 * W[12][1])
			r8 = (r7 * W[13][1])
			r10 = (0.0 + r6)
			r6 = (r7 * W[14][1])
			r7 = fma(r5, W[12][2], r9)
			r9 = fma(r5, W[13][2], r8)
			r8 = fma(r5, W[14][2], r6)
			r6 = fma(r10, W[12][3], r7)
			r7 = fma(r10, W[13][3], r9)
			r9 = fma(r10, W[14][3], r8)
			r8 = (r6 + W[12][4])
			r6 = (r7 + W[13][4])
			r7 = (r9 + W[14][4])
			r9 = fma(r8, K[7], K[11])
			r8 = fma(r6, K[7], K[12])
			r6 = fma(r7, K[7], K[9])
			r7 = (r9 * W[0][1])
			r10 = (r9 * W[1][1])
			r5 = (r9 * W[2][1])
			r11 = fma(r8, W[0][2], r7)
			r7 = fma(r8, W[1][2], r10)
			r10 = fma(r8, W[2][2], r5)
			r5 = fma(r6, W[0][3], r11)
			r11 = fma(r6, W[1][3], r7)
			r7 = fma(r6, W[2][3], r10)
			r10 = (r5 + W[0][4])
			r5 = (r9 * W[3][1])
			r12 = (r11 + W[1][4])
			r11 = (r7 + W[2][4])
			r7 = (r10 * W[6][1])
			r13 = (r10 * W[7][1])
			r10 = fma(r8, W[3][2], r5)
			r5 = (r11 + 0.10000000149011612)
			r11 = (r9 * W[9][1])
			r14 = fma(r12, W[6][2], r7)
			r7 = fma(r12, W[7][2], r13)
			r12 = fma(r6, W[3][3], r10)
			r10 = (r9 * W[11][1])
			r13 = (r9 * W[8][1])
			r9 = fma(r8, W[9][2], r11)
			r11 = fma(r5, W[7][3], r7)
			r7 = (r12 + W[3][4])
			r12 = fma(r8, W[11][2], r10)
			r10 = fma(r8, W[8][2], r13)
			r8 = fma(r5, W[6][3], r14)
			r14 = fma(r7, W[7][4], r11)
			r11 = fma(r6, W[11][3], r12)
			r12 = (1.0 / r14)
			r14 = fma(r7, W[6][4], r8)
			r8 = fma(r6, W[9][3], r9)
			r9 = fma(r6, W[8][3], r10)
			r10 = (r11 + W[11][4])
			r11 = (r14 * r12)
			r14 = (r8 + W[9][4])
			r8 = (r9 + W[8][4])
			r9 = (r10 * r11)
			r4 = r8
			r3 = r14
			r1 = r9
			r2 = r10
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

