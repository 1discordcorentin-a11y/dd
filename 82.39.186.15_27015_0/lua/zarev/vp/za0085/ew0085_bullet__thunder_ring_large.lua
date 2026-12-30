-- oink.industries
-- lua source: lua/zarev/vp/za0085/ew0085_bullet__thunder_ring_large.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33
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
			r7 = (r4 * 2.0)
			r8 = floor(r7)
			r7 = (r4 + r5)
			r9 = (r5 + r2)
			r10 = (r4 + r2)
			r11 = fma(r7, 0.5, (-0.5))
			r7 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = (r8 > 0.0)
			r12 = (r10 and 1.0 or 0.0)
			r10 = (r11 * 0)
			r11 = (r8 < 0.0)
			r8 = (r11 and 1.0 or 0.0)
			r11 = (r5 * 2.0)
			r13 = floor(r11)
			r11 = (0.0 - r8)
			r8 = (r11 + r12)
			r12 = (r2 * 2.0)
			r11 = floor(r12)
			r12 = (r3 + (-0.2199999988079071))
			r14 = (r3 + (-0.52999997138977051))
			r15 = (r7 * 0)
			r7 = (r3 + 0)
			r16 = fma(0.22580644851172477, r12, 0.18000000715255737)
			r17 = fma(0.67603228764665746, r12, 0.26043000817298889)
			r18 = fma(0.22580644851172477, r12, 0.18000000715255737)
			r12 = fma(0.12765957176982159, r14, 0.25)
			r19 = fma(0.31914892942455397, r14, 0.4699999988079071)
			r20 = fma(0.12765957176982159, r14, 0.25)
			r14 = (r1 * (-0.15200313166341733))
			r21 = (r11 < 0.0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = (r11 > 0.0)
			r11 = (r21 and 1.0 or 0.0)
			r21 = (r3 >= 0)
			r23 = (r21 and 1.0 or 0.0)
			r21 = fma(r7, 0.45454549764798713, 0.079999998211860657)
			r24 = (r3 >= 0.2199999988079071)
			r25 = (r24 and 1.0 or 0.0)
			r24 = (r9 * 0)
			r9 = (0.0 - r22)
			r22 = (r9 + r11)
			r9 = exp2(r14)
			r14 = fma(r23, (-0.079999998211860657), 0.079999998211860657)
			r11 = fma(r23, (-0.079999998211860657), 0.079999998211860657)
			r26 = fma(r23, (-0.079999998211860657), 0.079999998211860657)
			r27 = (0.0 - r25)
			r28 = fma(r23, r27, r23)
			r27 = (r3 >= 0.52999997138977051)
			r23 = (r27 and 1.0 or 0.0)
			r27 = fma(r7, 0.82013641335821375, 0.079999998211860657)
			r29 = fma(r7, 0.45454549764798713, 0.079999998211860657)
			r7 = fma(r10, 2.0, 0)
			r10 = (r13 < 0.0)
			r30 = (r10 and 1.0 or 0.0)
			r10 = fma(r15, 2.0, 0)
			r15 = (r13 > 0.0)
			r13 = (r15 and 1.0 or 0.0)
			r15 = fma(r24, 2.0, 0)
			r24 = fma(r21, r28, r14)
			r21 = A.InitRotateAttr[1]
			r14 = A.InitRotateAttr[2]
			r31 = A.InitRotateAttr[3]
			r32 = (0.0 - r23)
			r33 = fma(r25, r32, r25)
			r25 = fma(r27, r28, r11)
			r27 = A.ScaleAttr[4]
			r11 = (r3 >= 1)
			r3 = (r11 and 1.0 or 0.0)
			r11 = (0.0 - r30)
			r30 = (r11 + r13)
			r11 = fma(r9, (-9.9999976158147774), 9.9999976158147774)
			r9 = fma(r29, r28, r26)
			r26 = A.ScaleAttr[2]
			r28 = fma(r16, r33, r24)
			r24 = (0.0 - r3)
			r16 = fma(r23, r24, r23)
			r23 = (r30 * 0)
			r30 = A.ScaleAttr[3]
			r24 = fma(r17, r33, r25)
			r17 = (r8 * 0)
			r8 = fma(r18, r33, r9)
			r18 = A.LocalVecAttr[1]
			r33 = A.LocalVecAttr[2]
			r9 = A.LocalVecAttr[3]
			r25 = (r22 * 1)
			r22 = fma(r12, r16, r28)
			r28 = A.LocalPosAttr[1]
			r12 = A.LocalPosAttr[2]
			r29 = A.LocalPosAttr[3]
			r13 = (r1 + D[2][4])
			r1 = (r7 * r23)
			r32 = fma(r19, r16, r24)
			r19 = fma(r20, r16, r8)
			r20 = (r23 * r21)
			r23 = (r25 * r14)
			r16 = fma(r1, (-2.0), r7)
			r1 = (r10 * r25)
			r25 = (r15 * r17)
			r7 = (r17 * r31)
			r17 = fma(r20, (-2.0), r21)
			r20 = fma(r23, (-2.0), r14)
			r23 = fma(r1, (-2.0), r10)
			r10 = fma(r25, (-2.0), r15)
			r25 = fma(r7, (-2.0), r31)
			r7 = (r13 * (-0.029146317580716615))
			r31 = exp2(r7)
			r7 = fma((-49.498363421199251), r31, 49.498363421199251)
			r31 = (0.0 - r7)
			r7 = (r13 + r31)
			r31 = (r7 * 50.000047683761295)
			r7 = (r31 * 0)
			r31 = (r7 * 0)
			r15 = (r7 * (-1))
			r1 = (r7 * 0)
			r7 = (r13 * (-0.029146317580716615))
			r13 = exp2(r7)
			r7 = fma(r13, (-50.000047683761295), 50.000047683761295)
			r13 = fma(r3, 0.31000000238418579, r22)
			r22 = fma(r7, r18, r31)
			r31 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r4 = (r5 + (-0.5))
			r5 = fma(r7, r33, r15)
			r33 = (r6 * r13)
			r6 = fma(r22, r27, r28)
			r22 = fma(r3, 0.62000000476837158, r32)
			r32 = fma(r7, r9, r1)
			r1 = fma(r31, 6.2831854820251465, r25)
			r31 = fma(r2, 0.87266463041305542, r17)
			K[19] = (r33 * D[3][2])
			r33 = fma(r4, 6.2831854820251465, r20)
			r4 = fma(r5, r27, r12)
			r12 = (r6 * D[4][1])
			r5 = (r22 * r26)
			r26 = fma(r3, 0.31000000238418579, r19)
			r3 = (r6 * D[5][1])
			r19 = (r6 * D[6][1])
			r6 = fma(r10, r11, r1)
			r1 = fma(r16, r11, r31)
			r16 = fma(r23, r11, r33)
			r23 = fma(r32, r27, r29)
			r29 = fma(r4, D[4][2], r12)
			K[21] = (r5 * D[3][3])
			r5 = fma(r4, D[5][2], r3)
			r3 = fma(r4, D[6][2], r19)
			r4 = (r26 * r30)
			r26 = fma(r23, D[4][3], r29)
			r29 = sin(r6)
			r30 = sin(r1)
			r19 = cos(r6)
			r6 = fma(r23, D[5][3], r5)
			r5 = cos(r1)
			K[8] = (r4 * D[3][4])
			r4 = sin(r16)
			K[22] = (r26 + D[4][4])
			r26 = cos(r16)
			K[12] = (r6 + D[5][4])
			r6 = fma(r23, D[6][3], r3)
			r3 = (0.0 - W[17][1])
			r23 = (K[22] + r3)
			K[14] = (r19 * r30)
			K[15] = (r19 * r5)
			r3 = (r30 * r4)
			r16 = (r30 * r26)
			r30 = (r5 * r26)
			K[11] = (r19 * r26)
			K[13] = (0.0 - r29)
			r26 = (0.0 - W[17][2])
			r1 = (K[12] + r26)
			r26 = (r23 * r23)
			K[10] = (r6 + D[6][4])
			r6 = (r5 * r4)
			K[20] = (r19 * r4)
			K[17] = fma(r29, r30, r3)
			r4 = fma(r1, r1, r26)
			r26 = (0.0 - W[17][3])
			r1 = (K[10] + r26)
			r26 = (0.0 - r6)
			K[7] = fma(r29, r16, r26)
			r26 = (0.0 - r16)
			K[9] = fma(r29, r6, r26)
			r6 = fma(r1, r1, r4)
			K[16] = fma(r29, r3, r30)
			r3 = sqrt(r6)
			r6 = mn(r3, 5)
			K[18] = (r6 * 0.20000000000000001)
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
			r6 = (K[19] * r8)
			r8 = (K[21] * r5)
			r5 = (K[8] * r7)
			r7 = (r8 * K[13])
			r9 = fma(r6, K[11], r7)
			r7 = (r8 * K[15])
			r10 = (r8 * K[14])
			r8 = fma(r6, K[17], r7)
			r7 = fma(K[20], r5, r9)
			r9 = fma(r6, K[7], r10)
			r10 = fma(K[9], r5, r8)
			r8 = (r7 * W[12][1])
			r6 = (r7 * W[13][1])
			r11 = fma(K[16], r5, r9)
			r5 = (r7 * W[14][1])
			r7 = fma(r10, W[12][2], r8)
			r8 = fma(r10, W[13][2], r6)
			r6 = fma(r10, W[14][2], r5)
			r10 = fma(r11, W[12][3], r7)
			r7 = fma(r11, W[13][3], r8)
			r8 = fma(r11, W[14][3], r6)
			r11 = (r10 + W[12][4])
			r10 = (r7 + W[13][4])
			r7 = (r8 + W[14][4])
			r8 = fma(r11, K[18], K[22])
			r11 = fma(r10, K[18], K[12])
			r10 = fma(r7, K[18], K[10])
			r7 = (r8 * W[0][1])
			r6 = (r8 * W[1][1])
			r5 = (r8 * W[2][1])
			r9 = (r8 * W[9][1])
			r12 = fma(r11, W[0][2], r7)
			r7 = fma(r11, W[1][2], r6)
			r6 = fma(r11, W[2][2], r5)
			r5 = (r8 * W[3][1])
			r13 = fma(r11, W[9][2], r9)
			r9 = fma(r10, W[0][3], r12)
			r12 = fma(r10, W[1][3], r7)
			r7 = fma(r10, W[2][3], r6)
			r6 = fma(r11, W[3][2], r5)
			r5 = fma(r10, W[9][3], r13)
			r13 = (r9 + W[0][4])
			r9 = (r12 + W[1][4])
			r12 = (r7 + W[2][4])
			r7 = fma(r10, W[3][3], r6)
			r6 = (r5 + W[9][4])
			r5 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r12 + 0.075000002980232239)
			r12 = (r7 + W[3][4])
			r7 = fma(r9, W[7][2], r5)
			r5 = fma(r9, W[6][2], r14)
			r14 = (r8 * W[11][1])
			r9 = (r8 * W[8][1])
			r8 = fma(r13, W[7][3], r7)
			r7 = fma(r13, W[6][3], r5)
			r5 = fma(r11, W[11][2], r14)
			r14 = fma(r11, W[8][2], r9)
			r9 = fma(r12, W[7][4], r8)
			r8 = fma(r12, W[6][4], r7)
			r7 = (1.0 / r9)
			r9 = fma(r10, W[11][3], r5)
			r5 = fma(r10, W[8][3], r14)
			r10 = (r9 + W[11][4])
			r9 = (r5 + W[8][4])
			r5 = (r8 * r7)
			r8 = (r5 * r10)
			r4 = r9
			r3 = r6
			r1 = r8
			r2 = r10
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

