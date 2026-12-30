-- oink.industries
-- lua source: lua/zarev/vp/za0085/ew0085_muzzle__thunder_ring02.lua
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
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29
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
			r7 = (r3 + (-0.52999997138977051))
			r8 = (r4 + r5)
			r9 = (r5 + r2)
			r10 = (r4 + r2)
			r11 = (r4 * 2.0)
			r12 = fma(r8, 0.5, (-0.5))
			r8 = floor(r11)
			r11 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = (r8 > 0.0)
			r13 = (r10 and 1.0 or 0.0)
			r10 = (r2 * 2.0)
			r14 = (r8 < 0.0)
			r8 = (r14 and 1.0 or 0.0)
			r14 = floor(r10)
			r10 = (r5 * 2.0)
			r15 = floor(r10)
			r10 = (0.0 - r8)
			r8 = (r13 + r10)
			r13 = (r3 + (-0.2199999988079071))
			r10 = (r3 + 0)
			r16 = fma(r13, 0.22580644851172477, 0.18000000715255737)
			r17 = fma(r13, 0.67603228764665746, 0.26043000817298889)
			r18 = fma(r13, 0.22580644851172477, 0.18000000715255737)
			r13 = fma(r10, 0.45454549764798713, 0.079999998211860657)
			r19 = fma(r10, 0.82013641335821375, 0.079999998211860657)
			r20 = fma(r10, 0.45454549764798713, 0.079999998211860657)
			r10 = (r14 > 0.0)
			r21 = (r10 and 1.0 or 0.0)
			r10 = fma(r7, 0.12765957176982159, 0.25)
			r22 = (r14 < 0.0)
			r14 = (r22 and 1.0 or 0.0)
			r22 = fma(r7, 0.31914892942455397, 0.4699999988079071)
			r23 = (r15 > 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = fma(r7, 0.12765957176982159, 0.25)
			r7 = (r15 < 0.0)
			r15 = (r7 and 1.0 or 0.0)
			r7 = (0.0 - r14)
			r14 = (r21 + r7)
			r21 = (r3 >= 0)
			r7 = (r21 and 1.0 or 0.0)
			r21 = (r12 * 0)
			r12 = (0.0 - r15)
			r15 = (r24 + r12)
			r12 = (r3 >= 0.2199999988079071)
			r24 = (r12 and 1.0 or 0.0)
			r12 = (r1 * (-0.15200313166341733))
			r25 = fma(r7, (-0.079999998211860657), 0.079999998211860657)
			r26 = (r11 * 0)
			r11 = fma(r7, (-0.079999998211860657), 0.079999998211860657)
			r27 = fma(r7, (-0.079999998211860657), 0.079999998211860657)
			r28 = (0.0 - r24)
			r29 = fma(r7, r28, r7)
			r7 = (r9 * 0)
			r9 = (r3 >= 0.52999997138977051)
			r28 = (r9 and 1.0 or 0.0)
			r9 = exp2(r12)
			r12 = fma(r21, 2.0, 0)
			r21 = fma(r26, 2.0, 0)
			r26 = fma(r7, 2.0, 0)
			r7 = fma(r13, r29, r25)
			r25 = fma(r19, r29, r11)
			r11 = fma(r20, r29, r27)
			r29 = A.InitRotateAttr[1]
			r20 = A.InitRotateAttr[2]
			r27 = A.InitRotateAttr[3]
			r19 = (0.0 - r28)
			r13 = fma(r24, r19, r24)
			r24 = (r3 >= 1)
			r3 = (r24 and 1.0 or 0.0)
			r24 = (r15 * 0)
			r15 = (r14 * 1)
			r14 = fma(r9, (-9.9999976158147774), 9.9999976158147774)
			r9 = (0.0 - r3)
			r19 = fma(r28, r9, r28)
			r28 = fma(r18, r13, r11)
			r18 = (r12 * r24)
			r11 = fma(r17, r13, r25)
			r25 = fma(r16, r13, r7)
			r7 = (r8 * 0)
			r8 = A.ScaleAttr[2]
			r13 = fma(r19, r23, r28)
			r28 = fma(r18, (-2.0), r12)
			r18 = A.ScaleAttr[3]
			r12 = (r1 + D[2][4])
			r1 = fma(r19, r22, r11)
			r11 = fma(r19, r10, r25)
			r19 = (r26 * r7)
			r10 = (r21 * r15)
			r25 = (r15 * r20)
			r15 = (r24 * r29)
			r24 = (r7 * r27)
			r7 = fma(r19, (-2.0), r26)
			r26 = fma(r10, (-2.0), r21)
			r10 = fma(r25, (-2.0), r20)
			r25 = fma(r15, (-2.0), r29)
			r29 = fma(r24, (-2.0), r27)
			r27 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = (r5 + (-0.5))
			r5 = (r12 * (-0.029146317580716615))
			r24 = exp2(r5)
			r5 = fma(r24, (-49.498363421199251), 49.498363421199251)
			r24 = (0.0 - r5)
			r5 = (r12 + r24)
			r24 = (r5 * 50.000047683761295)
			r5 = (r24 * 0)
			r24 = (r5 * 0)
			r15 = (r5 * (-1))
			r20 = (r5 * 0)
			r5 = (r12 * (-0.029146317580716615))
			r12 = exp2(r5)
			r5 = fma(r12, (-50.000047683761295), 50.000047683761295)
			r12 = fma(r4, 0.52359879016876221, r29)
			r29 = A.LocalVecAttr[1]
			r4 = A.LocalVecAttr[2]
			r21 = A.LocalVecAttr[3]
			r19 = fma(r27, 0.52359879016876221, r25)
			r27 = fma(r2, 6.2831854820251465, r10)
			r10 = fma(r3, 0.31000000238418579, r11)
			r11 = fma(r3, 0.62000000476837158, r1)
			r1 = fma(r3, 0.31000000238418579, r13)
			r3 = fma(r7, r14, r12)
			r12 = fma(r28, r14, r19)
			r19 = fma(r26, r14, r27)
			r14 = A.ScaleAttr[4]
			r26 = (r6 * r10)
			r6 = (r11 * r8)
			r8 = (r1 * r18)
			r18 = sin(r12)
			K[17] = (r26 * D[3][2])
			r26 = cos(r12)
			r12 = cos(r19)
			K[14] = (r6 * D[3][3])
			r6 = sin(r19)
			K[12] = (r8 * D[3][4])
			r8 = cos(r3)
			r19 = sin(r3)
			r3 = A.LocalPosAttr[1]
			r1 = A.LocalPosAttr[2]
			r11 = A.LocalPosAttr[3]
			r10 = fma(r5, r29, r24)
			r24 = fma(r5, r4, r15)
			r15 = fma(r5, r21, r20)
			r20 = (r18 * r12)
			r5 = (r26 * r12)
			K[11] = (r8 * r12)
			K[21] = (r8 * r26)
			r12 = (r18 * r6)
			K[10] = (0.0 - r19)
			K[8] = (r8 * r18)
			r18 = (r26 * r6)
			K[7] = (r8 * r6)
			K[20] = fma(r19, r5, r12)
			r6 = (0.0 - r18)
			K[16] = fma(r19, r20, r6)
			r6 = (0.0 - r20)
			K[19] = fma(r19, r18, r6)
			K[18] = fma(r19, r12, r5)
			r12 = fma(r10, r14, r3)
			r10 = fma(r24, r14, r1)
			r24 = fma(r15, r14, r11)
			r11 = (r12 * D[4][1])
			r14 = (r12 * D[5][1])
			r15 = fma(r10, D[4][2], r11)
			r11 = (r12 * D[6][1])
			r12 = fma(r10, D[5][2], r14)
			r14 = fma(r24, D[4][3], r15)
			r15 = fma(r10, D[6][2], r11)
			r11 = fma(r24, D[5][3], r12)
			K[9] = (r14 + D[4][4])
			r14 = fma(r24, D[6][3], r15)
			K[13] = (r11 + D[5][4])
			K[15] = (r14 + D[6][4])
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
			r6 = (K[17] * r8)
			r8 = (K[14] * r5)
			r5 = (K[12] * r7)
			r7 = (r8 * K[10])
			r9 = (r8 * K[21])
			r10 = fma(r6, K[11], r7)
			r7 = (r8 * K[8])
			r8 = fma(r6, K[20], r9)
			r9 = fma(K[7], r5, r10)
			r10 = fma(r6, K[16], r7)
			r7 = fma(K[19], r5, r8)
			r8 = (r9 * W[12][1])
			r6 = fma(K[18], r5, r10)
			r5 = (r9 * W[13][1])
			r10 = fma(r7, W[12][2], r8)
			r8 = (r9 * W[14][1])
			r9 = fma(r7, W[13][2], r5)
			r5 = fma(r6, W[12][3], r10)
			r10 = fma(r7, W[14][2], r8)
			r7 = fma(r6, W[13][3], r9)
			r9 = (r5 + W[12][4])
			r5 = fma(r6, W[14][3], r10)
			r6 = (r7 + W[13][4])
			r7 = (K[9] + r9)
			r9 = (r5 + W[14][4])
			r5 = (K[13] + r6)
			r6 = (r7 * W[0][1])
			r10 = (K[15] + r9)
			r9 = (r7 * W[1][1])
			r8 = (r7 * W[2][1])
			r11 = (r7 * W[9][1])
			r12 = fma(r5, W[0][2], r6)
			r6 = fma(r5, W[1][2], r9)
			r9 = fma(r5, W[2][2], r8)
			r8 = (r7 * W[3][1])
			r13 = fma(r5, W[9][2], r11)
			r11 = fma(r10, W[0][3], r12)
			r12 = fma(r10, W[1][3], r6)
			r6 = fma(r10, W[2][3], r9)
			r9 = fma(r5, W[3][2], r8)
			r8 = fma(r10, W[9][3], r13)
			r13 = (r11 + W[0][4])
			r11 = (r12 + W[1][4])
			r12 = (r6 + W[2][4])
			r6 = fma(r10, W[3][3], r9)
			r9 = (r8 + W[9][4])
			r8 = (r13 * W[7][1])
			r14 = (r13 * W[6][1])
			r13 = (r12 + 0.075000002980232239)
			r12 = (r6 + W[3][4])
			r6 = fma(r11, W[7][2], r8)
			r8 = fma(r11, W[6][2], r14)
			r11 = (r7 * W[11][1])
			r14 = (r7 * W[8][1])
			r7 = fma(r13, W[7][3], r6)
			r6 = fma(r13, W[6][3], r8)
			r13 = fma(r5, W[11][2], r11)
			r11 = fma(r5, W[8][2], r14)
			r14 = fma(r12, W[7][4], r7)
			r7 = fma(r12, W[6][4], r6)
			r12 = (1.0 / r14)
			r14 = fma(r10, W[11][3], r13)
			r13 = fma(r10, W[8][3], r11)
			r11 = (r14 + W[11][4])
			r14 = (r13 + W[8][4])
			r13 = (r7 * r12)
			r12 = (r13 * r11)
			r4 = r14
			r3 = r9
			r1 = r12
			r2 = r11
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

