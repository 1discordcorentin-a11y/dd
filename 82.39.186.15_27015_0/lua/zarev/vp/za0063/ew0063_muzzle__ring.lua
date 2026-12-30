-- oink.industries
-- lua source: lua/zarev/vp/za0063/ew0063_muzzle__ring.lua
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = A.RandomAttr[1]
			r7 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r4)
			r8 = sqrt(r5)
			r9 = sqrt(r7)
			r10 = (r2 > 0.0)
			r2 = A.ScaleAttr[1]
			r11 = (r8 > 0.0)
			r8 = (r9 > 0.0)
			r9 = mn(0.0, r6)
			if r10 then
				r12 = rsq(r4)
				r4 = r12
			else
				r4 = 0
			end
			r12 = r4
			if (not r10) then
				r12 = 0
			end
			K[31] = r12
			if r11 then
				r4 = rsq(r5)
				r5 = r4
			else
				r5 = 0
			end
			r4 = r5
			if r8 then
				r5 = rsq(r7)
				r7 = r5
			else
				r7 = 0
			end
			r5 = r7
			r7 = (r9 + (-0.0))
			r9 = clamp(r7, 0.0, 1.0)
			if (not r11) then
				r4 = 0
			end
			K[25] = r4
			if (not r8) then
				r5 = 0
			end
			K[10] = r5
			r7 = (r9 + r2)
			if r10 then
				r2 = (r12 * D[8][1])
				K[33] = r2
			else
				K[33] = 0
			end
			if r10 then
				r2 = (r12 * D[9][1])
				K[8] = r2
			else
				K[8] = 0
			end
			if r11 then
				r2 = (r4 * D[8][2])
				K[27] = r2
			else
				K[27] = 0
			end
			if r11 then
				r2 = (r4 * D[9][2])
				K[7] = r2
			else
				K[7] = 0
			end
			if r8 then
				r2 = (r5 * D[8][3])
				r9 = r2
			else
				r9 = 0
			end
			K[26] = r9
			if r8 then
				r9 = (r5 * D[9][3])
				K[13] = r9
			else
				K[13] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[31] = r10
			end
			if r11 then
				r11 = (r4 * D[10][2])
				K[25] = r11
			end
			if r8 then
				r11 = (r5 * D[10][3])
				K[10] = r11
			end
			if (not r8) then
				K[26] = 0
			end
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r6 * 2.0)
			r4 = floor(r5)
			r5 = (r6 + r8)
			r10 = (r8 + r11)
			r12 = (r6 + r11)
			r9 = fma(r5, 0.5, (-0.5))
			r5 = fma(r10, 0.5, (-0.5))
			r10 = fma(r12, 0.5, (-0.5))
			r12 = (r3 + (-0.18999999761581421))
			r2 = fma(2.5238104226096874, r12, 3.1099998950958252)
			r13 = fma(3.5714284295127561, r12, 1.2899999618530273)
			r14 = fma(2.5238104226096874, r12, 3.1099998950958252)
			r12 = (r8 * 2.0)
			r15 = floor(r12)
			r12 = (r11 * 2.0)
			r16 = floor(r12)
			r12 = (r4 < 0.0)
			r17 = (r12 and 1.0 or 0.0)
			r12 = (r4 > 0.0)
			r4 = (r12 and 1.0 or 0.0)
			r12 = (r3 + 0)
			r18 = (0.0 - r17)
			r17 = (r18 + r4)
			r18 = (r15 < 0.0)
			r4 = (r18 and 1.0 or 0.0)
			r18 = fma(r12, 11.105262745120184, 1)
			r19 = (r15 > 0.0)
			r15 = (r19 and 1.0 or 0.0)
			r19 = fma(r12, 6.7894735686336514, 0)
			r20 = fma(r12, 11.105262745120184, 1)
			r12 = (r3 + (-0.40000000596046448))
			r21 = (r16 < 0.0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = (r9 * 0)
			r9 = (r16 > 0.0)
			r16 = (r9 and 1.0 or 0.0)
			r9 = (0.0 - r4)
			r4 = (r9 + r15)
			r9 = fma(r12, 0.7333330386214757, 3.6400001049041748)
			r15 = fma(r12, (-0.49999992549419331), 2.0399999618530273)
			r23 = fma(r12, 0.7333330386214757, 3.6400001049041748)
			r12 = (0.0 - r22)
			r22 = (r12 + r16)
			r12 = (r3 >= 0)
			r16 = (r12 and 1.0 or 0.0)
			r12 = (r3 >= 0.18999999761581421)
			r24 = (r12 and 1.0 or 0.0)
			r12 = (r5 * 0)
			r5 = (r10 * 0)
			r10 = fma(r16, 0, 0)
			r25 = fma(r16, (-1), 1)
			r26 = fma(r16, (-1), 1)
			r27 = (0.0 - r24)
			r28 = fma(r16, r27, r16)
			r16 = fma(r21, 2.0, 0)
			r21 = fma(r12, 2.0, 0)
			r12 = fma(r5, 2.0, 0)
			r5 = (r3 >= 0.40000000596046448)
			r27 = (r5 and 1.0 or 0.0)
			r5 = (r4 * 0)
			r4 = fma(r18, r28, r25)
			r18 = fma(r19, r28, r10)
			r10 = fma(r20, r28, r26)
			r20 = A.InitRotateAttr[1]
			r28 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r19 = (r3 >= 1)
			r3 = (r19 and 1.0 or 0.0)
			r19 = (0.0 - r27)
			r25 = fma(r24, r19, r24)
			r19 = (r17 * 0)
			r17 = A.ScaleAttr[4]
			r24 = (r22 * 0)
			r22 = A.ScaleAttr[2]
			r29 = fma(r2, r25, r4)
			r4 = fma(r13, r25, r18)
			r18 = A.ScaleAttr[3]
			r13 = (0.0 - r3)
			r2 = fma(r27, r13, r27)
			r27 = fma(r14, r25, r10)
			r25 = (r16 * r5)
			r10 = (r12 * r19)
			r14 = fma(r9, r2, r29)
			r9 = fma(r15, r2, r4)
			r15 = fma(r23, r2, r27)
			r27 = A.LocalVecAttr[1]
			r2 = A.LocalVecAttr[2]
			r23 = A.LocalVecAttr[3]
			r4 = fma(r25, (-2.0), r16)
			r16 = A.LocalPosAttr[1]
			r25 = A.LocalPosAttr[2]
			r29 = A.LocalPosAttr[3]
			r13 = (r1 + D[2][4])
			r30 = (r21 * r24)
			r31 = (r19 * r26)
			r19 = (r5 * r20)
			r5 = (r24 * r28)
			r24 = fma(r10, (-2.0), r12)
			r12 = fma(r30, (-2.0), r21)
			r30 = fma(r31, (-2.0), r26)
			r26 = fma(r19, (-2.0), r20)
			r20 = fma(r3, 4.0799999237060547, r14)
			r14 = fma(r5, (-2.0), r28)
			r28 = fma(r3, 1.7400000095367432, r9)
			r9 = fma(r3, 4.0799999237060547, r15)
			r15 = (r6 + (-0.5))
			r6 = (r11 + (-0.5))
			r11 = (r8 + (-0.5))
			r8 = (r13 * (-0.074000599547213899))
			r3 = exp2(r8)
			r8 = fma((-19.495720694526682), r3, 19.495720694526682)
			r3 = (0.0 - r8)
			r8 = (r13 + r3)
			r3 = (r8 * 19.999995231629555)
			r8 = (r3 * 0)
			r3 = (r8 * 0)
			r5 = (r8 * (-1))
			r19 = (r8 * 0)
			r8 = (r13 * (-0.074000599547213899))
			r13 = exp2(r8)
			r8 = fma(r13, (-19.999995231629555), 19.999995231629555)
			r13 = fma(r6, 0, r30)
			r30 = fma(r15, 0, r26)
			r15 = fma(r11, 0, r14)
			r11 = fma(r8, r27, r3)
			r3 = fma(r8, r2, r5)
			r5 = (r28 * r22)
			r28 = fma(r24, r1, r13)
			r13 = fma(r4, r1, r30)
			r30 = fma(r12, r1, r15)
			r1 = fma(r11, r17, r16)
			r11 = fma(r8, r23, r19)
			r8 = (r7 * r20)
			r7 = fma(r3, r17, r25)
			r3 = (r9 * r18)
			r9 = cos(r28)
			r18 = sin(r28)
			r28 = (r1 * D[6][1])
			r25 = cos(r13)
			r20 = sin(r13)
			r13 = (r1 * D[5][1])
			r19 = sin(r30)
			r23 = (r1 * D[4][1])
			r1 = cos(r30)
			r30 = fma(r11, r17, r29)
			K[29] = (r5 * D[3][3])
			K[12] = (r8 * D[3][2])
			K[17] = (r3 * D[3][4])
			r3 = fma(r7, D[5][2], r13)
			r13 = fma(r7, D[4][2], r23)
			r23 = fma(r7, D[6][2], r28)
			K[15] = (r9 * r25)
			K[16] = (r9 * r20)
			r28 = (r25 * r19)
			r7 = (r20 * r19)
			K[32] = (r9 * r1)
			K[28] = (r9 * r19)
			r9 = fma(r30, D[4][3], r13)
			r13 = (r25 * r1)
			r25 = (r20 * r1)
			K[24] = (0.0 - r18)
			r20 = fma(r30, D[5][3], r3)
			K[23] = (r9 + D[4][4])
			r9 = (0.0 - r28)
			K[30] = fma(r18, r25, r9)
			r9 = (0.0 - r25)
			K[34] = fma(r18, r28, r9)
			K[11] = fma(r18, r13, r7)
			K[9] = fma(r18, r7, r13)
			K[14] = (r20 + D[5][4])
			r20 = (0.0 - W[17][1])
			r18 = (K[23] + r20)
			r20 = fma(r30, D[6][3], r23)
			r30 = (0.0 - W[17][2])
			r23 = (K[14] + r30)
			r30 = (r18 * r18)
			K[18] = (r20 + D[6][4])
			r20 = fma(r23, r23, r30)
			r23 = (0.0 - W[17][3])
			r30 = (K[18] + r23)
			r23 = fma(r30, r30, r20)
			r30 = sqrt(r23)
			r23 = mn(r30, 3)
			K[20] = (r23 * 0.33333333333333331)
			K[19] = (0.0 - K[23])
			K[22] = (0.0 - K[14])
			K[21] = (0.0 - K[18])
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
			r6 = (K[29] * r5)
			r5 = (K[12] * r8)
			r8 = (r6 * K[24])
			r9 = (K[17] * r7)
			r7 = (r6 * K[15])
			r10 = fma(r5, K[32], r8)
			r8 = (r6 * K[16])
			r11 = fma(r5, K[11], r7)
			r7 = fma(K[28], r9, r10)
			r10 = fma(r5, K[30], r8)
			r8 = fma(K[34], r9, r11)
			r11 = (0.0 + r7)
			r7 = (0.0 * r6)
			r6 = fma(K[9], r9, r10)
			r10 = (0.0 + r8)
			r8 = (r11 * K[33])
			r12 = fma(0.0, r5, r7)
			r5 = (r11 * K[8])
			r7 = (0.0 + r6)
			r6 = fma(r10, K[27], r8)
			r8 = fma(0.0, r9, r12)
			r12 = (r11 * K[31])
			r11 = fma(r10, K[7], r5)
			r5 = fma(r7, K[26], r6)
			r6 = (r8 + 1.0)
			r8 = fma(r10, K[25], r12)
			r12 = fma(r7, K[13], r11)
			r11 = fma(K[23], r6, r5)
			r5 = fma(r7, K[10], r8)
			r8 = fma(K[14], r6, r12)
			r12 = (K[19] + r11)
			r11 = fma(K[18], r6, r5)
			r5 = (K[22] + r8)
			r8 = fma(K[20], r12, K[23])
			r12 = (K[21] + r11)
			r11 = fma(K[20], r5, K[14])
			r5 = (r8 * W[0][1])
			r6 = (r8 * W[1][1])
			r7 = fma(K[20], r12, K[18])
			r12 = (r8 * W[2][1])
			r10 = fma(r11, W[0][2], r5)
			r5 = fma(r11, W[1][2], r6)
			r6 = (r8 * W[8][1])
			r9 = fma(r11, W[2][2], r12)
			r12 = fma(r7, W[0][3], r10)
			r10 = (r8 * W[3][1])
			r13 = fma(r7, W[1][3], r5)
			r5 = fma(r11, W[8][2], r6)
			r6 = fma(r7, W[2][3], r9)
			r9 = (r12 + W[0][4])
			r12 = fma(r11, W[3][2], r10)
			r10 = (r13 + W[1][4])
			r13 = (r8 * W[11][1])
			r14 = fma(r7, W[8][3], r5)
			r5 = (r6 + W[2][4])
			r6 = (r9 * W[7][1])
			r15 = (r9 * W[6][1])
			r9 = fma(r7, W[3][3], r12)
			r12 = (r14 + W[8][4])
			r14 = (r5 + 0.20000000298023224)
			r2 = r12
			r12 = fma(r10, W[7][2], r6)
			r6 = fma(r10, W[6][2], r15)
			r15 = (r9 + W[3][4])
			r9 = (r8 * W[9][1])
			r8 = fma(r14, W[7][3], r12)
			r12 = fma(r14, W[6][3], r6)
			r6 = fma(r11, W[11][2], r13)
			r13 = fma(r11, W[9][2], r9)
			r11 = fma(r15, W[7][4], r8)
			r8 = fma(r15, W[6][4], r12)
			r12 = (1.0 / r11)
			r11 = fma(r7, W[11][3], r6)
			r6 = fma(r7, W[9][3], r13)
			r7 = (r11 + W[11][4])
			r11 = (r6 + W[9][4])
			r3 = r7
			r6 = (r8 * r12)
			r4 = r11
			r11 = (r7 * r6)
			r1 = r11
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

