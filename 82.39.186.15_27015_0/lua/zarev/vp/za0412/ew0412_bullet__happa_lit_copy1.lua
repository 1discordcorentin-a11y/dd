-- oink.industries
-- lua source: lua/zarev/vp/za0412/ew0412_bullet__happa_lit_copy1.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34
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
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r7 = A.LocalPosAttr[1]
			r8 = A.LocalPosAttr[2]
			r9 = A.LocalPosAttr[3]
			r10 = (r4 * 2.0)
			r11 = floor(r10)
			r10 = (r4 + r5)
			r12 = (r5 + r2)
			r13 = (r4 + r2)
			r14 = fma(r10, 0.5, (-0.5))
			r10 = fma(r12, 0.5, (-0.5))
			r12 = fma(r13, 0.5, (-0.5))
			r13 = (r7 * D[5][1])
			r15 = (r7 * D[6][1])
			r16 = (r7 * D[4][1])
			r7 = (r11 < 0.0)
			r17 = (r7 and 1.0 or 0.0)
			r7 = fma(r8, D[5][2], r13)
			r13 = fma(r8, D[6][2], r15)
			r15 = fma(r8, D[4][2], r16)
			r16 = fma(r9, D[5][3], r7)
			r7 = fma(r9, D[6][3], r13)
			r13 = fma(r9, D[4][3], r15)
			r15 = (r5 * 2.0)
			r9 = (r11 > 0.0)
			r11 = (r9 and 1.0 or 0.0)
			r9 = (0.0 - r17)
			r17 = (r9 + r11)
			r11 = floor(r15)
			r15 = (r3 + 0)
			r9 = fma(9.9999998509883898, r15, 0)
			r8 = fma(9.9999998509883898, r15, 0)
			r18 = fma(9.9999998509883898, r15, 0)
			r15 = (r3 >= 0)
			r19 = (r15 and 1.0 or 0.0)
			r15 = (r2 * 2.0)
			r20 = (r3 >= 0.10000000149011612)
			r21 = (r20 and 1.0 or 0.0)
			r20 = floor(r15)
			r15 = (r3 + (-0.89999997615814209))
			r22 = fma(r19, 0, 0)
			r23 = fma(r19, 0, 0)
			r24 = fma(r19, 0, 0)
			r25 = (0.0 - r21)
			r26 = fma(r19, r25, r19)
			r25 = (r3 + (-0.10000000149011612))
			r19 = fma(r15, (-9.9999976158147774), 1)
			r27 = fma(r15, (-9.9999976158147774), 1)
			r28 = fma(r15, (-9.9999976158147774), 1)
			r15 = fma(r8, r26, r23)
			r23 = A.InitRotateAttr[1]
			r8 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r30 = fma(r25, 0, 1)
			r31 = fma(r25, 0, 1)
			r32 = fma(r25, 0, 1)
			r25 = (r11 < 0.0)
			r33 = (r25 and 1.0 or 0.0)
			r25 = (r14 * 0.17453292012214661)
			r14 = (r11 > 0.0)
			r11 = (r14 and 1.0 or 0.0)
			r14 = (r10 * 0.34906584024429321)
			r10 = (r20 < 0.0)
			r34 = (r10 and 1.0 or 0.0)
			r10 = fma(r18, r26, r24)
			r18 = (r20 > 0.0)
			r20 = (r18 and 1.0 or 0.0)
			r18 = fma(r9, r26, r22)
			r26 = (0.0 - r33)
			r33 = (r26 + r11)
			K[10] = (r13 + D[4][4])
			r13 = (r3 >= 0.89999997615814209)
			r26 = (r13 and 1.0 or 0.0)
			r13 = (r12 * 0.17453292012214661)
			r12 = (0.0 - r34)
			r34 = (r12 + r20)
			r12 = (r3 >= 1)
			r3 = (r12 and 1.0 or 0.0)
			r12 = (r33 * 0)
			r33 = (0.0 - r26)
			r20 = fma(r21, r33, r21)
			K[7] = (r16 + D[5][4])
			r16 = (r34 * 0)
			r34 = fma(r25, 2.0, 0)
			r25 = fma(r14, 2.0, 0)
			r14 = (0.0 - r3)
			r21 = fma(r26, r14, r26)
			r26 = fma(r31, r20, r15)
			r31 = fma(r32, r20, r10)
			r10 = fma(r30, r20, r18)
			r18 = (r34 * r12)
			r30 = (r17 * 0)
			r17 = (r25 * r16)
			r20 = (r12 * r23)
			r12 = (r16 * r8)
			r16 = fma(r27, r21, r26)
			r27 = fma(r28, r21, r31)
			r28 = fma(r19, r21, r10)
			r19 = (r30 * r29)
			r10 = fma(r20, (-2.0), r23)
			r20 = A.ScaleAttr[2]
			r23 = (0.0 - W[17][1])
			r21 = (K[10] + r23)
			r23 = fma(r12, (-2.0), r8)
			r8 = A.ScaleAttr[3]
			r12 = fma(r13, 2.0, 0)
			r13 = fma(r19, (-2.0), r29)
			r19 = (r21 * r21)
			r21 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r4 = (r5 + (-0.5))
			r5 = (r12 * r30)
			r30 = (0.0 - W[17][2])
			r29 = (K[7] + r30)
			K[9] = (r7 + D[6][4])
			r7 = fma(r21, 6.2831854820251465, r13)
			r21 = fma(r18, (-2.0), r34)
			r18 = fma(r17, (-2.0), r25)
			r17 = fma(r2, 6.2831854820251465, r10)
			r2 = fma(r4, 6.2831854820251465, r23)
			r4 = fma(r5, (-2.0), r12)
			r12 = fma(r29, r29, r19)
			r29 = (0.0 - W[17][3])
			r19 = (K[9] + r29)
			r29 = fma(r3, 0, r16)
			r16 = fma(r21, r1, r17)
			r17 = fma(r18, r1, r2)
			r2 = fma(r3, 0, r27)
			r27 = fma(r4, r1, r7)
			r4 = fma(r3, 0, r28)
			r28 = fma(r19, r19, r12)
			r12 = (r29 * r20)
			r29 = sqrt(r28)
			r28 = (r2 * r8)
			r8 = sin(r16)
			r2 = cos(r16)
			r16 = (r6 * r4)
			r4 = cos(r17)
			r6 = sin(r17)
			r17 = cos(r27)
			K[20] = (r12 * D[3][3])
			K[21] = sin(r27)
			K[22] = (r28 * D[3][4])
			K[8] = (r16 * D[3][2])
			r16 = mx(r29, 10)
			r29 = (r2 * r4)
			r28 = (r8 * r6)
			r27 = (r2 * r6)
			K[19] = (r17 * r4)
			K[18] = (r17 * r2)
			r2 = (r8 * r4)
			K[17] = (r17 * r8)
			K[14] = (r16 * 0.10000000000000001)
			K[13] = fma(K[21], r29, r28)
			K[12] = fma(K[21], r28, r29)
			K[15] = (r17 * r6)
			r17 = (0.0 - r27)
			K[16] = fma(K[21], r2, r17)
			r17 = (0.0 - r2)
			K[11] = fma(K[21], r27, r17)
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
			r6 = (K[20] * r5)
			r5 = (K[22] * r7)
			r7 = (K[8] * r8)
			r8 = (0.0 - r6)
			r9 = (K[21] * r8)
			r8 = (K[18] * r6)
			r10 = (K[17] * r6)
			r6 = fma(K[19], r7, r9)
			r9 = fma(K[13], r7, r8)
			r8 = fma(K[16], r7, r10)
			r10 = fma(K[15], r5, r6)
			r6 = fma(K[11], r5, r9)
			r9 = (r10 * W[12][1])
			r7 = fma(K[12], r5, r8)
			r5 = (r10 * W[13][1])
			r8 = fma(r6, W[12][2], r9)
			r9 = (r10 * W[14][1])
			r10 = fma(r6, W[13][2], r5)
			r5 = fma(r7, W[12][3], r8)
			r8 = fma(r6, W[14][2], r9)
			r6 = fma(r7, W[13][3], r10)
			r10 = (r5 + W[12][4])
			r5 = fma(r7, W[14][3], r8)
			r7 = (r6 + W[13][4])
			r6 = fma(r10, K[14], K[10])
			r10 = fma(r7, K[14], K[7])
			r7 = (r5 + W[14][4])
			r5 = (r6 * W[11][1])
			r8 = (r6 * W[10][1])
			r9 = (r6 * W[8][1])
			r11 = (r6 * W[9][1])
			r6 = fma(r7, K[14], K[9])
			r7 = fma(r10, W[11][2], r5)
			r5 = fma(r10, W[10][2], r8)
			r8 = fma(r10, W[8][2], r9)
			r9 = fma(r10, W[9][2], r11)
			r11 = fma(r6, W[11][3], r7)
			r7 = fma(r6, W[10][3], r5)
			r5 = fma(r6, W[8][3], r8)
			r8 = fma(r6, W[9][3], r9)
			r6 = (r11 + W[11][4])
			r11 = (r7 + W[10][4])
			r7 = (r5 + W[8][4])
			r5 = (r8 + W[9][4])
			r3 = r7
			r4 = r5
			r1 = r11
			r2 = r6
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

