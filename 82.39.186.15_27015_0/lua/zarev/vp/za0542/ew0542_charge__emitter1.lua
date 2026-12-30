-- oink.industries
-- lua source: lua/zarev/vp/za0542/ew0542_charge__emitter1.lua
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
			r8 = mn(0.0, r4)
			r9 = sqrt(r6)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			if r11 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = r2
			if (not r11) then
				r5 = 0
			end
			K[16] = r5
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r12) then
				r2 = 0
			end
			K[12] = r2
			if r9 then
				r6 = rsq(r10)
				r10 = r6
			else
				r10 = 0
			end
			r6 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[30] = r10
			else
				K[30] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[18] = r10
			else
				K[18] = 0
			end
			if r12 then
				r10 = (r2 * D[8][2])
				r13 = r10
			else
				r13 = 0
			end
			K[9] = r13
			if r12 then
				r13 = (r2 * D[9][2])
				r10 = r13
			else
				r10 = 0
			end
			r13 = (r8 + r7)
			K[20] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[16] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[12] = r11
			end
			if (not r12) then
				K[20] = 0
			end
			if (not r12) then
				K[9] = 0
			end
			if (not r9) then
				r6 = 0
			end
			K[17] = r6
			if r9 then
				r12 = (r6 * D[8][3])
				K[26] = r12
			else
				K[26] = 0
			end
			if r9 then
				r12 = (r6 * D[9][3])
				K[24] = r12
			else
				K[24] = 0
			end
			if r9 then
				r9 = (r6 * D[10][3])
				K[17] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r12 = (r4 + r9)
			r11 = (r9 + r6)
			r2 = (r4 + r6)
			r5 = (r4 * 2.0)
			r10 = floor(r5)
			r5 = fma(r12, 0.5, (-0.5))
			r12 = fma(r11, 0.5, (-0.5))
			r11 = fma(r2, 0.5, (-0.5))
			r2 = (r6 * 2.0)
			r7 = (r9 * 2.0)
			r8 = floor(r2)
			r2 = (r10 < 0.0)
			r14 = (r2 and 1.0 or 0.0)
			r2 = floor(r7)
			r7 = (r10 > 0.0)
			r10 = (r7 and 1.0 or 0.0)
			r7 = (r3 + (-0.18999999761581421))
			r15 = (0.0 - r14)
			r14 = (r15 + r10)
			r15 = (r3 + 0)
			r10 = (r3 + (-0.51999998092651367))
			r16 = fma(1.2424242944209507, r7, 0.2800000011920929)
			r17 = fma(1.2424242944209507, r7, 0.2800000011920929)
			r18 = (r8 < 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = fma(r15, 1.473684235292789, 0)
			r20 = fma(r15, 1.473684235292789, 0)
			r21 = fma(r15, 1.473684235292789, 0)
			r15 = (r2 < 0.0)
			r22 = (r15 and 1.0 or 0.0)
			r15 = fma(r10, 0.64583331263727695, 0.68999999761581421)
			r23 = (r2 > 0.0)
			r2 = (r23 and 1.0 or 0.0)
			r23 = fma(1.2424242944209507, r7, 0.2800000011920929)
			r7 = (r8 > 0.0)
			r8 = (r7 and 1.0 or 0.0)
			r7 = fma(r10, 0.64583331263727695, 0.68999999761581421)
			r24 = fma(r10, 0.64583331263727695, 0.68999999761581421)
			r10 = (0.0 - r22)
			r22 = (r10 + r2)
			r2 = (0.0 - r19)
			r19 = (r2 + r8)
			r2 = (r3 >= 0)
			r8 = (r2 and 1.0 or 0.0)
			r2 = (r1 * (-0.029146317580716615))
			r10 = (r3 >= 0.18999999761581421)
			r25 = (r10 and 1.0 or 0.0)
			r10 = (r5 * 0)
			r5 = (r12 * 0)
			r12 = (r11 * 0)
			r11 = fma(r8, 0, 0)
			r26 = fma(r8, 0, 0)
			r27 = fma(r8, 0, 0)
			r28 = (0.0 - r25)
			r29 = fma(r8, r28, r8)
			r8 = fma(r10, 2.0, 0)
			r10 = fma(r5, 2.0, 0)
			r5 = exp2(r2)
			r2 = fma(r12, 2.0, 0)
			r12 = A.InitRotateAttr[1]
			r28 = A.InitRotateAttr[2]
			r30 = A.InitRotateAttr[3]
			r31 = fma(r18, r29, r11)
			r11 = (r3 >= 0.51999998092651367)
			r18 = (r11 and 1.0 or 0.0)
			r11 = fma(r20, r29, r26)
			r20 = fma(r21, r29, r27)
			r29 = (r3 >= 1)
			r3 = (r29 and 1.0 or 0.0)
			r29 = (0.0 - r18)
			r21 = fma(r25, r29, r25)
			r25 = (r19 * 0)
			r19 = A.ScaleAttr[2]
			r29 = (r22 * 0)
			r22 = (0.0 - r3)
			r27 = fma(r18, r22, r18)
			r22 = fma(r5, (-50.000047683761295), 50.000047683761295)
			r5 = fma(r16, r21, r11)
			r16 = fma(r23, r21, r31)
			r31 = fma(r17, r21, r20)
			r17 = (r8 * r29)
			r20 = (r14 * 0)
			r14 = fma(r15, r27, r5)
			r5 = fma(r7, r27, r16)
			r16 = A.ScaleAttr[3]
			r7 = (r1 + D[2][4])
			r1 = fma(r24, r27, r31)
			r27 = fma(r17, (-2.0), r8)
			r8 = A.LocalVecAttr[1]
			r17 = A.LocalVecAttr[2]
			r31 = A.LocalVecAttr[3]
			r24 = (r29 * r12)
			r29 = (r10 * r25)
			r15 = (r2 * r20)
			r21 = (r25 * r28)
			r25 = (r20 * r30)
			r20 = fma(r24, (-2.0), r12)
			r24 = fma(r29, (-2.0), r10)
			r29 = fma(r15, (-2.0), r2)
			r2 = fma(r21, (-2.0), r28)
			r28 = fma(r3, 1, r5)
			r5 = fma(r25, (-2.0), r30)
			r30 = fma(r3, 1, r14)
			r14 = fma(r3, 1, r1)
			r1 = (r4 + (-0.5))
			r4 = (r6 + (-0.5))
			r6 = (r7 * (-0.029146317580716615))
			r3 = exp2(r6)
			r6 = fma((-49.498363421199251), r3, 49.498363421199251)
			r3 = (0.0 - r6)
			r6 = (r7 + r3)
			r3 = (r6 * 50.000047683761295)
			r6 = (r3 * 0)
			r3 = (r6 * 0)
			r25 = (r6 * 1)
			r21 = (r6 * 0)
			r6 = (r25 * K[20])
			r15 = (r25 * K[24])
			r10 = (r25 * K[18])
			r25 = (r9 + (-0.5))
			r9 = fma(r1, 0, r20)
			r20 = fma(r4, 6.2831854820251465, r5)
			r4 = fma(r3, K[9], r6)
			r6 = fma(r3, K[26], r15)
			r15 = fma(r3, K[30], r10)
			r3 = fma(r25, 0.34906584024429321, r2)
			r2 = fma(r27, r22, r9)
			r9 = fma(r29, r22, r20)
			r29 = (r7 * (-0.029146317580716615))
			r7 = exp2(r29)
			r29 = fma(r7, (-50.000047683761295), 50.000047683761295)
			r7 = fma(r24, r22, r3)
			r24 = A.ScaleAttr[4]
			r3 = (r13 * r28)
			r28 = sin(r2)
			r13 = A.LocalPosAttr[1]
			r22 = A.LocalPosAttr[2]
			r20 = A.LocalPosAttr[3]
			r27 = (r30 * r19)
			r30 = cos(r2)
			r2 = cos(r9)
			r19 = fma(r21, K[12], r4)
			r4 = sin(r9)
			r9 = (r14 * r16)
			K[14] = sin(r7)
			r16 = fma(r21, K[16], r15)
			r15 = cos(r7)
			r7 = fma(r21, K[17], r6)
			K[10] = (r27 * D[3][3])
			K[28] = (r3 * D[3][2])
			r3 = fma(r29, r17, r19)
			r19 = fma(r29, r8, r16)
			r8 = fma(r29, r31, r7)
			r29 = (r28 * r2)
			r31 = (r4 * r30)
			r7 = (r28 * r4)
			r16 = (r30 * r2)
			K[23] = (r4 * r15)
			r4 = (0.0 - r31)
			K[19] = fma(K[14], r29, r4)
			r4 = (0.0 - r29)
			K[21] = fma(K[14], r31, r4)
			r4 = fma(r19, r24, r13)
			K[29] = fma(K[14], r7, r16)
			K[27] = (r9 * D[3][4])
			K[7] = (r2 * r15)
			K[25] = fma(K[14], r16, r7)
			r16 = fma(r8, r24, r20)
			K[11] = (r28 * r15)
			K[8] = (r30 * r15)
			r15 = fma(r3, r24, r22)
			r3 = (r4 * D[6][1])
			r24 = (r4 * D[4][1])
			r22 = (r4 * D[5][1])
			r4 = fma(r15, D[6][2], r3)
			r3 = fma(r15, D[5][2], r22)
			r22 = fma(r15, D[4][2], r24)
			r15 = fma(r16, D[4][3], r22)
			r22 = fma(r16, D[5][3], r3)
			K[13] = (r15 + D[4][4])
			r15 = fma(r16, D[6][3], r4)
			K[22] = (r22 + D[5][4])
			K[15] = (r15 + D[6][4])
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
			r6 = (K[10] * r5)
			r5 = (K[28] * r8)
			r8 = (r6 * K[19])
			r9 = (r6 * K[29])
			r10 = (K[27] * r7)
			r7 = fma(r5, K[7], r8)
			r8 = (0.0 * r6)
			r11 = fma(r5, K[23], r9)
			r9 = (r6 * K[11])
			r6 = fma(K[25], r10, r7)
			r7 = fma(0.0, r5, r8)
			r8 = fma(K[21], r10, r11)
			r11 = (0.0 - r5)
			r5 = fma(K[14], r11, r9)
			r9 = (0.0 + r6)
			r6 = (0.0 + r8)
			r8 = fma(0.0, r10, r7)
			r7 = fma(K[8], r10, r5)
			r5 = (r9 * K[30])
			r10 = fma(r6, K[9], r5)
			r5 = (r9 * K[18])
			r11 = (0.0 + r7)
			r7 = (r9 * K[16])
			r9 = fma(r6, K[20], r5)
			r5 = fma(r11, K[26], r10)
			r10 = (r8 + 1.0)
			r8 = fma(r6, K[12], r7)
			r7 = fma(r11, K[24], r9)
			r9 = fma(K[13], r10, r5)
			r5 = fma(r11, K[17], r8)
			r11 = fma(K[22], r10, r7)
			r7 = (r9 * W[11][1])
			r8 = (r9 * W[10][1])
			r6 = (r9 * W[9][1])
			r12 = (r9 * W[8][1])
			r9 = fma(K[15], r10, r5)
			r10 = fma(r11, W[11][2], r7)
			r7 = fma(r11, W[10][2], r8)
			r8 = fma(r11, W[9][2], r6)
			r6 = fma(r11, W[8][2], r12)
			r11 = fma(r9, W[11][3], r10)
			r10 = fma(r9, W[10][3], r7)
			r7 = fma(r9, W[9][3], r8)
			r8 = fma(r9, W[8][3], r6)
			r9 = (r11 + W[11][4])
			r11 = (r10 + W[10][4])
			r10 = (r7 + W[9][4])
			r7 = (r8 + W[8][4])
			r2 = r7
			r3 = r10
			r1 = r11
			r4 = r9
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

