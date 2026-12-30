-- oink.industries
-- lua source: lua/zarev/vp/za0405/ew0405_bullet__noise_shock_start.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31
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
			if r11 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = r2
			if (not r11) then
				r5 = 0
			end
			K[13] = r5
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
			K[10] = r2
			if r9 then
				r6 = rsq(r10)
				r10 = r6
			else
				r10 = 0
			end
			r6 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[31] = r10
			else
				K[31] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[30] = r10
			else
				K[30] = 0
			end
			if r12 then
				r10 = (r2 * D[8][2])
				r13 = r10
			else
				r13 = 0
			end
			K[9] = r13
			if r12 then
				r13 = (r2 * D[9][2])
				r10 = r13
			else
				r10 = 0
			end
			r13 = (r8 + r7)
			K[19] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[13] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[10] = r11
			end
			if (not r12) then
				K[19] = 0
			end
			if (not r12) then
				K[9] = 0
			end
			if (not r9) then
				r6 = 0
			end
			K[23] = r6
			if r9 then
				r12 = (r6 * D[8][3])
				K[11] = r12
			else
				K[11] = 0
			end
			if r9 then
				r12 = (r6 * D[9][3])
				K[7] = r12
			else
				K[7] = 0
			end
			if r9 then
				r9 = (r6 * D[10][3])
				K[23] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r12 = (r4 * 2.0)
			r11 = floor(r12)
			r12 = (r4 + r9)
			r2 = (r9 + r6)
			r5 = (r4 + r6)
			r10 = (r6 * 2.0)
			r7 = fma(r12, 0.5, (-0.5))
			r12 = floor(r10)
			r10 = fma(r2, 0.5, (-0.5))
			r2 = fma(r5, 0.5, (-0.5))
			r5 = (r3 + (-0.40000000596046448))
			r8 = (r9 * 2.0)
			r14 = floor(r8)
			r8 = (r3 + 0)
			r15 = (r11 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = (r11 > 0.0)
			r11 = (r15 and 1.0 or 0.0)
			r15 = (r2 * 0)
			r2 = fma(r8, 0.77777766739881038, 0.85000002384185791)
			r17 = (r3 + (-0.18000000715255737))
			r18 = fma(r8, 0.77777766739881038, 0.85000002384185791)
			r19 = fma(r8, 0.77777766739881038, 0.85000002384185791)
			r8 = (0.0 - r16)
			r16 = (r8 + r11)
			r8 = (r14 < 0.0)
			r11 = (r8 and 1.0 or 0.0)
			r8 = (r14 > 0.0)
			r14 = (r8 and 1.0 or 0.0)
			r8 = fma(0.63636357478858974, r17, 0.99000000953674316)
			r20 = fma(0.40000001986821515, r5, 1.1299999952316284)
			r21 = fma(0.40000001986821515, r5, 1.1299999952316284)
			r22 = (r3 >= 0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = fma(0.63636357478858974, r17, 0.99000000953674316)
			r24 = (0.0 - r11)
			r11 = (r24 + r14)
			r14 = (r3 >= 0.18000000715255737)
			r24 = (r14 and 1.0 or 0.0)
			r14 = fma(0.63636357478858974, r17, 0.99000000953674316)
			r17 = fma(0.40000001986821515, r5, 1.1299999952316284)
			r5 = (r12 < 0.0)
			r25 = (r5 and 1.0 or 0.0)
			r5 = fma(r23, (-0.85000002384185791), 0.85000002384185791)
			r26 = (r12 > 0.0)
			r12 = (r26 and 1.0 or 0.0)
			r26 = fma(r23, (-0.85000002384185791), 0.85000002384185791)
			r27 = (0.0 - r24)
			r28 = fma(r23, r27, r23)
			r27 = fma(r15, 2.0, 0)
			r15 = (r7 * 0)
			r7 = (0.0 - r25)
			r25 = (r7 + r12)
			r12 = (r10 * 0)
			r10 = fma(r23, (-0.85000002384185791), 0.85000002384185791)
			r23 = fma(r2, r28, r26)
			r2 = A.InitRotateAttr[1]
			r26 = A.InitRotateAttr[2]
			r7 = A.InitRotateAttr[3]
			r29 = A.ScaleAttr[2]
			r30 = (r3 >= 0.40000000596046448)
			r31 = (r30 and 1.0 or 0.0)
			r30 = fma(r18, r28, r10)
			r10 = (r3 >= 1)
			r3 = (r10 and 1.0 or 0.0)
			r10 = fma(r19, r28, r5)
			r5 = fma(r15, 2.0, 0)
			r15 = (r11 * 0)
			r11 = (0.0 - r31)
			r28 = fma(r24, r11, r24)
			r24 = (0.0 - r3)
			r11 = fma(r31, r24, r31)
			r31 = fma(r12, 2.0, 0)
			r12 = (r5 * r15)
			r24 = fma(r8, r28, r23)
			r8 = fma(r22, r28, r30)
			r30 = fma(r14, r28, r10)
			r28 = A.ScaleAttr[3]
			r10 = (r25 * 0)
			r25 = (r16 * 0)
			r16 = fma(r21, r11, r24)
			r24 = fma(r17, r11, r8)
			r17 = A.ScaleAttr[4]
			r8 = fma(r20, r11, r30)
			r30 = fma(r12, (-2.0), r5)
			r12 = A.LocalVecAttr[1]
			r5 = A.LocalVecAttr[2]
			r11 = A.LocalVecAttr[3]
			r20 = (r15 * r2)
			r15 = A.LocalPosAttr[1]
			r21 = A.LocalPosAttr[2]
			r14 = A.LocalPosAttr[3]
			r22 = (r1 + D[2][4])
			r23 = (r31 * r10)
			r19 = (r27 * r25)
			r18 = (r10 * r26)
			r10 = (r25 * r7)
			r25 = fma(r20, (-2.0), r2)
			r20 = (r22 * r22)
			r2 = fma(r23, (-2.0), r31)
			r31 = fma(r19, (-2.0), r27)
			r27 = (r4 + (-0.5))
			r4 = fma(r18, (-2.0), r26)
			r18 = (r9 + (-0.5))
			r9 = fma(r10, (-2.0), r7)
			r10 = (r6 + (-0.5))
			r6 = (r20 * 0)
			r20 = fma(r3, 1.3700000047683716, r24)
			r24 = fma(r27, 0, r25)
			r27 = fma(r3, 1.3700000047683716, r16)
			r16 = fma(r18, 6.2831854820251465, r4)
			r4 = fma(r3, 1.3700000047683716, r8)
			r3 = fma(r10, 0, r9)
			r9 = (r6 * 0.5)
			r10 = (r9 * (-1))
			r9 = (r6 * 0.5)
			r8 = (r9 * 0)
			r9 = (r6 * 0.5)
			r6 = (r9 * 0)
			r9 = fma(r31, r1, r3)
			r31 = fma(r30, r1, r24)
			r24 = fma(r2, r1, r16)
			r2 = (r13 * r27)
			r27 = (r20 * r29)
			r20 = (r4 * r28)
			r28 = fma(r22, r12, r6)
			r6 = fma(r22, r5, r10)
			r5 = sin(r9)
			K[8] = (r2 * D[3][2])
			r2 = cos(r9)
			r9 = cos(r31)
			K[28] = (r27 * D[3][3])
			r27 = sin(r31)
			K[29] = (r20 * D[3][4])
			r20 = sin(r24)
			r31 = fma(r22, r11, r8)
			r11 = cos(r24)
			r24 = fma(r28, r17, r15)
			r28 = fma(r6, r17, r21)
			r21 = fma(r31, r17, r14)
			K[16] = (r2 * r9)
			K[17] = (0.0 - r5)
			r17 = (r27 * r20)
			r14 = (r9 * r11)
			K[14] = (r2 * r11)
			r31 = (r27 * r11)
			r11 = (r9 * r20)
			K[25] = (r2 * r27)
			K[18] = (r2 * r20)
			K[20] = fma(r5, r14, r17)
			r20 = (0.0 - r11)
			K[24] = fma(r5, r31, r20)
			r20 = (0.0 - r31)
			K[26] = fma(r5, r11, r20)
			K[27] = fma(r5, r17, r14)
			r5 = (r24 * D[6][1])
			r14 = (r24 * D[5][1])
			r17 = (r24 * D[4][1])
			r24 = fma(r28, D[6][2], r5)
			r5 = fma(r28, D[5][2], r14)
			r14 = fma(r28, D[4][2], r17)
			r17 = fma(r21, D[4][3], r14)
			r14 = fma(r21, D[5][3], r5)
			K[12] = (r17 + D[4][4])
			r17 = fma(r21, D[6][3], r24)
			K[22] = (r14 + D[5][4])
			K[21] = (r17 + D[6][4])
			K[15] = (0.0 - W[19][3])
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
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[8] * r8)
			r8 = (K[28] * r5)
			r5 = (K[29] * r7)
			r7 = (r8 * K[17])
			r9 = (r8 * K[16])
			r10 = fma(r6, K[14], r7)
			r7 = (r8 * K[25])
			r11 = fma(r6, K[20], r9)
			r9 = fma(K[18], r5, r10)
			r10 = fma(r6, K[24], r7)
			r7 = fma(K[26], r5, r11)
			r11 = (0.0 + r9)
			r9 = (0.0 * r8)
			r8 = fma(K[27], r5, r10)
			r10 = (0.0 + r7)
			r7 = (r11 * K[31])
			r12 = fma(0.0, r6, r9)
			r9 = (r11 * K[30])
			r6 = (0.0 + r8)
			r8 = fma(r10, K[9], r7)
			r7 = fma(0.0, r5, r12)
			r12 = fma(r10, K[19], r9)
			r9 = (r11 * K[13])
			r11 = fma(r6, K[11], r8)
			r8 = (r7 + 1.0)
			r7 = fma(r10, K[10], r9)
			r9 = fma(r6, K[7], r12)
			r12 = fma(K[12], r8, r11)
			r11 = fma(r6, K[23], r7)
			r7 = fma(K[22], r8, r9)
			r9 = (r12 * W[10][1])
			r6 = (r12 * W[11][1])
			r10 = fma(K[21], r8, r11)
			r8 = (r12 * W[9][1])
			r11 = (r12 * W[8][1])
			r12 = fma(r7, W[10][2], r9)
			r9 = fma(r7, W[11][2], r6)
			r6 = fma(r7, W[9][2], r8)
			r8 = fma(r7, W[8][2], r11)
			r7 = fma(r10, W[10][3], r12)
			r12 = fma(r10, W[11][3], r9)
			r9 = fma(r10, W[9][3], r6)
			r6 = fma(r10, W[8][3], r8)
			r8 = (r7 + W[10][4])
			r7 = (r12 + W[11][4])
			r12 = (r9 + W[9][4])
			r9 = (r6 + W[8][4])
			r6 = (r8 + K[15])
			r2 = r9
			r4 = r12
			r1 = r6
			r3 = r7
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

