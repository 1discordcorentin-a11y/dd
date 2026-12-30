-- oink.industries
-- lua source: lua/zarev/vp/za0396/ew0396_charge__aura01.lua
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
			r3 = A.ScaleAttr[1]
			r4 = mn(0.0, r2)
			r5 = (r4 + (-0.0))
			r4 = clamp(r5, 0.0, 1.0)
			r5 = (r4 + r3)
			r4 = (r2 * 0)
			r3 = fma(r4, 200, r1)
			r4 = (r3 * 0.0050000000000000001)
			r3 = floor(r4)
			r6 = (0.0 - r3)
			r3 = (r4 + r6)
			r4 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r7 = A.ScaleAttr[2]
			r8 = A.ScaleAttr[3]
			r9 = (r2 + r4)
			r10 = (r4 + r6)
			r11 = (r2 + r6)
			r12 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = fma(r11, 0.5, (-0.5))
			r11 = (r2 * 2.0)
			r13 = floor(r11)
			r11 = (r4 * 2.0)
			r14 = (r3 + 0)
			r15 = floor(r11)
			r11 = (r6 * 2.0)
			r16 = (r13 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = floor(r11)
			r11 = (r9 * 0)
			r9 = (r13 > 0.0)
			r13 = (r9 and 1.0 or 0.0)
			r9 = fma(r14, 0.66666662527455389, 0)
			r18 = (r12 * 0)
			r12 = (r10 * 0)
			r10 = fma(r11, 2.0, 0.01745329238474369)
			r11 = (0.0 - r17)
			r17 = (r11 + r13)
			r13 = fma(r14, 0.66666662527455389, 0)
			r11 = (r16 < 0.0)
			r19 = (r11 and 1.0 or 0.0)
			r11 = fma(r14, 0.66666662527455389, 0)
			r14 = (r16 > 0.0)
			r16 = (r14 and 1.0 or 0.0)
			r14 = fma(r18, 2.0, 0)
			r18 = (r15 < 0.0)
			r20 = (r18 and 1.0 or 0.0)
			r18 = fma(r12, 2.0, 0)
			r12 = (r15 > 0.0)
			r15 = (r12 and 1.0 or 0.0)
			r12 = (r3 + (-0.090000003576278687))
			r21 = (0.0 - r19)
			r19 = (r21 + r16)
			r16 = (0.0 - r20)
			r20 = (r16 + r15)
			r16 = (r3 >= 0)
			r15 = (r16 and 1.0 or 0.0)
			r16 = (r3 >= 0.090000003576278687)
			r21 = (r16 and 1.0 or 0.0)
			r16 = fma(15.666666066481032, r12, 0.059999998658895493)
			r22 = fma(15.666666066481032, r12, 0.059999998658895493)
			r23 = fma(15.666666066481032, r12, 0.059999998658895493)
			r12 = fma(r15, 0, 0)
			r24 = (0.0 - r21)
			r25 = fma(r15, r24, r15)
			r24 = fma(r15, 0, 0)
			r26 = (r3 >= 0.15000000596046448)
			r3 = (r26 and 1.0 or 0.0)
			r26 = fma(r15, 0, 0)
			r15 = fma(r9, r25, r12)
			r9 = fma(r13, r25, r24)
			r24 = (0.0 - r3)
			r13 = fma(r21, r24, r21)
			r24 = (r19 * 1)
			r19 = fma(r11, r25, r26)
			r26 = (r20 * 0)
			r20 = fma(r22, r13, r9)
			r22 = fma(r23, r13, r19)
			r23 = (r17 * 0)
			r17 = (r14 * r26)
			r19 = fma(r16, r13, r15)
			r16 = A.InitRotateAttr[1]
			r15 = A.InitRotateAttr[2]
			r13 = A.InitRotateAttr[3]
			r9 = fma(r17, (-2.0), r14)
			r14 = fma(r3, 1, r20)
			r20 = (r18 * r23)
			r17 = fma(r20, (-2.0), r18)
			r18 = fma(r3, 1, r19)
			r19 = fma(r3, 1, r22)
			r22 = (r26 * r16)
			r26 = (r24 * r15)
			r3 = (r23 * r13)
			r23 = (r10 * r24)
			r24 = (r1 + D[2][4])
			r20 = fma(r22, (-2.0), r16)
			r22 = fma(r26, (-2.0), r15)
			r26 = fma(r3, (-2.0), r13)
			r3 = A.LocalVecAttr[1]
			r13 = A.LocalVecAttr[2]
			r15 = A.LocalVecAttr[3]
			r16 = fma(r23, (-2.0), r10)
			r10 = (r24 * r24)
			r23 = (r10 * 0)
			r10 = (r23 * 0.5)
			r25 = (r10 * 0)
			r10 = (r23 * 0.5)
			r11 = (r10 * (-1))
			r10 = (r23 * 0.5)
			r23 = (r10 * 0)
			r10 = (r5 * r18)
			r18 = A.ScaleAttr[4]
			r5 = (r14 * r7)
			r14 = (r4 + (-0.5))
			r4 = A.LocalPosAttr[1]
			r7 = A.LocalPosAttr[2]
			r21 = A.LocalPosAttr[3]
			r12 = (r19 * r8)
			r8 = (r6 + (-0.5))
			r6 = (r2 + (-0.5))
			r2 = fma(r24, r3, r25)
			r25 = fma(r24, r13, r11)
			r11 = fma(r24, r15, r23)
			r24 = fma(r14, 0, r22)
			r14 = fma(r8, 0, r26)
			r8 = fma(r6, 0, r20)
			K[7] = (r5 * D[3][3])
			r5 = fma(r16, r1, r24)
			r24 = fma(r17, r1, r14)
			r17 = fma(r9, r1, r8)
			r9 = fma(r2, r18, r4)
			K[25] = (r10 * D[3][2])
			K[23] = (r12 * D[3][4])
			r12 = fma(r25, r18, r7)
			r25 = fma(r11, r18, r21)
			r11 = (r9 * D[4][1])
			r21 = cos(r24)
			r18 = (r9 * D[6][1])
			r7 = cos(r17)
			r10 = (r9 * D[5][1])
			r9 = sin(r17)
			r17 = sin(r5)
			r4 = cos(r5)
			r5 = fma(r12, D[4][2], r11)
			r11 = sin(r24)
			r24 = fma(r12, D[6][2], r18)
			r18 = fma(r12, D[5][2], r10)
			r12 = fma(r25, D[4][3], r5)
			K[19] = (r21 * r7)
			K[20] = (r21 * r9)
			r5 = (r7 * r17)
			r10 = (r9 * r4)
			r2 = (r7 * r4)
			r7 = (r9 * r17)
			K[21] = (r21 * r4)
			K[32] = (r21 * r17)
			r17 = fma(r25, D[6][3], r24)
			r24 = fma(r25, D[5][3], r18)
			r18 = (0.0 - r5)
			K[27] = fma(r11, r10, r18)
			r18 = (0.0 - r10)
			K[28] = fma(r11, r5, r18)
			K[14] = fma(r11, r2, r7)
			K[30] = fma(r11, r7, r2)
			K[31] = (0.0 - r11)
			K[22] = (r12 + D[4][4])
			K[18] = (r24 + D[5][4])
			r24 = (0.0 - K[22])
			r12 = (r24 + W[17][1])
			r24 = (K[22] * W[11][1])
			r11 = (K[22] * W[10][1])
			K[11] = (r17 + D[6][4])
			r17 = (0.0 - K[18])
			r2 = (r17 + W[17][2])
			r17 = (r12 * r12)
			r7 = fma(K[18], W[11][2], r24)
			r24 = fma(K[18], W[10][2], r11)
			r11 = (0.0 - K[11])
			r18 = (r11 + W[17][3])
			r11 = fma(r2, r2, r17)
			r17 = fma(K[11], W[11][3], r7)
			r7 = fma(K[11], W[10][3], r24)
			r24 = fma(r18, r18, r11)
			r11 = rsq(r24)
			r24 = (r17 + W[11][4])
			r17 = (r7 + W[10][4])
			r7 = fma(0.0, r24, r17)
			r5 = fma(0.0, r17, r24)
			r24 = (1.0 / r5)
			K[17] = (r18 * r11)
			K[10] = (r12 * r11)
			K[15] = (r2 * r11)
			r2 = (0.0 - W[1][2])
			r11 = (K[17] * r2)
			r2 = (0.0 - W[1][3])
			r12 = (K[10] * r2)
			r2 = (0.0 - W[1][3])
			r18 = (0.0 - r11)
			r11 = fma(K[15], r2, r18)
			r2 = (r7 * r24)
			r24 = (0.0 - W[1][1])
			r7 = (K[15] * r24)
			r24 = (0.0 - W[1][1])
			r18 = (0.0 - r12)
			r12 = fma(K[17], r24, r18)
			r24 = (r11 * r11)
			r18 = (0.0 - W[1][2])
			r5 = (0.0 - r7)
			r7 = fma(K[10], r18, r5)
			r18 = fma(r12, r12, r24)
			r24 = fma(r7, r7, r18)
			r18 = rsq(r24)
			r24 = (0.0 - W[18][2])
			r5 = fma(r2, W[18][4], r24)
			r24 = (1.0 / r5)
			K[24] = (r12 * r18)
			K[26] = (r11 * r18)
			K[29] = (r7 * r18)
			r18 = (K[17] * K[24])
			r7 = (K[15] * K[26])
			r11 = (K[10] * K[29])
			r12 = (0.0 - r18)
			K[16] = fma(K[15], K[29], r12)
			r12 = (0.0 - r7)
			K[12] = fma(K[10], K[24], r12)
			r12 = (0.0 - r11)
			K[13] = fma(K[17], K[26], r12)
			r12 = (0.0 - W[18][3])
			r11 = fma(r24, r12, (-0.10000000149011612))
			r24 = (r11 * 1.1111111129507607)
			r11 = clamp(r24, 0.0, 1.0)
			K[9] = (r11 <= 0.0)
			if (not K[9]) then
			else
				K[8] = (W[18][2] * 5.0)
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
			r6 = (K[7] * r5)
			r5 = (K[25] * r8)
			r8 = (K[23] * r7)
			r7 = (r6 * K[31])
			r9 = (r6 * K[19])
			r10 = (r6 * K[20])
			r6 = fma(r5, K[21], r7)
			r7 = fma(r5, K[14], r9)
			r9 = fma(r5, K[27], r10)
			r5 = fma(K[32], r8, r6)
			r6 = fma(K[28], r8, r7)
			r7 = fma(r8, K[30], r9)
			r9 = (K[29] * r5)
			r8 = (K[26] * r5)
			r10 = (K[24] * r5)
			r5 = fma(K[16], r6, r8)
			r8 = fma(K[12], r6, r9)
			r9 = fma(K[13], r6, r10)
			r6 = fma(K[10], r7, r5)
			r5 = fma(K[17], r7, r8)
			r8 = fma(K[15], r7, r9)
			r7 = (0.0 + r6)
			r6 = (0.0 + r5)
			r5 = (0.0 + r8)
			r8 = (K[22] + r7)
			r7 = (K[11] + r6)
			r6 = (K[18] + r5)
			r5 = (r8 * W[10][1])
			r9 = (r8 * W[11][1])
			r10 = (r8 * W[9][1])
			r11 = (r8 * W[8][1])
			r8 = fma(r6, W[10][2], r5)
			r5 = fma(r6, W[11][2], r9)
			r9 = fma(r6, W[9][2], r10)
			r10 = fma(r6, W[8][2], r11)
			r11 = fma(r7, W[10][3], r8)
			r8 = fma(r7, W[11][3], r5)
			r5 = fma(r7, W[9][3], r9)
			r9 = fma(r7, W[8][3], r10)
			r10 = (r11 + W[10][4])
			r11 = (r8 + W[11][4])
			r8 = (r5 + W[9][4])
			r5 = (r9 + W[8][4])
			r3 = r5
			r4 = r8
			r1 = r10
			r2 = r11
			if (not K[9]) then
			else
				r1 = K[8]
				r3 = 0
				r4 = 0
			end
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

