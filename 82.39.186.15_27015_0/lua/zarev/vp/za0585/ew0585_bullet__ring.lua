-- oink.industries
-- lua source: lua/zarev/vp/za0585/ew0585_bullet__ring.lua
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
			r5 = A.ScaleAttr[1]
			r6 = A.ScaleAttr[2]
			r7 = A.ScaleAttr[3]
			r8 = (D[10][1] * D[10][1])
			r9 = fma(D[10][2], D[10][2], r8)
			r8 = mn(0.0, r2)
			r10 = (r2 + r3)
			r11 = (D[8][1] * D[8][1])
			r12 = (r8 + (-0.0))
			r8 = clamp(r12, 0.0, 1.0)
			r12 = (r3 + r4)
			r13 = (r2 + r4)
			r14 = fma(r10, 0.5, (-0.5))
			r10 = (r7 * 1.2799999713897705)
			r7 = (r3 * 2.0)
			r15 = (r4 * 2.0)
			r16 = floor(r7)
			r7 = fma(r12, 0.5, (-0.5))
			r12 = floor(r15)
			r15 = fma(r13, 0.5, (-0.5))
			r13 = fma(D[8][2], D[8][2], r11)
			r11 = (r2 * 2.0)
			r17 = (r8 + r5)
			r8 = floor(r11)
			r11 = (D[9][1] * D[9][1])
			r5 = fma(D[8][3], D[8][3], r13)
			r13 = (r16 < 0.0)
			r18 = (r13 and 1.0 or 0.0)
			r13 = (r6 * 1.2799999713897705)
			r6 = (r16 > 0.0)
			r16 = (r6 and 1.0 or 0.0)
			r6 = fma(D[9][2], D[9][2], r11)
			r11 = (r12 < 0.0)
			r19 = (r11 and 1.0 or 0.0)
			K[26] = (r13 * D[3][3])
			r13 = (r12 > 0.0)
			r12 = (r13 and 1.0 or 0.0)
			r13 = sqrt(r5)
			r11 = (0.0 - r18)
			r18 = (r11 + r16)
			r11 = fma(D[9][3], D[9][3], r6)
			r6 = (r14 * 0.20943951606750488)
			r14 = (r18 * 0)
			r18 = (0.0 - r19)
			r19 = (r18 + r12)
			r12 = (r15 * 0)
			r15 = (r7 * 0)
			r7 = (r1 * (-0.029146317580716615))
			r18 = fma(r6, 2.0, 0)
			K[18] = (r13 > 0.0)
			r13 = A.InitRotateAttr[1]
			r6 = A.InitRotateAttr[2]
			r16 = A.InitRotateAttr[3]
			r20 = fma(r12, 2.0, 0)
			r12 = (r8 < 0.0)
			r21 = (r12 and 1.0 or 0.0)
			r12 = fma(r15, 2.0, 0)
			r15 = (r8 > 0.0)
			r8 = (r15 and 1.0 or 0.0)
			r15 = fma(D[10][3], D[10][3], r9)
			r9 = (r4 + (-0.5))
			K[31] = (r10 * D[3][4])
			r10 = (r19 * 0)
			r19 = A.ScaleAttr[4]
			r4 = (0.0 - r21)
			r21 = (r4 + r8)
			r8 = r5
			r4 = r11
			r22 = r15
			r23 = sqrt(r11)
			r24 = exp2(r7)
			r7 = (r21 * 0)
			r21 = (r3 + (-0.5))
			r3 = (r20 * r7)
			r25 = (r23 > 0.0)
			r23 = (r18 * r14)
			r26 = (r14 * r13)
			r14 = (r7 * r16)
			r7 = fma(r24, (-50.000047683761295), 50.000047683761295)
			r24 = (r10 * r6)
			r27 = fma(r3, (-2.0), r20)
			r20 = fma(r23, (-2.0), r18)
			r18 = A.LocalVecAttr[1]
			r23 = A.LocalVecAttr[2]
			r3 = A.LocalVecAttr[3]
			r28 = fma(r26, (-2.0), r13)
			r13 = A.LocalPosAttr[1]
			r26 = A.LocalPosAttr[2]
			r29 = A.LocalPosAttr[3]
			r30 = (r1 + D[2][4])
			r1 = fma(r24, (-2.0), r6)
			r24 = (r2 + (-0.5))
			r2 = fma(r14, (-2.0), r16)
			r16 = (r12 * r10)
			r10 = (r30 * r30)
			r14 = fma(r24, 6.2831854820251465, r28)
			r28 = fma(r9, 6.2831854820251465, r2)
			r9 = (r10 * 0)
			r10 = fma(r16, (-2.0), r12)
			r12 = fma(r21, 6.2831854820251465, r1)
			r21 = fma(r20, r7, r14)
			r20 = fma(r27, r7, r28)
			r27 = (r9 * 0.5)
			r28 = (r27 * 1)
			r27 = (r9 * 0.5)
			r14 = (r27 * 0)
			r27 = (r9 * 0.5)
			r9 = (r27 * 0)
			r27 = fma(r10, r7, r12)
			r12 = sqrt(r15)
			if K[18] then
				r10 = rsq(r5)
				r8 = r10
			end
			r10 = (r17 * 1.2799999713897705)
			r17 = r8
			if r25 then
				r8 = rsq(r11)
				r4 = r8
			end
			r8 = sin(r21)
			r11 = fma(r30, r18, r9)
			r18 = cos(r21)
			r21 = fma(r30, r23, r28)
			r28 = cos(r20)
			r23 = fma(r30, r3, r14)
			r14 = sin(r20)
			K[21] = (r10 * D[3][2])
			K[10] = sin(r27)
			r10 = fma(r11, r19, r13)
			r11 = cos(r27)
			r27 = fma(r21, r19, r26)
			r21 = fma(r23, r19, r29)
			K[27] = (r12 > 0.0)
			r12 = r18
			r23 = r14
			r29 = r4
			if (not K[18]) then
				r17 = 0
			end
			r19 = (r10 * D[6][1])
			r26 = (r10 * D[5][1])
			r13 = (r8 * r28)
			r20 = (r14 * r18)
			r3 = (r8 * r14)
			r30 = (r18 * r28)
			r9 = (r10 * D[4][1])
			K[19] = (r28 * r11)
			r28 = fma(r27, D[6][2], r19)
			r19 = (0.0 - r20)
			K[9] = fma(K[10], r13, r19)
			r19 = fma(r27, D[5][2], r26)
			K[11] = fma(K[10], r3, r30)
			K[12] = fma(K[10], r30, r3)
			r3 = fma(r27, D[4][2], r9)
			K[14] = (r8 * r11)
			K[30] = (r14 * r11)
			r14 = (0.0 - r13)
			K[7] = fma(K[10], r20, r14)
			r14 = r13
			K[8] = r17
			if K[27] then
				r13 = rsq(r15)
				r14 = r13
			end
			K[23] = (r18 * r11)
			r18 = r14
			if K[18] then
				r11 = (r17 * D[8][1])
				r12 = r11
			end
			K[13] = r12
			if (not K[18]) then
				K[13] = 0
			end
			if r25 then
				r12 = (r4 * D[8][2])
				r23 = r12
			end
			K[16] = r23
			if K[18] then
				K[15] = (r17 * D[9][1])
			end
			if (not r25) then
				K[16] = 0
			end
			r23 = K[16]
			if r25 then
				r12 = (r4 * D[9][2])
				r22 = r12
			end
			K[32] = r22
			if K[27] then
				K[28] = (r14 * D[8][3])
			end
			if (not r25) then
				K[32] = 0
			end
			if K[18] then
				r22 = (r17 * D[10][1])
				K[8] = r22
			end
			r22 = fma(r21, D[4][3], r3)
			if r25 then
				r3 = (r4 * D[10][2])
				r23 = r3
			end
			K[17] = r23
			if K[27] then
				r23 = (r14 * D[9][3])
				r29 = r23
			end
			K[29] = r29
			if (not K[27]) then
				K[29] = 0
			end
			r29 = fma(r21, D[5][3], r19)
			if (not r25) then
				K[17] = 0
			end
			K[24] = (r22 + D[4][4])
			K[22] = (r29 + D[5][4])
			r29 = fma(r21, D[6][3], r28)
			if K[27] then
				r21 = (r14 * D[10][3])
				r18 = r21
			end
			K[20] = r18
			if (not K[27]) then
				K[20] = 0
			end
			K[25] = (r29 + D[6][4])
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
			r4 = 1
			r3 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, (-2), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[26] * r8)
			r8 = (K[31] * r7)
			r7 = (K[21] * r6)
			r6 = (r5 * K[9])
			r9 = (r5 * K[11])
			r10 = r7
			r11 = fma(r7, K[19], r6)
			r6 = (r5 * K[14])
			r12 = fma(r7, K[30], r9)
			r9 = r6
			r13 = (0.0 * r5)
			r5 = fma(K[12], r8, r11)
			r11 = (0.0 - r7)
			r14 = fma(K[10], r11, r6)
			r6 = fma(K[7], r8, r12)
			if K[18] then
				r9 = K[15]
			end
			r12 = r9
			r9 = (0.0 + r5)
			if (not K[18]) then
				r12 = 0
			end
			r5 = (0.0 + r6)
			r6 = fma(K[23], r8, r14)
			r14 = fma(0.0, r7, r13)
			r7 = (r9 * K[13])
			if K[27] then
				r10 = K[28]
			end
			r13 = r10
			if (not K[27]) then
				r13 = 0
			end
			r10 = (r9 * r12)
			r12 = (0.0 + r6)
			r6 = fma(r5, K[16], r7)
			r7 = fma(0.0, r8, r14)
			r14 = fma(r5, K[32], r10)
			r10 = fma(r12, r13, r6)
			r13 = (r9 * K[8])
			r9 = (r7 + 1.0)
			r7 = fma(r12, K[29], r14)
			r14 = fma(r5, K[17], r13)
			r13 = fma(K[24], r9, r10)
			r10 = fma(K[22], r9, r7)
			r7 = fma(r12, K[20], r14)
			r12 = (r13 * W[11][1])
			r14 = (r13 * W[9][1])
			r5 = (r13 * W[8][1])
			r6 = (r13 * W[10][1])
			r13 = fma(K[25], r9, r7)
			r7 = fma(r10, W[11][2], r12)
			r12 = fma(r10, W[9][2], r14)
			r14 = fma(r10, W[8][2], r5)
			r5 = fma(r10, W[10][2], r6)
			r10 = fma(r13, W[11][3], r7)
			r7 = fma(r13, W[9][3], r12)
			r12 = fma(r13, W[8][3], r14)
			r14 = fma(r13, W[10][3], r5)
			r13 = (r10 + W[11][4])
			r10 = (r7 + W[9][4])
			r7 = (r12 + W[8][4])
			r12 = (r14 + W[10][4])
			r3 = r7
			r2 = r10
			r1 = r12
			r4 = r13
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

