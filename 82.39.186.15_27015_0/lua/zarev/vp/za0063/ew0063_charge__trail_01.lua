-- oink.industries
-- lua source: lua/zarev/vp/za0063/ew0063_charge__trail_01.lua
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
			r9 = A.ScaleAttr[1]
			r10 = sqrt(r8)
			r11 = (r6 > 0.0)
			r6 = (r2 > 0.0)
			r2 = (r10 > 0.0)
			r10 = r9
			if r11 then
				r12 = rsq(r4)
				r4 = r12
			else
				r4 = 0
			end
			r12 = mn(0.0, r5)
			r13 = r4
			if r6 then
				r4 = rsq(r7)
				r7 = r4
			else
				r7 = 0
			end
			r4 = r7
			if (not r11) then
				r13 = 0
			end
			K[34] = r13
			if r2 then
				r14 = rsq(r8)
				r8 = r14
			else
				r8 = 0
			end
			r14 = (r12 + (-0.0))
			r12 = clamp(r14, 0.0, 1.0)
			r14 = r8
			if r11 then
				r15 = (r13 * D[9][1])
				K[28] = r15
			else
				K[28] = 0
			end
			if r6 then
				r15 = (r7 * D[8][2])
				r16 = r15
			else
				r16 = 0
			end
			K[31] = r16
			if r6 then
				r16 = (r7 * D[9][2])
				r15 = r16
			else
				r15 = 0
			end
			K[27] = r15
			if r6 then
				r15 = (r7 * D[10][2])
				r4 = r15
			end
			K[9] = r4
			if (not r6) then
				K[9] = 0
			end
			r4 = (r12 + r9)
			if r11 then
				r12 = (r13 * D[8][1])
				r10 = r12
			end
			K[18] = r10
			if r11 then
				r10 = (r13 * D[10][1])
				K[34] = r10
			end
			if (not r11) then
				K[18] = 0
			end
			if (not r6) then
				K[27] = 0
			end
			if (not r6) then
				K[31] = 0
			end
			if r2 then
				r6 = (r8 * D[8][3])
				r11 = r6
			else
				r11 = 0
			end
			K[26] = r11
			if r2 then
				r11 = (r8 * D[9][3])
				r6 = r11
			else
				r6 = 0
			end
			K[12] = r6
			if r2 then
				r6 = (r8 * D[10][3])
				r14 = r6
			end
			K[15] = r14
			if (not r2) then
				K[15] = 0
			end
			if (not r2) then
				K[12] = 0
			end
			if (not r2) then
				K[26] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r14 = A.RandomAttr[3]
			r6 = (r5 * 2.0)
			r8 = floor(r6)
			r6 = (r3 + 0)
			r11 = (r5 + r2)
			r10 = (r2 * 2.0)
			r13 = floor(r10)
			r10 = (r2 + r14)
			r12 = (r5 + r14)
			r9 = (r14 * 2.0)
			r15 = fma(r11, 0.5, (-0.5))
			r11 = fma(r10, 0.5, (-0.5))
			r10 = fma(r12, 0.5, (-0.5))
			r12 = floor(r9)
			r9 = (r8 > 0.0)
			r7 = (r9 and 1.0 or 0.0)
			r9 = (r15 * 0)
			r15 = (r11 * 0)
			r11 = (r8 < 0.0)
			r8 = (r11 and 1.0 or 0.0)
			r11 = (r10 * 0)
			r10 = (r13 > 0.0)
			r16 = (r10 and 1.0 or 0.0)
			r10 = (0.0 - r8)
			r8 = (r7 + r10)
			r10 = (r13 < 0.0)
			r13 = (r10 and 1.0 or 0.0)
			r10 = (r12 > 0.0)
			r7 = (r10 and 1.0 or 0.0)
			r10 = (r12 < 0.0)
			r12 = (r10 and 1.0 or 0.0)
			r10 = fma(r6, (-0.17000001668930054), 1)
			r17 = fma(r6, (-0.17000001668930054), 1)
			r18 = (0.0 - r13)
			r13 = (r16 + r18)
			r18 = (r3 >= 0)
			r16 = (r18 and 1.0 or 0.0)
			r18 = (r3 >= 1)
			r3 = (r18 and 1.0 or 0.0)
			r18 = A.ScaleAttr[3]
			r19 = fma(r6, (-0.17000001668930054), 1)
			r6 = fma(r16, (-1), 1)
			r20 = fma(r16, (-1), 1)
			r21 = A.ScaleAttr[2]
			r22 = (0.0 - r3)
			r23 = fma(r16, r22, r16)
			r22 = fma(r16, (-1), 1)
			r16 = (0.0 - r12)
			r12 = (r7 + r16)
			r16 = fma(r9, 2.0, 0)
			r9 = fma(r15, 2.0, 0)
			r15 = fma(r11, 2.0, 0)
			r11 = A.InitRotateAttr[1]
			r7 = A.InitRotateAttr[2]
			r24 = A.InitRotateAttr[3]
			r25 = fma(r10, r23, r20)
			r10 = fma(r17, r23, r6)
			r17 = fma(r19, r23, r22)
			r23 = (r13 * 0)
			r13 = (r12 * 0)
			r12 = fma(r3, 0.82999998331069946, r25)
			r25 = A.ScaleAttr[4]
			r19 = fma(r3, 0.82999998331069946, r17)
			r17 = fma(r3, 0.82999998331069946, r10)
			r10 = (r8 * 0)
			r8 = (r1 + D[2][4])
			r3 = (r4 * r12)
			r12 = A.LocalVecAttr[1]
			r4 = A.LocalVecAttr[2]
			r22 = A.LocalVecAttr[3]
			r6 = (r19 * r18)
			r18 = A.LocalPosAttr[1]
			r19 = A.LocalPosAttr[2]
			r20 = A.LocalPosAttr[3]
			r26 = (r16 * r23)
			r27 = (r17 * r21)
			r17 = (r15 * r10)
			r21 = (r14 + (-0.5))
			r14 = (r8 * r8)
			r28 = (r10 * r24)
			r10 = fma(r26, (-2.0), r16)
			r16 = (r9 * r13)
			r26 = (r23 * r11)
			r23 = (r13 * r7)
			r13 = (r14 * 0)
			r14 = fma(r28, (-2.0), r24)
			r28 = (r2 + (-0.5))
			r2 = fma(r16, (-2.0), r9)
			r9 = fma(r17, (-2.0), r15)
			r17 = fma(r26, (-2.0), r11)
			r26 = fma(r23, (-2.0), r7)
			r23 = (r5 + (-0.5))
			r5 = (r13 * 0.5)
			r7 = (r5 * 0)
			r5 = (r13 * 0.5)
			r11 = (r5 * (-1))
			r5 = (r13 * 0.5)
			r13 = (r5 * 0)
			r5 = fma(r23, 6.2831854820251465, r17)
			r23 = fma(r21, 6.2831854820251465, r14)
			r21 = fma(r28, 6.2831854820251465, r26)
			K[10] = (r3 * D[3][2])
			K[11] = (r6 * D[3][4])
			r6 = fma(r8, r12, r7)
			r7 = fma(r10, r1, r5)
			r10 = fma(r9, r1, r23)
			r9 = fma(r2, r1, r21)
			r2 = fma(r8, r4, r11)
			r4 = fma(r6, r25, r18)
			r6 = fma(r8, r22, r13)
			r13 = cos(r10)
			r22 = sin(r10)
			r10 = fma(r2, r25, r19)
			r2 = cos(r7)
			r19 = sin(r7)
			r7 = (r4 * D[4][1])
			r8 = cos(r9)
			r18 = fma(r6, r25, r20)
			K[23] = sin(r9)
			K[7] = (r27 * D[3][3])
			r27 = (r4 * D[6][1])
			r9 = (r4 * D[5][1])
			r4 = fma(r10, D[4][2], r7)
			r7 = fma(r10, D[6][2], r27)
			r27 = (r22 * r2)
			r25 = (r13 * r19)
			r6 = (r22 * r19)
			K[13] = (r22 * r8)
			r22 = (r13 * r2)
			r20 = fma(r10, D[5][2], r9)
			r9 = fma(r18, D[4][3], r4)
			r4 = (0.0 - r27)
			K[25] = fma(K[23], r25, r4)
			K[19] = (r13 * r8)
			K[32] = (r19 * r8)
			K[21] = (r2 * r8)
			K[20] = fma(K[23], r6, r22)
			r2 = fma(r18, D[5][3], r20)
			K[17] = (r9 + D[4][4])
			K[16] = fma(K[23], r22, r6)
			r22 = fma(r18, D[6][3], r7)
			K[29] = (r2 + D[5][4])
			r2 = (0.0 - W[17][1])
			r7 = (K[17] + r2)
			r2 = (0.0 - r25)
			K[24] = fma(K[23], r27, r2)
			r27 = (0.0 - W[17][2])
			r2 = (K[29] + r27)
			r27 = (r7 * r7)
			K[33] = (r22 + D[6][4])
			r22 = fma(r2, r2, r27)
			r27 = (0.0 - W[17][3])
			r2 = (K[33] + r27)
			r27 = fma(r2, r2, r22)
			r2 = sqrt(r27)
			r27 = mn(r2, 3)
			K[14] = (r27 * 0.33333333333333331)
			K[30] = (0.0 - K[17])
			K[22] = (0.0 - K[29])
			K[8] = (0.0 - K[33])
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
			r6 = (K[10] * r8)
			r8 = (K[11] * r7)
			r7 = (K[7] * r5)
			r5 = (r7 * K[25])
			r9 = (r7 * K[20])
			r10 = fma(r6, K[19], r5)
			r5 = (r7 * K[32])
			r11 = fma(r6, K[13], r9)
			r9 = fma(r8, K[16], r10)
			r10 = (0.0 - r6)
			r12 = fma(K[23], r10, r5)
			r5 = fma(r8, K[24], r11)
			r11 = (0.0 * r7)
			r7 = (0.0 + r9)
			r9 = fma(r8, K[21], r12)
			r12 = (0.0 + r5)
			r5 = fma(0.0, r6, r11)
			r11 = (r7 * K[18])
			r6 = (r7 * K[28])
			r10 = (0.0 + r9)
			r9 = fma(0.0, r8, r5)
			r5 = fma(r12, K[31], r11)
			r11 = (r7 * K[34])
			r7 = fma(r12, K[27], r6)
			r6 = (r9 + 1.0)
			r9 = fma(r10, K[26], r5)
			r5 = fma(r12, K[9], r11)
			r12 = fma(r10, K[12], r7)
			r7 = fma(K[17], r6, r9)
			r9 = fma(r10, K[15], r5)
			r10 = fma(K[29], r6, r12)
			r12 = (K[30] + r7)
			r7 = fma(K[33], r6, r9)
			r6 = (K[22] + r10)
			r10 = fma(K[14], r12, K[17])
			r12 = (K[8] + r7)
			r7 = fma(K[14], r6, K[29])
			r6 = (r10 * W[11][1])
			r9 = (r10 * W[9][1])
			r5 = (r10 * W[10][1])
			r11 = (r10 * W[8][1])
			r10 = fma(K[14], r12, K[33])
			r12 = fma(r7, W[11][2], r6)
			r6 = fma(r7, W[9][2], r9)
			r9 = fma(r7, W[10][2], r5)
			r5 = fma(r7, W[8][2], r11)
			r7 = fma(r10, W[11][3], r12)
			r12 = fma(r10, W[9][3], r6)
			r6 = fma(r10, W[10][3], r9)
			r9 = fma(r10, W[8][3], r5)
			r5 = (r7 + W[11][4])
			r7 = (r12 + W[9][4])
			r12 = (r6 + W[10][4])
			r6 = (r9 + W[8][4])
			r2 = r6
			r4 = r7
			r1 = r12
			r3 = r5
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

