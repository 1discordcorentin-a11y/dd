-- oink.industries
-- lua source: lua/zarev/vp/za0420/ew0420_bullet__ice.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39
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
			r2 = sqrt(r5)
			r7 = mn(0.0, r4)
			r8 = sqrt(r6)
			r9 = (r7 + (-0.0))
			r7 = clamp(r9, 0.0, 1.0)
			r9 = (r2 > 0.0)
			r2 = A.ScaleAttr[1]
			r10 = (r8 > 0.0)
			if r9 then
				r8 = rsq(r5)
				r5 = r8
			else
				r5 = 0
			end
			r8 = r5
			if r10 then
				r5 = rsq(r6)
				r6 = r5
			else
				r6 = 0
			end
			r5 = r6
			if (not r9) then
				r8 = 0
			end
			r6 = r8
			if (not r10) then
				r5 = 0
			end
			r11 = (r7 + r2)
			r2 = r5
			if r9 then
				r7 = (r8 * D[10][2])
				r12 = r7
			else
				r12 = 0
			end
			r7 = r12
			if r9 then
				r13 = (r8 * D[9][2])
				r14 = r13
			else
				r14 = 0
			end
			r13 = r14
			if r10 then
				r15 = (r5 * D[10][3])
				r16 = r15
			else
				r16 = 0
			end
			if r10 then
				r15 = (r5 * D[9][3])
				r17 = r15
			else
				r17 = 0
			end
			if r9 then
				r9 = (r8 * D[8][2])
				r6 = r9
			end
			r9 = r6
			if r10 then
				r10 = (r5 * D[8][3])
				r2 = r10
			end
			r10 = (1.0 / r3)
			r3 = (r1 * r10)
			r10 = A.LocalDiffAttr[1]
			r5 = A.LocalDiffAttr[2]
			r8 = A.LocalDiffAttr[3]
			r15 = A.RandomAttr[3]
			r18 = A.RandomAttr[2]
			r19 = A.LocalPosAttr[1]
			r20 = A.LocalPosAttr[2]
			r21 = A.LocalPosAttr[3]
			r22 = (r10 * D[6][1])
			r23 = (r10 * D[5][1])
			r24 = (r10 * D[4][1])
			r10 = (r4 + r15)
			r25 = fma(r5, D[6][2], r22)
			r22 = fma(r5, D[5][2], r23)
			r23 = (r4 + r18)
			r26 = (r18 + r15)
			r27 = fma(r5, D[4][2], r24)
			r5 = fma(r10, 0.5, (-0.5))
			r10 = fma(r23, 0.5, (-0.5))
			r23 = fma(r26, 0.5, (-0.5))
			r26 = (r19 * D[6][1])
			r24 = (r19 * D[4][1])
			r28 = (r19 * D[5][1])
			r19 = fma(r20, D[6][2], r26)
			r26 = fma(r20, D[4][2], r24)
			r24 = fma(r20, D[5][2], r28)
			r28 = (r4 * 2.0)
			r20 = floor(r28)
			r28 = fma(r8, D[4][3], r27)
			r27 = fma(r21, D[6][3], r19)
			r19 = (r20 < 0.0)
			r29 = (r19 and 1.0 or 0.0)
			r19 = (r20 > 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = (r18 * 2.0)
			r30 = floor(r19)
			r19 = (0.0 - r29)
			r29 = (r19 + r20)
			r20 = fma(r8, D[6][3], r25)
			r25 = fma(r8, D[5][3], r22)
			r22 = (r3 + 0)
			r8 = (r15 * 2.0)
			r19 = floor(r8)
			r8 = fma(r22, 0, 1)
			r31 = fma(r22, 0, 1)
			r32 = fma(r22, 0, 1)
			r22 = (r30 < 0.0)
			r33 = (r22 and 1.0 or 0.0)
			r22 = fma(r21, D[4][3], r26)
			r26 = fma(r21, D[5][3], r24)
			r21 = (r30 > 0.0)
			r30 = (r21 and 1.0 or 0.0)
			r21 = (r3 >= 0)
			r24 = (r21 and 1.0 or 0.0)
			r21 = (r19 < 0.0)
			r34 = (r21 and 1.0 or 0.0)
			r21 = (r19 > 0.0)
			r19 = (r21 and 1.0 or 0.0)
			r21 = (r10 * 0)
			r10 = (0.0 - r33)
			r33 = (r10 + r30)
			r10 = (r3 >= 1)
			r3 = (r10 and 1.0 or 0.0)
			r10 = fma(r24, (-1), 1)
			r30 = (0.0 - r34)
			r34 = (r30 + r19)
			r30 = fma(r24, (-1), 1)
			r19 = fma(r24, (-1), 1)
			r35 = (r23 * 0)
			r23 = fma(r21, 2.0, 0)
			r21 = (0.0 - r3)
			r36 = fma(r24, r21, r24)
			r21 = (0.0 + r20)
			r20 = (r5 * 0)
			r5 = (0.0 + r25)
			r25 = fma(r35, 2.0, (-0.087266460061073303))
			r35 = (r33 * 0)
			r33 = fma(r8, r36, r10)
			r10 = fma(r31, r36, r30)
			r31 = A.ScaleAttr[2]
			r30 = fma(r20, 2.0, 0)
			r20 = fma(r32, r36, r19)
			r36 = A.InitRotateAttr[1]
			r32 = A.InitRotateAttr[2]
			r19 = A.InitRotateAttr[3]
			r8 = (r21 + 9.99999997E-07)
			r21 = (r34 * 0)
			r34 = A.ScaleAttr[3]
			r24 = (r29 * 0)
			r29 = (r5 * r12)
			r37 = (r8 * r14)
			r38 = fma(r3, 1, r33)
			r33 = fma(r3, 1, r10)
			r10 = fma(r3, 1, r20)
			r3 = (r30 * r24)
			r20 = (r37 == r29)
			r37 = (r23 * r35)
			r29 = (r25 * r21)
			r39 = (r21 * r32)
			r21 = (r24 * r19)
			r24 = fma(r3, (-2.0), r30)
			r30 = (r11 * r38)
			r38 = fma(r37, (-2.0), r23)
			r37 = (r35 * r36)
			r35 = fma(r39, (-2.0), r32)
			r32 = fma(r21, (-2.0), r19)
			r19 = fma(r37, (-2.0), r36)
			r36 = (r10 * r34)
			r34 = fma(r29, (-2.0), r25)
			r25 = (r33 * r31)
			r33 = (0.0 + r28)
			r28 = (r4 + (-0.5))
			r4 = (r18 + (-0.5))
			r18 = (r33 * r33)
			r31 = fma(r4, 0, r35)
			r35 = fma(r5, r5, r18)
			if r20 then
				r18 = fma(r16, 0.0010000000474974513, r12)
				r7 = r18
			end
			r18 = (r15 + (-0.5))
			if r20 then
				r15 = fma(r2, 0.0010000000474974513, r6)
				r9 = r15
			end
			r15 = fma(r8, r8, r35)
			K[9] = (r25 * D[3][3])
			r25 = rsq(r15)
			r15 = fma(r28, 0, r19)
			r28 = fma(r18, 0, r32)
			if r20 then
				r20 = fma(r17, 0.0010000000474974513, r14)
				r13 = r20
			end
			r20 = fma(r38, r1, r15)
			r15 = (r5 * r25)
			r5 = (r8 * r25)
			K[13] = (r30 * D[3][2])
			r30 = (r33 * r25)
			r33 = (0.0 - r7)
			r25 = (r15 * r33)
			r33 = (0.0 - r9)
			r8 = (r5 * r33)
			r33 = fma(r34, r1, r31)
			r34 = fma(r24, r1, r28)
			r28 = (0.0 - r13)
			r24 = (0.0 - r25)
			r25 = fma(r5, r28, r24)
			r24 = (0.0 - r7)
			r7 = (0.0 - r8)
			r8 = fma(r30, r24, r7)
			r7 = sin(r33)
			r24 = (0.0 - r13)
			r13 = (r30 * r24)
			r24 = cos(r33)
			r33 = (r25 * r25)
			r28 = cos(r34)
			r1 = (0.0 - r9)
			r9 = (0.0 - r13)
			r13 = fma(r15, r1, r9)
			r1 = cos(r20)
			K[21] = (r36 * D[3][4])
			r36 = sin(r20)
			r20 = fma(r8, r8, r33)
			r33 = sin(r34)
			r34 = fma(r13, r13, r20)
			r20 = rsq(r34)
			r34 = (r24 * r28)
			r9 = (r24 * r1)
			r31 = (r7 * r1)
			r38 = (r1 * r28)
			r1 = (r36 * r24)
			r24 = (r36 * r7)
			r17 = (r36 * r28)
			r36 = (r7 * r28)
			K[7] = (r22 + D[4][4])
			r22 = (r38 * r5)
			r28 = (0.0 - r31)
			r7 = fma(r33, r1, r28)
			r28 = fma(r33, r9, r24)
			r14 = fma(r33, r24, r9)
			r24 = (0.0 - r1)
			r1 = fma(r33, r31, r24)
			r31 = (r8 * r20)
			r8 = (r25 * r20)
			r25 = (r13 * r20)
			r20 = (r38 * r30)
			r13 = (r38 * r15)
			r38 = (r28 * r30)
			r24 = (r1 * r30)
			r9 = (r30 * r31)
			r32 = (0.0 - r25)
			r18 = fma(r33, r32, r22)
			r22 = (0.0 - r8)
			r32 = fma(r33, r22, r20)
			r22 = (0.0 - r31)
			r20 = fma(r33, r22, r13)
			r22 = fma(r34, r8, r38)
			r38 = fma(r36, r8, r24)
			r24 = (0.0 - r9)
			r9 = fma(r15, r8, r24)
			r24 = (r5 * r8)
			r8 = (r15 * r25)
			r33 = (r28 * r15)
			r13 = (r28 * r5)
			r28 = (r1 * r15)
			r15 = (r1 * r5)
			r1 = (0.0 - r24)
			r24 = fma(r30, r25, r1)
			r30 = (0.0 - r8)
			r8 = fma(r5, r31, r30)
			r5 = fma(r34, r31, r33)
			r33 = fma(r34, r25, r13)
			r34 = fma(r36, r31, r28)
			r31 = fma(r36, r25, r15)
			K[16] = fma(r17, r9, r18)
			K[15] = fma(r17, r8, r32)
			K[18] = fma(r17, r24, r20)
			K[17] = fma(r7, r8, r22)
			K[20] = fma(r7, r24, r5)
			K[19] = fma(r7, r9, r33)
			K[8] = fma(r14, r24, r34)
			K[10] = fma(r14, r9, r31)
			K[12] = fma(r14, r8, r38)
			K[14] = (r26 + D[5][4])
			K[11] = (r27 + D[6][4])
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[9] * r5)
			r5 = (K[13] * r8)
			r8 = (K[21] * r7)
			r7 = (r6 * K[15])
			r9 = (r6 * K[16])
			r10 = (r6 * K[18])
			r6 = fma(r5, K[17], r7)
			r7 = fma(r5, K[19], r9)
			r9 = fma(r5, K[20], r10)
			r10 = fma(r8, K[12], r6)
			r6 = fma(r8, K[10], r7)
			r7 = fma(r8, K[8], r9)
			r9 = (K[7] + r10)
			r10 = (K[14] + r7)
			r7 = (0.0 + r9)
			r9 = (K[11] + r6)
			r6 = (0.0 + r10)
			r10 = (0.0 + r9)
			r9 = (r7 * W[10][1])
			r8 = (r7 * W[8][1])
			r5 = (r7 * W[11][1])
			r11 = (r7 * W[9][1])
			r7 = fma(r6, W[10][2], r9)
			r9 = fma(r6, W[8][2], r8)
			r8 = fma(r6, W[11][2], r5)
			r5 = fma(r6, W[9][2], r11)
			r6 = fma(r10, W[10][3], r7)
			r7 = fma(r10, W[8][3], r9)
			r9 = fma(r10, W[11][3], r8)
			r8 = fma(r10, W[9][3], r5)
			r10 = (r6 + W[10][4])
			r6 = (r7 + W[8][4])
			r7 = (r9 + W[11][4])
			r9 = (r8 + W[9][4])
			r3 = r6
			r4 = r9
			r1 = r10
			r2 = r7
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

