-- oink.industries
-- lua source: lua/zarev/vp/za0464/ew0464_shot__ring01.lua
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
local sin = H.sin
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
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
		r2 = r3
		if K[5] then
			r2 = W[18][2]
		end
		if K[5] then
			r3 = (r2 * 5.0)
			K[4] = f2i(r3)
		end
		if (not K[6]) then
		else
			r3 = A.RandomAttr[1]
			r2 = A.RandomAttr[2]
			r4 = A.RandomAttr[3]
			r5 = A.ScaleAttr[4]
			r6 = (r1 + D[2][4])
			r7 = (r3 * 1)
			r8 = (r1 + 0)
			r9 = fma(r8, 0.050000000000000003, r7)
			r8 = A.ScaleAttr[1]
			r7 = A.ScaleAttr[2]
			r10 = (r4 * 2.0)
			r11 = floor(r10)
			r10 = (r2 * 2.0)
			r12 = floor(r10)
			r10 = floor(r9)
			r13 = mn(0.0, r3)
			r14 = (r13 + (-0.0))
			r13 = clamp(r14, 0.0, 1.0)
			r14 = (r3 + r4)
			r15 = (r3 * 2.0)
			r16 = (r11 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = floor(r15)
			r15 = (r11 > 0.0)
			r11 = (r15 and 1.0 or 0.0)
			r15 = (r2 + r4)
			r18 = (r13 + r8)
			r8 = (r3 + r2)
			r13 = (0.0 - r17)
			r17 = (r13 + r11)
			r11 = (r12 < 0.0)
			r13 = (r11 and 1.0 or 0.0)
			r11 = (0.0 - r10)
			r10 = (r9 + r11)
			r11 = (r12 > 0.0)
			r12 = (r11 and 1.0 or 0.0)
			r11 = (r9 * 6.28318548)
			r9 = fma(r15, 0.5, (-0.5))
			r15 = fma(r8, 0.5, (-0.5))
			r8 = (r17 * 0)
			r17 = (0.0 - r13)
			r13 = (r17 + r12)
			r12 = fma(r14, 0.5, (-0.5))
			r14 = (r16 < 0.0)
			r17 = (r14 and 1.0 or 0.0)
			r14 = (r9 * 0)
			r9 = (r15 * 0)
			r15 = cos(r11)
			r11 = (r16 > 0.0)
			r16 = (r11 and 1.0 or 0.0)
			r11 = fma(r14, 2.0, 0)
			r14 = (r13 * 0)
			r13 = fma(r9, 2.0, 0)
			r9 = (0.0 - r17)
			r17 = (r9 + r16)
			r16 = A.InitRotateAttr[1]
			r9 = A.InitRotateAttr[2]
			r19 = A.InitRotateAttr[3]
			r20 = (r11 * r8)
			r21 = (r10 >= 0.5)
			r22 = (r21 and 1.0 or 0.0)
			r21 = (r13 * r14)
			r23 = fma(r15, 0.5, 0.5)
			K[20] = (r12 * 0)
			r12 = fma(r10, (-0.10000000149011612), 1.0)
			r10 = (r17 * 1)
			r17 = fma(r22, (-0.10000000149011612), 0.10000000149011612)
			r22 = fma(r21, (-2.0), r13)
			r21 = fma(r23, (-0.10000000149011612), 1.0)
			r23 = A.LocalVecAttr[1]
			r13 = A.LocalVecAttr[2]
			r15 = A.LocalVecAttr[3]
			r24 = fma(r20, (-2.0), r11)
			r20 = A.LocalPosAttr[1]
			r11 = A.LocalPosAttr[2]
			r25 = A.LocalPosAttr[3]
			r26 = fma(K[20], 2.0, 0.17453292012214661)
			r27 = (r6 * r6)
			K[14] = (r26 * r10)
			r28 = (r14 * r16)
			r14 = (r10 * r19)
			r10 = (r27 * 0)
			r27 = (r8 * r9)
			r8 = fma(K[14], (-2.0), r26)
			r26 = fma(r28, (-2.0), r16)
			r16 = fma(r14, (-2.0), r19)
			r14 = (r10 * 0.5)
			r19 = (r14 * 0)
			r14 = (r10 * 0.5)
			r28 = (r14 * (-1))
			r14 = fma(r27, (-2.0), r9)
			r9 = (r10 * 0.5)
			r10 = (r9 * 0)
			r9 = (r21 * 1)
			r21 = abs(r12)
			r12 = (r21 + (-0.0))
			r21 = (0.0 - r17)
			r17 = (r21 + 1.0)
			r21 = (r3 + (-0.5))
			r3 = fma(r6, r23, r19)
			r23 = (r2 + (-0.5))
			r2 = fma(r6, r13, r28)
			r13 = fma(0, r12, r9)
			r9 = abs(r17)
			r17 = (r9 + (-0.0))
			r9 = fma(r21, 0, r26)
			r21 = fma(r3, r5, r20)
			r3 = (r4 + (-0.5))
			r4 = fma(r6, r15, r10)
			r15 = fma(0, r17, r13)
			r17 = fma(r22, r1, r9)
			r22 = fma(r23, 0, r14)
			r23 = (r21 * D[5][1])
			r14 = (r21 * D[6][1])
			r9 = fma(r2, r5, r11)
			r11 = (r15 * D[3][3])
			r2 = (r21 * D[4][1])
			r21 = fma(r3, 6.2831854820251465, r16)
			r16 = fma(r24, r1, r22)
			r24 = fma(r4, r5, r25)
			r25 = (r11 * 1.2000000476837158)
			r11 = fma(r9, D[4][2], r2)
			r2 = fma(r8, r1, r21)
			r1 = fma(r9, D[5][2], r23)
			r23 = fma(r9, D[6][2], r14)
			K[12] = (r25 * r7)
			r7 = cos(r17)
			r25 = sin(r17)
			r17 = fma(r24, D[4][3], r11)
			r11 = sin(r16)
			r9 = cos(r16)
			r16 = (r15 * D[3][2])
			r15 = cos(r2)
			r14 = fma(r24, D[5][3], r1)
			r1 = sin(r2)
			K[18] = (r17 + D[4][4])
			r17 = (r16 * 1.2000000476837158)
			r16 = fma(r24, D[6][3], r23)
			K[21] = (r14 + D[5][4])
			r14 = (K[18] * W[11][1])
			r23 = (K[18] * W[10][1])
			K[17] = (r17 * r18)
			r18 = (r7 * r11)
			r17 = (r25 * r11)
			r11 = (r25 * r9)
			K[16] = (r15 * r25)
			K[13] = (r15 * r7)
			r25 = (r7 * r9)
			K[11] = (r15 * r9)
			K[15] = (r16 + D[6][4])
			r16 = fma(K[21], W[11][2], r14)
			r14 = fma(K[21], W[10][2], r23)
			K[8] = (0.0 - r1)
			K[7] = fma(r1, r25, r17)
			r25 = fma(K[15], W[11][3], r16)
			r16 = fma(K[15], W[10][3], r14)
			r14 = (0.0 - r18)
			K[19] = fma(r1, r11, r14)
			r14 = (r25 + W[11][4])
			r25 = (r16 + W[10][4])
			r16 = fma(0.0, r25, r14)
			r11 = fma(0.0, r14, r25)
			r14 = (1.0 / r16)
			r16 = (r11 * r14)
			r11 = (0.0 - W[18][2])
			r14 = fma(r16, W[18][4], r11)
			r16 = (1.0 / r14)
			r14 = (0.0 - W[18][3])
			r11 = fma(r16, r14, (-0.10000000149011612))
			r14 = (r11 * 0.7142857150459776)
			r11 = clamp(r14, 0.0, 1.0)
			K[10] = (r11 <= 0.0)
			if (not K[10]) then
			else
				K[9] = (W[18][2] * 5.0)
			end
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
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
			r6 = K[20]
			if r7 then
				r6 = 0.5
			end
			r8 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			r7 = K[14]
			if r5 then
				r7 = 0.5
			end
			r6 = r7
			if (not r5) then
				r6 = (-0.5)
			end
			r5 = fma(0.5, 0, r6)
			r6 = (K[12] * r5)
			r5 = fma(0.5, 0, r8)
			r8 = (K[17] * r5)
			r5 = (r6 * K[8])
			r7 = (r6 * K[13])
			r9 = fma(r8, K[11], r5)
			r5 = (r6 * K[16])
			r6 = fma(r8, K[7], r7)
			r7 = (0.0 + r9)
			r9 = fma(r8, K[19], r5)
			r5 = (0.0 + r6)
			r6 = (r7 * W[12][1])
			r8 = (r7 * W[14][1])
			r10 = (r7 * W[13][1])
			r7 = (0.0 + r9)
			r9 = fma(r5, W[12][2], r6)
			r6 = fma(r5, W[14][2], r8)
			r8 = fma(r5, W[13][2], r10)
			r10 = fma(r7, W[12][3], r9)
			r9 = fma(r7, W[13][3], r8)
			r8 = fma(r7, W[14][3], r6)
			r6 = (r10 + W[12][4])
			r10 = (r9 + W[13][4])
			r9 = (r8 + W[14][4])
			r8 = (K[18] + r6)
			r6 = (K[21] + r10)
			r10 = (K[15] + r9)
			r9 = (r8 * W[9][1])
			r7 = (r8 * W[8][1])
			r5 = fma(r6, W[9][2], r9)
			r9 = (r8 * W[10][1])
			r11 = fma(r6, W[8][2], r7)
			r7 = fma(r10, W[9][3], r5)
			r5 = fma(r6, W[10][2], r9)
			r9 = fma(r10, W[8][3], r11)
			r11 = (r7 + W[9][4])
			r7 = (r8 * W[11][1])
			r8 = fma(r10, W[10][3], r5)
			r5 = (r9 + W[8][4])
			r9 = fma(r6, W[11][2], r7)
			r6 = (r8 + W[10][4])
			r8 = fma(r10, W[11][3], r9)
			r9 = (r8 + W[11][4])
			r2 = r5
			r4 = r11
			r1 = r6
			r3 = r9
			if (not K[10]) then
			else
				r1 = K[9]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

