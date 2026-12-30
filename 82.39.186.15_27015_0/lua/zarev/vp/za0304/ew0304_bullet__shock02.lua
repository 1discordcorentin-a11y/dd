-- oink.industries
-- lua source: lua/zarev/vp/za0304/ew0304_bullet__shock02.lua
local H = ...
local band = H.band
local clamp = H.clamp
local exp2 = H.exp2
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18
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
			r1 = A.ScaleAttr[1]
			r4 = mn(0.0, r2)
			r2 = (r4 + (-0.0))
			r4 = clamp(r2, 0.0, 1.0)
			r2 = (r4 + r1)
			r1 = (1.0 / r3)
			r3 = (K[5] * r1)
			K[12] = A.LocalVecAttr[1]
			K[33] = A.LocalVecAttr[2]
			K[28] = A.LocalVecAttr[3]
			r1 = (K[5] + D[2][4])
			r4 = (K[5] < 0.0010000000474974513)
			r5 = ((-0.089267341756292667) * r1)
			r6 = exp2(r5)
			r5 = fma((-16.161509815523335), r6, 16.161509815523335)
			r6 = (0.0 - r5)
			r5 = (r6 + r1)
			r6 = (r5 * 16.666666004392862)
			r5 = (r6 * 0)
			r6 = (r5 * 0)
			r7 = (r5 * (-1))
			r8 = (r5 * 0)
			r5 = ((-0.089267341756292667) * r1)
			r1 = exp2(r5)
			r5 = fma(r1, (-16.666666004392862), 16.666666004392862)
			r1 = fma(r5, K[12], r6)
			r6 = fma(r5, K[33], r7)
			r7 = fma(r5, K[28], r8)
			r5 = (K[5] * (-0.089267341756292667))
			r8 = exp2(r5)
			r5 = fma((-16.161509815523335), r8, 16.161509815523335)
			r8 = (0.0 - r5)
			r5 = (K[5] + r8)
			r8 = (r5 * 16.666666004392862)
			r5 = (r8 * 0)
			r8 = (r5 * 0)
			r9 = (r5 * (-1))
			r10 = (r5 * 0)
			r5 = (K[5] * (-0.089267341756292667))
			r11 = exp2(r5)
			r5 = fma(r11, (-16.666666004392862), 16.666666004392862)
			r11 = fma(r5, K[12], r8)
			r8 = fma(r5, K[33], r9)
			r9 = fma(r5, K[28], r10)
			K[13] = r11
			K[10] = r8
			K[21] = r9
			if r4 then
				r4 = (K[12] * K[12])
				r9 = fma(K[33], K[33], r4)
				r4 = fma(K[28], K[28], r9)
				r9 = rsq(r4)
				r4 = (r9 * K[33])
				r8 = (r9 * K[12])
				r11 = (r9 * K[28])
				r9 = fma(r4, (-0.0010000000474974513), r6)
				r4 = fma(r8, (-0.0010000000474974513), r1)
				r8 = fma(r11, (-0.0010000000474974513), r7)
				K[13] = r4
				K[10] = r9
				K[21] = r8
			end
			r8 = (0.0 - K[13])
			r9 = (r1 + r8)
			r8 = (0.0 - K[10])
			r4 = (r6 + r8)
			r8 = (0.0 - K[21])
			r11 = (r7 + r8)
			r8 = (r9 * D[4][1])
			r5 = (r9 * D[5][1])
			r10 = (r9 * D[6][1])
			r9 = fma(r4, D[4][2], r8)
			r8 = fma(r4, D[5][2], r5)
			r5 = fma(r11, D[4][3], r9)
			r9 = fma(r4, D[6][2], r10)
			r4 = fma(r11, D[5][3], r8)
			r8 = (0.0 + r5)
			r5 = fma(r11, D[6][3], r9)
			r9 = (0.0 + r4)
			r4 = (r8 * r8)
			r11 = (0.0 + r5)
			r5 = fma(r9, r9, r4)
			r4 = fma(r11, r11, r5)
			r5 = sqrt(r4)
			r4 = (r5 < 0.0010000000474974513)
			r5 = (r3 + 0)
			r10 = (r3 >= 0)
			r12 = (r10 and 1.0 or 0.0)
			K[29] = r8
			K[27] = r9
			K[16] = r11
			if r4 then
				r4 = (r1 * D[6][1])
				r11 = (r1 * D[5][1])
				r9 = (r1 * D[4][1])
				r8 = fma(r6, D[6][2], r4)
				r4 = fma(r6, D[5][2], r11)
				r11 = fma(r6, D[4][2], r9)
				r9 = fma(r7, D[6][3], r8)
				r8 = fma(r7, D[5][3], r4)
				r4 = fma(r7, D[4][3], r11)
				r11 = (0.0 + r9)
				r9 = (0.0 + r8)
				r8 = (0.0 + r4)
				K[29] = r8
				K[27] = r9
				K[16] = r11
			end
			r11 = (K[29] * K[29])
			r9 = fma(r12, 0, 0)
			r8 = (r3 >= 0.14000000059604645)
			r4 = (r8 and 1.0 or 0.0)
			r8 = fma(r12, (-0.41999998688697815), 0.41999998688697815)
			r10 = fma(K[27], K[27], r11)
			r11 = (0.0 - r4)
			r13 = fma(r12, r11, r12)
			r11 = fma(r5, 7.8571427811165249, 0.41999998688697815)
			r12 = fma(K[16], K[16], r10)
			r10 = rsq(r12)
			r12 = fma(r11, r13, r8)
			r11 = (r3 + (-0.14000000059604645))
			r8 = (r3 >= 0.46000000834465027)
			r14 = (r8 and 1.0 or 0.0)
			r8 = A.ScaleAttr[2]
			r15 = (r3 + (-0.46000000834465027))
			r16 = (r3 >= 1)
			r3 = (r16 and 1.0 or 0.0)
			r16 = fma(0.90624985884642573, r11, 1.5199999809265137)
			r17 = (0.0 - r14)
			r18 = fma(r4, r17, r4)
			r4 = fma(r5, 6.4285712309029641, 0)
			K[19] = (r10 * K[27])
			K[18] = (r10 * K[16])
			r5 = fma(0.3518519632528529, r15, 1.809999942779541)
			r17 = fma(r16, r18, r12)
			r12 = (0.0 - r3)
			r16 = fma(r14, r12, r14)
			r14 = fma(2.0624998457497021, r11, 0.89999997615814209)
			r11 = (0.0 - W[16][3])
			r12 = (K[19] * r11)
			r11 = fma(r4, r13, r9)
			K[25] = (r10 * K[29])
			r10 = (0.0 - W[16][1])
			r13 = (K[18] * r10)
			r10 = fma(0.81481493337000865, r15, 1.559999942779541)
			r15 = fma(r5, r16, r17)
			r17 = (0.0 - W[16][2])
			r5 = (0.0 - r12)
			r12 = fma(K[18], r17, r5)
			r17 = fma(r14, r18, r11)
			K[32] = A.ScaleAttr[4]
			r11 = (0.0 - W[16][2])
			r14 = (K[25] * r11)
			r11 = (0.0 - W[16][3])
			r18 = (0.0 - r13)
			r13 = fma(K[25], r11, r18)
			r18 = fma(r3, 2, r15)
			r15 = (r12 * r12)
			r11 = fma(r10, r16, r17)
			r17 = (0.0 - W[16][1])
			r10 = (0.0 - r14)
			r14 = fma(K[19], r17, r10)
			r10 = (r18 * r8)
			r8 = fma(r13, r13, r15)
			r15 = fma(r3, 2, r11)
			K[14] = (r10 * D[3][3])
			r10 = fma(r14, r14, r8)
			r8 = (r2 * r15)
			r15 = rsq(r10)
			K[26] = (r8 * D[3][2])
			r8 = A.LocalPosAttr[1]
			r10 = A.LocalPosAttr[2]
			r2 = A.LocalPosAttr[3]
			K[8] = (r12 * r15)
			K[31] = (r13 * r15)
			K[30] = (r14 * r15)
			r15 = fma(r1, K[32], r8)
			K[11] = fma(r6, K[32], r10)
			r6 = fma(r7, K[32], r2)
			r2 = (r15 * D[6][1])
			r7 = (r15 * D[4][1])
			r10 = (r15 * D[5][1])
			r15 = fma(K[11], D[6][2], r2)
			r2 = fma(K[11], D[4][2], r7)
			r7 = fma(K[11], D[5][2], r10)
			r10 = fma(r6, D[4][3], r2)
			r2 = fma(r6, D[5][3], r7)
			r7 = fma(r6, D[6][3], r15)
			K[22] = (r10 + D[4][4])
			K[24] = (r2 + D[5][4])
			K[23] = (r7 + D[6][4])
			r7 = (0.0 - W[17][1])
			r2 = (K[22] + r7)
			r7 = (0.0 - W[17][2])
			r10 = (K[24] + r7)
			K[9] = (0.0 - K[24])
			K[20] = (0.0 - K[23])
			r7 = (r2 * r2)
			r2 = (0.0 - W[17][3])
			r15 = (K[23] + r2)
			r2 = fma(r10, r10, r7)
			K[17] = (0.0 - K[22])
			r7 = fma(r15, r15, r2)
			r2 = sqrt(r7)
			r7 = mn(r2, 4)
			K[15] = (r7 * 0.25)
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
		r3 = 0
		r4 = 1
	else
		if K[6] then
			r1 = i2f(K[4])
		end
		if (not K[7]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, 0.80000001192092896, r9)
			r9 = fma(0.5, 0, r8)
			r8 = (K[14] * r5)
			r5 = (K[25] * r8)
			r7 = (K[19] * r8)
			r6 = (K[18] * r8)
			r10 = (K[26] * r9)
			r9 = fma(r10, K[8], r5)
			r5 = fma(r10, K[31], r7)
			r7 = fma(r10, K[30], r6)
			r10 = (0.0 + r9)
			r9 = (0.0 + r5)
			r5 = (r10 * r10)
			r6 = (0.0 + r7)
			r11 = fma(r9, r9, r5)
			r5 = fma(r6, r6, r11)
			r11 = sqrt(r5)
			r12 = (r11 > 0.0)
			r11 = (r10 + K[22])
			r13 = (r9 + K[24])
			r14 = (r6 + K[23])
			r15 = K[32]
			r16 = r7
			r7 = K[11]
			r17 = r8
			r8 = K[29]
			r18 = K[27]
			r19 = K[16]
			r20 = r13
			r21 = r14
			r22 = r11
			if r12 then
				r12 = (0.0 < D[2][4])
				if r12 then
					r15 = D[2][4]
				end
				if r12 then
					r23 = (1.0 / r15)
					r16 = r23
				end
				r23 = r16
				if r12 then
					r15 = (r16 * K[29])
					r7 = r15
				end
				r15 = r7
				if r12 then
					r7 = (r16 * K[27])
					r17 = r7
				end
				r7 = r17
				if r12 then
					r17 = (r16 * K[16])
					r23 = r17
				end
				r17 = r23
				if (not r12) then
					r12 = (K[5] + 1.0)
					r23 = ((-0.089267341756292667) * r12)
					r16 = exp2(r23)
					r23 = fma((-16.161509815523335), r16, 16.161509815523335)
					r16 = (0.0 - r23)
					r23 = (r12 + r16)
					r16 = (r23 * 16.666666004392862)
					r23 = (r16 * 0)
					r16 = (r23 * 0)
					r24 = (r23 * (-1))
					r25 = (r23 * 0)
					r23 = ((-0.089267341756292667) * r12)
					r12 = exp2(r23)
					r23 = fma(r12, (-16.666666004392862), 16.666666004392862)
					r12 = fma(r23, K[12], r16)
					r16 = fma(r23, K[33], r24)
					r24 = fma(r23, K[28], r25)
					r23 = (0.0 - K[13])
					r25 = (r12 + r23)
					r12 = (0.0 - K[10])
					r23 = (r16 + r12)
					r16 = (0.0 - K[21])
					r12 = (r24 + r16)
					r24 = (r25 * D[4][1])
					r16 = (r25 * D[5][1])
					r26 = (r25 * D[6][1])
					r25 = fma(r23, D[4][2], r24)
					r24 = fma(r23, D[5][2], r16)
					r16 = fma(r23, D[6][2], r26)
					r23 = fma(r12, D[4][3], r25)
					r25 = fma(r12, D[5][3], r24)
					r24 = fma(r12, D[6][3], r16)
					r16 = (0.0 + r23)
					r23 = (0.0 + r25)
					r25 = (0.0 + r24)
					r8 = r16
					r18 = r23
					r19 = r25
					r15 = r16
					r17 = r25
					r7 = r23
				end
				r23 = (r8 * r8)
				r25 = rsq(r5)
				r5 = fma(r18, r18, r23)
				r23 = fma(r19, r19, r5)
				r5 = (r10 * r25)
				r10 = sqrt(r23)
				r16 = (r9 * r25)
				r9 = (r6 * r25)
				r25 = (r10 > 0.0)
				if r25 then
					r25 = (r15 * 1)
					r15 = rsq(r23)
					r23 = (r15 * r8)
					r8 = (r15 * r18)
					r18 = (r5 * r23)
					r23 = (r15 * r19)
					r19 = fma(r16, r8, r18)
					r18 = (r17 * 1)
					r17 = fma(r9, r23, r19)
					r23 = (r7 * 1)
					r7 = fma(r17, r25, r11)
					r25 = fma(r17, r23, r13)
					r13 = fma(r17, r18, r14)
					r20 = r25
					r21 = r13
					r22 = r7
				end
			end
			r7 = (K[9] + r20)
			r20 = (K[20] + r21)
			r21 = (K[17] + r22)
			r22 = fma(K[15], r21, K[22])
			r21 = fma(K[15], r7, K[24])
			r7 = fma(K[15], r20, K[23])
			r20 = (r22 * W[0][1])
			r13 = (r22 * W[1][1])
			r25 = (r22 * W[2][1])
			r18 = (r22 * W[9][1])
			r17 = fma(r21, W[0][2], r20)
			r20 = fma(r21, W[1][2], r13)
			r13 = fma(r21, W[2][2], r25)
			r25 = (r22 * W[3][1])
			r14 = fma(r7, W[0][3], r17)
			r17 = fma(r21, W[9][2], r18)
			r18 = fma(r7, W[1][3], r20)
			r20 = fma(r7, W[2][3], r13)
			r13 = (r14 + W[0][4])
			r14 = fma(r21, W[3][2], r25)
			r25 = (r18 + W[1][4])
			r18 = (r20 + W[2][4])
			r20 = (r13 * W[7][1])
			r23 = fma(r7, W[3][3], r14)
			r14 = (r13 * W[6][1])
			r13 = (r18 + 0)
			r18 = fma(r7, W[9][3], r17)
			r17 = fma(r25, W[7][2], r20)
			r20 = (r23 + W[3][4])
			r23 = fma(r25, W[6][2], r14)
			r14 = (r22 * W[11][1])
			r25 = (r22 * W[8][1])
			r22 = fma(r13, W[7][3], r17)
			r17 = (r18 + W[9][4])
			r18 = fma(r13, W[6][3], r23)
			r13 = fma(r21, W[11][2], r14)
			r14 = fma(r21, W[8][2], r25)
			r21 = fma(r20, W[7][4], r22)
			r22 = (1.0 / r21)
			r21 = fma(r20, W[6][4], r18)
			r20 = fma(r7, W[11][3], r13)
			r13 = fma(r7, W[8][3], r14)
			r14 = (r20 + W[11][4])
			r20 = (r13 + W[8][4])
			r13 = (r21 * r22)
			r21 = (r14 * r13)
			r3 = r20
			r2 = r17
			r1 = r21
			r4 = r14
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

