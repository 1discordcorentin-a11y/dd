-- oink.industries
-- lua source: lua/zarev/vp/za0434/ew0434_charge__wind_copy2_copy1_copy1_copy1.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42, r43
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
			r5 = (D[9][1] * D[9][1])
			r6 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r6)
			r8 = fma(D[10][3], D[10][3], r5)
			r5 = mn(0.0, r4)
			r9 = sqrt(r8)
			r10 = (r5 + (-0.0))
			r5 = clamp(r10, 0.0, 1.0)
			r10 = (r7 > 0.0)
			r7 = (r5 + r2)
			r2 = (r9 > 0.0)
			r9 = D[10][3]
			if r10 then
				r5 = rsq(r6)
				r6 = r5
			else
				r6 = 0
			end
			r5 = r6
			if r2 then
				r6 = rsq(r8)
				r9 = r6
			end
			r6 = r9
			if (not r10) then
				r5 = 0
			end
			r9 = r5
			if (not r2) then
				r6 = 0
			end
			r8 = r6
			if r10 then
				r11 = (r5 * D[10][2])
				r12 = r11
			else
				r12 = 0
			end
			r11 = r12
			if r10 then
				r13 = (r5 * D[9][2])
				r14 = r13
			else
				r14 = 0
			end
			r13 = r14
			if r10 then
				r10 = (r5 * D[8][2])
				r9 = r10
			end
			r10 = r9
			if r2 then
				r5 = (r6 * D[10][3])
				r15 = r5
			else
				r15 = 0
			end
			if r2 then
				r5 = (r6 * D[9][3])
				r16 = r5
			else
				r16 = 0
			end
			if r2 then
				r2 = (r6 * D[8][3])
				r8 = r2
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r5 = (r4 * 2.0)
			r17 = floor(r5)
			r5 = (r1 + D[2][4])
			r18 = (r4 + r2)
			r19 = (r2 + r6)
			r20 = (r4 + r6)
			r21 = fma(r18, 0.5, (-0.5))
			r18 = fma(r19, 0.5, (-0.5))
			r19 = fma(r20, 0.5, (-0.5))
			r20 = (r17 < 0.0)
			r22 = (r20 and 1.0 or 0.0)
			r20 = (r17 > 0.0)
			r17 = (r20 and 1.0 or 0.0)
			r20 = A.LocalVecAttr[1]
			r23 = A.LocalVecAttr[2]
			r24 = A.LocalVecAttr[3]
			r25 = (0.0 - r22)
			r22 = (r25 + r17)
			r25 = (r2 * 2.0)
			r17 = floor(r25)
			r25 = (r5 * (-1/0))
			r26 = exp2(r25)
			r25 = fma((-0), r26, 0)
			r26 = (0.0 - r25)
			r25 = (r5 + r26)
			r26 = (r25 * 1)
			r25 = (r26 * 0)
			r26 = (r25 * 0)
			r27 = (r25 * (-1))
			r28 = (r25 * 0)
			r25 = (r5 * (-1/0))
			r5 = exp2(r25)
			r25 = fma(r5, (-1), 1)
			r5 = (r6 * 2.0)
			r29 = (r1 < 0.0010000000474974513)
			r30 = floor(r5)
			r5 = fma(r25, r20, r26)
			r26 = fma(r25, r23, r27)
			r27 = fma(r25, r24, r28)
			r28 = (r17 < 0.0)
			r25 = (r28 and 1.0 or 0.0)
			r28 = (r1 * (-1/0))
			r31 = exp2(r28)
			r28 = fma((-0), r31, 0)
			r31 = (0.0 - r28)
			r28 = (r1 + r31)
			r31 = (r28 * 1)
			r28 = (r31 * 0)
			r31 = (r28 * 0)
			r32 = (r28 * (-1))
			r33 = (r28 * 0)
			r28 = (r1 * (-1/0))
			r34 = exp2(r28)
			r28 = fma(r34, (-1), 1)
			r34 = (r17 > 0.0)
			r17 = (r34 and 1.0 or 0.0)
			r34 = fma(r28, r23, r32)
			r32 = fma(r28, r24, r33)
			r33 = (r3 + 0)
			r35 = (r30 < 0.0)
			r36 = (r35 and 1.0 or 0.0)
			r35 = fma(r28, r20, r31)
			r28 = r35
			r35 = r34
			r34 = r32
			if r29 then
				r29 = (r20 * r20)
				r32 = fma(r23, r23, r29)
				r29 = fma(r24, r24, r32)
				r32 = rsq(r29)
				r29 = (r32 * r20)
				r20 = (r32 * r23)
				r23 = (r32 * r24)
				r32 = fma(r29, (-0.0010000000474974513), r5)
				r29 = fma(r20, (-0.0010000000474974513), r26)
				r20 = fma(r23, (-0.0010000000474974513), r27)
				r28 = r32
				r35 = r29
				r34 = r20
			end
			r20 = (0.0 - r28)
			r28 = (r5 + r20)
			r20 = (r30 > 0.0)
			r30 = (r20 and 1.0 or 0.0)
			r20 = (0.0 - r35)
			r35 = (r26 + r20)
			r20 = (0.0 - r34)
			r34 = (r27 + r20)
			r20 = fma(r33, 0.25, 1)
			r29 = fma(r33, 0, 1)
			r32 = (r28 * D[4][1])
			r23 = (r28 * D[6][1])
			r24 = (r28 * D[5][1])
			r28 = fma(r33, 0.25, 1)
			r33 = (0.0 - r25)
			r25 = (r33 + r17)
			r17 = fma(r35, D[4][2], r32)
			r32 = fma(r35, D[6][2], r23)
			r23 = fma(r35, D[5][2], r24)
			r24 = (0.0 - r36)
			r36 = (r24 + r30)
			r24 = (r3 >= 0)
			r30 = (r24 and 1.0 or 0.0)
			r24 = fma(r34, D[4][3], r17)
			r17 = A.ScaleAttr[2]
			r35 = (r21 * 0)
			r21 = (r3 >= 1)
			r3 = (r21 and 1.0 or 0.0)
			r21 = fma(r34, D[5][3], r23)
			r23 = fma(r34, D[6][3], r32)
			r32 = (0.0 + r24)
			r24 = (r18 * 0)
			r18 = (0.0 + r21)
			r21 = fma(r35, 2.0, 0)
			r35 = (r32 * r32)
			r34 = (0.0 + r23)
			r23 = r32
			r32 = r18
			r33 = r34
			r31 = A.InitRotateAttr[1]
			r37 = A.InitRotateAttr[2]
			r38 = A.InitRotateAttr[3]
			r39 = fma(r18, r18, r35)
			r18 = fma(r30, (-1), 1)
			r35 = fma(r30, (-1), 1)
			r40 = A.ScaleAttr[3]
			r41 = fma(r30, (-1), 1)
			r42 = (0.0 - r30)
			r43 = fma(r3, r42, r30)
			r42 = fma(r34, r34, r39)
			r39 = (r19 * 0)
			r19 = sqrt(r42)
			r42 = fma(r24, 2.0, 0)
			r24 = fma(r29, r43, r35)
			r29 = fma(r20, r43, r18)
			r20 = fma(r28, r43, r41)
			r43 = fma(r39, 2.0, 0)
			r39 = (r22 * 0)
			r22 = fma(r3, 1, r24)
			r24 = (r25 * 0)
			r25 = fma(r3, 1.25, r29)
			r29 = (r36 * 0)
			r36 = fma(r3, 1.25, r20)
			r3 = (r19 < 0.0010000000474974513)
			r19 = (r22 * r17)
			r17 = (r21 * r24)
			r22 = (r7 * r25)
			r7 = (r42 * r29)
			r25 = (r43 * r39)
			r20 = (r24 * r31)
			r24 = (r36 * r40)
			r36 = fma(r17, (-2.0), r21)
			r21 = (r29 * r37)
			r29 = fma(r7, (-2.0), r42)
			r7 = fma(r25, (-2.0), r43)
			r43 = fma(r20, (-2.0), r31)
			r20 = (r39 * r38)
			if r3 then
				r3 = (r5 * D[6][1])
				r39 = (r5 * D[5][1])
				r31 = (r5 * D[4][1])
				r25 = fma(r26, D[6][2], r3)
				r3 = fma(r26, D[5][2], r39)
				r39 = fma(r26, D[4][2], r31)
				r31 = fma(r27, D[6][3], r25)
				r25 = fma(r27, D[5][3], r3)
				r3 = fma(r27, D[4][3], r39)
				r39 = (0.0 + r31)
				r31 = (0.0 + r25)
				r25 = (0.0 + r3)
				r23 = r25
				r32 = r31
				r33 = r39
			end
			r39 = (r23 * r23)
			r31 = fma(r21, (-2.0), r37)
			r21 = (r32 * r12)
			r37 = (r33 * r14)
			r25 = fma(r20, (-2.0), r38)
			r20 = (r6 + (-0.5))
			r6 = fma(r32, r32, r39)
			r39 = A.ScaleAttr[4]
			r38 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = (r37 == r21)
			K[11] = (r19 * D[3][3])
			r19 = fma(r20, 0.78539818525314331, r25)
			r25 = A.LocalPosAttr[1]
			r20 = A.LocalPosAttr[2]
			r21 = A.LocalPosAttr[3]
			r37 = fma(r33, r33, r6)
			r6 = fma(r38, 0.78539818525314331, r43)
			r43 = rsq(r37)
			K[17] = (r22 * D[3][2])
			r22 = fma(r4, 0, r31)
			r4 = fma(r7, r1, r19)
			K[20] = (r24 * D[3][4])
			r24 = fma(r36, r1, r6)
			if r2 then
				r36 = fma(r8, 0.0010000000474974513, r9)
				r10 = r36
			end
			if r2 then
				r36 = fma(r15, 0.0010000000474974513, r12)
				r11 = r36
			end
			if r2 then
				r2 = fma(r16, 0.0010000000474974513, r14)
				r13 = r2
			end
			r2 = fma(r29, r1, r22)
			r29 = (r43 * r33)
			r33 = cos(r24)
			r1 = (r43 * r32)
			r32 = (r43 * r23)
			r23 = (0.0 - r10)
			r43 = (r29 * r23)
			r23 = (0.0 - r11)
			r22 = (r1 * r23)
			r23 = fma(r5, r39, r25)
			r5 = sin(r4)
			r25 = fma(r26, r39, r20)
			r26 = cos(r4)
			r4 = fma(r27, r39, r21)
			r27 = (0.0 - r11)
			r11 = (0.0 - r43)
			r43 = fma(r32, r27, r11)
			r27 = sin(r2)
			r11 = (0.0 - r13)
			r21 = (0.0 - r22)
			r22 = fma(r29, r11, r21)
			r11 = cos(r2)
			r2 = (0.0 - r13)
			r13 = (r32 * r2)
			r2 = (r23 * D[6][1])
			r21 = (r23 * D[5][1])
			r39 = (r23 * D[4][1])
			r23 = (r22 * r22)
			r20 = (0.0 - r10)
			r10 = (0.0 - r13)
			r13 = fma(r1, r20, r10)
			r20 = sin(r24)
			r24 = (r26 * r33)
			r10 = fma(r25, D[5][2], r21)
			r21 = fma(r25, D[4][2], r39)
			r39 = fma(r43, r43, r23)
			r23 = fma(r25, D[6][2], r2)
			r2 = (r26 * r27)
			r25 = (r5 * r11)
			r14 = (r5 * r27)
			r16 = (r26 * r11)
			r26 = fma(r13, r13, r39)
			r39 = (r5 * r33)
			r5 = rsq(r26)
			r26 = fma(r4, D[5][3], r10)
			r10 = (r27 * r33)
			r27 = (0.0 - r2)
			r36 = fma(r20, r25, r27)
			r27 = fma(r4, D[4][3], r21)
			r21 = fma(r20, r14, r16)
			r15 = fma(r20, r16, r14)
			r16 = (r24 * r29)
			r14 = (0.0 - r25)
			r25 = fma(r20, r2, r14)
			r14 = (r24 * r32)
			r2 = (r11 * r33)
			r11 = fma(r4, D[6][3], r23)
			r4 = (r22 * r5)
			r22 = (r43 * r5)
			r43 = (r13 * r5)
			r5 = (r24 * r1)
			r24 = (r39 * r32)
			r13 = (r39 * r1)
			r23 = fma(r25, r4, r14)
			r14 = (0.0 - r32)
			r33 = (r20 * r14)
			r14 = (r39 * r29)
			r39 = fma(r25, r22, r5)
			r5 = fma(r21, r4, r24)
			r24 = fma(r25, r43, r16)
			K[7] = (r27 + D[4][4])
			r27 = (0.0 - r1)
			r25 = (r20 * r27)
			r27 = (0.0 - r29)
			r16 = (r20 * r27)
			r27 = (r1 * r43)
			r20 = fma(r21, r43, r14)
			r14 = (r29 * r4)
			r12 = fma(r21, r22, r13)
			r13 = (r32 * r22)
			K[9] = (r26 + D[5][4])
			r26 = (0.0 - r27)
			r27 = fma(r29, r22, r26)
			r26 = fma(r10, r22, r25)
			r25 = (K[7] * W[10][1])
			r22 = (0.0 - r14)
			r14 = fma(r32, r43, r22)
			r22 = fma(r10, r4, r33)
			r33 = (0.0 - r13)
			r13 = fma(r1, r4, r33)
			K[10] = fma(r15, r27, r23)
			r23 = (K[7] * W[11][1])
			K[22] = (r11 + D[6][4])
			r11 = fma(r10, r43, r16)
			r43 = fma(K[9], W[10][2], r25)
			K[12] = fma(r36, r27, r5)
			K[13] = fma(r15, r14, r39)
			r39 = fma(K[9], W[11][2], r23)
			K[14] = fma(r2, r27, r22)
			K[15] = fma(r15, r13, r24)
			K[19] = fma(r36, r14, r12)
			r12 = fma(K[22], W[10][3], r43)
			r43 = fma(K[22], W[11][3], r39)
			K[16] = fma(r36, r13, r20)
			K[21] = fma(r2, r14, r26)
			r14 = (r12 + W[10][4])
			r12 = (r43 + W[11][4])
			K[18] = fma(r2, r13, r11)
			r2 = fma(0.0, r14, r12)
			r13 = fma(0.0, r12, r14)
			r12 = (1.0 / r2)
			r2 = (r13 * r12)
			r12 = (0.0 - W[18][2])
			r13 = fma(r2, W[18][4], r12)
			r2 = (1.0 / r13)
			r13 = (0.0 - W[18][3])
			r12 = fma(r2, r13, (-1))
			r2 = (r12 * 0.25)
			r12 = clamp(r2, 0.0, 1.0)
			K[23] = (r12 <= 0.0)
			if (not K[23]) then
			else
				K[8] = (W[18][2] * 5.0)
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
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0.10000000149011612, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[11] * r5)
			r5 = (K[17] * r8)
			r8 = (K[20] * r7)
			r7 = (r6 * K[10])
			r9 = fma(r5, K[12], r7)
			r7 = (r6 * K[13])
			r10 = fma(r8, K[14], r9)
			r9 = (r6 * K[15])
			r6 = fma(r5, K[19], r7)
			r7 = (K[7] + r10)
			r10 = fma(r5, K[16], r9)
			r9 = fma(r8, K[21], r6)
			r6 = (0.0 + r7)
			r7 = fma(r8, K[18], r10)
			r8 = (K[9] + r9)
			r9 = (r6 * W[10][1])
			r10 = (r6 * W[11][1])
			r5 = (r6 * W[9][1])
			r11 = (K[22] + r7)
			r7 = (0.0 + r8)
			r8 = (r6 * W[8][1])
			r6 = (0.0 + r11)
			r11 = fma(r7, W[10][2], r9)
			r9 = fma(r7, W[11][2], r10)
			r10 = fma(r7, W[9][2], r5)
			r5 = fma(r7, W[8][2], r8)
			r7 = fma(r6, W[10][3], r11)
			r11 = fma(r6, W[11][3], r9)
			r9 = fma(r6, W[9][3], r10)
			r10 = fma(r6, W[8][3], r5)
			r5 = (r7 + W[10][4])
			r7 = (r11 + W[11][4])
			r11 = (r9 + W[9][4])
			r9 = (r10 + W[8][4])
			r4 = r9
			r2 = r11
			r1 = r5
			r3 = r7
			if (not K[23]) then
			else
				r1 = K[8]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

