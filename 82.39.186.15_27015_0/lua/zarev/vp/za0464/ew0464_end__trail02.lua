-- oink.industries
-- lua source: lua/zarev/vp/za0464/ew0464_end__trail02.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25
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
			r3 = W[18][2]
		else
			r3 = 0
		end
		if K[5] then
			r2 = (r3 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[6]) then
		else
			r2 = A.RandomAttr[1]
			r3 = A.RandomAttr[2]
			r4 = A.RandomAttr[3]
			r5 = (D[8][1] * D[8][1])
			r6 = (D[10][1] * D[10][1])
			r7 = fma(D[8][2], D[8][2], r5)
			r5 = (r3 + r2)
			r8 = (r3 + r4)
			r9 = (r2 + r4)
			r10 = (r3 * 2.0)
			r11 = floor(r10)
			r10 = fma(r5, 0.5, (-0.5))
			r5 = fma(r8, 0.5, (-0.5))
			r8 = fma(r9, 0.5, (-0.5))
			r9 = A.LocalPosAttr[1]
			r12 = A.LocalPosAttr[2]
			r13 = A.LocalPosAttr[3]
			r14 = (r2 * 2.0)
			r15 = (r4 * 2.0)
			r16 = floor(r14)
			r14 = floor(r15)
			r15 = (r11 < 0.0)
			r17 = (r15 and 1.0 or 0.0)
			r15 = fma(D[10][2], D[10][2], r6)
			r6 = (r11 > 0.0)
			r11 = (r6 and 1.0 or 0.0)
			r6 = (D[9][1] * D[9][1])
			r18 = (0.0 - r17)
			r17 = (r18 + r11)
			r11 = (r10 * 0)
			r10 = (r1 * (-0.029146317580716615))
			r1 = (r16 < 0.0)
			r18 = (r1 and 1.0 or 0.0)
			r1 = fma(D[9][2], D[9][2], r6)
			r6 = (r16 > 0.0)
			r16 = (r6 and 1.0 or 0.0)
			r6 = (r14 < 0.0)
			r19 = (r6 and 1.0 or 0.0)
			r6 = fma(r11, 2.0, 0)
			r11 = (r9 * D[4][1])
			r20 = (r9 * D[6][1])
			r21 = (r9 * D[5][1])
			r9 = (0.0 - r18)
			r18 = (r9 + r16)
			r16 = (r14 > 0.0)
			r14 = (r16 and 1.0 or 0.0)
			r16 = A.ScaleAttr[1]
			r9 = A.ScaleAttr[2]
			r22 = A.ScaleAttr[3]
			r23 = fma(r12, D[4][2], r11)
			r11 = fma(r12, D[6][2], r20)
			r20 = fma(r12, D[5][2], r21)
			r12 = A.InitRotateAttr[1]
			r21 = A.InitRotateAttr[2]
			r24 = A.InitRotateAttr[3]
			r25 = (r17 * 0)
			r17 = (0.0 - r19)
			r19 = (r17 + r14)
			r17 = (r5 * 0.0087266461923718452)
			r5 = (r18 * 0)
			r18 = fma(r13, D[4][3], r23)
			r23 = (r19 * 0)
			r19 = mn(0.0, r2)
			r14 = fma(r13, D[5][3], r20)
			r20 = exp2(r10)
			K[23] = (r18 + D[4][4])
			r18 = (r19 + (-0.0))
			r19 = clamp(r18, 0.0, 1.0)
			r18 = fma(r17, 2.0, 0.01745329238474369)
			r17 = (r8 * 0)
			r8 = (r6 * r25)
			r10 = fma(r13, D[6][3], r11)
			r13 = (r22 * 1)
			r22 = (r19 + r16)
			r16 = (r18 * r23)
			r19 = fma(r17, 2.0, 0)
			r17 = (r5 * r24)
			r11 = (r25 * r12)
			r25 = (r23 * r21)
			r23 = fma(r8, (-2.0), r6)
			r6 = (r3 + (-0.5))
			r3 = (r19 * r5)
			r5 = fma(r17, (-2.0), r24)
			r24 = fma(r11, (-2.0), r12)
			r11 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = fma(r25, (-2.0), r21)
			r21 = fma(r3, (-2.0), r19)
			r3 = fma(r20, (-50.000047683761295), 50.000047683761295)
			r20 = fma(r16, (-2.0), r18)
			r16 = fma(r11, 0.087266460061073303, r5)
			r5 = fma(r4, 0, r24)
			r24 = fma(r6, 0.52359879016876221, r2)
			r6 = fma(D[8][3], D[8][3], r7)
			r7 = fma(r21, r3, r16)
			r16 = sqrt(r6)
			r21 = fma(r23, r3, r5)
			r5 = fma(r20, r3, r24)
			r20 = (r9 * 1)
			r9 = fma(D[9][3], D[9][3], r1)
			r1 = fma(D[10][3], D[10][3], r15)
			r15 = sqrt(r9)
			K[8] = (r13 * D[3][4])
			r13 = sqrt(r1)
			r24 = cos(r7)
			r3 = (r22 * 1)
			r22 = sin(r7)
			r7 = cos(r21)
			K[22] = (r20 * D[3][3])
			r20 = sin(r21)
			K[18] = (r16 > 0.0)
			r16 = cos(r5)
			r21 = sin(r5)
			K[12] = (r14 + D[5][4])
			K[14] = (r3 * D[3][2])
			K[20] = (r10 + D[6][4])
			r10 = r6
			r3 = r5
			r5 = r9
			r14 = r1
			if K[18] then
				r23 = rsq(r6)
				r10 = r23
			end
			K[21] = (r15 > 0.0)
			K[17] = (r13 > 0.0)
			r13 = (r7 * r16)
			r15 = (r20 * r16)
			K[16] = (r24 * r20)
			r23 = r10
			if K[21] then
				r6 = rsq(r9)
				r3 = r6
			end
			K[32] = (r24 * r16)
			K[7] = (0.0 - r22)
			K[30] = (r24 * r7)
			r16 = (r20 * r21)
			r20 = (r7 * r21)
			K[19] = (r24 * r21)
			K[13] = fma(r22, r13, r16)
			r21 = (0.0 - r20)
			K[15] = fma(r22, r15, r21)
			r21 = (0.0 - r15)
			K[33] = fma(r22, r20, r21)
			K[9] = fma(r22, r16, r13)
			r13 = K[13]
			if K[17] then
				r22 = rsq(r1)
				r13 = r22
			end
			if K[18] then
				K[11] = (r10 * D[8][1])
			end
			if K[18] then
				r22 = (r10 * D[9][1])
				r5 = r22
			end
			K[25] = r5
			if (not K[18]) then
				K[25] = 0
			end
			if K[21] then
				K[29] = (r3 * D[8][2])
			end
			if K[18] then
				r5 = (r10 * D[10][1])
				r23 = r5
			end
			K[27] = r23
			if (not K[18]) then
				K[27] = 0
			end
			if K[21] then
				r23 = (r3 * D[9][2])
				r14 = r23
			end
			K[28] = r14
			if K[17] then
				K[31] = (r13 * D[8][3])
			end
			if (not K[21]) then
				K[28] = 0
			end
			if K[21] then
				K[10] = (r3 * D[10][2])
			end
			if K[17] then
				K[26] = (r13 * D[9][3])
			end
			if K[17] then
				K[24] = (r13 * D[10][3])
			end
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16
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
			r6 = (K[8] * r7)
			r7 = (K[22] * r5)
			r5 = (K[14] * r8)
			r8 = r5
			r9 = (r7 * K[7])
			r10 = (r7 * K[16])
			r11 = fma(r5, K[32], r9)
			r9 = (r7 * K[30])
			r12 = (0.0 * r7)
			r7 = fma(K[19], r6, r11)
			r11 = fma(r5, K[13], r9)
			r9 = r12
			r13 = r10
			r14 = fma(0.0, r5, r12)
			r12 = fma(r5, K[15], r10)
			if K[18] then
				r9 = K[11]
			end
			r10 = r9
			if (not K[18]) then
				r10 = 0
			end
			r9 = (0.0 + r7)
			r7 = fma(K[33], r6, r11)
			if K[21] then
				r13 = K[29]
			end
			r11 = r13
			if (not K[21]) then
				r11 = 0
			end
			r13 = (r9 * r10)
			r10 = (0.0 + r7)
			r7 = fma(r6, K[9], r12)
			r12 = r11
			r5 = r13
			r15 = (r9 * K[25])
			if K[17] then
				r8 = K[31]
			end
			r16 = fma(0.0, r6, r14)
			r6 = r8
			r8 = fma(r10, r11, r13)
			if (not K[17]) then
				r6 = 0
			end
			r11 = (0.0 + r7)
			r7 = r6
			if K[21] then
				r12 = K[10]
			end
			r13 = (r9 * K[27])
			r9 = r12
			if (not K[21]) then
				r9 = 0
			end
			r12 = fma(r10, K[28], r15)
			if K[17] then
				r5 = K[26]
			end
			r15 = fma(r11, r6, r8)
			r6 = r5
			if (not K[17]) then
				r6 = 0
			end
			r5 = (r16 + 1.0)
			if K[17] then
				r7 = K[24]
			end
			r16 = fma(r10, r9, r13)
			r9 = r7
			if (not K[17]) then
				r9 = 0
			end
			r7 = fma(r11, r6, r12)
			r6 = fma(K[23], r5, r15)
			r15 = fma(r11, r9, r16)
			r11 = fma(K[12], r5, r7)
			r7 = (r6 * W[0][1])
			r9 = (r6 * W[2][1])
			r16 = (r6 * W[11][1])
			r12 = fma(K[20], r5, r15)
			r5 = (r6 * W[1][1])
			r15 = fma(r11, W[0][2], r7)
			r7 = fma(r11, W[2][2], r9)
			r9 = (r6 * W[3][1])
			r13 = (r6 * W[9][1])
			r10 = (r6 * W[8][1])
			r6 = fma(r11, W[1][2], r5)
			r5 = fma(r12, W[0][3], r15)
			r15 = fma(r12, W[2][3], r7)
			r7 = fma(r11, W[9][2], r13)
			r13 = fma(r11, W[8][2], r10)
			r10 = fma(r12, W[1][3], r6)
			r6 = (r5 + W[0][4])
			r5 = fma(r11, W[3][2], r9)
			r9 = (r15 + W[2][4])
			r15 = fma(r12, W[9][3], r7)
			r7 = fma(r12, W[8][3], r13)
			r13 = (r10 + W[1][4])
			r10 = (r6 * W[7][1])
			r8 = fma(r12, W[3][3], r5)
			r5 = (r9 + 0)
			r9 = (r6 * W[6][1])
			r6 = (r15 + W[9][4])
			r15 = (r7 + W[8][4])
			r4 = r6
			r6 = fma(r13, W[7][2], r10)
			r2 = r15
			r15 = (r8 + W[3][4])
			r8 = fma(r13, W[6][2], r9)
			r13 = fma(r5, W[7][3], r6)
			r6 = fma(r5, W[6][3], r8)
			r8 = fma(r11, W[11][2], r16)
			r16 = fma(r15, W[7][4], r13)
			r13 = (1.0 / r16)
			r16 = fma(r15, W[6][4], r6)
			r6 = fma(r12, W[11][3], r8)
			r12 = (r6 + W[11][4])
			r3 = r12
			r6 = (r16 * r13)
			r13 = (r6 * r12)
			r1 = r13
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

