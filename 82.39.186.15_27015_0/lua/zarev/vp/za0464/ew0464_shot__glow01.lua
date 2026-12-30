-- oink.industries
-- lua source: lua/zarev/vp/za0464/ew0464_shot__glow01.lua
local H = ...
local abs = H.abs
local band = H.band
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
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
			r5 = A.ScaleAttr[4]
			r6 = (r2 * 2.0)
			r7 = floor(r6)
			r6 = (r4 * 2.0)
			r8 = floor(r6)
			r6 = (r2 * 0)
			r9 = (r1 + 0)
			r10 = mn(0.0, r2)
			r11 = fma(r9, 0.050000000000000003, r6)
			r9 = A.ScaleAttr[1]
			r6 = A.ScaleAttr[2]
			r12 = (r3 * 2.0)
			r13 = floor(r12)
			r12 = (r10 + (-0.0))
			r10 = clamp(r12, 0.0, 1.0)
			r12 = (r8 < 0.0)
			r14 = (r12 and 1.0 or 0.0)
			r12 = (r1 + D[2][4])
			r15 = (r8 > 0.0)
			r8 = (r15 and 1.0 or 0.0)
			r15 = (r7 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = (r7 > 0.0)
			r7 = (r15 and 1.0 or 0.0)
			r15 = (r13 < 0.0)
			r17 = (r15 and 1.0 or 0.0)
			r15 = (0.0 - r14)
			r14 = (r15 + r8)
			r15 = (r13 > 0.0)
			r13 = (r15 and 1.0 or 0.0)
			K[14] = (r2 + r4)
			r15 = (0.0 - r16)
			r16 = (r15 + r7)
			r15 = (r10 + r9)
			r9 = (0.0 - r17)
			r17 = (r9 + r13)
			r9 = (r3 + r4)
			r13 = (r2 + r3)
			r10 = fma(K[14], 0.5, (-0.5))
			r7 = fma(r9, 0.5, (-0.5))
			r9 = floor(r11)
			r8 = fma(r13, 0.5, (-0.5))
			r13 = (r10 * 0)
			r10 = (r7 * 0)
			r7 = (r8 * 0)
			r8 = (r11 * 6.28318548)
			r18 = fma(r10, 2.0, 0)
			r10 = (0.0 - r9)
			r9 = (r11 + r10)
			r10 = fma(r13, 2.0, 0)
			r13 = (r14 * 0)
			r14 = cos(r8)
			r8 = (r16 * 0)
			r16 = (r17 * 0)
			r17 = A.InitRotateAttr[1]
			r11 = A.InitRotateAttr[2]
			r19 = A.InitRotateAttr[3]
			r20 = fma(r7, 2.0, 0)
			r7 = (r9 >= 0.5)
			r21 = (r7 and 1.0 or 0.0)
			r7 = fma(r14, 0.5, 0.5)
			r14 = fma(r7, (-0.10000000149011612), 1.0)
			r7 = (r20 * r16)
			r22 = fma(r21, (-0.10000000149011612), 0.10000000149011612)
			r21 = (r18 * r13)
			r23 = fma(r9, (-0.10000000149011612), 1.0)
			r9 = fma(r7, (-2.0), r20)
			r7 = (r10 * r8)
			r20 = fma(r21, (-2.0), r18)
			r21 = (r13 * r11)
			r13 = fma(r7, (-2.0), r10)
			r7 = (r8 * r19)
			r8 = (r16 * r17)
			r16 = fma(r21, (-2.0), r11)
			r11 = fma(r8, (-2.0), r17)
			r8 = A.LocalVecAttr[1]
			r17 = A.LocalVecAttr[2]
			r21 = A.LocalVecAttr[3]
			r10 = (r12 * r12)
			r18 = A.LocalPosAttr[1]
			r24 = A.LocalPosAttr[2]
			r25 = A.LocalPosAttr[3]
			r26 = fma(r7, (-2.0), r19)
			r7 = (r10 * 0)
			r10 = (r4 + (-0.5))
			r4 = (r7 * 0.5)
			r19 = (r4 * 0)
			r4 = (r7 * 0.5)
			r27 = (r4 * (-1))
			r4 = (r7 * 0.5)
			r7 = (r4 * 0)
			r4 = fma(r12, r8, r19)
			r8 = fma(r10, 0, r26)
			r10 = (r2 + (-0.5))
			r2 = fma(r12, r17, r27)
			r27 = (r14 * 1)
			r14 = fma(r4, r5, r18)
			r4 = fma(r10, 0, r11)
			r11 = fma(r12, r21, r7)
			r21 = fma(r2, r5, r24)
			r24 = (r14 * D[4][1])
			r2 = (r3 + (-0.5))
			r3 = abs(r23)
			r23 = (r3 + (-0.0))
			r3 = fma(r11, r5, r25)
			r5 = (r14 * D[5][1])
			r25 = fma(r21, D[4][2], r24)
			r24 = fma(r2, 0, r16)
			r2 = (r14 * D[6][1])
			r14 = (0.0 - r22)
			r22 = (r14 + 1.0)
			r14 = fma(0, r23, r27)
			r27 = fma(r21, D[5][2], r5)
			r5 = fma(r3, D[4][3], r25)
			r25 = fma(r20, r1, r24)
			r24 = fma(r21, D[6][2], r2)
			r2 = abs(r22)
			r22 = (r2 + (-0.0))
			r2 = fma(r13, r1, r8)
			r13 = fma(r3, D[5][3], r27)
			K[18] = (r5 + D[4][4])
			r5 = fma(r3, D[6][3], r24)
			r3 = fma(0, r22, r14)
			K[13] = (r13 + D[5][4])
			r13 = (0.0 - K[18])
			r14 = (r13 + W[17][1])
			r13 = cos(r2)
			K[21] = (r5 + D[6][4])
			r5 = (0.0 - K[13])
			r22 = (r5 + W[17][2])
			r5 = (r14 * r14)
			r24 = fma(r9, r1, r4)
			r4 = sin(r25)
			r9 = (0.0 - K[21])
			r1 = (r9 + W[17][3])
			r9 = cos(r25)
			r25 = fma(r22, r22, r5)
			r5 = (r3 * D[3][2])
			r27 = (r3 * D[3][3])
			r3 = cos(r24)
			r8 = sin(r24)
			r24 = sin(r2)
			r2 = fma(r1, r1, r25)
			r25 = (r5 * 1)
			r5 = rsq(r2)
			K[23] = (r13 * r9)
			r2 = (r27 * 1)
			K[7] = (r25 * r15)
			r15 = (r3 * r4)
			r25 = (r8 * r4)
			K[25] = (r2 * r6)
			r2 = (r8 * r9)
			K[27] = (r13 * r8)
			K[24] = (r1 * r5)
			K[9] = (r14 * r5)
			K[8] = (r22 * r5)
			r5 = (r3 * r9)
			r9 = (0.0 - W[1][2])
			r22 = (K[24] * r9)
			r9 = (0.0 - W[1][3])
			r14 = (K[9] * r9)
			K[12] = (r13 * r3)
			r13 = (0.0 - r15)
			K[17] = fma(r24, r2, r13)
			K[28] = fma(r24, r5, r25)
			r25 = (0.0 - W[1][3])
			r5 = (0.0 - r22)
			r22 = fma(K[8], r25, r5)
			K[19] = (0.0 - r24)
			r24 = (0.0 - W[1][1])
			r25 = (0.0 - r14)
			r14 = fma(K[24], r24, r25)
			r24 = (0.0 - W[1][1])
			r25 = (K[8] * r24)
			r24 = (r22 * r22)
			r5 = (0.0 - W[1][2])
			r2 = (0.0 - r25)
			r25 = fma(K[9], r5, r2)
			r2 = fma(r14, r14, r24)
			r24 = (K[18] * W[11][1])
			r5 = (K[18] * W[10][1])
			r13 = fma(r25, r25, r2)
			r2 = fma(K[13], W[11][2], r24)
			r24 = rsq(r13)
			r13 = fma(K[13], W[10][2], r5)
			r5 = fma(K[21], W[11][3], r2)
			r2 = fma(K[21], W[10][3], r13)
			r13 = (r5 + W[11][4])
			K[22] = (r14 * r24)
			r14 = (r2 + W[10][4])
			K[26] = (r25 * r24)
			K[29] = (r22 * r24)
			r22 = (K[24] * K[22])
			r24 = fma(0.0, r13, r14)
			r25 = fma(0.0, r14, r13)
			r13 = (1.0 / r25)
			r25 = (K[9] * K[26])
			r14 = (0.0 - r22)
			K[10] = fma(K[8], K[26], r14)
			r14 = (K[8] * K[29])
			r22 = (0.0 - r25)
			K[11] = fma(K[24], K[29], r22)
			r22 = (0.0 - r14)
			K[16] = fma(K[9], K[22], r22)
			r22 = (r24 * 0)
			r14 = (0.0 - r13)
			r25 = fma(r22, r14, 0)
			r22 = (0.0 - r25)
			r25 = (r24 + r22)
			r22 = (r13 * r25)
			r13 = (0.0 - W[18][2])
			r25 = fma(r22, W[18][4], r13)
			r22 = (1.0 / r25)
			r25 = (0.0 - W[18][3])
			r13 = fma(r22, r25, (-0.10000000149011612))
			r22 = (r13 * 0.7142857150459776)
			r13 = clamp(r22, 0.0, 1.0)
			K[15] = (r13 <= 0.0)
			if (not K[15]) then
			else
				K[20] = (W[18][2] * 5.0)
			end
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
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
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if (not r5) then
				r8 = (-0.5)
			end
			r5 = K[14]
			if r7 then
				r5 = 0.5
			end
			r6 = r5
			if (not r7) then
				r6 = (-0.5)
			end
			r7 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r8)
			r8 = (K[25] * r6)
			r6 = (r8 * K[19])
			r5 = (K[7] * r7)
			r7 = (r8 * K[12])
			r9 = (r8 * K[27])
			r8 = fma(r5, K[23], r6)
			r6 = fma(r5, K[28], r7)
			r7 = fma(r5, K[17], r9)
			r5 = (0.0 + r7)
			r7 = (0.0 + r8)
			r8 = (0.0 + r6)
			r6 = (K[29] * r7)
			r9 = (K[26] * r7)
			r10 = (K[22] * r7)
			r7 = fma(K[10], r8, r6)
			r6 = fma(K[11], r8, r10)
			r10 = fma(K[9], r5, r7)
			r7 = fma(K[16], r8, r9)
			r8 = fma(K[8], r5, r6)
			r6 = (0.0 + r10)
			r10 = fma(K[24], r5, r7)
			r5 = (0.0 + r8)
			r8 = (K[18] + r6)
			r6 = (0.0 + r10)
			r10 = (K[13] + r5)
			r5 = (r8 * W[0][1])
			r7 = (r8 * W[2][1])
			r9 = (K[21] + r6)
			r6 = (r8 * W[1][1])
			r11 = fma(r10, W[0][2], r5)
			r5 = fma(r10, W[2][2], r7)
			r7 = fma(r10, W[1][2], r6)
			r6 = fma(r9, W[0][3], r11)
			r11 = (r8 * W[3][1])
			r12 = fma(r9, W[2][3], r5)
			r5 = (r8 * W[9][1])
			r13 = fma(r9, W[1][3], r7)
			r7 = (r6 + W[0][4])
			r6 = fma(r10, W[3][2], r11)
			r11 = (r12 + W[2][4])
			r12 = (r13 + W[1][4])
			r13 = (r7 * W[7][1])
			r14 = fma(r9, W[3][3], r6)
			r6 = (r11 + 0)
			r11 = (r7 * W[6][1])
			r7 = fma(r10, W[9][2], r5)
			r5 = fma(r12, W[7][2], r13)
			r13 = (r14 + W[3][4])
			r14 = fma(r12, W[6][2], r11)
			r11 = (r8 * W[11][1])
			r12 = (r8 * W[8][1])
			r8 = fma(r6, W[7][3], r5)
			r5 = fma(r6, W[6][3], r14)
			r14 = fma(r10, W[11][2], r11)
			r11 = fma(r10, W[8][2], r12)
			r12 = fma(r9, W[9][3], r7)
			r7 = fma(r13, W[7][4], r8)
			r8 = (1.0 / r7)
			r7 = fma(r13, W[6][4], r5)
			r13 = fma(r9, W[11][3], r14)
			r14 = fma(r9, W[8][3], r11)
			r11 = (r12 + W[9][4])
			r12 = (r13 + W[11][4])
			r13 = (r7 * r8)
			r8 = (r14 + W[8][4])
			r14 = (r13 * r12)
			r2 = r8
			r4 = r11
			r1 = r14
			r3 = r12
			if (not K[15]) then
			else
				r1 = K[20]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

