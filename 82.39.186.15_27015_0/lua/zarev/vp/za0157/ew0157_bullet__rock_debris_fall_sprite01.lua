-- oink.industries
-- lua source: lua/zarev/vp/za0157/ew0157_bullet__rock_debris_fall_sprite01.lua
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
			K[36] = A.EmtMat0Attr[1]
			K[31] = A.EmtMat0Attr[2]
			K[27] = A.EmtMat0Attr[3]
			K[33] = A.EmtMat1Attr[1]
			K[29] = A.EmtMat1Attr[2]
			K[26] = A.EmtMat1Attr[3]
			K[39] = A.EmtMat2Attr[1]
			K[30] = A.EmtMat2Attr[2]
			K[45] = A.EmtMat2Attr[3]
			r2 = A.RandomAttr[1]
			r1 = A.ScaleAttr[1]
			r4 = (K[31] * K[31])
			r5 = (K[27] * K[27])
			r6 = (K[36] * K[36])
			r7 = fma(K[29], K[29], r4)
			r4 = fma(K[26], K[26], r5)
			r5 = fma(K[33], K[33], r6)
			r6 = fma(K[30], K[30], r7)
			r7 = fma(K[45], K[45], r4)
			r4 = sqrt(r6)
			r8 = fma(K[39], K[39], r5)
			r5 = sqrt(r7)
			r9 = mn(0.0, r2)
			r10 = sqrt(r8)
			r11 = (r9 + (-0.0))
			r9 = clamp(r11, 0.0, 1.0)
			r11 = (r4 > 0.0)
			r4 = (r5 > 0.0)
			r5 = (r9 + r1)
			r9 = (r10 > 0.0)
			r1 = r10
			r10 = r8
			if r11 then
				r12 = rsq(r6)
				r6 = r12
			else
				r6 = 0
			end
			r12 = r6
			if (not r11) then
				r12 = 0
			end
			K[42] = r12
			if r4 then
				r6 = rsq(r7)
				r1 = r6
			end
			r6 = r1
			if r9 then
				r1 = rsq(r8)
				r10 = r1
			end
			if (not r4) then
				r6 = 0
			end
			K[11] = r6
			if r11 then
				r1 = (r12 * K[31])
				K[20] = r1
			else
				K[20] = 0
			end
			if r11 then
				r1 = (r12 * K[29])
				K[47] = r1
			else
				K[47] = 0
			end
			if r4 then
				r1 = (r6 * K[27])
				K[48] = r1
			else
				K[48] = 0
			end
			if r4 then
				r1 = (r6 * K[26])
				K[40] = r1
			else
				K[40] = 0
			end
			if r9 then
				r1 = (r10 * K[36])
				K[14] = r1
			else
				K[14] = 0
			end
			if r9 then
				r1 = (r10 * K[33])
				K[38] = r1
			else
				K[38] = 0
			end
			if r9 then
				r9 = (r10 * K[39])
				K[43] = r9
			else
				K[43] = 0
			end
			if r11 then
				r11 = (r12 * K[30])
				K[42] = r11
			end
			if r4 then
				r4 = (r6 * K[45])
				K[11] = r4
			end
			r4 = (1.0 / r3)
			r3 = (K[5] * r4)
			r4 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r11 = (r2 * 2.0)
			r12 = floor(r11)
			r11 = (r2 + r4)
			r9 = (r4 + r6)
			r10 = (r2 + r6)
			r1 = fma(r11, 0.5, (-0.5))
			r11 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = (r12 < 0.0)
			r8 = (r10 and 1.0 or 0.0)
			r10 = (r12 > 0.0)
			r12 = (r10 and 1.0 or 0.0)
			r10 = (r4 * 2.0)
			r7 = floor(r10)
			r10 = (0.0 - r8)
			r8 = (r10 + r12)
			r12 = (r6 * 2.0)
			r10 = floor(r12)
			r12 = (r3 + (-0.82999998331069946))
			r13 = (r3 + 0)
			r14 = fma(r13, 0.69230774521122507, 0.5899999737739563)
			r15 = fma(r13, 0.69230774521122507, 0.5899999737739563)
			r16 = fma(r13, 0.69230774521122507, 0.5899999737739563)
			r13 = (r7 < 0.0)
			r17 = (r13 and 1.0 or 0.0)
			r13 = fma(r12, (-2.94117618184604), 0.5)
			r18 = fma(r12, (-2.94117618184604), 0.5)
			r19 = fma(r12, (-2.94117618184604), 0.5)
			r12 = (r7 > 0.0)
			r7 = (r12 and 1.0 or 0.0)
			r12 = (r3 + (-0.51999998092651367))
			r20 = (r10 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = (r10 > 0.0)
			r10 = (r20 and 1.0 or 0.0)
			r20 = (0.0 - r17)
			r17 = (r20 + r7)
			r20 = fma((-1.4516128536069557), r12, 0.94999998807907104)
			r7 = fma((-1.4516128536069557), r12, 0.94999998807907104)
			r22 = (0.0 - r21)
			r21 = (r22 + r10)
			r10 = (K[5] * (-0.014499555797527194))
			r22 = fma((-1.4516128536069557), r12, 0.94999998807907104)
			r12 = (r3 >= 0)
			r23 = (r12 and 1.0 or 0.0)
			r12 = (r3 >= 0.51999998092651367)
			r24 = (r12 and 1.0 or 0.0)
			r12 = (r1 * 0)
			r1 = exp2(r10)
			r10 = fma(r23, (-0.5899999737739563), 0.5899999737739563)
			r25 = fma(r23, (-0.5899999737739563), 0.5899999737739563)
			r26 = (0.0 - r24)
			r27 = fma(r23, r26, r23)
			r26 = A.ScaleAttr[3]
			r28 = (r11 * 0)
			r11 = (r9 * 0)
			r9 = fma(r23, (-0.5899999737739563), 0.5899999737739563)
			r23 = (r3 >= 0.82999998331069946)
			r29 = (r23 and 1.0 or 0.0)
			r23 = fma(r12, 2.0, 0)
			r12 = fma(r14, r27, r10)
			r14 = fma(r28, 2.0, 0)
			r28 = fma(r11, 2.0, 0.087266460061073303)
			r11 = A.InitRotateAttr[1]
			r10 = A.InitRotateAttr[2]
			r30 = A.InitRotateAttr[3]
			r31 = (r17 * 1)
			r17 = fma(r15, r27, r9)
			r15 = (0.0 - r29)
			r9 = fma(r24, r15, r24)
			r15 = (r3 >= 1)
			r3 = (r15 and 1.0 or 0.0)
			r15 = fma(r16, r27, r25)
			r25 = fma(r1, (-100.00009536752259), 100.00009536752259)
			r1 = fma(r20, r9, r12)
			r20 = A.ScaleAttr[2]
			r12 = (0.0 - r3)
			r27 = fma(r29, r12, r29)
			r12 = fma(r7, r9, r17)
			r17 = A.ScaleAttr[4]
			r7 = (r21 * 1)
			r21 = fma(r22, r9, r15)
			r9 = (r8 * 1)
			r8 = fma(r13, r27, r1)
			r1 = (r23 * r31)
			r13 = fma(r18, r27, r12)
			K[17] = A.LocalVecAttr[1]
			K[16] = A.LocalVecAttr[2]
			K[15] = A.LocalVecAttr[3]
			r12 = (K[5] + D[2][4])
			r18 = fma(r19, r27, r21)
			r19 = (r14 * r7)
			r21 = (r28 * r9)
			r27 = fma(r1, (-2.0), r23)
			r1 = (r7 * r10)
			r7 = (r31 * r11)
			r31 = fma(r19, (-2.0), r14)
			r14 = (r9 * r30)
			r9 = fma(r21, (-2.0), r28)
			r21 = fma(r1, (-2.0), r10)
			r1 = fma(r3, 0, r8)
			r8 = fma(r3, 0, r13)
			r13 = fma(r7, (-2.0), r11)
			r7 = fma(r14, (-2.0), r30)
			r14 = fma(r3, 0, r18)
			r18 = (r12 * (-0.1202942075464391))
			r3 = exp2(r18)
			r18 = fma((-11.993054773173956), r3, 11.993054773173956)
			r3 = (0.0 - r18)
			r18 = (r12 + r3)
			r3 = (r18 * 12.500002607703752)
			r18 = (r3 * 0.0099999997764825821)
			r3 = (r18 * 0)
			r30 = (r18 * (-1))
			r11 = (r18 * 0)
			r18 = (r30 * K[47])
			r10 = (r30 * K[40])
			r28 = (r30 * K[38])
			r30 = (r4 + (-0.5))
			r4 = (r6 + (-0.5))
			r6 = (r2 + (-0.5))
			r2 = fma(r3, K[20], r18)
			r18 = fma(r3, K[48], r10)
			r10 = fma(r3, K[14], r28)
			r28 = fma(r30, 0, r21)
			r21 = fma(r4, 6.2831854820251465, r7)
			r4 = fma(r6, 0, r13)
			r6 = (r12 * (-0.1202942075464391))
			r12 = exp2(r6)
			r6 = fma(r12, (-12.500002607703752), 12.500002607703752)
			r12 = fma(r31, r25, r28)
			r28 = A.LocalPosAttr[1]
			r31 = A.LocalPosAttr[2]
			r13 = A.LocalPosAttr[3]
			r7 = fma(r9, r25, r21)
			r9 = fma(r27, r25, r4)
			r27 = (r5 * r1)
			r1 = fma(r11, K[43], r10)
			r10 = fma(r11, K[42], r2)
			r2 = fma(r11, K[11], r18)
			r18 = (r8 * r20)
			r20 = (r14 * r26)
			r26 = fma(r6, K[17], r1)
			r1 = fma(r6, K[16], r10)
			r10 = fma(r6, K[15], r2)
			K[37] = (r20 * D[3][4])
			r20 = sin(r7)
			r2 = sin(r9)
			K[55] = (r27 * D[3][2])
			r27 = cos(r9)
			K[50] = (r18 * D[3][3])
			r18 = cos(r7)
			r7 = fma(r26, r17, r28)
			r28 = cos(r12)
			r9 = fma(r1, r17, r31)
			r31 = sin(r12)
			r12 = fma(r10, r17, r13)
			K[44] = (r18 * r2)
			K[8] = (r18 * r27)
			r17 = (r27 * r28)
			r13 = (r2 * r31)
			r6 = (r27 * r31)
			r27 = (r2 * r28)
			K[10] = (r18 * r31)
			K[9] = (r18 * r28)
			K[13] = fma(r20, r17, r13)
			K[12] = (0.0 - r20)
			r18 = (0.0 - r6)
			K[19] = fma(r20, r27, r18)
			K[18] = fma(r20, r13, r17)
			r13 = (0.0 - r27)
			K[21] = fma(r20, r6, r13)
			r20 = (K[5] * (-0.1202942075464391))
			r13 = exp2(r20)
			r20 = fma((-11.993054773173956), r13, 11.993054773173956)
			r13 = (0.0 - r20)
			r20 = (K[5] + r13)
			r13 = (r20 * 12.500002607703752)
			r20 = (r13 * 0.0099999997764825821)
			r13 = (r20 * 0)
			r6 = (r20 * (-1))
			r27 = (r20 * 0)
			r20 = (r6 * K[47])
			r17 = A.EmtMat2Attr[4]
			r18 = (r6 * K[40])
			r28 = (r6 * K[38])
			r6 = fma(r13, K[20], r20)
			r20 = A.EmtMat0Attr[4]
			r31 = fma(r13, K[14], r28)
			r28 = A.EmtMat1Attr[4]
			r2 = fma(r13, K[48], r18)
			r18 = fma(r27, K[42], r6)
			r6 = fma(r27, K[43], r31)
			r31 = fma(r27, K[11], r2)
			r2 = (r7 * K[39])
			r27 = (r7 * K[33])
			r13 = (r7 * K[36])
			r7 = (K[5] < 0.0010000000474974513)
			r14 = fma(r9, K[30], r2)
			r2 = fma(r9, K[29], r27)
			r27 = fma(r9, K[31], r13)
			r13 = (K[5] * (-0.1202942075464391))
			r9 = exp2(r13)
			r13 = fma(r9, (-12.500002607703752), 12.500002607703752)
			r9 = fma(r13, K[17], r6)
			r6 = fma(r13, K[16], r18)
			r18 = fma(r13, K[15], r31)
			K[34] = r9
			K[35] = r6
			K[32] = r18
			if r7 then
				r7 = (K[17] * K[17])
				r18 = fma(K[16], K[16], r7)
				r7 = fma(K[15], K[15], r18)
				r18 = rsq(r7)
				r7 = (r18 * K[16])
				r6 = (r18 * K[17])
				r9 = (r18 * K[15])
				r18 = fma(r7, (-0.0010000000474974513), r1)
				r7 = fma(r6, (-0.0010000000474974513), r26)
				r6 = fma(r9, (-0.0010000000474974513), r10)
				K[34] = r7
				K[35] = r18
				K[32] = r6
			end
			r6 = (0.0 - K[34])
			r18 = (r26 + r6)
			r26 = (0.0 - K[35])
			r6 = (r1 + r26)
			r26 = fma(r12, K[45], r14)
			K[58] = fma(r12, K[26], r2)
			K[46] = (r18 * K[39])
			r2 = (r18 * K[33])
			r14 = (r18 * K[36])
			r18 = fma(r12, K[27], r27)
			r12 = (0.0 - K[32])
			r27 = (r10 + r12)
			K[49] = (r26 + r17)
			r17 = fma(r6, K[30], K[46])
			r26 = fma(r6, K[29], r2)
			r2 = fma(r6, K[31], r14)
			K[51] = (r18 + r20)
			K[52] = (K[58] + r28)
			K[28] = fma(r27, K[45], r17)
			K[53] = fma(r27, K[26], r26)
			K[54] = fma(r27, K[27], r2)
			K[41] = (0.0 + K[28])
			K[56] = (0.0 + K[53])
			K[57] = (0.0 + K[54])
			K[25] = (0.0 - K[49])
			r2 = (0.0 - W[17][1])
			r27 = (K[51] + r2)
			r2 = (0.0 - W[17][2])
			r26 = (K[52] + r2)
			r2 = (r27 * r27)
			r27 = fma(r26, r26, r2)
			K[24] = (0.0 - K[51])
			r26 = (0.0 - W[17][3])
			r2 = (K[49] + r26)
			r26 = fma(r2, r2, r27)
			r2 = sqrt(r26)
			r26 = mn(r2, 2)
			K[22] = (r26 * 0.5)
			K[23] = (0.0 - K[52])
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
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[55] * r8)
			r8 = (K[50] * r5)
			r5 = (K[37] * r7)
			r7 = (r8 * K[8])
			r9 = (r8 * K[12])
			r10 = fma(r6, K[13], r7)
			r7 = (r8 * K[44])
			r8 = fma(r6, K[9], r9)
			r9 = fma(K[10], r5, r8)
			r8 = fma(r6, K[19], r7)
			r7 = fma(K[21], r5, r10)
			r10 = (r9 * W[12][1])
			r6 = fma(K[18], r5, r8)
			r5 = (r9 * W[14][1])
			r8 = (r9 * W[13][1])
			r9 = fma(r7, W[12][2], r10)
			r10 = fma(r7, W[14][2], r5)
			r5 = fma(r7, W[13][2], r8)
			r7 = fma(r6, W[12][3], r9)
			r9 = fma(r6, W[13][3], r5)
			r5 = (r7 + W[12][4])
			r7 = fma(r6, W[14][3], r10)
			r10 = (r9 + W[13][4])
			r9 = (r5 * r5)
			r6 = (r7 + W[14][4])
			r7 = fma(r10, r10, r9)
			r9 = fma(r6, r6, r7)
			r7 = sqrt(r9)
			r8 = (r7 > 0.0)
			r7 = (K[51] + r5)
			r11 = (K[52] + r10)
			r12 = (K[49] + r6)
			r13 = K[53]
			r14 = K[54]
			r15 = K[28]
			r16 = K[58]
			r17 = K[46]
			r18 = K[57]
			r19 = K[56]
			r20 = r12
			r21 = r7
			r22 = r11
			if r8 then
				r8 = (0.0 < D[2][4])
				if r8 then
					r13 = D[2][4]
				end
				if r8 then
					r23 = (1.0 / r13)
					r14 = r23
				end
				if r8 then
					r23 = (K[57] * r14)
					r15 = r23
				end
				r23 = r15
				if r8 then
					r15 = (K[56] * r14)
					r16 = r15
				end
				r15 = r16
				if r8 then
					r16 = (K[41] * r14)
					r17 = r16
				end
				r16 = K[41]
				r14 = r17
				if (not r8) then
					r8 = (K[5] + 1.0)
					r17 = ((-0.1202942075464391) * r8)
					r13 = exp2(r17)
					r17 = fma((-11.993054773173956), r13, 11.993054773173956)
					r13 = (0.0 - r17)
					r17 = (r8 + r13)
					r13 = (r17 * 12.500002607703752)
					r17 = (r13 * 0.0099999997764825821)
					r13 = (r17 * 0)
					r24 = (r17 * (-1))
					r25 = (r17 * 0)
					r17 = (r24 * K[38])
					r26 = (r24 * K[47])
					r27 = (r24 * K[40])
					r24 = fma(r13, K[14], r17)
					r17 = fma(r13, K[20], r26)
					r26 = fma(r13, K[48], r27)
					r27 = fma(r25, K[43], r24)
					r24 = ((-0.1202942075464391) * r8)
					r8 = exp2(r24)
					r24 = fma(r8, (-12.500002607703752), 12.500002607703752)
					r8 = fma(r25, K[42], r17)
					r17 = fma(r24, K[17], r27)
					r27 = fma(r25, K[11], r26)
					r26 = fma(r24, K[16], r8)
					r8 = (0.0 - K[34])
					r25 = (r17 + r8)
					r17 = fma(r24, K[15], r27)
					r27 = (0.0 - K[35])
					r24 = (r26 + r27)
					r26 = (r25 * K[39])
					r27 = (r25 * K[36])
					r8 = (r25 * K[33])
					r25 = (0.0 - K[32])
					r13 = (r17 + r25)
					r17 = fma(r24, K[30], r26)
					r26 = fma(r24, K[31], r27)
					r27 = fma(r24, K[29], r8)
					r8 = fma(r13, K[45], r17)
					r17 = fma(r13, K[27], r26)
					r26 = fma(r13, K[26], r27)
					r13 = (0.0 + r8)
					r8 = (0.0 + r17)
					r17 = (0.0 + r26)
					r18 = r8
					r19 = r17
					r16 = r13
					r23 = r8
					r15 = r17
					r14 = r13
				end
				r13 = (r18 * r18)
				r17 = rsq(r9)
				r9 = fma(r19, r19, r13)
				r13 = fma(r16, r16, r9)
				r9 = (r5 * r17)
				r5 = sqrt(r13)
				r8 = (r10 * r17)
				r10 = (r6 * r17)
				r17 = (r5 > 0.0)
				if r17 then
					r17 = (r23 * 0.10000000149011612)
					r23 = rsq(r13)
					r13 = (r23 * r18)
					r18 = (r23 * r19)
					r19 = (r9 * r13)
					r13 = (r23 * r16)
					r16 = fma(r8, r18, r19)
					r18 = (r15 * 0.10000000149011612)
					r15 = fma(r10, r13, r16)
					r13 = (r14 * 0.10000000149011612)
					r14 = fma(r15, r17, r7)
					r7 = fma(r15, r18, r11)
					r11 = fma(r15, r13, r12)
					r20 = r11
					r21 = r14
					r22 = r7
				end
			end
			r7 = (K[25] + r20)
			r20 = (K[24] + r21)
			r21 = (K[23] + r22)
			r22 = fma(K[22], r20, K[51])
			r20 = fma(K[22], r21, K[52])
			r21 = fma(K[22], r7, K[49])
			r7 = (r22 * W[10][1])
			r14 = (r22 * W[11][1])
			r11 = (r22 * W[9][1])
			r12 = (r22 * W[8][1])
			r22 = fma(r20, W[10][2], r7)
			r7 = fma(r20, W[9][2], r11)
			r11 = fma(r20, W[11][2], r14)
			r14 = fma(r20, W[8][2], r12)
			r20 = fma(r21, W[11][3], r11)
			r11 = fma(r21, W[10][3], r22)
			r22 = fma(r21, W[9][3], r7)
			r7 = fma(r21, W[8][3], r14)
			r14 = (r20 + W[11][4])
			r20 = (r11 + W[10][4])
			r11 = (r22 + W[9][4])
			r22 = (r7 + W[8][4])
			r2 = r22
			r4 = r11
			r1 = r20
			r3 = r14
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

