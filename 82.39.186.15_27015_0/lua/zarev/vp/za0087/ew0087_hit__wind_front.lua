-- oink.industries
-- lua source: lua/zarev/vp/za0087/ew0087_hit__wind_front.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = A.RandomAttr[1]
			r7 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r4)
			r8 = sqrt(r5)
			r9 = sqrt(r7)
			r10 = (r2 > 0.0)
			r2 = A.ScaleAttr[1]
			r11 = (r8 > 0.0)
			r8 = (r9 > 0.0)
			r9 = mn(0.0, r6)
			r12 = D[10][3]
			if r10 then
				r13 = rsq(r4)
				r4 = r13
			else
				r4 = 0
			end
			r13 = r4
			if (not r10) then
				r13 = 0
			end
			K[21] = r13
			if r11 then
				r4 = rsq(r5)
				r5 = r4
			else
				r5 = 0
			end
			r4 = r5
			if r8 then
				r5 = rsq(r7)
				r12 = r5
			end
			r5 = r12
			r12 = (r9 + (-0.0))
			r9 = clamp(r12, 0.0, 1.0)
			if (not r11) then
				r4 = 0
			end
			K[10] = r4
			if (not r8) then
				r5 = 0
			end
			K[27] = r5
			r12 = (r9 + r2)
			if r10 then
				r2 = (r13 * D[8][1])
				K[31] = r2
			else
				K[31] = 0
			end
			if r10 then
				r2 = (r13 * D[9][1])
				K[8] = r2
			else
				K[8] = 0
			end
			if r11 then
				r2 = (r4 * D[8][2])
				K[25] = r2
			else
				K[25] = 0
			end
			if r11 then
				r2 = (r4 * D[9][2])
				K[7] = r2
			else
				K[7] = 0
			end
			if r8 then
				r2 = (r5 * D[8][3])
				r9 = r2
			else
				r9 = 0
			end
			K[22] = r9
			if r8 then
				r9 = (r5 * D[9][3])
				K[26] = r9
			else
				K[26] = 0
			end
			if r10 then
				r10 = (r13 * D[10][1])
				K[21] = r10
			end
			if r11 then
				r11 = (r4 * D[10][2])
				K[10] = r11
			end
			if r8 then
				r11 = (r5 * D[10][3])
				K[27] = r11
			end
			if (not r8) then
				K[22] = 0
			end
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r6 * 2.0)
			r4 = floor(r5)
			r5 = (r6 + r8)
			r10 = A.ScaleAttr[3]
			r13 = (r8 + r11)
			r9 = (r6 + r11)
			r2 = fma(r5, 0.5, (-0.5))
			r5 = fma(r13, 0.5, (-0.5))
			r13 = fma(r9, 0.5, (-0.5))
			r9 = A.ScaleAttr[2]
			r7 = (r3 + (-0.75))
			r14 = (r11 * 2.0)
			r15 = floor(r14)
			r14 = (r3 >= 0)
			r16 = (r14 and 1.0 or 0.0)
			r14 = (r5 * 0)
			r5 = (r13 * 0)
			r13 = (r8 * 2.0)
			r17 = fma(r16, (-1.0399999618530273), 1.0399999618530273)
			r18 = floor(r13)
			r13 = (r4 < 0.0)
			r19 = (r13 and 1.0 or 0.0)
			r13 = (r4 > 0.0)
			r4 = (r13 and 1.0 or 0.0)
			r13 = (r3 + 0)
			r20 = fma(2.1599998474121094, r7, 2.4800000190734863)
			r21 = (r18 < 0.0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = (r18 > 0.0)
			r18 = (r21 and 1.0 or 0.0)
			r21 = (0.0 - r19)
			r19 = (r21 + r4)
			r21 = fma(r13, 1.9200000762939453, 1.0399999618530273)
			r4 = fma(r13, 1.9200000762939453, 1.0399999618530273)
			r23 = fma(2.1599998474121094, r7, 2.4800000190734863)
			r24 = fma(2.1999998092651367, r7, 2.4800000190734863)
			r7 = (0.0 - r22)
			r22 = (r7 + r18)
			r7 = (r3 >= 0.75)
			r18 = (r7 and 1.0 or 0.0)
			r7 = (r15 < 0.0)
			r25 = (r7 and 1.0 or 0.0)
			r7 = fma(r13, 1.9200000762939453, 1.0399999618530273)
			r13 = (r15 > 0.0)
			r15 = (r13 and 1.0 or 0.0)
			r13 = fma(r16, (-1.0399999618530273), 1.0399999618530273)
			r26 = fma(r16, (-1.0399999618530273), 1.0399999618530273)
			r27 = (0.0 - r18)
			r28 = fma(r16, r27, r16)
			r16 = (r3 >= 1)
			r3 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r25)
			r25 = (r16 + r15)
			r15 = fma(r4, r28, r13)
			r4 = (r2 * 0)
			r2 = fma(r14, 2.0, 0)
			r14 = fma(r21, r28, r17)
			r21 = A.InitRotateAttr[1]
			r17 = A.InitRotateAttr[2]
			r13 = A.InitRotateAttr[3]
			r16 = (0.0 - r3)
			r27 = fma(r18, r16, r18)
			r18 = fma(r7, r28, r26)
			r26 = (r22 * 0)
			r22 = fma(r4, 2.0, 0)
			r4 = (r25 * 0)
			r25 = A.ScaleAttr[4]
			r28 = fma(r20, r27, r14)
			r14 = fma(r24, r27, r15)
			r15 = fma(r23, r27, r18)
			r23 = (r22 * r26)
			r18 = (r19 * 0)
			r19 = fma(r3, 3.0199999809265137, r28)
			r28 = fma(r3, 3.0299999713897705, r14)
			r14 = fma(r3, 3.0199999809265137, r15)
			r3 = A.LocalVecAttr[1]
			r15 = A.LocalVecAttr[2]
			r27 = A.LocalVecAttr[3]
			r24 = fma(r23, (-2.0), r22)
			r23 = A.LocalPosAttr[1]
			r22 = A.LocalPosAttr[2]
			r20 = A.LocalPosAttr[3]
			r7 = (r1 + D[2][4])
			r16 = fma(r5, 2.0, 0)
			r5 = (r2 * r4)
			r29 = (r4 * r17)
			r4 = (r26 * r21)
			r26 = (r12 * r19)
			r12 = (r7 * r7)
			r19 = (r16 * r18)
			r30 = (r18 * r13)
			r18 = (r28 * r9)
			r9 = fma(r4, (-2.0), r21)
			r21 = (r14 * r10)
			r10 = (r12 * 0)
			r12 = fma(r5, (-2.0), r2)
			r2 = fma(r30, (-2.0), r13)
			r30 = fma(r19, (-2.0), r16)
			r19 = fma(r29, (-2.0), r17)
			r17 = (r6 + (-0.5))
			r6 = (r11 + (-0.5))
			r11 = (r8 + (-0.5))
			r8 = (r10 * 0.5)
			r29 = (r8 * (-1))
			r8 = (r10 * 0.5)
			r16 = (r8 * 0)
			r8 = (r10 * 0.5)
			r10 = (r8 * 0)
			r8 = fma(r11, 0, r19)
			r11 = fma(r17, 0, r9)
			r9 = fma(r6, 0, r2)
			r6 = fma(r7, r3, r10)
			r10 = fma(r7, r15, r29)
			r29 = fma(r7, r27, r16)
			r16 = fma(r12, r1, r8)
			r12 = fma(r24, r1, r11)
			r11 = fma(r30, r1, r9)
			K[14] = (r18 * D[3][3])
			K[32] = (r26 * D[3][2])
			r26 = fma(r6, r25, r23)
			r23 = fma(r10, r25, r22)
			r22 = fma(r29, r25, r20)
			r20 = cos(r16)
			K[19] = (r21 * D[3][4])
			r21 = sin(r12)
			r29 = cos(r12)
			r12 = (r26 * D[6][1])
			K[16] = sin(r16)
			r16 = (r26 * D[4][1])
			r25 = sin(r11)
			r10 = cos(r11)
			r11 = (r26 * D[5][1])
			r26 = fma(r23, D[6][2], r12)
			r12 = fma(r23, D[4][2], r16)
			r16 = fma(r23, D[5][2], r11)
			K[30] = (r20 * r29)
			r11 = fma(r22, D[6][3], r26)
			r26 = (r25 * r29)
			r23 = (r21 * r10)
			r6 = (r21 * r25)
			K[11] = (r20 * r25)
			r25 = (r10 * r29)
			K[12] = (r20 * r10)
			K[13] = (r20 * r21)
			r20 = (0.0 - r26)
			K[9] = fma(K[16], r23, r20)
			r20 = fma(r22, D[4][3], r12)
			r12 = fma(r22, D[5][3], r16)
			K[17] = fma(K[16], r6, r25)
			K[18] = fma(K[16], r25, r6)
			r6 = (0.0 - r23)
			K[15] = fma(K[16], r26, r6)
			K[28] = (r20 + D[4][4])
			K[29] = (r12 + D[5][4])
			r12 = (K[28] * W[11][1])
			r20 = (K[28] * W[10][1])
			K[24] = (r11 + D[6][4])
			r11 = fma(K[29], W[11][2], r12)
			r12 = fma(K[29], W[10][2], r20)
			r20 = fma(K[24], W[11][3], r11)
			r11 = fma(K[24], W[10][3], r12)
			r12 = (r20 + W[11][4])
			r20 = (r11 + W[10][4])
			r11 = fma(0.0, r20, r12)
			r26 = (1.0 / r11)
			r11 = fma(0.0, r12, r20)
			r20 = (r11 * r26)
			r11 = (0.0 - W[18][2])
			r26 = fma(r20, W[18][4], r11)
			r20 = (1.0 / r26)
			r26 = (0.0 - W[18][3])
			r11 = fma(r20, r26, (-3))
			r26 = (r11 * 0.5)
			r11 = clamp(r26, 0.0, 1.0)
			K[20] = (r11 <= 0.0)
			if (not K[20]) then
			else
				K[23] = (W[18][2] * 5.0)
			end
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[32] * r8)
			r8 = (K[19] * r7)
			r7 = (K[14] * r5)
			r5 = (r7 * K[9])
			r9 = (0.0 * r7)
			r10 = (r7 * K[13])
			r11 = (K[17] * r7)
			r7 = fma(r6, K[12], r5)
			r5 = (0.0 - r6)
			r12 = fma(K[16], r5, r10)
			r5 = fma(0.0, r6, r9)
			r9 = fma(K[11], r6, r11)
			r11 = fma(K[18], r8, r7)
			r7 = fma(K[30], r8, r12)
			r12 = fma(0.0, r8, r5)
			r5 = fma(K[15], r8, r9)
			r9 = (0.0 + r11)
			r11 = (0.0 + r5)
			r5 = (r9 * K[31])
			r8 = (r9 * K[8])
			r6 = (0.0 + r7)
			r7 = fma(r11, K[25], r5)
			r5 = (r9 * K[21])
			r9 = (r12 + 1.0)
			r12 = fma(r11, K[7], r8)
			r8 = fma(r6, K[22], r7)
			r7 = fma(r11, K[10], r5)
			r11 = fma(r6, K[26], r12)
			r12 = fma(K[28], r9, r8)
			r8 = fma(r6, K[27], r7)
			r7 = fma(K[29], r9, r11)
			r11 = (r12 * W[9][1])
			r6 = fma(K[24], r9, r8)
			r8 = (r12 * W[8][1])
			r9 = (r12 * W[10][1])
			r5 = fma(r7, W[9][2], r11)
			r11 = fma(r7, W[8][2], r8)
			r8 = (r12 * W[11][1])
			r12 = fma(r6, W[9][3], r5)
			r5 = fma(r7, W[10][2], r9)
			r9 = fma(r6, W[8][3], r11)
			r11 = fma(r7, W[11][2], r8)
			r8 = (r12 + W[9][4])
			r12 = fma(r6, W[10][3], r5)
			r5 = (r9 + W[8][4])
			r9 = fma(r6, W[11][3], r11)
			r6 = (r12 + W[10][4])
			r12 = (r9 + W[11][4])
			r2 = r5
			r4 = r8
			r1 = r6
			r3 = r12
			if (not K[20]) then
			else
				r1 = K[23]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

