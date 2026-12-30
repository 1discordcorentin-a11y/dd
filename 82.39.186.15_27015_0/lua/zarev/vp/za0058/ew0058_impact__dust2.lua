-- oink.industries
-- lua source: lua/zarev/vp/za0058/ew0058_impact__dust2.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16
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
			K[20] = A.LocalVecAttr[1]
			K[14] = A.LocalVecAttr[2]
			K[11] = A.LocalVecAttr[3]
			r4 = (K[5] + D[2][4])
			K[34] = A.EmtMat2Attr[1]
			K[39] = A.EmtMat2Attr[2]
			K[24] = A.EmtMat2Attr[3]
			r1 = (K[5] < 0.0010000000474974513)
			K[17] = A.EmtMat0Attr[1]
			K[12] = A.EmtMat0Attr[2]
			K[10] = A.EmtMat0Attr[3]
			K[37] = A.EmtMat1Attr[1]
			K[8] = A.EmtMat1Attr[2]
			K[32] = A.EmtMat1Attr[3]
			r5 = ((-0.074000599547213899) * r4)
			r6 = exp2(r5)
			r5 = fma((-19.495720694526682), r6, 19.495720694526682)
			r6 = (0.0 - r5)
			r5 = (r6 + r4)
			r6 = (r5 * 19.999995231629555)
			r5 = (r6 * 0)
			r6 = (r5 * 0)
			r7 = (r5 * 1)
			r8 = (r5 * 0)
			r5 = ((-0.074000599547213899) * r4)
			r4 = exp2(r5)
			r5 = fma(r4, (-19.999995231629555), 19.999995231629555)
			r4 = fma(r5, K[20], r6)
			r6 = fma(r5, K[14], r7)
			r7 = fma(r5, K[11], r8)
			r5 = (K[5] * (-0.074000599547213899))
			r8 = exp2(r5)
			r5 = fma((-19.495720694526682), r8, 19.495720694526682)
			r8 = (0.0 - r5)
			r5 = (K[5] + r8)
			r8 = (r5 * 19.999995231629555)
			r5 = (r8 * 0)
			r8 = (r5 * 0)
			r9 = (r5 * 1)
			r10 = (r5 * 0)
			r5 = (K[5] * (-0.074000599547213899))
			r11 = exp2(r5)
			r5 = fma(r11, (-19.999995231629555), 19.999995231629555)
			r11 = fma(r5, K[20], r8)
			r8 = fma(r5, K[14], r9)
			r9 = fma(r5, K[11], r10)
			K[29] = r11
			K[25] = r8
			K[26] = r9
			if r1 then
				r1 = (K[20] * K[20])
				r9 = fma(K[14], K[14], r1)
				r1 = fma(K[11], K[11], r9)
				r9 = rsq(r1)
				r1 = (r9 * K[14])
				r8 = (r9 * K[20])
				r11 = (r9 * K[11])
				r9 = fma(r1, (-0.0010000000474974513), r6)
				r1 = fma(r8, (-0.0010000000474974513), r4)
				r8 = fma(r11, (-0.0010000000474974513), r7)
				K[29] = r1
				K[25] = r9
				K[26] = r8
			end
			r8 = (0.0 - K[29])
			r9 = (r4 + r8)
			r8 = (0.0 - K[25])
			r1 = (r6 + r8)
			r8 = (0.0 - K[26])
			r11 = (r7 + r8)
			r8 = (r9 * K[17])
			r5 = (r9 * K[37])
			r10 = fma(r1, K[12], r8)
			r8 = (r9 * K[34])
			r9 = fma(r1, K[8], r5)
			r5 = fma(r11, K[10], r10)
			r10 = fma(r1, K[39], r8)
			r1 = fma(r11, K[32], r9)
			r9 = (0.0 + r5)
			r5 = fma(r11, K[24], r10)
			r10 = (0.0 + r1)
			r1 = (r9 * r9)
			r11 = (0.0 + r5)
			r5 = fma(r10, r10, r1)
			r1 = fma(r11, r11, r5)
			r5 = sqrt(r1)
			r1 = (r5 < 0.0010000000474974513)
			K[35] = r9
			K[40] = r10
			K[13] = r11
			if r1 then
				r1 = (r4 * K[34])
				r11 = (r4 * K[37])
				r10 = (r4 * K[17])
				r9 = fma(r6, K[39], r1)
				r1 = fma(r6, K[8], r11)
				r11 = fma(r6, K[12], r10)
				r10 = fma(r7, K[24], r9)
				r9 = fma(r7, K[32], r1)
				r1 = fma(r7, K[10], r11)
				r11 = (0.0 + r10)
				r10 = (0.0 + r9)
				r9 = (0.0 + r1)
				K[35] = r9
				K[40] = r10
				K[13] = r11
			end
			r11 = (K[35] * K[35])
			r10 = (r3 + 0)
			r9 = fma(K[40], K[40], r11)
			r11 = (r3 >= 0)
			r1 = (r11 and 1.0 or 0.0)
			r11 = fma(K[13], K[13], r9)
			r9 = rsq(r11)
			r11 = (r3 >= 0.27000001072883606)
			r5 = (r11 and 1.0 or 0.0)
			r11 = fma(1.8148147780218258, r10, 1)
			r8 = (r3 >= 1)
			r12 = (r8 and 1.0 or 0.0)
			r8 = fma(1.8148147780218258, r10, 1)
			r10 = fma(r1, (-1), 1)
			r13 = fma(r1, (-1), 1)
			r14 = (r3 + (-0.27000001072883606))
			r3 = A.ScaleAttr[2]
			r15 = (0.0 - r5)
			r16 = fma(r1, r15, r1)
			r1 = (0.0 - r12)
			r15 = fma(r5, r1, r5)
			K[9] = (r9 * K[40])
			K[16] = (r9 * K[13])
			K[15] = (r9 * K[35])
			r9 = fma(1.0410958926479508, r14, 1.4900000095367432)
			r1 = fma(r11, r16, r13)
			r11 = fma(1.0410958926479508, r14, 1.4900000095367432)
			r14 = (0.0 - W[16][3])
			r13 = (K[9] * r14)
			r14 = fma(r8, r16, r10)
			r10 = (0.0 - W[16][1])
			r16 = (K[16] * r10)
			r10 = fma(r9, r15, r1)
			r9 = (0.0 - W[16][2])
			r1 = (0.0 - r13)
			r13 = fma(K[16], r9, r1)
			r9 = fma(r11, r15, r14)
			r11 = (0.0 - W[16][2])
			r14 = (K[15] * r11)
			r11 = (0.0 - W[16][3])
			r15 = (0.0 - r16)
			r16 = fma(K[15], r11, r15)
			r11 = fma(r12, 2.25, r10)
			r10 = (r13 * r13)
			r15 = fma(r12, 2.25, r9)
			r12 = (0.0 - W[16][1])
			r9 = (0.0 - r14)
			r14 = fma(K[9], r12, r9)
			r12 = (r11 * r3)
			r11 = A.ScaleAttr[4]
			r3 = fma(r16, r16, r10)
			r10 = (r2 * r15)
			K[30] = (r12 * D[3][3])
			r12 = fma(r14, r14, r3)
			r3 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r15 = A.LocalPosAttr[3]
			K[27] = (r10 * D[3][2])
			r10 = rsq(r12)
			r12 = A.EmtMat0Attr[4]
			K[33] = (r13 * r10)
			K[31] = (r16 * r10)
			K[38] = (r14 * r10)
			r14 = fma(r4, r11, r3)
			r3 = A.EmtMat1Attr[4]
			r4 = fma(r6, r11, r2)
			r2 = A.EmtMat2Attr[4]
			r6 = fma(r7, r11, r15)
			r15 = (r14 * K[17])
			r11 = (r14 * K[37])
			r7 = (r14 * K[34])
			r14 = fma(r4, K[12], r15)
			r15 = fma(r4, K[8], r11)
			r11 = fma(r4, K[39], r7)
			r4 = fma(r6, K[10], r14)
			r14 = fma(r6, K[32], r15)
			r15 = fma(r6, K[24], r11)
			K[19] = (r4 + r12)
			K[18] = (r14 + r3)
			K[21] = (r15 + r2)
			K[22] = (0.0 - K[19])
			r15 = (0.0 - W[17][1])
			r2 = (K[19] + r15)
			r15 = (0.0 - W[17][2])
			r3 = (K[18] + r15)
			K[23] = (0.0 - K[18])
			r15 = (r2 * r2)
			r2 = (0.0 - W[17][3])
			r14 = (K[21] + r2)
			r2 = fma(r3, r3, r15)
			r15 = fma(r14, r14, r2)
			r14 = sqrt(r15)
			r15 = mn(r14, 4.1999998092651367)
			K[28] = (0.0 - K[21])
			K[36] = (r15 * 0.23809524890787256)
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
			r5 = fma(0.5, 0.5, r9)
			r9 = fma(0.5, 0, r8)
			r8 = (K[30] * r5)
			r5 = (K[27] * r9)
			r9 = (K[15] * r8)
			r7 = (K[9] * r8)
			r6 = (K[16] * r8)
			r8 = fma(r5, K[33], r9)
			r9 = fma(r5, K[31], r7)
			r7 = fma(r5, K[38], r6)
			r5 = (0.0 + r8)
			r8 = (0.0 + r9)
			r6 = (0.0 + r7)
			r7 = (r5 * r5)
			r10 = fma(r8, r8, r7)
			r7 = fma(r6, r6, r10)
			r11 = sqrt(r7)
			r12 = (r5 + K[19])
			r13 = (r8 + K[18])
			r14 = (r11 > 0.0)
			r11 = (r6 + K[21])
			r15 = r9
			r9 = K[35]
			r16 = K[40]
			r17 = r10
			r10 = K[13]
			r18 = r12
			r19 = r13
			r20 = r11
			if r14 then
				r14 = (0.0 < D[2][4])
				r21 = K[35]
				r22 = K[40]
				if r14 then
					r15 = D[2][4]
				end
				r23 = r15
				if r14 then
					r24 = (1.0 / r15)
					r23 = r24
				end
				if r14 then
					r24 = (r23 * K[35])
					r9 = r24
				end
				r24 = r9
				if r14 then
					r9 = (r23 * K[40])
					r16 = r9
				end
				r9 = r16
				if r14 then
					r16 = (r23 * K[13])
					r17 = r16
				end
				r16 = r17
				if (not r14) then
					r14 = (K[5] + 1.0)
					r17 = ((-0.074000599547213899) * r14)
					r23 = exp2(r17)
					r17 = fma((-19.495720694526682), r23, 19.495720694526682)
					r23 = (0.0 - r17)
					r17 = (r14 + r23)
					r23 = (r17 * 19.999995231629555)
					r17 = (r23 * 0)
					r23 = (r17 * 0)
					r15 = (r17 * 1)
					r25 = (r17 * 0)
					r17 = ((-0.074000599547213899) * r14)
					r14 = exp2(r17)
					r17 = fma(r14, (-19.999995231629555), 19.999995231629555)
					r14 = fma(r17, K[20], r23)
					r23 = fma(r17, K[14], r15)
					r15 = fma(r17, K[11], r25)
					r25 = (0.0 - K[29])
					r17 = (r14 + r25)
					r25 = (0.0 - K[25])
					r14 = (r23 + r25)
					r25 = (0.0 - K[26])
					r23 = (r15 + r25)
					r25 = (r17 * K[17])
					r15 = (r17 * K[37])
					r26 = (r17 * K[34])
					r17 = fma(r14, K[12], r25)
					r25 = fma(r14, K[8], r15)
					r15 = fma(r14, K[39], r26)
					r14 = fma(r23, K[10], r17)
					r17 = fma(r23, K[32], r25)
					r25 = fma(r23, K[24], r15)
					r15 = (0.0 + r14)
					r14 = (0.0 + r17)
					r17 = (0.0 + r25)
					r21 = r15
					r22 = r14
					r10 = r17
					r9 = r14
					r24 = r15
					r16 = r17
				end
				r17 = (r21 * r21)
				r15 = rsq(r7)
				r7 = fma(r22, r22, r17)
				r17 = fma(r10, r10, r7)
				r7 = (r5 * r15)
				r5 = sqrt(r17)
				r14 = (r8 * r15)
				r8 = (r6 * r15)
				r6 = (r5 > 0.0)
				if r6 then
					r6 = (r9 * 1.5)
					r9 = rsq(r17)
					r17 = (r9 * r21)
					r21 = (r9 * r22)
					r22 = (r9 * r10)
					r10 = (r7 * r17)
					r17 = fma(r14, r21, r10)
					r10 = (r24 * 1.5)
					r24 = (r16 * 1.5)
					r16 = fma(r8, r22, r17)
					r17 = fma(r16, r10, r12)
					r12 = fma(r16, r6, r13)
					r13 = fma(r16, r24, r11)
					r18 = r17
					r19 = r12
					r20 = r13
				end
			end
			r13 = (K[22] + r18)
			r18 = (K[23] + r19)
			r19 = (K[28] + r20)
			r20 = fma(K[36], r13, K[19])
			r13 = fma(K[36], r18, K[18])
			r18 = fma(K[36], r19, K[21])
			r19 = (r20 * W[11][1])
			r12 = (r20 * W[10][1])
			r17 = (r20 * W[9][1])
			r11 = (r20 * W[8][1])
			r20 = fma(r13, W[11][2], r19)
			r19 = fma(r13, W[10][2], r12)
			r12 = fma(r13, W[9][2], r17)
			r17 = fma(r13, W[8][2], r11)
			r11 = fma(r18, W[11][3], r20)
			r20 = fma(r18, W[10][3], r19)
			r19 = fma(r18, W[9][3], r12)
			r12 = fma(r18, W[8][3], r17)
			r17 = (r11 + W[11][4])
			r11 = (r20 + W[10][4])
			r20 = (r19 + W[9][4])
			r19 = (r12 + W[8][4])
			r2 = r19
			r4 = r20
			r1 = r11
			r3 = r17
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

