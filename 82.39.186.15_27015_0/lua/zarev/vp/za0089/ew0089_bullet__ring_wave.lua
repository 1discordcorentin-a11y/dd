-- oink.industries
-- lua source: lua/zarev/vp/za0089/ew0089_bullet__ring_wave.lua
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = A.ScaleAttr[1]
			r10 = sqrt(r8)
			r11 = (r6 > 0.0)
			r6 = (r2 > 0.0)
			r2 = (r10 > 0.0)
			r10 = mn(0.0, r4)
			if r11 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r11) then
				r12 = 0
			end
			K[29] = r12
			if r6 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r10 + (-0.0))
			r10 = clamp(r8, 0.0, 1.0)
			if (not r6) then
				r7 = 0
			end
			K[12] = r7
			if (not r2) then
				r5 = 0
			end
			K[10] = r5
			r8 = (r10 + r9)
			if r11 then
				r10 = (r12 * D[8][1])
				K[31] = r10
			else
				K[31] = 0
			end
			if r11 then
				r10 = (r12 * D[9][1])
				K[24] = r10
			else
				K[24] = 0
			end
			if r6 then
				r10 = (r7 * D[8][2])
				K[25] = r10
			else
				K[25] = 0
			end
			if r6 then
				r10 = (r7 * D[9][2])
				K[20] = r10
			else
				K[20] = 0
			end
			if r2 then
				r10 = (r5 * D[8][3])
				r9 = r10
			else
				r9 = 0
			end
			K[22] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[19] = r9
			else
				K[19] = 0
			end
			if r11 then
				r11 = (r12 * D[10][1])
				K[29] = r11
			end
			if r6 then
				r6 = (r7 * D[10][2])
				K[12] = r6
			end
			if r2 then
				r6 = (r5 * D[10][3])
				K[10] = r6
			end
			if (not r2) then
				K[22] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r5 = (r4 + r2)
			r7 = (r2 + r6)
			r11 = (r4 + r6)
			r12 = fma(r5, 0.5, (-0.5))
			r5 = fma(r7, 0.5, (-0.5))
			r7 = fma(r11, 0.5, (-0.5))
			r11 = (r4 * 2.0)
			r9 = floor(r11)
			r11 = (r3 + 0)
			r10 = fma(r11, 0.2848418171134976, 1)
			r13 = fma(r11, 0.2848418171134976, 1)
			r14 = fma(r11, 0.2848418171134976, 1)
			r11 = (r2 * 2.0)
			r15 = (r9 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = (r9 > 0.0)
			r9 = (r15 and 1.0 or 0.0)
			r15 = (r3 + (-0.18999999761581421))
			r17 = (r6 * 2.0)
			r18 = floor(r11)
			r11 = floor(r17)
			r17 = (r3 + (-0.40000000596046448))
			r19 = (0.0 - r16)
			r16 = (r19 + r9)
			r19 = fma(0.11780999487541992, r15, 1.0541199445724487)
			r9 = fma(0.11780999487541992, r15, 1.0541199445724487)
			r20 = fma(0.11780999487541992, r15, 1.0541199445724487)
			r15 = fma(r17, 0.035233299287491034, 1.0788600444793701)
			r21 = fma(r17, 0.035233299287491034, 1.0788600444793701)
			r22 = fma(r17, 0.035233299287491034, 1.0788600444793701)
			r17 = (r12 * 0)
			r12 = (r18 < 0.0)
			r23 = (r12 and 1.0 or 0.0)
			r12 = (r18 > 0.0)
			r18 = (r12 and 1.0 or 0.0)
			r12 = (r11 < 0.0)
			r24 = (r12 and 1.0 or 0.0)
			r12 = (r11 > 0.0)
			r11 = (r12 and 1.0 or 0.0)
			r12 = (0.0 - r23)
			r23 = (r12 + r18)
			r12 = (r3 >= 0)
			r18 = (r12 and 1.0 or 0.0)
			r12 = (0.0 - r24)
			r24 = (r12 + r11)
			r11 = (r3 >= 0.18999999761581421)
			r12 = (r11 and 1.0 or 0.0)
			r11 = (r5 * 0)
			r5 = (r23 * 0)
			r23 = A.ScaleAttr[3]
			r25 = fma(r18, (-1), 1)
			r26 = fma(r18, (-1), 1)
			r27 = fma(r18, (-1), 1)
			r28 = (0.0 - r12)
			r29 = fma(r18, r28, r18)
			r18 = (r7 * 0)
			r7 = fma(r17, 2.0, 0)
			r17 = (r3 >= 0.40000000596046448)
			r28 = (r17 and 1.0 or 0.0)
			r17 = fma(r11, 2.0, 0)
			r11 = (r3 >= 1)
			r3 = (r11 and 1.0 or 0.0)
			r11 = fma(r10, r29, r25)
			r25 = A.InitRotateAttr[1]
			r10 = A.InitRotateAttr[2]
			r30 = A.InitRotateAttr[3]
			r31 = fma(r18, 2.0, 0)
			r18 = A.ScaleAttr[4]
			r32 = (0.0 - r28)
			r33 = fma(r12, r32, r12)
			r32 = fma(r13, r29, r26)
			r26 = fma(r14, r29, r27)
			r14 = A.ScaleAttr[2]
			r27 = (0.0 - r3)
			r29 = fma(r28, r27, r28)
			r28 = (r24 * 0)
			r24 = fma(r19, r33, r11)
			r11 = fma(r9, r33, r32)
			r9 = (r16 * 0)
			r16 = fma(r20, r33, r26)
			r33 = A.LocalVecAttr[1]
			r20 = A.LocalVecAttr[2]
			r26 = A.LocalVecAttr[3]
			r32 = (r1 + D[2][4])
			r19 = (r7 * r5)
			r27 = fma(r15, r29, r24)
			r24 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r13 = A.LocalPosAttr[3]
			r12 = fma(r21, r29, r11)
			r11 = fma(r22, r29, r16)
			r16 = (r17 * r28)
			r29 = fma(r19, (-2.0), r7)
			r7 = (r5 * r25)
			r5 = (r28 * r10)
			r28 = (r31 * r9)
			r19 = (r9 * r30)
			r9 = fma(r16, (-2.0), r17)
			r17 = fma(r7, (-2.0), r25)
			r25 = fma(r5, (-2.0), r10)
			r10 = fma(r28, (-2.0), r31)
			r31 = fma(r19, (-2.0), r30)
			r30 = (r32 * (-0.089267341756292667))
			r19 = exp2(r30)
			r30 = fma((-16.161509815523335), r19, 16.161509815523335)
			r19 = (0.0 - r30)
			r30 = (r32 + r19)
			r19 = (r30 * 16.666666004392862)
			r30 = (r19 * 0)
			r19 = (r30 * 0)
			r28 = (r30 * (-1))
			r5 = (r30 * 0)
			r30 = (r32 * (-0.089267341756292667))
			r32 = exp2(r30)
			r30 = fma(r32, (-16.666666004392862), 16.666666004392862)
			r32 = (r4 + (-0.5))
			r4 = (r6 + (-0.5))
			r6 = fma(r3, 1.1000000238418579, r27)
			r27 = fma(r3, 1.1000000238418579, r12)
			r12 = fma(r3, 1.1000000238418579, r11)
			r3 = (r2 + (-0.5))
			r2 = fma(r32, 0, r17)
			r32 = fma(r4, 0, r31)
			r4 = (r8 * r6)
			r8 = fma(r30, r33, r19)
			r33 = fma(r30, r20, r28)
			r20 = fma(r3, 6.2831854820251465, r25)
			r3 = fma(r29, r1, r2)
			r29 = fma(r10, r1, r32)
			K[23] = (r4 * D[3][2])
			r4 = fma(r8, r18, r24)
			r24 = fma(r33, r18, r15)
			r33 = fma(r9, r1, r20)
			r20 = (r12 * r23)
			r12 = sin(r3)
			r23 = cos(r3)
			r3 = (r27 * r14)
			r14 = sin(r29)
			r27 = cos(r29)
			K[30] = (r20 * D[3][4])
			K[15] = sin(r33)
			r20 = fma(r30, r26, r5)
			r5 = cos(r33)
			r33 = (r4 * D[6][1])
			K[11] = (r3 * D[3][3])
			r3 = (r4 * D[4][1])
			r26 = (r4 * D[5][1])
			r4 = fma(r20, r18, r13)
			r18 = fma(r24, D[6][2], r33)
			r33 = (r14 * r23)
			r20 = (r12 * r27)
			r13 = fma(r24, D[4][2], r3)
			r3 = fma(r24, D[5][2], r26)
			r26 = (r23 * r27)
			r24 = (r12 * r14)
			K[21] = (r5 * r23)
			r23 = (0.0 - r33)
			K[26] = fma(K[15], r20, r23)
			K[32] = (r5 * r27)
			K[7] = (r5 * r14)
			K[8] = (r5 * r12)
			K[27] = fma(K[15], r24, r26)
			r12 = fma(r4, D[6][3], r18)
			r18 = fma(r4, D[4][3], r13)
			r13 = fma(r4, D[5][3], r3)
			K[28] = fma(K[15], r26, r24)
			r24 = (0.0 - r20)
			K[14] = fma(K[15], r33, r24)
			K[9] = (r18 + D[4][4])
			K[13] = (r13 + D[5][4])
			K[16] = (r12 + D[6][4])
			r12 = (K[9] * W[10][1])
			r13 = (K[9] * W[11][1])
			r18 = fma(K[13], W[10][2], r12)
			r12 = fma(K[13], W[11][2], r13)
			r13 = fma(K[16], W[10][3], r18)
			r18 = fma(K[16], W[11][3], r12)
			r12 = (r13 + W[10][4])
			r13 = (r18 + W[11][4])
			r18 = fma(0.0, r12, r13)
			r24 = (1.0 / r18)
			r18 = fma(0.0, r13, r12)
			r12 = (r18 * 0)
			r13 = (0.0 - r24)
			r33 = fma(r12, r13, 0)
			r12 = (0.0 - r33)
			r33 = (r18 + r12)
			r18 = (r24 * r33)
			r24 = (0.0 - W[18][2])
			r33 = fma(r18, W[18][4], r24)
			r24 = (1.0 / r33)
			r33 = (0.0 - W[18][3])
			r18 = fma(r24, r33, (-0.5))
			r33 = (r18 * 0.10526315789473684)
			r18 = clamp(r33, 0.0, 1.0)
			K[18] = (r18 <= 0.0)
			if (not K[18]) then
			else
				K[17] = (W[18][2] * 5.0)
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
			r5 = fma(0.5, (-1), r6)
			r6 = (K[23] * r8)
			r8 = (K[30] * r7)
			r7 = (K[11] * r5)
			r5 = (K[26] * r8)
			r9 = (K[27] * r8)
			r10 = (0.0 * r8)
			r11 = fma(r6, K[32], r5)
			r5 = (K[8] * r8)
			r8 = fma(r6, K[7], r9)
			r9 = (0.0 - r7)
			r12 = fma(K[28], r9, r11)
			r11 = fma(0.0, r6, r10)
			r10 = (0.0 - r6)
			r6 = fma(K[15], r10, r5)
			r10 = (0.0 - r7)
			r5 = fma(K[14], r10, r8)
			r8 = (0.0 + r12)
			r12 = (0.0 - r7)
			r10 = fma(K[21], r12, r6)
			r6 = (0.0 - r7)
			r7 = fma(0.0, r6, r11)
			r6 = (0.0 + r5)
			r5 = (r8 * K[31])
			r11 = (r8 * K[24])
			r12 = (0.0 + r10)
			r10 = (r8 * K[29])
			r8 = fma(r6, K[25], r5)
			r5 = (r7 + 1.0)
			r7 = fma(r6, K[20], r11)
			r11 = fma(r6, K[12], r10)
			r6 = fma(r12, K[22], r8)
			r8 = fma(r12, K[19], r7)
			r7 = fma(r12, K[10], r11)
			r11 = fma(K[9], r5, r6)
			r6 = fma(K[13], r5, r8)
			r8 = (r11 * W[0][1])
			r12 = (r11 * W[1][1])
			r10 = (r11 * W[2][1])
			r9 = fma(K[16], r5, r7)
			r7 = fma(r6, W[0][2], r8)
			r8 = fma(r6, W[1][2], r12)
			r12 = fma(r6, W[2][2], r10)
			r10 = fma(r9, W[0][3], r7)
			r7 = fma(r9, W[1][3], r8)
			r8 = fma(r9, W[2][3], r12)
			r12 = (r11 * W[3][1])
			r5 = (r10 + W[0][4])
			r10 = (r7 + W[1][4])
			r7 = (r8 + W[2][4])
			r8 = fma(r6, W[3][2], r12)
			r12 = (r5 * W[7][1])
			r13 = fma(r9, W[3][3], r8)
			r8 = (r7 + 0)
			r7 = fma(r10, W[7][2], r12)
			r12 = (r5 * W[6][1])
			r5 = (r11 * W[9][1])
			r14 = (r13 + W[3][4])
			r13 = fma(r8, W[7][3], r7)
			r7 = fma(r10, W[6][2], r12)
			r12 = (r11 * W[8][1])
			r10 = fma(r6, W[9][2], r5)
			r5 = (r11 * W[11][1])
			r11 = fma(r14, W[7][4], r13)
			r13 = (1.0 / r11)
			r11 = fma(r8, W[6][3], r7)
			r7 = fma(r6, W[8][2], r12)
			r12 = fma(r9, W[9][3], r10)
			r10 = fma(r6, W[11][2], r5)
			r5 = fma(r14, W[6][4], r11)
			r14 = fma(r9, W[8][3], r7)
			r7 = (r12 + W[9][4])
			r12 = fma(r9, W[11][3], r10)
			r10 = (r5 * r13)
			r5 = (r14 + W[8][4])
			r14 = (r12 + W[11][4])
			r12 = (r10 * r14)
			r3 = r5
			r4 = r7
			r1 = r12
			r2 = r14
			if (not K[18]) then
			else
				r1 = K[17]
				r3 = 0
				r4 = 0
			end
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

