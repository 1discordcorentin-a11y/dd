-- oink.industries
-- lua source: lua/zarev/vp/za0405/ew0405_bullet__ring_l.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38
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
			r9 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r9 > 0.0)
			r9 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r10) then
				r12 = 0
			end
			K[27] = r12
			if r11 then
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
			r8 = (r9 + (-0.0))
			r9 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[21] = r7
			if (not r2) then
				r5 = 0
			end
			K[9] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[29] = r6
			else
				K[29] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[8] = r6
			else
				K[8] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[23] = r6
			else
				K[23] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[7] = r6
			else
				K[7] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[20] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[12] = r9
			else
				K[12] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[21] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[9] = r11
			end
			if (not r2) then
				K[20] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r4 * 2.0)
			r7 = (r4 + r2)
			r10 = (r2 + r11)
			r12 = (r4 + r11)
			r9 = fma(r7, 0.5, (-0.5))
			r7 = fma(r10, 0.5, (-0.5))
			r10 = fma(r12, 0.5, (-0.5))
			r12 = floor(r5)
			r5 = (r3 + (-0.079999998211860657))
			r6 = fma(4.2999990910292487, r5, 1.440000057220459)
			r13 = fma(4.2999990910292487, r5, 1.440000057220459)
			r14 = fma(4.2999990910292487, r5, 1.440000057220459)
			r5 = (r11 * 2.0)
			r15 = (r12 < 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = floor(r5)
			r5 = (r12 > 0.0)
			r12 = (r5 and 1.0 or 0.0)
			r5 = (r2 * 2.0)
			r17 = (r3 + 0)
			r18 = floor(r5)
			r5 = (0.0 - r16)
			r16 = (r5 + r12)
			r12 = (r3 + (-0.36000001430511475))
			r5 = fma(r17, 5.5000008381903367, 1)
			r19 = fma(r17, 5.5000008381903367, 1)
			r20 = fma(r17, 5.5000008381903367, 1)
			r17 = (r3 + (-0.61000001430511475))
			r21 = (r3 + (-0.18000000715255737))
			r22 = fma(r12, 0.40000057220458984, 2.0699999332427979)
			r23 = fma(r12, 0.40000057220458984, 2.0699999332427979)
			r24 = fma(r12, 0.40000057220458984, 2.0699999332427979)
			r12 = (r15 < 0.0)
			r25 = (r12 and 1.0 or 0.0)
			r12 = fma(0.17948701489841076, r17, 2.1700000762939453)
			r26 = fma(0.17948701489841076, r17, 2.1700000762939453)
			r27 = fma(0.17948701489841076, r17, 2.1700000762939453)
			r17 = (r15 > 0.0)
			r15 = (r17 and 1.0 or 0.0)
			r17 = fma(1.1111106695952415, r21, 1.8700000047683716)
			r28 = fma(1.1111106695952415, r21, 1.8700000047683716)
			r29 = fma(1.1111106695952415, r21, 1.8700000047683716)
			r21 = (r3 >= 0)
			r30 = (r21 and 1.0 or 0.0)
			r21 = (r18 < 0.0)
			r31 = (r21 and 1.0 or 0.0)
			r21 = (r18 > 0.0)
			r18 = (r21 and 1.0 or 0.0)
			r21 = (0.0 - r25)
			r25 = (r21 + r15)
			r15 = fma(r30, (-1), 1)
			r21 = (r1 * (-0.029146317580716615))
			r32 = fma(r30, (-1), 1)
			r33 = (0.0 - r31)
			r31 = (r33 + r18)
			r33 = (r9 * 0)
			r9 = (r7 * 0)
			r7 = (r10 * 0)
			r10 = (r3 >= 0.079999998211860657)
			r18 = (r10 and 1.0 or 0.0)
			r10 = (r31 * 0)
			r31 = fma(r33, 2.0, 0)
			r33 = exp2(r21)
			r21 = fma(r9, 2.0, 0)
			r9 = fma(r7, 2.0, 0)
			r7 = fma(r30, (-1), 1)
			r34 = (r3 >= 0.18000000715255737)
			r35 = (r34 and 1.0 or 0.0)
			r34 = (0.0 - r18)
			r36 = fma(r30, r34, r30)
			r34 = (r25 * 0)
			r25 = (r16 * 0)
			r16 = (0.0 - r35)
			r30 = fma(r18, r16, r18)
			r18 = fma(r5, r36, r7)
			r5 = A.InitRotateAttr[1]
			r7 = A.InitRotateAttr[2]
			r16 = A.InitRotateAttr[3]
			r37 = (r3 >= 0.36000001430511475)
			r38 = (r37 and 1.0 or 0.0)
			r37 = fma(r19, r36, r15)
			r19 = fma(r20, r36, r32)
			r36 = (r31 * r10)
			r32 = fma(r6, r30, r18)
			r18 = (0.0 - r38)
			r6 = fma(r35, r18, r35)
			r35 = fma(r13, r30, r37)
			r13 = A.ScaleAttr[2]
			r37 = fma(r33, (-50.000047683761295), 50.000047683761295)
			r33 = fma(r14, r30, r19)
			r14 = fma(r36, (-2.0), r31)
			r31 = fma(r17, r6, r32)
			r17 = fma(r28, r6, r35)
			r28 = (r21 * r34)
			r35 = (r1 + D[2][4])
			r1 = fma(r29, r6, r33)
			r33 = A.ScaleAttr[4]
			r29 = (r9 * r25)
			r6 = fma(r28, (-2.0), r21)
			r21 = A.LocalVecAttr[1]
			r28 = A.LocalVecAttr[2]
			r32 = A.LocalVecAttr[3]
			r36 = (r3 >= 0.61000001430511475)
			r19 = (r36 and 1.0 or 0.0)
			r36 = (r34 * r7)
			r34 = fma(r29, (-2.0), r9)
			r29 = (r10 * r5)
			r10 = (r25 * r16)
			r25 = (0.0 - r19)
			r9 = fma(r38, r25, r38)
			r25 = (r35 * r35)
			r38 = fma(r36, (-2.0), r7)
			r36 = (r3 >= 1)
			r3 = (r36 and 1.0 or 0.0)
			r36 = fma(r29, (-2.0), r5)
			r29 = fma(r10, (-2.0), r16)
			r10 = fma(r22, r9, r31)
			r22 = (r25 * 0)
			r25 = fma(r23, r9, r17)
			r17 = fma(r24, r9, r1)
			r24 = (r4 + (-0.5))
			r4 = (0.0 - r3)
			r9 = fma(r19, r4, r19)
			r19 = (r2 + (-0.5))
			r2 = (r11 + (-0.5))
			r11 = (r22 * 0.5)
			r4 = (r11 * 1)
			r11 = (r22 * 0.5)
			r1 = (r11 * 0)
			r11 = (r22 * 0.5)
			r22 = (r11 * 0)
			r11 = fma(r24, 6.2831854820251465, r36)
			r24 = fma(r2, 0.34906584024429321, r29)
			r29 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r36 = A.LocalPosAttr[3]
			r23 = fma(r19, 0.34906584024429321, r38)
			r19 = fma(r12, r9, r10)
			r10 = A.ScaleAttr[3]
			r12 = fma(r14, r37, r11)
			r14 = fma(r34, r37, r24)
			r24 = fma(r26, r9, r25)
			r26 = fma(r6, r37, r23)
			r23 = fma(r35, r21, r22)
			r21 = fma(r35, r28, r4)
			r28 = fma(r27, r9, r17)
			r17 = fma(r3, 2.2400000095367432, r24)
			r24 = sin(r12)
			r27 = cos(r12)
			r12 = fma(r35, r32, r1)
			r32 = cos(r14)
			r35 = sin(r14)
			r14 = fma(r3, 2.2400000095367432, r19)
			K[15] = sin(r26)
			r19 = (r17 * r13)
			r13 = cos(r26)
			r26 = fma(r3, 2.2400000095367432, r28)
			r3 = fma(r12, r33, r36)
			r36 = fma(r23, r33, r29)
			r29 = (r8 * r14)
			K[19] = (r19 * D[3][3])
			r19 = (r26 * r10)
			r26 = fma(r21, r33, r2)
			r2 = (r24 * r32)
			r33 = (r35 * r27)
			K[22] = (r29 * D[3][2])
			r29 = (r24 * r35)
			r21 = (r27 * r32)
			K[26] = (r19 * D[3][4])
			r19 = (0.0 - r33)
			K[25] = fma(K[15], r2, r19)
			K[30] = (r32 * r13)
			K[10] = (r24 * r13)
			K[11] = fma(K[15], r29, r21)
			K[28] = fma(K[15], r21, r29)
			K[13] = (r35 * r13)
			r35 = (0.0 - r2)
			K[14] = fma(K[15], r33, r35)
			K[16] = (r27 * r13)
			r13 = (r36 * D[6][1])
			r27 = (r36 * D[5][1])
			r35 = (r36 * D[4][1])
			r36 = fma(r26, D[6][2], r13)
			r13 = fma(r26, D[5][2], r27)
			r27 = fma(r26, D[4][2], r35)
			r35 = fma(r3, D[4][3], r27)
			r27 = fma(r3, D[5][3], r13)
			K[24] = (r35 + D[4][4])
			r35 = fma(r3, D[6][3], r36)
			K[18] = (r27 + D[5][4])
			K[17] = (r35 + D[6][4])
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
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, (-2), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[19] * r8)
			r8 = (K[22] * r6)
			r6 = (r5 * K[25])
			r9 = (K[26] * r7)
			r7 = (r5 * K[10])
			r10 = (r5 * K[11])
			r11 = (0.0 * r5)
			r5 = fma(r8, K[30], r6)
			r6 = fma(r8, K[13], r10)
			r10 = fma(K[28], r9, r5)
			r5 = (0.0 - r8)
			r12 = fma(K[15], r5, r7)
			r5 = fma(0.0, r8, r11)
			r11 = fma(K[14], r9, r6)
			r6 = (0.0 + r10)
			r10 = fma(K[16], r9, r12)
			r12 = (0.0 + r11)
			r11 = (r6 * K[29])
			r8 = fma(0.0, r9, r5)
			r5 = (r6 * K[27])
			r9 = fma(r12, K[23], r11)
			r11 = (r6 * K[8])
			r6 = (0.0 + r10)
			r10 = (r8 + 1.0)
			r8 = fma(r12, K[7], r11)
			r11 = fma(r6, K[20], r9)
			r9 = fma(r12, K[21], r5)
			r5 = fma(r6, K[12], r8)
			r8 = fma(K[24], r10, r11)
			r11 = fma(r6, K[9], r9)
			r6 = fma(K[18], r10, r5)
			r5 = (r8 * W[11][1])
			r9 = (r8 * W[9][1])
			r12 = (r8 * W[8][1])
			r7 = (r8 * W[10][1])
			r8 = fma(K[17], r10, r11)
			r11 = fma(r6, W[11][2], r5)
			r5 = fma(r6, W[9][2], r9)
			r9 = fma(r6, W[8][2], r12)
			r12 = fma(r6, W[10][2], r7)
			r7 = fma(r8, W[11][3], r11)
			r11 = fma(r8, W[9][3], r5)
			r5 = fma(r8, W[8][3], r9)
			r9 = fma(r8, W[10][3], r12)
			r8 = (r7 + W[11][4])
			r7 = (r11 + W[9][4])
			r11 = (r5 + W[8][4])
			r5 = (r9 + W[10][4])
			r2 = r11
			r4 = r7
			r1 = r5
			r3 = r8
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

