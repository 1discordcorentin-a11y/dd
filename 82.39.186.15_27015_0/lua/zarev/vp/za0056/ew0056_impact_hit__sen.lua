-- oink.industries
-- lua source: lua/zarev/vp/za0056/ew0056_impact_hit__sen.lua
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
		r2 = r3
		if K[5] then
			r2 = W[18][2]
		end
		if K[5] then
			r3 = (r2 * 5.0)
			K[4] = f2i(r3)
		end
		if (not K[6]) then
		else
			r3 = A.RandomAttr[1]
			r2 = A.RandomAttr[2]
			r4 = (D[9][1] * D[9][1])
			r5 = A.RandomAttr[3]
			r6 = A.ScaleAttr[4]
			r7 = fma(D[9][2], D[9][2], r4)
			r4 = (D[10][1] * D[10][1])
			r8 = fma(D[10][2], D[10][2], r4)
			r4 = (r3 + r2)
			r9 = A.ScaleAttr[1]
			r10 = A.ScaleAttr[2]
			r11 = A.ScaleAttr[3]
			r12 = (r2 + r5)
			r13 = (r3 + r5)
			r14 = fma(r4, 0.5, (-0.5))
			r4 = fma(r12, 0.5, (-0.5))
			r12 = fma(r13, 0.5, (-0.5))
			r13 = (r14 * 0)
			r14 = (r4 * 0)
			r4 = (r12 * 0)
			r12 = (r11 * 1)
			r11 = (r3 * 2.0)
			r15 = floor(r11)
			r11 = fma(D[9][3], D[9][3], r7)
			r7 = (r10 * 1)
			r10 = mn(0.0, r3)
			r16 = fma(D[10][3], D[10][3], r8)
			r8 = (r2 * 2.0)
			r17 = floor(r8)
			r8 = (r10 + (-0.0))
			r10 = clamp(r8, 0.0, 1.0)
			K[9] = (r7 * D[3][3])
			r7 = r16
			r8 = (r15 < 0.0)
			r18 = (r8 and 1.0 or 0.0)
			r8 = fma(r13, 2.0, 0)
			r13 = (r15 > 0.0)
			r15 = (r13 and 1.0 or 0.0)
			r13 = fma(r14, 2.0, 0)
			r14 = fma(r4, 2.0, 0)
			K[18] = (r12 * D[3][4])
			r12 = (r17 < 0.0)
			r4 = (r12 and 1.0 or 0.0)
			r12 = (0.0 - r18)
			r18 = (r12 + r15)
			r12 = (r5 * 2.0)
			r15 = floor(r12)
			r12 = (r17 > 0.0)
			r17 = (r12 and 1.0 or 0.0)
			r12 = (r10 + r9)
			r10 = (0.0 - r4)
			r4 = (r10 + r17)
			r10 = (r15 < 0.0)
			r17 = (r10 and 1.0 or 0.0)
			r10 = (r12 * 1)
			r12 = (r15 > 0.0)
			r15 = (r12 and 1.0 or 0.0)
			r12 = sqrt(r16)
			r9 = (0.0 - r17)
			r17 = (r9 + r15)
			r15 = sqrt(r11)
			r9 = A.InitRotateAttr[1]
			r19 = A.InitRotateAttr[2]
			r20 = A.InitRotateAttr[3]
			K[16] = (r10 * D[3][2])
			r10 = (r4 * 0)
			r4 = (r15 > 0.0)
			r15 = (r17 * 0)
			r17 = (r8 * r10)
			r21 = (r18 * 0)
			r18 = (r13 * r15)
			r22 = fma(r17, (-2.0), r8)
			r17 = (r14 * r21)
			r8 = (r10 * r9)
			r10 = (r12 > 0.0)
			r12 = fma(r18, (-2.0), r13)
			r18 = (r1 + D[2][4])
			r13 = fma(r17, (-2.0), r14)
			r17 = fma(r8, (-2.0), r9)
			r9 = A.LocalVecAttr[1]
			r8 = A.LocalVecAttr[2]
			r14 = A.LocalVecAttr[3]
			r23 = (r15 * r19)
			r15 = A.LocalPosAttr[1]
			r24 = A.LocalPosAttr[2]
			r25 = A.LocalPosAttr[3]
			r26 = (r21 * r20)
			r21 = fma(r23, (-2.0), r19)
			r23 = fma(r26, (-2.0), r20)
			r26 = (r2 + (-0.5))
			r2 = (r3 + (-0.5))
			r3 = (r5 + (-0.5))
			r5 = (r18 * (-1/0))
			r20 = exp2(r5)
			r5 = fma((-0), r20, 0)
			r20 = (0.0 - r5)
			r5 = (r18 + r20)
			r20 = (r5 * 1)
			r5 = (r20 * 0)
			r20 = (r5 * 0)
			r19 = (r5 * (-1))
			r27 = (r5 * 0)
			r5 = (r18 * (-1/0))
			r18 = exp2(r5)
			r5 = fma(r18, (-1), 1)
			r18 = fma(r26, 0, r21)
			r21 = fma(r2, 0.17453292012214661, r17)
			r2 = fma(r3, 0, r23)
			r23 = fma(r5, r9, r20)
			r20 = fma(r5, r8, r19)
			r19 = fma(r5, r14, r27)
			r27 = fma(r12, r1, r18)
			r18 = fma(r22, r1, r21)
			r22 = fma(r13, r1, r2)
			r13 = fma(r23, r6, r15)
			r15 = fma(r20, r6, r24)
			r24 = fma(r19, r6, r25)
			r25 = cos(r18)
			r6 = cos(r22)
			r2 = sin(r18)
			r18 = cos(r27)
			r21 = sin(r27)
			r27 = (r13 * D[6][1])
			r12 = (r13 * D[5][1])
			r5 = (r13 * D[4][1])
			r13 = (r1 * (-1/0))
			r3 = exp2(r13)
			r13 = fma((-0), r3, 0)
			r3 = (0.0 - r13)
			r13 = (r1 + r3)
			r3 = (r13 * 1)
			r13 = (r3 * 0)
			r3 = (r13 * 0)
			r17 = (r13 * (-1))
			r26 = (r13 * 0)
			r13 = (r1 * (-1/0))
			r28 = exp2(r13)
			r13 = fma(r28, (-1), 1)
			r28 = fma(r15, D[6][2], r27)
			r27 = fma(r15, D[5][2], r12)
			r12 = fma(r15, D[4][2], r5)
			r15 = sin(r22)
			r22 = (r1 < 0.0010000000474974513)
			r1 = (r18 * r25)
			r5 = (r21 * r25)
			r29 = (r25 * r6)
			r25 = (r2 * r21)
			r30 = (r2 * r18)
			r31 = (r2 * r6)
			r2 = fma(r24, D[6][3], r28)
			r28 = (r18 * r6)
			r18 = (r21 * r6)
			r21 = fma(r24, D[5][3], r27)
			r27 = fma(r24, D[4][3], r12)
			r12 = fma(r15, r1, r25)
			r24 = fma(r15, r25, r1)
			r1 = (0.0 - r5)
			r25 = fma(r15, r30, r1)
			r1 = (0.0 - r30)
			r30 = fma(r15, r5, r1)
			r5 = fma(r13, r8, r17)
			r17 = fma(r13, r14, r26)
			r26 = fma(r13, r9, r3)
			r3 = r26
			r26 = r5
			r5 = r17
			if r22 then
				r22 = (r9 * r9)
				r17 = fma(r8, r8, r22)
				r22 = fma(r14, r14, r17)
				r17 = rsq(r22)
				r22 = (r17 * r9)
				r9 = (r17 * r8)
				r8 = (r17 * r14)
				r17 = fma(r22, (-0.0010000000474974513), r23)
				r22 = fma(r9, (-0.0010000000474974513), r20)
				r9 = fma(r8, (-0.0010000000474974513), r19)
				r3 = r17
				r26 = r22
				r5 = r9
			end
			r9 = (0.0 - r3)
			r3 = (r23 + r9)
			r9 = (0.0 - r26)
			r26 = (r20 + r9)
			r9 = (0.0 - r5)
			r5 = (r19 + r9)
			r9 = (r3 * D[4][1])
			r22 = (r3 * D[6][1])
			r17 = (r3 * D[5][1])
			r3 = fma(r26, D[4][2], r9)
			r9 = fma(r26, D[6][2], r22)
			r22 = fma(r26, D[5][2], r17)
			K[13] = (r27 + D[4][4])
			r27 = fma(r5, D[4][3], r3)
			K[15] = (r21 + D[5][4])
			r21 = fma(r5, D[6][3], r9)
			r9 = fma(r5, D[5][3], r22)
			r22 = (0.0 - W[17][1])
			r3 = (K[13] + r22)
			r22 = (0.0 + r27)
			K[12] = (r2 + D[6][4])
			r2 = (0.0 + r9)
			r9 = (r22 * r22)
			r27 = (0.0 - W[17][2])
			r17 = (K[15] + r27)
			r27 = (r3 * r3)
			r3 = (0.0 + r21)
			r21 = fma(r2, r2, r9)
			r9 = fma(r17, r17, r27)
			r27 = r22
			r22 = r2
			r2 = r3
			r17 = r5
			if r4 then
				r5 = rsq(r11)
				r11 = r5
			else
				r11 = 0
			end
			r5 = fma(r3, r3, r21)
			r21 = (0.0 - W[17][3])
			r3 = (K[12] + r21)
			r21 = sqrt(r5)
			r5 = fma(r3, r3, r9)
			r9 = sqrt(r5)
			r5 = (r21 < 0.0010000000474974513)
			r21 = mn(r9, 5)
			r9 = r11
			if r4 then
				r3 = (r11 * D[10][2])
				r26 = r3
			else
				r26 = 0
			end
			r3 = r26
			if r4 then
				r26 = (r11 * D[9][2])
				r8 = r26
			else
				r8 = 0
			end
			K[22] = (r21 * 0.20000000000000001)
			r21 = r8
			if (not r4) then
				r3 = 0
			end
			if (not r4) then
				r21 = 0
			end
			r8 = r21
			if r5 then
				r5 = (r23 * D[6][1])
				r26 = (r23 * D[5][1])
				r14 = (r23 * D[4][1])
				r23 = fma(r20, D[6][2], r5)
				r5 = fma(r20, D[5][2], r26)
				r26 = fma(r20, D[4][2], r14)
				r14 = fma(r19, D[6][3], r23)
				r23 = fma(r19, D[5][3], r5)
				r5 = fma(r19, D[4][3], r26)
				r19 = (0.0 + r14)
				r14 = (0.0 + r23)
				r23 = (0.0 + r5)
				r27 = r23
				r22 = r14
				r2 = r19
			end
			if r10 then
				r19 = rsq(r16)
				r17 = r19
			end
			r19 = (r27 * r27)
			r16 = (r22 * r3)
			r14 = (r2 * r21)
			r23 = fma(r22, r22, r19)
			r5 = (r14 == r16)
			r16 = fma(r2, r2, r23)
			r14 = rsq(r16)
			r16 = r19
			r19 = r23
			if r4 then
				r23 = (r11 * D[8][2])
				r9 = r23
			end
			r23 = r9
			if r10 then
				r9 = (r17 * D[8][3])
				r7 = r9
			end
			r9 = r7
			if r10 then
				r7 = (r17 * D[9][3])
				r16 = r7
			end
			r7 = r16
			if (not r4) then
				r23 = 0
			end
			r4 = r23
			if r10 then
				r16 = (r17 * D[10][3])
				r19 = r16
			end
			r16 = r19
			if (not r10) then
				r7 = 0
			end
			if (not r10) then
				r9 = 0
			end
			if (not r10) then
				r16 = 0
			end
			r10 = (r14 * r22)
			r22 = r3
			if r5 then
				r19 = fma(r9, 0.0010000000474974513, r23)
				r4 = r19
			end
			r19 = (r14 * r2)
			if r5 then
				r2 = fma(r16, 0.0010000000474974513, r3)
				r22 = r2
			end
			if r5 then
				r5 = fma(r7, 0.0010000000474974513, r21)
				r8 = r5
			end
			r5 = (r14 * r27)
			r14 = (0.0 - r4)
			r27 = (r19 * r14)
			r14 = (0.0 - r22)
			r21 = (r10 * r14)
			r14 = (0.0 - r8)
			r7 = (0.0 - r21)
			r21 = fma(r19, r14, r7)
			r14 = (0.0 - r22)
			r22 = (0.0 - r27)
			r27 = fma(r5, r14, r22)
			r14 = (0.0 - r8)
			r8 = (r5 * r14)
			r14 = (r21 * r21)
			r22 = (0.0 - r4)
			r4 = (0.0 - r8)
			r8 = fma(r10, r22, r4)
			r4 = fma(r27, r27, r14)
			r14 = fma(r8, r8, r4)
			r4 = rsq(r14)
			r14 = (r12 * r10)
			r22 = (r12 * r19)
			r7 = (r21 * r4)
			r21 = (r29 * r5)
			r2 = (r29 * r10)
			r3 = (r27 * r4)
			r27 = (r8 * r4)
			r4 = (r29 * r19)
			r29 = (r12 * r5)
			r12 = (0.0 - r7)
			r8 = fma(r15, r12, r21)
			r21 = (0.0 - r3)
			r12 = fma(r15, r21, r2)
			r2 = fma(r28, r3, r14)
			r14 = (0.0 - r27)
			r21 = fma(r15, r14, r4)
			r14 = (r10 * r27)
			r15 = fma(r28, r7, r29)
			r29 = (r5 * r3)
			r4 = (r19 * r7)
			r16 = fma(r28, r27, r22)
			r28 = (0.0 - r14)
			r14 = fma(r19, r3, r28)
			r28 = (0.0 - r29)
			r29 = fma(r10, r7, r28)
			r28 = (0.0 - r4)
			r4 = fma(r5, r27, r28)
			r28 = (r30 * r5)
			r5 = (r30 * r10)
			r10 = (r30 * r19)
			K[10] = fma(r31, r14, r8)
			K[14] = fma(r31, r4, r12)
			K[11] = fma(r31, r29, r21)
			r31 = fma(r18, r7, r28)
			r28 = fma(r18, r3, r5)
			r3 = fma(r18, r27, r10)
			K[21] = fma(r25, r14, r15)
			K[20] = fma(r25, r4, r2)
			K[7] = fma(r25, r29, r16)
			K[8] = fma(r24, r14, r31)
			K[19] = fma(r24, r4, r28)
			K[17] = fma(r24, r29, r3)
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
			r8 = fma(0.5, (-0.40000000596046448), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[9] * r8)
			r8 = (K[18] * r7)
			r7 = (K[16] * r6)
			r6 = (r5 * K[10])
			r9 = (r5 * K[11])
			r10 = fma(r7, K[21], r6)
			r6 = (r5 * K[14])
			r5 = fma(r7, K[7], r9)
			r9 = fma(r8, K[8], r10)
			r10 = fma(r7, K[20], r6)
			r6 = (0.0 + r9)
			r9 = fma(r8, K[19], r10)
			r10 = fma(r8, K[17], r5)
			r8 = fma(K[22], r6, K[13])
			r6 = (0.0 + r9)
			r9 = (0.0 + r10)
			r10 = (r8 * W[11][1])
			r5 = (r8 * W[10][1])
			r7 = fma(K[22], r6, K[15])
			r6 = fma(K[22], r9, K[12])
			r9 = (r8 * W[9][1])
			r11 = (r8 * W[8][1])
			r8 = fma(r7, W[11][2], r10)
			r10 = fma(r7, W[10][2], r5)
			r5 = fma(r7, W[9][2], r9)
			r9 = fma(r7, W[8][2], r11)
			r11 = fma(r6, W[11][3], r8)
			r8 = fma(r6, W[10][3], r10)
			r10 = fma(r6, W[9][3], r5)
			r5 = fma(r6, W[8][3], r9)
			r9 = (r11 + W[11][4])
			r11 = (r8 + W[10][4])
			r8 = (r10 + W[9][4])
			r10 = (r5 + W[8][4])
			r2 = r10
			r3 = r8
			r1 = r11
			r4 = r9
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

