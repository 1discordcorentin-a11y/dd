-- oink.industries
-- lua source: lua/zarev/vp/za0076/ew0076_charge__core.lua
local H = ...
local abs = H.abs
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
			r3 = (r1 + 0)
			r4 = (D[8][1] * D[8][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = (r2 * 0)
			r7 = A.RandomAttr[2]
			r8 = fma(r3, 0.20000000000000001, r6)
			r6 = fma(D[10][2], D[10][2], r4)
			r4 = A.ScaleAttr[1]
			r3 = A.ScaleAttr[2]
			r9 = A.ScaleAttr[3]
			r10 = (D[9][1] * D[9][1])
			r11 = A.RandomAttr[3]
			r12 = fma(D[8][3], D[8][3], r5)
			r5 = sqrt(r12)
			r13 = fma(D[9][2], D[9][2], r10)
			r10 = mn(0.0, r2)
			r14 = (r7 * 2.0)
			r15 = floor(r14)
			r14 = (r2 * 2.0)
			r16 = (r10 + (-0.0))
			r10 = clamp(r16, 0.0, 1.0)
			r16 = floor(r14)
			r14 = (r9 * 1)
			r9 = (r3 * 1)
			r3 = fma(D[9][3], D[9][3], r13)
			r13 = fma(D[10][3], D[10][3], r6)
			r6 = (r11 * 2.0)
			r17 = (r15 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = floor(r6)
			r6 = (r15 > 0.0)
			r15 = (r6 and 1.0 or 0.0)
			r6 = (r10 + r4)
			r10 = sqrt(r3)
			r4 = (r7 + r11)
			r19 = (r5 > 0.0)
			r5 = (r16 < 0.0)
			r20 = (r5 and 1.0 or 0.0)
			r5 = (r16 > 0.0)
			r16 = (r5 and 1.0 or 0.0)
			r5 = (0.0 - r18)
			r18 = (r5 + r15)
			r5 = (r2 + r7)
			r15 = (r17 < 0.0)
			r21 = (r15 and 1.0 or 0.0)
			r15 = (r17 > 0.0)
			r17 = (r15 and 1.0 or 0.0)
			r15 = (0.0 - r20)
			r20 = (r15 + r16)
			r16 = fma(r4, 0.5, (-0.5))
			r4 = fma(r5, 0.5, (-0.5))
			r5 = (r8 * 6.28318548)
			r15 = (0.0 - r21)
			r21 = (r15 + r17)
			r17 = floor(r8)
			r15 = (r2 + r11)
			r22 = (r10 > 0.0)
			r10 = r12
			r23 = r3
			r24 = r13
			r25 = fma(r15, 0.5, (-0.5))
			r15 = cos(r5)
			r5 = (r4 * 0)
			r4 = (r16 * 0)
			r16 = (r18 * 0)
			r18 = (0.0 - r17)
			r17 = (r8 + r18)
			r8 = sqrt(r13)
			r18 = (r21 * 0)
			r21 = (r25 * 0)
			r25 = A.ScaleAttr[4]
			r26 = fma(r5, 2.0, 0)
			r5 = fma(r4, 2.0, 0.087266460061073303)
			r4 = A.InitRotateAttr[1]
			r27 = A.InitRotateAttr[2]
			r28 = A.InitRotateAttr[3]
			r29 = (r20 * 0)
			K[12] = (r8 > 0.0)
			r8 = fma(r15, 0.5, 0.5)
			r15 = (r17 >= 0.5)
			r20 = (r15 and 1.0 or 0.0)
			r15 = fma(r21, 2.0, 0)
			r21 = (r26 * r16)
			r30 = fma(r17, (-0.10000000149011612), 1.0)
			r17 = fma(r8, (-0.10000000149011612), 1.0)
			r8 = fma(r20, (-0.10000000149011612), 0.10000000149011612)
			r20 = A.LocalPosAttr[1]
			r31 = A.LocalPosAttr[2]
			r32 = A.LocalPosAttr[3]
			r33 = (r1 + D[2][4])
			r34 = A.LocalVecAttr[1]
			r35 = A.LocalVecAttr[2]
			r36 = A.LocalVecAttr[3]
			r37 = (r5 * r18)
			r38 = fma(r21, (-2.0), r26)
			r26 = (r17 * 1)
			r17 = (r16 * r4)
			r16 = (r33 * r33)
			r21 = fma(r37, (-2.0), r5)
			r37 = (r15 * r29)
			r5 = (r29 * r28)
			r29 = (r18 * r27)
			r18 = (r16 * 0)
			r16 = fma(r17, (-2.0), r4)
			r4 = fma(r37, (-2.0), r15)
			r37 = fma(r5, (-2.0), r28)
			r28 = fma(r29, (-2.0), r27)
			r27 = (r18 * 0.5)
			r29 = (r27 * (-1))
			r27 = (r18 * 0.5)
			r5 = (r27 * 0)
			r27 = (r18 * 0.5)
			r18 = (r27 * 0)
			r27 = (r7 + (-0.5))
			r7 = (r2 + (-0.5))
			if r19 then
				r2 = rsq(r12)
				r10 = r2
			end
			r2 = (r11 + (-0.5))
			r11 = r10
			if r22 then
				r12 = rsq(r3)
				r23 = r12
			end
			r12 = abs(r30)
			r30 = (r12 + (-0.0))
			r12 = (0.0 - r8)
			r8 = (r12 + 1.0)
			r12 = (r6 * 1)
			r6 = fma(r27, 0, r28)
			r28 = fma(r33, r34, r18)
			r18 = fma(r7, 0, r16)
			r7 = fma(r2, 0, r37)
			r2 = fma(r33, r35, r29)
			r29 = fma(0, r30, r26)
			r30 = abs(r8)
			r8 = (r30 + (-0.0))
			r30 = fma(r33, r36, r5)
			r33 = fma(r28, r25, r20)
			r20 = fma(r4, r1, r7)
			r7 = fma(r38, r1, r18)
			r18 = fma(r21, r1, r6)
			r1 = fma(r2, r25, r31)
			r31 = fma(0, r8, r29)
			r8 = fma(r30, r25, r32)
			r30 = (r33 * D[6][1])
			r32 = (r33 * D[4][1])
			r25 = (r33 * D[5][1])
			r33 = (r31 * r14)
			r14 = cos(r20)
			r29 = (r31 * r9)
			r9 = sin(r7)
			r2 = cos(r7)
			r7 = (r31 * r12)
			r31 = sin(r18)
			r12 = fma(r1, D[5][2], r25)
			r25 = cos(r18)
			r18 = fma(r1, D[4][2], r32)
			r32 = sin(r20)
			r20 = fma(r1, D[6][2], r30)
			K[9] = (r33 * D[3][4])
			K[25] = (r29 * D[3][3])
			K[7] = (r7 * D[3][2])
			r7 = fma(r8, D[5][3], r12)
			r12 = fma(r8, D[4][3], r18)
			r18 = fma(r8, D[6][3], r20)
			K[33] = (r14 * r9)
			K[32] = (r14 * r2)
			r20 = (r9 * r31)
			K[11] = (r14 * r31)
			r8 = (r31 * r2)
			r31 = (r9 * r25)
			r9 = (r2 * r25)
			K[29] = (r14 * r25)
			r14 = r25
			r25 = K[11]
			r2 = r23
			if K[12] then
				r29 = rsq(r13)
				r14 = r29
			end
			r29 = (0.0 - r8)
			K[30] = fma(r32, r31, r29)
			K[31] = fma(r32, r9, r20)
			K[28] = fma(r32, r20, r9)
			r20 = (0.0 - r31)
			K[26] = fma(r32, r8, r20)
			K[19] = (r12 + D[4][4])
			K[8] = (0.0 - r32)
			K[18] = (r7 + D[5][4])
			r7 = (0.0 - W[17][1])
			r32 = (K[19] + r7)
			K[16] = (r18 + D[6][4])
			r18 = (0.0 - W[17][2])
			r7 = (K[18] + r18)
			r18 = (r32 * r32)
			r32 = K[31]
			if r22 then
				r12 = (r23 * D[9][2])
				r24 = r12
			end
			r12 = fma(r7, r7, r18)
			r18 = (0.0 - W[17][3])
			r7 = (K[16] + r18)
			r18 = r7
			r8 = r12
			K[23] = r24
			if r19 then
				r24 = (r10 * D[8][1])
				r25 = r24
			end
			K[35] = r25
			if (not r19) then
				K[35] = 0
			end
			r25 = fma(r7, r7, r12)
			if r19 then
				r7 = (r10 * D[9][1])
				r18 = r7
			end
			r7 = sqrt(r25)
			K[13] = r18
			if r19 then
				r18 = (r10 * D[10][1])
				r8 = r18
			end
			K[10] = r8
			if r22 then
				r8 = (r23 * D[8][2])
				r11 = r8
			end
			K[20] = r11
			if (not r19) then
				K[13] = 0
			end
			if (not r22) then
				K[20] = 0
			end
			if (not r19) then
				K[10] = 0
			end
			if K[12] then
				K[27] = (r14 * D[8][3])
			end
			if (not r22) then
				K[23] = 0
			end
			if r22 then
				r19 = (r23 * D[10][2])
				r32 = r19
			end
			K[14] = r32
			if K[12] then
				r32 = (r14 * D[9][3])
				r2 = r32
			end
			K[21] = r2
			if K[12] then
				K[24] = (r14 * D[10][3])
			end
			if (not r22) then
				K[14] = 0
			end
			if (not K[12]) then
				K[21] = 0
			end
			r22 = mn(r7, 5)
			K[22] = (r22 * 0.20000000000000001)
			K[17] = (0.0 - K[19])
			K[15] = (0.0 - K[18])
			K[34] = (0.0 - K[16])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13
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
			r5 = fma(0.5, 0, r6)
			r6 = (K[7] * r8)
			r8 = (K[9] * r7)
			r7 = (K[25] * r5)
			r5 = (r7 * K[8])
			r9 = (r7 * K[32])
			r10 = fma(r6, K[29], r5)
			r5 = fma(r6, K[31], r9)
			r9 = (r7 * K[33])
			r11 = fma(K[11], r8, r10)
			r10 = (0.0 * r7)
			r7 = fma(K[26], r8, r5)
			r5 = fma(r6, K[30], r9)
			r9 = (0.0 + r11)
			r11 = fma(0.0, r6, r10)
			r6 = r11
			r10 = r9
			r12 = fma(K[28], r8, r5)
			r5 = (0.0 + r7)
			r7 = (r9 * K[35])
			r13 = fma(0.0, r8, r11)
			if K[12] then
				r6 = K[27]
			end
			r8 = r6
			if (not K[12]) then
				r8 = 0
			end
			r6 = (0.0 + r12)
			r12 = (r9 * K[13])
			r11 = fma(r5, K[20], r7)
			r7 = (r9 * K[10])
			if K[12] then
				r10 = K[24]
			end
			r9 = (r13 + 1.0)
			r13 = r10
			r10 = fma(r5, K[23], r12)
			r12 = fma(r6, r8, r11)
			if (not K[12]) then
				r13 = 0
			end
			r11 = fma(r5, K[14], r7)
			r5 = fma(r6, K[21], r10)
			r10 = fma(K[19], r9, r12)
			r12 = fma(r6, r13, r11)
			r11 = fma(K[18], r9, r5)
			r5 = (K[17] + r10)
			r10 = fma(K[16], r9, r12)
			r12 = (K[15] + r11)
			r11 = fma(K[22], r5, K[19])
			r5 = (K[34] + r10)
			r10 = fma(K[22], r12, K[18])
			r12 = (r11 * W[9][1])
			r9 = (r11 * W[11][1])
			r13 = (r11 * W[10][1])
			r6 = (r11 * W[8][1])
			r11 = fma(K[22], r5, K[16])
			r5 = fma(r10, W[9][2], r12)
			r12 = fma(r10, W[11][2], r9)
			r9 = fma(r10, W[10][2], r13)
			r13 = fma(r10, W[8][2], r6)
			r6 = fma(r11, W[9][3], r5)
			r5 = fma(r11, W[11][3], r12)
			r12 = fma(r11, W[10][3], r9)
			r9 = fma(r11, W[8][3], r13)
			r11 = (r6 + W[9][4])
			r6 = (r5 + W[11][4])
			r5 = (r12 + W[10][4])
			r12 = (r9 + W[8][4])
			r2 = r12
			r4 = r11
			r1 = r5
			r3 = r6
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

