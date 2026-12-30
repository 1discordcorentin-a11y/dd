-- oink.industries
-- lua source: lua/zarev/vp/za0464/ew0464_end__dorm_dist.lua
local H = ...
local clamp = H.clamp
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25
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
			r4 = (r5 + (-0.0))
			r5 = clamp(r4, 0.0, 1.0)
			r4 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.ScaleAttr[3]
			r2 = A.ScaleAttr[4]
			r6 = A.ScaleAttr[2]
			r7 = (r3 + 0)
			r8 = (r3 >= 0)
			r9 = (r8 and 1.0 or 0.0)
			r8 = (r3 >= 0.34999999403953552)
			r10 = (r8 and 1.0 or 0.0)
			r8 = fma(r7, 0.57142837680115666, 1.2000000476837158)
			r11 = fma(r7, 0.57142837680115666, 1.2000000476837158)
			r12 = fma(r7, 0.57142837680115666, 1.2000000476837158)
			r7 = (r3 + (-0.34999999403953552))
			r13 = fma(r9, (-1.2000000476837158), 1.2000000476837158)
			r14 = fma(r9, (-1.2000000476837158), 1.2000000476837158)
			r15 = fma(r9, (-1.2000000476837158), 1.2000000476837158)
			r16 = (0.0 - r10)
			r17 = fma(r9, r16, r9)
			r9 = (r3 + (-0.44999998807907104))
			r16 = fma((-6.4000002384185937), r7, 1.3999999761581421)
			r18 = fma((-6.4000002384185937), r7, 1.3999999761581421)
			r19 = (r3 >= 0.44999998807907104)
			r20 = (r19 and 1.0 or 0.0)
			r19 = fma((-6.4000002384185937), r7, 1.3999999761581421)
			r7 = fma(r8, r17, r13)
			r8 = fma(r11, r17, r14)
			r11 = fma(r12, r17, r15)
			r17 = A.LocalVecAttr[1]
			r15 = A.LocalVecAttr[2]
			r12 = A.LocalVecAttr[3]
			r14 = (0.0 - r20)
			r13 = fma(r10, r14, r10)
			r10 = (r3 + (-0.68000000715255737))
			r14 = (r3 >= 0.68000000715255737)
			r21 = (r14 and 1.0 or 0.0)
			r14 = fma((-2.1304345178243791), r9, 0.75999999046325684)
			r22 = fma((-2.1304345178243791), r9, 0.75999999046325684)
			r23 = fma(r18, r13, r8)
			r18 = fma(r16, r13, r7)
			r16 = A.LocalPosAttr[1]
			r7 = A.LocalPosAttr[2]
			r8 = A.LocalPosAttr[3]
			r24 = (r3 >= 1)
			r3 = (r24 and 1.0 or 0.0)
			r24 = (r1 + D[2][4])
			r1 = (0.0 - r21)
			r25 = fma(r20, r1, r20)
			r1 = fma(r19, r13, r11)
			r11 = fma((-2.1304345178243791), r9, 0.75999999046325684)
			r9 = fma(r10, (-0.84375005238689604), 0.27000001072883606)
			r19 = fma(r10, (-0.84375005238689604), 0.27000001072883606)
			r13 = (r24 * r24)
			r20 = fma(r10, (-0.84375005238689604), 0.27000001072883606)
			r10 = fma(r14, r25, r18)
			r18 = (0.0 - r3)
			r14 = fma(r21, r18, r21)
			r21 = fma(r22, r25, r1)
			r22 = fma(r11, r25, r23)
			r25 = (r13 * 0)
			r13 = fma(r9, r14, r10)
			r10 = fma(r20, r14, r21)
			r20 = fma(r19, r14, r22)
			r19 = (r25 * 0.5)
			r14 = (r19 * 0)
			r19 = (r25 * 0.5)
			r22 = (r19 * (-1))
			r19 = (r25 * 0.5)
			r25 = (r19 * 0)
			r19 = fma(r24, r17, r14)
			r17 = fma(r3, 0, r13)
			r13 = fma(r24, r15, r22)
			r15 = fma(r3, 0, r20)
			r20 = fma(r3, 0, r10)
			r3 = fma(r19, r2, r16)
			r19 = fma(r24, r12, r25)
			r25 = (r4 * r17)
			r17 = fma(r13, r2, r7)
			r13 = (r15 * r6)
			r6 = (r3 * D[4][1])
			r15 = fma(r19, r2, r8)
			K[10] = (r25 * D[3][2])
			r25 = (r20 * r5)
			K[14] = (r13 * D[3][3])
			r13 = (r3 * D[5][1])
			r20 = fma(r17, D[4][2], r6)
			r6 = (r3 * D[6][1])
			K[12] = (r25 * D[3][4])
			r25 = fma(r17, D[5][2], r13)
			r13 = fma(r15, D[4][3], r20)
			r20 = fma(r17, D[6][2], r6)
			r17 = fma(r15, D[5][3], r25)
			K[9] = (r13 + D[4][4])
			r13 = fma(r15, D[6][3], r20)
			K[11] = (r17 + D[5][4])
			r17 = (K[9] * W[11][1])
			r20 = (K[9] * W[10][1])
			K[13] = (r13 + D[6][4])
			r13 = fma(K[11], W[11][2], r17)
			r17 = fma(K[11], W[10][2], r20)
			r20 = fma(K[13], W[11][3], r13)
			r13 = fma(K[13], W[10][3], r17)
			r17 = (r20 + W[11][4])
			r20 = (r13 + W[10][4])
			r13 = fma(0.0, r20, r17)
			r15 = fma(0.0, r17, r20)
			r17 = (1.0 / r13)
			r13 = (r15 * r17)
			r15 = (0.0 - W[18][2])
			r17 = fma(r13, W[18][4], r15)
			r13 = (1.0 / r17)
			r17 = (0.0 - W[18][3])
			r15 = fma(r13, r17, (-2))
			r13 = (r15 * 1)
			r15 = clamp(r13, 0.0, 1.0)
			K[8] = (r15 <= 0.0)
			if (not K[8]) then
			else
				K[7] = (W[18][2] * 5.0)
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
			r6 = (K[10] * r8)
			r8 = (K[14] * r5)
			r5 = (r6 * W[12][1])
			r9 = (r6 * W[14][1])
			r10 = (r6 * W[13][1])
			r6 = (K[12] * r7)
			r7 = fma(r8, W[12][2], r5)
			r5 = fma(r8, W[14][2], r9)
			r9 = fma(r8, W[13][2], r10)
			r10 = fma(r6, W[12][3], r7)
			r7 = fma(r6, W[14][3], r5)
			r5 = fma(r6, W[13][3], r9)
			r6 = (r10 + W[12][4])
			r10 = (r7 + W[14][4])
			r7 = (r5 + W[13][4])
			r5 = (r6 + K[9])
			r6 = (r10 + K[13])
			r10 = (r7 + K[11])
			r7 = (r5 * W[9][1])
			r9 = (r5 * W[8][1])
			r8 = fma(r10, W[9][2], r7)
			r7 = (r5 * W[10][1])
			r11 = fma(r10, W[8][2], r9)
			r9 = fma(r6, W[9][3], r8)
			r8 = (r5 * W[11][1])
			r5 = fma(r10, W[10][2], r7)
			r7 = fma(r6, W[8][3], r11)
			r11 = (r9 + W[9][4])
			r9 = fma(r10, W[11][2], r8)
			r8 = fma(r6, W[10][3], r5)
			r5 = (r7 + W[8][4])
			r7 = fma(r6, W[11][3], r9)
			r9 = (r8 + W[10][4])
			r8 = (r7 + W[11][4])
			r2 = r5
			r4 = r11
			r1 = r9
			r3 = r8
			if (not K[8]) then
			else
				r1 = K[7]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

