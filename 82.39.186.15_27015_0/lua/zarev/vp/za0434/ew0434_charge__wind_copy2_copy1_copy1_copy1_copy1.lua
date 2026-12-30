-- oink.industries
-- lua source: lua/zarev/vp/za0434/ew0434_charge__wind_copy2_copy1_copy1_copy1_copy1.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41, r42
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
			r2 = (D[9][1] * D[9][1])
			r5 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = fma(D[10][3], D[10][3], r2)
			r2 = A.ScaleAttr[1]
			r7 = mn(0.0, r4)
			r8 = sqrt(r5)
			r9 = (r7 + (-0.0))
			r7 = clamp(r9, 0.0, 1.0)
			r9 = sqrt(r6)
			r10 = (r8 > 0.0)
			r8 = (r9 > 0.0)
			if r10 then
				r9 = rsq(r5)
				r5 = r9
			else
				r5 = 0
			end
			r9 = (r7 + r2)
			r7 = r5
			if (not r10) then
				r7 = 0
			end
			r5 = r7
			if r8 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if r10 then
				r6 = (r7 * D[10][2])
				r11 = r6
			else
				r11 = 0
			end
			r6 = r11
			if r10 then
				r12 = (r7 * D[9][2])
				r13 = r12
			else
				r13 = 0
			end
			r12 = r13
			if r10 then
				r10 = (r7 * D[8][2])
				r5 = r10
			end
			r10 = r5
			if (not r8) then
				r2 = 0
			end
			r7 = r2
			if r8 then
				r14 = (r2 * D[10][3])
				r15 = r14
			else
				r15 = 0
			end
			if r8 then
				r14 = (r2 * D[9][3])
				r16 = r14
			else
				r16 = 0
			end
			if r8 then
				r8 = (r2 * D[8][3])
				r7 = r8
			end
			r8 = (1.0 / r3)
			r3 = (r1 * r8)
			r8 = A.RandomAttr[2]
			r2 = A.RandomAttr[3]
			r14 = (r4 * 2.0)
			r17 = floor(r14)
			r14 = (r1 + D[2][4])
			r18 = (r8 * 2.0)
			r19 = floor(r18)
			r18 = A.LocalVecAttr[1]
			r20 = A.LocalVecAttr[2]
			r21 = A.LocalVecAttr[3]
			r22 = (r4 + r8)
			r23 = (r17 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (r1 < 0.0010000000474974513)
			r25 = (r8 + r2)
			r26 = (r4 + r2)
			r27 = fma(r22, 0.5, (-0.5))
			r22 = fma(r25, 0.5, (-0.5))
			r25 = (r17 > 0.0)
			r17 = (r25 and 1.0 or 0.0)
			r25 = fma(r26, 0.5, (-0.5))
			r26 = (0.0 - r24)
			r24 = (r26 + r17)
			r26 = (r14 * (-1/0))
			r17 = exp2(r26)
			r26 = fma((-0), r17, 0)
			r17 = (0.0 - r26)
			r26 = (r14 + r17)
			r17 = (r26 * 1)
			r26 = (r17 * 0)
			r17 = (r26 * 0)
			r28 = (r26 * (-1))
			r29 = (r26 * 0)
			r26 = (r14 * (-1/0))
			r14 = exp2(r26)
			r26 = fma(r14, (-1), 1)
			r14 = fma(r26, r18, r17)
			r17 = fma(r26, r20, r28)
			r28 = fma(r26, r21, r29)
			r26 = (r1 * (-1/0))
			r29 = exp2(r26)
			r26 = fma((-0), r29, 0)
			r29 = (0.0 - r26)
			r26 = (r1 + r29)
			r29 = (r26 * 1)
			r26 = (r29 * 0)
			r29 = (r26 * 0)
			r30 = (r26 * (-1))
			r31 = (r26 * 0)
			r26 = (r1 * (-1/0))
			r32 = exp2(r26)
			r26 = fma(r32, (-1), 1)
			r32 = (r3 >= 0)
			r33 = (r32 and 1.0 or 0.0)
			r32 = (r3 + 0)
			r34 = (r3 >= 1)
			r3 = (r34 and 1.0 or 0.0)
			r34 = fma(r26, r20, r30)
			r30 = fma(r26, r21, r31)
			r31 = fma(r26, r18, r29)
			r29 = r31
			r31 = r34
			r34 = r30
			if r23 then
				r23 = (r18 * r18)
				r30 = fma(r20, r20, r23)
				r23 = fma(r21, r21, r30)
				r30 = rsq(r23)
				r23 = (r30 * r18)
				r18 = (r30 * r20)
				r20 = (r30 * r21)
				r30 = fma(r23, (-0.0010000000474974513), r14)
				r23 = fma(r18, (-0.0010000000474974513), r17)
				r18 = fma(r20, (-0.0010000000474974513), r28)
				r29 = r30
				r31 = r23
				r34 = r18
			end
			r18 = (0.0 - r29)
			r29 = (r14 + r18)
			r18 = (r19 < 0.0)
			r23 = (r18 and 1.0 or 0.0)
			r18 = (0.0 - r31)
			r31 = (r17 + r18)
			r18 = (r19 > 0.0)
			r19 = (r18 and 1.0 or 0.0)
			r18 = fma(r32, 0.25, 1)
			r30 = fma(r32, 0, 1)
			r20 = (r29 * D[4][1])
			r21 = fma(r32, 0.25, 1)
			r32 = (r29 * D[6][1])
			r26 = (r29 * D[5][1])
			r29 = (0.0 - r23)
			r23 = (r29 + r19)
			r29 = (0.0 - r34)
			r34 = (r28 + r29)
			r29 = fma(r31, D[4][2], r20)
			r20 = fma(r31, D[6][2], r32)
			r32 = fma(r31, D[5][2], r26)
			r26 = (r2 * 2.0)
			r31 = fma(r34, D[4][3], r29)
			r29 = floor(r26)
			r26 = fma(r34, D[6][3], r20)
			r20 = fma(r34, D[5][3], r32)
			r32 = fma(r33, (-1), 1)
			r34 = (0.0 + r31)
			r31 = (0.0 + r26)
			r26 = (0.0 + r20)
			r20 = fma(r33, (-1), 1)
			r19 = A.ScaleAttr[3]
			r35 = (r27 * 0)
			r27 = (r34 * r34)
			r36 = (r29 < 0.0)
			r37 = (r36 and 1.0 or 0.0)
			r36 = r34
			r34 = r26
			r38 = r31
			r39 = fma(r26, r26, r27)
			r27 = (r29 > 0.0)
			r29 = (r27 and 1.0 or 0.0)
			r27 = A.ScaleAttr[2]
			r26 = fma(r33, (-1), 1)
			r40 = (0.0 - r3)
			r41 = fma(r33, r40, r33)
			r33 = (r25 * 0)
			r25 = fma(r31, r31, r39)
			r31 = A.InitRotateAttr[1]
			r39 = A.InitRotateAttr[2]
			r40 = A.InitRotateAttr[3]
			r42 = (0.0 - r37)
			r37 = (r42 + r29)
			r42 = (r22 * 0)
			r22 = sqrt(r25)
			r25 = fma(r18, r41, r32)
			r32 = fma(r30, r41, r26)
			r30 = fma(r21, r41, r20)
			r20 = fma(r35, 2.0, 0)
			r35 = (r23 * 0)
			r23 = fma(r3, 1.25, r25)
			r25 = fma(r3, 1, r32)
			r32 = fma(r3, 1.25, r30)
			r30 = fma(r42, 2.0, 0)
			r42 = (r24 * 0)
			r24 = (r20 * r35)
			r3 = (r22 < 0.0010000000474974513)
			r22 = (r37 * 0)
			r37 = (r32 * r19)
			r19 = fma(r33, 2.0, 0)
			r33 = (r9 * r23)
			r9 = (r25 * r27)
			r25 = fma(r24, (-2.0), r20)
			r24 = (r30 * r22)
			if r3 then
				r3 = (r14 * D[6][1])
				r20 = (r14 * D[5][1])
				r27 = (r14 * D[4][1])
				r23 = fma(r17, D[6][2], r3)
				r3 = fma(r17, D[5][2], r20)
				r20 = fma(r17, D[4][2], r27)
				r27 = fma(r28, D[6][3], r23)
				r23 = fma(r28, D[5][3], r3)
				r3 = fma(r28, D[4][3], r20)
				r20 = (0.0 + r27)
				r27 = (0.0 + r23)
				r23 = (0.0 + r3)
				r36 = r23
				r34 = r27
				r38 = r20
			end
			r20 = (r36 * r36)
			r27 = (r11 * r34)
			r23 = (r38 * r13)
			r3 = (r22 * r39)
			r22 = (r42 * r40)
			r32 = fma(r24, (-2.0), r30)
			r24 = fma(r34, r34, r20)
			r20 = (r35 * r31)
			r35 = (r19 * r42)
			r42 = (r23 == r27)
			r23 = fma(r3, (-2.0), r39)
			r3 = A.ScaleAttr[4]
			r39 = fma(r22, (-2.0), r40)
			r22 = A.LocalPosAttr[1]
			r40 = A.LocalPosAttr[2]
			r27 = A.LocalPosAttr[3]
			r30 = fma(r38, r38, r24)
			r24 = fma(r20, (-2.0), r31)
			r31 = rsq(r30)
			r30 = (r2 + (-0.5))
			r2 = (r8 + (-0.5))
			r8 = (r4 + (-0.5))
			r4 = fma(r35, (-2.0), r19)
			if r42 then
				r19 = fma(r15, 0.0010000000474974513, r11)
				r6 = r19
			end
			if r42 then
				r19 = fma(r7, 0.0010000000474974513, r5)
				r10 = r19
			end
			if r42 then
				r42 = fma(r16, 0.0010000000474974513, r13)
				r12 = r42
			end
			r42 = fma(r30, 0.78539818525314331, r39)
			r30 = fma(r2, 0, r23)
			r23 = fma(r8, 0.78539818525314331, r24)
			K[16] = (r9 * D[3][3])
			K[7] = (r33 * D[3][2])
			r33 = (r31 * r34)
			r34 = (r31 * r38)
			r38 = (r31 * r36)
			r31 = fma(r4, r1, r42)
			r4 = fma(r32, r1, r30)
			r30 = fma(r25, r1, r23)
			r25 = (0.0 - r6)
			r23 = (r33 * r25)
			r25 = (0.0 - r10)
			r1 = (r34 * r25)
			r25 = fma(r17, r3, r40)
			r40 = (0.0 - r12)
			r17 = (r38 * r40)
			r40 = fma(r14, r3, r22)
			r14 = (0.0 - r12)
			r12 = (0.0 - r23)
			r23 = fma(r34, r14, r12)
			r12 = cos(r30)
			r14 = (0.0 - r6)
			r6 = (0.0 - r1)
			r1 = fma(r38, r14, r6)
			r6 = (0.0 - r10)
			r10 = (0.0 - r17)
			r17 = fma(r33, r6, r10)
			r10 = sin(r30)
			r30 = cos(r4)
			r6 = (r40 * D[5][1])
			r14 = sin(r4)
			r4 = (r23 * r23)
			r22 = sin(r31)
			r32 = (r40 * D[6][1])
			r42 = cos(r31)
			r31 = fma(r28, r3, r27)
			K[17] = (r37 * D[3][4])
			r37 = fma(r25, D[5][2], r6)
			r6 = fma(r1, r1, r4)
			r4 = (r40 * D[4][1])
			r40 = fma(r25, D[6][2], r32)
			r32 = (r12 * r30)
			r28 = fma(r17, r17, r6)
			r6 = (r30 * r22)
			r27 = rsq(r28)
			r28 = (r22 * r14)
			r3 = (r30 * r42)
			r30 = (r12 * r22)
			r22 = (r42 * r14)
			r36 = (r12 * r42)
			r42 = (r12 * r14)
			r14 = fma(r25, D[4][2], r4)
			r25 = fma(r10, r28, r3)
			r4 = fma(r10, r3, r28)
			r3 = (0.0 - r6)
			r28 = fma(r10, r22, r3)
			r3 = (r36 * r33)
			r12 = (0.0 - r22)
			r22 = fma(r10, r6, r12)
			r12 = (r1 * r27)
			r1 = (r17 * r27)
			r17 = (r23 * r27)
			r23 = (r30 * r38)
			r27 = (r30 * r33)
			r6 = (r30 * r34)
			r30 = fma(r28, r12, r3)
			r3 = (r36 * r38)
			r9 = (r33 * r1)
			r8 = fma(r25, r17, r23)
			r23 = fma(r25, r12, r27)
			r27 = fma(r25, r1, r6)
			r6 = (0.0 - r33)
			r25 = (r10 * r6)
			r6 = fma(r28, r17, r3)
			r3 = (r34 * r17)
			r24 = (0.0 - r9)
			r9 = fma(r34, r12, r24)
			r24 = (r36 * r34)
			r36 = (0.0 - r34)
			r34 = (r10 * r36)
			r36 = fma(r42, r12, r25)
			r25 = (0.0 - r38)
			r2 = (r10 * r25)
			r25 = (r38 * r12)
			r12 = (0.0 - r3)
			r3 = fma(r38, r1, r12)
			K[15] = fma(r4, r9, r6)
			r6 = fma(r28, r1, r24)
			r28 = fma(r42, r17, r2)
			r2 = (0.0 - r25)
			r25 = fma(r33, r17, r2)
			K[21] = fma(r4, r3, r30)
			K[18] = fma(r22, r9, r8)
			K[19] = fma(r22, r3, r23)
			K[9] = fma(r32, r9, r28)
			K[20] = fma(r4, r25, r6)
			r4 = fma(r31, D[4][3], r14)
			r14 = fma(r42, r1, r34)
			K[13] = fma(r22, r25, r27)
			K[8] = fma(r32, r3, r36)
			r3 = fma(r31, D[5][3], r37)
			K[10] = (r4 + D[4][4])
			r4 = fma(r31, D[6][3], r40)
			K[11] = fma(r32, r25, r14)
			K[12] = (r3 + D[5][4])
			K[14] = (r4 + D[6][4])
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0.10000000149011612, r5)
			r5 = (K[16] * r8)
			r8 = (K[17] * r7)
			r7 = (K[7] * r6)
			r6 = (r5 * K[15])
			r9 = (r5 * K[21])
			r10 = fma(r7, K[18], r6)
			r6 = (r5 * K[20])
			r5 = fma(r7, K[19], r9)
			r9 = fma(r8, K[9], r10)
			r10 = fma(r7, K[13], r6)
			r7 = fma(r8, K[8], r5)
			r5 = (K[10] + r9)
			r9 = fma(r8, K[11], r10)
			r8 = (K[12] + r7)
			r7 = (0.0 + r5)
			r5 = (K[14] + r9)
			r9 = (0.0 + r8)
			r8 = (r7 * W[11][1])
			r10 = (r7 * W[10][1])
			r6 = (r7 * W[9][1])
			r11 = (r7 * W[8][1])
			r7 = (0.0 + r5)
			r5 = fma(r9, W[11][2], r8)
			r8 = fma(r9, W[10][2], r10)
			r10 = fma(r9, W[9][2], r6)
			r6 = fma(r9, W[8][2], r11)
			r11 = fma(r7, W[11][3], r5)
			r5 = fma(r7, W[10][3], r8)
			r8 = fma(r7, W[9][3], r10)
			r10 = fma(r7, W[8][3], r6)
			r6 = (r11 + W[11][4])
			r11 = (r5 + W[10][4])
			r5 = (r8 + W[9][4])
			r8 = (r10 + W[8][4])
			r4 = r8
			r2 = r5
			r1 = r11
			r3 = r6
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

