-- oink.industries
-- lua source: lua/zarev/vp/za0059/ew0059_blizzard__wind.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26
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
			r5 = (D[8][1] * D[8][1])
			r6 = (D[9][1] * D[9][1])
			r7 = fma(D[8][2], D[8][2], r5)
			r5 = (D[10][1] * D[10][1])
			r8 = fma(D[9][2], D[9][2], r6)
			r6 = fma(D[10][2], D[10][2], r5)
			r5 = fma(D[8][3], D[8][3], r7)
			r7 = sqrt(r5)
			r9 = fma(D[9][3], D[9][3], r8)
			r8 = fma(D[10][3], D[10][3], r6)
			r10 = sqrt(r9)
			r11 = (r7 > 0.0)
			r7 = sqrt(r8)
			r12 = mn(0.0, r4)
			r13 = (r10 > 0.0)
			r14 = (r12 + (-0.0))
			r12 = clamp(r14, 0.0, 1.0)
			r14 = r6
			r6 = r7
			r15 = r10
			if r11 then
				r10 = rsq(r5)
				r14 = r10
			end
			r10 = (r7 > 0.0)
			r7 = r14
			if r13 then
				r14 = rsq(r9)
				r9 = r14
			else
				r9 = 0
			end
			r14 = r9
			if (not r11) then
				r7 = 0
			end
			r9 = (r12 + r2)
			K[22] = r7
			if (not r11) then
				r6 = 0
			end
			K[10] = r6
			if (not r11) then
				r15 = 0
			end
			K[24] = r15
			if (not r13) then
				r14 = 0
			end
			K[31] = r14
			if r10 then
				r15 = rsq(r8)
				r8 = r15
			else
				r8 = 0
			end
			r15 = r8
			if r11 then
				r8 = (r7 * D[8][1])
				K[24] = r8
			end
			if r11 then
				r8 = (r7 * D[9][1])
				K[10] = r8
			end
			if r13 then
				r8 = (r14 * D[8][2])
				r6 = r8
			else
				r6 = 0
			end
			K[32] = r6
			if r13 then
				r6 = (r14 * D[9][2])
				r8 = r6
			else
				r8 = 0
			end
			K[12] = r8
			if r11 then
				r11 = (r7 * D[10][1])
				K[22] = r11
			end
			if r13 then
				r11 = (r14 * D[10][2])
				K[31] = r11
			end
			if (not r13) then
				K[12] = 0
			end
			if (not r13) then
				K[32] = 0
			end
			if (not r10) then
				r15 = 0
			end
			K[14] = r15
			if r10 then
				r13 = (r15 * D[8][3])
				K[27] = r13
			else
				K[27] = 0
			end
			if r10 then
				r13 = (r15 * D[9][3])
				K[15] = r13
			else
				K[15] = 0
			end
			if r10 then
				r10 = (r15 * D[10][3])
				K[14] = r10
			end
			r10 = (1.0 / r3)
			r3 = (r1 * r10)
			r10 = A.RandomAttr[2]
			r15 = A.RandomAttr[3]
			r13 = (r3 + 0)
			r11 = (r4 + r10)
			r14 = (r10 + r15)
			r7 = (r4 + r15)
			r8 = (r10 * 2.0)
			r6 = floor(r8)
			r8 = (r15 * 2.0)
			r12 = fma(r11, 0.5, (-0.5))
			r11 = fma(r14, 0.5, (-0.5))
			r14 = fma(r7, 0.5, (-0.5))
			r7 = floor(r8)
			r8 = (r4 * 2.0)
			r2 = floor(r8)
			r8 = (r14 * 0.01745329238474369)
			r14 = (r6 < 0.0)
			r5 = (r14 and 1.0 or 0.0)
			r14 = (r6 > 0.0)
			r6 = (r14 and 1.0 or 0.0)
			r14 = (r7 < 0.0)
			r16 = (r14 and 1.0 or 0.0)
			r14 = (r7 > 0.0)
			r7 = (r14 and 1.0 or 0.0)
			r14 = (0.0 - r5)
			r5 = (r14 + r6)
			r14 = A.ScaleAttr[2]
			r6 = (r2 < 0.0)
			r17 = (r6 and 1.0 or 0.0)
			r6 = (r2 > 0.0)
			r2 = (r6 and 1.0 or 0.0)
			r6 = (0.0 - r16)
			r16 = (r6 + r7)
			r7 = (r12 * 0)
			r12 = fma(r13, 0.5, 0.60000002384185791)
			r6 = (r11 * 0)
			r11 = (r1 * (-0.029146317580716615))
			r18 = (0.0 - r17)
			r17 = (r18 + r2)
			r18 = fma(r13, 0.50000005960464478, 0.5899999737739563)
			r2 = fma(r13, 0.5, 0.60000002384185791)
			r13 = (r3 >= 0)
			r19 = (r13 and 1.0 or 0.0)
			r13 = (r3 >= 1)
			r3 = (r13 and 1.0 or 0.0)
			r13 = A.ScaleAttr[3]
			r20 = exp2(r11)
			r11 = fma(r19, (-0.60000002384185791), 0.60000002384185791)
			r21 = (0.0 - r3)
			r22 = fma(r19, r21, r19)
			r21 = fma(r19, (-0.60000002384185791), 0.60000002384185791)
			r23 = A.InitRotateAttr[1]
			r24 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r26 = fma(r19, (-0.5899999737739563), 0.5899999737739563)
			r19 = (r16 * 0)
			r16 = fma(r12, r22, r11)
			r12 = fma(r2, r22, r21)
			r21 = fma(r18, r22, r26)
			r26 = (r17 * 0)
			r17 = fma(r7, 2.0, 0)
			r7 = fma(r20, (-50.000047683761295), 50.000047683761295)
			r20 = fma(r3, 1.1000000238418579, r16)
			r16 = fma(r6, 2.0, 0)
			r6 = fma(r3, 1.0900000333786011, r21)
			r21 = fma(r8, 2.0, (-0.087266460061073303))
			r8 = (r1 + D[2][4])
			r1 = fma(r3, 1.1000000238418579, r12)
			r12 = (r9 * r20)
			r20 = A.LocalVecAttr[1]
			r9 = A.LocalVecAttr[2]
			r3 = A.LocalVecAttr[3]
			r22 = (r5 * 0)
			r5 = (r6 * r14)
			r6 = (r16 * r19)
			r14 = (r21 * r26)
			r18 = (r1 * r13)
			r13 = (r19 * r24)
			r19 = (r17 * r22)
			r1 = (r22 * r23)
			r22 = (r26 * r25)
			r26 = fma(r6, (-2.0), r16)
			r6 = fma(r13, (-2.0), r24)
			r13 = fma(r19, (-2.0), r17)
			r19 = fma(r14, (-2.0), r21)
			r21 = fma(r1, (-2.0), r23)
			r1 = fma(r22, (-2.0), r25)
			r25 = (r8 * (-0.029146317580716615))
			r22 = exp2(r25)
			r25 = fma((-49.498363421199251), r22, 49.498363421199251)
			r22 = (0.0 - r25)
			r25 = (r8 + r22)
			r22 = (r25 * 50.000047683761295)
			r25 = (r22 * 0)
			r22 = (r25 * 0)
			r23 = (r25 * 1)
			r14 = (r25 * 0)
			r25 = (r8 * (-0.029146317580716615))
			r8 = exp2(r25)
			r25 = fma(r8, (-50.000047683761295), 50.000047683761295)
			r8 = (r23 * K[12])
			r17 = A.ScaleAttr[4]
			r24 = (r23 * K[15])
			r16 = (r23 * K[10])
			r23 = (r15 + (-0.5))
			r15 = (r10 + (-0.5))
			r10 = (r4 + (-0.5))
			r4 = fma(r22, K[32], r8)
			r8 = fma(r22, K[27], r24)
			r24 = fma(r22, K[24], r16)
			r16 = fma(r23, 6.2831854820251465, r1)
			r1 = A.LocalPosAttr[1]
			r23 = A.LocalPosAttr[2]
			r22 = A.LocalPosAttr[3]
			r2 = fma(r15, 0, r6)
			r15 = fma(r10, 0, r21)
			K[16] = (r18 * D[3][4])
			r18 = fma(r14, K[31], r4)
			r4 = fma(r14, K[22], r24)
			r24 = fma(r14, K[14], r8)
			r8 = fma(r19, r7, r16)
			r19 = fma(r26, r7, r2)
			r2 = fma(r13, r7, r15)
			r7 = fma(r25, r20, r4)
			r20 = fma(r25, r9, r18)
			r18 = fma(r25, r3, r24)
			K[30] = (r12 * D[3][2])
			r12 = cos(r8)
			r24 = sin(r8)
			K[8] = (r5 * D[3][3])
			r5 = sin(r19)
			r8 = cos(r19)
			r19 = cos(r2)
			r3 = fma(r7, r17, r1)
			r7 = fma(r20, r17, r23)
			r23 = fma(r18, r17, r22)
			K[9] = sin(r2)
			r2 = (r3 * D[4][1])
			r18 = (r3 * D[6][1])
			r22 = (r12 * r5)
			r17 = (r8 * r24)
			r20 = (r12 * r8)
			K[18] = (r19 * r12)
			r12 = (r24 * r5)
			r1 = fma(r7, D[4][2], r2)
			r2 = (r3 * D[5][1])
			r3 = (0.0 - r17)
			K[25] = fma(K[9], r22, r3)
			r3 = fma(r7, D[6][2], r18)
			r18 = (0.0 - r22)
			K[26] = fma(K[9], r17, r18)
			K[21] = fma(K[9], r20, r12)
			K[20] = (r19 * r5)
			K[23] = (r19 * r24)
			r24 = fma(r7, D[5][2], r2)
			K[7] = (r19 * r8)
			r8 = fma(r23, D[6][3], r3)
			K[28] = fma(K[9], r12, r20)
			r12 = fma(r23, D[4][3], r1)
			r1 = fma(r23, D[5][3], r24)
			K[17] = (r12 + D[4][4])
			K[19] = (r1 + D[5][4])
			r1 = (K[17] * W[11][1])
			r12 = (K[17] * W[10][1])
			K[13] = (r8 + D[6][4])
			r8 = fma(K[19], W[11][2], r1)
			r1 = fma(K[19], W[10][2], r12)
			r12 = fma(K[13], W[11][3], r8)
			r8 = fma(K[13], W[10][3], r1)
			r1 = (r12 + W[11][4])
			r12 = (r8 + W[10][4])
			r8 = fma(0.0, r12, r1)
			r24 = (1.0 / r8)
			r8 = fma(0.0, r1, r12)
			r1 = (r8 * r24)
			r24 = (0.0 - W[18][2])
			r8 = fma(r1, W[18][4], r24)
			r1 = (1.0 / r8)
			r8 = (0.0 - W[18][3])
			r24 = fma(r1, r8, (-2))
			r8 = (r24 * 0.5)
			r24 = clamp(r8, 0.0, 1.0)
			K[11] = (r24 <= 0.0)
			if (not K[11]) then
			else
				K[29] = (W[18][2] * 5.0)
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
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0.5, r6)
			r6 = (K[16] * r7)
			r7 = (K[30] * r8)
			r8 = (K[8] * r5)
			r5 = (0.0 * r6)
			r9 = (K[18] * r6)
			r10 = (K[21] * r6)
			r11 = (K[25] * r6)
			r6 = fma(K[23], r7, r9)
			r9 = fma(K[28], r7, r11)
			r11 = fma(0.0, r7, r5)
			r5 = fma(K[26], r7, r10)
			r10 = (0.0 - r8)
			r7 = fma(K[20], r10, r9)
			r10 = fma(K[9], r8, r6)
			r6 = (0.0 - r8)
			r9 = fma(0.0, r6, r11)
			r6 = (0.0 - r8)
			r8 = fma(K[7], r6, r5)
			r6 = (0.0 + r7)
			r7 = (0.0 + r10)
			r10 = (r6 * K[24])
			r5 = (r6 * K[22])
			r11 = (r6 * K[10])
			r6 = (0.0 + r8)
			r8 = fma(r7, K[32], r10)
			r10 = fma(r7, K[12], r11)
			r11 = (r9 + 1.0)
			r9 = fma(r6, K[27], r8)
			r8 = fma(r7, K[31], r5)
			r7 = fma(r6, K[15], r10)
			r10 = fma(K[17], r11, r9)
			r9 = fma(r6, K[14], r8)
			r6 = fma(K[19], r11, r7)
			r7 = (r10 * W[9][1])
			r8 = (r10 * W[8][1])
			r5 = fma(K[13], r11, r9)
			r11 = fma(r6, W[9][2], r7)
			r7 = (r10 * W[10][1])
			r9 = fma(r6, W[8][2], r8)
			r8 = (r10 * W[11][1])
			r10 = fma(r5, W[9][3], r11)
			r11 = fma(r6, W[10][2], r7)
			r7 = fma(r5, W[8][3], r9)
			r9 = fma(r6, W[11][2], r8)
			r6 = (r10 + W[9][4])
			r10 = (r7 + W[8][4])
			r7 = fma(r5, W[10][3], r11)
			r11 = fma(r5, W[11][3], r9)
			r9 = (r7 + W[10][4])
			r7 = (r11 + W[11][4])
			r4 = r10
			r2 = r6
			r1 = r9
			r3 = r7
			if (not K[11]) then
			else
				r1 = K[29]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

