-- oink.industries
-- lua source: lua/zarev/vp/za0396/ew0396_charge__flash.lua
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
			r7 = (r3 + 0)
			r9 = (r5 * 2.0)
			r10 = (r2 * 2.0)
			r11 = floor(r9)
			r9 = floor(r10)
			r10 = fma(r7, 0.21052631372560093, 0.079999998211860657)
			r12 = fma(r7, 0.21052631372560093, 0.079999998211860657)
			r13 = fma(r7, 0.21052631372560093, 0.079999998211860657)
			r7 = (r3 + (-0.18999999761581421))
			r14 = (r3 + (-0.37999999523162842))
			r15 = (r3 + (-0.64999997615814209))
			r16 = (r8 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = fma(0.31578952940877525, r7, 0.11999999731779099)
			r18 = (r8 > 0.0)
			r8 = (r18 and 1.0 or 0.0)
			r18 = fma(0.31578952940877525, r7, 0.11999999731779099)
			r19 = fma(0.31578952940877525, r7, 0.11999999731779099)
			r7 = fma(0.37037037445848076, r14, 0.18000000715255737)
			r20 = fma(0.37037037445848076, r14, 0.18000000715255737)
			r21 = fma(0.37037037445848076, r14, 0.18000000715255737)
			r14 = fma(0.8285713482876268, r15, 0.2800000011920929)
			r22 = fma(0.8285713482876268, r15, 0.2800000011920929)
			r23 = fma(0.8285713482876268, r15, 0.2800000011920929)
			r15 = (r4 + r5)
			r24 = (r5 + r2)
			r25 = (0.0 - r17)
			r17 = (r25 + r8)
			r8 = (r11 < 0.0)
			r25 = (r8 and 1.0 or 0.0)
			r8 = (r11 > 0.0)
			r11 = (r8 and 1.0 or 0.0)
			r8 = (r9 < 0.0)
			r26 = (r8 and 1.0 or 0.0)
			r8 = fma(r15, 0.5, (-0.5))
			r15 = (r9 > 0.0)
			r9 = (r15 and 1.0 or 0.0)
			r15 = (r4 + r2)
			r27 = (r3 >= 0)
			r28 = (r27 and 1.0 or 0.0)
			r27 = fma(r24, 0.5, (-0.5))
			r24 = (0.0 - r25)
			r25 = (r24 + r11)
			r11 = (0.0 - r26)
			r26 = (r11 + r9)
			r9 = fma(r28, (-0.079999998211860657), 0.079999998211860657)
			r11 = (r8 * 0)
			r8 = fma(r15, 0.5, (-0.5))
			r15 = (r27 * 0)
			r27 = (r3 >= 0.18999999761581421)
			r24 = (r27 and 1.0 or 0.0)
			r27 = fma(r11, 2.0, 0)
			r11 = fma(r28, (-0.079999998211860657), 0.079999998211860657)
			r29 = fma(r28, (-0.079999998211860657), 0.079999998211860657)
			r30 = (r8 * 0)
			r8 = fma(r15, 2.0, 0)
			r15 = (0.0 - r24)
			r31 = fma(r28, r15, r28)
			r15 = (r3 >= 0.37999999523162842)
			r28 = (r15 and 1.0 or 0.0)
			r15 = fma(r30, 2.0, 0)
			r30 = fma(r10, r31, r11)
			r11 = fma(r12, r31, r29)
			r12 = A.InitRotateAttr[1]
			r29 = A.InitRotateAttr[2]
			r10 = A.InitRotateAttr[3]
			r32 = (0.0 - r28)
			r33 = fma(r24, r32, r24)
			r32 = (r3 >= 0.64999997615814209)
			r24 = (r32 and 1.0 or 0.0)
			r32 = (r25 * 0)
			r25 = fma(r13, r31, r9)
			r9 = (r26 * 0)
			r26 = fma(r16, r33, r30)
			r30 = (0.0 - r24)
			r16 = fma(r28, r30, r28)
			r28 = fma(r18, r33, r11)
			r18 = (r17 * 0)
			r17 = fma(r19, r33, r25)
			r19 = fma(r7, r16, r26)
			r7 = A.ScaleAttr[4]
			r26 = (r27 * r32)
			r33 = (r8 * r9)
			r25 = fma(r20, r16, r28)
			r28 = fma(r21, r16, r17)
			r17 = (r3 >= 1)
			r3 = (r17 and 1.0 or 0.0)
			r17 = fma(r26, (-2.0), r27)
			r27 = A.LocalVecAttr[1]
			r26 = A.LocalVecAttr[2]
			r16 = A.LocalVecAttr[3]
			r21 = (r1 + D[2][4])
			r20 = fma(r33, (-2.0), r8)
			r33 = A.LocalPosAttr[1]
			r8 = A.LocalPosAttr[2]
			r11 = A.LocalPosAttr[3]
			r30 = (r9 * r29)
			r9 = (r32 * r12)
			r32 = (0.0 - r3)
			r31 = fma(r24, r32, r24)
			r24 = (r21 * r21)
			r32 = (r15 * r18)
			r13 = (r18 * r10)
			r18 = fma(r30, (-2.0), r29)
			r29 = fma(r9, (-2.0), r12)
			r12 = fma(r14, r31, r19)
			r19 = (r24 * 0)
			r24 = fma(r32, (-2.0), r15)
			r32 = fma(r13, (-2.0), r10)
			r10 = fma(r22, r31, r25)
			r25 = fma(r23, r31, r28)
			r28 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = (r5 + (-0.5))
			r5 = (r19 * 0.5)
			r31 = (r5 * 0)
			r5 = (r19 * 0.5)
			r23 = (r5 * (-1))
			r5 = (r19 * 0.5)
			r19 = (r5 * 0)
			r5 = fma(r2, 0, r18)
			r18 = A.ScaleAttr[2]
			r2 = fma(r28, 0, r29)
			r29 = fma(r4, 0, r32)
			r32 = fma(r21, r27, r31)
			r27 = A.ScaleAttr[3]
			r31 = fma(r21, r26, r23)
			r23 = fma(r20, r1, r5)
			r5 = fma(r17, r1, r2)
			r17 = fma(r21, r16, r19)
			r16 = fma(r24, r1, r29)
			r29 = fma(r32, r7, r33)
			r32 = fma(r3, 0.56999999284744263, r12)
			r12 = fma(r3, 0.56999999284744263, r10)
			r10 = cos(r23)
			r33 = fma(r17, r7, r11)
			r17 = sin(r23)
			r23 = fma(r3, 0.56999999284744263, r25)
			r25 = sin(r5)
			r3 = fma(r31, r7, r8)
			r31 = cos(r5)
			r5 = (r29 * D[6][1])
			r8 = cos(r16)
			r7 = (r29 * D[4][1])
			r11 = (r29 * D[5][1])
			r29 = (r6 * r32)
			K[28] = sin(r16)
			r16 = (r12 * r18)
			r12 = fma(r3, D[6][2], r5)
			r5 = fma(r3, D[4][2], r7)
			r7 = fma(r3, D[5][2], r11)
			r11 = (r23 * r27)
			r27 = (r10 * r31)
			r23 = (r25 * r17)
			r3 = (r25 * r10)
			r18 = (r31 * r17)
			r32 = fma(r33, D[6][3], r12)
			r12 = fma(r33, D[4][3], r5)
			r5 = fma(r33, D[5][3], r7)
			K[13] = fma(K[28], r27, r23)
			K[12] = fma(K[28], r23, r27)
			r23 = (0.0 - r18)
			K[14] = fma(K[28], r3, r23)
			K[9] = (r10 * r8)
			K[8] = (r31 * r8)
			K[11] = (r25 * r8)
			K[10] = (r17 * r8)
			r17 = (0.0 - r3)
			K[19] = fma(K[28], r18, r17)
			K[35] = (r29 * D[3][2])
			K[21] = (r16 * D[3][3])
			K[25] = (r11 * D[3][4])
			K[27] = (r32 + D[6][4])
			K[18] = (r12 + D[4][4])
			K[17] = (r5 + D[5][4])
			r5 = (0.0 - K[18])
			r12 = (r5 + W[17][1])
			r5 = (0.0 - K[17])
			r32 = (r5 + W[17][2])
			r5 = (0.0 - K[27])
			r11 = (r5 + W[17][3])
			r5 = (r12 * r12)
			r16 = fma(r32, r32, r5)
			r5 = fma(r11, r11, r16)
			r16 = rsq(r5)
			r5 = (r12 * r16)
			r12 = (r32 * r16)
			r32 = (r11 * r16)
			K[29] = (r5 * 0)
			K[34] = (r12 * 0)
			K[33] = (r32 * 0)
			r32 = (0.0 - K[18])
			r12 = (r32 + W[17][1])
			r32 = (0.0 - K[17])
			r5 = (r32 + W[17][2])
			r32 = (0.0 - K[27])
			r16 = (r32 + W[17][3])
			r32 = (K[18] + K[29])
			r11 = (K[17] + K[34])
			r29 = (r12 * r12)
			r18 = (r32 * W[11][1])
			r17 = (r32 * W[10][1])
			r32 = fma(r5, r5, r29)
			r29 = fma(r11, W[11][2], r18)
			r18 = fma(r11, W[10][2], r17)
			r17 = fma(r16, r16, r32)
			r32 = rsq(r17)
			K[7] = (r16 * r32)
			K[30] = (r12 * r32)
			K[31] = (r5 * r32)
			r5 = (0.0 - W[1][2])
			r32 = (K[7] * r5)
			r5 = (0.0 - W[1][3])
			r12 = (K[30] * r5)
			r5 = (0.0 - W[1][1])
			r16 = (K[31] * r5)
			r5 = (K[27] + K[33])
			r17 = (0.0 - W[1][3])
			r11 = (0.0 - r32)
			r32 = fma(K[31], r17, r11)
			r11 = (0.0 - W[1][1])
			r17 = (0.0 - r12)
			r12 = fma(K[7], r11, r17)
			r11 = (0.0 - W[1][2])
			r17 = (0.0 - r16)
			r16 = fma(K[30], r11, r17)
			r11 = fma(r5, W[11][3], r29)
			r29 = (r32 * r32)
			r17 = fma(r5, W[10][3], r18)
			r18 = fma(r12, r12, r29)
			r29 = (r11 + W[11][4])
			r11 = (r17 + W[10][4])
			r17 = fma(r16, r16, r18)
			r18 = rsq(r17)
			r17 = fma(0.0, r11, r29)
			r5 = fma(0.0, r29, r11)
			r29 = (1.0 / r17)
			K[15] = (r12 * r18)
			K[16] = (r16 * r18)
			K[24] = (r32 * r18)
			r18 = (r5 * r29)
			r29 = (K[7] * K[15])
			r5 = (K[30] * K[16])
			r32 = (K[31] * K[24])
			r16 = (0.0 - r29)
			K[22] = fma(K[31], K[16], r16)
			r16 = (0.0 - r5)
			K[32] = fma(K[7], K[24], r16)
			r16 = (0.0 - r32)
			K[26] = fma(K[30], K[15], r16)
			r16 = (0.0 - W[18][2])
			r32 = fma(r18, W[18][4], r16)
			r18 = (1.0 / r32)
			r32 = (0.0 - W[18][3])
			r16 = fma(r18, r32, (-0.34999999403953552))
			r18 = (r16 * 0.9999999701976785)
			r16 = clamp(r18, 0.0, 1.0)
			K[23] = (r16 <= 0.0)
			if (not K[23]) then
			else
				K[20] = (W[18][2] * 5.0)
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[21] * r8)
			r8 = (K[35] * r6)
			r6 = (K[25] * r7)
			r7 = (0.0 - r5)
			r9 = (K[28] * r7)
			r7 = (K[8] * r5)
			r10 = (K[11] * r5)
			r5 = fma(K[9], r8, r9)
			r9 = fma(K[13], r8, r7)
			r7 = fma(K[14], r8, r10)
			r10 = fma(K[10], r6, r5)
			r5 = fma(K[19], r6, r9)
			r9 = fma(K[12], r6, r7)
			r6 = (K[24] * r10)
			r7 = (K[15] * r10)
			r8 = (K[16] * r10)
			r10 = fma(K[22], r5, r6)
			r6 = fma(K[32], r5, r7)
			r7 = fma(K[26], r5, r8)
			r5 = fma(K[30], r9, r10)
			r10 = fma(K[31], r9, r6)
			r6 = (0.0 + r5)
			r5 = fma(K[7], r9, r7)
			r7 = (0.0 + r10)
			r10 = (K[18] + r6)
			r6 = (0.0 + r5)
			r5 = (K[17] + r7)
			r7 = (r10 + K[29])
			r10 = (K[27] + r6)
			r6 = (r5 + K[34])
			r5 = (r7 * W[9][1])
			r9 = (r7 * W[11][1])
			r8 = (r7 * W[10][1])
			r11 = (r7 * W[8][1])
			r7 = (r10 + K[33])
			r10 = fma(r6, W[9][2], r5)
			r5 = fma(r6, W[11][2], r9)
			r9 = fma(r6, W[10][2], r8)
			r8 = fma(r6, W[8][2], r11)
			r11 = fma(r7, W[9][3], r10)
			r10 = fma(r7, W[11][3], r5)
			r5 = fma(r7, W[10][3], r9)
			r9 = fma(r7, W[8][3], r8)
			r8 = (r11 + W[9][4])
			r11 = (r10 + W[11][4])
			r10 = (r5 + W[10][4])
			r5 = (r9 + W[8][4])
			r3 = r5
			r4 = r8
			r1 = r10
			r2 = r11
			if (not K[23]) then
			else
				r1 = K[20]
				r3 = 0
				r4 = 0
			end
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

