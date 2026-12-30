-- oink.industries
-- lua source: lua/zarev/vp/za0464/ew0464_end__dorm01.lua
local H = ...
local clamp = H.clamp
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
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
			r4 = A.RandomAttr[1]
			r7 = fma(D[9][3], D[9][3], r6)
			r6 = fma(D[8][3], D[8][3], r5)
			r5 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r6)
			r9 = sqrt(r8)
			r10 = (r5 > 0.0)
			r5 = (r2 > 0.0)
			r2 = A.ScaleAttr[1]
			r11 = (r9 > 0.0)
			r12 = mn(0.0, r4)
			r4 = r9
			r9 = r2
			if r10 then
				r13 = rsq(r7)
				r7 = r13
			else
				r7 = 0
			end
			r13 = r7
			if (not r10) then
				r13 = 0
			end
			K[11] = r13
			if r5 then
				r7 = rsq(r6)
				r6 = r7
			else
				r6 = 0
			end
			r7 = r6
			if (not r5) then
				r7 = 0
			end
			K[18] = r7
			if r11 then
				r6 = rsq(r8)
				r8 = r6
			else
				r8 = 0
			end
			r6 = r8
			r8 = (r12 + (-0.0))
			r12 = clamp(r8, 0.0, 1.0)
			if (not r5) then
				r4 = 0
			end
			K[22] = r4
			if (not r11) then
				r6 = 0
			end
			r4 = r6
			r8 = (r12 + r2)
			if r10 then
				r12 = (r13 * D[8][2])
				r9 = r12
			end
			K[17] = r9
			if r5 then
				r9 = (r7 * D[8][1])
				K[22] = r9
			end
			if r5 then
				r9 = (r7 * D[9][1])
				K[16] = r9
			else
				K[16] = 0
			end
			if r10 then
				r9 = (r13 * D[9][2])
				K[7] = r9
			else
				K[7] = 0
			end
			if r11 then
				r9 = (r6 * D[8][3])
				r12 = r9
			else
				r12 = 0
			end
			if r11 then
				r9 = (r6 * D[9][3])
				r2 = r9
			else
				r2 = 0
			end
			if r5 then
				r5 = (r7 * D[10][1])
				K[18] = r5
			end
			if r10 then
				r5 = (r13 * D[10][2])
				K[11] = r5
			end
			if r11 then
				r11 = (r6 * D[10][3])
				r4 = r11
			end
			if (not r10) then
				K[17] = 0
			end
			r10 = (1.0 / r3)
			r3 = (r1 * r10)
			r10 = A.ScaleAttr[4]
			r11 = (r1 + D[2][4])
			r1 = A.LocalVecAttr[1]
			r6 = A.LocalVecAttr[2]
			r5 = A.LocalVecAttr[3]
			r13 = A.LocalPosAttr[1]
			r7 = A.LocalPosAttr[2]
			r9 = A.LocalPosAttr[3]
			r14 = (r11 * r11)
			r15 = (r3 + (-0.34999999403953552))
			r16 = (r3 + 0)
			r17 = (r14 * 0)
			r14 = fma((-6.4000002384185937), r15, 1.3999999761581421)
			r18 = fma((-6.4000002384185937), r15, 1.3999999761581421)
			r19 = fma((-6.4000002384185937), r15, 1.3999999761581421)
			r15 = (r17 * 0.5)
			r20 = (r15 * (-1))
			r15 = (r17 * 0.5)
			r21 = (r15 * 0)
			r15 = fma(r16, 0.57142837680115666, 1.2000000476837158)
			r22 = fma(r16, 0.57142837680115666, 1.2000000476837158)
			r23 = fma(r16, 0.57142837680115666, 1.2000000476837158)
			r16 = (r3 + (-0.44999998807907104))
			r24 = (r17 * 0.5)
			r17 = (r24 * 0)
			r24 = fma(r11, r1, r17)
			r1 = fma(r11, r6, r20)
			r20 = fma(r11, r5, r21)
			r5 = fma(r16, (-2.1304345178243791), 0.75999999046325684)
			r11 = fma(r16, (-2.1304345178243791), 0.75999999046325684)
			r21 = fma(r16, (-2.1304345178243791), 0.75999999046325684)
			r16 = fma(r24, r10, r13)
			r24 = (r3 >= 0)
			r13 = (r24 and 1.0 or 0.0)
			r24 = (r3 >= 0.34999999403953552)
			r6 = (r24 and 1.0 or 0.0)
			r24 = fma(r1, r10, r7)
			r1 = (r16 * D[4][1])
			r7 = fma(r20, r10, r9)
			r20 = fma(r13, (-1.2000000476837158), 1.2000000476837158)
			r9 = fma(r13, (-1.2000000476837158), 1.2000000476837158)
			r10 = fma(r13, (-1.2000000476837158), 1.2000000476837158)
			r17 = (0.0 - r6)
			r25 = fma(r13, r17, r13)
			r17 = (r16 * D[5][1])
			r13 = fma(r24, D[4][2], r1)
			r1 = (r3 >= 0.44999998807907104)
			r26 = (r1 and 1.0 or 0.0)
			r1 = (r3 + (-0.68000000715255737))
			r27 = fma(r15, r25, r10)
			r10 = (r16 * D[6][1])
			r16 = fma(r24, D[5][2], r17)
			r17 = fma(r7, D[4][3], r13)
			r13 = (0.0 - r26)
			r15 = fma(r6, r13, r6)
			r6 = fma(r23, r25, r9)
			r9 = fma(r22, r25, r20)
			r22 = fma(r24, D[6][2], r10)
			r24 = fma(r7, D[5][3], r16)
			K[8] = (r17 + D[4][4])
			r17 = fma(r14, r15, r27)
			r27 = (r3 >= 0.68000000715255737)
			r14 = (r27 and 1.0 or 0.0)
			r27 = fma(r18, r15, r9)
			r18 = fma(r7, D[6][3], r22)
			r7 = A.ScaleAttr[3]
			K[12] = (r24 + D[5][4])
			r24 = (K[8] * W[10][1])
			r22 = (K[8] * W[11][1])
			r9 = fma(r19, r15, r6)
			r19 = (0.0 - r14)
			r15 = fma(r26, r19, r26)
			r19 = (r3 >= 1)
			r3 = (r19 and 1.0 or 0.0)
			K[14] = (r18 + D[6][4])
			r18 = fma(K[12], W[10][2], r24)
			r24 = fma(K[12], W[11][2], r22)
			r22 = fma(r1, (-0.84375005238689604), 0.27000001072883606)
			r19 = fma(r5, r15, r17)
			r5 = (0.0 - r3)
			r17 = fma(r14, r5, r14)
			r5 = fma(r21, r15, r9)
			r9 = fma(K[14], W[10][3], r18)
			r18 = fma(K[14], W[11][3], r24)
			r24 = fma(r11, r15, r27)
			r15 = A.ScaleAttr[2]
			r27 = fma(r22, r17, r19)
			r22 = fma(r1, (-0.84375005238689604), 0.27000001072883606)
			r19 = (r9 + W[10][4])
			r9 = (r18 + W[11][4])
			r18 = fma(r1, (-0.84375005238689604), 0.27000001072883606)
			r1 = fma(r3, 0, r27)
			r27 = fma(r22, r17, r5)
			r5 = fma(0.0, r19, r9)
			r22 = fma(r18, r17, r24)
			r17 = (1.0 / r5)
			r5 = (r8 * r1)
			r8 = fma(r3, 0, r27)
			r27 = fma(0.0, r9, r19)
			r9 = fma(r3, 0, r22)
			K[13] = (r5 * D[3][2])
			r5 = (r8 * r7)
			r8 = (r9 * r15)
			r15 = (r27 * r17)
			K[9] = (r5 * D[3][4])
			K[10] = (r8 * D[3][3])
			r8 = (0.0 - W[18][2])
			r5 = fma(r15, W[18][4], r8)
			r8 = (1.0 / r5)
			r5 = (0.0 - W[18][3])
			r15 = fma(r8, r5, (-1.5))
			K[15] = (0.0 - r12)
			K[19] = (0.0 - r4)
			K[21] = (0.0 - r2)
			r2 = (r15 * 0.66666666666666663)
			r15 = clamp(r2, 0.0, 1.0)
			K[23] = (r15 <= 0.0)
			if (not K[23]) then
			else
				K[20] = (W[18][2] * 5.0)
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
			r6 = (K[13] * r8)
			r8 = (K[9] * r7)
			r7 = (r6 * K[22])
			r9 = (r6 * K[18])
			r10 = (r6 * K[16])
			r6 = (K[10] * r5)
			r5 = fma(r8, K[17], r7)
			r7 = fma(r8, K[11], r9)
			r9 = fma(r8, K[7], r10)
			r10 = fma(r6, K[15], r5)
			r5 = fma(r6, K[19], r7)
			r7 = fma(r6, K[21], r9)
			r9 = (K[8] + r10)
			r10 = (K[12] + r7)
			r7 = (r9 * W[10][1])
			r6 = (r9 * W[11][1])
			r8 = (r9 * W[9][1])
			r11 = (r9 * W[8][1])
			r9 = (K[14] + r5)
			r5 = fma(r10, W[11][2], r6)
			r6 = fma(r10, W[10][2], r7)
			r7 = fma(r10, W[9][2], r8)
			r8 = fma(r10, W[8][2], r11)
			r10 = fma(r9, W[10][3], r6)
			r6 = fma(r9, W[11][3], r5)
			r5 = fma(r9, W[9][3], r7)
			r7 = fma(r9, W[8][3], r8)
			r9 = (r10 + W[10][4])
			r10 = (r6 + W[11][4])
			r6 = (r5 + W[9][4])
			r5 = (r7 + W[8][4])
			r2 = r5
			r4 = r6
			r1 = r9
			r3 = r10
			if (not K[23]) then
			else
				r1 = K[20]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

