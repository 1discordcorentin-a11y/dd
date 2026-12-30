-- oink.industries
-- lua source: lua/zarev/vp/za0076/ew0076_muzzle__ring.lua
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
			r6 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r8)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r9)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r7 > 0.0)
			r7 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r2)
				r2 = r12
			else
				r2 = 0
			end
			r12 = (r5 > 0.0)
			r5 = r2
			if r11 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r10) then
				r5 = 0
			end
			K[29] = r5
			r8 = (r7 + (-0.0))
			r7 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r2 = 0
			end
			K[12] = r2
			if r12 then
				r8 = rsq(r9)
				r9 = r8
			else
				r9 = 0
			end
			r8 = r9
			if r10 then
				r9 = (r5 * D[8][1])
				K[34] = r9
			else
				K[34] = 0
			end
			if r10 then
				r9 = (r5 * D[9][1])
				K[20] = r9
			else
				K[20] = 0
			end
			if r11 then
				r9 = (r2 * D[8][2])
				r13 = r9
			else
				r13 = 0
			end
			K[9] = r13
			if r11 then
				r13 = (r2 * D[9][2])
				r9 = r13
			else
				r9 = 0
			end
			r13 = (r7 + r6)
			K[25] = r9
			if r10 then
				r10 = (r5 * D[10][1])
				K[29] = r10
			end
			if r11 then
				r10 = (r2 * D[10][2])
				K[12] = r10
			end
			if (not r11) then
				K[25] = 0
			end
			if (not r11) then
				K[9] = 0
			end
			if (not r12) then
				r8 = 0
			end
			K[16] = r8
			if r12 then
				r11 = (r8 * D[8][3])
				K[13] = r11
			else
				K[13] = 0
			end
			if r12 then
				r11 = (r8 * D[9][3])
				K[7] = r11
			else
				K[7] = 0
			end
			if r12 then
				r12 = (r8 * D[10][3])
				K[16] = r12
			end
			r12 = (1.0 / r3)
			r3 = (r1 * r12)
			r12 = A.RandomAttr[2]
			r8 = A.RandomAttr[3]
			r11 = (r4 + r12)
			r10 = (r12 + r8)
			r2 = (r4 + r8)
			r5 = fma(r11, 0.5, (-0.5))
			r11 = fma(r10, 0.5, (-0.5))
			r10 = fma(r2, 0.5, (-0.5))
			r2 = (r4 * 2.0)
			r9 = floor(r2)
			r2 = (r9 > 0.0)
			r6 = (r2 and 1.0 or 0.0)
			r2 = (r11 * 0)
			r11 = (r10 * 0)
			r10 = (r12 * 2.0)
			r7 = floor(r10)
			r10 = (r8 * 2.0)
			r14 = (r3 + 0)
			r15 = floor(r10)
			r10 = (r9 < 0.0)
			r9 = (r10 and 1.0 or 0.0)
			r10 = fma(r14, 11.105262745120184, 1)
			r16 = fma(r14, 6.7894735686336514, 0)
			r17 = fma(r14, 11.105262745120184, 1)
			r14 = (r3 + (-0.40000000596046448))
			r18 = (0.0 - r9)
			r9 = (r18 + r6)
			r18 = (r7 < 0.0)
			r6 = (r18 and 1.0 or 0.0)
			r18 = (r3 + (-0.18999999761581421))
			r19 = (r7 > 0.0)
			r7 = (r19 and 1.0 or 0.0)
			r19 = fma(0.7333330386214757, r14, 3.6400001049041748)
			r20 = (r15 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = fma((-0.49999992549419331), r14, 2.0399999618530273)
			r22 = (r15 > 0.0)
			r15 = (r22 and 1.0 or 0.0)
			r22 = fma(0.7333330386214757, r14, 3.6400001049041748)
			r14 = (0.0 - r6)
			r6 = (r14 + r7)
			r14 = fma(r18, 2.5238104226096874, 3.1099998950958252)
			r7 = fma(r18, 3.5714284295127561, 1.2899999618530273)
			r23 = fma(r18, 2.5238104226096874, 3.1099998950958252)
			r18 = (0.0 - r21)
			r21 = (r18 + r15)
			r15 = (r3 >= 0)
			r18 = (r15 and 1.0 or 0.0)
			r15 = (r3 >= 0.18999999761581421)
			r24 = (r15 and 1.0 or 0.0)
			r15 = (r5 * 0)
			r5 = fma(r18, (-1), 1)
			r25 = fma(r18, 0, 0)
			r26 = fma(r18, (-1), 1)
			r27 = (0.0 - r24)
			r28 = fma(r18, r27, r18)
			r27 = fma(r2, 2.0, 0)
			r2 = fma(r15, 2.0, 0)
			r15 = fma(r11, 2.0, 0)
			r11 = (r3 >= 0.40000000596046448)
			r18 = (r11 and 1.0 or 0.0)
			r11 = fma(r10, r28, r5)
			r5 = fma(r16, r28, r25)
			r16 = fma(r17, r28, r26)
			r28 = A.InitRotateAttr[1]
			r17 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r25 = (r9 * 0)
			r9 = (0.0 - r18)
			r10 = fma(r24, r9, r24)
			r24 = (r6 * 0)
			r6 = A.ScaleAttr[4]
			r9 = (r3 >= 1)
			r3 = (r9 and 1.0 or 0.0)
			r9 = (r21 * 0)
			r21 = A.ScaleAttr[2]
			r29 = fma(r14, r10, r11)
			r14 = fma(r23, r10, r16)
			r23 = fma(r7, r10, r5)
			r5 = A.ScaleAttr[3]
			r7 = (0.0 - r3)
			r10 = fma(r18, r7, r18)
			r7 = (r2 * r24)
			r18 = (r27 * r9)
			r16 = (r15 * r25)
			r11 = fma(r19, r10, r29)
			r19 = fma(r20, r10, r23)
			r23 = fma(r22, r10, r14)
			r10 = A.LocalVecAttr[1]
			r22 = A.LocalVecAttr[2]
			r14 = A.LocalVecAttr[3]
			r20 = fma(r7, (-2.0), r2)
			r7 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r29 = A.LocalPosAttr[3]
			r30 = (r1 + D[2][4])
			r31 = (r25 * r26)
			r25 = (r24 * r28)
			r24 = (r9 * r17)
			r9 = fma(r18, (-2.0), r27)
			r18 = fma(r16, (-2.0), r15)
			r15 = fma(r31, (-2.0), r26)
			r26 = fma(r25, (-2.0), r28)
			r28 = fma(r24, (-2.0), r17)
			r17 = fma(r3, 1.7400000095367432, r19)
			r19 = (r8 + (-0.5))
			r8 = fma(r3, 4.0799999237060547, r11)
			r11 = fma(r3, 4.0799999237060547, r23)
			r23 = (r4 + (-0.5))
			r4 = (r12 + (-0.5))
			r12 = ((-0.21759141107504779) * r30)
			r3 = exp2(r12)
			r12 = fma((-6.6302939664397469), r3, 6.6302939664397469)
			r3 = (0.0 - r12)
			r12 = (r3 + r30)
			r3 = (r12 * 7.1428578727100103)
			r12 = (r3 * 0.0030000000260770321)
			r3 = (r12 * 0)
			r24 = (r12 * 0)
			r25 = (r12 * 1)
			r12 = ((-0.21759141107504779) * r30)
			r30 = exp2(r12)
			r12 = fma(r30, (-7.1428578727100103), 7.1428578727100103)
			r30 = (r13 * r8)
			r8 = fma(r19, 0, r15)
			r15 = fma(r23, 0, r26)
			r23 = fma(r4, 0, r28)
			r4 = fma(r12, r10, r3)
			r3 = (r11 * r5)
			K[23] = (r30 * D[3][2])
			r30 = fma(r18, r1, r8)
			r18 = fma(r20, r1, r15)
			r15 = fma(r9, r1, r23)
			r23 = fma(r4, r6, r7)
			r4 = fma(r12, r22, r24)
			K[8] = (r3 * D[3][4])
			r3 = fma(r12, r14, r25)
			r25 = (r17 * r21)
			r21 = sin(r18)
			r17 = cos(r18)
			r18 = (r23 * D[6][1])
			r12 = sin(r15)
			r14 = cos(r15)
			r15 = (r23 * D[5][1])
			r22 = cos(r30)
			r24 = fma(r4, r6, r2)
			r4 = sin(r30)
			r30 = (r23 * D[4][1])
			K[17] = (r25 * D[3][3])
			r25 = fma(r3, r6, r29)
			r3 = fma(r24, D[6][2], r18)
			r18 = fma(r24, D[4][2], r30)
			r30 = fma(r24, D[5][2], r15)
			r15 = (r17 * r12)
			r24 = (r21 * r14)
			K[27] = (r22 * r17)
			r6 = (r17 * r14)
			r17 = fma(r25, D[4][3], r18)
			K[22] = (r22 * r21)
			K[28] = (r22 * r14)
			r14 = (r21 * r12)
			r21 = (0.0 - r15)
			K[26] = fma(r4, r24, r21)
			r21 = (0.0 - r24)
			K[32] = fma(r4, r15, r21)
			K[31] = (r22 * r12)
			K[30] = (0.0 - r4)
			r12 = fma(r25, D[5][3], r30)
			K[11] = (r17 + D[4][4])
			K[10] = fma(r4, r6, r14)
			K[33] = fma(r4, r14, r6)
			K[24] = (r12 + D[5][4])
			r12 = (0.0 - W[17][1])
			r6 = (K[11] + r12)
			r12 = fma(r25, D[6][3], r3)
			r25 = (0.0 - W[17][2])
			r3 = (K[24] + r25)
			r25 = (r6 * r6)
			K[14] = (r12 + D[6][4])
			r12 = fma(r3, r3, r25)
			r25 = (0.0 - W[17][3])
			r3 = (K[14] + r25)
			r25 = fma(r3, r3, r12)
			r12 = sqrt(r25)
			r25 = mn(r12, 3)
			K[18] = (r25 * 0.33333333333333331)
			K[19] = (0.0 - K[11])
			K[15] = (0.0 - K[24])
			K[21] = (0.0 - K[14])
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
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[23] * r8)
			r8 = (K[8] * r7)
			r7 = (K[17] * r5)
			r5 = (r7 * K[30])
			r9 = (r7 * K[27])
			r10 = fma(r6, K[28], r5)
			r5 = (r7 * K[22])
			r11 = fma(r6, K[10], r9)
			r9 = fma(K[31], r8, r10)
			r10 = fma(r6, K[26], r5)
			r5 = fma(K[32], r8, r11)
			r11 = (0.0 + r9)
			r9 = (0.0 * r7)
			r7 = fma(K[33], r8, r10)
			r10 = (0.0 + r5)
			r5 = (r11 * K[34])
			r12 = fma(0.0, r6, r9)
			r9 = (r11 * K[20])
			r6 = (0.0 + r7)
			r7 = fma(r10, K[9], r5)
			r5 = fma(0.0, r8, r12)
			r12 = (r11 * K[29])
			r11 = fma(r10, K[25], r9)
			r9 = fma(r6, K[13], r7)
			r7 = (r5 + 1.0)
			r5 = fma(r10, K[12], r12)
			r10 = fma(r6, K[7], r11)
			r11 = fma(K[11], r7, r9)
			r9 = fma(r6, K[16], r5)
			r5 = fma(K[24], r7, r10)
			r10 = (K[19] + r11)
			r11 = fma(K[14], r7, r9)
			r9 = (K[15] + r5)
			r5 = fma(K[18], r10, K[11])
			r10 = (K[21] + r11)
			r11 = fma(K[18], r9, K[24])
			r9 = (r5 * W[0][1])
			r7 = (r5 * W[1][1])
			r6 = fma(K[18], r10, K[14])
			r10 = (r5 * W[2][1])
			r12 = fma(r11, W[0][2], r9)
			r9 = fma(r11, W[1][2], r7)
			r7 = (r5 * W[3][1])
			r8 = (r5 * W[9][1])
			r13 = (r5 * W[8][1])
			r14 = fma(r11, W[2][2], r10)
			r10 = fma(r6, W[0][3], r12)
			r12 = fma(r6, W[1][3], r9)
			r9 = fma(r11, W[3][2], r7)
			r7 = fma(r11, W[9][2], r8)
			r8 = fma(r6, W[2][3], r14)
			r14 = (r10 + W[0][4])
			r10 = (r12 + W[1][4])
			r12 = fma(r6, W[3][3], r9)
			r9 = fma(r6, W[9][3], r7)
			r7 = (r8 + W[2][4])
			r8 = (r14 * W[7][1])
			r15 = (r14 * W[6][1])
			r14 = (r12 + W[3][4])
			r12 = (r9 + W[9][4])
			r9 = (r7 + 0.20000000298023224)
			r4 = r12
			r12 = fma(r10, W[7][2], r8)
			r8 = fma(r10, W[6][2], r15)
			r15 = (r5 * W[11][1])
			r5 = fma(r9, W[7][3], r12)
			r12 = fma(r9, W[6][3], r8)
			r8 = fma(r11, W[11][2], r15)
			r15 = fma(r11, W[8][2], r13)
			r13 = fma(r14, W[7][4], r5)
			r5 = fma(r14, W[6][4], r12)
			r14 = (1.0 / r13)
			r13 = fma(r6, W[11][3], r8)
			r8 = fma(r6, W[8][3], r15)
			r15 = (r13 + W[11][4])
			r13 = (r8 + W[8][4])
			r3 = r15
			r8 = (r5 * r14)
			r2 = r13
			r13 = (r15 * r8)
			r1 = r13
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

