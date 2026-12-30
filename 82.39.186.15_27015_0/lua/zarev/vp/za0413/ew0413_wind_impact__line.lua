-- oink.industries
-- lua source: lua/zarev/vp/za0413/ew0413_wind_impact__line.lua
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
local tobit = H.tobit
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
			r2 = A.RandomAttr[2]
			r3 = A.RandomAttr[1]
			r4 = A.RandomAttr[3]
			r5 = (D[9][1] * D[9][1])
			r6 = (D[10][1] * D[10][1])
			r7 = A.ScaleAttr[1]
			r8 = A.ScaleAttr[2]
			r9 = A.ScaleAttr[3]
			r10 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r6)
			r6 = (r3 + r2)
			r11 = (r2 + r4)
			r12 = (r3 + r4)
			r13 = fma(r6, 0.5, (-0.5))
			r6 = fma(r11, 0.5, (-0.5))
			r11 = fma(r12, 0.5, (-0.5))
			r12 = (r8 * 1)
			r8 = (r9 * 1)
			r9 = fma(D[9][3], D[9][3], r10)
			K[10] = (r8 * D[3][4])
			K[22] = (r12 * D[3][3])
			r12 = fma(D[10][3], D[10][3], r5)
			r5 = (r3 > 0.5)
			r8 = (not r5)
			r5 = (true or r8)
			K[26] = (((r5 and tobit(-1) or 0)) ~= 0)
			r5 = mn(0.0, r3)
			r8 = (r5 + (-0.0))
			r5 = clamp(r8, 0.0, 1.0)
			r8 = (r5 + r7)
			r7 = (r3 * 2.0)
			r5 = floor(r7)
			r7 = (r5 < 0.0)
			r10 = (r7 and 1.0 or 0.0)
			r7 = (r5 > 0.0)
			r5 = (r7 and 1.0 or 0.0)
			r7 = (r4 * 2.0)
			r14 = floor(r7)
			r7 = (r13 * 0)
			r13 = (0.0 - r10)
			r10 = (r13 + r5)
			r13 = (r2 * 2.0)
			r5 = floor(r13)
			r13 = (r6 * 0)
			r6 = (r11 * 0)
			r11 = (r14 < 0.0)
			r15 = (r11 and 1.0 or 0.0)
			r11 = fma(r13, 2.0, 0)
			r13 = (r14 > 0.0)
			r14 = (r13 and 1.0 or 0.0)
			r13 = fma(r6, 2.0, 0)
			r6 = r12
			r16 = (r5 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = (r5 > 0.0)
			r5 = (r16 and 1.0 or 0.0)
			r16 = fma(r7, 2.0, 0)
			r7 = (0.0 - r17)
			r17 = (r7 + r5)
			r5 = (0.0 - r15)
			r15 = (r5 + r14)
			r14 = sqrt(r12)
			r5 = sqrt(r9)
			r7 = (r5 > 0.0)
			r5 = (r17 * 0)
			K[7] = (r14 > 0.0)
			r14 = (r15 * 0)
			r15 = (r8 * 1)
			r8 = A.InitRotateAttr[1]
			r17 = A.InitRotateAttr[2]
			r18 = A.InitRotateAttr[3]
			K[19] = (r15 * D[3][2])
			r15 = (r10 * 0)
			r10 = (r11 * r14)
			r19 = (r16 * r5)
			r20 = (r13 * r15)
			r21 = fma(r19, (-2.0), r16)
			r19 = (r15 * r18)
			r15 = fma(r10, (-2.0), r11)
			r10 = (r5 * r8)
			r5 = (r14 * r17)
			r14 = fma(r20, (-2.0), r13)
			r13 = fma(r19, (-2.0), r18)
			r18 = fma(r10, (-2.0), r8)
			r8 = (r1 + D[2][4])
			r10 = fma(r5, (-2.0), r17)
			r17 = A.LocalVecAttr[1]
			r5 = A.LocalVecAttr[2]
			r19 = A.LocalVecAttr[3]
			r20 = (r2 + (-0.5))
			r2 = (r8 * (-1/0))
			r11 = exp2(r2)
			r2 = fma((-0), r11, 0)
			r11 = (0.0 - r2)
			r2 = (r8 + r11)
			r11 = (r2 * 1)
			r2 = (r11 * 0)
			r11 = (r2 * 0)
			r16 = (r2 * (-1))
			r22 = (r2 * 0)
			r2 = (r8 * (-1/0))
			r8 = exp2(r2)
			r2 = fma(r8, (-1), 1)
			r8 = (r4 + (-0.5))
			r4 = (r3 + (-0.5))
			r3 = fma(r20, 0, r10)
			r20 = fma(r8, 0, r13)
			r13 = fma(r4, 0.17453292012214661, r18)
			r18 = A.ScaleAttr[4]
			r4 = A.LocalPosAttr[1]
			r8 = A.LocalPosAttr[2]
			r10 = A.LocalPosAttr[3]
			r23 = fma(r15, r1, r3)
			r3 = fma(r21, r1, r13)
			r13 = fma(r14, r1, r20)
			r14 = fma(r2, r5, r16)
			r16 = fma(r2, r17, r11)
			r11 = fma(r2, r19, r22)
			r2 = fma(r16, r18, r4)
			r4 = (r1 < 0.0010000000474974513)
			r22 = fma(r14, r18, r8)
			r8 = fma(r11, r18, r10)
			r10 = (r1 * (-1/0))
			r18 = exp2(r10)
			r10 = fma((-0), r18, 0)
			r18 = (0.0 - r10)
			r10 = (r1 + r18)
			r18 = (r10 * 1)
			r10 = (r18 * 0)
			r18 = (r10 * 0)
			r20 = (r10 * (-1))
			r21 = (r10 * 0)
			r10 = (r1 * (-1/0))
			r1 = exp2(r10)
			r10 = fma(r1, (-1), 1)
			r1 = (r2 * D[6][1])
			r15 = (r2 * D[5][1])
			r24 = (r2 * D[4][1])
			r2 = fma(r10, r5, r20)
			r20 = fma(r10, r19, r21)
			r21 = fma(r10, r17, r18)
			r18 = r21
			r21 = r2
			r2 = r20
			if r4 then
				r4 = (r17 * r17)
				r20 = fma(r5, r5, r4)
				r4 = fma(r19, r19, r20)
				r20 = rsq(r4)
				r4 = (r20 * r17)
				r17 = (r20 * r5)
				r5 = (r20 * r19)
				r19 = fma(r4, (-0.0010000000474974513), r16)
				r4 = fma(r17, (-0.0010000000474974513), r14)
				r17 = fma(r5, (-0.0010000000474974513), r11)
				r18 = r19
				r21 = r4
				r2 = r17
			end
			r17 = (0.0 - r18)
			r18 = (r16 + r17)
			r17 = fma(r22, D[6][2], r1)
			r1 = (0.0 - r21)
			r21 = (r14 + r1)
			r1 = fma(r22, D[5][2], r15)
			r15 = fma(r22, D[4][2], r24)
			r22 = (r18 * D[4][1])
			r24 = (r18 * D[6][1])
			r4 = (r18 * D[5][1])
			r18 = (0.0 - r2)
			r2 = (r11 + r18)
			r18 = fma(r21, D[4][2], r22)
			r22 = fma(r21, D[6][2], r24)
			r24 = fma(r21, D[5][2], r4)
			r21 = fma(r2, D[4][3], r18)
			r18 = fma(r2, D[6][3], r22)
			r22 = fma(r2, D[5][3], r24)
			r2 = (0.0 + r21)
			r21 = (0.0 + r22)
			r22 = (r2 * r2)
			r24 = (0.0 + r18)
			r18 = cos(r23)
			r4 = fma(r21, r21, r22)
			r22 = sin(r23)
			r23 = fma(r8, D[6][3], r17)
			r17 = cos(r13)
			r19 = cos(r3)
			r5 = fma(r8, D[5][3], r1)
			r1 = sin(r3)
			r3 = fma(r8, D[4][3], r15)
			r15 = fma(r24, r24, r4)
			K[13] = sin(r13)
			r13 = sqrt(r15)
			r15 = (r18 * r19)
			r4 = (r22 * r19)
			r8 = (r19 * r17)
			r19 = (r1 * r22)
			r20 = (r1 * r18)
			K[27] = (r1 * r17)
			K[35] = (r18 * r17)
			K[9] = (r22 * r17)
			r22 = r17
			r17 = r21
			r21 = r24
			r24 = r2
			if r7 then
				r2 = rsq(r9)
				r22 = r2
			end
			K[39] = fma(K[13], r19, r15)
			r2 = (r13 < 0.0010000000474974513)
			r13 = fma(K[13], r15, r19)
			r19 = (0.0 - r4)
			K[38] = fma(K[13], r20, r19)
			r19 = (0.0 - r20)
			r20 = fma(K[13], r4, r19)
			r19 = r22
			if r7 then
				r4 = (r22 * D[9][2])
				r15 = r4
			else
				r15 = 0
			end
			r4 = r15
			if r7 then
				r15 = (r22 * D[10][2])
				r9 = r15
			else
				r9 = 0
			end
			r15 = r9
			if r2 then
				r2 = (r16 * D[6][1])
				r9 = (r16 * D[5][1])
				r18 = (r16 * D[4][1])
				r16 = fma(r14, D[6][2], r2)
				r2 = fma(r14, D[5][2], r9)
				r9 = fma(r14, D[4][2], r18)
				r18 = fma(r11, D[6][3], r16)
				r16 = fma(r11, D[5][3], r2)
				r2 = fma(r11, D[4][3], r9)
				r9 = (0.0 + r18)
				r18 = (0.0 + r16)
				r16 = (0.0 + r2)
				r17 = r18
				r21 = r9
				r24 = r16
			end
			if (not r7) then
				r15 = 0
			end
			r16 = r15
			if (not r7) then
				r4 = 0
			end
			r9 = (r17 * r15)
			r18 = (r21 * r4)
			r2 = (r24 * r24)
			K[23] = (r18 == r9)
			r9 = r2
			r18 = r4
			if K[7] then
				r11 = rsq(r12)
				r12 = r11
			else
				r12 = 0
			end
			r11 = fma(r17, r17, r2)
			if r7 then
				r2 = (r22 * D[8][2])
				r19 = r2
			end
			K[16] = r19
			if (not r7) then
				K[16] = 0
			end
			r7 = fma(r21, r21, r11)
			r11 = rsq(r7)
			if K[7] then
				r7 = (r12 * D[10][3])
				r9 = r7
			end
			r7 = r9
			if K[7] then
				r9 = (r12 * D[9][3])
				r6 = r9
			end
			r9 = r6
			if K[7] then
				K[28] = (r12 * D[8][3])
			end
			if (not K[7]) then
				r9 = 0
			end
			if (not K[7]) then
				r7 = 0
			end
			if K[23] then
				r12 = fma(r9, 0.0010000000474974513, r4)
				r18 = r12
			end
			if K[23] then
				r12 = fma(r7, 0.0010000000474974513, r15)
				r16 = r12
			end
			K[11] = (r11 * r17)
			K[12] = (r11 * r21)
			K[8] = (r11 * r24)
			r11 = (0.0 - r16)
			r24 = (K[11] * r11)
			r11 = (0.0 - r18)
			r21 = (K[8] * r11)
			r11 = (0.0 - r18)
			r18 = (0.0 - r24)
			K[33] = fma(K[12], r11, r18)
			K[32] = (0.0 - r16)
			K[30] = (0.0 - r21)
			K[37] = (K[33] * K[33])
			K[36] = (r8 * K[8])
			K[24] = (r20 * K[8])
			K[29] = (r8 * K[11])
			K[20] = (r8 * K[12])
			K[17] = (r13 * K[8])
			K[18] = (r20 * K[11])
			K[21] = (r20 * K[12])
			K[14] = (r13 * K[11])
			K[15] = (r13 * K[12])
			K[31] = (r5 + D[5][4])
			K[34] = (r23 + D[6][4])
			K[25] = (r3 + D[4][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[22] * r5)
			r5 = (K[10] * r7)
			r7 = tu
			r9 = r7
			if (not K[26]) then
				r10 = (0.0 - r7)
				r7 = (r10 + 1.0)
				r9 = r7
			end
			r7 = r9
			r9 = (K[19] * r8)
			if K[7] then
				r7 = K[28]
			end
			r8 = r7
			if (not K[7]) then
				r8 = 0
			end
			r7 = K[16]
			if K[23] then
				r10 = fma(r8, 0.0010000000474974513, K[16])
				r7 = r10
			end
			r10 = (0.0 - r7)
			r8 = (K[12] * r10)
			r10 = (0.0 - r8)
			r8 = fma(K[8], K[32], r10)
			r10 = (0.0 - r7)
			r7 = fma(K[11], r10, K[30])
			r10 = fma(r8, r8, K[37])
			r11 = fma(r7, r7, r10)
			r10 = rsq(r11)
			r11 = (K[33] * r10)
			r12 = (r8 * r10)
			r8 = (r7 * r10)
			r7 = (0.0 - r11)
			r10 = fma(K[13], r7, K[36])
			r7 = (K[8] * r12)
			r13 = fma(K[9], r11, K[24])
			r14 = (0.0 - r7)
			r7 = fma(K[11], r11, r14)
			r14 = (K[12] * r11)
			r15 = (0.0 - r12)
			r16 = fma(K[13], r15, K[29])
			r15 = (0.0 - r8)
			r17 = fma(K[13], r15, K[20])
			r15 = fma(K[35], r11, K[17])
			r11 = (K[11] * r8)
			r18 = (0.0 - r14)
			r14 = fma(K[8], r8, r18)
			r18 = fma(K[9], r12, K[18])
			r19 = fma(K[9], r8, K[21])
			r20 = (0.0 - r11)
			r11 = fma(K[12], r12, r20)
			r20 = fma(K[35], r12, K[14])
			r12 = fma(K[27], r14, r16)
			r16 = fma(K[35], r8, K[15])
			r8 = fma(K[27], r7, r17)
			r17 = fma(K[27], r11, r10)
			r10 = fma(K[39], r14, r18)
			r18 = fma(K[38], r11, r15)
			r15 = fma(K[38], r14, r20)
			r14 = (r6 * r12)
			r12 = (r6 * r17)
			r17 = fma(K[38], r7, r16)
			r16 = (r6 * r8)
			r8 = fma(K[39], r7, r19)
			r7 = fma(r9, r15, r14)
			r15 = fma(K[39], r11, r13)
			r13 = fma(r9, r17, r16)
			r17 = fma(r9, r18, r12)
			r12 = fma(r5, r10, r7)
			r7 = fma(r5, r8, r13)
			r13 = fma(r5, r15, r17)
			r5 = (K[31] + r12)
			r12 = (K[34] + r7)
			r7 = (K[25] + r13)
			r13 = (0.0 + r7)
			r7 = (0.0 + r5)
			r5 = (r13 * W[11][1])
			r17 = (r13 * W[10][1])
			r15 = (0.0 + r12)
			r12 = (r13 * W[9][1])
			r8 = (r13 * W[8][1])
			r13 = fma(r7, W[11][2], r5)
			r5 = fma(r7, W[10][2], r17)
			r17 = fma(r7, W[9][2], r12)
			r12 = fma(r7, W[8][2], r8)
			r7 = fma(r15, W[11][3], r13)
			r13 = fma(r15, W[10][3], r5)
			r5 = fma(r15, W[9][3], r17)
			r17 = fma(r15, W[8][3], r12)
			r15 = (r7 + W[11][4])
			r7 = (r13 + W[10][4])
			r13 = (r5 + W[9][4])
			r5 = (r17 + W[8][4])
			r4 = r5
			r3 = r13
			r1 = r7
			r2 = r15
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

