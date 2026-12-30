-- oink.industries
-- lua source: lua/zarev/vp/za0414/ew0414_bullet__ground_rock03.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35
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
			r3 = W[18][2]
		else
			r3 = 0
		end
		if K[5] then
			r2 = (r3 * 5.0)
			K[4] = f2i(r2)
		end
		if (not K[6]) then
		else
			r2 = A.RandomAttr[1]
			r3 = A.RandomAttr[2]
			r4 = A.RandomAttr[3]
			r5 = (D[9][1] * D[9][1])
			r6 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r6)
			r6 = (r1 + D[2][4])
			r8 = A.ScaleAttr[1]
			r9 = A.ScaleAttr[2]
			r10 = A.ScaleAttr[3]
			r11 = (r2 + r3)
			r12 = mn(0.0, r2)
			r13 = fma(D[9][3], D[9][3], r7)
			r7 = (r3 + r4)
			r14 = (r2 + r4)
			r15 = fma(r11, 0.5, (-0.5))
			r11 = fma(r7, 0.5, (-0.5))
			r7 = fma(r14, 0.5, (-0.5))
			r14 = A.LocalVecAttr[1]
			r16 = A.LocalVecAttr[2]
			r17 = A.LocalVecAttr[3]
			r18 = fma(D[10][3], D[10][3], r5)
			r5 = r18
			r19 = r13
			r20 = (r12 + (-0.0))
			r12 = clamp(r20, 0.0, 1.0)
			r20 = (r3 * 2.0)
			r21 = floor(r20)
			r20 = (r12 + r8)
			r12 = (r1 < 0.0010000000474974513)
			r8 = (r6 * (-0.32192807338953117))
			r22 = exp2(r8)
			r8 = fma((-4.4814203520994171), r22, 4.4814203520994171)
			r22 = (0.0 - r8)
			r8 = (r6 + r22)
			r22 = (r8 * 5.0000002980232416)
			r8 = (r22 * 0)
			r22 = (r8 * 0)
			r23 = (r8 * (-1))
			r24 = (r8 * 0)
			r8 = (r6 * (-0.32192807338953117))
			r6 = exp2(r8)
			r8 = fma(r6, (-5.0000002980232416), 5.0000002980232416)
			r6 = (r4 * 2.0)
			r25 = (r2 * 2.0)
			r26 = floor(r6)
			r6 = floor(r25)
			r25 = fma(r8, r16, r23)
			r23 = fma(r8, r17, r24)
			r24 = fma(r8, r14, r22)
			r22 = (r21 < 0.0)
			r8 = (r22 and 1.0 or 0.0)
			r22 = (r21 > 0.0)
			r21 = (r22 and 1.0 or 0.0)
			r22 = (r1 * (-0.32192807338953117))
			r27 = exp2(r22)
			r22 = fma((-4.4814203520994171), r27, 4.4814203520994171)
			r27 = (0.0 - r22)
			r22 = (r1 + r27)
			r27 = (r22 * 5.0000002980232416)
			r22 = (r27 * 0)
			r27 = (r22 * 0)
			r28 = (r22 * (-1))
			r29 = (r22 * 0)
			r22 = (r1 * (-0.32192807338953117))
			r30 = exp2(r22)
			r22 = fma(r30, (-5.0000002980232416), 5.0000002980232416)
			r30 = fma(r22, r16, r28)
			r28 = fma(r22, r17, r29)
			r29 = fma(r22, r14, r27)
			r22 = (r26 < 0.0)
			r27 = (r22 and 1.0 or 0.0)
			r22 = r29
			r29 = r30
			r30 = r28
			if r12 then
				r12 = (r14 * r14)
				r28 = fma(r16, r16, r12)
				r12 = fma(r17, r17, r28)
				r28 = rsq(r12)
				r12 = (r28 * r14)
				r14 = (r28 * r16)
				r16 = (r28 * r17)
				r17 = fma(r12, (-0.0010000000474974513), r24)
				r12 = fma(r14, (-0.0010000000474974513), r25)
				r14 = fma(r16, (-0.0010000000474974513), r23)
				r22 = r17
				r29 = r12
				r30 = r14
			end
			r14 = (0.0 - r22)
			r22 = (r24 + r14)
			r14 = sqrt(r13)
			r12 = (0.0 - r29)
			r29 = (r25 + r12)
			r12 = (0.0 - r30)
			r30 = (r23 + r12)
			r12 = (r26 > 0.0)
			r26 = (r12 and 1.0 or 0.0)
			r12 = (0.0 - r8)
			r8 = (r12 + r21)
			r12 = (r6 < 0.0)
			r21 = (r12 and 1.0 or 0.0)
			r12 = (r22 * D[4][1])
			r17 = (r22 * D[6][1])
			r16 = (r22 * D[5][1])
			r22 = (r6 > 0.0)
			r6 = (r22 and 1.0 or 0.0)
			r22 = (0.0 - r27)
			r27 = (r22 + r26)
			r26 = fma(r29, D[4][2], r12)
			r12 = fma(r29, D[5][2], r16)
			r16 = fma(r29, D[6][2], r17)
			r17 = (0.0 - r21)
			r21 = (r17 + r6)
			r6 = (r14 > 0.0)
			r14 = (r7 * 0)
			r7 = fma(r30, D[4][3], r26)
			r26 = sqrt(r18)
			r17 = fma(r30, D[5][3], r12)
			r12 = fma(r30, D[6][3], r16)
			r16 = (r15 * 0)
			r15 = (0.0 + r7)
			r7 = (0.0 + r17)
			r17 = (r11 * 0)
			r11 = (r1 * (-0.23446521317051744))
			r1 = A.InitRotateAttr[1]
			r30 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r22 = (0.0 + r12)
			r12 = fma(r16, 2.0, 0.12217304855585098)
			r16 = (r15 * r15)
			r28 = (r21 * 0)
			r21 = fma(r17, 2.0, 0)
			r17 = fma(r14, 2.0, 0)
			r14 = (r26 > 0.0)
			r26 = r27
			r31 = r15
			r15 = r7
			r32 = r22
			r33 = fma(r7, r7, r16)
			r16 = (r8 * 0)
			r8 = exp2(r11)
			r11 = (r27 * 0)
			if r6 then
				r27 = rsq(r13)
				r26 = r27
			end
			if r14 then
				r27 = rsq(r18)
				r5 = r27
			end
			r27 = fma(r22, r22, r33)
			r22 = (r12 * r16)
			r33 = sqrt(r27)
			r27 = (r9 * 1.3600000143051147)
			r9 = (r21 * r11)
			r18 = r33
			r13 = fma(r8, (-6.6666677263049641), 6.6666677263049641)
			r8 = (r10 * 1.3600000143051147)
			r10 = (r17 * r28)
			r7 = (r28 * r29)
			r28 = fma(r22, (-2.0), r12)
			r12 = fma(r9, (-2.0), r21)
			r9 = (r4 + (-0.5))
			if r6 then
				r4 = (r26 * D[9][2])
				r19 = r4
			end
			r4 = fma(r10, (-2.0), r17)
			r10 = fma(r7, (-2.0), r29)
			r29 = (r16 * r1)
			r16 = (r33 < 0.0010000000474974513)
			r33 = r19
			r19 = r29
			if r6 then
				r7 = (r26 * D[10][2])
				r18 = r7
			end
			r7 = (r11 * r30)
			r11 = r18
			if (not r6) then
				r11 = 0
			end
			r18 = r11
			if (not r6) then
				r33 = 0
			end
			r17 = r33
			if r16 then
				r16 = (r24 * D[5][1])
				r21 = (r24 * D[6][1])
				r22 = (r24 * D[4][1])
				r34 = fma(r25, D[5][2], r16)
				r16 = fma(r25, D[6][2], r21)
				r21 = fma(r25, D[4][2], r22)
				r22 = fma(r23, D[5][3], r34)
				r34 = fma(r23, D[6][3], r16)
				r16 = fma(r23, D[4][3], r21)
				r21 = (0.0 + r22)
				r22 = (0.0 + r34)
				r34 = (0.0 + r16)
				r31 = r34
				r15 = r21
				r32 = r22
			end
			r22 = (r31 * r31)
			r21 = fma(r9, 0, r10)
			r9 = (r15 * r11)
			r10 = (r32 * r33)
			r34 = fma(r7, (-2.0), r30)
			r7 = A.ScaleAttr[4]
			r30 = r10
			r16 = r22
			if r6 then
				r35 = (r26 * D[8][2])
				r26 = r35
			else
				r26 = 6.6666677263049641
			end
			r35 = fma(r15, r15, r22)
			r22 = r26
			if (not r6) then
				r22 = 0
			end
			r6 = fma(r29, (-2.0), r1)
			r29 = (r10 == r9)
			if r14 then
				r9 = (r5 * D[10][3])
				r30 = r9
			end
			r9 = r30
			if (not r14) then
				r9 = 0
			end
			r30 = fma(r32, r32, r35)
			r35 = A.LocalPosAttr[1]
			r10 = A.LocalPosAttr[2]
			r1 = A.LocalPosAttr[3]
			if r14 then
				r26 = (r5 * D[8][3])
				r16 = r26
			end
			r26 = rsq(r30)
			r30 = r16
			if r14 then
				r16 = (r5 * D[9][3])
				r19 = r16
			end
			r16 = (r2 + (-0.5))
			r2 = r19
			if (not r14) then
				r30 = 0
			end
			r19 = r22
			if (not r14) then
				r2 = 0
			end
			r14 = (r3 + (-0.5))
			r3 = fma(r4, r13, r21)
			if r29 then
				r21 = fma(r9, 0.0010000000474974513, r11)
				r18 = r21
			end
			r21 = fma(r16, 0, r6)
			if r29 then
				r16 = fma(r30, 0.0010000000474974513, r22)
				r19 = r16
			end
			if r29 then
				r29 = fma(r2, 0.0010000000474974513, r33)
				r17 = r29
			end
			r29 = fma(r14, 6.2831854820251465, r34)
			r14 = (r26 * r15)
			r15 = (r26 * r32)
			r32 = (r26 * r31)
			r31 = fma(r28, r13, r21)
			K[17] = (r27 * D[3][3])
			r27 = fma(r12, r13, r29)
			r13 = (0.0 - r18)
			r29 = (r14 * r13)
			r13 = (0.0 - r19)
			r12 = (r15 * r13)
			r13 = (0.0 - r17)
			r21 = (r32 * r13)
			r13 = fma(r25, r7, r10)
			r10 = fma(r24, r7, r35)
			r35 = (0.0 - r17)
			r17 = (0.0 - r29)
			r29 = fma(r15, r35, r17)
			r17 = sin(r31)
			r35 = (0.0 - r18)
			r18 = (0.0 - r12)
			r12 = fma(r32, r35, r18)
			r18 = cos(r31)
			r31 = (0.0 - r19)
			r19 = (0.0 - r21)
			r21 = fma(r14, r31, r19)
			r31 = sin(r27)
			r19 = cos(r27)
			r27 = (r29 * r29)
			r35 = cos(r3)
			r24 = (r10 * D[6][1])
			r25 = (r10 * D[5][1])
			r28 = (r10 * D[4][1])
			r10 = fma(r23, r7, r1)
			r1 = (r20 * 1.3600000143051147)
			r20 = fma(r12, r12, r27)
			r27 = sin(r3)
			r3 = fma(r13, D[6][2], r24)
			r24 = fma(r13, D[5][2], r25)
			r25 = fma(r13, D[4][2], r28)
			r13 = (r17 * r31)
			r28 = (r19 * r18)
			r23 = fma(r21, r21, r20)
			r20 = (r17 * r19)
			r7 = rsq(r23)
			r23 = (r18 * r31)
			r26 = (r19 * r35)
			r19 = (r35 * r18)
			r18 = (r35 * r31)
			r31 = (r17 * r35)
			r35 = fma(r27, r28, r13)
			r17 = fma(r27, r13, r28)
			r13 = (0.0 - r23)
			r28 = fma(r27, r20, r13)
			r13 = (0.0 - r20)
			r20 = fma(r27, r23, r13)
			r13 = (r19 * r32)
			r23 = (r35 * r32)
			r34 = (r29 * r7)
			r29 = (r12 * r7)
			r12 = (r35 * r14)
			r33 = (r21 * r7)
			r7 = (r35 * r15)
			r35 = (r19 * r14)
			r21 = (r19 * r15)
			r19 = fma(r26, r34, r23)
			r23 = fma(r26, r29, r12)
			r12 = (r20 * r14)
			r2 = fma(r26, r33, r7)
			r26 = (r14 * r33)
			r7 = (0.0 - r33)
			r16 = fma(r27, r7, r21)
			r21 = (r15 * r34)
			r7 = (0.0 - r34)
			r30 = fma(r27, r7, r13)
			r7 = (0.0 - r29)
			r13 = fma(r27, r7, r35)
			r7 = (r20 * r32)
			r27 = (0.0 - r26)
			r26 = fma(r15, r29, r27)
			r27 = fma(r18, r29, r12)
			r12 = (r32 * r29)
			r29 = (r20 * r15)
			r20 = (0.0 - r21)
			r21 = fma(r32, r33, r20)
			K[19] = (r1 * D[3][2])
			K[20] = fma(r31, r26, r30)
			r30 = fma(r18, r34, r7)
			r7 = (0.0 - r12)
			r12 = fma(r14, r34, r7)
			r14 = fma(r18, r33, r29)
			K[12] = fma(r31, r21, r13)
			K[11] = (r8 * D[3][4])
			K[14] = fma(r28, r26, r19)
			K[15] = fma(r31, r12, r16)
			K[18] = fma(r28, r21, r23)
			K[16] = fma(r28, r12, r2)
			r2 = fma(r10, D[4][3], r25)
			K[21] = fma(r17, r26, r30)
			K[7] = fma(r17, r21, r27)
			K[9] = fma(r17, r12, r14)
			r17 = fma(r10, D[5][3], r24)
			K[13] = (r2 + D[4][4])
			r2 = fma(r10, D[6][3], r3)
			K[10] = (r17 + D[5][4])
			K[8] = (r2 + D[6][4])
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
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 1, r6)
			r6 = (K[17] * r5)
			r5 = (K[19] * r8)
			r8 = (r6 * K[20])
			r9 = (r6 * K[12])
			r10 = (K[11] * r7)
			r7 = fma(r5, K[14], r8)
			r8 = (r6 * K[15])
			r6 = fma(r5, K[18], r9)
			r9 = fma(r10, K[21], r7)
			r7 = fma(r5, K[16], r8)
			r5 = fma(r10, K[7], r6)
			r6 = (K[13] + r9)
			r9 = fma(r10, K[9], r7)
			r7 = (K[10] + r5)
			r5 = (0.0 + r6)
			r6 = (K[8] + r9)
			r9 = (0.0 + r7)
			r7 = (r5 * W[0][1])
			r10 = (r5 * W[1][1])
			r8 = (0.0 + r6)
			r6 = (r5 * W[2][1])
			r11 = fma(r9, W[0][2], r7)
			r7 = fma(r9, W[1][2], r10)
			r10 = fma(r9, W[2][2], r6)
			r6 = fma(r8, W[0][3], r11)
			r11 = fma(r8, W[1][3], r7)
			r7 = fma(r8, W[2][3], r10)
			r10 = (r6 + W[0][4])
			r6 = (r5 * W[3][1])
			r12 = (r11 + W[1][4])
			r11 = (r7 + W[2][4])
			r7 = (r10 * W[6][1])
			r13 = (r10 * W[7][1])
			r10 = fma(r9, W[3][2], r6)
			r6 = (r11 + (-0.05000000074505806))
			r11 = fma(r12, W[6][2], r7)
			r7 = fma(r12, W[7][2], r13)
			r13 = (r5 * W[11][1])
			r12 = fma(r8, W[3][3], r10)
			r10 = (r5 * W[9][1])
			r14 = fma(r6, W[6][3], r11)
			r11 = fma(r6, W[7][3], r7)
			r7 = (r5 * W[8][1])
			r5 = (r12 + W[3][4])
			r12 = fma(r9, W[11][2], r13)
			r13 = fma(r9, W[9][2], r10)
			r10 = fma(r9, W[8][2], r7)
			r7 = fma(r5, W[7][4], r11)
			r11 = fma(r5, W[6][4], r14)
			r5 = (1.0 / r7)
			r7 = fma(r8, W[11][3], r12)
			r12 = fma(r8, W[9][3], r13)
			r13 = fma(r8, W[8][3], r10)
			r10 = (r7 + W[11][4])
			r7 = (r12 + W[9][4])
			r3 = r10
			r12 = (r11 * r5)
			r4 = r7
			r7 = (r13 + W[8][4])
			r2 = r7
			r7 = (r12 * r10)
			r1 = r7
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

