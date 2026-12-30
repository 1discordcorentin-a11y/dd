-- oink.industries
-- lua source: lua/zarev/vp/za0304/ew0304_impact__shock06_white.lua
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
			r4 = (1.0 / r3)
			r3 = (K[5] * r4)
			K[34] = A.LocalVecAttr[1]
			K[14] = A.LocalVecAttr[2]
			K[33] = A.LocalVecAttr[3]
			r4 = (K[5] + D[2][4])
			K[26] = A.EmtMat2Attr[1]
			K[13] = A.EmtMat2Attr[2]
			K[15] = A.EmtMat2Attr[3]
			r1 = (K[5] < 0.0010000000474974513)
			K[8] = A.EmtMat0Attr[1]
			K[27] = A.EmtMat0Attr[2]
			K[17] = A.EmtMat0Attr[3]
			K[28] = A.EmtMat1Attr[1]
			K[25] = A.EmtMat1Attr[2]
			K[38] = A.EmtMat1Attr[3]
			r5 = ((-0.074000599547213899) * r4)
			r6 = exp2(r5)
			r5 = fma((-19.495720694526682), r6, 19.495720694526682)
			r6 = (0.0 - r5)
			r5 = (r6 + r4)
			r6 = (r5 * 19.999995231629555)
			r5 = (r6 * 0)
			r6 = (r5 * 0)
			r7 = (r5 * (-1))
			r8 = (r5 * 0)
			r5 = ((-0.074000599547213899) * r4)
			r4 = exp2(r5)
			r5 = fma(r4, (-19.999995231629555), 19.999995231629555)
			r4 = fma(r5, K[34], r6)
			r6 = fma(r5, K[14], r7)
			r7 = fma(r5, K[33], r8)
			r8 = (K[5] * (-0.074000599547213899))
			r5 = exp2(r8)
			r8 = fma((-19.495720694526682), r5, 19.495720694526682)
			r5 = (0.0 - r8)
			r8 = (K[5] + r5)
			r5 = (r8 * 19.999995231629555)
			r8 = (r5 * 0)
			r5 = (r8 * 0)
			r9 = (r8 * (-1))
			r10 = (r8 * 0)
			r8 = (K[5] * (-0.074000599547213899))
			r11 = exp2(r8)
			r8 = fma(r11, (-19.999995231629555), 19.999995231629555)
			r11 = fma(r8, K[34], r5)
			r5 = fma(r8, K[14], r9)
			r9 = fma(r8, K[33], r10)
			K[32] = r11
			K[30] = r5
			K[29] = r9
			if r1 then
				r1 = (K[34] * K[34])
				r9 = fma(K[14], K[14], r1)
				r1 = fma(K[33], K[33], r9)
				r9 = rsq(r1)
				r1 = (r9 * K[14])
				r5 = (r9 * K[34])
				r11 = (r9 * K[33])
				r9 = fma(r1, (-0.0010000000474974513), r6)
				r1 = fma(r5, (-0.0010000000474974513), r4)
				r5 = fma(r11, (-0.0010000000474974513), r7)
				K[32] = r1
				K[30] = r9
				K[29] = r5
			end
			r5 = (0.0 - K[32])
			r9 = (r4 + r5)
			r5 = (0.0 - K[30])
			r1 = (r6 + r5)
			r5 = (0.0 - K[29])
			r11 = (r7 + r5)
			r5 = (r9 * K[8])
			r10 = (r9 * K[28])
			r8 = (r9 * K[26])
			r9 = fma(r1, K[27], r5)
			r5 = fma(r1, K[25], r10)
			r10 = fma(r1, K[13], r8)
			r1 = fma(r11, K[17], r9)
			r9 = fma(r11, K[38], r5)
			r5 = fma(r11, K[15], r10)
			r10 = (0.0 + r1)
			r1 = (0.0 + r9)
			r9 = (0.0 + r5)
			r5 = (r10 * r10)
			r11 = fma(r1, r1, r5)
			r5 = fma(r9, r9, r11)
			r11 = sqrt(r5)
			r5 = (r11 < 0.0010000000474974513)
			r11 = (r3 >= 0)
			r8 = (r11 and 1.0 or 0.0)
			K[22] = r10
			K[23] = r1
			K[24] = r9
			if r5 then
				r5 = (r4 * K[26])
				r9 = (r4 * K[28])
				r1 = (r4 * K[8])
				r10 = fma(r6, K[13], r5)
				r5 = fma(r6, K[25], r9)
				r9 = fma(r6, K[27], r1)
				r1 = fma(r7, K[15], r10)
				r10 = fma(r7, K[38], r5)
				r5 = fma(r7, K[17], r9)
				r9 = (0.0 + r1)
				r1 = (0.0 + r10)
				r10 = (0.0 + r5)
				K[22] = r10
				K[23] = r1
				K[24] = r9
			end
			r9 = (K[22] * K[22])
			r1 = (r3 + 0)
			r10 = fma(K[23], K[23], r9)
			r9 = fma(r1, 7.8571427811165249, 0.41999998688697815)
			r5 = (r3 >= 0.14000000059604645)
			r11 = (r5 and 1.0 or 0.0)
			r5 = fma(r8, 0, 0)
			r12 = fma(r8, (-0.41999998688697815), 0.41999998688697815)
			r13 = fma(K[24], K[24], r10)
			r10 = (r3 + (-0.14000000059604645))
			r14 = rsq(r13)
			r13 = (0.0 - r11)
			r15 = fma(r8, r13, r8)
			r8 = (r3 >= 0.46000000834465027)
			r13 = (r8 and 1.0 or 0.0)
			r8 = (r3 + (-0.46000000834465027))
			r16 = fma(0.90624985884642573, r10, 1.5199999809265137)
			r17 = fma(r9, r15, r12)
			r9 = fma(r1, 6.4285712309029641, 0)
			r1 = (0.0 - r13)
			r12 = fma(r11, r1, r11)
			r11 = A.ScaleAttr[2]
			r1 = (r3 >= 1)
			r3 = (r1 and 1.0 or 0.0)
			K[9] = (r14 * K[23])
			r1 = fma(2.0624998457497021, r10, 0.89999997615814209)
			r10 = fma(r16, r12, r17)
			r17 = fma(r8, 0.3518519632528529, 1.809999942779541)
			r16 = (0.0 - r3)
			r18 = fma(r13, r16, r13)
			K[18] = (r14 * K[24])
			r16 = (0.0 - W[16][3])
			r13 = (K[9] * r16)
			r16 = fma(r9, r15, r5)
			r9 = fma(r8, 0.81481493337000865, 1.559999942779541)
			K[11] = (r14 * K[22])
			r14 = fma(r17, r18, r10)
			r10 = A.ScaleAttr[4]
			r17 = (0.0 - W[16][1])
			r8 = (K[18] * r17)
			r17 = (0.0 - W[16][2])
			r15 = (0.0 - r13)
			r13 = fma(K[18], r17, r15)
			r17 = fma(r1, r12, r16)
			r1 = (0.0 - W[16][2])
			r12 = (K[11] * r1)
			r1 = fma(r3, 2, r14)
			r14 = (0.0 - W[16][3])
			r16 = (0.0 - r8)
			r8 = fma(K[11], r14, r16)
			r16 = (r13 * r13)
			r14 = fma(r9, r18, r17)
			r17 = (0.0 - W[16][1])
			r18 = (0.0 - r12)
			r12 = fma(K[9], r17, r18)
			r17 = (r1 * r11)
			r11 = fma(r8, r8, r16)
			r16 = fma(r3, 2, r14)
			K[37] = (r17 * D[3][3])
			r17 = fma(r12, r12, r11)
			r11 = (r2 * r16)
			r16 = rsq(r17)
			K[12] = (r11 * D[3][2])
			r11 = A.LocalPosAttr[1]
			r17 = A.LocalPosAttr[2]
			r2 = A.LocalPosAttr[3]
			K[19] = (r13 * r16)
			K[36] = (r8 * r16)
			r8 = A.EmtMat1Attr[4]
			K[20] = (r12 * r16)
			K[31] = A.EmtMat2Attr[4]
			r16 = A.EmtMat0Attr[4]
			r12 = fma(r4, r10, r11)
			K[10] = fma(r6, r10, r17)
			r17 = fma(r7, r10, r2)
			r10 = (r12 * K[26])
			r2 = (r12 * K[8])
			r7 = (r12 * K[28])
			r12 = fma(K[10], K[13], r10)
			r10 = fma(K[10], K[27], r2)
			r2 = fma(K[10], K[25], r7)
			r7 = fma(r17, K[15], r12)
			r12 = fma(r17, K[17], r10)
			r10 = fma(r17, K[38], r2)
			K[21] = (r7 + K[31])
			K[35] = (r12 + r16)
			K[16] = (r10 + r8)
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
			r9 = (K[37] * r5)
			r5 = fma(0.5, 0, r8)
			r8 = (K[11] * r9)
			r7 = (K[9] * r9)
			r6 = (K[18] * r9)
			r9 = (K[12] * r5)
			r5 = fma(r9, K[19], r8)
			r8 = fma(r9, K[36], r7)
			r7 = fma(r9, K[20], r6)
			r6 = (0.0 + r5)
			r5 = (0.0 + r8)
			r8 = (r6 * r6)
			r9 = (0.0 + r7)
			r7 = fma(r5, r5, r8)
			r8 = fma(r9, r9, r7)
			r7 = sqrt(r8)
			r10 = (r7 > 0.0)
			r7 = (r9 + K[21])
			r11 = (r6 + K[35])
			r12 = (r5 + K[16])
			r13 = K[10]
			r14 = K[22]
			r15 = K[23]
			r16 = K[31]
			r17 = K[24]
			r18 = r11
			r19 = r12
			r20 = r7
			if r10 then
				r10 = (0.0 < D[2][4])
				r21 = K[22]
				r22 = K[23]
				if r10 then
					r13 = D[2][4]
				end
				r23 = r13
				if r10 then
					r24 = (1.0 / r13)
					r23 = r24
				end
				if r10 then
					r24 = (r23 * K[22])
					r14 = r24
				end
				r24 = r14
				if r10 then
					r14 = (r23 * K[23])
					r15 = r14
				end
				r14 = r15
				if r10 then
					r15 = (r23 * K[24])
					r16 = r15
				end
				r15 = r16
				if (not r10) then
					r10 = (K[5] + 1.0)
					r16 = ((-0.074000599547213899) * r10)
					r23 = exp2(r16)
					r16 = fma((-19.495720694526682), r23, 19.495720694526682)
					r23 = (0.0 - r16)
					r16 = (r10 + r23)
					r23 = (r16 * 19.999995231629555)
					r16 = (r23 * 0)
					r23 = (r16 * 0)
					r13 = (r16 * (-1))
					r25 = (r16 * 0)
					r16 = ((-0.074000599547213899) * r10)
					r10 = exp2(r16)
					r16 = fma(r10, (-19.999995231629555), 19.999995231629555)
					r10 = fma(r16, K[34], r23)
					r23 = fma(r16, K[14], r13)
					r13 = fma(r16, K[33], r25)
					r16 = (0.0 - K[32])
					r25 = (r10 + r16)
					r10 = (0.0 - K[30])
					r16 = (r23 + r10)
					r23 = (0.0 - K[29])
					r10 = (r13 + r23)
					r23 = (r25 * K[8])
					r13 = (r25 * K[28])
					r26 = (r25 * K[26])
					r25 = fma(r16, K[27], r23)
					r23 = fma(r16, K[25], r13)
					r13 = fma(r16, K[13], r26)
					r26 = fma(r10, K[17], r25)
					r25 = fma(r10, K[38], r23)
					r23 = fma(r10, K[15], r13)
					r10 = (0.0 + r26)
					r26 = (0.0 + r25)
					r25 = (0.0 + r23)
					r21 = r10
					r22 = r26
					r17 = r25
					r24 = r10
					r14 = r26
					r15 = r25
				end
				r25 = (r21 * r21)
				r26 = rsq(r8)
				r8 = fma(r22, r22, r25)
				r25 = fma(r17, r17, r8)
				r8 = (r6 * r26)
				r6 = sqrt(r25)
				r10 = (r5 * r26)
				r5 = (r9 * r26)
				r26 = (r6 > 0.0)
				if r26 then
					r26 = (r24 * 0.5)
					r24 = rsq(r25)
					r25 = (r14 * 0.5)
					r14 = (r24 * r21)
					r21 = (r24 * r22)
					r22 = (r24 * r17)
					r17 = (r8 * r14)
					r8 = fma(r10, r21, r17)
					r10 = (r15 * 0.5)
					r15 = fma(r5, r22, r8)
					r8 = fma(r15, r26, r11)
					r11 = fma(r15, r25, r12)
					r25 = fma(r15, r10, r7)
					r18 = r8
					r19 = r11
					r20 = r25
				end
			end
			r25 = (r18 * W[0][1])
			r11 = (r18 * W[1][1])
			r8 = (r18 * W[2][1])
			r15 = (r18 * W[11][1])
			r7 = (r18 * W[9][1])
			r10 = fma(r19, W[0][2], r25)
			r25 = fma(r19, W[1][2], r11)
			r11 = fma(r19, W[2][2], r8)
			r8 = (r18 * W[3][1])
			r12 = (r18 * W[8][1])
			r18 = fma(r19, W[9][2], r7)
			r7 = fma(r20, W[0][3], r10)
			r10 = fma(r20, W[1][3], r25)
			r25 = fma(r20, W[2][3], r11)
			r11 = fma(r19, W[3][2], r8)
			r8 = fma(r19, W[8][2], r12)
			r12 = fma(r20, W[9][3], r18)
			r18 = (r7 + W[0][4])
			r7 = (r10 + W[1][4])
			r10 = (r25 + W[2][4])
			r25 = fma(r20, W[3][3], r11)
			r11 = fma(r20, W[8][3], r8)
			r8 = (r18 * W[7][1])
			r26 = (r18 * W[6][1])
			r18 = (r10 + 0)
			r10 = (r25 + W[3][4])
			r25 = fma(r7, W[7][2], r8)
			r8 = fma(r7, W[6][2], r26)
			r26 = (r11 + W[8][4])
			r11 = fma(r18, W[7][3], r25)
			r25 = fma(r18, W[6][3], r8)
			r18 = fma(r19, W[11][2], r15)
			r15 = (r12 + W[9][4])
			r12 = fma(r10, W[7][4], r11)
			r11 = fma(r10, W[6][4], r25)
			r10 = (1.0 / r12)
			r12 = fma(r20, W[11][3], r18)
			r18 = (r12 + W[11][4])
			r12 = (r11 * r10)
			r10 = (r12 * r18)
			r3 = r26
			r2 = r15
			r1 = r10
			r4 = r18
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

