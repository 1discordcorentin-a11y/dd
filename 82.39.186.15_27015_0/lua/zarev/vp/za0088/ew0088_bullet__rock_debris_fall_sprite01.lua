-- oink.industries
-- lua source: lua/zarev/vp/za0088/ew0088_bullet__rock_debris_fall_sprite01.lua
local H = ...
local abs = H.abs
local band = H.band
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local imul = H.imul
local mn = H.mn
local mx = H.mx
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local tobit = H.tobit
local toint = H.toint
local touint = H.touint
local trunc = H.trunc
local u32 = H.u32
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26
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
			K[51] = A.EmtMat0Attr[2]
			K[35] = A.EmtMat0Attr[3]
			K[19] = A.EmtMat1Attr[1]
			K[33] = A.EmtMat1Attr[2]
			K[32] = A.EmtMat1Attr[3]
			K[12] = A.EmtMat2Attr[1]
			K[18] = A.EmtMat2Attr[2]
			K[30] = A.EmtMat2Attr[3]
			r2 = A.ScaleAttr[1]
			r1 = (K[36] * K[36])
			r4 = (K[51] * K[51])
			r5 = (K[35] * K[35])
			r6 = fma(K[19], K[19], r1)
			r1 = fma(K[33], K[33], r4)
			r4 = A.RandomAttr[1]
			r7 = fma(K[32], K[32], r5)
			r5 = fma(K[12], K[12], r6)
			r6 = fma(K[18], K[18], r1)
			r1 = sqrt(r5)
			r8 = fma(K[30], K[30], r7)
			K[45] = sqrt(r6)
			r7 = sqrt(r8)
			r9 = (r1 > 0.0)
			r10 = (K[45] > 0.0)
			r11 = r6
			r12 = r1
			r1 = r8
			if r9 then
				r13 = rsq(r5)
				r5 = r13
			else
				r5 = 0
			end
			r13 = r5
			if (not r9) then
				r13 = 0
			end
			K[58] = r13
			if r10 then
				r5 = rsq(r6)
				r11 = r5
			end
			r5 = (r7 > 0.0)
			if (not r9) then
				r12 = 0
			end
			K[57] = r12
			r12 = mn(0.0, r4)
			if r5 then
				r7 = rsq(r8)
				r1 = r7
			end
			r7 = (r12 + (-0.0))
			r12 = clamp(r7, 0.0, 1.0)
			if r9 then
				r7 = (r13 * K[36])
				K[57] = r7
			end
			if r9 then
				r7 = (r13 * K[19])
				K[8] = r7
			else
				K[8] = 0
			end
			r7 = (r12 + r2)
			if r9 then
				r9 = (r13 * K[12])
				K[58] = r9
			end
			if r10 then
				r9 = (r11 * K[51])
				r13 = r9
			else
				r13 = 0
			end
			K[10] = r13
			if r10 then
				r13 = (r11 * K[33])
				K[17] = r13
			else
				K[17] = 0
			end
			if r10 then
				r13 = (r11 * K[18])
				K[34] = r13
			else
				K[34] = 0
			end
			if r5 then
				r13 = (r1 * K[35])
				r11 = r13
			else
				r11 = 0
			end
			K[16] = r11
			if r5 then
				r11 = (r1 * K[32])
				r13 = r11
			else
				r13 = 0
			end
			K[55] = r13
			if r5 then
				r13 = (r1 * K[30])
				r1 = r13
			else
				r1 = 0
			end
			K[13] = r1
			if (not r10) then
				K[10] = 0
			end
			if (not r5) then
				K[13] = 0
			end
			if (not r5) then
				K[55] = 0
			end
			if (not r5) then
				K[16] = 0
			end
			r5 = (1.0 / r3)
			r3 = (K[5] * r5)
			r5 = A.RandomAttr[2]
			r10 = A.RandomAttr[3]
			r1 = (r4 * 2.0)
			r13 = floor(r1)
			r1 = (r13 > 0.0)
			r11 = (r1 and 1.0 or 0.0)
			r1 = (r13 < 0.0)
			r13 = (r1 and 1.0 or 0.0)
			r1 = (r5 * 2.0)
			r9 = floor(r1)
			r1 = (r3 + (-0.51999998092651367))
			r12 = (r3 + 0)
			r2 = (r3 >= 0)
			r8 = (r2 and 1.0 or 0.0)
			r2 = (r3 >= 0.51999998092651367)
			r6 = (r2 and 1.0 or 0.0)
			r2 = fma(r12, 0.69230774521122507, 0.5899999737739563)
			r14 = fma(r12, 0.69230774521122507, 0.5899999737739563)
			r12 = fma((-1.4516128536069557), r1, 0.94999998807907104)
			r15 = fma((-1.4516128536069557), r1, 0.94999998807907104)
			r1 = (0.0 - r13)
			r13 = (r11 + r1)
			r11 = (r9 > 0.0)
			r1 = (r11 and 1.0 or 0.0)
			r11 = fma(r8, (-0.5899999737739563), 0.5899999737739563)
			r16 = (r9 < 0.0)
			r9 = (r16 and 1.0 or 0.0)
			r16 = fma(r8, (-0.5899999737739563), 0.5899999737739563)
			r17 = (0.0 - r6)
			r18 = fma(r8, r17, r8)
			r8 = (r10 * 2.0)
			r17 = floor(r8)
			r8 = (r4 + r10)
			r19 = (r3 + (-0.82999998331069946))
			r20 = fma(r2, r18, r11)
			r2 = fma(r14, r18, r16)
			r16 = (r4 + r5)
			r14 = (K[5] * (-0.014499555797527194))
			r18 = (r5 + r10)
			r11 = fma((-2.94117618184604), r19, 0.5)
			r21 = fma((-2.94117618184604), r19, 0.5)
			r19 = fma(r8, 0.5, (-0.5))
			r8 = fma(r16, 0.5, (-0.5))
			r16 = (r17 > 0.0)
			r22 = (r16 and 1.0 or 0.0)
			r16 = exp2(r14)
			r14 = (r17 < 0.0)
			r17 = (r14 and 1.0 or 0.0)
			r14 = (0.0 - r9)
			r9 = (r1 + r14)
			r14 = fma(r18, 0.5, (-0.5))
			r18 = (r8 * 0)
			r8 = A.InitRotateAttr[1]
			r1 = A.InitRotateAttr[2]
			r23 = A.InitRotateAttr[3]
			r24 = (r3 >= 0.82999998331069946)
			r25 = (r24 and 1.0 or 0.0)
			r24 = (r19 * 0)
			r19 = (0.0 - r17)
			r17 = (r22 + r19)
			r19 = (r14 * 0)
			r14 = (r3 >= 1)
			r3 = (r14 and 1.0 or 0.0)
			r14 = (0.0 - r25)
			r22 = fma(r6, r14, r6)
			r6 = fma(r16, (-100.00009536752259), 100.00009536752259)
			r16 = (r9 * 1)
			r9 = A.ScaleAttr[2]
			r14 = fma(r19, 2.0, 0)
			r19 = (0.0 - r3)
			r26 = fma(r25, r19, r25)
			r25 = fma(r15, r22, r20)
			r15 = fma(r12, r22, r2)
			K[11] = A.LocalVecAttr[1]
			K[47] = A.LocalVecAttr[2]
			K[48] = A.LocalVecAttr[3]
			r12 = (K[5] + D[2][4])
			r2 = fma(r18, 2.0, 0)
			r18 = (r17 * 1)
			r17 = (r13 * 1)
			r13 = fma(r24, 2.0, 0.087266460061073303)
			r24 = fma(r11, r26, r25)
			r11 = fma(r21, r26, r15)
			r21 = (r14 * r18)
			r26 = (r2 * r16)
			r15 = (r13 * r17)
			r25 = (r18 * r1)
			r18 = (r16 * r8)
			r16 = fma(r21, (-2.0), r14)
			r14 = fma(r15, (-2.0), r13)
			r15 = fma(r25, (-2.0), r1)
			r1 = fma(r26, (-2.0), r2)
			r2 = fma(r18, (-2.0), r8)
			r8 = (r17 * r23)
			r17 = (r12 * (-0.1202942075464391))
			r18 = exp2(r17)
			r17 = fma((-11.993054773173956), r18, 11.993054773173956)
			r18 = (0.0 - r17)
			r17 = (r12 + r18)
			r18 = (r17 * 12.500002607703752)
			r17 = (r18 * 0.0099999997764825821)
			r18 = (r17 * 0)
			r26 = (r17 * (-1))
			r25 = (r17 * 0)
			r17 = (r26 * K[17])
			r13 = (r26 * K[55])
			r21 = (r26 * K[8])
			r26 = fma(r8, (-2.0), r23)
			r8 = fma(r3, 0, r24)
			r24 = fma(r3, 0, r11)
			r11 = fma(r18, K[10], r17)
			r17 = fma(r18, K[16], r13)
			r13 = fma(r18, K[57], r21)
			r18 = (r4 + (-0.5))
			r4 = (r10 + (-0.5))
			r21 = (r5 + (-0.5))
			r3 = (r12 * (-0.1202942075464391))
			r12 = exp2(r3)
			r3 = fma(r12, (-12.500002607703752), 12.500002607703752)
			r12 = fma(r18, 0, r2)
			r2 = A.ScaleAttr[4]
			r18 = fma(r4, 6.2831854820251465, r26)
			r26 = fma(r21, 0, r15)
			r21 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r4 = A.LocalPosAttr[3]
			r23 = fma(r25, K[34], r11)
			r11 = fma(r1, r6, r12)
			r1 = fma(r14, r6, r18)
			r14 = fma(r25, K[58], r13)
			r13 = fma(r25, K[13], r17)
			r25 = fma(r16, r6, r26)
			r16 = (r7 * r8)
			r8 = (r24 * r9)
			r9 = fma(r3, K[47], r23)
			r23 = fma(r3, K[11], r14)
			r14 = sin(r11)
			r24 = fma(r3, K[48], r13)
			r3 = cos(r1)
			r13 = cos(r11)
			r11 = sin(r1)
			K[31] = (r16 * D[3][2])
			r16 = sin(r25)
			r1 = cos(r25)
			K[25] = (r8 * D[3][3])
			r8 = fma(r23, r2, r21)
			r21 = fma(r9, r2, r15)
			r15 = fma(r24, r2, r4)
			K[37] = (r14 * r3)
			r2 = (r13 * r16)
			r4 = (r14 * r16)
			r16 = (r14 * r1)
			r14 = (r13 * r1)
			K[9] = (r3 * r13)
			K[53] = (r3 * r1)
			K[54] = (0.0 - r11)
			r3 = (0.0 - r2)
			K[15] = fma(r11, r16, r3)
			K[14] = fma(r11, r14, r4)
			r4 = (K[5] * (-0.1202942075464391))
			r14 = exp2(r4)
			r4 = fma((-11.993054773173956), r14, 11.993054773173956)
			r14 = (0.0 - r4)
			r4 = (K[5] + r14)
			r14 = (r4 * 12.500002607703752)
			r4 = (r14 * 0.0099999997764825821)
			r14 = (r4 * 0)
			r11 = (r4 * (-1))
			r16 = (r4 * 0)
			r4 = (r11 * K[17])
			r3 = (r11 * K[55])
			r2 = (r11 * K[8])
			r11 = A.EmtMat2Attr[4]
			r1 = A.EmtMat1Attr[4]
			r13 = fma(r14, K[10], r4)
			K[44] = A.EmtMat0Attr[4]
			r4 = fma(r14, K[16], r3)
			r3 = fma(r14, K[57], r2)
			r2 = fma(r16, K[34], r13)
			r13 = fma(r16, K[58], r3)
			r3 = fma(r16, K[13], r4)
			r16 = (r8 * K[12])
			r4 = (r8 * K[19])
			r14 = (r8 * K[36])
			r8 = (K[5] < 0.0010000000474974513)
			r25 = fma(r21, K[18], r16)
			r16 = fma(r21, K[33], r4)
			r4 = fma(r21, K[51], r14)
			r21 = (K[5] * (-0.1202942075464391))
			r14 = exp2(r21)
			r21 = fma(r14, (-12.500002607703752), 12.500002607703752)
			r14 = fma(r21, K[11], r13)
			r13 = fma(r21, K[47], r2)
			r2 = fma(r21, K[48], r3)
			K[28] = r14
			K[29] = r13
			K[39] = r2
			if r8 then
				r8 = (K[11] * K[11])
				r2 = fma(K[47], K[47], r8)
				r8 = fma(K[48], K[48], r2)
				r2 = rsq(r8)
				r8 = (r2 * K[47])
				r13 = (r2 * K[11])
				r14 = (r2 * K[48])
				r2 = fma(r8, (-0.0010000000474974513), r9)
				r8 = fma(r13, (-0.0010000000474974513), r23)
				r13 = fma(r14, (-0.0010000000474974513), r24)
				K[28] = r8
				K[29] = r2
				K[39] = r13
			end
			r13 = fma(r15, K[30], r25)
			r25 = (0.0 - K[28])
			r2 = (r23 + r25)
			r23 = (0.0 - K[29])
			K[38] = (r9 + r23)
			r9 = fma(r15, K[32], r16)
			r16 = fma(r15, K[35], r4)
			K[40] = (r13 + r11)
			r13 = (0.0 - K[39])
			r11 = (r24 + r13)
			r13 = (r2 * K[12])
			r24 = (r2 * K[19])
			r4 = (r2 * K[36])
			K[43] = (r16 + K[44])
			K[42] = (r9 + r1)
			r9 = fma(K[38], K[18], r13)
			r13 = fma(K[38], K[33], r24)
			r24 = fma(K[38], K[51], r4)
			K[46] = fma(r11, K[30], r9)
			K[56] = fma(r11, K[32], r13)
			r13 = fma(r11, K[35], r24)
			K[52] = (0.0 + K[46])
			K[49] = (0.0 + K[56])
			K[50] = (0.0 + r13)
			r13 = (K[5] * 0.5)
			r11 = trunc(r13)
			r13 = toint(r11)
			r11 = u32(r13)
			r24 = (i2f(1038323255) * r11)
			r11 = trunc(r24)
			r24 = mx(r11, 0.0)
			r11 = touint(r24)
			r24 = imul(9, tobit(r11))
			r9 = tobit(0 - r24)
			r24 = tobit(r13 + r9)
			r9 = u32(r24)
			r24 = (i2f(1038323255) * r9)
			r9 = trunc(r24)
			r24 = mx(r9, 0.0)
			r9 = touint(r24)
			r24 = tobit(tobit(r11) + tobit(r9))
			r11 = imul(9, r24)
			r9 = tobit(0 - r11)
			r11 = tobit(r13 + r9)
			r9 = (u32(r11) >= u32(9))
			r11 = tobit(0 - r24)
			r24 = tobit(r11 + ((r9 and tobit(-1) or 0)))
			r9 = (r13 >= 9)
			r11 = imul(9, r24)
			r24 = abs(((r9 and tobit(-1) or 0)))
			r9 = tobit(r13 + r11)
			r13 = tobit(0 - r24)
			r11 = tobit(r13 + 1)
			r13 = (true and r9 or tobit(-1))
			r9 = imul(r11, r13)
			r13 = band(r24, 65535)
			r24 = imul(r13, 8)
			r13 = tobit(r24 + r9)
			r24 = (r5 > 0.5)
			r5 = (0.0 - W[17][1])
			r9 = (K[43] + r5)
			r5 = (0.0 - W[17][2])
			r11 = (K[42] + r5)
			r5 = (r9 * r9)
			r9 = fma(r11, r11, r5)
			r11 = (not r24)
			r24 = (true or r11)
			K[27] = (((r24 and tobit(-1) or 0)) ~= 0)
			r24 = (0.0 - W[17][3])
			r11 = (K[40] + r24)
			r24 = fma(r11, r11, r9)
			r11 = sqrt(r24)
			r24 = fma(r10, 6.2831854820251465, 6.2831854820251465)
			K[41] = i2f(r13)
			r13 = fma(K[5], 0, r24)
			r24 = (0.0 - r13)
			K[26] = sin(r24)
			r24 = mn(r11, 2)
			K[24] = (r11 > 2)
			K[22] = (r24 * 0.5)
			if K[24] then
				r24 = mx(r11, 16)
				K[41] = r24
			end
			K[23] = (0.0 - K[43])
			K[21] = (0.0 - K[42])
			K[20] = (0.0 - K[40])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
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
			r6 = r5
			r7 = K[45]
			r8 = band(f2i(r5), 1)
			r9 = (r8 ~= 0)
			r8 = band(f2i(r5), 2)
			r5 = (r8 ~= 0)
			if r9 then
				r6 = 0.5
			end
			r8 = r6
			if r5 then
				r7 = 0.5
			end
			r6 = r7
			if (not r9) then
				r8 = (-0.5)
			end
			if (not r5) then
				r6 = (-0.5)
			end
			r5 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0, r6)
			r9 = (K[31] * r5)
			r5 = (K[25] * r8)
			r8 = (r5 * K[54])
			r7 = (r5 * K[9])
			r10 = (r5 * K[37])
			r5 = fma(r9, K[53], r8)
			r8 = fma(r9, K[14], r7)
			r7 = (0.0 + r5)
			r5 = fma(r9, K[15], r10)
			r9 = (0.0 + r8)
			r8 = (r7 * W[12][1])
			r10 = (r7 * W[14][1])
			r11 = (0.0 + r5)
			r5 = (r7 * W[13][1])
			r7 = fma(r9, W[12][2], r8)
			r8 = fma(r9, W[14][2], r10)
			r10 = fma(r9, W[13][2], r5)
			r9 = fma(r11, W[12][3], r7)
			r7 = fma(r11, W[13][3], r10)
			r10 = (r9 + W[12][4])
			r9 = fma(r11, W[14][3], r8)
			r11 = (r7 + W[13][4])
			r7 = (r10 * r10)
			r8 = K[44]
			r5 = (r9 + W[14][4])
			r9 = fma(r11, r11, r7)
			r7 = fma(r5, r5, r9)
			r9 = sqrt(r7)
			r12 = (r9 > 0.0)
			r9 = (K[42] + r11)
			r13 = (K[40] + r5)
			r14 = (K[43] + r10)
			r15 = K[56]
			r16 = K[46]
			r17 = K[38]
			r18 = K[50]
			r19 = K[49]
			r20 = r14
			r21 = r9
			r22 = r13
			if r12 then
				r12 = (0.0 < D[2][4])
				r23 = K[52]
				if r12 then
					r15 = D[2][4]
				end
				if r12 then
					r24 = (1.0 / r15)
					r16 = r24
				end
				r24 = r16
				if r12 then
					r15 = (K[50] * r16)
					r8 = r15
				end
				r15 = r8
				if r12 then
					r8 = (K[49] * r16)
					r17 = r8
				end
				r8 = r17
				if r12 then
					r17 = (K[52] * r16)
					r24 = r17
				end
				r17 = r24
				if (not r12) then
					r12 = (K[5] + 1.0)
					r24 = ((-0.1202942075464391) * r12)
					r16 = exp2(r24)
					r24 = fma((-11.993054773173956), r16, 11.993054773173956)
					r16 = (0.0 - r24)
					r24 = (r12 + r16)
					r16 = (r24 * 12.500002607703752)
					r24 = (r16 * 0.0099999997764825821)
					r16 = (r24 * 0)
					r25 = (r24 * (-1))
					r26 = (r24 * 0)
					r24 = (r25 * K[8])
					r27 = (r25 * K[17])
					r28 = (r25 * K[55])
					r25 = fma(r16, K[57], r24)
					r24 = fma(r16, K[10], r27)
					r27 = fma(r16, K[16], r28)
					r16 = fma(r26, K[58], r25)
					r25 = ((-0.1202942075464391) * r12)
					r12 = exp2(r25)
					r25 = fma(r12, (-12.500002607703752), 12.500002607703752)
					r12 = fma(r26, K[34], r24)
					r24 = fma(r25, K[11], r16)
					r16 = fma(r26, K[13], r27)
					r27 = fma(r25, K[47], r12)
					r12 = (0.0 - K[28])
					r26 = (r24 + r12)
					r24 = fma(r25, K[48], r16)
					r25 = (0.0 - K[29])
					r16 = (r27 + r25)
					r25 = (r26 * K[12])
					r27 = (r26 * K[36])
					r12 = (r26 * K[19])
					r26 = (0.0 - K[39])
					r28 = (r24 + r26)
					r24 = fma(r16, K[18], r25)
					r25 = fma(r16, K[51], r27)
					r27 = fma(r16, K[33], r12)
					r16 = fma(r28, K[30], r24)
					r24 = fma(r28, K[35], r25)
					r25 = fma(r28, K[32], r27)
					r28 = (0.0 + r16)
					r16 = (0.0 + r24)
					r24 = (0.0 + r25)
					r18 = r16
					r19 = r24
					r23 = r28
					r8 = r24
					r15 = r16
					r17 = r28
				end
				r28 = (r18 * r18)
				r16 = rsq(r7)
				r7 = fma(r19, r19, r28)
				r28 = fma(r23, r23, r7)
				r7 = (r10 * r16)
				r10 = sqrt(r28)
				r24 = (r11 * r16)
				r11 = (r5 * r16)
				r16 = (r10 > 0.0)
				if r16 then
					r16 = (r8 * 0.10000000149011612)
					r8 = rsq(r28)
					r28 = (r8 * r18)
					r18 = (r8 * r19)
					r19 = (r7 * r28)
					r7 = (r8 * r23)
					r23 = fma(r24, r18, r19)
					r18 = (r15 * 0.10000000149011612)
					r15 = fma(r11, r7, r23)
					r11 = (r17 * 0.10000000149011612)
					r17 = fma(r15, r18, r14)
					r14 = fma(r15, r16, r9)
					r9 = fma(r15, r11, r13)
					r20 = r17
					r21 = r14
					r22 = r9
				end
			end
			r9 = r6
			if (not K[27]) then
				r14 = (0.0 - r6)
				r6 = (r14 + (-0.0))
				r9 = r6
			end
			r6 = (K[26] * r9)
			r9 = r6
			r6 = K[41]
			if K[24] then
				r9 = 16
			end
			r14 = r9
			if K[24] then
				r17 = (1.0 / r9)
				r14 = r17
			end
			r17 = (K[23] + r20)
			if K[24] then
				r20 = (K[41] * r14)
				r6 = r20
			end
			r20 = fma(K[22], r17, K[43])
			r14 = r20
			r20 = (K[21] + r21)
			if K[24] then
				r21 = fma(r17, r6, K[43])
				r14 = r21
			end
			r21 = fma(K[22], r20, K[42])
			r17 = r21
			if K[24] then
				r21 = fma(r20, r6, K[42])
				r17 = r21
			end
			r21 = (K[20] + r22)
			r22 = fma(K[22], r21, K[40])
			r20 = r22
			if K[24] then
				r22 = fma(r21, r6, K[40])
				r20 = r22
			end
			r22 = (r14 * W[9][1])
			r6 = (r14 * W[8][1])
			r21 = (r14 * W[10][1])
			r9 = (r14 * W[11][1])
			r14 = fma(r17, W[11][2], r9)
			r9 = fma(r17, W[10][2], r21)
			r21 = fma(r17, W[9][2], r22)
			r22 = fma(r17, W[8][2], r6)
			r6 = fma(r20, W[11][3], r14)
			r14 = fma(r20, W[10][3], r9)
			r9 = fma(r20, W[9][3], r21)
			r21 = fma(r20, W[8][3], r22)
			r20 = (r9 + W[9][4])
			r9 = (r21 + W[8][4])
			r21 = (r6 + W[11][4])
			r6 = (r14 + W[10][4])
			r2 = r9
			r4 = r20
			r1 = r6
			r3 = r21
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

