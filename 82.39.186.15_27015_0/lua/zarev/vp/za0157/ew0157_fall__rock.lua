-- oink.industries
-- lua source: lua/zarev/vp/za0157/ew0157_fall__rock.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27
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
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[9][2], D[9][2], r5)
			r5 = (r3 + r2)
			r7 = (r3 + r4)
			r8 = (r2 + r4)
			r9 = (r4 * 2.0)
			r10 = floor(r9)
			r9 = fma(r5, 0.5, (-0.5))
			r5 = fma(r7, 0.5, (-0.5))
			r7 = fma(r8, 0.5, (-0.5))
			r8 = (r3 * 2.0)
			r11 = floor(r8)
			r8 = A.ScaleAttr[1]
			r12 = A.ScaleAttr[2]
			r13 = A.ScaleAttr[3]
			r14 = (r2 * 2.0)
			r15 = mn(0.0, r2)
			r16 = floor(r14)
			r14 = (r10 < 0.0)
			r17 = (r14 and 1.0 or 0.0)
			r14 = (D[10][1] * D[10][1])
			r18 = (r10 > 0.0)
			r10 = (r18 and 1.0 or 0.0)
			r18 = (r9 * 0)
			r9 = (r7 * 0)
			r7 = (r11 < 0.0)
			r19 = (r7 and 1.0 or 0.0)
			r7 = (D[8][1] * D[8][1])
			r20 = (r11 > 0.0)
			r11 = (r20 and 1.0 or 0.0)
			r20 = (r15 + (-0.0))
			r15 = clamp(r20, 0.0, 1.0)
			r20 = (r16 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = (0.0 - r17)
			r17 = (r20 + r10)
			r10 = (r16 > 0.0)
			r16 = (r10 and 1.0 or 0.0)
			r10 = fma(D[8][2], D[8][2], r7)
			r7 = (0.0 - r19)
			r19 = (r7 + r11)
			r7 = A.InitRotateAttr[1]
			r11 = A.InitRotateAttr[2]
			r20 = A.InitRotateAttr[3]
			r22 = (r12 * 1)
			r12 = (0.0 - r21)
			r21 = (r12 + r16)
			r16 = (r13 * 1)
			r13 = (r15 + r8)
			r8 = (r5 * 0.01745329238474369)
			r5 = (r19 * 0)
			r19 = (r21 * 0)
			r21 = fma(r18, 2.0, 0)
			r18 = fma(r9, 2.0, 0)
			r9 = fma(D[9][3], D[9][3], r6)
			r6 = fma(r8, 2.0, 0.039269909262657166)
			r8 = fma(D[10][2], D[10][2], r14)
			r14 = (r17 * 1)
			r17 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r12 = A.LocalPosAttr[3]
			r23 = r9
			r24 = (r21 * r5)
			r25 = (r18 * r19)
			r26 = (r13 * 1)
			r13 = (r5 * r7)
			r5 = (r19 * r20)
			r19 = (r14 * r11)
			r27 = fma(r24, (-2.0), r21)
			r24 = (r6 * r14)
			r14 = (r3 + (-0.5))
			r3 = fma(r13, (-2.0), r7)
			r13 = fma(r5, (-2.0), r20)
			r20 = fma(r19, (-2.0), r11)
			r11 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r4 = fma(r25, (-2.0), r18)
			r18 = fma(r24, (-2.0), r6)
			r24 = fma(r11, 0, r3)
			r11 = fma(r2, 0, r13)
			r13 = fma(r14, 6.2831854820251465, r20)
			r20 = fma(D[8][3], D[8][3], r10)
			r10 = (r17 * D[6][1])
			r14 = sqrt(r20)
			r2 = fma(r27, r1, r24)
			r27 = fma(r4, r1, r11)
			r11 = fma(r18, r1, r13)
			K[18] = (r16 * D[3][4])
			r16 = fma(D[10][3], D[10][3], r8)
			r8 = (r17 * D[5][1])
			r18 = sqrt(r16)
			r1 = (r17 * D[4][1])
			K[32] = (r22 * D[3][3])
			r22 = sqrt(r9)
			r17 = cos(r2)
			r13 = fma(r15, D[6][2], r10)
			r10 = sin(r2)
			r2 = cos(r27)
			r4 = cos(r11)
			K[24] = (r26 * D[3][2])
			r26 = sin(r11)
			r11 = (r14 > 0.0)
			K[17] = sin(r27)
			r27 = fma(r15, D[5][2], r8)
			r8 = fma(r15, D[4][2], r1)
			K[26] = (r18 > 0.0)
			r18 = r20
			r15 = r4
			r1 = r16
			if r11 then
				r14 = rsq(r20)
				r18 = r14
			end
			K[31] = (r22 > 0.0)
			r22 = r18
			if K[26] then
				r14 = rsq(r16)
				r16 = r14
			else
				r16 = 1
			end
			r14 = (r10 * r4)
			K[23] = (r2 * r10)
			r20 = (r10 * r26)
			r10 = (r17 * r26)
			K[13] = (r2 * r17)
			r24 = (r17 * r4)
			K[9] = (r2 * r4)
			r4 = r20
			if K[31] then
				r17 = rsq(r9)
				r15 = r17
			end
			r17 = (r2 * r26)
			K[25] = fma(K[17], r24, r20)
			r2 = (0.0 - r10)
			K[10] = fma(K[17], r14, r2)
			r2 = (0.0 - r14)
			r14 = fma(K[17], r10, r2)
			r10 = fma(K[17], r20, r24)
			if r11 then
				r24 = (r18 * D[8][1])
				r23 = r24
			end
			K[30] = (0.0 - r17)
			K[19] = r23
			if r11 then
				r23 = (r18 * D[10][1])
				r4 = r23
			end
			K[8] = (0.0 - r14)
			K[12] = r4
			if r11 then
				r4 = (r18 * D[9][1])
				r22 = r4
			end
			K[28] = r22
			if (not r11) then
				K[12] = 0
			end
			if (not r11) then
				K[28] = 0
			end
			if (not r11) then
				K[19] = 0
			end
			if K[31] then
				K[15] = (r15 * D[8][2])
			end
			if K[31] then
				K[21] = (r15 * D[9][2])
			end
			if K[31] then
				K[11] = (r15 * D[10][2])
			end
			K[16] = (0.0 - r10)
			if K[26] then
				r10 = (r16 * D[8][3])
				r1 = r10
			end
			r10 = fma(r12, D[4][3], r8)
			K[22] = r1
			if (not K[26]) then
				K[22] = 0
			end
			r1 = fma(r12, D[5][3], r27)
			if K[26] then
				K[29] = (r16 * D[9][3])
			end
			K[20] = (r10 + D[4][4])
			if K[26] then
				K[7] = (r16 * D[10][3])
			end
			r16 = fma(r12, D[6][3], r13)
			K[27] = (r1 + D[5][4])
			K[14] = (r16 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18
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
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[18] * r7)
			r7 = (K[32] * r5)
			r5 = (K[24] * r8)
			r8 = (0.0 - r6)
			r9 = (K[17] * r8)
			r8 = (K[13] * r6)
			r10 = (0.0 * r6)
			r11 = (K[23] * r6)
			r6 = fma(r5, K[9], r9)
			r9 = fma(r5, K[25], r8)
			r12 = r10
			r13 = r11
			r14 = r8
			r8 = fma(r7, K[30], r6)
			r6 = fma(0.0, r5, r10)
			r10 = fma(r7, K[8], r9)
			r9 = (0.0 + r8)
			r8 = fma(r5, K[10], r11)
			r11 = r9
			if K[31] then
				r12 = K[15]
			end
			r5 = r12
			if K[31] then
				r13 = K[21]
			end
			r12 = r13
			if K[31] then
				r14 = K[11]
			end
			r13 = (0.0 + r10)
			r10 = r14
			r14 = r13
			if (not K[31]) then
				r10 = 0
			end
			if (not K[31]) then
				r12 = 0
			end
			r15 = (r9 * K[12])
			r16 = (r9 * K[28])
			r17 = (0.0 - r7)
			r18 = fma(0.0, r17, r6)
			if (not K[31]) then
				r5 = 0
			end
			r6 = (r9 * K[19])
			r9 = fma(r7, K[16], r8)
			r7 = fma(r13, r10, r15)
			r15 = fma(r13, r12, r16)
			r16 = fma(r13, r5, r6)
			r13 = (0.0 + r9)
			r9 = (r18 + 1.0)
			if K[26] then
				r14 = K[29]
			end
			r18 = r14
			if (not K[26]) then
				r18 = 0
			end
			r14 = fma(r13, K[22], r16)
			if K[26] then
				r11 = K[7]
			end
			r16 = r11
			if (not K[26]) then
				r16 = 0
			end
			r11 = fma(r13, r18, r15)
			r18 = fma(K[20], r9, r14)
			r14 = fma(r13, r16, r7)
			r7 = fma(K[27], r9, r11)
			r11 = (r18 * W[0][1])
			r16 = (r18 * W[1][1])
			r13 = fma(K[14], r9, r14)
			r9 = (r18 * W[2][1])
			r14 = fma(r7, W[0][2], r11)
			r11 = fma(r7, W[1][2], r16)
			r16 = (r18 * W[3][1])
			r15 = fma(r7, W[2][2], r9)
			r9 = fma(r13, W[0][3], r14)
			r14 = fma(r13, W[1][3], r11)
			r11 = fma(r7, W[3][2], r16)
			r16 = fma(r13, W[2][3], r15)
			r15 = (r9 + W[0][4])
			r9 = (r14 + W[1][4])
			r14 = fma(r13, W[3][3], r11)
			r11 = (r16 + W[2][4])
			r16 = (r15 * W[7][1])
			r5 = (r15 * W[6][1])
			r15 = (r14 + W[3][4])
			r14 = (r11 + 0)
			r11 = fma(r9, W[7][2], r16)
			r16 = fma(r9, W[6][2], r5)
			r9 = fma(r14, W[7][3], r11)
			r11 = fma(r14, W[6][3], r16)
			r14 = (r18 * W[11][1])
			r16 = (r18 * W[9][1])
			r5 = fma(r15, W[7][4], r9)
			r9 = (r18 * W[8][1])
			r18 = (1.0 / r5)
			r5 = fma(r7, W[11][2], r14)
			r14 = fma(r15, W[6][4], r11)
			r15 = fma(r7, W[9][2], r16)
			r16 = fma(r7, W[8][2], r9)
			r9 = fma(r13, W[11][3], r5)
			r5 = fma(r13, W[9][3], r15)
			r15 = fma(r13, W[8][3], r16)
			r16 = (r14 * r18)
			r18 = (r9 + W[11][4])
			r3 = r18
			r9 = (r5 + W[9][4])
			r5 = (r16 * r18)
			r16 = (r15 + W[8][4])
			r2 = r16
			r4 = r9
			r1 = r5
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

