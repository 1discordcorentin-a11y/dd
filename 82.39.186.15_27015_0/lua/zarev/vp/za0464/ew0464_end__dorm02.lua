-- oink.industries
-- lua source: lua/zarev/vp/za0464/ew0464_end__dorm02.lua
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
			r4 = (r5 + (-0.0))
			r5 = clamp(r4, 0.0, 1.0)
			r4 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = (r3 + 0)
			r2 = (r3 + (-0.34999999403953552))
			r6 = A.ScaleAttr[4]
			r7 = (r3 + (-0.44999998807907104))
			r8 = fma(r5, 0.57142837680115666, 1.2000000476837158)
			r9 = fma(r5, 0.57142837680115666, 1.2000000476837158)
			r10 = fma(r5, 0.57142837680115666, 1.2000000476837158)
			r5 = A.LocalPosAttr[1]
			r11 = A.LocalPosAttr[2]
			r12 = A.LocalPosAttr[3]
			r13 = fma((-6.4000002384185937), r2, 1.3999999761581421)
			r14 = fma((-6.4000002384185937), r2, 1.3999999761581421)
			r15 = fma((-6.4000002384185937), r2, 1.3999999761581421)
			r2 = A.LocalVecAttr[1]
			r16 = A.LocalVecAttr[2]
			r17 = A.LocalVecAttr[3]
			r18 = (r1 + D[2][4])
			r1 = fma((-2.1304345178243791), r7, 0.75999999046325684)
			r19 = fma((-2.1304345178243791), r7, 0.75999999046325684)
			r20 = fma((-2.1304345178243791), r7, 0.75999999046325684)
			r7 = (r3 >= 0)
			r21 = (r7 and 1.0 or 0.0)
			r7 = (r3 >= 0.34999999403953552)
			r22 = (r7 and 1.0 or 0.0)
			r7 = (r3 + (-0.68000000715255737))
			r23 = (r18 * r18)
			r24 = fma(r21, (-1.2000000476837158), 1.2000000476837158)
			r25 = fma(r21, (-1.2000000476837158), 1.2000000476837158)
			r26 = (0.0 - r22)
			r27 = fma(r21, r26, r21)
			r26 = fma(r21, (-1.2000000476837158), 1.2000000476837158)
			r21 = fma(r7, (-0.84375005238689604), 0.27000001072883606)
			r28 = (r23 * 0)
			r23 = (r3 >= 0.44999998807907104)
			r29 = (r23 and 1.0 or 0.0)
			r23 = fma(r7, (-0.84375005238689604), 0.27000001072883606)
			r30 = fma(r7, (-0.84375005238689604), 0.27000001072883606)
			r7 = fma(r8, r27, r24)
			r8 = fma(r9, r27, r25)
			r9 = fma(r10, r27, r26)
			r27 = (r3 >= 0.68000000715255737)
			r26 = (r27 and 1.0 or 0.0)
			r27 = (0.0 - r29)
			r10 = fma(r22, r27, r22)
			r27 = (r28 * 0.5)
			r22 = (r27 * 0)
			r27 = (r28 * 0.5)
			r25 = (r27 * (-1))
			r27 = (r28 * 0.5)
			r28 = (r27 * 0)
			r27 = fma(r18, r2, r22)
			r22 = fma(r13, r10, r7)
			r13 = (0.0 - r26)
			r7 = fma(r29, r13, r29)
			r29 = fma(r18, r16, r25)
			r16 = fma(r15, r10, r9)
			r9 = (r3 >= 1)
			r3 = (r9 and 1.0 or 0.0)
			r9 = fma(r27, r6, r5)
			r27 = fma(r18, r17, r28)
			r28 = A.ScaleAttr[2]
			r18 = fma(r20, r7, r22)
			r20 = fma(r29, r6, r11)
			r11 = (r9 * D[4][1])
			r29 = (0.0 - r3)
			r22 = fma(r26, r29, r26)
			r26 = fma(r14, r10, r8)
			r8 = fma(r27, r6, r12)
			r12 = (r9 * D[5][1])
			r6 = (r9 * D[6][1])
			r9 = fma(r20, D[4][2], r11)
			r11 = fma(r23, r22, r18)
			r23 = A.ScaleAttr[3]
			r18 = fma(r1, r7, r26)
			r26 = fma(r19, r7, r16)
			r19 = fma(r20, D[5][2], r12)
			r12 = fma(r20, D[6][2], r6)
			r20 = fma(r8, D[4][3], r9)
			r9 = fma(r3, 0, r11)
			r11 = fma(r21, r22, r18)
			r21 = fma(r30, r22, r26)
			r30 = fma(r8, D[5][3], r19)
			K[8] = (r20 + D[4][4])
			r20 = (r4 * r9)
			r9 = fma(r3, 0, r11)
			r11 = fma(r8, D[6][3], r12)
			K[11] = (r30 + D[5][4])
			r30 = fma(r3, 0, r21)
			r21 = (K[8] * W[11][1])
			r3 = (K[8] * W[10][1])
			r12 = (r9 * r28)
			K[12] = (r20 * D[3][2])
			K[10] = (r11 + D[6][4])
			r11 = fma(K[11], W[11][2], r21)
			r21 = fma(K[11], W[10][2], r3)
			r3 = (r30 * r23)
			K[9] = (r12 * D[3][3])
			r12 = fma(K[10], W[11][3], r11)
			r11 = fma(K[10], W[10][3], r21)
			K[14] = (r3 * D[3][4])
			r3 = (r12 + W[11][4])
			r12 = (r11 + W[10][4])
			r11 = fma(0.0, r12, r3)
			r21 = (1.0 / r11)
			r11 = fma(0.0, r3, r12)
			r12 = (r11 * r21)
			r21 = (0.0 - W[18][2])
			r11 = fma(r12, W[18][4], r21)
			r12 = (1.0 / r11)
			r11 = (0.0 - W[18][3])
			r21 = fma(r12, r11, (-2))
			r12 = (r21 * 0.125)
			r21 = clamp(r12, 0.0, 1.0)
			K[7] = (r21 <= 0.0)
			if (not K[7]) then
			else
				K[13] = (W[18][2] * 5.0)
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
			r6 = (K[12] * r8)
			r8 = (K[9] * r5)
			r5 = (r6 * W[12][1])
			r9 = (r6 * W[14][1])
			r10 = (K[14] * r7)
			r7 = (r6 * W[13][1])
			r6 = fma(r8, W[12][2], r5)
			r5 = fma(r8, W[14][2], r9)
			r9 = fma(r8, W[13][2], r7)
			r7 = fma(r10, W[12][3], r6)
			r6 = fma(r10, W[13][3], r9)
			r9 = (r7 + W[12][4])
			r7 = fma(r10, W[14][3], r5)
			r10 = (r9 + K[8])
			r9 = (r6 + W[13][4])
			r6 = (r7 + W[14][4])
			r7 = (r10 * W[10][1])
			r5 = (r9 + K[11])
			r9 = (r10 * W[9][1])
			r8 = (r10 * W[8][1])
			r11 = (r10 * W[11][1])
			r10 = (r6 + K[10])
			r6 = fma(r5, W[10][2], r7)
			r7 = fma(r5, W[9][2], r9)
			r9 = fma(r5, W[8][2], r8)
			r8 = fma(r5, W[11][2], r11)
			r5 = fma(r10, W[10][3], r6)
			r6 = fma(r10, W[9][3], r7)
			r7 = fma(r10, W[8][3], r9)
			r9 = fma(r10, W[11][3], r8)
			r10 = (r6 + W[9][4])
			r6 = (r7 + W[8][4])
			r7 = (r9 + W[11][4])
			r9 = (r5 + W[10][4])
			r2 = r6
			r4 = r10
			r1 = r9
			r3 = r7
			if (not K[7]) then
			else
				r1 = K[13]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

