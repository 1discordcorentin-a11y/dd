-- oink.industries
-- lua source: lua/zarev/vp/za0076/ew0076_muzzle__ring_omote.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30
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
			r1 = (D[8][1] * D[8][1])
			r4 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r1)
			r1 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r4)
			r4 = fma(D[10][2], D[10][2], r1)
			r1 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r1)
			r7 = mn(0.0, r2)
			r8 = sqrt(r5)
			r9 = fma(D[10][3], D[10][3], r4)
			r4 = A.ScaleAttr[1]
			r10 = (r7 + (-0.0))
			r7 = clamp(r10, 0.0, 1.0)
			r10 = sqrt(r9)
			r11 = (r6 > 0.0)
			r12 = (r8 > 0.0)
			r13 = (r10 > 0.0)
			r14 = r6
			r6 = r8
			r8 = r5
			r15 = r1
			r16 = r10
			if r11 then
				r10 = rsq(r1)
				r1 = r10
			else
				r1 = 0
			end
			r10 = (r7 + r4)
			r4 = r1
			if r12 then
				r1 = rsq(r5)
				r14 = r1
			end
			r1 = r14
			if (not r11) then
				r4 = 0
			end
			K[50] = r4
			if r13 then
				r5 = rsq(r9)
				r6 = r5
			end
			if r11 then
				r5 = (r4 * D[8][1])
				K[12] = r5
			else
				K[12] = 0
			end
			if r11 then
				r5 = (r4 * D[9][1])
				K[25] = r5
			else
				K[25] = 0
			end
			if r12 then
				r5 = (r14 * D[8][2])
				r9 = r5
			else
				r9 = 0
			end
			K[30] = r9
			if r12 then
				r9 = (r14 * D[9][2])
				r5 = r9
			else
				r5 = 0
			end
			K[10] = r5
			if r11 then
				r11 = (r4 * D[10][1])
				K[50] = r11
			end
			if r12 then
				r11 = (r14 * D[10][2])
				r1 = r11
			end
			K[9] = r1
			if (not r12) then
				K[9] = 0
			end
			if (not r12) then
				K[10] = 0
			end
			if (not r12) then
				K[30] = 0
			end
			if (not r13) then
				r8 = 0
			end
			K[19] = r8
			if (not r13) then
				r15 = 0
			end
			K[27] = r15
			if (not r13) then
				r16 = 0
			end
			K[11] = r16
			if r13 then
				r16 = (r6 * D[8][3])
				K[11] = r16
			end
			if r13 then
				r16 = (r6 * D[9][3])
				K[27] = r16
			end
			if r13 then
				r13 = (r6 * D[10][3])
				K[19] = r13
			end
			r13 = (1.0 / r3)
			r3 = (K[5] * r13)
			r13 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r16 = (r2 + r13)
			r15 = (r3 >= 0.18999999761581421)
			r8 = (r15 and 1.0 or 0.0)
			r15 = (r13 + r6)
			r12 = (r2 + r6)
			r1 = fma(r16, 0.5, (-0.5))
			r16 = fma(r15, 0.5, (-0.5))
			r15 = fma(r12, 0.5, (-0.5))
			r12 = (r16 * 0)
			r16 = (r15 * 0)
			r15 = (r2 * 2.0)
			r11 = floor(r15)
			r15 = (r11 < 0.0)
			r14 = (r15 and 1.0 or 0.0)
			r15 = (r3 + 0)
			r4 = (r11 > 0.0)
			r11 = (r4 and 1.0 or 0.0)
			r4 = (r3 + (-0.18999999761581421))
			r5 = fma(r15, 11.105262745120184, 1)
			r9 = (0.0 - r14)
			r14 = (r9 + r11)
			r11 = (r13 * 2.0)
			r9 = fma(r15, 6.7894735686336514, 0)
			r7 = floor(r11)
			r11 = fma(2.5238104226096874, r4, 3.1099998950958252)
			r17 = fma(3.5714284295127561, r4, 1.2899999618530273)
			r18 = fma(2.5238104226096874, r4, 3.1099998950958252)
			r4 = (r6 * 2.0)
			r19 = fma(r15, 11.105262745120184, 1)
			r15 = floor(r4)
			r4 = (r3 >= 0)
			r20 = (r4 and 1.0 or 0.0)
			r4 = (r14 * 0)
			r14 = (r3 + (-0.40000000596046448))
			r21 = fma(r20, 0, 0)
			r22 = (r7 < 0.0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = fma(r20, (-1), 1)
			r24 = (r7 > 0.0)
			r7 = (r24 and 1.0 or 0.0)
			r24 = fma(r20, (-1), 1)
			r25 = (r15 < 0.0)
			r26 = (r25 and 1.0 or 0.0)
			r25 = fma(r14, 1.283332916928658, 3.6400001049041748)
			r27 = (r15 > 0.0)
			r15 = (r27 and 1.0 or 0.0)
			r27 = fma(r14, (-0.49999992549419331), 2.0399999618530273)
			r28 = fma(r14, 1.283332916928658, 3.6400001049041748)
			r14 = (0.0 - r23)
			r23 = (r14 + r7)
			r14 = (r1 * 0)
			r1 = (0.0 - r26)
			r26 = (r1 + r15)
			r15 = A.InitRotateAttr[1]
			r1 = A.InitRotateAttr[2]
			r7 = A.InitRotateAttr[3]
			r29 = (0.0 - r8)
			r30 = fma(r20, r29, r20)
			r29 = (r3 >= 0.40000000596046448)
			r20 = (r29 and 1.0 or 0.0)
			r29 = (r23 * 0)
			r23 = (r3 >= 1)
			r3 = (r23 and 1.0 or 0.0)
			r23 = fma(r14, 2.0, 0)
			r14 = fma(r5, r30, r22)
			r22 = (0.0 - r20)
			r5 = fma(r8, r22, r8)
			r8 = fma(r9, r30, r21)
			r21 = fma(r19, r30, r24)
			r30 = (0.0 - r3)
			r19 = fma(r20, r30, r20)
			r20 = (r23 * r29)
			r30 = (r26 * 0)
			r26 = fma(r11, r5, r14)
			r11 = fma(r17, r5, r8)
			r8 = fma(r18, r5, r21)
			r18 = fma(r12, 2.0, 0)
			r12 = fma(r25, r19, r26)
			r25 = fma(r27, r19, r11)
			r27 = fma(r16, 2.0, 0)
			r16 = (r29 * r15)
			r29 = (r30 * r1)
			r11 = (r4 * r7)
			r26 = fma(r28, r19, r8)
			r28 = (r18 * r30)
			r30 = fma(r16, (-2.0), r15)
			r16 = A.ScaleAttr[2]
			r15 = fma(r29, (-2.0), r1)
			r29 = fma(r11, (-2.0), r7)
			r7 = (r2 + (-0.5))
			r2 = (r13 + (-0.5))
			r13 = fma(r20, (-2.0), r23)
			r23 = A.ScaleAttr[3]
			r20 = (r27 * r4)
			r4 = (r6 + (-0.5))
			r6 = fma(r28, (-2.0), r18)
			r28 = fma(r7, 0, r30)
			r30 = fma(r2, 0, r15)
			r15 = fma(r20, (-2.0), r27)
			r27 = fma(r4, 0, r29)
			r4 = fma(r3, 1.7400000095367432, r25)
			r25 = (K[5] + D[2][4])
			r29 = fma(r13, K[5], r28)
			r28 = fma(r6, K[5], r30)
			r6 = fma(r3, 4.4099998474121094, r12)
			r12 = fma(r15, K[5], r27)
			r15 = A.ScaleAttr[4]
			r27 = fma(r3, 4.4099998474121094, r26)
			r26 = (r4 * r16)
			K[26] = A.LocalVecAttr[1]
			K[18] = A.LocalVecAttr[2]
			K[21] = A.LocalVecAttr[3]
			r4 = (r10 * r6)
			r10 = cos(r29)
			r6 = sin(r29)
			r29 = cos(r12)
			K[35] = (r26 * D[3][3])
			r26 = sin(r12)
			r12 = (r27 * r23)
			r27 = cos(r28)
			r23 = sin(r28)
			K[43] = (r4 * D[3][2])
			K[48] = (r12 * D[3][4])
			r12 = (r25 * (-0.15200313166341733))
			r4 = exp2(r12)
			r12 = fma((-9.4912190572137671), r4, 9.4912190572137671)
			r4 = (0.0 - r12)
			r12 = (r25 + r4)
			r4 = (r12 * 9.9999976158147774)
			r12 = (r4 * 0)
			r4 = (r12 * 0)
			r28 = (r12 * (-1))
			r16 = (r12 * 0)
			r12 = (r25 * (-0.15200313166341733))
			r25 = exp2(r12)
			r12 = fma(r25, (-9.9999976158147774), 9.9999976158147774)
			r25 = A.LocalPosAttr[1]
			r3 = A.LocalPosAttr[2]
			r30 = A.LocalPosAttr[3]
			K[24] = (0.0 - r26)
			K[32] = (r29 * r27)
			K[38] = (r29 * r10)
			r13 = (r10 * r23)
			r20 = (r10 * r27)
			r10 = (r6 * r23)
			r2 = (r6 * r27)
			r27 = fma(r12, K[26], r4)
			K[46] = (r29 * r23)
			K[45] = fma(r26, r20, r10)
			K[37] = (r29 * r6)
			r29 = (0.0 - r13)
			K[36] = fma(r26, r2, r29)
			r29 = (0.0 - r2)
			K[49] = fma(r26, r13, r29)
			r29 = fma(r12, K[21], r16)
			r16 = fma(r12, K[18], r28)
			K[47] = fma(r26, r10, r20)
			r26 = fma(r27, r15, r25)
			r25 = fma(r16, r15, r3)
			r3 = fma(r29, r15, r30)
			r15 = (r26 * D[4][1])
			r30 = (r26 * D[6][1])
			r10 = (r26 * D[5][1])
			r26 = fma(r25, D[4][2], r15)
			r15 = fma(r25, D[5][2], r10)
			r10 = fma(r25, D[6][2], r30)
			r25 = fma(r3, D[4][3], r26)
			r26 = fma(r3, D[5][3], r15)
			r15 = fma(r3, D[6][3], r10)
			K[20] = (r25 + D[4][4])
			K[33] = (r26 + D[5][4])
			r26 = (K[5] < 0.0010000000474974513)
			K[28] = (r15 + D[6][4])
			K[44] = (0.0 - K[20])
			r15 = (K[5] * (-0.15200313166341733))
			r25 = exp2(r15)
			r15 = fma((-9.4912190572137671), r25, 9.4912190572137671)
			r25 = (0.0 - r15)
			r15 = (K[5] + r25)
			r25 = (r15 * 9.9999976158147774)
			r15 = (r25 * 0)
			r25 = (r15 * 0)
			r10 = (r15 * (-1))
			r3 = (r15 * 0)
			r15 = (K[5] * (-0.15200313166341733))
			r30 = exp2(r15)
			r15 = fma(r30, (-9.9999976158147774), 9.9999976158147774)
			r30 = fma(r15, K[26], r25)
			r25 = fma(r15, K[18], r10)
			K[29] = (0.0 - K[33])
			r10 = fma(r15, K[21], r3)
			K[22] = r30
			K[23] = r25
			K[16] = r10
			if r26 then
				r26 = (K[26] * K[26])
				r10 = fma(K[18], K[18], r26)
				r26 = fma(K[21], K[21], r10)
				r10 = rsq(r26)
				r26 = (r10 * K[18])
				r25 = (r10 * K[26])
				r30 = (r10 * K[21])
				r10 = fma(r26, (-0.0010000000474974513), r16)
				r26 = fma(r25, (-0.0010000000474974513), r27)
				r25 = fma(r30, (-0.0010000000474974513), r29)
				K[22] = r26
				K[23] = r10
				K[16] = r25
			end
			r25 = (0.0 - K[22])
			r10 = (r27 + r25)
			K[31] = (0.0 - K[28])
			r27 = (0.0 - K[23])
			r25 = (r16 + r27)
			r27 = (0.0 - K[16])
			K[34] = (r29 + r27)
			r27 = (r10 * D[6][1])
			r29 = (r10 * D[5][1])
			r16 = (r10 * D[4][1])
			r10 = fma(r25, D[6][2], r27)
			r27 = fma(r25, D[5][2], r29)
			r29 = fma(r25, D[4][2], r16)
			r25 = fma(K[34], D[6][3], r10)
			K[39] = fma(K[34], D[5][3], r27)
			K[40] = fma(K[34], D[4][3], r29)
			K[17] = (0.0 + r25)
			K[41] = (0.0 + K[39])
			K[42] = (0.0 + K[40])
			r25 = (0.0 - W[17][1])
			r29 = (K[20] + r25)
			r25 = (0.0 - W[17][2])
			r27 = (K[33] + r25)
			K[8] = (0.0 - K[20])
			r25 = (r29 * r29)
			r29 = (0.0 - W[17][3])
			r10 = (K[28] + r29)
			r29 = fma(r27, r27, r25)
			r27 = fma(r10, r10, r29)
			r10 = sqrt(r27)
			r27 = mn(r10, 3)
			K[14] = (r27 * 0.33333333333333331)
			K[15] = (0.0 - K[33])
			K[13] = (0.0 - K[28])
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
		r3 = 1
		r4 = 0
	else
		if K[6] then
			r1 = i2f(K[4])
		end
		if (not K[7]) then
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[35] * r5)
			r5 = (K[48] * r7)
			r7 = (K[43] * r8)
			r8 = (r6 * K[24])
			r9 = fma(r7, K[32], r8)
			r8 = (r6 * K[38])
			r10 = fma(K[46], r5, r9)
			r9 = fma(r7, K[45], r8)
			r8 = (r6 * K[37])
			r11 = (0.0 + r10)
			r10 = fma(K[49], r5, r9)
			r9 = fma(r7, K[36], r8)
			r8 = (0.0 * r6)
			r6 = (0.0 + r10)
			r10 = (r11 * K[50])
			r12 = fma(K[47], r5, r9)
			r9 = (r11 * K[12])
			r13 = fma(0.0, r7, r8)
			r8 = (r11 * K[25])
			r11 = fma(r6, K[9], r10)
			r10 = fma(r6, K[30], r9)
			r9 = (0.0 + r12)
			r7 = fma(0.0, r5, r13)
			r13 = fma(r6, K[10], r8)
			r8 = fma(r9, K[11], r10)
			r10 = r12
			r12 = (r7 + 1.0)
			r7 = fma(r9, K[27], r13)
			r13 = fma(r9, K[19], r11)
			r11 = fma(K[20], r12, r8)
			r8 = r11
			r9 = fma(K[33], r12, r7)
			r7 = r9
			r6 = fma(K[28], r12, r13)
			r13 = r6
			r12 = (K[44] + r11)
			r5 = (K[29] + r9)
			r14 = (r12 * r12)
			r15 = (K[31] + r6)
			r16 = fma(r5, r5, r14)
			r14 = fma(r15, r15, r16)
			r16 = sqrt(r14)
			r17 = (r16 > 0.0)
			r18 = K[40]
			r19 = r16
			r16 = K[39]
			r20 = K[34]
			r21 = K[42]
			r22 = K[41]
			if r17 then
				r17 = (0.0 < D[2][4])
				if r17 then
					r10 = D[2][4]
				end
				if r17 then
					r23 = (1.0 / r10)
					r18 = r23
				end
				if r17 then
					r23 = (K[42] * r18)
					r19 = r23
				end
				r23 = r19
				if r17 then
					r19 = (K[41] * r18)
					r16 = r19
				end
				r19 = r16
				if r17 then
					r16 = (K[17] * r18)
					r20 = r16
				end
				r16 = K[17]
				r18 = r20
				if (not r17) then
					r17 = (K[5] + 1.0)
					r20 = ((-0.15200313166341733) * r17)
					r10 = exp2(r20)
					r20 = fma((-9.4912190572137671), r10, 9.4912190572137671)
					r10 = (0.0 - r20)
					r20 = (r17 + r10)
					r10 = (r20 * 9.9999976158147774)
					r20 = (r10 * 0)
					r10 = (r20 * 0)
					r24 = (r20 * (-1))
					r25 = (r20 * 0)
					r20 = ((-0.15200313166341733) * r17)
					r17 = exp2(r20)
					r20 = fma(r17, (-9.9999976158147774), 9.9999976158147774)
					r17 = fma(r20, K[26], r10)
					r10 = fma(r20, K[18], r24)
					r24 = fma(r20, K[21], r25)
					r25 = (0.0 - K[22])
					r20 = (r17 + r25)
					r17 = (0.0 - K[23])
					r25 = (r10 + r17)
					r17 = (0.0 - K[16])
					r10 = (r24 + r17)
					r17 = (r20 * D[6][1])
					r24 = (r20 * D[4][1])
					r26 = (r20 * D[5][1])
					r20 = fma(r25, D[6][2], r17)
					r17 = fma(r25, D[4][2], r24)
					r24 = fma(r25, D[5][2], r26)
					r25 = fma(r10, D[6][3], r20)
					r20 = fma(r10, D[4][3], r17)
					r17 = fma(r10, D[5][3], r24)
					r10 = (0.0 + r25)
					r25 = (0.0 + r20)
					r20 = (0.0 + r17)
					r21 = r25
					r22 = r20
					r16 = r10
					r23 = r25
					r19 = r20
					r18 = r10
				end
				r10 = (r21 * r21)
				r20 = rsq(r14)
				r14 = fma(r22, r22, r10)
				r10 = fma(r16, r16, r14)
				r14 = (r12 * r20)
				r12 = sqrt(r10)
				r25 = (r5 * r20)
				r5 = (r15 * r20)
				r15 = (r12 > 0.0)
				if r15 then
					r15 = rsq(r10)
					r10 = (r15 * r21)
					r21 = (r15 * r22)
					r22 = (r14 * r10)
					r14 = (r15 * r16)
					r16 = fma(r25, r21, r22)
					r25 = (r23 * 0)
					r23 = (r19 * 0)
					r19 = fma(r5, r14, r16)
					r16 = (r18 * 0)
					r18 = fma(r19, r25, r11)
					r25 = fma(r19, r23, r9)
					r9 = fma(r19, r16, r6)
					r8 = r18
					r7 = r25
					r13 = r9
				end
			end
			r9 = (K[8] + r8)
			r8 = (K[15] + r7)
			r7 = fma(K[14], r9, K[20])
			r9 = (K[13] + r13)
			r13 = fma(K[14], r8, K[33])
			r8 = (r7 * W[0][1])
			r25 = fma(K[14], r9, K[28])
			r9 = (r7 * W[1][1])
			r18 = (r7 * W[2][1])
			r19 = fma(r13, W[0][2], r8)
			r8 = (r7 * W[8][1])
			r16 = (r7 * W[9][1])
			r6 = fma(r13, W[1][2], r9)
			r9 = fma(r13, W[2][2], r18)
			r18 = fma(r25, W[0][3], r19)
			r19 = (r7 * W[3][1])
			r23 = fma(r13, W[9][2], r16)
			r16 = fma(r25, W[1][3], r6)
			r6 = fma(r25, W[2][3], r9)
			r9 = (r18 + W[0][4])
			r18 = fma(r13, W[3][2], r19)
			r19 = fma(r25, W[9][3], r23)
			r23 = (r16 + W[1][4])
			r16 = (r6 + W[2][4])
			r6 = (r9 * W[7][1])
			r11 = fma(r25, W[3][3], r18)
			r18 = (r9 * W[6][1])
			r9 = (r19 + W[9][4])
			r19 = (r16 + 0.20000000298023224)
			r16 = fma(r23, W[7][2], r6)
			r6 = (r11 + W[3][4])
			r11 = fma(r23, W[6][2], r18)
			r18 = (r7 * W[11][1])
			r7 = fma(r19, W[7][3], r16)
			r16 = fma(r19, W[6][3], r11)
			r19 = fma(r13, W[11][2], r18)
			r18 = fma(r13, W[8][2], r8)
			r13 = fma(r6, W[7][4], r7)
			r7 = (1.0 / r13)
			r13 = fma(r6, W[6][4], r16)
			r16 = fma(r25, W[11][3], r19)
			r19 = fma(r25, W[8][3], r18)
			r18 = (r16 + W[11][4])
			r16 = (r19 + W[8][4])
			r19 = (r13 * r7)
			r7 = (r18 * r19)
			r2 = r16
			r4 = r9
			r1 = r7
			r3 = r18
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

