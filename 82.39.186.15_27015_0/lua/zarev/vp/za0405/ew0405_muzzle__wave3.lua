-- oink.industries
-- lua source: lua/zarev/vp/za0405/ew0405_muzzle__wave3.lua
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
			r7 = (r5 > 0.0)
			if r10 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = mn(0.0, r4)
			r12 = r2
			if r11 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r10) then
				r12 = 0
			end
			K[25] = r12
			if r7 then
				r13 = rsq(r9)
				r9 = r13
			else
				r9 = 0
			end
			r13 = (r5 + (-0.0))
			r5 = clamp(r13, 0.0, 1.0)
			r13 = r9
			if r10 then
				r14 = (r12 * D[8][1])
				r15 = r14
			else
				r15 = 0
			end
			K[28] = r15
			if r10 then
				r15 = (r12 * D[9][1])
				K[8] = r15
			else
				K[8] = 0
			end
			if r11 then
				r15 = (r8 * D[8][2])
				r14 = r15
			else
				r14 = 0
			end
			K[23] = r14
			if r11 then
				r14 = (r8 * D[9][2])
				r15 = r14
			else
				r15 = 0
			end
			K[27] = r15
			if r10 then
				r15 = (r12 * D[10][1])
				K[25] = r15
			end
			r15 = (r5 + r6)
			if r11 then
				r5 = (r8 * D[10][2])
				r2 = r5
			end
			K[26] = r2
			if (not r10) then
				K[28] = 0
			end
			if (not r11) then
				K[26] = 0
			end
			if (not r11) then
				K[27] = 0
			end
			if (not r11) then
				K[23] = 0
			end
			if r7 then
				r11 = (r9 * D[8][3])
				r10 = r11
			else
				r10 = 0
			end
			K[20] = r10
			if r7 then
				r10 = (r9 * D[9][3])
				r11 = r10
			else
				r11 = 0
			end
			K[22] = r11
			if r7 then
				r11 = (r9 * D[10][3])
				r13 = r11
			end
			K[15] = r13
			if (not r7) then
				K[15] = 0
			end
			if (not r7) then
				K[22] = 0
			end
			if (not r7) then
				K[20] = 0
			end
			r7 = (1.0 / r3)
			r3 = (r1 * r7)
			r7 = A.RandomAttr[2]
			r13 = (r4 * 2.0)
			r11 = floor(r13)
			r13 = (r7 * 2.0)
			r9 = floor(r13)
			r13 = A.RandomAttr[3]
			r10 = (r11 < 0.0)
			r2 = (r10 and 1.0 or 0.0)
			r10 = (r11 > 0.0)
			r11 = (r10 and 1.0 or 0.0)
			r10 = (r3 >= 0.74000000953674316)
			r5 = (r10 and 1.0 or 0.0)
			r10 = (0.0 - r2)
			r2 = (r10 + r11)
			r10 = (r3 + 0)
			r11 = (r3 + (-0.10000000149011612))
			r8 = (r13 * 2.0)
			r6 = floor(r8)
			r8 = fma(r10, 2.4999998137354877, 0.23000000417232513)
			r12 = fma(r10, 2.4999998137354877, 0.23000000417232513)
			r14 = fma(r10, 2.4999998137354877, 0.23000000417232513)
			r10 = (r3 + (-0.74000000953674316))
			r16 = fma(r11, 0.71875000400177658, 0.47999998927116394)
			r17 = (r9 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = (r4 + r13)
			r19 = (r9 > 0.0)
			r9 = (r19 and 1.0 or 0.0)
			r19 = fma(r11, 0.71875000400177658, 0.47999998927116394)
			r20 = fma(0.23076924840374169, r10, 0.93999999761581421)
			r21 = fma(0.23076924840374169, r10, 0.93999999761581421)
			r22 = fma(0.23076924840374169, r10, 0.93999999761581421)
			r10 = fma(r11, 0.71875000400177658, 0.47999998927116394)
			r11 = (0.0 - r18)
			r18 = (r11 + r9)
			r9 = (r3 >= 0)
			r11 = (r9 and 1.0 or 0.0)
			r9 = (r6 < 0.0)
			r23 = (r9 and 1.0 or 0.0)
			r9 = (r6 > 0.0)
			r6 = (r9 and 1.0 or 0.0)
			r9 = (r18 * 0)
			r18 = (r3 >= 0.10000000149011612)
			r24 = (r18 and 1.0 or 0.0)
			r18 = fma(r11, (-0.23000000417232513), 0.23000000417232513)
			r25 = (r4 + r7)
			r26 = (0.0 - r23)
			r23 = (r26 + r6)
			r6 = fma(r11, (-0.23000000417232513), 0.23000000417232513)
			r26 = fma(r11, (-0.23000000417232513), 0.23000000417232513)
			r27 = (0.0 - r24)
			r28 = fma(r11, r27, r11)
			r11 = (r7 + r13)
			r27 = fma(r25, 0.5, (-0.5))
			r25 = fma(r17, 0.5, (-0.5))
			r17 = fma(r8, r28, r18)
			r18 = fma(r11, 0.5, (-0.5))
			r11 = (r27 * 0)
			r27 = A.InitRotateAttr[1]
			r8 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r30 = (r3 >= 1)
			r3 = (r30 and 1.0 or 0.0)
			r30 = (0.0 - r5)
			r31 = fma(r24, r30, r24)
			r24 = fma(r12, r28, r26)
			r12 = (r25 * 0)
			r25 = (r23 * 0)
			r23 = (r18 * 0)
			r18 = fma(r11, 2.0, 0)
			r11 = fma(r14, r28, r6)
			r28 = (r2 * 0)
			r2 = (0.0 - r3)
			r14 = fma(r5, r2, r5)
			r5 = fma(r19, r31, r24)
			r24 = fma(r23, 2.0, 0)
			r23 = fma(r10, r31, r11)
			r10 = (r18 * r9)
			r11 = fma(r12, 2.0, 0)
			r12 = fma(r16, r31, r17)
			r31 = fma(r22, r14, r5)
			r22 = fma(r21, r14, r23)
			r23 = (r13 + (-0.5))
			r13 = (r9 * r27)
			r9 = (r25 * r8)
			r21 = (r28 * r29)
			r5 = fma(r10, (-2.0), r18)
			r18 = fma(r20, r14, r12)
			r20 = A.ScaleAttr[4]
			r14 = fma(r13, (-2.0), r27)
			r27 = A.ScaleAttr[2]
			r13 = fma(r9, (-2.0), r8)
			r9 = fma(r21, (-2.0), r29)
			r29 = (r4 + (-0.5))
			r4 = (r24 * r25)
			r25 = (r11 * r28)
			r28 = (r7 + (-0.5))
			r7 = fma(r29, 0, r14)
			r14 = fma(r4, (-2.0), r24)
			r24 = fma(r25, (-2.0), r11)
			r25 = fma(r23, 0, r9)
			r23 = A.ScaleAttr[3]
			r9 = fma(r28, 0, r13)
			r28 = fma(r3, 1, r18)
			r18 = fma(r3, 1, r31)
			r31 = (r1 + D[2][4])
			r13 = fma(r3, 1, r22)
			r22 = fma(r5, r1, r7)
			r5 = fma(r24, r1, r25)
			r24 = fma(r14, r1, r9)
			r14 = A.LocalVecAttr[1]
			r1 = A.LocalVecAttr[2]
			r9 = A.LocalVecAttr[3]
			r25 = (r15 * r28)
			r28 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r7 = A.LocalPosAttr[3]
			r3 = (r18 * r27)
			r27 = sin(r5)
			r18 = cos(r5)
			r5 = cos(r22)
			K[29] = (r3 * D[3][3])
			r3 = sin(r22)
			r22 = cos(r24)
			K[24] = (r25 * D[3][2])
			r25 = sin(r24)
			r24 = (r13 * r23)
			r13 = (r31 * (-0.029146317580716615))
			r23 = exp2(r13)
			r13 = fma((-49.498363421199251), r23, 49.498363421199251)
			r23 = (0.0 - r13)
			r13 = (r31 + r23)
			r23 = (r13 * 50.000047683761295)
			r13 = (r23 * 0)
			r23 = (r13 * 0)
			r11 = (r13 * (-1))
			r4 = (r13 * 0)
			r13 = (r31 * (-0.029146317580716615))
			r31 = exp2(r13)
			r13 = fma(r31, (-50.000047683761295), 50.000047683761295)
			r31 = fma(r13, r14, r23)
			K[13] = (0.0 - r27)
			K[9] = (r18 * r22)
			K[10] = (r24 * D[3][4])
			K[11] = (r18 * r5)
			r24 = (r5 * r22)
			r23 = (r3 * r25)
			r14 = (r5 * r25)
			r5 = (r3 * r22)
			K[14] = (r18 * r25)
			K[16] = fma(r27, r24, r23)
			K[21] = (r18 * r3)
			r3 = fma(r13, r1, r11)
			r11 = fma(r13, r9, r4)
			r13 = (0.0 - r5)
			K[17] = fma(r27, r14, r13)
			r13 = fma(r31, r20, r28)
			r28 = (0.0 - r14)
			K[30] = fma(r27, r5, r28)
			r28 = fma(r3, r20, r15)
			r15 = fma(r11, r20, r7)
			K[12] = fma(r27, r23, r24)
			r23 = (r13 * D[4][1])
			r24 = (r13 * D[6][1])
			r27 = (r13 * D[5][1])
			r13 = fma(r28, D[4][2], r23)
			r23 = fma(r28, D[6][2], r24)
			r24 = fma(r28, D[5][2], r27)
			r27 = fma(r15, D[4][3], r13)
			r13 = fma(r15, D[5][3], r24)
			K[19] = (r27 + D[4][4])
			r27 = fma(r15, D[6][3], r23)
			K[18] = (r13 + D[5][4])
			K[7] = (r27 + D[6][4])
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[29] * r8)
			r8 = (K[24] * r6)
			r6 = (r5 * K[13])
			r9 = fma(r8, K[9], r6)
			r6 = (K[10] * r7)
			r7 = (r5 * K[11])
			r10 = fma(r8, K[16], r7)
			r7 = fma(K[14], r6, r9)
			r9 = (r5 * K[21])
			r11 = (0.0 * r5)
			r5 = fma(K[17], r6, r10)
			r10 = (0.0 + r7)
			r7 = fma(r8, K[30], r9)
			r9 = (0.0 + r5)
			r5 = (r10 * K[28])
			r12 = fma(0.0, r8, r11)
			r11 = fma(K[12], r6, r7)
			r7 = (r10 * K[8])
			r8 = fma(r9, K[23], r5)
			r5 = (0.0 + r11)
			r11 = fma(0.0, r6, r12)
			r6 = (r10 * K[25])
			r10 = fma(r9, K[27], r7)
			r7 = fma(r5, K[20], r8)
			r8 = (r11 + 1.0)
			r11 = fma(r9, K[26], r6)
			r9 = fma(r5, K[22], r10)
			r10 = fma(K[19], r8, r7)
			r7 = fma(r5, K[15], r11)
			r5 = fma(K[18], r8, r9)
			r9 = (r10 * W[0][1])
			r11 = (r10 * W[1][1])
			r6 = fma(K[7], r8, r7)
			r7 = (r10 * W[2][1])
			r8 = fma(r5, W[0][2], r9)
			r9 = fma(r5, W[1][2], r11)
			r11 = (r10 * W[3][1])
			r12 = (r10 * W[8][1])
			r13 = fma(r5, W[2][2], r7)
			r7 = fma(r6, W[0][3], r8)
			r8 = fma(r6, W[1][3], r9)
			r9 = fma(r5, W[3][2], r11)
			r11 = (r10 * W[11][1])
			r14 = fma(r5, W[8][2], r12)
			r12 = fma(r6, W[2][3], r13)
			r13 = (r7 + W[0][4])
			r7 = (r8 + W[1][4])
			r8 = fma(r6, W[3][3], r9)
			r9 = fma(r6, W[8][3], r14)
			r14 = (r12 + W[2][4])
			r12 = (r13 * W[7][1])
			r15 = (r13 * W[6][1])
			r13 = (r8 + W[3][4])
			r8 = (r9 + W[8][4])
			r9 = (r14 + 0)
			r2 = r8
			r8 = fma(r7, W[7][2], r12)
			r12 = fma(r7, W[6][2], r15)
			r15 = (r10 * W[9][1])
			r10 = fma(r9, W[7][3], r8)
			r8 = fma(r9, W[6][3], r12)
			r9 = fma(r5, W[9][2], r15)
			r15 = fma(r5, W[11][2], r11)
			r5 = fma(r13, W[7][4], r10)
			r10 = fma(r13, W[6][4], r8)
			r13 = (1.0 / r5)
			r5 = fma(r6, W[11][3], r15)
			r15 = fma(r6, W[9][3], r9)
			r9 = (r5 + W[11][4])
			r5 = (r15 + W[9][4])
			r3 = r9
			r15 = (r10 * r13)
			r4 = r5
			r5 = (r15 * r9)
			r1 = r5
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

