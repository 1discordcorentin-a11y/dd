-- oink.industries
-- lua source: lua/zarev/vp/za0225/ew0225_bullet__usu.lua
local H = ...
local band = H.band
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
		K[5] = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r1 = trunc(r3)
		r3 = toint(r1)
		K[6] = (K[5] >= r3)
		K[7] = (not K[6])
		if K[6] then
			r1 = W[18][2]
		else
			r1 = 0
		end
		if K[6] then
			r2 = (r1 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[7]) then
		else
			r2 = A.RandomAttr[1]
			r1 = A.ScaleAttr[1]
			r4 = mn(0.0, r2)
			r5 = (r4 + (-0.0))
			r4 = clamp(r5, 0.0, 1.0)
			r5 = (r4 + r1)
			r4 = (1.0 / r3)
			r3 = (K[5] * r4)
			r4 = (r3 + (-0.23000000417232513))
			r1 = (r3 >= 0.40000000596046448)
			r6 = (r1 and 1.0 or 0.0)
			r1 = A.RandomAttr[2]
			r7 = (r2 * 2.0)
			r8 = floor(r7)
			r7 = fma(4.5882350775609817, r4, 1.5299999713897705)
			r9 = fma(4.5882350775609817, r4, 1.5299999713897705)
			r4 = (r3 + (-0.57999998331069946))
			r10 = A.RandomAttr[3]
			r11 = (r3 + 0)
			r12 = (r8 > 0.0)
			r13 = (r12 and 1.0 or 0.0)
			r12 = (r8 < 0.0)
			r8 = (r12 and 1.0 or 0.0)
			r12 = (r3 + (-0.40000000596046448))
			r14 = fma(r11, 6.6521736679771264, 0)
			r15 = fma(r11, 6.6521736679771264, 0)
			r11 = (0.0 - r8)
			r8 = (r13 + r11)
			r11 = fma(3.2777790379378642, r12, 2.309999942779541)
			r13 = fma(3.2777790379378642, r12, 2.309999942779541)
			r12 = (r1 * 2.0)
			r16 = (r3 + (-0.80000001192092896))
			r17 = floor(r12)
			r12 = (r10 * 2.0)
			r18 = floor(r12)
			r12 = (r3 >= 0)
			r19 = (r12 and 1.0 or 0.0)
			r12 = fma(r16, 1.549999806284893, 3.2799999713897705)
			r20 = fma(r16, 1.549999806284893, 3.2799999713897705)
			r16 = fma(1.7272719391122375, r4, 2.9000000953674316)
			r21 = (r3 >= 0.23000000417232513)
			r22 = (r21 and 1.0 or 0.0)
			r21 = fma(1.7272719391122375, r4, 2.9000000953674316)
			r4 = fma(r19, 0, 0)
			r23 = (r2 + r10)
			r24 = (r17 > 0.0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = (r17 < 0.0)
			r17 = (r24 and 1.0 or 0.0)
			r24 = fma(r19, 0, 0)
			r26 = (r18 > 0.0)
			r27 = (r26 and 1.0 or 0.0)
			r26 = (0.0 - r22)
			r28 = fma(r19, r26, r19)
			r19 = (r18 < 0.0)
			r18 = (r19 and 1.0 or 0.0)
			r19 = (r2 + r1)
			r26 = (0.0 - r17)
			r17 = (r25 + r26)
			r26 = (0.0 - r6)
			r25 = fma(r22, r26, r22)
			r22 = fma(r14, r28, r24)
			r14 = (r1 + r10)
			r24 = fma(r23, 0.5, (-0.5))
			r23 = fma(r19, 0.5, (-0.5))
			r19 = (0.0 - r18)
			r18 = (r27 + r19)
			r19 = fma(r15, r28, r4)
			r4 = (r17 * 0)
			r17 = fma(r14, 0.5, (-0.5))
			r14 = (r24 * 0)
			r24 = (r23 * 0)
			r23 = A.InitRotateAttr[1]
			r28 = A.InitRotateAttr[2]
			r15 = A.InitRotateAttr[3]
			r27 = (r18 * 0)
			r18 = (r3 >= 0.57999998331069946)
			r26 = (r18 and 1.0 or 0.0)
			r18 = fma(r9, r25, r19)
			r19 = (r17 * 0)
			r17 = (r3 >= 0.80000001192092896)
			r9 = (r17 and 1.0 or 0.0)
			r17 = (0.0 - r26)
			r29 = fma(r6, r17, r6)
			r6 = fma(r7, r25, r22)
			r22 = fma(r24, 2.0, 0)
			r24 = (r3 >= 1)
			r3 = (r24 and 1.0 or 0.0)
			r24 = fma(r19, 2.0, 0)
			r19 = (0.0 - r9)
			r25 = fma(r26, r19, r26)
			r26 = fma(r13, r29, r18)
			r13 = A.ScaleAttr[2]
			r18 = (r8 * 1)
			r8 = fma(r11, r29, r6)
			r6 = (r22 * r4)
			r29 = (r24 * r27)
			r11 = (0.0 - r3)
			r19 = fma(r9, r11, r9)
			r9 = fma(r21, r25, r26)
			r21 = fma(r14, 2.0, 0)
			r14 = fma(r16, r25, r8)
			r8 = (r4 * r23)
			r4 = (r18 * r15)
			r16 = (r27 * r28)
			r27 = fma(r20, r19, r9)
			r9 = (r21 * r18)
			r18 = fma(r8, (-2.0), r23)
			r23 = fma(r4, (-2.0), r15)
			r15 = fma(r16, (-2.0), r28)
			r28 = (r10 + (-0.5))
			r10 = (r2 + (-0.5))
			r2 = (r1 + (-0.5))
			r1 = fma(r3, 3.5899999141693115, r27)
			r27 = fma(r6, (-2.0), r22)
			r6 = fma(r29, (-2.0), r24)
			r24 = fma(r9, (-2.0), r21)
			r9 = fma(r28, 0, r23)
			r23 = fma(r10, 0, r18)
			r18 = fma(r2, 0, r15)
			r15 = fma(r12, r19, r14)
			r12 = A.ScaleAttr[4]
			r14 = (r1 * r13)
			r1 = fma(r24, K[5], r9)
			r9 = fma(r27, K[5], r23)
			r27 = fma(r6, K[5], r18)
			r6 = fma(r3, 3.5899999141693115, r15)
			K[34] = (r14 * D[3][3])
			r14 = (K[5] + D[2][4])
			r3 = cos(r1)
			r15 = sin(r1)
			r1 = (r5 * r6)
			r6 = cos(r9)
			r5 = sin(r9)
			K[26] = A.LocalVecAttr[1]
			K[25] = A.LocalVecAttr[2]
			K[22] = A.LocalVecAttr[3]
			r9 = sin(r27)
			r18 = cos(r27)
			K[11] = (r1 * D[3][2])
			r1 = A.LocalPosAttr[1]
			r27 = A.LocalPosAttr[2]
			r23 = A.LocalPosAttr[3]
			K[30] = (r3 * r5)
			r24 = (r6 * r9)
			r13 = (r5 * r9)
			K[27] = (r3 * r6)
			r9 = (r5 * r18)
			r5 = (r6 * r18)
			K[31] = (r3 * r18)
			K[32] = (0.0 - r15)
			r18 = (0.0 - r24)
			K[29] = fma(r15, r9, r18)
			K[33] = fma(r15, r5, r13)
			r13 = (r14 * (-0.074000599547213899))
			r5 = exp2(r13)
			r13 = fma(r5, (-19.495720694526682), 19.495720694526682)
			r5 = (0.0 - r13)
			r13 = (r14 + r5)
			r5 = (r13 * 19.999995231629555)
			r13 = (r5 * 0.00019999999494757503)
			r5 = (r13 * 0)
			r15 = (r13 * 1)
			r9 = (r13 * 0)
			r13 = (r14 * (-0.074000599547213899))
			r14 = exp2(r13)
			r13 = fma(r14, (-19.999995231629555), 19.999995231629555)
			r14 = fma(r13, K[26], r5)
			r5 = fma(r13, K[25], r15)
			r15 = (K[5] < 0.0010000000474974513)
			r18 = fma(r13, K[22], r9)
			r13 = fma(r14, r12, r1)
			r1 = fma(r5, r12, r27)
			r27 = fma(r18, r12, r23)
			r12 = (r13 * D[6][1])
			r23 = (r13 * D[5][1])
			r9 = (K[5] * (-0.074000599547213899))
			r24 = exp2(r9)
			r9 = fma((-19.495720694526682), r24, 19.495720694526682)
			r24 = (0.0 - r9)
			r9 = (K[5] + r24)
			r24 = (r9 * 19.999995231629555)
			r9 = (r24 * 0.00019999999494757503)
			r24 = (r9 * 0)
			r3 = (r9 * 1)
			r6 = (r9 * 0)
			r9 = (K[5] * (-0.074000599547213899))
			r19 = exp2(r9)
			r9 = fma(r19, (-19.999995231629555), 19.999995231629555)
			r19 = fma(r9, K[25], r3)
			r3 = fma(r9, K[22], r6)
			r6 = fma(r9, K[26], r24)
			K[8] = r6
			K[9] = r19
			K[12] = r3
			if r15 then
				r15 = (K[26] * K[26])
				r3 = fma(K[25], K[25], r15)
				r15 = fma(K[22], K[22], r3)
				r3 = rsq(r15)
				r15 = (r3 * K[26])
				r19 = (r3 * K[25])
				r6 = (r3 * K[22])
				r3 = fma(r15, (-0.0010000000474974513), r14)
				r15 = fma(r19, (-0.0010000000474974513), r5)
				r19 = fma(r6, (-0.0010000000474974513), r18)
				K[8] = r3
				K[9] = r15
				K[12] = r19
			end
			r19 = (0.0 - K[8])
			r15 = (r14 + r19)
			K[24] = (r13 * D[4][1])
			r13 = (0.0 - K[9])
			r14 = (r5 + r13)
			r5 = fma(r1, D[6][2], r12)
			K[28] = (r15 * D[6][1])
			r12 = (r15 * D[5][1])
			r13 = (r15 * D[4][1])
			r15 = fma(r1, D[5][2], r23)
			r23 = fma(r1, D[4][2], K[24])
			r1 = (0.0 - K[12])
			r19 = (r18 + r1)
			r18 = fma(r14, D[6][2], K[28])
			r1 = fma(r14, D[5][2], r12)
			r12 = fma(r14, D[4][2], r13)
			r14 = fma(r27, D[6][3], r5)
			r5 = fma(r27, D[4][3], r23)
			r23 = fma(r27, D[5][3], r15)
			K[13] = fma(r19, D[6][3], r18)
			r18 = fma(r19, D[5][3], r1)
			K[14] = fma(r19, D[4][3], r12)
			K[17] = (r14 + D[6][4])
			K[19] = (r5 + D[4][4])
			K[18] = (r23 + D[5][4])
			K[21] = (0.0 + K[13])
			K[20] = (0.0 + r18)
			K[23] = (0.0 + K[14])
			r18 = (K[19] * W[11][1])
			r23 = (K[19] * W[10][1])
			r5 = fma(K[18], W[11][2], r18)
			r18 = fma(K[18], W[10][2], r23)
			r23 = fma(K[17], W[11][3], r5)
			r5 = fma(K[17], W[10][3], r18)
			r18 = (r23 + W[11][4])
			r23 = (r5 + W[10][4])
			r5 = fma(0.0, r23, r18)
			r14 = fma(0.0, r18, r23)
			r23 = (1.0 / r5)
			r5 = (r14 * 0)
			r18 = (0.0 - r23)
			r12 = fma(r5, r18, 0)
			r5 = (0.0 - r12)
			r12 = (r14 + r5)
			K[10] = (0.0 - W[19][3])
			r5 = (r23 * r12)
			r23 = (0.0 - W[18][2])
			r12 = fma(r5, W[18][4], r23)
			r5 = (1.0 / r12)
			r12 = (0.0 - W[18][3])
			r23 = fma(r5, r12, (-1))
			r12 = (r23 * 0.20000000000000001)
			r23 = clamp(r12, 0.0, 1.0)
			K[16] = (r23 <= 0.0)
			if (not K[16]) then
			else
				K[15] = (W[18][2] * 5.0)
			end
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26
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
		if K[6] then
			r1 = i2f(K[4])
		end
		if (not K[7]) then
			r2 = 0
			r3 = 0
			r4 = 1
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
			r5 = fma(0.5, 0, r9)
			r9 = (K[34] * r5)
			r5 = fma(0.5, 0, r8)
			r8 = (K[11] * r5)
			r5 = (r9 * K[32])
			r7 = (r9 * K[30])
			r6 = (r9 * K[27])
			r9 = fma(r8, K[31], r5)
			r5 = fma(r8, K[33], r6)
			r6 = (0.0 + r9)
			r9 = fma(r8, K[29], r7)
			r7 = (0.0 + r5)
			r5 = (r6 * W[12][1])
			r8 = (r6 * W[14][1])
			r10 = (r6 * W[13][1])
			r6 = (0.0 + r9)
			r9 = fma(r7, W[12][2], r5)
			r5 = fma(r7, W[14][2], r8)
			r8 = fma(r7, W[13][2], r10)
			r7 = fma(r6, W[12][3], r9)
			r9 = fma(r6, W[14][3], r5)
			r5 = fma(r6, W[13][3], r8)
			r6 = (r7 + W[12][4])
			r7 = (r5 + W[13][4])
			r5 = (r6 * r6)
			r8 = (r9 + W[14][4])
			r9 = fma(r7, r7, r5)
			r5 = fma(r8, r8, r9)
			r9 = sqrt(r5)
			r10 = (r9 > 0.0)
			r11 = (K[17] + r8)
			r12 = (K[19] + r6)
			r13 = (K[18] + r7)
			r14 = r9
			r9 = K[13]
			r15 = K[28]
			r16 = K[24]
			r17 = K[14]
			r18 = K[23]
			r19 = K[20]
			r20 = r12
			r21 = r13
			r22 = r11
			if r10 then
				r10 = (0.0 < D[2][4])
				if r10 then
					r14 = D[2][4]
				end
				if r10 then
					r23 = (1.0 / r14)
					r9 = r23
				end
				if r10 then
					r23 = (K[23] * r9)
					r15 = r23
				end
				r23 = r15
				if r10 then
					r15 = (K[20] * r9)
					r16 = r15
				end
				r15 = r16
				if r10 then
					r16 = (K[21] * r9)
					r17 = r16
				end
				r16 = K[21]
				r9 = r17
				if (not r10) then
					r10 = (K[5] + 1.0)
					r17 = ((-0.074000599547213899) * r10)
					r14 = exp2(r17)
					r17 = fma((-19.495720694526682), r14, 19.495720694526682)
					r14 = (0.0 - r17)
					r17 = (r10 + r14)
					r14 = (r17 * 19.999995231629555)
					r17 = (r14 * 0.00019999999494757503)
					r14 = (r17 * 0)
					r24 = (r17 * 1)
					r25 = (r17 * 0)
					r17 = ((-0.074000599547213899) * r10)
					r10 = exp2(r17)
					r17 = fma(r10, (-19.999995231629555), 19.999995231629555)
					r10 = fma(r17, K[26], r14)
					r14 = fma(r17, K[25], r24)
					r24 = fma(r17, K[22], r25)
					r25 = (0.0 - K[8])
					r17 = (r10 + r25)
					r10 = (0.0 - K[9])
					r25 = (r14 + r10)
					r14 = (0.0 - K[12])
					r10 = (r24 + r14)
					r24 = (r17 * D[6][1])
					r14 = (r17 * D[4][1])
					r26 = (r17 * D[5][1])
					r17 = fma(r25, D[6][2], r24)
					r24 = fma(r25, D[4][2], r14)
					r14 = fma(r25, D[5][2], r26)
					r25 = fma(r10, D[6][3], r17)
					r17 = fma(r10, D[4][3], r24)
					r24 = fma(r10, D[5][3], r14)
					r14 = (0.0 + r25)
					r25 = (0.0 + r17)
					r17 = (0.0 + r24)
					r18 = r25
					r19 = r17
					r16 = r14
					r23 = r25
					r9 = r14
					r15 = r17
				end
				r17 = (r18 * r18)
				r14 = rsq(r5)
				r5 = fma(r19, r19, r17)
				r17 = fma(r16, r16, r5)
				r5 = (r7 * r14)
				r7 = sqrt(r17)
				r25 = (r8 * r14)
				r8 = (r6 * r14)
				r6 = (r7 > 0.0)
				if r6 then
					r6 = (r23 * 8)
					r23 = rsq(r17)
					r17 = (r23 * r18)
					r18 = (r23 * r19)
					r19 = (r8 * r17)
					r8 = (r23 * r16)
					r23 = fma(r5, r18, r19)
					r5 = (r9 * 8)
					r9 = fma(r25, r8, r23)
					r25 = (r15 * 8)
					r15 = fma(r9, r6, r12)
					r12 = fma(r9, r25, r13)
					r25 = fma(r9, r5, r11)
					r20 = r15
					r21 = r12
					r22 = r25
				end
			end
			r25 = (r20 * W[0][1])
			r12 = (r20 * W[2][1])
			r15 = (r20 * W[1][1])
			r5 = fma(r21, W[0][2], r25)
			r25 = fma(r21, W[2][2], r12)
			r12 = fma(r21, W[1][2], r15)
			r15 = (r20 * W[3][1])
			r9 = fma(r22, W[0][3], r5)
			r5 = fma(r22, W[2][3], r25)
			r25 = fma(r22, W[1][3], r12)
			r12 = fma(r21, W[3][2], r15)
			r15 = (r9 + W[0][4])
			r9 = (r5 + W[2][4])
			r5 = (r25 + W[1][4])
			r25 = fma(r22, W[3][3], r12)
			r12 = (r20 * W[9][1])
			r11 = (r15 * W[7][1])
			r13 = (r15 * W[6][1])
			r15 = fma(K[11], 0, r9)
			r9 = (r25 + W[3][4])
			r25 = fma(r5, W[7][2], r11)
			r11 = fma(r5, W[6][2], r13)
			r13 = (r20 * W[8][1])
			r5 = (r20 * W[11][1])
			r20 = fma(r15, W[7][3], r25)
			r25 = fma(r15, W[6][3], r11)
			r11 = fma(r21, W[9][2], r12)
			r12 = fma(r9, W[7][4], r20)
			r20 = fma(r21, W[8][2], r13)
			r13 = (1.0 / r12)
			r12 = fma(r22, W[9][3], r11)
			r11 = fma(r21, W[11][2], r5)
			r5 = fma(r9, W[6][4], r25)
			r25 = fma(r22, W[8][3], r20)
			r20 = (r12 + W[9][4])
			r12 = fma(r22, W[11][3], r11)
			r11 = (r25 + W[8][4])
			r25 = (r5 * r13)
			r13 = (r12 + W[11][4])
			r12 = fma(r25, r13, K[10])
			r3 = r11
			r2 = r20
			r1 = r12
			r4 = r13
			if (not K[16]) then
			else
				r1 = K[15]
				r2 = 0
				r3 = 0
			end
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

