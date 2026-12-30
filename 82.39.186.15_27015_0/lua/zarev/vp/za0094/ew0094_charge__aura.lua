-- oink.industries
-- lua source: lua/zarev/vp/za0094/ew0094_charge__aura.lua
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
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = mn(0.0, r4)
			r9 = sqrt(r8)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r7 + (-0.0))
			r7 = clamp(r11, 0.0, 1.0)
			r11 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r13 = (r5 > 0.0)
			r5 = r9
			if r11 then
				r9 = rsq(r2)
				r2 = r9
			else
				r2 = 0
			end
			r9 = r2
			if (not r11) then
				r9 = 0
			end
			K[8] = r9
			if r12 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r11) then
				r5 = 0
			end
			K[26] = r5
			if r13 then
				r5 = rsq(r10)
				r10 = r5
			else
				r10 = 0
			end
			r5 = r10
			if r11 then
				r10 = (r9 * D[8][1])
				K[26] = r10
			end
			if r11 then
				r10 = (r9 * D[9][1])
				K[20] = r10
			else
				K[20] = 0
			end
			if r12 then
				r10 = (r8 * D[8][2])
				r14 = r10
			else
				r14 = 0
			end
			K[15] = r14
			if r12 then
				r14 = (r8 * D[9][2])
				r10 = r14
			else
				r10 = 0
			end
			r14 = (r7 + r6)
			K[14] = r10
			if r11 then
				r11 = (r9 * D[10][1])
				K[8] = r11
			end
			if r12 then
				r11 = (r8 * D[10][2])
				r2 = r11
			end
			K[33] = r2
			if (not r12) then
				K[33] = 0
			end
			if (not r12) then
				K[14] = 0
			end
			if (not r12) then
				K[15] = 0
			end
			if (not r13) then
				r5 = 0
			end
			K[12] = r5
			if r13 then
				r12 = (r5 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[9] = r2
			if r13 then
				r2 = (r5 * D[9][3])
				K[7] = r2
			else
				K[7] = 0
			end
			if r13 then
				r2 = (r5 * D[10][3])
				K[12] = r2
			end
			if (not r13) then
				K[9] = 0
			end
			r13 = (1.0 / r3)
			r3 = (r1 * r13)
			r13 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r5 = (r4 + r13)
			r12 = (r13 + r2)
			r11 = (r4 + r2)
			r8 = fma(r5, 0.5, (-0.5))
			r5 = fma(r12, 0.5, (-0.5))
			r12 = fma(r11, 0.5, (-0.5))
			r11 = (r4 * 2.0)
			r9 = floor(r11)
			r11 = (r9 < 0.0)
			r10 = (r11 and 1.0 or 0.0)
			r11 = (r9 > 0.0)
			r9 = (r11 and 1.0 or 0.0)
			r11 = (r3 + 0)
			r6 = (0.0 - r10)
			r10 = (r6 + r9)
			r9 = (r13 * 2.0)
			r6 = (r2 * 2.0)
			r7 = floor(r9)
			r9 = fma(r11, 2, 0.31999999284744263)
			r15 = floor(r6)
			r6 = fma(r11, 2, 0.31999999284744263)
			r16 = fma(r11, 2, 0.31999999284744263)
			r11 = (r3 + (-0.18999999761581421))
			r17 = (r3 + (-0.34999999403953552))
			r18 = fma(1.5000000931322597, r11, 0.69999998807907104)
			r19 = fma(1.5000000931322597, r11, 0.69999998807907104)
			r20 = fma(1.5000000931322597, r11, 0.69999998807907104)
			r11 = (r3 + (-0.62999999523162842))
			r21 = fma(0.17857147038591131, r17, 0.93999999761581421)
			r22 = fma(0.17857147038591131, r17, 0.93999999761581421)
			r23 = fma(0.17857147038591131, r17, 0.93999999761581421)
			r17 = (r7 < 0.0)
			r24 = (r17 and 1.0 or 0.0)
			r17 = (r7 > 0.0)
			r7 = (r17 and 1.0 or 0.0)
			r17 = fma(0.10810800361494112, r11, 0.99000000953674316)
			r25 = (r15 < 0.0)
			r26 = (r25 and 1.0 or 0.0)
			r25 = fma(0.10810800361494112, r11, 0.99000000953674316)
			r27 = (r15 > 0.0)
			r15 = (r27 and 1.0 or 0.0)
			r27 = fma(0.10810800361494112, r11, 0.99000000953674316)
			r11 = (r3 >= 0)
			r28 = (r11 and 1.0 or 0.0)
			r11 = (0.0 - r24)
			r24 = (r11 + r7)
			r7 = (r3 >= 0.18999999761581421)
			r11 = (r7 and 1.0 or 0.0)
			r7 = (0.0 - r26)
			r26 = (r7 + r15)
			r15 = fma(r28, (-0.31999999284744263), 0.31999999284744263)
			r7 = fma(r28, (-0.31999999284744263), 0.31999999284744263)
			r29 = fma(r28, (-0.31999999284744263), 0.31999999284744263)
			r30 = (r8 * 0)
			r8 = (0.0 - r11)
			r31 = fma(r28, r8, r28)
			r28 = (r5 * 0)
			r5 = (r12 * 0)
			r12 = (r3 >= 0.34999999403953552)
			r8 = (r12 and 1.0 or 0.0)
			r12 = (r24 * 0)
			r24 = fma(r30, 2.0, 0)
			r30 = fma(r28, 2.0, 0)
			r28 = fma(r5, 2.0, 0)
			r5 = fma(r6, r31, r7)
			r6 = fma(r9, r31, r15)
			r9 = fma(r16, r31, r29)
			r16 = A.InitRotateAttr[1]
			r31 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r15 = (0.0 - r8)
			r7 = fma(r11, r15, r11)
			r15 = (r26 * 0)
			r26 = A.ScaleAttr[4]
			r11 = (r3 >= 0.62999999523162842)
			r32 = (r11 and 1.0 or 0.0)
			r11 = (r10 * 0)
			r10 = fma(r19, r7, r5)
			r5 = fma(r20, r7, r9)
			r20 = A.ScaleAttr[3]
			r9 = (0.0 - r32)
			r19 = fma(r8, r9, r8)
			r8 = (r24 * r12)
			r9 = (r30 * r15)
			r33 = fma(r18, r7, r6)
			r7 = A.ScaleAttr[2]
			r18 = (r28 * r11)
			r6 = fma(r22, r19, r10)
			r22 = fma(r23, r19, r5)
			r23 = fma(r8, (-2.0), r24)
			r24 = fma(r9, (-2.0), r30)
			r30 = fma(r21, r19, r33)
			r21 = A.LocalVecAttr[1]
			r19 = A.LocalVecAttr[2]
			r33 = A.LocalVecAttr[3]
			r9 = (r3 >= 1)
			r3 = (r9 and 1.0 or 0.0)
			r9 = A.LocalPosAttr[1]
			r8 = A.LocalPosAttr[2]
			r5 = A.LocalPosAttr[3]
			r10 = (r1 + D[2][4])
			r34 = (r12 * r16)
			r12 = (r15 * r31)
			r15 = (r11 * r29)
			r11 = fma(r18, (-2.0), r28)
			r28 = (0.0 - r3)
			r18 = fma(r32, r28, r32)
			r32 = (r10 * r10)
			r28 = fma(r34, (-2.0), r16)
			r34 = fma(r12, (-2.0), r31)
			r12 = fma(r15, (-2.0), r29)
			r29 = (r4 + (-0.5))
			r4 = fma(r17, r18, r30)
			r17 = (r32 * 0)
			r32 = fma(r25, r18, r6)
			r25 = fma(r27, r18, r22)
			r27 = (r13 + (-0.5))
			r13 = (r2 + (-0.5))
			r2 = (r17 * 0.5)
			r18 = (r2 * (-1))
			r2 = (r17 * 0.5)
			r22 = (r2 * 0)
			r2 = (r17 * 0.5)
			r17 = (r2 * 0)
			r2 = fma(r27, 0, r34)
			r27 = fma(r10, r21, r17)
			r21 = fma(r29, 0, r28)
			r28 = fma(r13, 0, r12)
			r13 = fma(r10, r19, r18)
			r19 = fma(r3, 1.0299999713897705, r4)
			r4 = fma(r3, 1.0299999713897705, r32)
			r32 = fma(r27, r26, r9)
			r27 = fma(r24, r1, r2)
			r2 = fma(r23, r1, r21)
			r23 = fma(r11, r1, r28)
			r11 = fma(r10, r33, r22)
			r22 = fma(r13, r26, r8)
			r13 = (r32 * D[6][1])
			r8 = (r32 * D[4][1])
			r33 = (r32 * D[5][1])
			r32 = (r14 * r19)
			r19 = (r4 * r7)
			r4 = fma(r3, 1.0299999713897705, r25)
			r25 = fma(r22, D[6][2], r13)
			r13 = cos(r23)
			r3 = fma(r22, D[4][2], r8)
			r8 = cos(r2)
			r7 = sin(r2)
			r2 = fma(r22, D[5][2], r33)
			r22 = sin(r23)
			K[30] = (r32 * D[3][2])
			r32 = sin(r27)
			K[32] = (r19 * D[3][3])
			r19 = cos(r27)
			r27 = fma(r11, r26, r5)
			r26 = (r4 * r20)
			r4 = fma(r27, D[4][3], r3)
			K[11] = (r26 * D[3][4])
			K[16] = (r13 * r8)
			r26 = fma(r27, D[5][3], r2)
			r2 = fma(r27, D[6][3], r25)
			r25 = (r8 * r32)
			r27 = (r8 * r19)
			K[19] = (r13 * r7)
			r8 = (r7 * r19)
			K[17] = (r13 * r32)
			r3 = (r7 * r32)
			K[23] = (r13 * r19)
			K[22] = (0.0 - r22)
			K[28] = (r4 + D[4][4])
			r4 = (0.0 - r25)
			K[25] = fma(r22, r8, r4)
			r4 = (0.0 - r8)
			K[31] = fma(r22, r25, r4)
			K[34] = fma(r22, r27, r3)
			K[27] = (r26 + D[5][4])
			r26 = (0.0 - W[17][1])
			r4 = (K[28] + r26)
			K[10] = fma(r22, r3, r27)
			r22 = (0.0 - W[17][2])
			r3 = (K[27] + r22)
			r22 = (r4 * r4)
			K[21] = (r2 + D[6][4])
			r2 = fma(r3, r3, r22)
			r22 = (0.0 - W[17][3])
			r3 = (K[21] + r22)
			r22 = fma(r3, r3, r2)
			r2 = sqrt(r22)
			r22 = mn(r2, 2.5)
			K[13] = (r22 * 0.40000000000000002)
			K[24] = (0.0 - K[28])
			K[18] = (0.0 - K[27])
			K[29] = (0.0 - K[21])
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
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[30] * r6)
			r6 = (K[32] * r8)
			r8 = (r6 * K[22])
			r9 = (K[11] * r7)
			r7 = (r6 * K[16])
			r10 = fma(r5, K[23], r8)
			r8 = (r6 * K[19])
			r11 = (0.0 * r6)
			r6 = fma(r5, K[34], r7)
			r7 = fma(K[17], r9, r10)
			r10 = fma(r5, K[25], r8)
			r8 = fma(0.0, r5, r11)
			r11 = fma(K[31], r9, r6)
			r6 = (0.0 + r7)
			r7 = fma(K[10], r9, r10)
			r10 = fma(0.0, r9, r8)
			r8 = (0.0 + r11)
			r11 = (r6 * K[26])
			r9 = (r6 * K[20])
			r5 = (0.0 + r7)
			r7 = fma(r8, K[15], r11)
			r11 = (r6 * K[8])
			r6 = (r10 + 1.0)
			r10 = fma(r8, K[14], r9)
			r9 = fma(r5, K[9], r7)
			r7 = fma(r8, K[33], r11)
			r11 = fma(r5, K[7], r10)
			r10 = fma(K[28], r6, r9)
			r9 = fma(r5, K[12], r7)
			r5 = fma(K[27], r6, r11)
			r11 = (K[24] + r10)
			r10 = fma(K[21], r6, r9)
			r6 = (K[18] + r5)
			r5 = fma(K[13], r11, K[28])
			r11 = (K[29] + r10)
			r10 = fma(K[13], r6, K[27])
			r6 = (r5 * W[9][1])
			r9 = fma(K[13], r11, K[21])
			r11 = (r5 * W[8][1])
			r7 = fma(r10, W[9][2], r6)
			r6 = (r5 * W[10][1])
			r8 = fma(r10, W[8][2], r11)
			r11 = fma(r9, W[9][3], r7)
			r7 = (r5 * W[11][1])
			r5 = fma(r10, W[10][2], r6)
			r6 = fma(r9, W[8][3], r8)
			r8 = (r11 + W[9][4])
			r11 = fma(r10, W[11][2], r7)
			r10 = fma(r9, W[10][3], r5)
			r5 = (r6 + W[8][4])
			r6 = (r10 + W[10][4])
			r10 = fma(r9, W[11][3], r11)
			r9 = (r10 + W[11][4])
			r2 = r5
			r3 = r8
			r1 = r6
			r4 = r9
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

