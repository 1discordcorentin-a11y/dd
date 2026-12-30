-- oink.industries
-- lua source: lua/zarev/vp/za0094/ew0094_muzzle__in_main_circle.lua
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
			r6 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = mn(0.0, r4)
			r9 = sqrt(r8)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = A.ScaleAttr[1]
			r11 = (r7 + (-0.0))
			r7 = clamp(r11, 0.0, 1.0)
			r11 = sqrt(r10)
			r12 = (r6 > 0.0)
			r6 = (r9 > 0.0)
			r9 = (r11 > 0.0)
			if r12 then
				r11 = rsq(r2)
				r2 = r11
			else
				r2 = 0
			end
			r11 = r2
			if (not r12) then
				r11 = 0
			end
			K[14] = r11
			if r6 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = (r7 + r5)
			r5 = r8
			if r9 then
				r7 = rsq(r10)
				r10 = r7
			else
				r10 = 0
			end
			r7 = r10
			if r12 then
				r10 = (r11 * D[8][1])
				r13 = r10
			else
				r13 = 0
			end
			K[17] = r13
			if r12 then
				r13 = (r11 * D[9][1])
				K[12] = r13
			else
				K[12] = 0
			end
			if r6 then
				r13 = (r8 * D[8][2])
				r10 = r13
			else
				r10 = 0
			end
			K[15] = r10
			if r6 then
				r10 = (r8 * D[9][2])
				r13 = r10
			else
				r13 = 0
			end
			K[30] = r13
			if r12 then
				r13 = (r11 * D[10][1])
				K[14] = r13
			end
			if r6 then
				r13 = (r8 * D[10][2])
				r5 = r13
			end
			K[28] = r5
			if (not r12) then
				K[17] = 0
			end
			if (not r6) then
				K[28] = 0
			end
			if (not r6) then
				K[30] = 0
			end
			if (not r6) then
				K[15] = 0
			end
			if (not r9) then
				r7 = 0
			end
			K[25] = r7
			if r9 then
				r6 = (r7 * D[8][3])
				r12 = r6
			else
				r12 = 0
			end
			K[10] = r12
			if r9 then
				r12 = (r7 * D[9][3])
				K[21] = r12
			else
				K[21] = 0
			end
			if r9 then
				r12 = (r7 * D[10][3])
				K[25] = r12
			end
			if (not r9) then
				K[10] = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[3]
			r12 = (r4 * 2.0)
			r7 = A.RandomAttr[2]
			r6 = floor(r12)
			r12 = (r6 > 0.0)
			r5 = (r12 and 1.0 or 0.0)
			r12 = (r6 < 0.0)
			r6 = (r12 and 1.0 or 0.0)
			r12 = (r9 * 2.0)
			r13 = floor(r12)
			r12 = (r3 + 0)
			r8 = (0.0 - r6)
			r6 = (r5 + r8)
			r8 = (r3 + (-0.31000000238418579))
			r5 = (r7 * 2.0)
			r11 = floor(r5)
			r5 = (r13 > 0.0)
			r10 = (r5 and 1.0 or 0.0)
			r5 = fma(r12, 2.6451612469060861, 0)
			r14 = (r13 < 0.0)
			r13 = (r14 and 1.0 or 0.0)
			r14 = fma(r12, 2.6451612469060861, 0)
			r15 = fma(r12, 2.6451612469060861, 0)
			r12 = fma(r8, 0.14492757128607558, 0.81999999284744263)
			r16 = fma(r8, 0.14492757128607558, 0.81999999284744263)
			r17 = fma(r8, 0.14492757128607558, 0.81999999284744263)
			r8 = (0.0 - r13)
			r13 = (r10 + r8)
			r8 = (r4 + r7)
			r10 = (r7 + r9)
			r18 = (r3 >= 0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = (r3 >= 0.31000000238418579)
			r20 = (r18 and 1.0 or 0.0)
			r18 = fma(r8, 0.5, (-0.5))
			r8 = fma(r10, 0.5, (-0.5))
			r10 = (r11 > 0.0)
			r21 = (r10 and 1.0 or 0.0)
			r10 = (r11 < 0.0)
			r11 = (r10 and 1.0 or 0.0)
			r10 = fma(r19, 0, 0)
			r22 = fma(r19, 0, 0)
			r23 = fma(r19, 0, 0)
			r24 = (0.0 - r20)
			r25 = fma(r19, r24, r19)
			r19 = (r18 * 0)
			r18 = (r8 * 0)
			r8 = A.InitRotateAttr[1]
			r24 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r27 = (0.0 - r11)
			r11 = (r21 + r27)
			r21 = (r4 + r9)
			r27 = (r3 >= 1)
			r3 = (r27 and 1.0 or 0.0)
			r27 = fma(r5, r25, r23)
			r5 = A.ScaleAttr[2]
			r23 = fma(r14, r25, r10)
			r10 = fma(r15, r25, r22)
			r22 = A.ScaleAttr[3]
			r25 = fma(r21, 0.5, (-0.5))
			r21 = fma(r19, 2.0, 0)
			r19 = (0.0 - r3)
			r15 = fma(r20, r19, r20)
			r20 = (r11 * 0)
			r11 = fma(r18, 2.0, 0)
			r18 = (r25 * 0)
			r25 = (r13 * 0)
			r13 = A.ScaleAttr[4]
			r19 = fma(r12, r15, r27)
			r12 = fma(r16, r15, r23)
			r16 = (r21 * r20)
			r23 = fma(r17, r15, r10)
			r17 = (r6 * 0)
			r6 = (r20 * r8)
			r20 = A.LocalVecAttr[1]
			r10 = A.LocalVecAttr[2]
			r15 = A.LocalVecAttr[3]
			r27 = (r25 * r24)
			r14 = fma(r3, 0.92000001668930054, r19)
			r19 = fma(r3, 0.92000001668930054, r12)
			r12 = fma(r16, (-2.0), r21)
			r21 = fma(r3, 0.92000001668930054, r23)
			r3 = A.LocalPosAttr[1]
			r23 = A.LocalPosAttr[2]
			r16 = A.LocalPosAttr[3]
			r28 = (r1 + D[2][4])
			r29 = fma(r18, 2.0, 0)
			r18 = fma(r6, (-2.0), r8)
			r6 = fma(r27, (-2.0), r24)
			r27 = (r11 * r25)
			r25 = (r7 + (-0.5))
			r7 = (r28 * r28)
			r24 = (r29 * r17)
			r8 = (r17 * r26)
			r17 = (r4 + (-0.5))
			r4 = fma(r27, (-2.0), r11)
			r11 = (r7 * 0)
			r7 = fma(r24, (-2.0), r29)
			r24 = fma(r8, (-2.0), r26)
			r8 = fma(r25, 0, r6)
			r25 = fma(r17, 0, r18)
			r17 = (r9 + (-0.5))
			r9 = (r11 * 0.5)
			r18 = (r9 * 0)
			r9 = (r11 * 0.5)
			r6 = (r9 * (-1))
			r9 = (r11 * 0.5)
			r11 = (r9 * 0)
			r9 = fma(r17, 0, r24)
			r17 = fma(r28, r20, r18)
			r18 = fma(r12, r1, r25)
			r25 = fma(r4, r1, r8)
			r4 = fma(r28, r10, r6)
			r6 = (r2 * r14)
			r14 = fma(r7, r1, r9)
			r9 = fma(r17, r13, r3)
			r3 = fma(r28, r15, r11)
			r28 = fma(r4, r13, r23)
			r23 = sin(r18)
			r4 = (r19 * r5)
			r5 = cos(r25)
			r19 = cos(r18)
			r18 = (r9 * D[6][1])
			r11 = sin(r25)
			r25 = (r9 * D[4][1])
			r15 = cos(r14)
			r17 = (r9 * D[5][1])
			K[18] = sin(r14)
			r14 = fma(r3, r13, r16)
			r16 = (r21 * r22)
			K[19] = (r6 * D[3][2])
			r6 = fma(r28, D[6][2], r18)
			r18 = fma(r28, D[4][2], r25)
			r25 = fma(r28, D[5][2], r17)
			K[16] = (r4 * D[3][3])
			K[26] = (r16 * D[3][4])
			r16 = (r23 * r5)
			r4 = (r5 * r19)
			r28 = (r11 * r19)
			r17 = (r23 * r11)
			r22 = fma(r14, D[6][3], r6)
			r6 = fma(r14, D[4][3], r18)
			r18 = fma(r14, D[5][3], r25)
			K[7] = (r5 * r15)
			K[33] = (r19 * r15)
			K[9] = (r23 * r15)
			K[8] = (r11 * r15)
			r15 = (0.0 - r28)
			K[29] = fma(K[18], r16, r15)
			r15 = (0.0 - r16)
			K[31] = fma(K[18], r28, r15)
			K[11] = fma(K[18], r4, r17)
			K[32] = fma(K[18], r17, r4)
			K[23] = (r22 + D[6][4])
			K[13] = (r6 + D[4][4])
			K[24] = (r18 + D[5][4])
			r18 = (0.0 - K[13])
			r6 = (r18 + W[17][1])
			r18 = (0.0 - K[24])
			r22 = (r18 + W[17][2])
			r18 = (0.0 - K[23])
			r4 = (r18 + W[17][3])
			r18 = (r6 * r6)
			r17 = fma(r22, r22, r18)
			r18 = fma(r4, r4, r17)
			r17 = rsq(r18)
			r18 = (r6 * r17)
			r6 = (r22 * r17)
			r22 = (r4 * r17)
			K[22] = (r18 * (-0.10000000149011612))
			K[27] = (r6 * (-0.10000000149011612))
			K[20] = (r22 * (-0.10000000149011612))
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
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[26] * r7)
			r7 = (K[16] * r8)
			r8 = (K[19] * r6)
			r6 = (0.0 - r7)
			r9 = (K[18] * r6)
			r6 = (K[33] * r7)
			r10 = (K[9] * r7)
			r11 = (0.0 * r7)
			r7 = fma(K[7], r8, r9)
			r9 = fma(K[11], r8, r6)
			r6 = fma(K[29], r8, r10)
			r10 = fma(0.0, r8, r11)
			r11 = fma(K[8], r5, r7)
			r7 = fma(K[31], r5, r9)
			r9 = fma(K[32], r5, r6)
			r6 = fma(0.0, r5, r10)
			r10 = (0.0 + r11)
			r11 = (0.0 + r7)
			r7 = (0.0 + r9)
			r9 = (r10 * K[17])
			r5 = (r10 * K[12])
			r8 = (r10 * K[14])
			r10 = fma(r11, K[15], r9)
			r9 = fma(r11, K[30], r5)
			r5 = fma(r11, K[28], r8)
			r11 = fma(r7, K[10], r10)
			r10 = (r6 + 1.0)
			r6 = fma(r7, K[21], r9)
			r9 = fma(r7, K[25], r5)
			r5 = fma(K[13], r10, r11)
			r11 = fma(K[24], r10, r6)
			r6 = fma(K[23], r10, r9)
			r9 = (r5 + K[22])
			r5 = (r11 + K[27])
			r11 = (r6 + K[20])
			r6 = (r9 * W[11][1])
			r10 = (r9 * W[10][1])
			r7 = (r9 * W[9][1])
			r8 = (r9 * W[8][1])
			r9 = fma(r5, W[11][2], r6)
			r6 = fma(r5, W[10][2], r10)
			r10 = fma(r5, W[9][2], r7)
			r7 = fma(r5, W[8][2], r8)
			r5 = fma(r11, W[11][3], r9)
			r9 = fma(r11, W[10][3], r6)
			r6 = fma(r11, W[9][3], r10)
			r10 = fma(r11, W[8][3], r7)
			r7 = (r5 + W[11][4])
			r5 = (r9 + W[10][4])
			r9 = (r6 + W[9][4])
			r6 = (r10 + W[8][4])
			r2 = r6
			r3 = r9
			r1 = r5
			r4 = r7
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

