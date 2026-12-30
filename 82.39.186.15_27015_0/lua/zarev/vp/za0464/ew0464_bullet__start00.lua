-- oink.industries
-- lua source: lua/zarev/vp/za0464/ew0464_bullet__start00.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39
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
			r5 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[10][2], D[10][2], r2)
			r2 = A.ScaleAttr[1]
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r5)
			r9 = mn(0.0, r4)
			r10 = sqrt(r8)
			r11 = fma(D[10][3], D[10][3], r6)
			r6 = sqrt(r11)
			r12 = (r9 + (-0.0))
			r9 = clamp(r12, 0.0, 1.0)
			r12 = (r7 > 0.0)
			r13 = (r10 > 0.0)
			r14 = (r6 > 0.0)
			r15 = r7
			r7 = r6
			r6 = r10
			if r12 then
				r10 = rsq(r5)
				r15 = r10
			end
			r10 = (r9 + r2)
			r9 = r15
			if r13 then
				r15 = rsq(r8)
				r8 = r15
			else
				r8 = 0
			end
			r15 = r8
			if (not r12) then
				r9 = 0
			end
			K[24] = r9
			if (not r12) then
				r7 = 0
			end
			K[30] = r7
			if r14 then
				r7 = rsq(r11)
				r11 = r7
			else
				r11 = 0
			end
			r7 = r11
			if r12 then
				r11 = (r9 * D[8][1])
				r6 = r11
			end
			K[16] = r6
			if r12 then
				r6 = (r9 * D[9][1])
				K[30] = r6
			end
			if r13 then
				r6 = (r8 * D[8][2])
				r11 = r6
			else
				r11 = 0
			end
			K[14] = r11
			if r13 then
				r11 = (r8 * D[9][2])
				r6 = r11
			else
				r6 = 0
			end
			K[23] = r6
			if r12 then
				r6 = (r9 * D[10][1])
				K[24] = r6
			end
			if r13 then
				r6 = (r8 * D[10][2])
				r15 = r6
			end
			K[21] = r15
			if (not r12) then
				K[16] = 0
			end
			if (not r13) then
				K[21] = 0
			end
			if (not r13) then
				K[23] = 0
			end
			if (not r13) then
				K[14] = 0
			end
			if (not r14) then
				r7 = 0
			end
			K[15] = r7
			if r14 then
				r13 = (r7 * D[8][3])
				r12 = r13
			else
				r12 = 0
			end
			K[22] = r12
			if r14 then
				r12 = (r7 * D[9][3])
				K[7] = r12
			else
				K[7] = 0
			end
			if r14 then
				r12 = (r7 * D[10][3])
				K[15] = r12
			end
			if (not r14) then
				K[22] = 0
			end
			r14 = (1.0 / r3)
			r3 = (r1 * r14)
			r14 = A.RandomAttr[3]
			r12 = A.RandomAttr[2]
			r7 = (r4 * 2.0)
			r13 = floor(r7)
			r7 = (r13 < 0.0)
			r15 = (r7 and 1.0 or 0.0)
			r7 = (r13 > 0.0)
			r13 = (r7 and 1.0 or 0.0)
			r7 = (r14 * 2.0)
			r6 = floor(r7)
			r7 = (0.0 - r15)
			r15 = (r7 + r13)
			r13 = (r3 + (-0.20000000298023224))
			r7 = (r12 * 2.0)
			r8 = floor(r7)
			r7 = (r3 + 0)
			r9 = fma(3.1176468577351972, r13, 3.8599998950958252)
			r11 = fma(3.0588247875028696, r13, 3.8599998950958252)
			r2 = fma(3.1176468577351972, r13, 3.8599998950958252)
			r13 = (r3 + (-0.37000000476837158))
			r5 = (r3 + (-0.10000000149011612))
			r16 = (r3 + (-0.64999997615814209))
			r17 = fma(r7, 12.000000298023219, 2.059999942779541)
			r18 = (r6 < 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = fma(1.1071427659112487, r13, 4.3899998664855957)
			r20 = (r6 > 0.0)
			r6 = (r20 and 1.0 or 0.0)
			r20 = fma(1.1428561697199857, r13, 4.380000114440918)
			r21 = fma(1.1071427659112487, r13, 4.3899998664855957)
			r13 = fma(r7, 12.000000298023219, 2.059999942779541)
			r22 = fma(r7, 12.000000298023219, 2.059999942779541)
			r7 = fma(5.9999989569187315, r5, 3.2599999904632568)
			r23 = fma(5.9999989569187315, r5, 3.2599999904632568)
			r24 = fma(5.9999989569187315, r5, 3.2599999904632568)
			r5 = fma(r16, 0.80000054495671513, 4.6999998092651367)
			r25 = fma(r16, 0.85714334371135281, 4.6999998092651367)
			r26 = fma(r16, 0.80000054495671513, 4.6999998092651367)
			r16 = (0.0 - r19)
			r19 = (r16 + r6)
			r16 = (r12 + r14)
			r6 = (r4 + r12)
			r27 = (r4 + r14)
			r28 = fma(r16, 0.5, (-0.5))
			r16 = fma(r6, 0.5, (-0.5))
			r6 = fma(r27, 0.5, (-0.5))
			r27 = (r1 * (-0.074000599547213899))
			r29 = (r8 < 0.0)
			r30 = (r29 and 1.0 or 0.0)
			r29 = (r28 * 0)
			r28 = (r16 * 0)
			r16 = (r6 * 0)
			r6 = (r15 * 0)
			r15 = (r8 > 0.0)
			r8 = (r15 and 1.0 or 0.0)
			r15 = fma(r29, 2.0, 0.052359879016876221)
			r29 = fma(r28, 2.0, 0)
			r28 = fma(r16, 2.0, 0)
			r16 = (0.0 - r30)
			r30 = (r16 + r8)
			r8 = A.InitRotateAttr[1]
			r16 = A.InitRotateAttr[2]
			r31 = A.InitRotateAttr[3]
			r32 = exp2(r27)
			r27 = (r3 >= 0)
			r33 = (r27 and 1.0 or 0.0)
			r27 = (r3 >= 0.10000000149011612)
			r34 = (r27 and 1.0 or 0.0)
			r27 = (r30 * 0)
			r30 = (r3 >= 0.20000000298023224)
			r35 = (r30 and 1.0 or 0.0)
			r30 = fma(r33, (-2.059999942779541), 2.059999942779541)
			r36 = fma(r33, (-2.059999942779541), 2.059999942779541)
			r37 = fma(r33, (-2.059999942779541), 2.059999942779541)
			r38 = (0.0 - r34)
			r39 = fma(r33, r38, r33)
			r33 = (0.0 - r35)
			r38 = fma(r34, r33, r34)
			r34 = (r3 >= 0.37000000476837158)
			r33 = (r34 and 1.0 or 0.0)
			r34 = fma(r32, (-19.999995231629555), 19.999995231629555)
			r32 = fma(r17, r39, r30)
			r30 = fma(r13, r39, r36)
			r13 = fma(r22, r39, r37)
			r22 = (0.0 - r33)
			r37 = fma(r35, r22, r35)
			r35 = (r3 >= 0.64999997615814209)
			r22 = (r35 and 1.0 or 0.0)
			r35 = fma(r7, r38, r32)
			r7 = fma(r23, r38, r30)
			r30 = (r19 * 0)
			r19 = fma(r24, r38, r13)
			r13 = (r29 * r27)
			r38 = (r27 * r8)
			r27 = fma(r9, r37, r35)
			r35 = fma(r11, r37, r7)
			r7 = (r6 * r31)
			r11 = fma(r2, r37, r19)
			r19 = fma(r13, (-2.0), r29)
			r29 = (r15 * r30)
			r13 = (r30 * r16)
			r30 = fma(r38, (-2.0), r8)
			r8 = (0.0 - r22)
			r38 = fma(r33, r8, r33)
			r8 = (r3 >= 1)
			r3 = (r8 and 1.0 or 0.0)
			r8 = (r28 * r6)
			r6 = fma(r7, (-2.0), r31)
			r31 = fma(r29, (-2.0), r15)
			r29 = (r4 + (-0.5))
			r4 = fma(r18, r38, r27)
			r18 = fma(r20, r38, r35)
			r20 = A.ScaleAttr[2]
			r35 = (0.0 - r3)
			r27 = fma(r22, r35, r22)
			r22 = fma(r8, (-2.0), r28)
			r8 = fma(r13, (-2.0), r16)
			r16 = (r12 + (-0.5))
			r12 = fma(r29, 0, r30)
			r29 = fma(r21, r38, r11)
			r11 = fma(r5, r27, r4)
			r5 = (r14 + (-0.5))
			r14 = fma(r16, 6.2831854820251465, r8)
			r16 = fma(r19, r34, r12)
			r19 = A.ScaleAttr[3]
			r12 = fma(r25, r27, r18)
			r25 = A.ScaleAttr[4]
			r18 = fma(r26, r27, r29)
			r29 = fma(r3, 4.9800000190734863, r11)
			r11 = fma(r5, 0, r6)
			r6 = (r1 + D[2][4])
			r1 = fma(r31, r34, r14)
			r31 = fma(r3, 5, r12)
			r12 = fma(r3, 4.9800000190734863, r18)
			r18 = A.LocalVecAttr[1]
			r3 = A.LocalVecAttr[2]
			r14 = A.LocalVecAttr[3]
			r5 = (r10 * r29)
			r29 = A.LocalPosAttr[1]
			r10 = A.LocalPosAttr[2]
			r27 = A.LocalPosAttr[3]
			r26 = fma(r22, r34, r11)
			r34 = (r6 * r6)
			r22 = (r31 * r20)
			r20 = cos(r16)
			r31 = sin(r16)
			r16 = (r34 * 0)
			r34 = cos(r26)
			r11 = sin(r26)
			K[26] = (r22 * D[3][3])
			r22 = cos(r1)
			r26 = sin(r1)
			r1 = (r12 * r19)
			K[25] = (r5 * D[3][2])
			r5 = (r16 * 0.5)
			r12 = (r5 * (-1))
			r5 = (r16 * 0.5)
			r19 = (r5 * 0)
			r5 = (r16 * 0.5)
			r16 = (r5 * 0)
			r5 = fma(r6, r18, r16)
			K[20] = (r1 * D[3][4])
			K[19] = (r34 * r22)
			K[27] = (0.0 - r11)
			r1 = (r31 * r26)
			r16 = (r20 * r22)
			K[28] = (r34 * r20)
			r18 = fma(r6, r3, r12)
			K[8] = (r34 * r26)
			r3 = (r31 * r22)
			r22 = (r20 * r26)
			K[29] = (r34 * r31)
			K[9] = fma(r11, r16, r1)
			r34 = fma(r5, r25, r29)
			r5 = (0.0 - r3)
			K[13] = fma(r11, r22, r5)
			r5 = (0.0 - r22)
			K[11] = fma(r11, r3, r5)
			r3 = fma(r6, r14, r19)
			K[17] = fma(r11, r1, r16)
			r11 = fma(r18, r25, r10)
			r18 = (r34 * D[4][1])
			r10 = (r34 * D[6][1])
			r1 = (r34 * D[5][1])
			r34 = fma(r3, r25, r27)
			r25 = fma(r11, D[4][2], r18)
			r18 = fma(r11, D[6][2], r10)
			r10 = fma(r11, D[5][2], r1)
			r1 = fma(r34, D[4][3], r25)
			r25 = fma(r34, D[5][3], r10)
			K[10] = (r1 + D[4][4])
			K[12] = (r25 + D[5][4])
			r25 = fma(r34, D[6][3], r18)
			K[18] = (r25 + D[6][4])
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[26] * r8)
			r8 = (K[25] * r6)
			r6 = (r5 * K[27])
			r9 = (K[20] * r7)
			r7 = fma(r8, K[19], r6)
			r6 = (r5 * K[28])
			r10 = fma(K[8], r9, r7)
			r7 = (r5 * K[29])
			r11 = fma(r8, K[9], r6)
			r6 = (0.0 + r10)
			r10 = fma(r8, K[11], r7)
			r7 = fma(K[13], r9, r11)
			r11 = (0.0 * r5)
			r5 = (r6 * K[16])
			r12 = fma(r9, K[17], r10)
			r10 = (0.0 + r7)
			r7 = fma(0.0, r8, r11)
			r11 = (r6 * K[30])
			r8 = fma(r10, K[14], r5)
			r5 = (0.0 + r12)
			r12 = fma(0.0, r9, r7)
			r7 = (r6 * K[24])
			r6 = fma(r10, K[23], r11)
			r11 = fma(r5, K[22], r8)
			r8 = (r12 + 1.0)
			r12 = fma(r10, K[21], r7)
			r7 = fma(r5, K[7], r6)
			r6 = fma(K[10], r8, r11)
			r11 = fma(r5, K[15], r12)
			r5 = fma(K[12], r8, r7)
			r7 = (r6 * W[0][1])
			r12 = (r6 * W[1][1])
			r10 = (r6 * W[2][1])
			r9 = fma(K[18], r8, r11)
			r11 = (r6 * W[8][1])
			r8 = fma(r5, W[0][2], r7)
			r7 = fma(r5, W[1][2], r12)
			r12 = fma(r5, W[2][2], r10)
			r10 = (r6 * W[3][1])
			r13 = fma(r9, W[0][3], r8)
			r8 = fma(r9, W[1][3], r7)
			r7 = fma(r9, W[2][3], r12)
			r12 = fma(r5, W[3][2], r10)
			r10 = (r13 + W[0][4])
			r13 = (r8 + W[1][4])
			r8 = (r7 + W[2][4])
			r7 = fma(r9, W[3][3], r12)
			r12 = (r10 * W[7][1])
			r14 = (r10 * W[6][1])
			r10 = (r8 + 0.20000000298023224)
			r8 = (r7 + W[3][4])
			r7 = fma(r13, W[7][2], r12)
			r12 = fma(r13, W[6][2], r14)
			r14 = (r6 * W[11][1])
			r13 = (r6 * W[9][1])
			r6 = fma(r10, W[7][3], r7)
			r7 = fma(r10, W[6][3], r12)
			r12 = fma(r5, W[11][2], r14)
			r14 = fma(r5, W[9][2], r13)
			r13 = fma(r5, W[8][2], r11)
			r5 = fma(r8, W[7][4], r6)
			r6 = fma(r8, W[6][4], r7)
			r7 = (1.0 / r5)
			r5 = fma(r9, W[11][3], r12)
			r12 = fma(r9, W[9][3], r14)
			r14 = fma(r9, W[8][3], r13)
			r13 = (r5 + W[11][4])
			r5 = (r12 + W[9][4])
			r3 = r13
			r12 = (r14 + W[8][4])
			r4 = r5
			r5 = (r6 * r7)
			r2 = r12
			r12 = (r5 * r13)
			r1 = r12
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

