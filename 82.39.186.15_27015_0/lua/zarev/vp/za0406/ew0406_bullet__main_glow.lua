-- oink.industries
-- lua source: lua/zarev/vp/za0406/ew0406_bullet__main_glow.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31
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
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r6)
			r9 = mn(0.0, r4)
			r10 = sqrt(r8)
			r11 = (r9 + (-0.0))
			r9 = clamp(r11, 0.0, 1.0)
			r11 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r12 = (r5 > 0.0)
			r5 = (r10 > 0.0)
			if r11 then
				r10 = rsq(r2)
				r2 = r10
			else
				r2 = 0
			end
			r10 = r2
			if (not r11) then
				r10 = 0
			end
			K[14] = r10
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if r5 then
				r13 = rsq(r8)
				r8 = r13
			else
				r8 = 0
			end
			r13 = r8
			if r11 then
				r8 = (r10 * D[8][1])
				K[24] = r8
			else
				K[24] = 0
			end
			if r11 then
				r8 = (r10 * D[9][1])
				K[18] = r8
			else
				K[18] = 0
			end
			if r12 then
				r8 = (r6 * D[8][2])
				r14 = r8
			else
				r14 = 0
			end
			K[15] = r14
			if r12 then
				r14 = (r6 * D[9][2])
				r8 = r14
			else
				r8 = 0
			end
			r14 = (r9 + r7)
			K[25] = r8
			if r11 then
				r11 = (r10 * D[10][1])
				K[14] = r11
			end
			if r12 then
				r11 = (r6 * D[10][2])
				r2 = r11
			end
			K[32] = r2
			if (not r12) then
				K[32] = 0
			end
			if (not r12) then
				K[25] = 0
			end
			if (not r12) then
				K[15] = 0
			end
			if (not r5) then
				r13 = 0
			end
			K[16] = r13
			if r5 then
				r12 = (r13 * D[8][3])
				r2 = r12
			else
				r2 = 0
			end
			K[27] = r2
			if r5 then
				r2 = (r13 * D[9][3])
				K[7] = r2
			else
				K[7] = 0
			end
			if r5 then
				r2 = (r13 * D[10][3])
				K[16] = r2
			end
			if (not r5) then
				K[27] = 0
			end
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r13 = (r4 * 2.0)
			r12 = floor(r13)
			r13 = (r4 + r5)
			r11 = (r5 + r2)
			r6 = (r4 + r2)
			r10 = fma(r13, 0.5, (-0.5))
			r13 = fma(r11, 0.5, (-0.5))
			r11 = fma(r6, 0.5, (-0.5))
			r6 = (r3 + (-0.28999999165534973))
			r8 = fma(0.93749987194314321, r6, 1.1299999952316284)
			r9 = fma(0.93749987194314321, r6, 1.1299999952316284)
			r7 = fma(0.93749987194314321, r6, 1.1299999952316284)
			r6 = (r5 * 2.0)
			r15 = floor(r6)
			r6 = (r2 * 2.0)
			r16 = floor(r6)
			r6 = (r12 < 0.0)
			r17 = (r6 and 1.0 or 0.0)
			r6 = (r12 > 0.0)
			r12 = (r6 and 1.0 or 0.0)
			r6 = (r3 + 0)
			r18 = (0.0 - r17)
			r17 = (r18 + r12)
			r18 = (r15 < 0.0)
			r12 = (r18 and 1.0 or 0.0)
			r18 = fma(r6, 1.3103448488482687, 0.75)
			r19 = (r15 > 0.0)
			r15 = (r19 and 1.0 or 0.0)
			r19 = fma(r6, 1.3103448488482687, 0.75)
			r20 = fma(r6, 1.3103448488482687, 0.75)
			r6 = (r3 + (-0.44999998807907104))
			r21 = (r16 < 0.0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = (r10 * 0)
			r10 = (r16 > 0.0)
			r16 = (r10 and 1.0 or 0.0)
			r10 = (0.0 - r12)
			r12 = (r10 + r15)
			r10 = fma(r6, 0.21818182212262108, 1.2799999713897705)
			r15 = fma(r6, 0.21818182212262108, 1.2799999713897705)
			r23 = fma(r6, 0.21818182212262108, 1.2799999713897705)
			r6 = (0.0 - r22)
			r22 = (r6 + r16)
			r6 = (r3 >= 0)
			r16 = (r6 and 1.0 or 0.0)
			r6 = (r3 >= 0.28999999165534973)
			r24 = (r6 and 1.0 or 0.0)
			r6 = (r13 * 0)
			r13 = (r11 * 0)
			r11 = fma(r16, (-0.75), 0.75)
			r25 = fma(r16, (-0.75), 0.75)
			r26 = fma(r16, (-0.75), 0.75)
			r27 = (0.0 - r24)
			r28 = fma(r16, r27, r16)
			r16 = fma(r21, 2.0, 0)
			r21 = fma(r6, 2.0, 0)
			r6 = fma(r13, 2.0, 0)
			r13 = (r3 >= 0.44999998807907104)
			r27 = (r13 and 1.0 or 0.0)
			r13 = (r12 * 0)
			r12 = fma(r18, r28, r25)
			r18 = fma(r19, r28, r11)
			r11 = fma(r20, r28, r26)
			r20 = A.InitRotateAttr[1]
			r26 = A.InitRotateAttr[2]
			r28 = A.InitRotateAttr[3]
			r19 = (r3 >= 1)
			r3 = (r19 and 1.0 or 0.0)
			r19 = (0.0 - r27)
			r25 = fma(r24, r19, r24)
			r24 = (r17 * 0)
			r17 = A.ScaleAttr[4]
			r19 = (r16 * r13)
			r29 = (r22 * 0)
			r22 = A.ScaleAttr[2]
			r30 = fma(r8, r25, r12)
			r12 = fma(r9, r25, r18)
			r9 = A.ScaleAttr[3]
			r18 = (0.0 - r3)
			r8 = fma(r27, r18, r27)
			r27 = fma(r7, r25, r11)
			r25 = fma(r19, (-2.0), r16)
			r19 = (r1 + D[2][4])
			r16 = (r6 * r24)
			r11 = fma(r10, r8, r30)
			r10 = fma(r15, r8, r12)
			r15 = fma(r23, r8, r27)
			r27 = A.LocalVecAttr[1]
			r8 = A.LocalVecAttr[2]
			r23 = A.LocalVecAttr[3]
			r12 = (r21 * r29)
			r30 = A.LocalPosAttr[1]
			r7 = A.LocalPosAttr[2]
			r18 = A.LocalPosAttr[3]
			r31 = (r24 * r28)
			r24 = (r29 * r26)
			r29 = (r13 * r20)
			r13 = fma(r16, (-2.0), r6)
			r16 = fma(r12, (-2.0), r21)
			r21 = fma(r31, (-2.0), r28)
			r31 = fma(r24, (-2.0), r26)
			r24 = fma(r3, 1.3999999761581421, r10)
			r10 = fma(r3, 1.3999999761581421, r11)
			r11 = fma(r29, (-2.0), r20)
			r20 = fma(r3, 1.3999999761581421, r15)
			r3 = (r4 + (-0.5))
			r4 = (r5 + (-0.5))
			r5 = (r2 + (-0.5))
			r2 = ((-0.23446521317051744) * r19)
			r15 = exp2(r2)
			r2 = fma((-6.1531303535027346), r15, 6.1531303535027346)
			r15 = (0.0 - r2)
			r2 = (r15 + r19)
			r15 = (r2 * 6.6666677263049641)
			r2 = (r15 * 0)
			r15 = (r2 * 0)
			r29 = (r2 * 0)
			r26 = (r2 * 0.0010000000474974513)
			r2 = ((-0.23446521317051744) * r19)
			r19 = exp2(r2)
			r2 = fma(r19, (-6.6666677263049641), 6.6666677263049641)
			r19 = fma(r4, 0, r31)
			r4 = fma(r3, 0, r11)
			r11 = fma(r5, 0, r21)
			r21 = (r14 * r10)
			r14 = fma(r2, r27, r15)
			r15 = (r20 * r9)
			r20 = fma(r16, r1, r19)
			r16 = fma(r25, r1, r4)
			r25 = fma(r13, r1, r11)
			K[22] = (r21 * D[3][2])
			r21 = (r24 * r22)
			r24 = fma(r14, r17, r30)
			r14 = fma(r2, r8, r29)
			K[28] = (r15 * D[3][4])
			r15 = sin(r16)
			r29 = cos(r25)
			r8 = cos(r16)
			K[12] = (r21 * D[3][3])
			r21 = sin(r25)
			r25 = fma(r2, r23, r26)
			r26 = sin(r20)
			r2 = (r24 * D[6][1])
			r23 = cos(r20)
			r20 = (r24 * D[4][1])
			r16 = fma(r14, r17, r7)
			r7 = (r24 * D[5][1])
			r24 = fma(r25, r17, r18)
			r17 = fma(r16, D[6][2], r2)
			r2 = fma(r16, D[5][2], r7)
			r7 = fma(r16, D[4][2], r20)
			K[26] = (r29 * r15)
			r16 = (r8 * r26)
			K[20] = (r29 * r26)
			r20 = (r26 * r15)
			r26 = (r15 * r23)
			K[31] = (r29 * r8)
			r15 = (r8 * r23)
			r8 = fma(r24, D[6][3], r17)
			r17 = fma(r24, D[4][3], r7)
			r7 = fma(r24, D[5][3], r2)
			r24 = (0.0 - r16)
			K[29] = fma(r21, r26, r24)
			r24 = (0.0 - r26)
			K[11] = fma(r21, r16, r24)
			K[10] = fma(r21, r15, r20)
			K[9] = fma(r21, r20, r15)
			K[8] = (r29 * r23)
			K[13] = (0.0 - r21)
			K[19] = (r17 + D[4][4])
			K[23] = (r7 + D[5][4])
			K[30] = (r8 + D[6][4])
			r8 = (K[19] * W[11][1])
			r7 = (K[19] * W[10][1])
			r17 = fma(K[23], W[11][2], r8)
			r8 = fma(K[23], W[10][2], r7)
			r7 = fma(K[30], W[11][3], r17)
			r17 = fma(K[30], W[10][3], r8)
			r8 = (r7 + W[11][4])
			r7 = (r17 + W[10][4])
			r17 = fma(0.0, r7, r8)
			r21 = (1.0 / r17)
			r17 = fma(0.0, r8, r7)
			r7 = (r17 * r21)
			r17 = (0.0 - W[18][2])
			r21 = fma(r7, W[18][4], r17)
			r17 = (1.0 / r21)
			r21 = (0.0 - W[18][3])
			r7 = fma(r17, r21, (-0.5))
			r21 = (r7 * 0.66666666666666663)
			r7 = clamp(r21, 0.0, 1.0)
			K[17] = (r7 <= 0.0)
			if (not K[17]) then
			else
				K[21] = (W[18][2] * 5.0)
			end
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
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
			r6 = (K[22] * r8)
			r8 = (K[28] * r7)
			r7 = (K[12] * r5)
			r5 = (r7 * K[13])
			r9 = (0.0 * r7)
			r10 = (r7 * K[31])
			r11 = (r7 * K[26])
			r7 = fma(r6, K[8], r5)
			r5 = fma(0.0, r6, r9)
			r9 = fma(r6, K[10], r10)
			r10 = fma(K[20], r8, r7)
			r7 = fma(0.0, r8, r5)
			r5 = (0.0 + r10)
			r10 = fma(r6, K[29], r11)
			r6 = fma(K[11], r8, r9)
			r9 = (r5 * K[14])
			r11 = (r5 * K[18])
			r12 = fma(K[9], r8, r10)
			r10 = (0.0 + r6)
			r6 = (r5 * K[24])
			r5 = (0.0 + r12)
			r12 = fma(r10, K[15], r6)
			r6 = fma(r10, K[32], r9)
			r9 = fma(r10, K[25], r11)
			r10 = (r7 + 1.0)
			r7 = fma(r5, K[27], r12)
			r12 = fma(r5, K[16], r6)
			r6 = fma(r5, K[7], r9)
			r5 = fma(K[19], r10, r7)
			r7 = fma(K[30], r10, r12)
			r12 = fma(K[23], r10, r6)
			r6 = (r5 * W[9][1])
			r10 = (r5 * W[8][1])
			r9 = (r5 * W[11][1])
			r11 = (r5 * W[10][1])
			r5 = fma(r12, W[9][2], r6)
			r6 = fma(r12, W[8][2], r10)
			r10 = fma(r12, W[11][2], r9)
			r9 = fma(r12, W[10][2], r11)
			r11 = fma(r7, W[9][3], r5)
			r5 = fma(r7, W[8][3], r6)
			r6 = fma(r7, W[11][3], r10)
			r10 = fma(r7, W[10][3], r9)
			r7 = (r11 + W[9][4])
			r11 = (r5 + W[8][4])
			r5 = (r6 + W[11][4])
			r3 = r11
			r4 = r7
			r7 = (r10 + W[10][4])
			r1 = r7
			r2 = r5
			if (not K[17]) then
			else
				r1 = K[21]
				r3 = 0
				r4 = 0
			end
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

