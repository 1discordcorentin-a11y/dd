-- oink.industries
-- lua source: lua/zarev/vp/za0413/ew0413_impact__hit_01.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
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
			r4 = A.ScaleAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[10][2], D[10][2], r2)
			r2 = A.RandomAttr[1]
			r8 = sqrt(r5)
			r9 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r9)
			r10 = fma(D[10][3], D[10][3], r6)
			r6 = sqrt(r10)
			r11 = (r8 > 0.0)
			r12 = (r7 > 0.0)
			r7 = (r6 > 0.0)
			r6 = r8
			if r11 then
				r8 = rsq(r5)
				r5 = r8
			else
				r5 = 0
			end
			r8 = mn(0.0, r2)
			r13 = r5
			if r12 then
				r5 = rsq(r9)
				r9 = r5
			else
				r9 = 0
			end
			r5 = r9
			if (not r11) then
				r13 = 0
			end
			K[18] = r13
			if r7 then
				r14 = rsq(r10)
				r10 = r14
			else
				r10 = 0
			end
			r14 = (r8 + (-0.0))
			r8 = clamp(r14, 0.0, 1.0)
			r14 = r10
			if r11 then
				r15 = (r13 * D[8][1])
				r6 = r15
			end
			K[30] = r6
			if r11 then
				r6 = (r13 * D[9][1])
				K[24] = r6
			else
				K[24] = 0
			end
			if r12 then
				r6 = (r9 * D[8][2])
				r15 = r6
			else
				r15 = 0
			end
			K[23] = r15
			if r12 then
				r15 = (r9 * D[9][2])
				r6 = r15
			else
				r6 = 0
			end
			K[9] = r6
			if r11 then
				r6 = (r13 * D[10][1])
				K[18] = r6
			end
			r6 = (r8 + r4)
			if r12 then
				r8 = (r9 * D[10][2])
				r5 = r8
			end
			K[26] = r5
			if (not r11) then
				K[30] = 0
			end
			if (not r12) then
				K[26] = 0
			end
			if (not r12) then
				K[9] = 0
			end
			if (not r12) then
				K[23] = 0
			end
			if r7 then
				r12 = (r10 * D[8][3])
				r11 = r12
			else
				r11 = 0
			end
			K[27] = r11
			if r7 then
				r11 = (r10 * D[9][3])
				r12 = r11
			else
				r12 = 0
			end
			K[25] = r12
			if r7 then
				r12 = (r10 * D[10][3])
				r14 = r12
			end
			K[14] = r14
			if (not r7) then
				K[14] = 0
			end
			if (not r7) then
				K[25] = 0
			end
			if (not r7) then
				K[27] = 0
			end
			r7 = (1.0 / r3)
			r3 = (r1 * r7)
			r7 = (r2 * 2.0)
			r14 = floor(r7)
			r7 = A.RandomAttr[2]
			r12 = A.RandomAttr[3]
			r10 = (r14 > 0.0)
			r11 = (r10 and 1.0 or 0.0)
			r10 = (r3 + 0)
			r5 = (r7 * 2.0)
			r8 = floor(r5)
			r5 = (r14 < 0.0)
			r14 = (r5 and 1.0 or 0.0)
			r5 = (r12 * 2.0)
			r9 = floor(r5)
			r5 = (r3 + (-0.079999998211860657))
			r4 = (0.0 - r14)
			r14 = (r4 + r11)
			r11 = fma(r10, 14.624999790452417, 0)
			r4 = fma(r10, 14.624999790452417, 0)
			r13 = fma(r10, 14.624999790452417, 0)
			r10 = (r8 < 0.0)
			r15 = (r10 and 1.0 or 0.0)
			r10 = fma(r5, 0.21739135575542368, 1.1699999570846558)
			r16 = (r8 > 0.0)
			r8 = (r16 and 1.0 or 0.0)
			r16 = fma(r5, 0.21739135575542368, 1.1699999570846558)
			r17 = (r9 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = fma(r5, 0.21739135575542368, 1.1699999570846558)
			r5 = (r9 > 0.0)
			r9 = (r5 and 1.0 or 0.0)
			r5 = (r3 >= 0)
			r19 = (r5 and 1.0 or 0.0)
			r5 = (0.0 - r15)
			r15 = (r5 + r8)
			r5 = (r7 + r12)
			r8 = (0.0 - r18)
			r18 = (r8 + r9)
			r9 = (r3 >= 0.079999998211860657)
			r8 = (r9 and 1.0 or 0.0)
			r9 = (r2 + r7)
			r20 = (r2 + r12)
			r21 = fma(r19, 0, 0)
			r22 = fma(r5, 0.5, (-0.5))
			r5 = fma(r19, 0, 0)
			r23 = fma(r19, 0, 0)
			r24 = (0.0 - r8)
			r25 = fma(r19, r24, r19)
			r19 = fma(r9, 0.5, (-0.5))
			r9 = fma(r20, 0.5, (-0.5))
			r20 = (r22 * 0)
			r22 = (r15 * 0)
			r15 = A.ScaleAttr[3]
			r24 = (r19 * 0)
			r19 = (r9 * 0)
			r9 = A.InitRotateAttr[1]
			r26 = A.InitRotateAttr[2]
			r27 = A.InitRotateAttr[3]
			r28 = fma(r11, r25, r21)
			r21 = (r3 >= 1)
			r3 = (r21 and 1.0 or 0.0)
			r21 = fma(r24, 2.0, 0)
			r24 = fma(r20, 2.0, 0)
			r20 = fma(r13, r25, r23)
			r13 = (r18 * 0)
			r18 = fma(r4, r25, r5)
			r5 = A.ScaleAttr[2]
			r4 = (0.0 - r3)
			r25 = fma(r8, r4, r8)
			r4 = (r21 * r22)
			r8 = fma(r19, 2.0, 0)
			r19 = fma(r16, r25, r28)
			r28 = (r14 * 0)
			r14 = (r24 * r13)
			r16 = fma(r17, r25, r20)
			r20 = fma(r4, (-2.0), r21)
			r21 = fma(r10, r25, r18)
			r25 = (r1 + D[2][4])
			r10 = (r22 * r9)
			r22 = (r28 * r27)
			r18 = (r13 * r26)
			r13 = fma(r14, (-2.0), r24)
			r14 = (r8 * r28)
			r28 = fma(r10, (-2.0), r9)
			r9 = fma(r22, (-2.0), r27)
			r27 = (r2 + (-0.5))
			r2 = fma(r18, (-2.0), r26)
			r26 = (r12 + (-0.5))
			r12 = (r7 + (-0.5))
			r7 = fma(r14, (-2.0), r8)
			r14 = fma(r27, 0, r28)
			r27 = fma(r3, 1.3700000047683716, r19)
			r19 = fma(r26, 0, r9)
			r9 = A.ScaleAttr[4]
			r26 = fma(r12, 0, r2)
			r2 = fma(r3, 1.3700000047683716, r21)
			r21 = fma(r3, 1.3700000047683716, r16)
			r3 = A.LocalVecAttr[1]
			r16 = A.LocalVecAttr[2]
			r12 = A.LocalVecAttr[3]
			r28 = (r27 * r5)
			r27 = fma(r7, r1, r19)
			r19 = fma(r13, r1, r26)
			r26 = A.LocalPosAttr[1]
			r13 = A.LocalPosAttr[2]
			r7 = A.LocalPosAttr[3]
			r5 = fma(r20, r1, r14)
			r1 = (r25 * r25)
			K[15] = (r28 * D[3][3])
			r28 = sin(r27)
			r14 = (r1 * 0)
			r1 = cos(r27)
			r27 = cos(r5)
			r20 = (r6 * r2)
			r6 = sin(r5)
			r5 = cos(r19)
			r2 = (r21 * r15)
			r21 = sin(r19)
			r19 = (r14 * 0.5)
			r15 = (r19 * (-1))
			r19 = (r14 * 0.5)
			r8 = (r19 * 0)
			K[11] = (r20 * D[3][2])
			r20 = (r14 * 0.5)
			r14 = (r20 * 0)
			r20 = fma(r25, r3, r14)
			K[16] = (r2 * D[3][4])
			K[17] = (0.0 - r28)
			K[13] = (r1 * r5)
			K[28] = (r1 * r27)
			r2 = (r27 * r5)
			r3 = (r6 * r21)
			r14 = (r27 * r21)
			r27 = (r6 * r5)
			K[21] = fma(r28, r2, r3)
			K[20] = (r1 * r21)
			K[7] = (r1 * r6)
			r1 = fma(r25, r16, r15)
			r15 = fma(r20, r9, r26)
			K[8] = fma(r28, r3, r2)
			r3 = (0.0 - r27)
			K[29] = fma(r28, r14, r3)
			r3 = (0.0 - r14)
			K[12] = fma(r28, r27, r3)
			r28 = fma(r25, r12, r8)
			r8 = fma(r1, r9, r13)
			r1 = (r15 * D[4][1])
			r13 = (r15 * D[6][1])
			r25 = (r15 * D[5][1])
			r15 = fma(r28, r9, r7)
			r9 = fma(r8, D[4][2], r1)
			r1 = fma(r8, D[5][2], r25)
			r25 = fma(r15, D[4][3], r9)
			r9 = fma(r8, D[6][2], r13)
			r8 = fma(r15, D[5][3], r1)
			K[22] = (r25 + D[4][4])
			K[10] = (r8 + D[5][4])
			r8 = fma(r15, D[6][3], r9)
			K[19] = (r8 + D[6][4])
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
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[15] * r8)
			r8 = (K[11] * r6)
			r6 = (r5 * K[17])
			r9 = (K[16] * r7)
			r7 = fma(r8, K[13], r6)
			r6 = (r5 * K[28])
			r10 = fma(r8, K[21], r6)
			r6 = fma(K[20], r9, r7)
			r7 = (r5 * K[7])
			r11 = (0.0 * r5)
			r5 = fma(K[29], r9, r10)
			r10 = (0.0 + r6)
			r6 = fma(r8, K[12], r7)
			r7 = (0.0 + r5)
			r5 = (r10 * K[30])
			r12 = fma(0.0, r8, r11)
			r11 = fma(K[8], r9, r6)
			r6 = fma(r7, K[23], r5)
			r5 = (r10 * K[24])
			r8 = fma(0.0, r9, r12)
			r12 = (0.0 + r11)
			r11 = (r10 * K[18])
			r10 = fma(r7, K[9], r5)
			r5 = fma(r12, K[27], r6)
			r6 = (r8 + 1.0)
			r8 = fma(r7, K[26], r11)
			r11 = fma(r12, K[25], r10)
			r10 = fma(K[22], r6, r5)
			r5 = fma(r12, K[14], r8)
			r8 = fma(K[10], r6, r11)
			r11 = (r10 * W[11][1])
			r12 = (r10 * W[10][1])
			r7 = (r10 * W[8][1])
			r9 = (r10 * W[9][1])
			r10 = fma(K[19], r6, r5)
			r6 = fma(r8, W[11][2], r11)
			r11 = fma(r8, W[10][2], r12)
			r12 = fma(r8, W[8][2], r7)
			r7 = fma(r8, W[9][2], r9)
			r9 = fma(r10, W[11][3], r6)
			r6 = fma(r10, W[10][3], r11)
			r11 = fma(r10, W[8][3], r12)
			r12 = fma(r10, W[9][3], r7)
			r10 = (r9 + W[11][4])
			r9 = (r6 + W[10][4])
			r6 = (r11 + W[8][4])
			r11 = (r12 + W[9][4])
			r4 = r6
			r3 = r11
			r1 = r9
			r2 = r10
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

