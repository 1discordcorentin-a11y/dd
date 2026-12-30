-- oink.industries
-- lua source: lua/zarev/vp/za0157/ew0157_fall__smoke_follow_tr.lua
local H = ...
local band = H.band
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22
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
			r10 = sqrt(r8)
			r11 = (r9 + (-0.0))
			r9 = clamp(r11, 0.0, 1.0)
			r11 = (r4 > 0.0)
			r4 = (r5 > 0.0)
			r12 = (r9 + r1)
			r9 = r5
			r5 = r7
			r13 = r8
			r14 = r6
			r15 = r1
			if r11 then
				r1 = rsq(r6)
				r9 = r1
			end
			if r4 then
				r1 = rsq(r7)
				r5 = r1
			end
			r1 = (r10 > 0.0)
			if r1 then
				r10 = rsq(r8)
				r13 = r10
			end
			if r11 then
				r10 = (r9 * K[8])
				K[23] = r10
			else
				K[23] = 0
			end
			if r11 then
				r10 = (r9 * K[11])
				K[27] = r10
			else
				K[27] = 0
			end
			if r11 then
				r11 = (r9 * K[14])
				K[37] = r11
			else
				K[37] = 0
			end
			if r4 then
				r11 = (r5 * K[9])
				K[21] = r11
			else
				K[21] = 0
			end
			if r4 then
				r11 = (r5 * K[12])
				K[45] = r11
			else
				K[45] = 0
			end
			if r4 then
				r4 = (r5 * K[15])
				K[43] = r4
			else
				K[43] = 0
			end
			if (not r1) then
				r14 = 0
			end
			K[17] = r14
			if (not r1) then
				r15 = 0
			end
			K[44] = r15
			if r1 then
				r15 = (r13 * K[10])
				r14 = r15
			else
				r14 = 0
			end
			K[39] = r14
			if r1 then
				r14 = (r13 * K[13])
				K[44] = r14
			end
			if r1 then
				r14 = (r13 * K[16])
				K[17] = r14
			end
			if (not r1) then
				K[39] = 0
			end
			r1 = (1.0 / r3)
			r3 = (K[5] * r1)
			r1 = A.RandomAttr[2]
			r14 = A.RandomAttr[3]
			r13 = (r2 * 2.0)
			r15 = floor(r13)
			r13 = (r15 < 0.0)
			r4 = (r13 and 1.0 or 0.0)
			r13 = (r3 >= 0.43000000715255737)
			r5 = (r13 and 1.0 or 0.0)
			r13 = (r1 * 2.0)
			r11 = floor(r13)
			r13 = (r15 > 0.0)
			r15 = (r13 and 1.0 or 0.0)
			r13 = (r14 * 2.0)
			r9 = floor(r13)
			r13 = (r3 + 0)
			r10 = (0.0 - r4)
			r4 = (r15 + r10)
			r15 = (r3 >= 0)
			r10 = (r15 and 1.0 or 0.0)
			r15 = (r11 > 0.0)
			r8 = (r15 and 1.0 or 0.0)
			r15 = fma(1.813953391663639, r13, 0.25999999046325684)
			r7 = (r11 < 0.0)
			r11 = (r7 and 1.0 or 0.0)
			r7 = fma(r10, (-0.25999999046325684), 0.25999999046325684)
			r6 = fma(r10, (-0.25999999046325684), 0.25999999046325684)
			r16 = (r9 > 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = fma(1.813953391663639, r13, 0.25999999046325684)
			r13 = (r9 < 0.0)
			r9 = (r13 and 1.0 or 0.0)
			r13 = (0.0 - r5)
			r18 = fma(r10, r13, r10)
			r13 = (r3 + (-0.43000000715255737))
			r10 = (0.0 - r11)
			r11 = (r8 + r10)
			r8 = (r3 >= 1)
			r3 = (r8 and 1.0 or 0.0)
			r8 = fma(r15, r18, r7)
			r7 = fma(0.56140360783782273, r13, 1.0399999618530273)
			r15 = fma(0.56140360783782273, r13, 1.0399999618530273)
			r13 = (0.0 - r9)
			r9 = (r17 + r13)
			r17 = fma(r16, r18, r6)
			r6 = (r2 + r14)
			r16 = (r2 + r1)
			r18 = (K[5] * (-0.029146317580716615))
			r13 = (r1 + r14)
			r10 = (r11 * 0)
			r11 = fma(r6, 0.5, (-0.5))
			r6 = fma(r16, 0.5, (-0.5))
			r16 = fma(r13, 0.5, (-0.5))
			r13 = exp2(r18)
			r18 = (r11 * 0.01745329238474369)
			r11 = (r6 * 0)
			r6 = A.InitRotateAttr[1]
			r19 = A.InitRotateAttr[2]
			r20 = A.InitRotateAttr[3]
			r21 = (0.0 - r3)
			r22 = fma(r5, r21, r5)
			r5 = A.ScaleAttr[2]
			r21 = fma(r11, 2.0, 0)
			r11 = (r16 * 0)
			r16 = fma(r7, r22, r8)
			r7 = fma(r13, (-50.000047683761295), 50.000047683761295)
			r13 = fma(r15, r22, r17)
			r15 = A.ScaleAttr[4]
			r17 = (r21 * r10)
			r22 = (r9 * 0)
			r9 = (r4 * 1)
			K[35] = A.LocalVecAttr[1]
			K[25] = A.LocalVecAttr[2]
			K[26] = A.LocalVecAttr[3]
			r4 = (K[5] + D[2][4])
			r8 = fma(r11, 2.0, 0)
			r11 = fma(r18, 2.0, (-0.01745329238474369))
			r18 = fma(r17, (-2.0), r21)
			r21 = fma(r3, 1.3600000143051147, r16)
			r16 = fma(r3, 1.3600000143051147, r13)
			r3 = (r8 * r22)
			r13 = (r11 * r9)
			r17 = (r10 * r6)
			r10 = (r9 * r20)
			r9 = (r22 * r19)
			r22 = (r16 * r5)
			r5 = fma(r3, (-2.0), r8)
			r3 = fma(r17, (-2.0), r6)
			r17 = fma(r10, (-2.0), r20)
			r10 = fma(r13, (-2.0), r11)
			r11 = fma(r9, (-2.0), r19)
			r19 = (r12 * r21)
			r21 = (r4 * (-0.23446521317051744))
			r12 = exp2(r21)
			r21 = fma((-6.1531303535027346), r12, 6.1531303535027346)
			r12 = (0.0 - r21)
			r21 = (r4 + r12)
			r12 = (r21 * 6.6666677263049641)
			r21 = (r12 * 0.0010000000474974513)
			r12 = (r21 * 0)
			r9 = (r21 * (-1))
			r13 = (r21 * 0)
			r21 = (r9 * K[45])
			r20 = (r9 * K[44])
			r6 = (r9 * K[27])
			r9 = (r2 + (-0.5))
			r2 = (r14 + (-0.5))
			r14 = (r1 + (-0.5))
			r1 = fma(r12, K[21], r21)
			r21 = fma(r12, K[39], r20)
			r20 = fma(r12, K[23], r6)
			r6 = fma(r9, 0, r3)
			r9 = fma(r2, 6.2831854820251465, r17)
			r17 = fma(r14, 0, r11)
			r14 = (r4 * (-0.23446521317051744))
			r4 = exp2(r14)
			r14 = fma(r4, (-6.6666677263049641), 6.6666677263049641)
			r4 = fma(r18, r7, r6)
			r18 = A.LocalPosAttr[1]
			r6 = A.LocalPosAttr[2]
			r11 = A.LocalPosAttr[3]
			r2 = fma(r5, r7, r17)
			r5 = fma(r10, r7, r9)
			r7 = fma(r13, K[43], r1)
			r1 = fma(r13, K[37], r20)
			r20 = fma(r13, K[17], r21)
			r21 = cos(r4)
			r13 = sin(r4)
			K[40] = (r22 * D[3][3])
			r22 = sin(r2)
			r4 = cos(r2)
			K[18] = (r19 * D[3][2])
			r19 = cos(r5)
			r2 = fma(r14, K[35], r1)
			r1 = fma(r14, K[25], r7)
			r7 = fma(r14, K[26], r20)
			r14 = sin(r5)
			r5 = fma(r2, r15, r18)
			r18 = fma(r1, r15, r6)
			r6 = (r21 * r22)
			r20 = (r13 * r22)
			r22 = fma(r7, r15, r11)
			r15 = (r21 * r4)
			K[20] = (r19 * r21)
			r21 = (r13 * r4)
			K[30] = (r19 * r4)
			K[46] = (0.0 - r14)
			K[33] = (r13 * r19)
			K[38] = fma(r14, r15, r20)
			r20 = (0.0 - r6)
			K[41] = fma(r14, r21, r20)
			r20 = (K[5] * (-0.23446521317051744))
			r21 = exp2(r20)
			r20 = fma((-6.1531303535027346), r21, 6.1531303535027346)
			r21 = (0.0 - r20)
			r20 = (K[5] + r21)
			r21 = (r20 * 6.6666677263049641)
			r20 = (r21 * 0.0010000000474974513)
			r21 = (r20 * 0)
			r14 = (r20 * (-1))
			r6 = (r20 * 0)
			r20 = A.EmtMat2Attr[4]
			r15 = (r14 * K[45])
			r19 = (r14 * K[44])
			r13 = (r14 * K[27])
			r14 = A.EmtMat0Attr[4]
			r4 = fma(r21, K[21], r15)
			r15 = A.EmtMat1Attr[4]
			r11 = fma(r21, K[39], r19)
			r19 = fma(r21, K[23], r13)
			r13 = fma(r6, K[43], r4)
			r4 = fma(r6, K[37], r19)
			r19 = fma(r6, K[17], r11)
			r11 = (r5 * K[14])
			r6 = (r5 * K[11])
			r21 = (r5 * K[8])
			r5 = (K[5] < 0.0010000000474974513)
			r9 = fma(r18, K[15], r11)
			r11 = fma(r18, K[12], r6)
			r6 = fma(r18, K[9], r21)
			r21 = (K[5] * (-0.23446521317051744))
			r18 = exp2(r21)
			r21 = fma(r18, (-6.6666677263049641), 6.6666677263049641)
			r18 = fma(r21, K[35], r4)
			r4 = fma(r21, K[25], r13)
			r13 = fma(r21, K[26], r19)
			K[32] = r18
			K[31] = r4
			K[34] = r13
			if r5 then
				r5 = (K[35] * K[35])
				r13 = fma(K[25], K[25], r5)
				r5 = fma(K[26], K[26], r13)
				r13 = rsq(r5)
				r5 = (r13 * K[25])
				r4 = (r13 * K[35])
				r18 = (r13 * K[26])
				r13 = fma(r5, (-0.0010000000474974513), r1)
				r5 = fma(r4, (-0.0010000000474974513), r2)
				r4 = fma(r18, (-0.0010000000474974513), r7)
				K[32] = r5
				K[31] = r13
				K[34] = r4
			end
			r4 = (0.0 - K[32])
			r13 = (r2 + r4)
			r2 = (0.0 - K[31])
			r4 = (r1 + r2)
			r1 = fma(r22, K[16], r9)
			r9 = fma(r22, K[13], r11)
			r11 = (r13 * K[14])
			r2 = (r13 * K[11])
			r5 = (r13 * K[8])
			r13 = fma(r22, K[10], r6)
			r6 = (0.0 - K[34])
			r22 = (r7 + r6)
			K[22] = (r1 + r20)
			r1 = fma(r4, K[15], r11)
			r11 = fma(r4, K[12], r2)
			r2 = fma(r4, K[9], r5)
			K[42] = (r9 + r15)
			K[24] = (r13 + r14)
			r13 = fma(r22, K[16], r1)
			K[47] = fma(r22, K[13], r11)
			K[19] = fma(r22, K[10], r2)
			K[28] = (0.0 + r13)
			K[29] = (0.0 + K[47])
			K[36] = (0.0 + K[19])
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
			r8 = fma(0.5, 0, r9)
			r9 = (K[40] * r8)
			r8 = (K[18] * r5)
			r5 = (r9 * K[46])
			r7 = (r9 * K[20])
			r6 = fma(r8, K[30], r5)
			r5 = (r9 * K[33])
			r9 = fma(r8, K[38], r7)
			r7 = (0.0 + r6)
			r6 = fma(r8, K[41], r5)
			r5 = (0.0 + r9)
			r9 = (r7 * W[12][1])
			r8 = (r7 * W[14][1])
			r10 = (0.0 + r6)
			r6 = (r7 * W[13][1])
			r7 = fma(r5, W[12][2], r9)
			r9 = fma(r5, W[14][2], r8)
			r8 = fma(r5, W[13][2], r6)
			r6 = fma(r10, W[12][3], r7)
			r7 = fma(r10, W[13][3], r8)
			r8 = (r6 + W[12][4])
			r6 = fma(r10, W[14][3], r9)
			r10 = (r7 + W[13][4])
			r7 = (r8 * r8)
			r9 = (r6 + W[14][4])
			r6 = fma(r10, r10, r7)
			r7 = fma(r9, r9, r6)
			r6 = sqrt(r7)
			r5 = (r6 > 0.0)
			r6 = (K[22] + r9)
			r11 = (K[42] + r10)
			r12 = (K[24] + r8)
			r13 = K[19]
			r14 = K[24]
			r15 = K[42]
			r16 = K[47]
			r17 = K[36]
			r18 = K[29]
			r19 = K[28]
			r20 = r12
			r21 = r11
			r22 = r6
			if r5 then
				r5 = (0.0 < D[2][4])
				if r5 then
					r13 = D[2][4]
				end
				if r5 then
					r23 = (1.0 / r13)
					r14 = r23
				end
				r23 = r14
				if r5 then
					r13 = (K[36] * r14)
					r15 = r13
				end
				r13 = r15
				if r5 then
					r15 = (K[29] * r14)
					r16 = r15
				end
				r15 = r16
				if r5 then
					r16 = (K[28] * r14)
					r23 = r16
				end
				r16 = r23
				if (not r5) then
					r5 = (K[5] + 1.0)
					r23 = ((-0.23446521317051744) * r5)
					r14 = exp2(r23)
					r23 = fma((-6.1531303535027346), r14, 6.1531303535027346)
					r14 = (0.0 - r23)
					r23 = (r5 + r14)
					r14 = (r23 * 6.6666677263049641)
					r23 = (r14 * 0.0010000000474974513)
					r14 = (r23 * 0)
					r24 = (r23 * (-1))
					r25 = (r23 * 0)
					r23 = (r24 * K[27])
					r26 = (r24 * K[45])
					r27 = (r24 * K[44])
					r24 = fma(r14, K[23], r23)
					r23 = fma(r14, K[21], r26)
					r26 = fma(r14, K[39], r27)
					r14 = fma(r25, K[37], r24)
					r24 = ((-0.23446521317051744) * r5)
					r5 = exp2(r24)
					r24 = fma(r5, (-6.6666677263049641), 6.6666677263049641)
					r5 = fma(r25, K[43], r23)
					r23 = fma(r24, K[35], r14)
					r14 = fma(r25, K[17], r26)
					r25 = fma(r24, K[25], r5)
					r5 = (0.0 - K[32])
					r26 = (r23 + r5)
					r23 = fma(r24, K[26], r14)
					r24 = (0.0 - K[31])
					r14 = (r25 + r24)
					r25 = (r26 * K[14])
					r24 = (r26 * K[8])
					r5 = (r26 * K[11])
					r26 = (0.0 - K[34])
					r27 = (r23 + r26)
					r23 = fma(r14, K[15], r25)
					r25 = fma(r14, K[9], r24)
					r24 = fma(r14, K[12], r5)
					r14 = fma(r27, K[16], r23)
					r23 = fma(r27, K[10], r25)
					r25 = fma(r27, K[13], r24)
					r27 = (0.0 + r14)
					r14 = (0.0 + r23)
					r23 = (0.0 + r25)
					r17 = r14
					r18 = r23
					r19 = r27
					r16 = r27
					r13 = r14
					r15 = r23
				end
				r23 = (r17 * r17)
				r14 = rsq(r7)
				r7 = fma(r18, r18, r23)
				r23 = fma(r19, r19, r7)
				r7 = (r8 * r14)
				r8 = sqrt(r23)
				r27 = (r10 * r14)
				r10 = (r9 * r14)
				r14 = (r8 > 0.0)
				if r14 then
					r14 = (r16 * 0.5)
					r16 = rsq(r23)
					r23 = (r16 * r17)
					r17 = (r16 * r18)
					r18 = (r16 * r19)
					r19 = (r7 * r23)
					r7 = fma(r27, r17, r19)
					r27 = (r13 * 0.5)
					r13 = fma(r10, r18, r7)
					r10 = (r15 * 0.5)
					r15 = fma(r13, r27, r12)
					r12 = fma(r13, r10, r11)
					r10 = fma(r13, r14, r6)
					r20 = r15
					r21 = r12
					r22 = r10
				end
			end
			r10 = (r20 * W[0][1])
			r12 = (r20 * W[1][1])
			r15 = (r20 * W[2][1])
			r6 = (r20 * W[9][1])
			r13 = (r20 * W[8][1])
			r14 = fma(r21, W[0][2], r10)
			r10 = fma(r21, W[1][2], r12)
			r12 = fma(r21, W[2][2], r15)
			r15 = (r20 * W[3][1])
			r11 = fma(r21, W[9][2], r6)
			r6 = (r20 * W[11][1])
			r20 = fma(r22, W[0][3], r14)
			r14 = fma(r22, W[1][3], r10)
			r10 = fma(r22, W[2][3], r12)
			r12 = fma(r21, W[3][2], r15)
			r15 = fma(r21, W[8][2], r13)
			r13 = fma(r21, W[11][2], r6)
			r21 = (r20 + W[0][4])
			r20 = (r14 + W[1][4])
			r14 = (r10 + W[2][4])
			r10 = fma(r22, W[3][3], r12)
			r12 = fma(r22, W[11][3], r13)
			r13 = (r21 * W[7][1])
			r6 = (r21 * W[6][1])
			r21 = (r14 + 0.30000001192092896)
			r14 = (r10 + W[3][4])
			r10 = fma(r20, W[7][2], r13)
			r13 = fma(r20, W[6][2], r6)
			r20 = fma(r21, W[7][3], r10)
			r10 = fma(r21, W[6][3], r13)
			r13 = fma(r22, W[9][3], r11)
			r11 = fma(r14, W[7][4], r20)
			r20 = fma(r14, W[6][4], r10)
			r14 = (1.0 / r11)
			r11 = fma(r22, W[8][3], r15)
			r15 = (r13 + W[9][4])
			r13 = (r11 + W[8][4])
			r11 = (r20 * r14)
			r20 = (r12 + W[11][4])
			r12 = (r11 * r20)
			r2 = r13
			r4 = r15
			r1 = r12
			r3 = r20
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

