-- oink.industries
-- lua source: lua/zarev/vp/za0556/ew0556_sign__pillar.lua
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
			r4 = A.RandomAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = mn(0.0, r4)
			r9 = sqrt(r6)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			if r11 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = r2
			if (not r11) then
				r5 = 0
			end
			K[14] = r5
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r12) then
				r2 = 0
			end
			K[12] = r2
			if r9 then
				r6 = rsq(r10)
				r10 = r6
			else
				r10 = 0
			end
			r6 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[30] = r10
			else
				K[30] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[19] = r10
			else
				K[19] = 0
			end
			if r12 then
				r10 = (r2 * D[8][2])
				r13 = r10
			else
				r13 = 0
			end
			K[9] = r13
			if r12 then
				r13 = (r2 * D[9][2])
				r10 = r13
			else
				r10 = 0
			end
			r13 = (r8 + r7)
			K[21] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[14] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[12] = r11
			end
			if (not r12) then
				K[21] = 0
			end
			if (not r12) then
				K[9] = 0
			end
			if (not r9) then
				r6 = 0
			end
			K[16] = r6
			if r9 then
				r12 = (r6 * D[8][3])
				K[13] = r12
			else
				K[13] = 0
			end
			if r9 then
				r12 = (r6 * D[9][3])
				K[7] = r12
			else
				K[7] = 0
			end
			if r9 then
				r9 = (r6 * D[10][3])
				K[16] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r12 = (r4 + r9)
			r11 = (r9 + r6)
			r2 = (r4 + r6)
			r5 = (r4 * 2.0)
			r10 = floor(r5)
			r5 = fma(r12, 0.5, (-0.5))
			r12 = fma(r11, 0.5, (-0.5))
			r11 = fma(r2, 0.5, (-0.5))
			r2 = (r10 < 0.0)
			r7 = (r2 and 1.0 or 0.0)
			r2 = (r10 > 0.0)
			r10 = (r2 and 1.0 or 0.0)
			r2 = (r6 * 2.0)
			r8 = floor(r2)
			r2 = (r9 * 2.0)
			r14 = floor(r2)
			r2 = (r3 + 0)
			r15 = (r3 + (-0.51999998092651367))
			r16 = fma(r2, 1.9230769936149668, 0)
			r17 = fma(r2, 1.9230769936149668, 0)
			r18 = (0.0 - r7)
			r7 = (r18 + r10)
			r18 = fma(r2, 1.9230769936149668, 0)
			r2 = fma(0, r15, 1)
			r10 = fma(0, r15, 1)
			r19 = (r8 < 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = (r8 > 0.0)
			r8 = (r19 and 1.0 or 0.0)
			r19 = (r14 < 0.0)
			r21 = (r19 and 1.0 or 0.0)
			r19 = (r14 > 0.0)
			r14 = (r19 and 1.0 or 0.0)
			r19 = fma(0, r15, 1)
			r15 = (r3 >= 0)
			r22 = (r15 and 1.0 or 0.0)
			r15 = (0.0 - r20)
			r20 = (r15 + r8)
			r15 = (r3 >= 0.51999998092651367)
			r8 = (r15 and 1.0 or 0.0)
			r15 = fma(r22, 0, 0)
			r23 = fma(r22, 0, 0)
			r24 = fma(r22, 0, 0)
			r25 = (0.0 - r8)
			r26 = fma(r22, r25, r22)
			r25 = (r12 * 0)
			r12 = (0.0 - r21)
			r21 = (r12 + r14)
			r14 = fma(r17, r26, r23)
			r17 = fma(r25, 2.0, 0)
			r25 = (r21 * 0)
			r21 = (r5 * 0)
			r5 = (r11 * 0)
			r11 = (r3 >= 1)
			r3 = (r11 and 1.0 or 0.0)
			r11 = A.InitRotateAttr[1]
			r23 = A.InitRotateAttr[2]
			r12 = A.InitRotateAttr[3]
			r22 = fma(r5, 2.0, 0)
			r5 = fma(r21, 2.0, 0)
			r21 = fma(r16, r26, r15)
			r16 = (0.0 - r3)
			r15 = fma(r8, r16, r8)
			r16 = fma(r18, r26, r24)
			r18 = A.ScaleAttr[2]
			r24 = (r20 * 0)
			r20 = (r7 * 0)
			r7 = fma(r2, r15, r21)
			r2 = fma(r19, r15, r14)
			r19 = fma(r10, r15, r16)
			r15 = (r5 * r25)
			r16 = fma(r3, 1, r7)
			r7 = fma(r3, 1, r2)
			r2 = fma(r3, 1, r19)
			r19 = A.ScaleAttr[3]
			r3 = (r17 * r24)
			r10 = (r22 * r20)
			r14 = (r25 * r11)
			r25 = (r24 * r23)
			r24 = (r20 * r12)
			r20 = fma(r15, (-2.0), r5)
			r15 = fma(r3, (-2.0), r17)
			r17 = fma(r10, (-2.0), r22)
			r10 = fma(r14, (-2.0), r11)
			r14 = fma(r25, (-2.0), r23)
			r25 = fma(r24, (-2.0), r12)
			r12 = A.LocalVecAttr[1]
			r24 = A.LocalVecAttr[2]
			r23 = A.LocalVecAttr[3]
			r11 = (r1 + D[2][4])
			r22 = (r13 * r16)
			r16 = (r7 * r18)
			r18 = (r11 * r11)
			r7 = (r18 * 0)
			r18 = (r2 * r19)
			r2 = (r7 * 0.5)
			r19 = (r2 * (-1))
			r2 = (r7 * 0.5)
			r13 = (r2 * 0)
			r2 = (r7 * 0.5)
			r7 = (r2 * 0)
			r2 = (r4 + (-0.5))
			r4 = (r6 + (-0.5))
			r6 = (r9 + (-0.5))
			r9 = fma(r2, 0, r10)
			r2 = fma(r4, 6.2831854820251465, r25)
			r25 = A.ScaleAttr[4]
			r4 = fma(r6, 0, r14)
			r14 = A.LocalPosAttr[1]
			r6 = A.LocalPosAttr[2]
			r10 = A.LocalPosAttr[3]
			r3 = fma(r11, r12, r7)
			r12 = fma(r11, r24, r19)
			r24 = fma(r11, r23, r13)
			r11 = fma(r20, r1, r9)
			r20 = fma(r17, r1, r2)
			r17 = fma(r15, r1, r4)
			K[10] = (r18 * D[3][4])
			K[11] = (r22 * D[3][2])
			K[15] = (r16 * D[3][3])
			r16 = fma(r3, r25, r14)
			r14 = fma(r12, r25, r6)
			r6 = (r16 * D[6][1])
			r12 = (r16 * D[4][1])
			r3 = (r16 * D[5][1])
			r16 = fma(r24, r25, r10)
			r10 = fma(r14, D[6][2], r6)
			r6 = fma(r14, D[4][2], r12)
			r12 = fma(r14, D[5][2], r3)
			K[8] = sin(r20)
			r3 = sin(r11)
			r14 = cos(r11)
			r11 = cos(r20)
			r20 = cos(r17)
			r25 = sin(r17)
			r17 = fma(r16, D[6][3], r10)
			K[24] = (r17 + D[6][4])
			K[17] = (r11 * r3)
			r17 = (r3 * r20)
			r10 = (r3 * r25)
			K[18] = (r11 * r14)
			r3 = (r14 * r25)
			r24 = (r14 * r20)
			r14 = (r11 * r25)
			K[20] = (r11 * r20)
			r20 = fma(r16, D[4][3], r6)
			r6 = (0.0 - r3)
			K[22] = fma(K[8], r17, r6)
			K[23] = fma(K[8], r24, r10)
			r6 = (0.0 - r17)
			r17 = fma(K[8], r3, r6)
			r6 = fma(K[8], r10, r24)
			K[28] = (0.0 - r14)
			K[29] = (0.0 - r17)
			K[27] = (0.0 - r6)
			r6 = fma(r16, D[5][3], r12)
			K[26] = (r20 + D[4][4])
			K[25] = (r6 + D[5][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13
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
			r5 = fma(0.5, (-1), r6)
			r6 = (K[10] * r7)
			r7 = (K[11] * r8)
			r8 = (K[15] * r5)
			r5 = (0.0 - r6)
			r9 = (K[8] * r5)
			r5 = (0.0 * r6)
			r10 = (K[18] * r6)
			r11 = (K[17] * r6)
			r6 = fma(r7, K[20], r9)
			r9 = fma(0.0, r7, r5)
			r5 = fma(r7, K[23], r10)
			r10 = fma(r7, K[22], r11)
			r11 = fma(r8, K[28], r6)
			r6 = fma(r8, K[29], r5)
			r5 = (0.0 - r8)
			r7 = fma(0.0, r5, r9)
			r9 = fma(r8, K[27], r10)
			r10 = (0.0 + r11)
			r11 = (0.0 + r6)
			r6 = (r10 * K[19])
			r8 = (r10 * K[14])
			r5 = (r10 * K[30])
			r10 = fma(r11, K[21], r6)
			r6 = fma(r11, K[12], r8)
			r8 = (0.0 + r9)
			r9 = fma(r11, K[9], r5)
			r11 = (r7 + 1.0)
			r7 = fma(r8, K[13], r9)
			r9 = fma(r8, K[16], r6)
			r6 = fma(r8, K[7], r10)
			r10 = fma(K[26], r11, r7)
			r7 = fma(K[25], r11, r6)
			r6 = fma(K[24], r11, r9)
			r9 = (r10 * W[0][1])
			r11 = (r10 * W[1][1])
			r8 = fma(r7, W[0][2], r9)
			r9 = (r10 * W[2][1])
			r5 = fma(r7, W[1][2], r11)
			r11 = fma(r6, W[0][3], r8)
			r8 = fma(r7, W[2][2], r9)
			r9 = fma(r6, W[1][3], r5)
			r5 = (r11 + W[0][4])
			r11 = fma(r6, W[2][3], r8)
			r8 = (r9 + W[1][4])
			r9 = (r11 + W[2][4])
			r11 = (r9 + 0)
			r9 = (r5 * W[7][1])
			r12 = (r5 * W[6][1])
			r5 = fma(r8, W[7][2], r9)
			r9 = fma(r8, W[6][2], r12)
			r8 = (r10 * W[3][1])
			r12 = fma(r7, W[3][2], r8)
			r8 = fma(r11, W[7][3], r5)
			r5 = fma(r11, W[6][3], r9)
			r11 = fma(r6, W[3][3], r12)
			r12 = (r11 + W[3][4])
			r11 = (r10 * W[11][1])
			r9 = fma(r12, W[7][4], r8)
			r8 = (1.0 / r9)
			r9 = (r10 * W[8][1])
			r13 = (r10 * W[9][1])
			r10 = fma(r7, W[11][2], r11)
			r11 = fma(r12, W[6][4], r5)
			r5 = fma(r7, W[8][2], r9)
			r9 = fma(r7, W[9][2], r13)
			r13 = fma(r6, W[11][3], r10)
			r10 = fma(r6, W[8][3], r5)
			r5 = fma(r6, W[9][3], r9)
			r9 = (r11 * r8)
			r8 = (r13 + W[11][4])
			r3 = r8
			r13 = (r10 + W[8][4])
			r10 = (r5 + W[9][4])
			r2 = r13
			r13 = (r9 * r8)
			r4 = r10
			r1 = r13
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

