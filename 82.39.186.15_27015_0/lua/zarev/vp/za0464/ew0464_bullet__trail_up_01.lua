-- oink.industries
-- lua source: lua/zarev/vp/za0464/ew0464_bullet__trail_up_01.lua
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
			r2 = A.RandomAttr[1]
			r3 = A.RandomAttr[2]
			r4 = A.RandomAttr[3]
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[9][2], D[9][2], r5)
			r5 = (D[8][1] * D[8][1])
			r7 = fma(D[8][2], D[8][2], r5)
			r5 = (r3 + r2)
			r8 = (r3 + r4)
			r9 = (r2 + r4)
			r10 = fma(r5, 0.5, (-0.5))
			r5 = fma(r8, 0.5, (-0.5))
			r8 = fma(r9, 0.5, (-0.5))
			r9 = A.LocalPosAttr[1]
			r11 = A.LocalPosAttr[2]
			r12 = A.LocalPosAttr[3]
			r13 = (r4 * 2.0)
			r14 = A.ScaleAttr[1]
			r15 = A.ScaleAttr[2]
			r16 = A.ScaleAttr[3]
			r17 = floor(r13)
			r13 = (r2 * 2.0)
			r18 = mn(0.0, r2)
			r19 = floor(r13)
			r13 = (D[10][1] * D[10][1])
			r20 = (r10 * 0)
			r10 = (r3 * 2.0)
			r21 = (r18 + (-0.0))
			r18 = clamp(r21, 0.0, 1.0)
			r21 = floor(r10)
			r10 = fma(D[10][2], D[10][2], r13)
			r13 = (r17 < 0.0)
			r22 = (r13 and 1.0 or 0.0)
			r13 = (r1 * (-0.029146317580716615))
			r1 = (r17 > 0.0)
			r17 = (r1 and 1.0 or 0.0)
			r1 = (r5 * 0.0087266461923718452)
			r5 = (r9 * D[4][1])
			r23 = (r9 * D[6][1])
			r24 = (r9 * D[5][1])
			r9 = fma(r20, 2.0, 0)
			r20 = (r15 * 1)
			r15 = (0.0 - r22)
			r22 = (r15 + r17)
			r17 = (r21 < 0.0)
			r15 = (r17 and 1.0 or 0.0)
			r17 = fma(r11, D[4][2], r5)
			r5 = (r21 > 0.0)
			r21 = (r5 and 1.0 or 0.0)
			r5 = fma(r11, D[6][2], r23)
			r23 = (r16 * 1)
			r16 = (r18 + r14)
			r14 = A.InitRotateAttr[1]
			r18 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r26 = (r19 < 0.0)
			r27 = (r26 and 1.0 or 0.0)
			r26 = fma(r11, D[5][2], r24)
			r11 = (r19 > 0.0)
			r19 = (r11 and 1.0 or 0.0)
			r11 = (0.0 - r15)
			r15 = (r11 + r21)
			r21 = (r8 * 0)
			r8 = (r22 * 0)
			r22 = (0.0 - r27)
			r27 = (r22 + r19)
			r22 = (r15 * 0)
			r15 = fma(r21, 2.0, 0)
			r21 = exp2(r13)
			r13 = fma(r1, 2.0, 0.01745329238474369)
			r1 = (r27 * 0)
			r27 = (r9 * r22)
			K[15] = (r20 * D[3][3])
			r20 = (r16 * 1)
			r16 = fma(r12, D[4][3], r17)
			r17 = (r15 * r1)
			r19 = fma(r27, (-2.0), r9)
			r9 = (r1 * r25)
			r1 = (r22 * r14)
			r22 = (r8 * r18)
			r27 = (r13 * r8)
			r8 = fma(r21, (-50.000047683761295), 50.000047683761295)
			r21 = fma(r17, (-2.0), r15)
			r17 = fma(r9, (-2.0), r25)
			r9 = fma(r1, (-2.0), r14)
			r1 = (r4 + (-0.5))
			r4 = fma(r22, (-2.0), r18)
			r22 = (r2 + (-0.5))
			r2 = (r3 + (-0.5))
			r3 = fma(r27, (-2.0), r13)
			r27 = fma(r1, 0.087266460061073303, r17)
			r17 = fma(D[9][3], D[9][3], r6)
			r6 = fma(r22, 0, r9)
			r9 = fma(r2, 6.2831854820251465, r4)
			r2 = fma(D[10][3], D[10][3], r10)
			r10 = fma(D[8][3], D[8][3], r7)
			r7 = sqrt(r2)
			r4 = fma(r21, r8, r27)
			r27 = sqrt(r10)
			r21 = fma(r19, r8, r6)
			r6 = fma(r3, r8, r9)
			r3 = sqrt(r17)
			K[8] = (r23 * D[3][4])
			r23 = fma(r12, D[5][3], r26)
			K[31] = (r16 + D[4][4])
			r16 = fma(r12, D[6][3], r5)
			r5 = cos(r4)
			r12 = sin(r4)
			r4 = sin(r21)
			r26 = cos(r21)
			K[20] = (r23 + D[5][4])
			r23 = cos(r6)
			K[17] = (r27 > 0.0)
			r27 = sin(r6)
			K[18] = (r16 + D[6][4])
			K[27] = (r3 > 0.0)
			K[7] = (r20 * D[3][2])
			K[21] = (r7 > 0.0)
			r7 = r10
			r20 = r12
			r3 = r17
			if K[17] then
				r16 = rsq(r10)
				r7 = r16
			end
			r16 = (r4 * r23)
			K[14] = (r5 * r4)
			r10 = (r4 * r27)
			r4 = (r26 * r27)
			K[12] = (r5 * r26)
			K[9] = (r5 * r23)
			K[10] = (r5 * r27)
			r5 = (r26 * r23)
			K[28] = (0.0 - r12)
			r23 = (0.0 - r4)
			K[19] = fma(r12, r16, r23)
			r23 = (0.0 - r16)
			K[23] = fma(r12, r4, r23)
			r23 = r16
			r16 = K[9]
			r4 = r7
			if K[27] then
				r26 = rsq(r17)
				r23 = r26
			end
			K[30] = fma(r12, r5, r10)
			if K[21] then
				r26 = rsq(r2)
				r16 = r26
			end
			K[29] = fma(r12, r10, r5)
			if K[17] then
				r5 = (r7 * D[10][1])
				r20 = r5
			end
			K[13] = r20
			if K[17] then
				K[33] = (r7 * D[8][1])
			end
			if K[17] then
				K[32] = (r7 * D[9][1])
			end
			if K[27] then
				r7 = (r23 * D[8][2])
				r4 = r7
			end
			K[11] = r4
			if (not K[27]) then
				K[11] = 0
			end
			if K[27] then
				r4 = (r23 * D[9][2])
				r3 = r4
			end
			K[25] = r3
			if (not K[17]) then
				K[13] = 0
			end
			if (not K[27]) then
				K[25] = 0
			end
			if K[21] then
				K[16] = (r16 * D[8][3])
			end
			if K[27] then
				K[26] = (r23 * D[10][2])
			end
			if K[21] then
				K[24] = (r16 * D[9][3])
			end
			if K[21] then
				K[22] = (r16 * D[10][3])
			end
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r6 = (K[8] * r7)
			r7 = (K[15] * r5)
			r5 = r7
			r9 = r6
			r10 = (K[7] * r8)
			r8 = (r7 * K[28])
			r11 = (r7 * K[12])
			r12 = r10
			r13 = (0.0 * r7)
			r14 = fma(r10, K[9], r8)
			r8 = (r7 * K[14])
			r7 = r8
			r15 = fma(r10, K[30], r11)
			r11 = fma(0.0, r10, r13)
			r13 = fma(K[10], r6, r14)
			r14 = fma(r10, K[19], r8)
			if K[17] then
				r12 = K[33]
			end
			r8 = r12
			if (not K[17]) then
				r8 = 0
			end
			r12 = fma(K[23], r6, r15)
			if K[17] then
				r7 = K[32]
			end
			r15 = (0.0 + r13)
			r13 = r7
			if (not K[17]) then
				r13 = 0
			end
			r7 = (0.0 + r12)
			r12 = fma(K[29], r6, r14)
			r14 = (r15 * r8)
			r8 = (r15 * r13)
			r13 = r8
			if K[21] then
				r5 = K[16]
			end
			r10 = fma(0.0, r6, r11)
			r6 = fma(r7, K[11], r14)
			r14 = r5
			r5 = r6
			if (not K[21]) then
				r14 = 0
			end
			r11 = (0.0 + r12)
			if K[27] then
				r9 = K[26]
			end
			r12 = (r15 * K[13])
			r15 = fma(r7, K[25], r8)
			r8 = r9
			if (not K[27]) then
				r8 = 0
			end
			if K[21] then
				r13 = K[24]
			end
			r9 = fma(r11, r14, r6)
			r6 = r13
			if (not K[21]) then
				r6 = 0
			end
			r13 = (r10 + 1.0)
			if K[21] then
				r5 = K[22]
			end
			r10 = fma(r7, r8, r12)
			r7 = r5
			if (not K[21]) then
				r7 = 0
			end
			r5 = fma(r11, r6, r15)
			r6 = fma(K[31], r13, r9)
			r9 = fma(r11, r7, r10)
			r7 = fma(K[20], r13, r5)
			r5 = (r6 * W[0][1])
			r11 = (r6 * W[1][1])
			r10 = (r6 * W[2][1])
			r15 = fma(K[18], r13, r9)
			r13 = (r6 * W[8][1])
			r9 = fma(r7, W[0][2], r5)
			r5 = fma(r7, W[1][2], r11)
			r11 = fma(r7, W[2][2], r10)
			r10 = (r6 * W[3][1])
			r8 = (r6 * W[9][1])
			r12 = fma(r7, W[8][2], r13)
			r13 = fma(r15, W[0][3], r9)
			r9 = fma(r15, W[1][3], r5)
			r5 = fma(r15, W[2][3], r11)
			r11 = fma(r7, W[3][2], r10)
			r10 = fma(r7, W[9][2], r8)
			r8 = fma(r15, W[8][3], r12)
			r12 = (r13 + W[0][4])
			r13 = (r9 + W[1][4])
			r9 = (r5 + W[2][4])
			r5 = fma(r15, W[3][3], r11)
			r11 = fma(r15, W[9][3], r10)
			r10 = (r8 + W[8][4])
			r8 = (r12 * W[7][1])
			r2 = r10
			r10 = (r9 + 0)
			r9 = (r12 * W[6][1])
			r12 = (r5 + W[3][4])
			r5 = (r11 + W[9][4])
			r11 = fma(r13, W[7][2], r8)
			r4 = r5
			r5 = fma(r13, W[6][2], r9)
			r13 = (r6 * W[11][1])
			r6 = fma(r10, W[7][3], r11)
			r11 = fma(r10, W[6][3], r5)
			r10 = fma(r7, W[11][2], r13)
			r13 = fma(r12, W[7][4], r6)
			r6 = fma(r12, W[6][4], r11)
			r11 = (1.0 / r13)
			r13 = fma(r15, W[11][3], r10)
			r15 = (r13 + W[11][4])
			r3 = r15
			r13 = (r6 * r11)
			r6 = (r13 * r15)
			r1 = r6
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

