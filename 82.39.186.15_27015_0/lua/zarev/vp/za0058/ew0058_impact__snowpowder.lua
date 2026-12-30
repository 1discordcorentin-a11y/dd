-- oink.industries
-- lua source: lua/zarev/vp/za0058/ew0058_impact__snowpowder.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24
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
			K[31] = A.EmtMat0Attr[1]
			K[46] = A.EmtMat0Attr[2]
			K[27] = A.EmtMat0Attr[3]
			K[37] = A.EmtMat1Attr[1]
			K[28] = A.EmtMat1Attr[2]
			K[43] = A.EmtMat1Attr[3]
			K[12] = A.EmtMat2Attr[1]
			K[17] = A.EmtMat2Attr[2]
			K[25] = A.EmtMat2Attr[3]
			r2 = A.ScaleAttr[1]
			r1 = (K[31] * K[31])
			r4 = (K[46] * K[46])
			r5 = (K[27] * K[27])
			r6 = fma(K[37], K[37], r1)
			r1 = A.RandomAttr[1]
			r7 = fma(K[28], K[28], r4)
			r4 = fma(K[43], K[43], r5)
			r5 = fma(K[12], K[12], r6)
			r6 = fma(K[17], K[17], r7)
			r7 = sqrt(r5)
			r8 = fma(K[25], K[25], r4)
			r4 = sqrt(r6)
			K[34] = sqrt(r8)
			r9 = (r7 > 0.0)
			r10 = (r4 > 0.0)
			r11 = mn(0.0, r1)
			r12 = (r11 + (-0.0))
			r11 = clamp(r12, 0.0, 1.0)
			r12 = r7
			r7 = r6
			r13 = r4
			if r9 then
				r4 = rsq(r5)
				r12 = r4
			end
			if r10 then
				r4 = rsq(r6)
				r7 = r4
			end
			r4 = (K[34] > 0.0)
			r6 = (r11 + r2)
			if r4 then
				r11 = rsq(r8)
				r13 = r11
			end
			if r9 then
				r11 = (r12 * K[31])
				K[52] = r11
			else
				K[52] = 0
			end
			if r9 then
				r11 = (r12 * K[37])
				K[20] = r11
			else
				K[20] = 0
			end
			if r9 then
				r9 = (r12 * K[12])
				K[45] = r9
			else
				K[45] = 0
			end
			if r10 then
				r9 = (r7 * K[46])
				r12 = r9
			else
				r12 = 0
			end
			K[36] = r12
			if r10 then
				r12 = (r7 * K[28])
				K[18] = r12
			else
				K[18] = 0
			end
			if r10 then
				r12 = (r7 * K[17])
				K[15] = r12
			else
				K[15] = 0
			end
			if (not r10) then
				K[36] = 0
			end
			if r4 then
				r10 = (r13 * K[27])
				r12 = r10
			else
				r12 = 0
			end
			K[53] = r12
			if r4 then
				r12 = (r13 * K[43])
				r10 = r12
			else
				r10 = 0
			end
			K[33] = r10
			if r4 then
				r10 = (r13 * K[25])
				K[16] = r10
			else
				K[16] = 0
			end
			if (not r4) then
				K[33] = 0
			end
			if (not r4) then
				K[53] = 0
			end
			r4 = (1.0 / r3)
			r3 = (K[5] * r4)
			r4 = A.RandomAttr[2]
			r10 = A.RandomAttr[3]
			r13 = (r1 * 2.0)
			r12 = floor(r13)
			r13 = (r12 > 0.0)
			r7 = (r13 and 1.0 or 0.0)
			r13 = (r12 < 0.0)
			r12 = (r13 and 1.0 or 0.0)
			r13 = (r4 * 2.0)
			r9 = (0.0 - r12)
			r12 = (r7 + r9)
			r7 = floor(r13)
			r13 = (r3 + (-0.10000000149011612))
			r9 = (r3 + 0)
			r11 = (r10 * 2.0)
			r8 = (r3 >= 0)
			r2 = (r8 and 1.0 or 0.0)
			r8 = floor(r11)
			r11 = (r3 >= 0.10000000149011612)
			r5 = (r11 and 1.0 or 0.0)
			r11 = fma(0.77777768886138487, r13, 0.54000002145767212)
			r14 = fma(r9, 2.1780001792609665, 0.32220000028610229)
			r15 = fma(r9, 2.1780001792609665, 0.32220000028610229)
			r9 = fma(0.77777768886138487, r13, 0.54000002145767212)
			r13 = (r7 > 0.0)
			r16 = (r13 and 1.0 or 0.0)
			r13 = (r7 < 0.0)
			r7 = (r13 and 1.0 or 0.0)
			r13 = fma(r2, (-0.32220000028610229), 0.32220000028610229)
			r17 = (0.0 - r5)
			r18 = fma(r2, r17, r2)
			r17 = (r8 > 0.0)
			r19 = (r17 and 1.0 or 0.0)
			r17 = (r3 + (-0.37000000476837158))
			r20 = fma(r2, (-0.32220000028610229), 0.32220000028610229)
			r2 = (0.0 - r7)
			r7 = (r16 + r2)
			r16 = fma(r15, r18, r13)
			r15 = (r1 + r10)
			r13 = (r8 < 0.0)
			r8 = (r13 and 1.0 or 0.0)
			r13 = fma(r14, r18, r20)
			r18 = (r1 + r4)
			r20 = (r4 + r10)
			r14 = fma(0.3968253998289063, r17, 0.75)
			r2 = fma(0.3968253998289063, r17, 0.75)
			r17 = fma(r18, 0.5, (-0.5))
			r18 = (0.0 - r8)
			r8 = (r19 + r18)
			r18 = (r3 >= 0.37000000476837158)
			r19 = (r18 and 1.0 or 0.0)
			r18 = fma(r15, 0.5, (-0.5))
			r15 = fma(r20, 0.5, (-0.5))
			r20 = (r17 * 0)
			r17 = A.InitRotateAttr[1]
			r21 = A.InitRotateAttr[2]
			r22 = A.InitRotateAttr[3]
			r23 = (0.0 - r19)
			r24 = fma(r5, r23, r5)
			r23 = (r18 * 0.01745329238474369)
			r18 = (r15 * 0)
			r15 = (r3 >= 1)
			r3 = (r15 and 1.0 or 0.0)
			r15 = (r8 * 0)
			r8 = fma(r11, r24, r13)
			r11 = A.ScaleAttr[2]
			r13 = fma(r9, r24, r16)
			K[9] = A.LocalVecAttr[1]
			K[10] = A.LocalVecAttr[2]
			K[11] = A.LocalVecAttr[3]
			r9 = (K[5] + D[2][4])
			r24 = fma(r20, 2.0, 0)
			r20 = fma(r18, 2.0, 0)
			r18 = (0.0 - r3)
			r16 = fma(r19, r18, r19)
			r18 = fma(r23, 2.0, 0)
			r23 = (r7 * 0)
			r7 = (r12 * 0)
			r12 = fma(r14, r16, r8)
			r8 = fma(r2, r16, r13)
			r16 = (r24 * r23)
			r2 = (r20 * r15)
			r13 = (r18 * r7)
			r14 = (r23 * r17)
			r23 = (r15 * r21)
			r15 = fma(r16, (-2.0), r24)
			r24 = fma(r2, (-2.0), r20)
			r20 = fma(r13, (-2.0), r18)
			r18 = fma(r14, (-2.0), r17)
			r17 = fma(r23, (-2.0), r21)
			r21 = (r7 * r22)
			r7 = (r9 * (-0.074000599547213899))
			r23 = exp2(r7)
			r7 = fma((-19.495720694526682), r23, 19.495720694526682)
			r23 = (0.0 - r7)
			r7 = (r9 + r23)
			r23 = (r7 * 19.999995231629555)
			r7 = (r23 * 0.00050000002374872565)
			r23 = (r7 * 0)
			r14 = (r7 * (-1))
			r13 = (r7 * 0)
			r7 = (r14 * K[18])
			r2 = (r14 * K[33])
			r16 = (r14 * K[20])
			r14 = fma(r21, (-2.0), r22)
			r21 = fma(r3, 1, r12)
			r12 = fma(r3, 1, r8)
			r8 = fma(r23, K[36], r7)
			r7 = fma(r23, K[53], r2)
			r2 = fma(r23, K[52], r16)
			r23 = (r10 + (-0.5))
			r10 = (r1 + (-0.5))
			r1 = (r4 + (-0.5))
			r4 = (r9 * (-0.074000599547213899))
			r9 = exp2(r4)
			r4 = fma(r9, (-19.999995231629555), 19.999995231629555)
			r9 = fma(r23, 6.2831840515136719, r14)
			r14 = A.ScaleAttr[4]
			r23 = fma(r10, 0, r18)
			r18 = fma(r1, 0, r17)
			r17 = A.LocalPosAttr[1]
			r1 = A.LocalPosAttr[2]
			r10 = A.LocalPosAttr[3]
			r16 = fma(r13, K[15], r8)
			r8 = fma(r20, K[5], r9)
			r9 = fma(r15, K[5], r23)
			r23 = fma(r13, K[45], r2)
			r2 = (r12 * r11)
			r11 = fma(r24, K[5], r18)
			r24 = fma(r4, K[10], r16)
			r16 = fma(r13, K[16], r7)
			r13 = (r6 * r21)
			r21 = fma(r4, K[9], r23)
			r23 = cos(r9)
			K[30] = (r2 * D[3][3])
			r2 = sin(r11)
			r6 = sin(r9)
			r9 = cos(r11)
			r11 = fma(r4, K[11], r16)
			r16 = cos(r8)
			r4 = sin(r8)
			K[39] = (r13 * D[3][2])
			r13 = fma(r24, r14, r1)
			r1 = fma(r21, r14, r17)
			r17 = fma(r11, r14, r10)
			r14 = (r23 * r2)
			r10 = (r6 * r2)
			r2 = (r6 * r9)
			K[8] = (r6 * r16)
			r6 = (r23 * r9)
			K[48] = (r16 * r23)
			K[49] = (r16 * r9)
			K[50] = (0.0 - r4)
			r16 = (0.0 - r14)
			K[14] = fma(r4, r2, r16)
			K[13] = fma(r4, r6, r10)
			r10 = (K[5] * (-0.074000599547213899))
			r4 = exp2(r10)
			r10 = fma((-19.495720694526682), r4, 19.495720694526682)
			r4 = (0.0 - r10)
			r10 = (K[5] + r4)
			r4 = (r10 * 19.999995231629555)
			r10 = (r4 * 0.00050000002374872565)
			r4 = (r10 * 0)
			r6 = (r10 * (-1))
			r2 = (r10 * 0)
			r10 = A.EmtMat2Attr[4]
			r16 = (r6 * K[33])
			r14 = (r6 * K[18])
			r9 = (r6 * K[20])
			r6 = fma(r4, K[53], r16)
			r16 = fma(r4, K[36], r14)
			r14 = A.EmtMat0Attr[4]
			r23 = fma(r4, K[52], r9)
			r9 = A.EmtMat1Attr[4]
			r4 = fma(r2, K[15], r16)
			r16 = fma(r2, K[45], r23)
			r23 = fma(r2, K[16], r6)
			r2 = (r1 * K[12])
			r6 = (r1 * K[37])
			r8 = (r1 * K[31])
			r1 = (K[5] < 0.0010000000474974513)
			r7 = fma(r13, K[17], r2)
			r2 = fma(r13, K[28], r6)
			r6 = fma(r13, K[46], r8)
			r13 = (K[5] * (-0.074000599547213899))
			r8 = exp2(r13)
			r13 = fma(r8, (-19.999995231629555), 19.999995231629555)
			r8 = fma(r13, K[9], r16)
			r16 = fma(r13, K[10], r4)
			r4 = fma(r13, K[11], r23)
			K[23] = r8
			K[24] = r16
			K[35] = r4
			if r1 then
				r1 = (K[9] * K[9])
				r4 = fma(K[10], K[10], r1)
				r1 = fma(K[11], K[11], r4)
				r4 = rsq(r1)
				r1 = (r4 * K[10])
				r16 = (r4 * K[9])
				r8 = (r4 * K[11])
				r4 = fma(r1, (-0.0010000000474974513), r24)
				r1 = fma(r16, (-0.0010000000474974513), r21)
				r16 = fma(r8, (-0.0010000000474974513), r11)
				K[23] = r1
				K[24] = r4
				K[35] = r16
			end
			r16 = (0.0 - K[23])
			r4 = (r21 + r16)
			K[32] = fma(r17, K[43], r2)
			r2 = (0.0 - K[24])
			r21 = (r24 + r2)
			r24 = fma(r17, K[25], r7)
			r7 = (r4 * K[12])
			r2 = (r4 * K[37])
			r16 = (r4 * K[31])
			r4 = fma(r17, K[27], r6)
			r6 = (0.0 - K[35])
			r17 = (r11 + r6)
			K[38] = (r24 + r10)
			r24 = fma(r21, K[17], r7)
			r7 = fma(r21, K[28], r2)
			r2 = fma(r21, K[46], r16)
			K[26] = (r4 + r14)
			K[40] = (K[32] + r9)
			K[41] = fma(r17, K[25], r24)
			r24 = fma(r17, K[43], r7)
			K[42] = fma(r17, K[27], r2)
			K[44] = (0.0 + K[41])
			K[29] = (0.0 + r24)
			K[51] = (0.0 + K[42])
			r24 = (0.0 - W[17][1])
			r2 = (K[26] + r24)
			r24 = (0.0 - W[17][2])
			r17 = (K[40] + r24)
			K[22] = (0.0 - K[26])
			K[21] = (0.0 - K[40])
			r24 = (r2 * r2)
			r2 = (0.0 - W[17][3])
			r7 = (K[38] + r2)
			r2 = fma(r17, r17, r24)
			r24 = fma(r7, r7, r2)
			r7 = sqrt(r24)
			r24 = mn(r7, 3)
			K[19] = (r24 * 0.33333333333333331)
			K[47] = (0.0 - K[38])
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
			r6 = K[34]
			r7 = band(f2i(r5), 1)
			r8 = (r7 ~= 0)
			r7 = band(f2i(r5), 2)
			r5 = (r7 ~= 0)
			if r8 then
				r6 = 0.5
			end
			r7 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r8) then
				r7 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, 0, r9)
			r9 = fma(0.5, 0, r7)
			r7 = (K[30] * r5)
			r5 = (K[39] * r9)
			r9 = (r7 * K[50])
			r8 = (r7 * K[48])
			r6 = (r7 * K[8])
			r7 = fma(r5, K[49], r9)
			r9 = fma(r5, K[13], r8)
			r8 = (0.0 + r7)
			r7 = fma(r5, K[14], r6)
			r6 = (0.0 + r9)
			r9 = (r8 * W[12][1])
			r5 = (r8 * W[14][1])
			r10 = (r8 * W[13][1])
			r8 = (0.0 + r7)
			r7 = fma(r6, W[12][2], r9)
			r9 = fma(r6, W[14][2], r5)
			r5 = fma(r6, W[13][2], r10)
			r10 = fma(r8, W[12][3], r7)
			r7 = fma(r8, W[14][3], r9)
			r9 = fma(r8, W[13][3], r5)
			r8 = (r10 + W[12][4])
			r10 = (r9 + W[13][4])
			r9 = (r8 * r8)
			r5 = (r7 + W[14][4])
			r7 = fma(r10, r10, r9)
			r9 = r7
			r6 = fma(r5, r5, r7)
			r7 = sqrt(r6)
			r11 = (r7 > 0.0)
			r7 = (K[26] + r8)
			r12 = (K[40] + r10)
			r13 = (K[38] + r5)
			r14 = K[41]
			r15 = K[42]
			r16 = K[32]
			r17 = K[51]
			r18 = K[29]
			r19 = K[44]
			r20 = r7
			r21 = r12
			r22 = r13
			if r11 then
				r11 = (0.0 < D[2][4])
				if r11 then
					r9 = D[2][4]
				end
				if r11 then
					r23 = (1.0 / r9)
					r14 = r23
				end
				r23 = r14
				if r11 then
					r9 = (K[51] * r14)
					r15 = r9
				end
				r9 = r15
				if r11 then
					r15 = (K[29] * r14)
					r16 = r15
				end
				r15 = r16
				if r11 then
					r16 = (K[44] * r14)
					r23 = r16
				end
				r16 = r23
				if (not r11) then
					r11 = (K[5] + 1.0)
					r23 = ((-0.074000599547213899) * r11)
					r14 = exp2(r23)
					r23 = fma((-19.495720694526682), r14, 19.495720694526682)
					r14 = (0.0 - r23)
					r23 = (r11 + r14)
					r14 = (r23 * 19.999995231629555)
					r23 = (r14 * 0.00050000002374872565)
					r14 = (r23 * 0)
					r24 = (r23 * (-1))
					r25 = (r23 * 0)
					r23 = (r24 * K[20])
					r26 = (r24 * K[18])
					r27 = (r24 * K[33])
					r24 = fma(r14, K[52], r23)
					r23 = fma(r14, K[36], r26)
					r26 = fma(r14, K[53], r27)
					r14 = fma(r25, K[45], r24)
					r24 = ((-0.074000599547213899) * r11)
					r11 = exp2(r24)
					r24 = fma(r11, (-19.999995231629555), 19.999995231629555)
					r11 = fma(r25, K[15], r23)
					r23 = fma(r24, K[9], r14)
					r14 = fma(r25, K[16], r26)
					r25 = fma(r24, K[10], r11)
					r11 = (0.0 - K[23])
					r26 = (r23 + r11)
					r23 = fma(r24, K[11], r14)
					r24 = (0.0 - K[24])
					r14 = (r25 + r24)
					r25 = (r26 * K[12])
					r24 = (r26 * K[31])
					r11 = (r26 * K[37])
					r26 = (0.0 - K[35])
					r27 = (r23 + r26)
					r23 = fma(r14, K[17], r25)
					r25 = fma(r14, K[46], r24)
					r24 = fma(r14, K[28], r11)
					r14 = fma(r27, K[25], r23)
					r23 = fma(r27, K[27], r25)
					r25 = fma(r27, K[43], r24)
					r27 = (0.0 + r14)
					r14 = (0.0 + r23)
					r23 = (0.0 + r25)
					r17 = r14
					r18 = r23
					r19 = r27
					r9 = r14
					r16 = r27
					r15 = r23
				end
				r23 = (r17 * r17)
				r27 = rsq(r6)
				r6 = fma(r18, r18, r23)
				r23 = fma(r19, r19, r6)
				r6 = (r8 * r27)
				r8 = sqrt(r23)
				r14 = (r10 * r27)
				r10 = (r5 * r27)
				r27 = (r8 > 0.0)
				if r27 then
					r27 = (r9 * 0.5)
					r9 = rsq(r23)
					r23 = (r16 * 0.5)
					r16 = (r9 * r17)
					r17 = (r9 * r18)
					r18 = (r6 * r16)
					r6 = (r9 * r19)
					r19 = fma(r14, r17, r18)
					r18 = (r15 * 0.5)
					r15 = fma(r10, r6, r19)
					r19 = fma(r15, r27, r7)
					r7 = fma(r15, r18, r12)
					r12 = fma(r15, r23, r13)
					r20 = r19
					r21 = r7
					r22 = r12
				end
			end
			r12 = (K[22] + r20)
			r20 = (K[21] + r21)
			r21 = (K[47] + r22)
			r22 = fma(K[19], r12, K[26])
			r12 = fma(K[19], r20, K[40])
			r20 = fma(K[19], r21, K[38])
			r21 = (r22 * W[11][1])
			r7 = (r22 * W[10][1])
			r19 = (r22 * W[8][1])
			r23 = (r22 * W[9][1])
			r22 = fma(r12, W[11][2], r21)
			r21 = fma(r12, W[10][2], r7)
			r7 = fma(r12, W[8][2], r19)
			r19 = fma(r12, W[9][2], r23)
			r23 = fma(r20, W[11][3], r22)
			r22 = fma(r20, W[10][3], r21)
			r21 = fma(r20, W[8][3], r7)
			r7 = fma(r20, W[9][3], r19)
			r19 = (r23 + W[11][4])
			r23 = (r22 + W[10][4])
			r22 = (r21 + W[8][4])
			r21 = (r7 + W[9][4])
			r2 = r22
			r4 = r21
			r1 = r23
			r3 = r19
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

