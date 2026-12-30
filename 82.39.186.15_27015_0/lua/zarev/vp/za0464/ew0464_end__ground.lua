-- oink.industries
-- lua source: lua/zarev/vp/za0464/ew0464_end__ground.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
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
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[4] = (r1 >= r3)
		K[5] = (not K[4])
		if K[4] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[4] then
			r4 = (r2 * 5.0)
			K[26] = f2i(r4)
		else
			K[26] = 0
		end
		if (not K[5]) then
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
			r5 = A.ScaleAttr[1]
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = sqrt(r10)
			r12 = (r7 > 0.0)
			r7 = (r9 > 0.0)
			r9 = (r11 > 0.0)
			r11 = r5
			if r12 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = (r8 + r5)
			r5 = r2
			if r7 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r12) then
				r5 = 0
			end
			K[24] = r5
			if (not r12) then
				r11 = 0
			end
			K[14] = r11
			if r9 then
				r11 = rsq(r10)
				r10 = r11
			else
				r10 = 0
			end
			r11 = r10
			if r12 then
				r10 = (r5 * D[8][1])
				K[14] = r10
			end
			if r12 then
				r10 = (r5 * D[9][1])
				K[11] = r10
			else
				K[11] = 0
			end
			if r7 then
				r10 = (r6 * D[8][2])
				r8 = r10
			else
				r8 = 0
			end
			K[15] = r8
			if r7 then
				r8 = (r6 * D[9][2])
				r10 = r8
			else
				r10 = 0
			end
			K[12] = r10
			if r12 then
				r12 = (r5 * D[10][1])
				K[24] = r12
			end
			if r7 then
				r12 = (r6 * D[10][2])
				r2 = r12
			end
			K[22] = r2
			if (not r7) then
				K[22] = 0
			end
			if (not r7) then
				K[12] = 0
			end
			if (not r7) then
				K[15] = 0
			end
			if (not r9) then
				r11 = 0
			end
			K[20] = r11
			if r9 then
				r7 = (r11 * D[8][3])
				K[23] = r7
			else
				K[23] = 0
			end
			if r9 then
				r7 = (r11 * D[9][3])
				K[17] = r7
			else
				K[17] = 0
			end
			if r9 then
				r9 = (r11 * D[10][3])
				K[20] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r7 = (r4 + r11)
			r2 = (r4 + r9)
			r12 = fma(r7, 0.5, (-0.5))
			r7 = fma(r2, 0.5, (-0.5))
			r2 = (r9 + r11)
			r6 = (r3 + (-0.34999999403953552))
			r5 = fma(r2, 0.5, (-0.5))
			r2 = (r12 * 0)
			r12 = (r4 * 2.0)
			r10 = floor(r12)
			r12 = (r10 < 0.0)
			r8 = (r12 and 1.0 or 0.0)
			r12 = (r10 > 0.0)
			r10 = (r12 and 1.0 or 0.0)
			r12 = (0.0 - r8)
			r8 = (r12 + r10)
			r12 = fma((-6.4000002384185937), r6, 1.3999999761581421)
			r10 = fma((-6.4000002384185937), r6, 1.3999999761581421)
			r14 = fma((-6.4000002384185937), r6, 1.3999999761581421)
			r6 = (r11 * 2.0)
			r15 = floor(r6)
			r6 = (r9 * 2.0)
			r16 = floor(r6)
			r6 = (r3 + 0)
			r17 = fma(r6, 0.57142837680115666, 1.2000000476837158)
			r18 = fma(r6, 0.57142837680115666, 1.2000000476837158)
			r19 = fma(r6, 0.57142837680115666, 1.2000000476837158)
			r6 = (r3 + (-0.68000000715255737))
			r20 = (r16 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = (r3 + (-0.44999998807907104))
			r22 = (r16 > 0.0)
			r16 = (r22 and 1.0 or 0.0)
			r22 = fma((-0.84375005238689604), r6, 0.27000001072883606)
			r23 = fma((-0.84375005238689604), r6, 0.27000001072883606)
			r24 = fma((-0.84375005238689604), r6, 0.27000001072883606)
			r6 = fma((-2.1304345178243791), r20, 0.75999999046325684)
			r25 = fma((-2.1304345178243791), r20, 0.75999999046325684)
			r26 = fma((-2.1304345178243791), r20, 0.75999999046325684)
			r20 = (0.0 - r21)
			r21 = (r20 + r16)
			r20 = (r15 < 0.0)
			r16 = (r20 and 1.0 or 0.0)
			r20 = (r7 * 0)
			r7 = (r15 > 0.0)
			r15 = (r7 and 1.0 or 0.0)
			r7 = (r5 * 0)
			r5 = (0.0 - r16)
			r16 = (r5 + r15)
			r15 = fma(r7, 2.0, 0)
			r7 = fma(r2, 2.0, 0)
			r2 = (r3 >= 0.34999999403953552)
			r5 = (r2 and 1.0 or 0.0)
			r2 = fma(r20, 2.0, 0)
			r20 = (r3 >= 0)
			r27 = (r20 and 1.0 or 0.0)
			r20 = (r21 * 0)
			r21 = (r3 >= 0.68000000715255737)
			r28 = (r21 and 1.0 or 0.0)
			r21 = fma(r27, (-1.2000000476837158), 1.2000000476837158)
			r29 = fma(r27, (-1.2000000476837158), 1.2000000476837158)
			r30 = fma(r27, (-1.2000000476837158), 1.2000000476837158)
			r31 = (0.0 - r5)
			r32 = fma(r27, r31, r27)
			r27 = fma(r17, r32, r21)
			r17 = fma(r18, r32, r29)
			r18 = (r3 >= 0.44999998807907104)
			r29 = (r18 and 1.0 or 0.0)
			r18 = fma(r19, r32, r30)
			r30 = (r16 * 0)
			r16 = (0.0 - r29)
			r19 = fma(r5, r16, r5)
			r16 = (r8 * 0)
			r8 = fma(r12, r19, r27)
			r27 = fma(r10, r19, r17)
			r17 = fma(r14, r19, r18)
			r19 = A.InitRotateAttr[1]
			r14 = A.InitRotateAttr[2]
			r18 = A.InitRotateAttr[3]
			r10 = (0.0 - r28)
			r12 = fma(r29, r10, r29)
			r29 = (r2 * r20)
			r10 = fma(r6, r12, r8)
			r6 = fma(r25, r12, r27)
			r27 = fma(r26, r12, r17)
			r17 = (r7 * r16)
			r12 = fma(r29, (-2.0), r2)
			r2 = fma(r17, (-2.0), r7)
			r7 = (r15 * r30)
			r17 = (r20 * r19)
			r20 = (r30 * r14)
			r30 = (r16 * r18)
			r16 = fma(r7, (-2.0), r15)
			r15 = (r1 + D[2][4])
			r7 = fma(r17, (-2.0), r19)
			r17 = fma(r20, (-2.0), r14)
			r20 = fma(r30, (-2.0), r18)
			r18 = A.LocalVecAttr[1]
			r30 = A.LocalVecAttr[2]
			r14 = A.LocalVecAttr[3]
			r19 = (r15 * r15)
			r29 = (r3 >= 1)
			r3 = (r29 and 1.0 or 0.0)
			r29 = (0.0 - r3)
			r26 = fma(r28, r29, r28)
			r29 = (r19 * 0)
			r19 = fma(r22, r26, r10)
			r10 = fma(r24, r26, r27)
			r27 = (r29 * 0.5)
			r24 = (r27 * (-1))
			r27 = (r29 * 0.5)
			r22 = (r27 * 0)
			r27 = fma(r23, r26, r6)
			r6 = (r11 + (-0.5))
			r11 = (r29 * 0.5)
			r29 = (r11 * 0)
			r11 = A.ScaleAttr[4]
			r26 = fma(r6, 0, r20)
			r20 = A.LocalPosAttr[1]
			r6 = A.LocalPosAttr[2]
			r23 = A.LocalPosAttr[3]
			r28 = (r9 + (-0.5))
			r9 = (r4 + (-0.5))
			r4 = fma(r28, 6.2831854820251465, r17)
			r17 = A.ScaleAttr[2]
			r28 = A.ScaleAttr[3]
			r25 = fma(r15, r18, r29)
			r29 = fma(r15, r30, r24)
			r24 = fma(r9, 0, r7)
			r9 = fma(r16, r1, r4)
			r16 = fma(r3, 0, r19)
			r19 = fma(r15, r14, r22)
			r22 = fma(r29, r11, r6)
			r6 = fma(r3, 0, r27)
			r27 = fma(r3, 0, r10)
			r10 = fma(r2, r1, r26)
			r26 = fma(r12, r1, r24)
			r12 = fma(r25, r11, r20)
			r25 = (r13 * r16)
			r13 = fma(r19, r11, r23)
			r19 = (r6 * r17)
			r6 = (r27 * r28)
			r27 = (r12 * D[6][1])
			r28 = cos(r26)
			r17 = (r12 * D[4][1])
			K[9] = sin(r26)
			r26 = (r12 * D[5][1])
			K[8] = (r19 * D[3][3])
			r19 = cos(r10)
			r12 = fma(r22, D[6][2], r27)
			r27 = fma(r22, D[4][2], r17)
			r17 = fma(r22, D[5][2], r26)
			r26 = sin(r10)
			K[6] = (r25 * D[3][2])
			r25 = sin(r9)
			r10 = cos(r9)
			K[7] = (r6 * D[3][4])
			r6 = (r26 * r25)
			r9 = (r19 * r25)
			K[30] = (r28 * r25)
			r25 = (r10 * r26)
			K[19] = (r28 * r26)
			r26 = (r19 * r10)
			K[13] = (r28 * r10)
			K[10] = (r28 * r19)
			r28 = fma(r13, D[6][3], r12)
			r12 = fma(r13, D[4][3], r27)
			r27 = fma(r13, D[5][3], r17)
			K[25] = fma(K[9], r26, r6)
			K[29] = fma(K[9], r6, r26)
			r26 = (0.0 - r25)
			K[28] = fma(K[9], r9, r26)
			r26 = (0.0 - r9)
			K[27] = fma(K[9], r25, r26)
			K[21] = (r28 + D[6][4])
			K[18] = (r12 + D[4][4])
			K[16] = (r27 + D[5][4])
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
		if K[4] then
			r1 = i2f(K[26])
		end
		if (not K[5]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[6] * r8)
			r8 = (K[8] * r5)
			r5 = (K[7] * r7)
			r7 = (K[10] * r8)
			r9 = fma(K[19], r6, r7)
			r7 = (K[28] * r8)
			r10 = (K[25] * r8)
			r11 = (0.0 * r8)
			r8 = fma(K[29], r6, r7)
			r7 = fma(K[27], r6, r10)
			r10 = fma(0.0, r6, r11)
			r11 = (0.0 - r5)
			r6 = fma(K[9], r11, r9)
			r9 = fma(0.0, r5, r10)
			r10 = fma(K[30], r5, r8)
			r8 = fma(K[13], r5, r7)
			r7 = (0.0 + r10)
			r10 = (r7 * K[24])
			r5 = (0.0 + r6)
			r6 = (r7 * K[11])
			r11 = (r7 * K[14])
			r7 = fma(r5, K[22], r10)
			r10 = fma(r5, K[12], r6)
			r6 = (0.0 + r8)
			r8 = fma(r5, K[15], r11)
			r11 = fma(r6, K[23], r8)
			r8 = fma(r6, K[17], r10)
			r10 = fma(r6, K[20], r7)
			r7 = (r9 + 1.0)
			r9 = fma(K[18], r7, r11)
			r11 = fma(K[21], r7, r10)
			r10 = fma(K[16], r7, r8)
			r7 = (r9 * W[9][1])
			r8 = (r9 * W[11][1])
			r6 = (r9 * W[10][1])
			r5 = (r9 * W[8][1])
			r9 = fma(r10, W[9][2], r7)
			r7 = fma(r10, W[11][2], r8)
			r8 = fma(r10, W[10][2], r6)
			r6 = fma(r10, W[8][2], r5)
			r10 = fma(r11, W[9][3], r9)
			r9 = fma(r11, W[11][3], r7)
			r7 = fma(r11, W[10][3], r8)
			r8 = fma(r11, W[8][3], r6)
			r6 = (r10 + W[9][4])
			r10 = (r9 + W[11][4])
			r9 = (r7 + W[10][4])
			r7 = (r8 + W[8][4])
			r2 = r7
			r4 = r6
			r1 = r9
			r3 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

