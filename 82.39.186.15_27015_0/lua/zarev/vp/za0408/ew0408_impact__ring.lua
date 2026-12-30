-- oink.industries
-- lua source: lua/zarev/vp/za0408/ew0408_impact__ring.lua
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
			r4 = A.ScaleAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = A.RandomAttr[1]
			r8 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r2)
			r9 = sqrt(r6)
			r10 = sqrt(r8)
			r11 = (r5 > 0.0)
			r5 = (r9 > 0.0)
			r9 = (r10 > 0.0)
			r10 = mn(0.0, r7)
			r12 = D[10][3]
			if r11 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = r2
			if (not r11) then
				r13 = 0
			end
			K[19] = r13
			if r5 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if r9 then
				r6 = rsq(r8)
				r12 = r6
			end
			r6 = r12
			r12 = (r10 + (-0.0))
			r10 = clamp(r12, 0.0, 1.0)
			if (not r5) then
				r2 = 0
			end
			K[11] = r2
			if (not r9) then
				r6 = 0
			end
			K[25] = r6
			r12 = (r10 + r4)
			if r11 then
				r4 = (r13 * D[8][1])
				K[29] = r4
			else
				K[29] = 0
			end
			if r11 then
				r4 = (r13 * D[9][1])
				K[8] = r4
			else
				K[8] = 0
			end
			if r5 then
				r4 = (r2 * D[8][2])
				K[23] = r4
			else
				K[23] = 0
			end
			if r5 then
				r4 = (r2 * D[9][2])
				K[7] = r4
			else
				K[7] = 0
			end
			if r9 then
				r4 = (r6 * D[8][3])
				r10 = r4
			else
				r10 = 0
			end
			K[20] = r10
			if r9 then
				r10 = (r6 * D[9][3])
				K[12] = r10
			else
				K[12] = 0
			end
			if r11 then
				r11 = (r13 * D[10][1])
				K[19] = r11
			end
			if r5 then
				r5 = (r2 * D[10][2])
				K[11] = r5
			end
			if r9 then
				r5 = (r6 * D[10][3])
				K[25] = r5
			end
			if (not r9) then
				K[20] = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = (r7 * 2.0)
			r5 = floor(r9)
			r9 = (r5 < 0.0)
			r6 = (r9 and 1.0 or 0.0)
			r9 = A.RandomAttr[2]
			r2 = (r5 > 0.0)
			r5 = (r2 and 1.0 or 0.0)
			r2 = A.RandomAttr[3]
			r11 = (r3 >= 0.18999999761581421)
			r13 = (r11 and 1.0 or 0.0)
			r11 = (r9 * 2.0)
			r10 = floor(r11)
			r11 = (r3 + 0)
			r4 = (0.0 - r6)
			r6 = (r4 + r5)
			r5 = (r3 + (-0.18999999761581421))
			r4 = (r2 * 2.0)
			r8 = floor(r4)
			r4 = fma(r11, 11.105262745120184, 1)
			r14 = (r3 + (-0.40000000596046448))
			r15 = fma(r11, 6.7894735686336514, 0)
			r16 = fma(2.5238104226096874, r5, 3.1099998950958252)
			r17 = fma(3.5714284295127561, r5, 1.2899999618530273)
			r18 = fma(2.5238104226096874, r5, 3.1099998950958252)
			r5 = fma(r11, 11.105262745120184, 1)
			r11 = fma(r14, (-0.49999992549419331), 2.0399999618530273)
			r19 = (r10 < 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = (r10 > 0.0)
			r10 = (r19 and 1.0 or 0.0)
			r19 = fma(r14, 0.7333330386214757, 3.6400001049041748)
			r21 = (r3 >= 0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = fma(r14, 0.7333330386214757, 3.6400001049041748)
			r14 = (r7 + r2)
			r23 = (0.0 - r20)
			r20 = (r23 + r10)
			r10 = fma(r22, (-1), 1)
			r23 = (r8 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = fma(r22, 0, 0)
			r25 = (r8 > 0.0)
			r8 = (r25 and 1.0 or 0.0)
			r25 = (0.0 - r13)
			r26 = fma(r22, r25, r22)
			r25 = fma(r22, (-1), 1)
			r22 = (r9 + r2)
			r27 = (r20 * 0)
			r20 = (0.0 - r24)
			r24 = (r20 + r8)
			r8 = (r7 + r9)
			r20 = fma(r4, r26, r10)
			r4 = (r3 >= 0.40000000596046448)
			r10 = (r4 and 1.0 or 0.0)
			r4 = fma(r22, 0.5, (-0.5))
			r22 = fma(r8, 0.5, (-0.5))
			r8 = fma(r14, 0.5, (-0.5))
			r14 = (0.0 - r10)
			r28 = fma(r13, r14, r13)
			r13 = (r3 >= 1)
			r3 = (r13 and 1.0 or 0.0)
			r13 = fma(r15, r26, r23)
			r23 = (r22 * 0)
			r22 = A.InitRotateAttr[1]
			r15 = A.InitRotateAttr[2]
			r14 = A.InitRotateAttr[3]
			r29 = (r24 * 0)
			r24 = (r8 * 0)
			r8 = (r4 * 0)
			r4 = fma(r5, r26, r25)
			r26 = (r6 * 0)
			r6 = fma(r23, 2.0, 0)
			r23 = (0.0 - r3)
			r25 = fma(r10, r23, r10)
			r23 = fma(r17, r28, r13)
			r17 = fma(r8, 2.0, 0)
			r8 = fma(r18, r28, r4)
			r18 = (r6 * r27)
			r4 = fma(r24, 2.0, 0)
			r24 = fma(r16, r28, r20)
			r20 = fma(r11, r25, r23)
			r23 = fma(r21, r25, r8)
			r21 = (r2 + (-0.5))
			r2 = fma(r19, r25, r24)
			r19 = A.ScaleAttr[4]
			r25 = (r27 * r22)
			r27 = (r29 * r15)
			r24 = (r26 * r14)
			r8 = fma(r18, (-2.0), r6)
			r6 = (r17 * r29)
			r29 = (r4 * r26)
			r26 = fma(r25, (-2.0), r22)
			r25 = A.ScaleAttr[2]
			r22 = fma(r27, (-2.0), r15)
			r27 = fma(r24, (-2.0), r14)
			r14 = (r7 + (-0.5))
			r7 = (r9 + (-0.5))
			r9 = fma(r6, (-2.0), r17)
			r6 = fma(r29, (-2.0), r4)
			r4 = fma(r21, 0, r27)
			r21 = A.ScaleAttr[3]
			r27 = fma(r14, 0, r26)
			r26 = fma(r7, 0, r22)
			r22 = fma(r3, 4.0799999237060547, r2)
			r2 = fma(r3, 1.7400000095367432, r20)
			r20 = (r1 + D[2][4])
			r7 = fma(r3, 4.0799999237060547, r23)
			r3 = fma(r8, r1, r27)
			r8 = fma(r6, r1, r4)
			r6 = fma(r9, r1, r26)
			r9 = A.LocalVecAttr[1]
			r26 = A.LocalVecAttr[2]
			r1 = A.LocalVecAttr[3]
			r4 = (r12 * r22)
			r12 = A.LocalPosAttr[1]
			r22 = A.LocalPosAttr[2]
			r27 = A.LocalPosAttr[3]
			r23 = (r2 * r25)
			r2 = sin(r8)
			r25 = cos(r3)
			r14 = sin(r3)
			r3 = cos(r8)
			K[17] = (r23 * D[3][3])
			r23 = cos(r6)
			r8 = sin(r6)
			r6 = (r7 * r21)
			K[22] = (r4 * D[3][2])
			r4 = (r20 * (-0.074000599547213899))
			r7 = exp2(r4)
			r4 = fma((-19.495720694526682), r7, 19.495720694526682)
			r7 = (0.0 - r4)
			r4 = (r20 + r7)
			r7 = (r4 * 19.999995231629555)
			r4 = (r7 * 0)
			r7 = (r4 * 0)
			r21 = (r4 * (-1))
			r29 = (r4 * 0)
			r4 = (r20 * (-0.074000599547213899))
			r20 = exp2(r4)
			r4 = fma(r20, (-19.999995231629555), 19.999995231629555)
			r20 = fma(r4, r9, r7)
			K[13] = (r6 * D[3][4])
			K[14] = (0.0 - r2)
			K[9] = (r3 * r23)
			K[10] = (r3 * r25)
			r6 = (r14 * r8)
			r7 = (r25 * r23)
			r9 = (r25 * r8)
			r25 = (r14 * r23)
			K[15] = (r3 * r8)
			K[16] = fma(r2, r7, r6)
			K[21] = (r3 * r14)
			r14 = fma(r4, r26, r21)
			r21 = fma(r4, r1, r29)
			r29 = (0.0 - r25)
			K[18] = fma(r2, r9, r29)
			r29 = fma(r20, r19, r12)
			r20 = (0.0 - r9)
			K[30] = fma(r2, r25, r20)
			r25 = fma(r14, r19, r22)
			K[28] = fma(r2, r6, r7)
			r7 = (r29 * D[4][1])
			r2 = (r29 * D[6][1])
			r6 = fma(r21, r19, r27)
			r27 = (r29 * D[5][1])
			r29 = fma(r25, D[4][2], r7)
			r7 = fma(r25, D[5][2], r27)
			r27 = fma(r6, D[4][3], r29)
			r29 = fma(r25, D[6][2], r2)
			r25 = fma(r6, D[5][3], r7)
			K[27] = (r27 + D[4][4])
			r27 = fma(r6, D[6][3], r29)
			K[26] = (r25 + D[5][4])
			K[24] = (r27 + D[6][4])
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[17] * r8)
			r8 = (K[22] * r6)
			r6 = (r5 * K[14])
			r9 = fma(r8, K[9], r6)
			r6 = (K[13] * r7)
			r7 = (r5 * K[10])
			r10 = fma(r8, K[16], r7)
			r7 = fma(K[15], r6, r9)
			r9 = (r5 * K[21])
			r11 = (0.0 * r5)
			r5 = fma(K[18], r6, r10)
			r10 = (0.0 + r7)
			r7 = fma(r8, K[30], r9)
			r9 = (0.0 + r5)
			r5 = (r10 * K[29])
			r12 = fma(0.0, r8, r11)
			r11 = fma(r6, K[28], r7)
			r7 = (r10 * K[8])
			r8 = fma(r9, K[23], r5)
			r5 = fma(0.0, r6, r12)
			r6 = (0.0 + r11)
			r11 = (r10 * K[19])
			r10 = fma(r9, K[7], r7)
			r7 = fma(r6, K[20], r8)
			r8 = (r5 + 1.0)
			r5 = fma(r9, K[11], r11)
			r9 = fma(r6, K[12], r10)
			r10 = fma(K[27], r8, r7)
			r7 = fma(r6, K[25], r5)
			r5 = fma(K[26], r8, r9)
			r9 = (r10 * W[0][1])
			r6 = (r10 * W[9][1])
			r11 = fma(K[24], r8, r7)
			r8 = (r10 * W[1][1])
			r7 = (r10 * W[2][1])
			r12 = fma(r5, W[0][2], r9)
			r9 = (r10 * W[8][1])
			r13 = fma(r5, W[9][2], r6)
			r6 = fma(r5, W[1][2], r8)
			r8 = fma(r5, W[2][2], r7)
			r7 = fma(r11, W[0][3], r12)
			r12 = (r10 * W[3][1])
			r14 = fma(r5, W[8][2], r9)
			r9 = fma(r11, W[9][3], r13)
			r13 = fma(r11, W[1][3], r6)
			r6 = fma(r11, W[2][3], r8)
			r8 = (r7 + W[0][4])
			r7 = fma(r5, W[3][2], r12)
			r12 = fma(r11, W[8][3], r14)
			r14 = (r9 + W[9][4])
			r9 = (r13 + W[1][4])
			r3 = r14
			r14 = (r6 + W[2][4])
			r6 = (r8 * W[7][1])
			r13 = fma(r11, W[3][3], r7)
			r7 = (r8 * W[6][1])
			r8 = (r12 + W[8][4])
			r12 = (r14 + 0.20000000298023224)
			r4 = r8
			r8 = fma(r9, W[7][2], r6)
			r6 = (r13 + W[3][4])
			r13 = fma(r9, W[6][2], r7)
			r7 = (r10 * W[11][1])
			r10 = fma(r12, W[7][3], r8)
			r8 = fma(r12, W[6][3], r13)
			r12 = fma(r5, W[11][2], r7)
			r5 = fma(r6, W[7][4], r10)
			r10 = (1.0 / r5)
			r5 = fma(r6, W[6][4], r8)
			r6 = fma(r11, W[11][3], r12)
			r12 = (r6 + W[11][4])
			r2 = r12
			r6 = (r5 * r10)
			r10 = (r6 * r12)
			r1 = r10
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

