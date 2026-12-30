-- oink.industries
-- lua source: lua/zarev/vp/za0405/ew0405_muzzle__wave2.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32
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
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = A.ScaleAttr[1]
			r10 = sqrt(r8)
			r11 = (r6 > 0.0)
			r6 = (r2 > 0.0)
			r2 = (r10 > 0.0)
			r10 = mn(0.0, r4)
			if r11 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r11) then
				r12 = 0
			end
			K[27] = r12
			if r6 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r10 + (-0.0))
			r10 = clamp(r8, 0.0, 1.0)
			if (not r6) then
				r7 = 0
			end
			K[10] = r7
			if (not r2) then
				r5 = 0
			end
			K[9] = r5
			r8 = (r10 + r9)
			if r11 then
				r10 = (r12 * D[8][1])
				K[29] = r10
			else
				K[29] = 0
			end
			if r11 then
				r10 = (r12 * D[9][1])
				K[8] = r10
			else
				K[8] = 0
			end
			if r6 then
				r10 = (r7 * D[8][2])
				K[23] = r10
			else
				K[23] = 0
			end
			if r6 then
				r10 = (r7 * D[9][2])
				K[7] = r10
			else
				K[7] = 0
			end
			if r2 then
				r10 = (r5 * D[8][3])
				r9 = r10
			else
				r9 = 0
			end
			K[19] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[11] = r9
			else
				K[11] = 0
			end
			if r11 then
				r11 = (r12 * D[10][1])
				K[27] = r11
			end
			if r6 then
				r6 = (r7 * D[10][2])
				K[10] = r6
			end
			if r2 then
				r6 = (r5 * D[10][3])
				K[9] = r6
			end
			if (not r2) then
				K[19] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r5 = (r4 * 2.0)
			r7 = floor(r5)
			r5 = (r4 + r2)
			r11 = (r2 + r6)
			r12 = (r4 + r6)
			r9 = fma(r5, 0.5, (-0.5))
			r5 = fma(r11, 0.5, (-0.5))
			r11 = fma(r12, 0.5, (-0.5))
			r12 = (r6 * 2.0)
			r10 = floor(r12)
			r12 = (r2 * 2.0)
			r13 = floor(r12)
			r12 = (r7 < 0.0)
			r14 = (r12 and 1.0 or 0.0)
			r12 = (r3 + 0)
			r15 = (r7 > 0.0)
			r7 = (r15 and 1.0 or 0.0)
			r15 = (r10 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = fma(r12, 2.4999998137354877, 0.23000000417232513)
			r17 = (0.0 - r14)
			r14 = (r17 + r7)
			r7 = (r3 + (-0.74000000953674316))
			r17 = fma(r12, 2.4999998137354877, 0.23000000417232513)
			r18 = fma(r12, 2.4999998137354877, 0.23000000417232513)
			r12 = (r13 < 0.0)
			r19 = (r12 and 1.0 or 0.0)
			r12 = (r10 > 0.0)
			r10 = (r12 and 1.0 or 0.0)
			r12 = fma(0.23076924840374169, r7, 0.93999999761581421)
			r20 = fma(0.23076924840374169, r7, 0.93999999761581421)
			r21 = fma(0.23076924840374169, r7, 0.93999999761581421)
			r7 = (r3 >= 0)
			r22 = (r7 and 1.0 or 0.0)
			r7 = (r13 > 0.0)
			r13 = (r7 and 1.0 or 0.0)
			r7 = (r3 >= 0.10000000149011612)
			r23 = (r7 and 1.0 or 0.0)
			r7 = (r9 * 0)
			r9 = (r5 * 0)
			r5 = (r11 * 0)
			r11 = A.InitRotateAttr[1]
			r24 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r26 = (0.0 - r16)
			r16 = (r26 + r10)
			r10 = (0.0 - r19)
			r19 = (r10 + r13)
			r10 = fma(r22, (-0.23000000417232513), 0.23000000417232513)
			r13 = fma(r22, (-0.23000000417232513), 0.23000000417232513)
			r26 = fma(r22, (-0.23000000417232513), 0.23000000417232513)
			r27 = (r3 >= 0.74000000953674316)
			r28 = (r27 and 1.0 or 0.0)
			r27 = (r3 + (-0.10000000149011612))
			r29 = (0.0 - r23)
			r30 = fma(r22, r29, r22)
			r22 = (r14 * 0)
			r14 = A.ScaleAttr[4]
			r29 = (0.0 - r28)
			r31 = fma(r23, r29, r23)
			r23 = fma(0.71875000400177658, r27, 0.47999998927116394)
			r29 = fma(0.71875000400177658, r27, 0.47999998927116394)
			r32 = fma(0.71875000400177658, r27, 0.47999998927116394)
			r27 = fma(r17, r30, r10)
			r17 = (r3 >= 1)
			r3 = (r17 and 1.0 or 0.0)
			r17 = fma(r15, r30, r13)
			r13 = (r19 * 0)
			r19 = fma(r18, r30, r26)
			r30 = fma(r29, r31, r27)
			r27 = A.ScaleAttr[2]
			r29 = (0.0 - r3)
			r26 = fma(r28, r29, r28)
			r28 = fma(r7, 2.0, 0)
			r7 = fma(r23, r31, r17)
			r23 = fma(r9, 2.0, 0)
			r9 = (r16 * 0)
			r16 = A.ScaleAttr[3]
			r17 = fma(r5, 2.0, 0)
			r5 = fma(r20, r26, r30)
			r20 = fma(r32, r31, r19)
			r32 = fma(r12, r26, r7)
			r7 = (r28 * r13)
			r12 = (r23 * r9)
			r31 = (r13 * r11)
			r13 = fma(r21, r26, r20)
			r20 = (r1 + D[2][4])
			r21 = fma(r7, (-2.0), r28)
			r7 = fma(r12, (-2.0), r23)
			r23 = A.LocalVecAttr[1]
			r12 = A.LocalVecAttr[2]
			r28 = A.LocalVecAttr[3]
			r26 = (r22 * r25)
			r19 = fma(r31, (-2.0), r11)
			r11 = A.LocalPosAttr[1]
			r31 = A.LocalPosAttr[2]
			r30 = A.LocalPosAttr[3]
			r29 = (r9 * r24)
			r9 = (r4 + (-0.5))
			r4 = (r17 * r22)
			r22 = fma(r26, (-2.0), r25)
			r26 = (r6 + (-0.5))
			r6 = fma(r29, (-2.0), r24)
			r24 = fma(r9, 0, r19)
			r19 = (r2 + (-0.5))
			r2 = fma(r4, (-2.0), r17)
			r4 = fma(r26, 0, r22)
			r22 = fma(r3, 1, r32)
			r32 = fma(r3, 1, r5)
			r5 = fma(r19, 0, r6)
			r6 = fma(r3, 1, r13)
			r3 = fma(r21, r1, r24)
			r21 = fma(r2, r1, r4)
			r2 = ((-0.029146317580716615) * r20)
			r4 = exp2(r2)
			r2 = fma((-49.498363421199251), r4, 49.498363421199251)
			r4 = (0.0 - r2)
			r2 = (r4 + r20)
			r4 = (r2 * 50.000047683761295)
			r2 = (r4 * 0)
			r4 = (r2 * 0)
			r24 = (r2 * (-1))
			r13 = (r2 * 0)
			r2 = ((-0.029146317580716615) * r20)
			r20 = exp2(r2)
			r2 = fma(r20, (-50.000047683761295), 50.000047683761295)
			r20 = fma(r7, r1, r5)
			r7 = (r32 * r27)
			r32 = (r6 * r16)
			r16 = (r8 * r22)
			r8 = sin(r3)
			r22 = cos(r3)
			r3 = fma(r2, r23, r4)
			r4 = cos(r20)
			r23 = sin(r20)
			K[28] = (r7 * D[3][3])
			r7 = cos(r21)
			K[18] = (r16 * D[3][2])
			r16 = sin(r21)
			r21 = fma(r2, r12, r24)
			r24 = fma(r2, r28, r13)
			r2 = fma(r3, r14, r11)
			K[12] = (r32 * D[3][4])
			r32 = fma(r21, r14, r31)
			r31 = fma(r24, r14, r30)
			r14 = (r22 * r4)
			r30 = (r8 * r4)
			r24 = (r8 * r23)
			K[16] = (r7 * r22)
			K[13] = (r7 * r4)
			K[14] = (0.0 - r16)
			r4 = (r22 * r23)
			K[22] = fma(r16, r14, r24)
			K[24] = (r7 * r8)
			K[17] = (r7 * r23)
			r7 = (0.0 - r30)
			K[20] = fma(r16, r4, r7)
			r7 = (0.0 - r4)
			K[30] = fma(r16, r30, r7)
			K[25] = fma(r16, r24, r14)
			r16 = (r2 * D[4][1])
			r24 = (r2 * D[6][1])
			r14 = (r2 * D[5][1])
			r2 = fma(r32, D[4][2], r16)
			r16 = fma(r32, D[6][2], r24)
			r24 = fma(r32, D[5][2], r14)
			r14 = fma(r31, D[4][3], r2)
			r2 = fma(r31, D[6][3], r16)
			r16 = fma(r31, D[5][3], r24)
			K[21] = (r14 + D[4][4])
			K[26] = (r16 + D[5][4])
			K[15] = (r2 + D[6][4])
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
			r6 = (K[28] * r5)
			r5 = (K[18] * r8)
			r8 = (r6 * K[14])
			r9 = (K[12] * r7)
			r7 = (r6 * K[16])
			r10 = fma(r5, K[13], r8)
			r8 = fma(r5, K[22], r7)
			r7 = (r6 * K[24])
			r11 = (0.0 * r6)
			r6 = fma(r9, K[17], r10)
			r10 = fma(K[20], r9, r8)
			r8 = fma(r5, K[30], r7)
			r7 = (0.0 + r6)
			r6 = fma(0.0, r5, r11)
			r11 = (0.0 + r10)
			r10 = fma(K[25], r9, r8)
			r8 = (r7 * K[29])
			r5 = fma(0.0, r9, r6)
			r6 = (r7 * K[8])
			r9 = (0.0 + r10)
			r10 = fma(r11, K[23], r8)
			r8 = (r7 * K[27])
			r7 = fma(r11, K[7], r6)
			r6 = fma(r9, K[19], r10)
			r10 = (r5 + 1.0)
			r5 = fma(r11, K[10], r8)
			r11 = fma(r9, K[11], r7)
			r7 = fma(K[21], r10, r6)
			r6 = fma(r9, K[9], r5)
			r9 = fma(K[26], r10, r11)
			r11 = (r7 * W[0][1])
			r5 = fma(K[15], r10, r6)
			r10 = (r7 * W[1][1])
			r6 = (r7 * W[2][1])
			r8 = (r7 * W[9][1])
			r12 = (r7 * W[8][1])
			r13 = fma(r9, W[0][2], r11)
			r11 = fma(r9, W[1][2], r10)
			r10 = fma(r9, W[2][2], r6)
			r6 = (r7 * W[3][1])
			r14 = fma(r9, W[9][2], r8)
			r8 = fma(r5, W[0][3], r13)
			r13 = fma(r5, W[1][3], r11)
			r11 = fma(r5, W[2][3], r10)
			r10 = fma(r9, W[3][2], r6)
			r6 = fma(r9, W[8][2], r12)
			r12 = (r8 + W[0][4])
			r8 = fma(r5, W[9][3], r14)
			r14 = (r13 + W[1][4])
			r13 = (r11 + W[2][4])
			r11 = fma(r5, W[3][3], r10)
			r10 = fma(r5, W[8][3], r6)
			r6 = (r12 * W[7][1])
			r15 = (r12 * W[6][1])
			r12 = (r13 + 0)
			r13 = (r11 + W[3][4])
			r11 = fma(r14, W[7][2], r6)
			r6 = fma(r14, W[6][2], r15)
			r15 = (r7 * W[11][1])
			r7 = (r8 + W[9][4])
			r8 = fma(r12, W[7][3], r11)
			r11 = fma(r12, W[6][3], r6)
			r12 = fma(r9, W[11][2], r15)
			r15 = (r10 + W[8][4])
			r10 = fma(r13, W[7][4], r8)
			r8 = fma(r13, W[6][4], r11)
			r11 = (1.0 / r10)
			r10 = fma(r5, W[11][3], r12)
			r12 = (r10 + W[11][4])
			r10 = (r8 * r11)
			r8 = (r10 * r12)
			r2 = r15
			r4 = r7
			r1 = r8
			r3 = r12
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

