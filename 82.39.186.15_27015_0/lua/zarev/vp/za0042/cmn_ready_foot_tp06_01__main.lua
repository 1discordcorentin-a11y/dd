-- oink.industries
-- lua source: lua/zarev/vp/za0042/cmn_ready_foot_tp06_01__main.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40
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
			r2 = (D[10][1] * D[10][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[9][3], D[9][3], r2)
			r2 = fma(D[10][3], D[10][3], r6)
			r6 = A.ScaleAttr[1]
			r7 = mn(0.0, r4)
			r8 = sqrt(r5)
			r9 = (r7 + (-0.0))
			r7 = clamp(r9, 0.0, 1.0)
			r9 = sqrt(r2)
			r10 = (r8 > 0.0)
			r11 = (r9 > 0.0)
			r12 = r9
			r9 = r8
			r8 = r6
			if r10 then
				r13 = rsq(r5)
				r5 = r13
			else
				r5 = 0
			end
			r13 = (r7 + r6)
			r7 = r5
			if (not r10) then
				r7 = 0
			end
			r5 = r7
			if r11 then
				r6 = rsq(r2)
				r12 = r6
			end
			r6 = r12
			if r10 then
				r12 = (r7 * D[10][2])
				r2 = r12
			else
				r2 = 0
			end
			r12 = r2
			if r10 then
				r14 = (r7 * D[9][2])
				r15 = r14
			else
				r15 = 0
			end
			if r10 then
				r10 = (r7 * D[8][2])
				r5 = r10
			end
			if (not r11) then
				r9 = 0
			end
			r10 = r9
			if (not r11) then
				r8 = 0
			end
			r9 = r8
			if (not r11) then
				r6 = 0
			end
			r8 = r6
			if r11 then
				r7 = (r6 * D[10][3])
				r10 = r7
			end
			if r11 then
				r7 = (r6 * D[9][3])
				r9 = r7
			end
			if r11 then
				r11 = (r6 * D[8][3])
				r8 = r11
			end
			r11 = (1.0 / r3)
			r3 = (r1 * r11)
			r11 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r7 = (r4 * 2.0)
			r14 = floor(r7)
			r7 = (r4 + r11)
			r16 = (r1 + D[2][4])
			r17 = (r11 + r6)
			r18 = (r4 + r6)
			r19 = fma(r7, 0.5, (-0.5))
			r7 = fma(r17, 0.5, (-0.5))
			r17 = fma(r18, 0.5, (-0.5))
			r18 = (r16 * r16)
			r20 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r22 = A.LocalVecAttr[3]
			r23 = (r14 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = (r18 * 0)
			r18 = (r14 > 0.0)
			r14 = (r18 and 1.0 or 0.0)
			r18 = (r11 * 2.0)
			r25 = (0.0 - r24)
			r24 = (r25 + r14)
			r25 = floor(r18)
			r18 = (r1 * r1)
			r14 = (r23 * 0.5)
			r26 = (r14 * (-1))
			r14 = (r23 * 0.5)
			r27 = (r14 * 0)
			r14 = (r23 * 0.5)
			r23 = (r14 * 0)
			r14 = (r6 * 2.0)
			r28 = (r1 < 0.0010000000474974513)
			r29 = floor(r14)
			r14 = (r18 * 0)
			r18 = fma(r16, r20, r23)
			r23 = fma(r16, r21, r26)
			r26 = fma(r16, r22, r27)
			r16 = (r25 < 0.0)
			r27 = (r16 and 1.0 or 0.0)
			r16 = (r14 * 0.5)
			r30 = (r16 * (-1))
			r16 = (r14 * 0.5)
			r31 = (r16 * 0)
			r16 = (r14 * 0.5)
			r14 = (r16 * 0)
			r16 = (r25 > 0.0)
			r25 = (r16 and 1.0 or 0.0)
			r16 = (r3 + 0)
			r32 = (r29 < 0.0)
			r33 = (r32 and 1.0 or 0.0)
			r32 = fma(r1, r21, r30)
			r30 = fma(r1, r22, r31)
			r31 = fma(r1, r20, r14)
			r14 = r31
			r31 = r32
			r32 = r30
			if r28 then
				r28 = (r20 * r20)
				r30 = fma(r21, r21, r28)
				r28 = fma(r22, r22, r30)
				r30 = rsq(r28)
				r28 = (r30 * r20)
				r20 = (r30 * r21)
				r21 = (r30 * r22)
				r30 = fma(r28, (-0.0010000000474974513), r18)
				r28 = fma(r20, (-0.0010000000474974513), r23)
				r20 = fma(r21, (-0.0010000000474974513), r26)
				r14 = r30
				r31 = r28
				r32 = r20
			end
			r20 = (0.0 - r14)
			r14 = (r18 + r20)
			r20 = (0.0 - r27)
			r27 = (r20 + r25)
			r25 = (0.0 - r31)
			r31 = (r23 + r25)
			r25 = fma(r16, 0.25, 1)
			r20 = fma(r16, 0, 1)
			r28 = fma(r16, 0.25, 1)
			r16 = (r14 * D[4][1])
			r30 = (r14 * D[6][1])
			r21 = (r14 * D[5][1])
			r14 = (0.0 - r32)
			r32 = (r26 + r14)
			r14 = fma(r31, D[4][2], r16)
			r16 = fma(r31, D[6][2], r30)
			r30 = fma(r31, D[5][2], r21)
			r21 = (r19 * 0)
			r19 = (r7 * 0)
			r7 = fma(r32, D[4][3], r14)
			r14 = fma(r32, D[6][3], r16)
			r16 = fma(r32, D[5][3], r30)
			r30 = (r29 > 0.0)
			r29 = (r30 and 1.0 or 0.0)
			r30 = (r3 >= 0)
			r32 = (r30 and 1.0 or 0.0)
			r30 = (0.0 + r7)
			r7 = (0.0 + r14)
			r14 = (0.0 + r16)
			r16 = fma(r21, 2.0, 0)
			r21 = (0.0 - r33)
			r33 = (r21 + r29)
			r29 = A.ScaleAttr[3]
			r21 = (r30 * r30)
			r31 = r30
			r30 = r14
			r22 = r7
			r34 = A.InitRotateAttr[1]
			r35 = A.InitRotateAttr[2]
			r36 = A.InitRotateAttr[3]
			r37 = fma(r14, r14, r21)
			r21 = fma(r32, (-1), 1)
			r14 = A.ScaleAttr[2]
			r38 = fma(r32, (-1), 1)
			r39 = (r3 >= 1)
			r3 = (r39 and 1.0 or 0.0)
			r39 = (r17 * 0)
			r17 = fma(r32, (-1), 1)
			r40 = fma(r7, r7, r37)
			r7 = sqrt(r40)
			r40 = (0.0 - r32)
			r37 = fma(r3, r40, r32)
			r32 = (r27 * 0)
			r27 = fma(r19, 2.0, 0)
			r19 = (r33 * 0)
			r33 = fma(r39, 2.0, 0)
			r39 = fma(r25, r37, r21)
			r25 = fma(r20, r37, r38)
			r38 = fma(r28, r37, r17)
			r37 = (r16 * r32)
			r28 = (r27 * r19)
			r17 = (r24 * 0)
			r24 = fma(r3, 1.25, r39)
			r39 = (r7 < 0.0010000000474974513)
			r7 = fma(r3, 1, r25)
			r25 = fma(r3, 1.25, r38)
			r38 = fma(r37, (-2.0), r16)
			r16 = (r32 * r34)
			r32 = (r13 * r24)
			r13 = (r19 * r35)
			r19 = (r7 * r14)
			r7 = (r25 * r29)
			if r39 then
				r39 = (r18 * D[6][1])
				r29 = (r18 * D[5][1])
				r25 = (r18 * D[4][1])
				r14 = fma(r23, D[6][2], r39)
				r39 = fma(r23, D[5][2], r29)
				r29 = fma(r23, D[4][2], r25)
				r25 = fma(r26, D[6][3], r14)
				r14 = fma(r26, D[5][3], r39)
				r39 = fma(r26, D[4][3], r29)
				r29 = (0.0 + r25)
				r25 = (0.0 + r14)
				r14 = (0.0 + r39)
				r31 = r14
				r30 = r25
				r22 = r29
			end
			r29 = (r31 * r31)
			r25 = fma(r28, (-2.0), r27)
			r28 = (r30 * r2)
			r27 = (r22 * r15)
			r14 = (r17 * r36)
			r39 = fma(r16, (-2.0), r34)
			r34 = fma(r30, r30, r29)
			r29 = (r33 * r17)
			r17 = A.ScaleAttr[4]
			r16 = fma(r13, (-2.0), r35)
			r35 = (r27 == r28)
			r28 = (r4 + (-0.5))
			r4 = fma(r14, (-2.0), r36)
			r14 = fma(r22, r22, r34)
			r34 = fma(r29, (-2.0), r33)
			r29 = A.LocalPosAttr[1]
			r33 = A.LocalPosAttr[2]
			r36 = A.LocalPosAttr[3]
			r27 = (r6 + (-0.5))
			r6 = rsq(r14)
			r14 = (r11 + (-0.5))
			r11 = fma(r28, 0.087266460061073303, r39)
			K[19] = (r32 * D[3][2])
			r32 = fma(r27, 0.087266460061073303, r4)
			r4 = fma(r14, 0.087266460061073303, r16)
			r14 = r5
			r16 = r15
			if r35 then
				r27 = fma(r10, 0.0010000000474974513, r2)
				r12 = r27
			end
			if r35 then
				r27 = fma(r8, 0.0010000000474974513, r5)
				r14 = r27
			end
			if r35 then
				r35 = fma(r9, 0.0010000000474974513, r15)
				r16 = r35
			end
			r35 = fma(r38, r1, r11)
			r38 = fma(r34, r1, r32)
			r32 = (r6 * r30)
			r30 = (r6 * r22)
			r22 = (r6 * r31)
			r31 = fma(r25, r1, r4)
			K[16] = (r7 * D[3][4])
			r7 = (0.0 - r12)
			r1 = (r32 * r7)
			r7 = (0.0 - r14)
			r4 = (r30 * r7)
			K[11] = (r19 * D[3][3])
			r19 = cos(r38)
			r7 = fma(r23, r17, r33)
			r23 = sin(r38)
			r38 = (0.0 - r16)
			r33 = (0.0 - r1)
			r1 = fma(r30, r38, r33)
			r33 = (0.0 - r16)
			r16 = (r22 * r33)
			r33 = (0.0 - r12)
			r12 = (0.0 - r4)
			r4 = fma(r22, r33, r12)
			r12 = fma(r18, r17, r29)
			r18 = fma(r26, r17, r36)
			r26 = cos(r35)
			r36 = (r1 * r1)
			r17 = sin(r35)
			r35 = (0.0 - r14)
			r14 = (0.0 - r16)
			r16 = fma(r32, r35, r14)
			r14 = (r12 * D[5][1])
			r35 = (r12 * D[4][1])
			r29 = cos(r31)
			r33 = fma(r4, r4, r36)
			r36 = sin(r31)
			r31 = (r12 * D[6][1])
			r12 = fma(r7, D[5][2], r14)
			r14 = fma(r7, D[4][2], r35)
			r35 = fma(r16, r16, r33)
			r33 = (r26 * r19)
			r38 = rsq(r35)
			r35 = fma(r7, D[6][2], r31)
			r31 = fma(r18, D[5][3], r12)
			r12 = fma(r18, D[4][3], r14)
			r14 = (r29 * r26)
			r7 = (r36 * r26)
			r26 = (r17 * r36)
			r25 = (r17 * r29)
			r6 = (r33 * r32)
			r34 = (r17 * r19)
			r17 = (r29 * r19)
			r29 = (r36 * r19)
			r36 = fma(r23, r14, r26)
			r19 = (r4 * r38)
			r4 = (r16 * r38)
			r16 = (r1 * r38)
			r1 = (r33 * r22)
			r38 = (r33 * r30)
			r33 = fma(r23, r26, r14)
			r26 = (0.0 - r7)
			r14 = fma(r23, r25, r26)
			r26 = (0.0 - r25)
			r25 = fma(r23, r7, r26)
			r26 = (0.0 - r19)
			r7 = fma(r23, r26, r6)
			r26 = (0.0 - r16)
			r6 = fma(r23, r26, r1)
			r1 = (0.0 - r4)
			r26 = fma(r23, r1, r38)
			r38 = (r32 * r4)
			r23 = (r36 * r22)
			r1 = (r30 * r16)
			r11 = (r36 * r30)
			r15 = (r36 * r32)
			r36 = (r25 * r22)
			r9 = (0.0 - r38)
			r38 = fma(r30, r19, r9)
			r9 = (r22 * r19)
			r27 = fma(r17, r16, r23)
			r23 = (0.0 - r1)
			r1 = fma(r22, r4, r23)
			r22 = (r25 * r30)
			r30 = fma(r17, r4, r11)
			K[14] = fma(r34, r38, r6)
			r6 = (r25 * r32)
			r25 = fma(r17, r19, r15)
			r15 = (0.0 - r9)
			r9 = fma(r32, r16, r15)
			r15 = fma(r29, r16, r36)
			K[17] = fma(r14, r38, r27)
			K[18] = fma(r34, r1, r7)
			r7 = fma(r29, r19, r6)
			r6 = fma(r29, r4, r22)
			K[20] = fma(r34, r9, r26)
			K[15] = fma(r33, r38, r15)
			K[21] = fma(r14, r1, r25)
			K[7] = fma(r14, r9, r30)
			K[8] = fma(r33, r1, r7)
			K[9] = (r12 + D[4][4])
			r12 = fma(r18, D[6][3], r35)
			K[10] = fma(r33, r9, r6)
			K[13] = (r31 + D[5][4])
			K[12] = (r12 + D[6][4])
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
			r8 = fma(0.5, 0.10000000149011612, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[19] * r8)
			r8 = (K[16] * r7)
			r7 = (K[11] * r5)
			r5 = (r7 * K[14])
			r9 = (r7 * K[18])
			r10 = fma(r6, K[17], r5)
			r5 = (r7 * K[20])
			r7 = fma(r6, K[21], r9)
			r9 = fma(r8, K[15], r10)
			r10 = fma(r6, K[7], r5)
			r5 = fma(r8, K[8], r7)
			r7 = (K[9] + r9)
			r9 = fma(r8, K[10], r10)
			r10 = (K[13] + r5)
			r5 = (0.0 + r7)
			r7 = (K[12] + r9)
			r9 = (0.0 + r10)
			r10 = (r5 * W[11][1])
			r8 = (r5 * W[10][1])
			r6 = (r5 * W[9][1])
			r11 = (r5 * W[8][1])
			r5 = (0.0 + r7)
			r7 = fma(r9, W[11][2], r10)
			r10 = fma(r9, W[10][2], r8)
			r8 = fma(r9, W[9][2], r6)
			r6 = fma(r9, W[8][2], r11)
			r11 = fma(r5, W[11][3], r7)
			r7 = fma(r5, W[10][3], r10)
			r10 = fma(r5, W[9][3], r8)
			r8 = fma(r5, W[8][3], r6)
			r6 = (r11 + W[11][4])
			r11 = (r7 + W[10][4])
			r7 = (r10 + W[9][4])
			r10 = (r8 + W[8][4])
			r4 = r10
			r3 = r7
			r1 = r11
			r2 = r6
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

