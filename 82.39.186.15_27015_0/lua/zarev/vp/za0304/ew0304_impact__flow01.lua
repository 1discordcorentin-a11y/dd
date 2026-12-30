-- oink.industries
-- lua source: lua/zarev/vp/za0304/ew0304_impact__flow01.lua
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
			r8 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r6)
			r9 = (r7 > 0.0)
			r7 = sqrt(r8)
			r10 = (r5 > 0.0)
			r5 = A.ScaleAttr[1]
			r11 = mn(0.0, r4)
			r12 = D[10][3]
			if r9 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = (r7 > 0.0)
			r7 = r2
			if r10 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r9) then
				r7 = 0
			end
			K[17] = r7
			r6 = (r11 + (-0.0))
			r11 = clamp(r6, 0.0, 1.0)
			if (not r9) then
				r12 = 0
			end
			K[30] = r12
			if (not r10) then
				r2 = 0
			end
			K[11] = r2
			if r13 then
				r12 = rsq(r8)
				r8 = r12
			else
				r8 = 0
			end
			r12 = r8
			if r9 then
				r8 = (r7 * D[8][1])
				K[30] = r8
			end
			if r9 then
				r8 = (r7 * D[9][1])
				K[16] = r8
			else
				K[16] = 0
			end
			if r10 then
				r8 = (r2 * D[8][2])
				r6 = r8
			else
				r6 = 0
			end
			K[8] = r6
			if r10 then
				r6 = (r2 * D[9][2])
				r8 = r6
			else
				r8 = 0
			end
			r6 = (r11 + r5)
			K[18] = r8
			if r9 then
				r9 = (r7 * D[10][1])
				K[17] = r9
			end
			if r10 then
				r9 = (r2 * D[10][2])
				K[11] = r9
			end
			if (not r10) then
				K[18] = 0
			end
			if (not r10) then
				K[8] = 0
			end
			if (not r13) then
				r12 = 0
			end
			K[25] = r12
			if r13 then
				r10 = (r12 * D[8][3])
				K[29] = r10
			else
				K[29] = 0
			end
			if r13 then
				r10 = (r12 * D[9][3])
				K[28] = r10
			else
				K[28] = 0
			end
			if r13 then
				r13 = (r12 * D[10][3])
				K[25] = r13
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[2]
			r12 = A.RandomAttr[3]
			r10 = (r3 + 0)
			r9 = (r3 >= 0)
			r2 = (r9 and 1.0 or 0.0)
			r9 = (r13 * 2.0)
			r7 = (r3 >= 0.18999999761581421)
			r8 = (r7 and 1.0 or 0.0)
			r7 = fma(r10, 3.1052630588288443, 0)
			r11 = floor(r9)
			r9 = fma(r10, 3.1052630588288443, 0)
			r5 = fma(r10, 3.1052630588288443, 0)
			r10 = (r12 * 2.0)
			r14 = floor(r10)
			r10 = fma(r2, 0, 0)
			r15 = fma(r2, 0, 0)
			r16 = fma(r2, 0, 0)
			r17 = (0.0 - r8)
			r18 = fma(r2, r17, r2)
			r17 = (r4 * 2.0)
			r2 = floor(r17)
			r17 = (r11 < 0.0)
			r19 = (r17 and 1.0 or 0.0)
			r17 = (r4 + r13)
			r20 = (r11 > 0.0)
			r11 = (r20 and 1.0 or 0.0)
			r20 = fma(r7, r18, r15)
			r7 = (r3 + (-0.61000001430511475))
			r15 = (r14 < 0.0)
			r21 = (r15 and 1.0 or 0.0)
			r15 = (r13 + r12)
			r22 = (r14 > 0.0)
			r14 = (r22 and 1.0 or 0.0)
			r22 = (0.0 - r19)
			r19 = (r22 + r11)
			r11 = (r4 + r12)
			r22 = (r2 < 0.0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = fma(r17, 0.5, (-0.5))
			r17 = (r2 > 0.0)
			r2 = (r17 and 1.0 or 0.0)
			r17 = (0.0 - r21)
			r21 = (r17 + r14)
			r17 = fma(0.17948716773083886, r7, 0.93000000715255737)
			r14 = A.InitRotateAttr[1]
			r24 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r26 = fma(0.17948716773083886, r7, 0.93000000715255737)
			r27 = fma(0.17948716773083886, r7, 0.93000000715255737)
			r7 = (0.0 - r23)
			r23 = (r7 + r2)
			r2 = fma(r15, 0.5, (-0.5))
			r15 = fma(r11, 0.5, (-0.5))
			r11 = (r22 * 0)
			r22 = (r3 + (-0.18999999761581421))
			r7 = (r3 >= 0.61000001430511475)
			r28 = (r7 and 1.0 or 0.0)
			r7 = (r19 * 0)
			r19 = (r2 * 0)
			r2 = (r15 * 0)
			r15 = fma(r11, 2.0, 0)
			r11 = fma(0.80952385682908135, r22, 0.5899999737739563)
			r29 = (r3 >= 1)
			r3 = (r29 and 1.0 or 0.0)
			r29 = (0.0 - r28)
			r30 = fma(r8, r29, r8)
			r29 = fma(0.80952385682908135, r22, 0.5899999737739563)
			r8 = fma(0.80952385682908135, r22, 0.5899999737739563)
			r22 = (r21 * 0)
			r21 = fma(r19, 2.0, 0)
			r19 = fma(r2, 2.0, 0)
			r2 = (r15 * r7)
			r31 = fma(r9, r18, r10)
			r9 = fma(r5, r18, r16)
			r18 = fma(r11, r30, r20)
			r20 = (0.0 - r3)
			r11 = fma(r28, r20, r28)
			r20 = (r23 * 0)
			r23 = fma(r2, (-2.0), r15)
			r2 = fma(r29, r30, r31)
			r31 = fma(r8, r30, r9)
			r30 = (r7 * r14)
			r7 = fma(r17, r11, r18)
			r17 = A.ScaleAttr[3]
			r18 = (r20 * r25)
			r8 = (r21 * r22)
			r9 = (r22 * r24)
			r22 = (r12 + (-0.5))
			r12 = fma(r30, (-2.0), r14)
			r14 = (r4 + (-0.5))
			r4 = fma(r18, (-2.0), r25)
			r25 = fma(r9, (-2.0), r24)
			r24 = (r19 * r20)
			r20 = (r13 + (-0.5))
			r13 = fma(r22, 0, r4)
			r22 = fma(r26, r11, r2)
			r2 = A.ScaleAttr[2]
			r26 = fma(r27, r11, r31)
			r31 = fma(r14, 0, r12)
			r14 = fma(r8, (-2.0), r21)
			r21 = fma(r24, (-2.0), r19)
			r24 = A.ScaleAttr[4]
			r19 = fma(r20, 0, r25)
			r20 = fma(r3, 1, r7)
			r7 = fma(r3, 1, r26)
			r26 = fma(r3, 1, r22)
			r3 = fma(r23, r1, r31)
			r23 = fma(r21, r1, r13)
			r21 = fma(r14, r1, r19)
			r14 = A.LocalVecAttr[1]
			r19 = A.LocalVecAttr[2]
			r13 = A.LocalVecAttr[3]
			r31 = (r6 * r20)
			r20 = A.LocalPosAttr[1]
			r6 = A.LocalPosAttr[2]
			r22 = A.LocalPosAttr[3]
			r25 = (r1 + D[2][4])
			r1 = (r7 * r17)
			r7 = sin(r21)
			r17 = cos(r21)
			K[9] = (r1 * D[3][4])
			r1 = sin(r3)
			r21 = cos(r3)
			r3 = cos(r23)
			K[24] = sin(r23)
			r23 = (r26 * r2)
			K[23] = (r31 * D[3][2])
			r31 = ((-0.15200313166341733) * r25)
			r26 = exp2(r31)
			r31 = fma((-9.4912190572137671), r26, 9.4912190572137671)
			r26 = (0.0 - r31)
			r31 = (r26 + r25)
			r26 = (r31 * 9.9999976158147774)
			r31 = (r26 * 0)
			r26 = (r31 * 0)
			r2 = (r31 * (-1))
			r8 = (r31 * 0)
			r31 = ((-0.15200313166341733) * r25)
			r25 = exp2(r31)
			r31 = fma(r25, (-9.9999976158147774), 9.9999976158147774)
			K[12] = (r23 * D[3][3])
			K[13] = (r3 * r17)
			r23 = fma(r31, r14, r26)
			r26 = (r7 * r1)
			K[10] = (r3 * r21)
			r14 = (r21 * r17)
			r25 = fma(r31, r19, r2)
			r2 = (r1 * r17)
			r17 = (r7 * r21)
			K[15] = fma(K[24], r14, r26)
			r21 = (r7 * r3)
			K[22] = (r1 * r3)
			r1 = fma(r31, r13, r8)
			r31 = (0.0 - r2)
			r8 = fma(K[24], r17, r31)
			r31 = fma(r23, r24, r20)
			K[20] = (0.0 - r21)
			r21 = (0.0 - r17)
			K[7] = fma(K[24], r2, r21)
			r21 = fma(r25, r24, r6)
			r25 = fma(K[24], r26, r14)
			K[27] = (0.0 - r8)
			r8 = (r31 * D[4][1])
			r14 = (r31 * D[6][1])
			r26 = (r31 * D[5][1])
			r31 = fma(r1, r24, r22)
			K[14] = (0.0 - r25)
			r25 = fma(r21, D[4][2], r8)
			r8 = fma(r21, D[5][2], r26)
			r26 = fma(r31, D[4][3], r25)
			r25 = fma(r21, D[6][2], r14)
			r21 = fma(r31, D[5][3], r8)
			K[26] = (r26 + D[4][4])
			r26 = fma(r31, D[6][3], r25)
			K[21] = (r21 + D[5][4])
			K[19] = (r26 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[9] * r7)
			r7 = (K[23] * r8)
			r8 = (0.0 - r6)
			r9 = (K[24] * r8)
			r8 = fma(r7, K[13], r9)
			r9 = (K[12] * r5)
			r5 = (K[10] * r6)
			r10 = fma(r7, K[15], r5)
			r5 = fma(r9, K[20], r8)
			r8 = (K[22] * r6)
			r11 = fma(r9, K[27], r10)
			r10 = (0.0 + r5)
			r5 = (0.0 * r6)
			r6 = fma(r7, K[7], r8)
			r8 = (0.0 + r11)
			r11 = (r10 * K[30])
			r12 = fma(0.0, r7, r5)
			r7 = fma(r9, K[14], r6)
			r6 = (r10 * K[16])
			r5 = fma(r8, K[8], r11)
			r11 = (0.0 - r9)
			r9 = fma(0.0, r11, r12)
			r12 = (0.0 + r7)
			r7 = (r10 * K[17])
			r10 = fma(r8, K[18], r6)
			r6 = fma(r12, K[29], r5)
			r5 = (r9 + 1.0)
			r9 = fma(r8, K[11], r7)
			r8 = fma(r12, K[28], r10)
			r10 = fma(K[26], r5, r6)
			r6 = fma(r12, K[25], r9)
			r12 = fma(K[21], r5, r8)
			r8 = (r10 * W[0][1])
			r9 = (r10 * W[1][1])
			r7 = fma(K[19], r5, r6)
			r5 = (r10 * W[2][1])
			r6 = (r10 * W[9][1])
			r11 = fma(r12, W[0][2], r8)
			r8 = fma(r12, W[1][2], r9)
			r9 = (r10 * W[3][1])
			r13 = fma(r12, W[2][2], r5)
			r5 = fma(r12, W[9][2], r6)
			r6 = fma(r7, W[0][3], r11)
			r11 = fma(r7, W[1][3], r8)
			r8 = fma(r12, W[3][2], r9)
			r9 = fma(r7, W[2][3], r13)
			r13 = fma(r7, W[9][3], r5)
			r5 = (r6 + W[0][4])
			r6 = (r11 + W[1][4])
			r11 = fma(r7, W[3][3], r8)
			r8 = (r9 + W[2][4])
			r9 = (r13 + W[9][4])
			r13 = (r5 * W[7][1])
			r14 = (r5 * W[6][1])
			r5 = (r11 + W[3][4])
			r11 = (r8 + 0.10000000149011612)
			r8 = fma(r6, W[7][2], r13)
			r13 = fma(r6, W[6][2], r14)
			r14 = (r10 * W[8][1])
			r6 = (r10 * W[11][1])
			r10 = fma(r11, W[7][3], r8)
			r8 = fma(r11, W[6][3], r13)
			r11 = fma(r12, W[8][2], r14)
			r14 = fma(r12, W[11][2], r6)
			r6 = fma(r5, W[7][4], r10)
			r10 = fma(r5, W[6][4], r8)
			r5 = (1.0 / r6)
			r6 = fma(r7, W[8][3], r11)
			r11 = fma(r7, W[11][3], r14)
			r7 = (r6 + W[8][4])
			r6 = (r11 + W[11][4])
			r11 = (r10 * r5)
			r10 = (r11 * r6)
			r3 = r7
			r2 = r9
			r1 = r10
			r4 = r6
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

