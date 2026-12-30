-- oink.industries
-- lua source: lua/zarev/vp/za0063/ew0063_charge__trail_charge.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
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
			r4 = fma(D[8][3], D[8][3], r5)
			r5 = A.RandomAttr[1]
			r7 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r4)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r7)
			r9 = (r6 > 0.0)
			r6 = sqrt(r8)
			r10 = (r2 > 0.0)
			r2 = A.ScaleAttr[1]
			r11 = mn(0.0, r5)
			r12 = D[10][3]
			if r9 then
				r13 = rsq(r4)
				r12 = r13
			end
			r13 = (r6 > 0.0)
			r6 = r12
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r9) then
				r6 = 0
			end
			K[29] = r6
			r7 = (r11 + (-0.0))
			r11 = clamp(r7, 0.0, 1.0)
			if (not r10) then
				r12 = 0
			end
			K[10] = r12
			if r13 then
				r7 = rsq(r8)
				r8 = r7
			else
				r8 = 0
			end
			r7 = r8
			if r9 then
				r8 = (r6 * D[8][1])
				K[34] = r8
			else
				K[34] = 0
			end
			if r9 then
				r8 = (r6 * D[9][1])
				K[26] = r8
			else
				K[26] = 0
			end
			if r10 then
				r8 = (r12 * D[8][2])
				r4 = r8
			else
				r4 = 0
			end
			K[9] = r4
			if r10 then
				r4 = (r12 * D[9][2])
				r8 = r4
			else
				r8 = 0
			end
			r4 = (r11 + r2)
			K[22] = r8
			if r9 then
				r9 = (r6 * D[10][1])
				K[29] = r9
			end
			if r10 then
				r9 = (r12 * D[10][2])
				K[10] = r9
			end
			if (not r10) then
				K[22] = 0
			end
			if (not r10) then
				K[9] = 0
			end
			if (not r13) then
				r7 = 0
			end
			K[16] = r7
			if r13 then
				r10 = (r7 * D[8][3])
				K[12] = r10
			else
				K[12] = 0
			end
			if r13 then
				r10 = (r7 * D[9][3])
				K[7] = r10
			else
				K[7] = 0
			end
			if r13 then
				r13 = (r7 * D[10][3])
				K[16] = r13
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[2]
			r7 = A.RandomAttr[3]
			r10 = (r5 * 2.0)
			r9 = floor(r10)
			r10 = (r5 + r13)
			r12 = (r13 + r7)
			r6 = (r5 + r7)
			r8 = fma(r10, 0.5, (-0.5))
			r10 = fma(r12, 0.5, (-0.5))
			r12 = fma(r6, 0.5, (-0.5))
			r6 = (r9 < 0.0)
			r2 = (r6 and 1.0 or 0.0)
			r6 = (r9 > 0.0)
			r9 = (r6 and 1.0 or 0.0)
			r6 = (r13 * 2.0)
			r11 = floor(r6)
			r6 = (r8 * 0)
			r8 = (r3 + 0)
			r14 = (r3 + (-0.37000000476837158))
			r15 = (0.0 - r2)
			r2 = (r15 + r9)
			r9 = fma((-0.16216216651604412), r8, 1)
			r15 = fma((-0.40540533574329413), r8, 1)
			r16 = fma((-0.27991887324669718), r8, 1)
			r8 = fma(r14, (-0.17460319863125029), 0.93999999761581421)
			r17 = fma(r14, (-1.3492063972625006), 0.85000002384185791)
			r18 = fma(r14, (-0.1054444964381967), 0.89643001556396484)
			r14 = (r7 * 2.0)
			r19 = (r11 < 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = floor(r14)
			r14 = (r11 > 0.0)
			r11 = (r14 and 1.0 or 0.0)
			r14 = (r3 >= 0)
			r21 = (r14 and 1.0 or 0.0)
			r14 = (r10 * 0)
			r10 = (r3 >= 0.37000000476837158)
			r22 = (r10 and 1.0 or 0.0)
			r10 = (0.0 - r20)
			r20 = (r10 + r11)
			r11 = (r12 * 0)
			r12 = fma(r21, (-1), 1)
			r10 = fma(r21, (-1), 1)
			r23 = fma(r21, (-1), 1)
			r24 = (0.0 - r22)
			r25 = fma(r21, r24, r21)
			r21 = (r19 < 0.0)
			r24 = (r21 and 1.0 or 0.0)
			r21 = (r20 * 0)
			r20 = (r19 > 0.0)
			r19 = (r20 and 1.0 or 0.0)
			r20 = A.InitRotateAttr[1]
			r26 = A.InitRotateAttr[2]
			r27 = A.InitRotateAttr[3]
			r28 = (r2 * 0)
			r2 = (r3 >= 1)
			r3 = (r2 and 1.0 or 0.0)
			r2 = fma(r9, r25, r23)
			r9 = fma(r15, r25, r12)
			r15 = (0.0 - r24)
			r24 = (r15 + r19)
			r15 = fma(r6, 2.0, 0)
			r6 = (0.0 - r3)
			r19 = fma(r22, r6, r22)
			r22 = fma(r14, 2.0, 0)
			r14 = fma(r16, r25, r10)
			r10 = fma(r11, 2.0, 0)
			r11 = fma(r8, r19, r2)
			r8 = (r15 * r21)
			r2 = (r24 * 0)
			r24 = fma(r17, r19, r9)
			r9 = A.ScaleAttr[3]
			r17 = fma(r18, r19, r14)
			r19 = (r10 * r28)
			r14 = (r5 + (-0.5))
			r5 = fma(r8, (-2.0), r15)
			r15 = (r7 + (-0.5))
			r7 = (r21 * r20)
			r21 = (r28 * r27)
			r28 = A.LocalPosAttr[1]
			r8 = A.LocalPosAttr[2]
			r18 = A.LocalPosAttr[3]
			r16 = (r2 * r26)
			r25 = (r22 * r2)
			r2 = fma(r19, (-2.0), r10)
			r19 = fma(r7, (-2.0), r20)
			r7 = A.ScaleAttr[2]
			r20 = fma(r21, (-2.0), r27)
			r27 = fma(r16, (-2.0), r26)
			r16 = (r13 + (-0.5))
			r13 = fma(r25, (-2.0), r22)
			r25 = fma(r3, 0.82999998331069946, r11)
			r11 = fma(r14, 6.2831854820251465, r19)
			r19 = fma(r15, 6.2831854820251465, r20)
			r20 = fma(r3, 0.82999998331069946, r17)
			r17 = fma(r16, 6.2831854820251465, r27)
			r16 = fma(r3, 0, r24)
			r24 = fma(r5, r1, r11)
			r11 = fma(r2, r1, r19)
			r2 = (r4 * r25)
			r4 = fma(r13, r1, r17)
			r17 = (r20 * r9)
			r9 = (r28 * D[4][1])
			r20 = sin(r24)
			r1 = cos(r24)
			r24 = (r28 * D[6][1])
			r13 = cos(r11)
			r25 = sin(r11)
			r11 = (r16 * r7)
			K[23] = sin(r4)
			r16 = (r28 * D[5][1])
			r28 = cos(r4)
			K[17] = (r2 * D[3][2])
			r2 = fma(r8, D[4][2], r9)
			r9 = fma(r8, D[6][2], r24)
			K[30] = (r17 * D[3][4])
			K[27] = (r11 * D[3][3])
			r11 = fma(r8, D[5][2], r16)
			r8 = fma(r18, D[4][3], r2)
			r2 = (r20 * r13)
			r16 = (r25 * r1)
			r17 = (r20 * r25)
			r24 = (r1 * r13)
			K[8] = (r8 + D[4][4])
			r8 = fma(r18, D[5][3], r11)
			r11 = (0.0 - r16)
			K[33] = fma(K[23], r2, r11)
			K[32] = (r13 * r28)
			K[31] = (r20 * r28)
			K[13] = fma(K[23], r17, r24)
			r20 = (0.0 - r2)
			K[11] = fma(K[23], r16, r20)
			K[19] = (r8 + D[5][4])
			r8 = (0.0 - W[17][1])
			r20 = (K[8] + r8)
			K[20] = fma(K[23], r24, r17)
			K[21] = (r25 * r28)
			r25 = (r20 * r20)
			r20 = fma(r18, D[6][3], r9)
			r9 = (0.0 - W[17][2])
			r18 = (K[19] + r9)
			K[24] = (r1 * r28)
			K[25] = (r20 + D[6][4])
			r20 = fma(r18, r18, r25)
			r25 = (0.0 - W[17][3])
			r18 = (K[25] + r25)
			r25 = fma(r18, r18, r20)
			r20 = sqrt(r25)
			r25 = mn(r20, 3)
			K[15] = (r25 * 0.33333333333333331)
			K[28] = (0.0 - K[8])
			K[18] = (0.0 - K[19])
			K[14] = (0.0 - K[25])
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
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[17] * r8)
			r8 = (K[27] * r5)
			r5 = (r8 * K[33])
			r9 = (K[30] * r7)
			r7 = (r8 * K[13])
			r10 = fma(r6, K[32], r5)
			r5 = (r8 * K[31])
			r11 = fma(r6, K[21], r7)
			r7 = fma(K[20], r9, r10)
			r10 = (0.0 * r8)
			r8 = (0.0 - r6)
			r12 = fma(K[23], r8, r5)
			r5 = fma(K[11], r9, r11)
			r11 = (0.0 + r7)
			r7 = fma(0.0, r6, r10)
			r6 = fma(K[24], r9, r12)
			r12 = (0.0 + r5)
			r5 = (r11 * K[34])
			r10 = (r11 * K[26])
			r8 = fma(0.0, r9, r7)
			r9 = (0.0 + r6)
			r6 = fma(r12, K[9], r5)
			r5 = (r11 * K[29])
			r11 = (r8 + 1.0)
			r8 = fma(r12, K[22], r10)
			r10 = fma(r9, K[12], r6)
			r6 = fma(r12, K[10], r5)
			r12 = fma(r9, K[7], r8)
			r8 = fma(K[8], r11, r10)
			r10 = fma(r9, K[16], r6)
			r6 = fma(K[19], r11, r12)
			r12 = (K[28] + r8)
			r8 = fma(K[25], r11, r10)
			r11 = (K[18] + r6)
			r6 = fma(K[15], r12, K[8])
			r12 = (K[14] + r8)
			r8 = fma(K[15], r11, K[19])
			r11 = (r6 * W[11][1])
			r10 = (r6 * W[10][1])
			r9 = (r6 * W[9][1])
			r5 = (r6 * W[8][1])
			r6 = fma(K[15], r12, K[25])
			r12 = fma(r8, W[11][2], r11)
			r11 = fma(r8, W[10][2], r10)
			r10 = fma(r8, W[9][2], r9)
			r9 = fma(r8, W[8][2], r5)
			r5 = fma(r6, W[11][3], r12)
			r12 = fma(r6, W[10][3], r11)
			r11 = fma(r6, W[9][3], r10)
			r10 = fma(r6, W[8][3], r9)
			r6 = (r5 + W[11][4])
			r5 = (r12 + W[10][4])
			r12 = (r11 + W[9][4])
			r11 = (r10 + W[8][4])
			r2 = r11
			r4 = r12
			r1 = r5
			r3 = r6
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

