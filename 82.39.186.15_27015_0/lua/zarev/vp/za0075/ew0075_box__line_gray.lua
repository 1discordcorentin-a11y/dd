-- oink.industries
-- lua source: lua/zarev/vp/za0075/ew0075_box__line_gray.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19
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
			r4 = A.ScaleAttr[4]
			r1 = (K[5] + D[2][4])
			K[11] = A.LocalVecAttr[1]
			K[47] = A.LocalVecAttr[2]
			K[39] = A.LocalVecAttr[3]
			r5 = (K[5] < 0.0010000000474974513)
			K[46] = A.EmtMat2Attr[1]
			K[19] = A.EmtMat2Attr[2]
			K[16] = A.EmtMat2Attr[3]
			K[10] = A.EmtMat0Attr[1]
			K[42] = A.EmtMat0Attr[2]
			K[44] = A.EmtMat0Attr[3]
			K[8] = A.EmtMat1Attr[1]
			K[36] = A.EmtMat1Attr[2]
			K[40] = A.EmtMat1Attr[3]
			r6 = A.LocalPosAttr[1]
			r7 = A.LocalPosAttr[2]
			r8 = A.LocalPosAttr[3]
			r9 = ((-0.014499555797527194) * r1)
			r10 = exp2(r9)
			r9 = fma((-99.499256401085219), r10, 99.499256401085219)
			r10 = (0.0 - r9)
			r9 = (r10 + r1)
			r10 = (r9 * 100.00009536752259)
			r9 = (r10 * 0)
			r10 = (r9 * 0)
			r11 = (r9 * (-1))
			r12 = (r9 * 0)
			r9 = ((-0.014499555797527194) * r1)
			r1 = exp2(r9)
			r9 = fma(r1, (-100.00009536752259), 100.00009536752259)
			r1 = fma(r9, K[11], r10)
			r10 = fma(r9, K[47], r11)
			r11 = fma(r9, K[39], r12)
			r9 = (K[5] * (-0.014499555797527194))
			r12 = exp2(r9)
			r9 = fma((-99.499256401085219), r12, 99.499256401085219)
			r12 = (0.0 - r9)
			r9 = (K[5] + r12)
			r12 = (r9 * 100.00009536752259)
			r9 = (r12 * 0)
			r12 = (r9 * 0)
			r13 = (r9 * (-1))
			r14 = (r9 * 0)
			r9 = (K[5] * (-0.014499555797527194))
			r15 = exp2(r9)
			r9 = fma(r15, (-100.00009536752259), 100.00009536752259)
			r15 = fma(r9, K[11], r12)
			r12 = fma(r9, K[47], r13)
			r13 = fma(r9, K[39], r14)
			K[28] = r15
			K[41] = r12
			K[25] = r13
			if r5 then
				r5 = (K[11] * K[11])
				r13 = fma(K[47], K[47], r5)
				r5 = fma(K[39], K[39], r13)
				r13 = rsq(r5)
				r5 = (r13 * K[47])
				r12 = (r13 * K[11])
				r15 = (r13 * K[39])
				r13 = fma(r5, (-0.0010000000474974513), r10)
				r5 = fma(r12, (-0.0010000000474974513), r1)
				r12 = fma(r15, (-0.0010000000474974513), r11)
				K[28] = r5
				K[41] = r13
				K[25] = r12
			end
			r12 = (0.0 - K[28])
			r13 = (r1 + r12)
			r12 = A.EmtMat0Attr[4]
			r5 = (0.0 - K[41])
			r15 = (r10 + r5)
			r5 = (0.0 - K[25])
			r14 = (r11 + r5)
			r5 = fma(r1, r4, r6)
			r6 = fma(r10, r4, r7)
			r7 = A.EmtMat1Attr[4]
			r9 = (r13 * K[10])
			r16 = (r13 * K[8])
			r17 = (r13 * K[46])
			r13 = (r5 * K[10])
			r18 = (r5 * K[8])
			r19 = fma(r15, K[42], r9)
			r9 = fma(r15, K[36], r16)
			r16 = fma(r11, r4, r8)
			r8 = A.EmtMat2Attr[4]
			r4 = (r5 * K[46])
			r5 = fma(r15, K[19], r17)
			r15 = fma(r6, K[42], r13)
			r13 = fma(r14, K[44], r19)
			r19 = fma(r14, K[40], r9)
			r9 = fma(r6, K[36], r18)
			r18 = fma(r14, K[16], r5)
			r5 = fma(r16, K[44], r15)
			r15 = (0.0 + r13)
			r13 = fma(r6, K[19], r4)
			r6 = (0.0 + r19)
			r19 = fma(r16, K[40], r9)
			K[35] = (r5 + r12)
			r5 = (r15 * r15)
			r12 = fma(r16, K[16], r13)
			r13 = (0.0 + r18)
			K[22] = (r19 + r7)
			r7 = (0.0 - W[17][1])
			r19 = (K[35] + r7)
			r7 = fma(r6, r6, r5)
			K[18] = (r12 + r8)
			r8 = (0.0 - W[17][2])
			r12 = (K[22] + r8)
			r8 = (r19 * r19)
			r5 = fma(r13, r13, r7)
			r7 = (0.0 - W[17][3])
			r18 = (K[18] + r7)
			r7 = sqrt(r5)
			r5 = fma(r12, r12, r8)
			r8 = fma(r18, r18, r5)
			r5 = rsq(r8)
			r8 = (r7 < 0.0010000000474974513)
			K[24] = r15
			K[37] = r6
			K[26] = r13
			if r8 then
				r8 = (r1 * K[46])
				r13 = (r1 * K[8])
				r6 = (r1 * K[10])
				r1 = fma(r10, K[19], r8)
				r8 = fma(r10, K[36], r13)
				r13 = fma(r10, K[42], r6)
				r6 = fma(r11, K[16], r1)
				r1 = fma(r11, K[40], r8)
				r8 = fma(r11, K[44], r13)
				r13 = (0.0 + r6)
				r6 = (0.0 + r1)
				r1 = (0.0 + r8)
				K[24] = r1
				K[37] = r6
				K[26] = r13
			end
			r13 = (K[24] * K[24])
			r6 = (0.0 - r5)
			K[43] = (r19 * r6)
			r6 = (r3 + 0)
			r1 = (r3 >= 0)
			r8 = (r1 and 1.0 or 0.0)
			r1 = fma(K[37], K[37], r13)
			r13 = (0.0 - r5)
			K[15] = (r12 * r13)
			r13 = fma(K[43], 0, r19)
			r19 = fma(K[26], K[26], r1)
			r1 = (r3 >= 1)
			r3 = (r1 and 1.0 or 0.0)
			r1 = rsq(r19)
			r19 = (0.0 - r5)
			K[17] = (r18 * r19)
			r19 = fma(K[15], 0, r12)
			r12 = (r13 * r13)
			r13 = A.ScaleAttr[2]
			r11 = fma(r6, 0.29000008106231689, 1.5399999618530273)
			r10 = fma(r8, (-1.5399999618530273), 1.5399999618530273)
			r15 = fma(K[17], 0, r18)
			r18 = fma(r19, r19, r12)
			r19 = (0.0 - r3)
			r12 = fma(r8, r19, r8)
			r19 = fma(r8, (-1), 1)
			r8 = fma(r6, 0, 1)
			K[27] = (r1 * K[37])
			K[38] = (r1 * K[26])
			r6 = fma(r15, r15, r18)
			r15 = fma(r11, r12, r10)
			K[23] = (r1 * K[24])
			r1 = fma(r8, r12, r19)
			r12 = sqrt(r6)
			r6 = (0.0 - W[16][3])
			r19 = (K[27] * r6)
			r6 = (0.0 - W[16][1])
			r8 = (K[38] * r6)
			r6 = fma(r3, 1.8300000429153442, r15)
			r15 = (0.0 - W[16][2])
			r11 = (K[23] * r15)
			r15 = fma(r3, 1, r1)
			r3 = (0.0 - W[16][2])
			r1 = (0.0 - r19)
			r19 = fma(K[38], r3, r1)
			r1 = (0.0 - W[16][3])
			r3 = (0.0 - r8)
			r8 = fma(K[23], r1, r3)
			r3 = (r6 * r13)
			r13 = (r2 * r15)
			r2 = (r19 * r19)
			r15 = (0.0 - W[16][1])
			r6 = (0.0 - r11)
			r11 = fma(K[27], r15, r6)
			r6 = (r5 * r12)
			r5 = (r3 * D[3][3])
			r3 = (r13 * D[3][2])
			r13 = fma(r8, r8, r2)
			r2 = fma(r11, r11, r13)
			K[12] = (r5 * r6)
			r5 = rsq(r2)
			K[9] = (r3 * r6)
			K[14] = (r19 * r5)
			K[45] = (r8 * r5)
			K[13] = (r11 * r5)
			K[20] = fma(K[43], 0, K[35])
			K[21] = (1.0 / r6)
			K[30] = fma(K[15], 0, K[22])
			K[29] = fma(K[17], 0, K[18])
			r6 = (0.0 - W[17][1])
			r5 = (K[20] + r6)
			r6 = (0.0 - W[17][2])
			r11 = (K[30] + r6)
			K[34] = (0.0 - K[20])
			r6 = (r5 * r5)
			r5 = (0.0 - W[17][3])
			r8 = (K[29] + r5)
			K[33] = (0.0 - K[30])
			K[32] = (0.0 - K[29])
			r5 = fma(r11, r11, r6)
			r11 = fma(r8, r8, r5)
			r5 = sqrt(r11)
			r11 = mn(r5, 2)
			K[31] = (r11 * 0.5)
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
			r5 = fma(0.5, 1, r9)
			r9 = fma(0.5, 0, r8)
			r8 = (K[12] * r5)
			r5 = (K[9] * r9)
			r7 = (K[23] * r8)
			r6 = (K[27] * r8)
			r10 = (K[38] * r8)
			r8 = fma(r5, K[14], r7)
			r7 = fma(r5, K[45], r6)
			r6 = fma(r5, K[13], r10)
			r10 = (0.0 + r8)
			r5 = (0.0 + r7)
			r7 = (0.0 + r6)
			r6 = (r10 * r10)
			r11 = (K[35] + r10)
			r12 = (K[22] + r5)
			r13 = fma(r5, r5, r6)
			r6 = fma(r7, r7, r13)
			r13 = sqrt(r6)
			r14 = (r13 > 0.0)
			r13 = (K[18] + r7)
			r15 = K[45]
			r16 = r8
			r8 = K[14]
			r17 = r9
			r9 = K[24]
			r18 = K[37]
			r19 = K[26]
			r20 = r11
			r21 = r12
			r22 = r13
			if r14 then
				r14 = (0.0 < D[2][4])
				if r14 then
					r15 = D[2][4]
				end
				r23 = r15
				if r14 then
					r24 = (1.0 / r15)
					r23 = r24
				end
				if r14 then
					r24 = (r23 * K[24])
					r16 = r24
				end
				r24 = r16
				if r14 then
					r16 = (r23 * K[37])
					r8 = r16
				end
				r16 = r8
				if r14 then
					r8 = (r23 * K[26])
					r17 = r8
				end
				r8 = r17
				if (not r14) then
					r14 = (K[5] + 1.0)
					r17 = ((-0.014499555797527194) * r14)
					r23 = exp2(r17)
					r17 = fma((-99.499256401085219), r23, 99.499256401085219)
					r23 = (0.0 - r17)
					r17 = (r14 + r23)
					r23 = (r17 * 100.00009536752259)
					r17 = (r23 * 0)
					r23 = (r17 * 0)
					r15 = (r17 * (-1))
					r25 = (r17 * 0)
					r17 = ((-0.014499555797527194) * r14)
					r14 = exp2(r17)
					r17 = fma(r14, (-100.00009536752259), 100.00009536752259)
					r14 = fma(r17, K[11], r23)
					r23 = fma(r17, K[47], r15)
					r15 = fma(r17, K[39], r25)
					r25 = (0.0 - K[28])
					r17 = (r14 + r25)
					r25 = (0.0 - K[41])
					r14 = (r23 + r25)
					r23 = (0.0 - K[25])
					r25 = (r15 + r23)
					r23 = (r17 * K[10])
					r15 = (r17 * K[8])
					r26 = (r17 * K[46])
					r17 = fma(r14, K[42], r23)
					r23 = fma(r14, K[36], r15)
					r15 = fma(r14, K[19], r26)
					r26 = fma(r25, K[44], r17)
					r17 = fma(r25, K[40], r23)
					r23 = fma(r25, K[16], r15)
					r15 = (0.0 + r26)
					r26 = (0.0 + r17)
					r17 = (0.0 + r23)
					r9 = r15
					r18 = r26
					r19 = r17
					r24 = r15
					r16 = r26
					r8 = r17
				end
				r17 = (r9 * r9)
				r26 = rsq(r6)
				r6 = fma(r18, r18, r17)
				r17 = fma(r19, r19, r6)
				r6 = (r10 * r26)
				r10 = sqrt(r17)
				r15 = (r5 * r26)
				r5 = (r7 * r26)
				r7 = (r10 > 0.0)
				if r7 then
					r7 = (r24 * 1)
					r24 = rsq(r17)
					r17 = (r16 * 1)
					r16 = (r8 * 1)
					r8 = (r24 * r9)
					r9 = (r24 * r18)
					r18 = (r24 * r19)
					r24 = (r6 * r8)
					r8 = fma(r15, r9, r24)
					r9 = fma(r5, r18, r8)
					r8 = fma(r9, r7, r11)
					r11 = fma(r9, r17, r12)
					r12 = fma(r9, r16, r13)
					r20 = r8
					r21 = r11
					r22 = r12
				end
			end
			r12 = fma(K[43], 0, r20)
			r20 = fma(K[15], 0, r21)
			r21 = fma(K[17], 0, r22)
			r22 = (K[34] + r12)
			r12 = (K[33] + r20)
			r20 = (K[32] + r21)
			r21 = (r22 * K[21])
			r22 = (r12 * K[21])
			r12 = (r20 * K[21])
			r20 = fma(K[31], r21, K[20])
			r21 = fma(K[31], r22, K[30])
			r22 = fma(K[31], r12, K[29])
			r12 = (r20 * W[11][1])
			r11 = (r20 * W[10][1])
			r8 = (r20 * W[9][1])
			r9 = (r20 * W[8][1])
			r20 = fma(r21, W[11][2], r12)
			r12 = fma(r21, W[10][2], r11)
			r11 = fma(r21, W[9][2], r8)
			r8 = fma(r21, W[8][2], r9)
			r9 = fma(r22, W[11][3], r20)
			r20 = fma(r22, W[10][3], r12)
			r12 = fma(r22, W[9][3], r11)
			r11 = fma(r22, W[8][3], r8)
			r8 = (r9 + W[11][4])
			r9 = (r20 + W[10][4])
			r20 = (r12 + W[9][4])
			r12 = (r11 + W[8][4])
			r2 = r12
			r4 = r20
			r1 = r9
			r3 = r8
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

