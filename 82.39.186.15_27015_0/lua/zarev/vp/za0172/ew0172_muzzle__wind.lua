-- oink.industries
-- lua source: lua/zarev/vp/za0172/ew0172_muzzle__wind.lua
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
			K[25] = r13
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
			K[33] = r4
			if (not r8) then
				r5 = 0
			end
			K[17] = r5
			r12 = (r9 + r2)
			if r10 then
				r2 = (r13 * D[8][1])
				K[35] = r2
			else
				K[35] = 0
			end
			if r10 then
				r2 = (r13 * D[9][1])
				K[8] = r2
			else
				K[8] = 0
			end
			if r11 then
				r2 = (r4 * D[8][2])
				K[29] = r2
			else
				K[29] = 0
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
			K[26] = r9
			if r8 then
				r9 = (r5 * D[9][3])
				K[32] = r9
			else
				K[32] = 0
			end
			if r10 then
				r10 = (r13 * D[10][1])
				K[25] = r10
			end
			if r11 then
				r11 = (r4 * D[10][2])
				K[33] = r11
			end
			if r8 then
				r11 = (r5 * D[10][3])
				K[17] = r11
			end
			if (not r8) then
				K[26] = 0
			end
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r6 * 2.0)
			r4 = floor(r5)
			r5 = (r6 + r8)
			r10 = (r8 + r11)
			r13 = (r6 + r11)
			r9 = (r8 * 2.0)
			r2 = floor(r9)
			r9 = fma(r5, 0.5, (-0.5))
			r5 = fma(r10, 0.5, (-0.5))
			r10 = fma(r13, 0.5, (-0.5))
			r13 = (r3 + 0)
			r7 = (r2 < 0.0)
			r14 = (r7 and 1.0 or 0.0)
			r7 = (r2 > 0.0)
			r2 = (r7 and 1.0 or 0.0)
			r7 = (r4 < 0.0)
			r15 = (r7 and 1.0 or 0.0)
			r7 = (r3 + (-0.75))
			r16 = (r4 > 0.0)
			r4 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r14)
			r14 = (r16 + r2)
			r16 = fma(r13, 1.9200000762939453, 1.0399999618530273)
			r2 = fma(r13, 1.9200000762939453, 1.0399999618530273)
			r17 = fma(r13, 1.9200000762939453, 1.0399999618530273)
			r13 = (0.0 - r15)
			r15 = (r13 + r4)
			r4 = fma(2.1599998474121094, r7, 2.4800000190734863)
			r13 = fma((-9.9200000762939453), r7, 2.4800000190734863)
			r18 = fma(2.1599998474121094, r7, 2.4800000190734863)
			r7 = (r3 >= 0)
			r19 = (r7 and 1.0 or 0.0)
			r7 = (r11 * 2.0)
			r20 = floor(r7)
			r7 = (r3 >= 0.75)
			r21 = (r7 and 1.0 or 0.0)
			r7 = fma(r19, (-1.0399999618530273), 1.0399999618530273)
			r22 = fma(r19, (-1.0399999618530273), 1.0399999618530273)
			r23 = fma(r19, (-1.0399999618530273), 1.0399999618530273)
			r24 = (0.0 - r21)
			r25 = fma(r19, r24, r19)
			r19 = (r9 * 0)
			r9 = (r5 * 0)
			r5 = (r10 * 0)
			r10 = (r3 >= 1)
			r3 = (r10 and 1.0 or 0.0)
			r10 = fma(r16, r25, r7)
			r16 = (r20 < 0.0)
			r7 = (r16 and 1.0 or 0.0)
			r16 = fma(r19, 2.0, 0)
			r19 = fma(r9, 2.0, 0)
			r9 = fma(r2, r25, r22)
			r2 = (r20 > 0.0)
			r20 = (r2 and 1.0 or 0.0)
			r2 = fma(r17, r25, r23)
			r17 = A.ScaleAttr[2]
			r23 = (0.0 - r3)
			r25 = fma(r21, r23, r21)
			r21 = A.ScaleAttr[3]
			r23 = (0.0 - r7)
			r7 = (r23 + r20)
			r23 = fma(r5, 2.0, 0)
			r5 = A.InitRotateAttr[1]
			r20 = A.InitRotateAttr[2]
			r22 = A.InitRotateAttr[3]
			r24 = (r14 * 0)
			r14 = (r7 * 0)
			r7 = A.ScaleAttr[4]
			r26 = fma(r4, r25, r10)
			r4 = fma(r13, r25, r9)
			r13 = fma(r18, r25, r2)
			r2 = A.LocalVecAttr[1]
			r25 = A.LocalVecAttr[2]
			r18 = A.LocalVecAttr[3]
			r9 = (r15 * 0)
			r15 = A.LocalPosAttr[1]
			r10 = A.LocalPosAttr[2]
			r27 = A.LocalPosAttr[3]
			r28 = (r1 + D[2][4])
			r29 = (r16 * r24)
			r30 = fma(r3, 3.0199999809265137, r26)
			r26 = fma(r3, 0, r4)
			r4 = fma(r3, 3.0199999809265137, r13)
			r3 = (r23 * r9)
			r13 = fma(r29, (-2.0), r16)
			r16 = (r19 * r14)
			r29 = (r28 * r28)
			r31 = (r24 * r5)
			r24 = (r14 * r20)
			r14 = (r9 * r22)
			r9 = fma(r16, (-2.0), r19)
			r19 = (r29 * 0)
			r29 = fma(r3, (-2.0), r23)
			r3 = fma(r31, (-2.0), r5)
			r31 = fma(r24, (-2.0), r20)
			r24 = fma(r14, (-2.0), r22)
			r14 = (r19 * 0.5)
			r22 = (r14 * 0)
			r14 = (r19 * 0.5)
			r20 = (r14 * (-1))
			r14 = (r19 * 0.5)
			r19 = (r14 * 0)
			r14 = (r11 + (-0.5))
			r11 = (r8 + (-0.5))
			r8 = (r6 + (-0.5))
			r6 = fma(r28, r2, r22)
			r22 = fma(r28, r25, r20)
			r25 = (r12 * r30)
			r12 = fma(r14, 0, r24)
			r14 = fma(r11, 0, r31)
			r11 = fma(r8, 0, r3)
			r8 = (r26 * r17)
			r26 = fma(r28, r18, r19)
			r19 = fma(r6, r7, r15)
			r6 = fma(r29, r1, r12)
			r29 = fma(r9, r1, r14)
			r14 = fma(r13, r1, r11)
			r11 = fma(r22, r7, r10)
			r10 = fma(r26, r7, r27)
			K[13] = (r25 * D[3][2])
			K[12] = (r8 * D[3][3])
			r8 = (r4 * r21)
			r4 = cos(r29)
			r21 = (r19 * D[6][1])
			r25 = cos(r14)
			r26 = sin(r14)
			r14 = (r19 * D[4][1])
			r27 = sin(r6)
			K[18] = (r8 * D[3][4])
			r8 = cos(r6)
			r6 = (r19 * D[5][1])
			K[31] = sin(r29)
			r29 = fma(r11, D[6][2], r21)
			r21 = fma(r11, D[4][2], r14)
			r14 = fma(r11, D[5][2], r6)
			K[36] = (r4 * r25)
			K[9] = (r4 * r26)
			r6 = (r26 * r27)
			r11 = (r26 * r8)
			r26 = (r8 * r25)
			r19 = (r27 * r25)
			K[34] = (r4 * r27)
			K[14] = (r4 * r8)
			r8 = fma(r10, D[6][3], r29)
			r29 = fma(r10, D[4][3], r21)
			K[15] = fma(K[31], r6, r26)
			r21 = (0.0 - r19)
			K[10] = fma(K[31], r11, r21)
			r21 = fma(r10, D[5][3], r14)
			K[21] = (r29 + D[4][4])
			K[16] = fma(K[31], r26, r6)
			r26 = (0.0 - r11)
			K[27] = fma(K[31], r19, r26)
			r19 = (0.0 - W[17][1])
			r26 = (K[21] + r19)
			K[28] = (r21 + D[5][4])
			r21 = (r26 * r26)
			r26 = (0.0 - W[17][2])
			r19 = (K[28] + r26)
			K[11] = (r8 + D[6][4])
			r8 = fma(r19, r19, r21)
			r21 = (0.0 - W[17][3])
			r19 = (K[11] + r21)
			r21 = fma(r19, r19, r8)
			r19 = sqrt(r21)
			r21 = (K[21] * W[10][1])
			r8 = (K[21] * W[11][1])
			r26 = fma(K[28], W[10][2], r21)
			r21 = fma(K[28], W[11][2], r8)
			r8 = fma(K[11], W[10][3], r26)
			r26 = mn(r19, 5)
			r19 = fma(K[11], W[11][3], r21)
			r21 = (r8 + W[10][4])
			K[22] = (r26 * 0.20000000000000001)
			K[24] = (0.0 - K[21])
			r26 = (r19 + W[11][4])
			K[20] = (0.0 - K[28])
			K[23] = (0.0 - K[11])
			r19 = fma(0.0, r21, r26)
			r8 = (1.0 / r19)
			r19 = fma(0.0, r26, r21)
			r26 = (r19 * r8)
			r8 = (0.0 - W[18][2])
			r19 = fma(r26, W[18][4], r8)
			r26 = (1.0 / r19)
			r19 = (0.0 - W[18][3])
			r8 = fma(r26, r19, (-3))
			r19 = (r8 * 0.5)
			r8 = clamp(r19, 0.0, 1.0)
			K[19] = (r8 <= 0.0)
			if (not K[19]) then
			else
				K[30] = (W[18][2] * 5.0)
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
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[13] * r8)
			r8 = (K[12] * r5)
			r5 = (K[18] * r7)
			r7 = (r8 * K[9])
			r9 = (K[10] * r8)
			r10 = (K[15] * r8)
			r11 = (0.0 * r8)
			r8 = (0.0 - r6)
			r12 = fma(K[31], r8, r7)
			r8 = fma(r6, K[14], r9)
			r9 = fma(0.0, r6, r11)
			r11 = fma(r6, K[34], r10)
			r10 = fma(K[16], r5, r8)
			r8 = fma(K[27], r5, r11)
			r11 = fma(K[36], r5, r12)
			r12 = (0.0 + r10)
			r10 = fma(0.0, r5, r9)
			r5 = (0.0 + r8)
			r8 = (r12 * K[35])
			r9 = (r12 * K[8])
			r6 = (0.0 + r11)
			r11 = fma(r5, K[29], r8)
			r8 = (r12 * K[25])
			r12 = fma(r5, K[7], r9)
			r9 = (r10 + 1.0)
			r10 = fma(r6, K[26], r11)
			r11 = fma(r5, K[33], r8)
			r8 = fma(r6, K[32], r12)
			r12 = fma(K[21], r9, r10)
			r10 = fma(r6, K[17], r11)
			r11 = fma(K[28], r9, r8)
			r8 = (K[24] + r12)
			r12 = fma(K[11], r9, r10)
			r9 = (K[20] + r11)
			r11 = fma(K[22], r8, K[21])
			r8 = (K[23] + r12)
			r12 = fma(K[22], r9, K[28])
			r9 = (r11 * W[9][1])
			r10 = fma(K[22], r8, K[11])
			r8 = (r11 * W[8][1])
			r6 = fma(r12, W[9][2], r9)
			r9 = (r11 * W[10][1])
			r5 = fma(r12, W[8][2], r8)
			r8 = fma(r10, W[9][3], r6)
			r6 = fma(r12, W[10][2], r9)
			r9 = fma(r10, W[8][3], r5)
			r5 = (r11 * W[11][1])
			r11 = (r8 + W[9][4])
			r8 = fma(r10, W[10][3], r6)
			r6 = (r9 + W[8][4])
			r9 = fma(r12, W[11][2], r5)
			r5 = (r8 + W[10][4])
			r8 = fma(r10, W[11][3], r9)
			r10 = (r8 + W[11][4])
			r2 = r6
			r3 = r11
			r1 = r5
			r4 = r10
			if (not K[19]) then
			else
				r1 = K[30]
				r2 = 0
				r3 = 0
			end
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

