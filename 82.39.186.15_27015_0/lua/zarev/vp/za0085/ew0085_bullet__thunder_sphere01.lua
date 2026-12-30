-- oink.industries
-- lua source: lua/zarev/vp/za0085/ew0085_bullet__thunder_sphere01.lua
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
			r4 = (r1 + D[2][4])
			r5 = A.RandomAttr[3]
			r6 = A.ScaleAttr[4]
			r7 = A.ScaleAttr[1]
			r8 = A.ScaleAttr[2]
			r9 = A.ScaleAttr[3]
			r10 = A.LocalVecAttr[1]
			r11 = A.LocalVecAttr[2]
			r12 = A.LocalVecAttr[3]
			r13 = (r2 * 2.0)
			r14 = (r3 * 2.0)
			r15 = floor(r13)
			r13 = (r4 * r4)
			r16 = floor(r14)
			r14 = (r5 * 2.0)
			r17 = floor(r14)
			r14 = (r3 + r5)
			r18 = (r2 + r3)
			r19 = (r2 + r5)
			r20 = (r13 * 0)
			r13 = mn(0.0, r2)
			r21 = fma(r14, 0.5, (-0.5))
			r14 = A.LocalPosAttr[1]
			r22 = A.LocalPosAttr[2]
			r23 = A.LocalPosAttr[3]
			r24 = fma(r18, 0.5, (-0.5))
			r18 = fma(r19, 0.5, (-0.5))
			r19 = (r13 + (-0.0))
			r13 = clamp(r19, 0.0, 1.0)
			r19 = (r20 * 0.5)
			r25 = (r19 * 0)
			r19 = (r20 * 0.5)
			r26 = (r19 * (-1))
			r19 = (r20 * 0.5)
			r20 = (r19 * 0)
			r19 = fma(r4, r10, r25)
			r10 = fma(r4, r11, r26)
			r26 = (r13 + r7)
			r13 = (r17 < 0.0)
			r7 = (r13 and 1.0 or 0.0)
			r13 = fma(r4, r12, r20)
			r12 = (r15 > 0.0)
			r20 = (r12 and 1.0 or 0.0)
			r12 = fma(r19, r6, r14)
			r14 = (r17 > 0.0)
			r17 = (r14 and 1.0 or 0.0)
			r14 = fma(r10, r6, r22)
			r22 = (r15 < 0.0)
			r15 = (r22 and 1.0 or 0.0)
			r22 = fma(r13, r6, r23)
			r23 = (r16 < 0.0)
			r13 = (r23 and 1.0 or 0.0)
			r23 = (r12 * D[5][1])
			r6 = (r12 * D[4][1])
			r10 = (r12 * D[6][1])
			r12 = (r16 > 0.0)
			r16 = (r12 and 1.0 or 0.0)
			r12 = (r1 * (-0.074000599547213899))
			r1 = fma(r14, D[5][2], r23)
			r23 = fma(r14, D[4][2], r6)
			r6 = fma(r14, D[6][2], r10)
			r10 = (0.0 - r13)
			r13 = (r10 + r16)
			r16 = (0.0 - r15)
			r15 = (r16 + r20)
			r20 = (0.0 - r7)
			r7 = (r20 + r17)
			r20 = fma(r22, D[5][3], r1)
			r1 = fma(r22, D[4][3], r23)
			r23 = fma(r22, D[6][3], r6)
			r6 = (r13 * 0)
			r13 = A.InitRotateAttr[1]
			r22 = A.InitRotateAttr[2]
			r17 = A.InitRotateAttr[3]
			r16 = exp2(r12)
			K[23] = (r1 + D[4][4])
			r1 = (r18 * 0)
			r18 = (r24 * 0)
			K[25] = (r20 + D[5][4])
			r20 = (r21 * 0)
			r21 = (r15 * 0)
			r15 = (0.0 - K[23])
			r24 = (r15 + W[17][1])
			r15 = (r7 * 1)
			r7 = fma(r1, 2.0, 0)
			r1 = fma(r18, 2.0, 0)
			K[20] = (r23 + D[6][4])
			r23 = (0.0 - K[25])
			r18 = (r23 + W[17][2])
			r23 = (r24 * r24)
			r12 = fma(r16, (-19.999995231629555), 19.999995231629555)
			r16 = fma(r20, 2.0, 0.034906584769487381)
			r20 = (r1 * r6)
			r10 = (0.0 - K[20])
			r14 = (r10 + W[17][3])
			r10 = fma(r18, r18, r23)
			r23 = (r6 * r13)
			r6 = (r21 * r17)
			r19 = fma(r20, (-2.0), r1)
			r20 = (r2 + (-0.5))
			r2 = (r7 * r21)
			r21 = fma(r14, r14, r10)
			r10 = fma(r23, (-2.0), r13)
			r13 = rsq(r21)
			r21 = (r15 * r22)
			r23 = (r16 * r15)
			r15 = fma(r6, (-2.0), r17)
			r17 = (r5 + (-0.5))
			r5 = fma(r2, (-2.0), r7)
			r2 = fma(r20, 0, r10)
			r10 = fma(r21, (-2.0), r22)
			r22 = (r3 + (-0.5))
			r3 = fma(r23, (-2.0), r16)
			r23 = fma(r17, 0, r15)
			r15 = (r9 * 1)
			r9 = (r8 * 1)
			K[28] = (r14 * r13)
			r14 = fma(r22, 0, r10)
			K[8] = (r24 * r13)
			K[27] = (r18 * r13)
			r13 = fma(r5, r12, r23)
			r5 = fma(r19, r12, r2)
			r2 = (0.0 - W[1][2])
			r19 = (K[28] * r2)
			r2 = fma(r3, r12, r14)
			r12 = (0.0 - W[1][3])
			r3 = (K[8] * r12)
			r12 = (0.0 - W[1][1])
			r14 = (K[27] * r12)
			K[29] = (r9 * D[3][3])
			r9 = (0.0 - W[1][3])
			r12 = (0.0 - r19)
			r19 = fma(K[27], r9, r12)
			r12 = cos(r13)
			r9 = (0.0 - W[1][1])
			r23 = (0.0 - r3)
			r3 = fma(K[28], r9, r23)
			r23 = cos(r5)
			r9 = sin(r5)
			r5 = (r26 * 1)
			r26 = cos(r2)
			r18 = (r19 * r19)
			r24 = sin(r2)
			K[17] = (r15 * D[3][4])
			r15 = sin(r13)
			r13 = (0.0 - W[1][2])
			r2 = (0.0 - r14)
			r14 = fma(K[8], r13, r2)
			K[13] = (r5 * D[3][2])
			r5 = fma(r3, r3, r18)
			r18 = fma(r14, r14, r5)
			r5 = (r23 * r26)
			r13 = rsq(r18)
			r18 = (r9 * r26)
			K[30] = (r12 * r26)
			K[7] = (0.0 - r15)
			K[9] = (r12 * r23)
			r26 = (r9 * r24)
			K[19] = (r12 * r9)
			r9 = (r23 * r24)
			K[21] = (r12 * r24)
			K[24] = fma(r15, r5, r26)
			K[26] = (r3 * r13)
			r3 = (0.0 - r9)
			K[15] = fma(r15, r18, r3)
			r3 = (0.0 - r18)
			K[14] = fma(r15, r9, r3)
			K[12] = (r14 * r13)
			K[11] = (r19 * r13)
			r13 = (K[28] * K[26])
			K[18] = fma(r15, r26, r5)
			r5 = (K[8] * K[12])
			r26 = (0.0 - r13)
			K[16] = fma(K[27], K[12], r26)
			r26 = (K[27] * K[11])
			r13 = (0.0 - r5)
			K[22] = fma(K[28], K[11], r13)
			r13 = (0.0 - r26)
			K[10] = fma(K[8], K[26], r13)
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
			r6 = (K[29] * r5)
			r5 = (K[17] * r7)
			r7 = (K[13] * r8)
			r8 = (r6 * K[7])
			r9 = fma(r7, K[30], r8)
			r8 = (r6 * K[9])
			r10 = (r6 * K[19])
			r6 = fma(K[21], r5, r9)
			r9 = fma(r7, K[24], r8)
			r8 = fma(r7, K[15], r10)
			r10 = fma(K[14], r5, r9)
			r9 = (K[11] * r6)
			r7 = (K[12] * r6)
			r11 = fma(r5, K[18], r8)
			r5 = (K[26] * r6)
			r6 = fma(K[16], r10, r9)
			r9 = fma(K[22], r10, r5)
			r5 = fma(K[8], r11, r6)
			r6 = fma(K[10], r10, r7)
			r7 = fma(K[27], r11, r9)
			r9 = (0.0 + r5)
			r5 = fma(K[28], r11, r6)
			r6 = (0.0 + r7)
			r7 = (K[23] + r9)
			r9 = (0.0 + r5)
			r5 = (K[25] + r6)
			r6 = (r7 * W[0][1])
			r11 = (r7 * W[1][1])
			r10 = (r7 * W[2][1])
			r8 = (K[20] + r9)
			r9 = fma(r5, W[0][2], r6)
			r6 = fma(r5, W[1][2], r11)
			r11 = fma(r5, W[2][2], r10)
			r10 = (r7 * W[3][1])
			r12 = fma(r8, W[0][3], r9)
			r9 = fma(r8, W[1][3], r6)
			r6 = fma(r8, W[2][3], r11)
			r11 = (r12 + W[0][4])
			r12 = fma(r5, W[3][2], r10)
			r10 = (r9 + W[1][4])
			r9 = (r6 + W[2][4])
			r6 = (r11 * W[7][1])
			r13 = fma(r8, W[3][3], r12)
			r12 = (r11 * W[6][1])
			r11 = (r9 + 0.10000000149011612)
			r9 = (r7 * W[9][1])
			r14 = fma(r10, W[7][2], r6)
			r6 = (r13 + W[3][4])
			r13 = fma(r10, W[6][2], r12)
			r10 = (r7 * W[11][1])
			r12 = (r7 * W[8][1])
			r7 = fma(r5, W[9][2], r9)
			r9 = fma(r11, W[7][3], r14)
			r14 = fma(r11, W[6][3], r13)
			r11 = fma(r5, W[11][2], r10)
			r10 = fma(r5, W[8][2], r12)
			r5 = fma(r8, W[9][3], r7)
			r7 = fma(r6, W[7][4], r9)
			r9 = (1.0 / r7)
			r7 = fma(r6, W[6][4], r14)
			r14 = fma(r8, W[11][3], r11)
			r11 = fma(r8, W[8][3], r10)
			r8 = (r5 + W[9][4])
			r5 = (r14 + W[11][4])
			r14 = (r11 + W[8][4])
			r11 = (r7 * r9)
			r9 = (r11 * r5)
			r4 = r14
			r3 = r8
			r1 = r9
			r2 = r5
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

