-- oink.industries
-- lua source: lua/zarev/vp/za0414/ew0414_ready__hibana_child.lua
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
			K[8] = A.EmtMat0Attr[1]
			K[9] = A.EmtMat0Attr[2]
			K[10] = A.EmtMat0Attr[3]
			K[11] = A.EmtMat1Attr[1]
			K[12] = A.EmtMat1Attr[2]
			K[13] = A.EmtMat1Attr[3]
			K[14] = A.EmtMat2Attr[1]
			K[15] = A.EmtMat2Attr[2]
			K[16] = A.EmtMat2Attr[3]
			r2 = A.RandomAttr[1]
			r1 = A.ScaleAttr[1]
			r4 = (K[8] * K[8])
			r5 = (K[9] * K[9])
			r6 = (K[10] * K[10])
			r7 = fma(K[11], K[11], r4)
			r4 = fma(K[12], K[12], r5)
			r5 = fma(K[13], K[13], r6)
			r6 = fma(K[14], K[14], r7)
			r7 = fma(K[15], K[15], r4)
			r4 = sqrt(r6)
			r8 = fma(K[16], K[16], r5)
			r5 = sqrt(r7)
			r9 = mn(0.0, r2)
			r2 = sqrt(r8)
			r10 = (r9 + (-0.0))
			r9 = clamp(r10, 0.0, 1.0)
			r10 = (r4 > 0.0)
			r4 = (r5 > 0.0)
			r11 = (r9 + r1)
			r9 = r7
			r12 = r8
			r13 = r5
			r5 = r1
			if r10 then
				r1 = rsq(r6)
				r6 = r1
			else
				r6 = 0
			end
			r1 = r6
			if (not r10) then
				r1 = 0
			end
			K[21] = r1
			if r4 then
				r6 = rsq(r7)
				r9 = r6
			end
			r6 = r9
			r7 = (r2 > 0.0)
			if r7 then
				r2 = rsq(r8)
				r12 = r2
			end
			if r10 then
				r2 = (r1 * K[8])
				K[33] = r2
			else
				K[33] = 0
			end
			if r10 then
				r2 = (r1 * K[11])
				K[19] = r2
			else
				K[19] = 0
			end
			if r4 then
				r2 = (r9 * K[9])
				K[31] = r2
			else
				K[31] = 0
			end
			if r4 then
				r2 = (r9 * K[12])
				K[39] = r2
			else
				K[39] = 0
			end
			if r4 then
				r4 = (r9 * K[15])
				K[37] = r4
			else
				K[37] = 0
			end
			if r10 then
				r10 = (r1 * K[14])
				K[21] = r10
			end
			if (not r7) then
				r6 = 0
			end
			K[35] = r6
			if (not r7) then
				r13 = 0
			end
			K[42] = r13
			if r7 then
				r13 = (r12 * K[10])
				r5 = r13
			end
			K[22] = r5
			if r7 then
				r5 = (r12 * K[13])
				K[42] = r5
			end
			if r7 then
				r5 = (r12 * K[16])
				K[35] = r5
			end
			if (not r7) then
				K[22] = 0
			end
			r7 = (1.0 / r3)
			r3 = (K[5] * r7)
			r7 = A.ScaleAttr[4]
			r5 = (r3 >= 0.31000000238418579)
			r12 = (r5 and 1.0 or 0.0)
			r5 = (r3 >= 0.55000001192092896)
			r13 = (r5 and 1.0 or 0.0)
			r5 = (r3 + (-0.31000000238418579))
			r6 = fma(r12, (-1), 1)
			r10 = (0.0 - r13)
			r1 = fma(r12, r10, r12)
			r10 = fma(r5, 0, 1)
			r4 = fma(r12, (-1), 1)
			r12 = A.ScaleAttr[2]
			r9 = fma(r5, 0, 1)
			r5 = fma(r10, r1, r6)
			K[43] = A.LocalVecAttr[1]
			K[32] = A.LocalVecAttr[2]
			K[26] = A.LocalVecAttr[3]
			r10 = (r3 + (-0.55000001192092896))
			r6 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r8 = A.LocalPosAttr[3]
			r14 = (r3 >= 0.93999999761581421)
			r15 = (r14 and 1.0 or 0.0)
			r14 = (K[5] + D[2][4])
			r16 = (r3 + (-0.93999999761581421))
			r17 = fma(r9, r1, r4)
			r4 = (r3 >= 1)
			r3 = (r4 and 1.0 or 0.0)
			r4 = fma(0, r10, 1)
			r9 = (0.0 - r15)
			r1 = fma(r13, r9, r13)
			r9 = fma((-1.8461539108137197), r10, 1)
			r10 = fma(r16, 0, 1)
			r13 = fma(r16, (-4.6666665010982156), 0.2800000011920929)
			r16 = (0.0 - r3)
			r18 = fma(r15, r16, r15)
			r16 = fma(r4, r1, r5)
			r5 = fma(r9, r1, r17)
			r17 = fma(r10, r18, r16)
			r16 = fma(r13, r18, r5)
			r5 = (r14 * (-0.029146317580716615))
			r13 = exp2(r5)
			r5 = fma((-49.498363421199251), r13, 49.498363421199251)
			r13 = (0.0 - r5)
			r5 = (r14 + r13)
			r13 = (r5 * 50.000047683761295)
			r5 = (r13 * 0.0024999999441206455)
			r13 = (r5 * 0)
			r18 = (r5 * (-1))
			r10 = (r5 * 0)
			r5 = (r18 * K[39])
			r1 = (r18 * K[42])
			r9 = (r18 * K[19])
			r18 = fma(r3, 1, r17)
			r17 = fma(r3, 0, r16)
			r16 = fma(r13, K[31], r5)
			r5 = fma(r13, K[22], r1)
			r1 = fma(r13, K[33], r9)
			r13 = (r14 * (-0.029146317580716615))
			r14 = exp2(r13)
			r13 = fma(r14, (-50.000047683761295), 50.000047683761295)
			r14 = fma(r10, K[21], r1)
			r1 = fma(r10, K[37], r16)
			r16 = fma(r10, K[35], r5)
			r5 = (r11 * r18)
			r18 = fma(r13, K[43], r14)
			r14 = fma(r13, K[32], r1)
			r1 = fma(r13, K[26], r16)
			K[36] = (r5 * D[3][2])
			r5 = (r17 * r12)
			r17 = fma(r18, r7, r6)
			r6 = fma(r14, r7, r2)
			r2 = fma(r1, r7, r8)
			K[30] = (r5 * D[3][3])
			r5 = (K[5] * (-0.029146317580716615))
			r8 = exp2(r5)
			r5 = fma((-49.498363421199251), r8, 49.498363421199251)
			r8 = (0.0 - r5)
			r5 = (K[5] + r8)
			r8 = (r5 * 50.000047683761295)
			r5 = (r8 * 0.0024999999441206455)
			r8 = (r5 * 0)
			r7 = (r5 * (-1))
			r12 = (r5 * 0)
			r5 = (r7 * K[19])
			r16 = A.EmtMat2Attr[4]
			r13 = (r7 * K[39])
			r11 = (r7 * K[42])
			r7 = A.EmtMat0Attr[4]
			r10 = fma(r8, K[33], r5)
			r5 = A.EmtMat1Attr[4]
			r9 = fma(r8, K[31], r13)
			r13 = fma(r8, K[22], r11)
			r11 = (r17 * K[8])
			r8 = fma(r12, K[37], r9)
			r9 = fma(r12, K[21], r10)
			r10 = fma(r12, K[35], r13)
			r13 = (r17 * K[14])
			r12 = (r17 * K[11])
			r17 = (K[5] < 0.0010000000474974513)
			r3 = fma(r6, K[9], r11)
			r11 = fma(r6, K[15], r13)
			r13 = fma(r6, K[12], r12)
			r12 = (K[5] * (-0.029146317580716615))
			r6 = exp2(r12)
			r12 = fma(r6, (-50.000047683761295), 50.000047683761295)
			r6 = fma(r12, K[43], r9)
			r9 = fma(r12, K[32], r8)
			r8 = fma(r12, K[26], r10)
			K[45] = r6
			K[18] = r9
			K[17] = r8
			if r17 then
				r17 = (K[43] * K[43])
				r8 = fma(K[32], K[32], r17)
				r17 = fma(K[26], K[26], r8)
				r8 = rsq(r17)
				r17 = (r8 * K[32])
				r9 = (r8 * K[43])
				r6 = (r8 * K[26])
				r8 = fma(r17, (-0.0010000000474974513), r14)
				r17 = fma(r9, (-0.0010000000474974513), r18)
				r9 = fma(r6, (-0.0010000000474974513), r1)
				K[45] = r17
				K[18] = r8
				K[17] = r9
			end
			r9 = (0.0 - K[45])
			K[27] = (r18 + r9)
			r18 = fma(r2, K[16], r11)
			r11 = (0.0 - K[18])
			r9 = (r14 + r11)
			r11 = fma(r2, K[10], r3)
			r3 = fma(r2, K[13], r13)
			r2 = (0.0 - K[17])
			r13 = (r1 + r2)
			r2 = (K[27] * K[14])
			r1 = (K[27] * K[11])
			r14 = (K[27] * K[8])
			K[38] = (r18 + r16)
			K[44] = (r11 + r7)
			r7 = fma(r9, K[15], r2)
			r2 = fma(r9, K[12], r1)
			r1 = fma(r9, K[9], r14)
			K[41] = (r3 + r5)
			r5 = fma(r13, K[16], r7)
			K[20] = fma(r13, K[13], r2)
			r2 = fma(r13, K[10], r1)
			K[24] = (0.0 + r5)
			K[23] = (0.0 + K[20])
			K[40] = (0.0 + r2)
			r2 = (0.0 - W[17][2])
			r5 = (K[41] + r2)
			K[29] = (0.0 - K[44])
			r2 = (0.0 - W[17][1])
			r13 = (K[44] + r2)
			r2 = (r13 * r13)
			r13 = fma(r5, r5, r2)
			r5 = (0.0 - W[17][3])
			r2 = (K[38] + r5)
			r5 = fma(r2, r2, r13)
			r13 = sqrt(r5)
			r5 = mn(r13, 2)
			K[34] = (r5 * 0.5)
			K[28] = (0.0 - K[38])
			K[25] = (0.0 - K[41])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27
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
		if K[6] then
			r1 = i2f(K[4])
		end
		if (not K[7]) then
			r2 = 0
			r4 = 0
			r3 = 1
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
			r5 = fma(0.5, 0, r8)
			r8 = (K[36] * r5)
			r5 = fma(0.5, 0, r9)
			r9 = (K[30] * r5)
			r5 = (r8 * W[12][1])
			r7 = (r8 * W[13][1])
			r6 = fma(r9, W[12][2], r5)
			r5 = (r8 * W[14][1])
			r8 = fma(r9, W[13][2], r7)
			r7 = fma(0.0, W[12][3], r6)
			r6 = fma(r9, W[14][2], r5)
			r5 = fma(0.0, W[13][3], r8)
			r8 = (r7 + W[12][4])
			r7 = fma(0.0, W[14][3], r6)
			r6 = (r5 + W[13][4])
			r5 = (r8 * r8)
			r9 = (r7 + W[14][4])
			r7 = fma(r6, r6, r5)
			r5 = fma(r9, r9, r7)
			r7 = sqrt(r5)
			r10 = (r7 > 0.0)
			r11 = (r8 + K[44])
			r12 = (r9 + K[38])
			r13 = (r6 + K[41])
			r14 = r7
			r7 = K[27]
			r15 = K[20]
			r16 = K[23]
			r17 = K[40]
			r18 = K[24]
			r19 = r11
			r20 = r12
			r21 = r13
			if r10 then
				r10 = (0.0 < D[2][4])
				r22 = K[23]
				if r10 then
					r14 = D[2][4]
				end
				if r10 then
					r23 = (1.0 / r14)
					r7 = r23
				end
				r23 = r7
				if r10 then
					r14 = (K[40] * r7)
					r15 = r14
				end
				r14 = r15
				if r10 then
					r15 = (K[23] * r7)
					r16 = r15
				end
				r15 = r16
				if r10 then
					r16 = (K[24] * r7)
					r23 = r16
				end
				r16 = r23
				if (not r10) then
					r10 = (K[5] + 1.0)
					r23 = ((-0.029146317580716615) * r10)
					r7 = exp2(r23)
					r23 = fma((-49.498363421199251), r7, 49.498363421199251)
					r7 = (0.0 - r23)
					r23 = (r10 + r7)
					r7 = (r23 * 50.000047683761295)
					r23 = (r7 * 0.0024999999441206455)
					r7 = (r23 * 0)
					r24 = (r23 * (-1))
					r25 = (r23 * 0)
					r23 = (r24 * K[19])
					r26 = (r24 * K[39])
					r27 = (r24 * K[42])
					r24 = fma(r7, K[33], r23)
					r23 = fma(r7, K[31], r26)
					r26 = fma(r7, K[22], r27)
					r7 = fma(r25, K[21], r24)
					r24 = ((-0.029146317580716615) * r10)
					r10 = exp2(r24)
					r24 = fma(r10, (-50.000047683761295), 50.000047683761295)
					r10 = fma(r25, K[37], r23)
					r23 = fma(r24, K[43], r7)
					r7 = fma(r25, K[35], r26)
					r26 = fma(r24, K[32], r10)
					r10 = (0.0 - K[45])
					r25 = (r23 + r10)
					r10 = fma(r24, K[26], r7)
					r7 = (0.0 - K[18])
					r24 = (r26 + r7)
					r7 = (r25 * K[14])
					r26 = (r25 * K[8])
					r23 = (r25 * K[11])
					r25 = (0.0 - K[17])
					r27 = (r10 + r25)
					r25 = fma(r24, K[15], r7)
					r7 = fma(r24, K[9], r26)
					r26 = fma(r24, K[12], r23)
					r24 = fma(r27, K[16], r25)
					r25 = fma(r27, K[10], r7)
					r7 = fma(r27, K[13], r26)
					r27 = (0.0 + r24)
					r24 = (0.0 + r25)
					r25 = (0.0 + r7)
					r17 = r24
					r22 = r25
					r18 = r27
					r14 = r24
					r16 = r27
					r15 = r25
				end
				r25 = (r17 * r17)
				r27 = rsq(r5)
				r5 = fma(r22, r22, r25)
				r25 = fma(r18, r18, r5)
				r5 = (r8 * r27)
				r8 = sqrt(r25)
				r24 = (r6 * r27)
				r6 = (r9 * r27)
				r9 = (r8 > 0.0)
				if r9 then
					r9 = (r14 * 3)
					r14 = rsq(r25)
					r25 = (r16 * 3)
					r16 = (r14 * r17)
					r17 = (r14 * r22)
					r22 = (r5 * r16)
					r5 = (r14 * r18)
					r14 = fma(r24, r17, r22)
					r22 = fma(r6, r5, r14)
					r14 = (r15 * 3)
					r15 = fma(r22, r9, r11)
					r11 = fma(r22, r14, r13)
					r14 = fma(r22, r25, r12)
					r19 = r15
					r20 = r14
					r21 = r11
				end
			end
			r11 = (K[29] + r19)
			r19 = (K[28] + r20)
			r20 = fma(K[34], r11, K[44])
			r11 = (K[25] + r21)
			r21 = fma(K[34], r19, K[38])
			r19 = fma(K[34], r11, K[41])
			r11 = (r20 * W[0][1])
			r14 = (r20 * W[1][1])
			r15 = (r20 * W[9][1])
			r22 = fma(r19, W[0][2], r11)
			r11 = fma(r19, W[1][2], r14)
			r14 = fma(r19, W[9][2], r15)
			r15 = (r20 * W[2][1])
			r25 = fma(r21, W[0][3], r22)
			r22 = fma(r21, W[1][3], r11)
			r11 = fma(r19, W[2][2], r15)
			r15 = (r25 + W[0][4])
			r25 = (r20 * W[11][1])
			r12 = (r20 * W[8][1])
			r13 = (r22 + W[1][4])
			r22 = (r15 * W[7][1])
			r9 = (r20 * W[3][1])
			r20 = fma(r21, W[2][3], r11)
			r11 = fma(r19, W[11][2], r25)
			r25 = fma(r19, W[8][2], r12)
			r12 = fma(r13, W[7][2], r22)
			r22 = fma(r19, W[3][2], r9)
			r9 = (r20 + W[2][4])
			r20 = (r15 * W[6][1])
			r15 = fma(r21, W[3][3], r22)
			r22 = (r9 + 0)
			r9 = fma(r13, W[6][2], r20)
			r13 = (r15 + W[3][4])
			r15 = fma(r22, W[7][3], r12)
			r12 = fma(r22, W[6][3], r9)
			r22 = fma(r13, W[7][4], r15)
			r15 = (1.0 / r22)
			r22 = fma(r13, W[6][4], r12)
			r12 = fma(r21, W[11][3], r11)
			r11 = fma(r21, W[8][3], r25)
			r25 = (r22 * r15)
			r22 = fma(r21, W[9][3], r14)
			r14 = (r12 + W[11][4])
			r12 = (r14 * r25)
			r25 = (r22 + W[9][4])
			r22 = (r11 + W[8][4])
			r2 = r22
			r4 = r25
			r1 = r12
			r3 = r14
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

