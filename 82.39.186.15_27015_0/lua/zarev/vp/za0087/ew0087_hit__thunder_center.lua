-- oink.industries
-- lua source: lua/zarev/vp/za0087/ew0087_hit__thunder_center.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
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
			r10 = (r3 + 0)
			r12 = (r11 * 0)
			r11 = (r3 + (-0.43000000715255737))
			r13 = (r5 * 2.0)
			r14 = (r3 + (-0.75))
			r15 = fma(r10, 0.46511638222545165, 1)
			r16 = (r8 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = fma(r10, 0.46511638222545165, 1)
			r18 = (r8 > 0.0)
			r8 = (r18 and 1.0 or 0.0)
			r18 = floor(r13)
			r13 = fma(r10, 0.46511638222545165, 1)
			r10 = fma(0.75000004656612984, r11, 1.2000000476837158)
			r19 = fma(r14, 1.4399995803833008, 1.440000057220459)
			r20 = (r2 * 2.0)
			r21 = floor(r20)
			r20 = fma(0.75000004656612984, r11, 1.2000000476837158)
			r22 = fma(0.75000004656612984, r11, 1.2000000476837158)
			r11 = fma(r14, 1.4399995803833008, 1.440000057220459)
			r23 = fma(r14, 1.4399995803833008, 1.440000057220459)
			r14 = (r18 < 0.0)
			r24 = (r14 and 1.0 or 0.0)
			r14 = (r7 * 0)
			r7 = (r18 > 0.0)
			r18 = (r7 and 1.0 or 0.0)
			r7 = (r3 >= 0)
			r25 = (r7 and 1.0 or 0.0)
			r7 = (r9 * 0)
			r9 = (r21 < 0.0)
			r26 = (r9 and 1.0 or 0.0)
			r9 = (0.0 - r24)
			r24 = (r9 + r18)
			r18 = (r21 > 0.0)
			r21 = (r18 and 1.0 or 0.0)
			r18 = (r3 >= 0.43000000715255737)
			r9 = (r18 and 1.0 or 0.0)
			r18 = (0.0 - r17)
			r17 = (r18 + r8)
			r8 = (0.0 - r26)
			r26 = (r8 + r21)
			r21 = fma(r25, (-1), 1)
			r8 = fma(r25, (-1), 1)
			r18 = (0.0 - r9)
			r27 = fma(r25, r18, r25)
			r18 = fma(r25, (-1), 1)
			r25 = (r3 >= 0.75)
			r28 = (r25 and 1.0 or 0.0)
			r25 = fma(r12, 2.0, 0)
			r12 = fma(r14, 2.0, 0)
			r14 = fma(r7, 2.0, 0)
			r7 = fma(r15, r27, r8)
			r8 = A.InitRotateAttr[1]
			r15 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r30 = A.ScaleAttr[3]
			r31 = (r3 >= 1)
			r3 = (r31 and 1.0 or 0.0)
			r31 = (0.0 - r28)
			r32 = fma(r9, r31, r9)
			r9 = fma(r16, r27, r18)
			r18 = fma(r13, r27, r21)
			r13 = A.ScaleAttr[2]
			r21 = (0.0 - r3)
			r27 = fma(r28, r21, r28)
			r21 = fma(r20, r32, r7)
			r7 = (r24 * 0)
			r24 = A.ScaleAttr[4]
			r20 = (r26 * 0)
			r26 = (r17 * 0)
			r17 = fma(r10, r32, r9)
			r10 = fma(r22, r32, r18)
			r22 = A.LocalVecAttr[1]
			r18 = A.LocalVecAttr[2]
			r32 = A.LocalVecAttr[3]
			r9 = fma(r19, r27, r21)
			r21 = A.LocalPosAttr[1]
			r19 = A.LocalPosAttr[2]
			r28 = A.LocalPosAttr[3]
			r16 = (r1 + D[2][4])
			r31 = (r25 * r7)
			r33 = fma(r11, r27, r17)
			r11 = fma(r23, r27, r10)
			r23 = (r12 * r20)
			r10 = (r7 * r8)
			r7 = (r16 * r16)
			r27 = fma(r31, (-2.0), r25)
			r31 = (r14 * r26)
			r25 = (r20 * r15)
			r20 = (r26 * r29)
			r26 = fma(r23, (-2.0), r12)
			r23 = (r7 * 0)
			r7 = fma(r10, (-2.0), r8)
			r10 = fma(r31, (-2.0), r14)
			r31 = fma(r25, (-2.0), r15)
			r25 = fma(r20, (-2.0), r29)
			r20 = (r23 * 0.5)
			r29 = (r20 * 0)
			r20 = (r23 * 0.5)
			r15 = (r20 * (-1))
			r20 = (r23 * 0.5)
			r23 = (r20 * 0)
			r20 = fma(r3, 1.7999999523162842, r9)
			r9 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r4 = fma(r3, 1.7999999523162842, r33)
			r33 = fma(r3, 1.7999999523162842, r11)
			r3 = fma(r16, r22, r29)
			r22 = (r6 * r20)
			r20 = fma(r9, 0, r25)
			r25 = (r5 + (-0.5))
			r5 = fma(r2, 0, r7)
			r2 = fma(r16, r18, r15)
			r18 = fma(r3, r24, r21)
			K[19] = (r22 * D[3][2])
			r22 = (r4 * r13)
			r13 = fma(r25, 0, r31)
			r25 = fma(r16, r32, r23)
			r16 = fma(r2, r24, r19)
			r19 = (r18 * D[4][1])
			r2 = (r18 * D[6][1])
			r23 = (r18 * D[5][1])
			r18 = fma(r10, r1, r20)
			r20 = fma(r27, r1, r5)
			r5 = fma(r26, r1, r13)
			r1 = fma(r25, r24, r28)
			r28 = fma(r16, D[4][2], r19)
			K[21] = (r22 * D[3][3])
			r22 = fma(r16, D[6][2], r2)
			r2 = fma(r16, D[5][2], r23)
			r16 = (r33 * r30)
			r30 = cos(r18)
			r33 = fma(r1, D[4][3], r28)
			r28 = cos(r20)
			r23 = sin(r20)
			r20 = sin(r18)
			r18 = fma(r1, D[5][3], r2)
			r2 = cos(r5)
			K[9] = (r16 * D[3][4])
			r16 = sin(r5)
			r5 = fma(r1, D[6][3], r22)
			K[20] = (r33 + D[4][4])
			K[18] = (r18 + D[5][4])
			r18 = (0.0 - W[17][1])
			r33 = (K[20] + r18)
			K[14] = (r30 * r28)
			K[15] = (r30 * r23)
			K[12] = (0.0 - r20)
			r18 = (r28 * r2)
			r1 = (r23 * r2)
			K[8] = (r30 * r2)
			r2 = (r23 * r16)
			r23 = (r28 * r16)
			r28 = (0.0 - W[17][2])
			r22 = (K[18] + r28)
			r28 = (r33 * r33)
			K[10] = (r5 + D[6][4])
			K[22] = (r30 * r16)
			K[17] = fma(r20, r18, r2)
			r16 = fma(r22, r22, r28)
			r28 = (0.0 - W[17][3])
			r22 = (K[10] + r28)
			r28 = (0.0 - r23)
			K[7] = fma(r20, r1, r28)
			r28 = (0.0 - r1)
			K[13] = fma(r20, r23, r28)
			r23 = fma(r22, r22, r16)
			K[11] = fma(r20, r2, r18)
			r18 = sqrt(r23)
			r23 = mn(r18, 5)
			K[16] = (r23 * 0.20000000000000001)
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
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[19] * r8)
			r8 = (K[21] * r5)
			r5 = (K[9] * r7)
			r7 = (r8 * K[12])
			r9 = fma(r6, K[8], r7)
			r7 = (r8 * K[14])
			r10 = (r8 * K[15])
			r8 = fma(r6, K[17], r7)
			r7 = fma(K[22], r5, r9)
			r9 = fma(r6, K[7], r10)
			r6 = fma(K[13], r5, r8)
			r8 = (r7 * W[12][1])
			r10 = (r7 * W[13][1])
			r11 = fma(K[11], r5, r9)
			r5 = (r7 * W[14][1])
			r7 = fma(r6, W[12][2], r8)
			r8 = fma(r6, W[13][2], r10)
			r10 = fma(r6, W[14][2], r5)
			r6 = fma(r11, W[12][3], r7)
			r7 = fma(r11, W[13][3], r8)
			r8 = fma(r11, W[14][3], r10)
			r11 = (r6 + W[12][4])
			r6 = (r7 + W[13][4])
			r7 = (r8 + W[14][4])
			r8 = fma(r11, K[16], K[20])
			r11 = fma(r6, K[16], K[18])
			r6 = fma(r7, K[16], K[10])
			r7 = (r8 * W[0][1])
			r10 = (r8 * W[1][1])
			r5 = (r8 * W[2][1])
			r9 = fma(r11, W[0][2], r7)
			r7 = fma(r11, W[1][2], r10)
			r10 = fma(r11, W[2][2], r5)
			r5 = (r8 * W[3][1])
			r12 = fma(r6, W[0][3], r9)
			r9 = fma(r6, W[1][3], r7)
			r7 = fma(r6, W[2][3], r10)
			r10 = fma(r11, W[3][2], r5)
			r5 = (r12 + W[0][4])
			r12 = (r9 + W[1][4])
			r9 = (r7 + W[2][4])
			r7 = fma(r6, W[3][3], r10)
			r10 = (r5 * W[7][1])
			r13 = (r5 * W[6][1])
			r5 = (r9 + 0.125)
			r9 = (r7 + W[3][4])
			r7 = fma(r12, W[7][2], r10)
			r10 = fma(r12, W[6][2], r13)
			r13 = (r8 * W[11][1])
			r12 = fma(r5, W[7][3], r7)
			r7 = (r8 * W[9][1])
			r14 = (r8 * W[8][1])
			r8 = fma(r5, W[6][3], r10)
			r5 = fma(r11, W[11][2], r13)
			r13 = fma(r9, W[7][4], r12)
			r12 = fma(r11, W[9][2], r7)
			r7 = (1.0 / r13)
			r13 = fma(r11, W[8][2], r14)
			r14 = fma(r9, W[6][4], r8)
			r9 = fma(r6, W[11][3], r5)
			r5 = fma(r6, W[9][3], r12)
			r12 = fma(r6, W[8][3], r13)
			r6 = (r9 + W[11][4])
			r9 = (r5 + W[9][4])
			r5 = (r14 * r7)
			r7 = (r12 + W[8][4])
			r12 = (r6 * r5)
			r2 = r7
			r4 = r9
			r1 = r12
			r3 = r6
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

