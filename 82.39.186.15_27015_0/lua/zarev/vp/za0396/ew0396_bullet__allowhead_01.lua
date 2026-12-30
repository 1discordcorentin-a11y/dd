-- oink.industries
-- lua source: lua/zarev/vp/za0396/ew0396_bullet__allowhead_01.lua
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
			r5 = A.ScaleAttr[1]
			r6 = A.ScaleAttr[2]
			r7 = A.ScaleAttr[3]
			r8 = mn(0.0, r2)
			r9 = (r2 + r3)
			r10 = (r8 + (-0.0))
			r8 = clamp(r10, 0.0, 1.0)
			r10 = (r3 + r4)
			r11 = (r2 + r4)
			r12 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = fma(r11, 0.5, (-0.5))
			r11 = (r7 * 1)
			r7 = (r3 * 2.0)
			r13 = (D[9][1] * D[9][1])
			r14 = floor(r7)
			r7 = (r4 * 2.0)
			r15 = floor(r7)
			r7 = (r8 + r5)
			r8 = (r6 * 1)
			r6 = fma(D[9][2], D[9][2], r13)
			r13 = (r2 * 2.0)
			r5 = (D[10][1] * D[10][1])
			r16 = floor(r13)
			r13 = (D[8][1] * D[8][1])
			r17 = fma(D[10][2], D[10][2], r5)
			r5 = (r14 < 0.0)
			r18 = (r5 and 1.0 or 0.0)
			r5 = fma(D[8][2], D[8][2], r13)
			r13 = (r12 * 0)
			r12 = (r14 > 0.0)
			r14 = (r12 and 1.0 or 0.0)
			r12 = (r15 < 0.0)
			r19 = (r12 and 1.0 or 0.0)
			r12 = (r15 > 0.0)
			r15 = (r12 and 1.0 or 0.0)
			r12 = fma(D[9][3], D[9][3], r6)
			r6 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[10][3], D[10][3], r17)
			r17 = sqrt(r6)
			r20 = (0.0 - r18)
			r18 = (r20 + r14)
			r20 = A.InitRotateAttr[1]
			r14 = A.InitRotateAttr[2]
			r21 = A.InitRotateAttr[3]
			r22 = (r16 < 0.0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = (r16 > 0.0)
			r16 = (r22 and 1.0 or 0.0)
			r22 = (0.0 - r19)
			r19 = (r22 + r15)
			r22 = (0.0 - r23)
			r23 = (r22 + r16)
			r22 = (r10 * 0)
			r10 = sqrt(r12)
			r16 = (r18 * 0)
			r18 = fma(r13, 2.0, 0)
			r13 = (r19 * 0)
			r19 = (r9 * 0)
			r9 = r6
			r15 = r12
			r24 = fma(r22, 2.0, 0)
			r22 = (r23 * 0)
			r23 = fma(r19, 2.0, 0)
			r19 = (r17 > 0.0)
			r17 = (r18 * r16)
			r25 = (r16 * r20)
			r16 = (r22 * r21)
			K[22] = (r10 > 0.0)
			r10 = (r13 * r14)
			r26 = (r23 * r13)
			r13 = (r24 * r22)
			r22 = fma(r25, (-2.0), r20)
			r25 = (r2 + (-0.5))
			r2 = fma(r16, (-2.0), r21)
			r16 = fma(r10, (-2.0), r14)
			r14 = (r3 + (-0.5))
			r3 = (r4 + (-0.5))
			r4 = fma(r17, (-2.0), r18)
			r18 = sqrt(r5)
			r17 = fma(r25, 0, r22)
			r22 = fma(r26, (-2.0), r23)
			r23 = fma(r14, 0, r16)
			r16 = A.ScaleAttr[4]
			r14 = fma(r13, (-2.0), r24)
			r13 = fma(r3, 0, r2)
			r2 = (r1 + D[2][4])
			r3 = fma(r4, r1, r17)
			r17 = A.LocalVecAttr[1]
			r4 = A.LocalVecAttr[2]
			r24 = A.LocalVecAttr[3]
			r26 = (r7 * 1)
			r7 = fma(r22, r1, r23)
			K[32] = (r8 * D[3][3])
			r8 = fma(r14, r1, r13)
			r14 = A.LocalPosAttr[1]
			r13 = A.LocalPosAttr[2]
			r1 = A.LocalPosAttr[3]
			K[16] = (r11 * D[3][4])
			K[19] = (r18 > 0.0)
			r18 = (r2 * r2)
			K[12] = (r26 * D[3][2])
			r26 = cos(r3)
			K[7] = sin(r8)
			r11 = cos(r8)
			r8 = (r18 * 0)
			r18 = sin(r3)
			r3 = sin(r7)
			r22 = cos(r7)
			r7 = r3
			r23 = (r8 * 0.5)
			r25 = (r23 * (-1))
			r23 = (r8 * 0.5)
			r10 = (r23 * 0)
			r23 = (r8 * 0.5)
			r8 = (r23 * 0)
			r23 = fma(r2, r17, r8)
			if r19 then
				r8 = rsq(r6)
				r9 = r8
			end
			r8 = fma(r2, r4, r25)
			r25 = r8
			r4 = r9
			if K[22] then
				r6 = rsq(r12)
				r15 = r6
			end
			r6 = fma(r2, r24, r10)
			K[23] = (r11 * r26)
			K[31] = (r11 * r22)
			r10 = (r26 * r22)
			r2 = (r18 * r3)
			r24 = (r26 * r3)
			r26 = (r18 * r22)
			r22 = (r11 * r3)
			r3 = r15
			if K[19] then
				r12 = rsq(r5)
				r7 = r12
			end
			K[10] = fma(K[7], r10, r2)
			K[11] = (r11 * r18)
			r18 = fma(r23, r16, r14)
			r14 = (0.0 - r26)
			r23 = fma(K[7], r24, r14)
			r14 = (0.0 - r24)
			K[29] = fma(K[7], r26, r14)
			K[30] = (0.0 - r22)
			r22 = K[10]
			if r19 then
				r14 = (r9 * D[8][1])
				r22 = r14
			end
			K[21] = r22
			if (not r19) then
				K[21] = 0
			end
			r22 = fma(K[7], r2, r10)
			K[25] = (0.0 - r23)
			if K[22] then
				K[13] = (r15 * D[8][2])
			end
			r23 = fma(r8, r16, r13)
			K[9] = (0.0 - r22)
			r22 = fma(r6, r16, r1)
			if r19 then
				r16 = (r9 * D[10][1])
				r25 = r16
			end
			r16 = (r18 * D[5][1])
			K[14] = r25
			if r19 then
				r25 = (r9 * D[9][1])
				r4 = r25
			end
			K[26] = r4
			if (not r19) then
				K[26] = 0
			end
			r4 = (r18 * D[6][1])
			r25 = (r18 * D[4][1])
			r18 = fma(r23, D[5][2], r16)
			r16 = r4
			if K[22] then
				K[8] = (r15 * D[9][2])
			end
			if K[19] then
				K[24] = (r7 * D[8][3])
			end
			r9 = fma(r23, D[4][2], r25)
			if (not r19) then
				K[14] = 0
			end
			r19 = fma(r23, D[6][2], r4)
			r4 = K[14]
			if K[22] then
				r23 = (r15 * D[10][2])
				r3 = r23
			end
			r23 = fma(r22, D[4][3], r9)
			K[18] = r3
			if K[19] then
				r3 = (r7 * D[9][3])
				r16 = r3
			end
			K[27] = r16
			if (not K[22]) then
				K[18] = 0
			end
			if (not K[19]) then
				K[27] = 0
			end
			r16 = fma(r22, D[5][3], r18)
			K[20] = (r23 + D[4][4])
			if K[19] then
				r23 = (r7 * D[10][3])
				r4 = r23
			end
			K[17] = r4
			if (not K[19]) then
				K[17] = 0
			end
			r4 = fma(r22, D[6][3], r19)
			K[28] = (r16 + D[5][4])
			K[15] = (r4 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[32] * r5)
			r5 = r6
			r9 = (K[16] * r7)
			r7 = (K[12] * r8)
			r8 = r9
			r10 = r7
			r11 = (0.0 - r9)
			r12 = (K[7] * r11)
			r11 = (K[23] * r9)
			r13 = fma(r7, K[31], r12)
			r12 = fma(r6, K[30], r13)
			r13 = fma(r7, K[10], r11)
			r11 = (K[11] * r9)
			r14 = (0.0 + r12)
			r12 = fma(r6, K[25], r13)
			r13 = fma(r7, K[29], r11)
			r11 = (0.0 * r9)
			if K[22] then
				r8 = K[13]
			end
			r9 = r8
			if (not K[22]) then
				r9 = 0
			end
			r8 = (r14 * K[21])
			r15 = (0.0 + r12)
			r12 = fma(r6, K[9], r13)
			r13 = fma(0.0, r7, r11)
			r11 = fma(r15, r9, r8)
			r9 = (0.0 - r6)
			r6 = fma(0.0, r9, r13)
			if K[22] then
				r5 = K[8]
			end
			r9 = r5
			if (not K[22]) then
				r9 = 0
			end
			r5 = (r14 * K[26])
			if K[19] then
				r10 = K[24]
			end
			r13 = r10
			if (not K[19]) then
				r13 = 0
			end
			r10 = (0.0 + r12)
			r12 = fma(r15, r9, r5)
			r9 = fma(r10, r13, r11)
			r13 = (r14 * K[14])
			r14 = (r6 + 1.0)
			r6 = fma(r15, K[18], r13)
			r13 = fma(r10, K[27], r12)
			r12 = fma(K[20], r14, r9)
			r9 = fma(r10, K[17], r6)
			r10 = fma(K[28], r14, r13)
			r13 = (r12 * W[0][1])
			r6 = (r12 * W[1][1])
			r15 = (r12 * W[2][1])
			r11 = fma(K[15], r14, r9)
			r14 = (r12 * W[9][1])
			r9 = fma(r10, W[0][2], r13)
			r13 = fma(r10, W[1][2], r6)
			r6 = fma(r10, W[2][2], r15)
			r15 = (r12 * W[3][1])
			r5 = fma(r10, W[9][2], r14)
			r14 = fma(r11, W[0][3], r9)
			r9 = fma(r11, W[1][3], r13)
			r13 = fma(r11, W[2][3], r6)
			r6 = fma(r10, W[3][2], r15)
			r15 = fma(r11, W[9][3], r5)
			r5 = (r14 + W[0][4])
			r14 = (r9 + W[1][4])
			r9 = (r13 + W[2][4])
			r13 = fma(r11, W[3][3], r6)
			r6 = (r5 * W[7][1])
			r8 = (r5 * W[6][1])
			r5 = (r9 + 0.20000000298023224)
			r9 = (r13 + W[3][4])
			r13 = fma(r14, W[7][2], r6)
			r6 = fma(r14, W[6][2], r8)
			r8 = (r12 * W[11][1])
			r14 = (r12 * W[8][1])
			r12 = fma(r5, W[7][3], r13)
			r13 = fma(r5, W[6][3], r6)
			r5 = fma(r10, W[11][2], r8)
			r8 = fma(r10, W[8][2], r14)
			r14 = (r15 + W[9][4])
			r15 = fma(r9, W[7][4], r12)
			r12 = fma(r9, W[6][4], r13)
			r13 = (1.0 / r15)
			r15 = fma(r11, W[11][3], r5)
			r5 = fma(r11, W[8][3], r8)
			r8 = (r15 + W[11][4])
			r15 = (r5 + W[8][4])
			r5 = (r12 * r13)
			r13 = (r5 * r8)
			r3 = r15
			r4 = r14
			r1 = r13
			r2 = r8
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

