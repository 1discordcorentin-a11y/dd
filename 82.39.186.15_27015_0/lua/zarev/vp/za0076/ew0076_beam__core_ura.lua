-- oink.industries
-- lua source: lua/zarev/vp/za0076/ew0076_beam__core_ura.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34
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
			r2 = A.RandomAttr[2]
			r3 = A.RandomAttr[1]
			r4 = A.RandomAttr[3]
			r5 = A.ScaleAttr[1]
			r6 = A.ScaleAttr[2]
			r7 = A.ScaleAttr[3]
			r8 = (r1 + 0)
			r9 = (r3 * 0)
			r10 = fma(r8, 0.20000000000000001, r9)
			r8 = (D[9][1] * D[9][1])
			r9 = (D[8][1] * D[8][1])
			r11 = (D[10][1] * D[10][1])
			r12 = fma(D[9][2], D[9][2], r8)
			r8 = fma(D[8][2], D[8][2], r9)
			r9 = mn(0.0, r3)
			r13 = fma(D[10][2], D[10][2], r11)
			r11 = (r9 + (-0.0))
			r9 = clamp(r11, 0.0, 1.0)
			r11 = (r9 + r5)
			K[15] = fma(D[9][3], D[9][3], r12)
			r12 = sqrt(K[15])
			r5 = (r2 * 2.0)
			r9 = floor(r5)
			r5 = fma(D[8][3], D[8][3], r8)
			r8 = (r7 * 1)
			r7 = (r1 + 0)
			r14 = sqrt(r5)
			r15 = (r3 * 0)
			K[11] = (r8 * D[3][4])
			r8 = r5
			r16 = (r9 > 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = (r9 < 0.0)
			r9 = (r16 and 1.0 or 0.0)
			r16 = fma(0.050000000000000003, r7, r15)
			r15 = (r4 * 2.0)
			r7 = fma(D[10][3], D[10][3], r13)
			r13 = floor(r15)
			K[8] = (r14 > 0.0)
			r14 = sqrt(r7)
			K[7] = (r12 > 0.0)
			r12 = r7
			r15 = (0.0 - r9)
			r9 = (r15 + r17)
			r15 = (r3 * 2.0)
			r17 = (r1 + D[2][4])
			r18 = floor(r15)
			r15 = (r13 < 0.0)
			r19 = (r15 and 1.0 or 0.0)
			r15 = (r13 > 0.0)
			r13 = (r15 and 1.0 or 0.0)
			r15 = (r17 * r17)
			r20 = (r14 > 0.0)
			r14 = (r18 < 0.0)
			r21 = (r14 and 1.0 or 0.0)
			r14 = (r15 * 0)
			r15 = (r18 > 0.0)
			r18 = (r15 and 1.0 or 0.0)
			r15 = (r6 * 1)
			r6 = (0.0 - r19)
			r19 = (r6 + r13)
			r6 = (0.0 - r21)
			r21 = (r6 + r18)
			r18 = (r14 * 0.5)
			r6 = (r18 * (-1))
			r18 = (r14 * 0.5)
			r13 = (r18 * 0)
			r18 = (r14 * 0.5)
			r14 = (r18 * 0)
			r18 = (r3 + r2)
			r22 = (r2 + r4)
			r23 = (r3 + r4)
			r24 = fma(r18, 0.5, (-0.5))
			r18 = fma(r22, 0.5, (-0.5))
			r22 = fma(r23, 0.5, (-0.5))
			r23 = (r24 * 0)
			r24 = floor(r10)
			r25 = floor(r16)
			r26 = (r2 + (-0.5))
			r2 = (r18 * 0)
			r18 = (r22 * 0)
			r22 = fma(r23, 2.0, 0)
			r23 = fma(r2, 2.0, 0.087266460061073303)
			r2 = (r9 * 0)
			r9 = (0.0 - r24)
			r24 = (r10 + r9)
			r9 = (0.0 - r25)
			r25 = (r16 + r9)
			r9 = (r10 * 6.28318548)
			r10 = (r16 * 6.28318548)
			r16 = fma(r18, 2.0, 0)
			r18 = (r19 * 0)
			r19 = (r21 * 0)
			r21 = A.InitRotateAttr[1]
			r27 = A.InitRotateAttr[2]
			r28 = A.InitRotateAttr[3]
			r29 = cos(r10)
			r10 = cos(r9)
			r9 = (r23 * r18)
			r30 = (r24 >= 0.5)
			r31 = (r30 and 1.0 or 0.0)
			r30 = (r25 >= 0.5)
			r32 = (r30 and 1.0 or 0.0)
			r30 = fma(r29, 0.5, 0.5)
			r29 = fma(r10, 0.5, 0.5)
			r10 = fma(r24, (-0.10000000149011612), 1.0)
			r24 = fma(r25, 0, 1.0)
			r25 = fma(r31, (-0.10000000149011612), 0.10000000149011612)
			r31 = fma(r32, 0, 0)
			r32 = (r22 * r2)
			r33 = (r16 * r19)
			r34 = fma(r30, 0, 1.0)
			r30 = (r2 * r21)
			r2 = fma(r29, (-0.10000000149011612), 1.0)
			r29 = fma(r9, (-2.0), r23)
			r23 = (r18 * r27)
			r18 = fma(r32, (-2.0), r22)
			r22 = fma(r33, (-2.0), r16)
			r33 = (r19 * r28)
			r19 = fma(r30, (-2.0), r21)
			r21 = fma(r23, (-2.0), r27)
			r23 = fma(r33, (-2.0), r28)
			r33 = A.LocalVecAttr[1]
			r28 = A.LocalVecAttr[2]
			r27 = A.LocalVecAttr[3]
			r30 = (r4 + (-0.5))
			r16 = (r2 * 1)
			r2 = (r34 * 1)
			r34 = A.ScaleAttr[4]
			r32 = fma(r30, 0, r23)
			r23 = abs(r24)
			r24 = (r23 + (-0.0))
			r23 = (r3 + (-0.5))
			r3 = fma(r26, 0, r21)
			r26 = abs(r10)
			r10 = (r26 + (-0.0))
			r26 = A.LocalPosAttr[1]
			r21 = A.LocalPosAttr[2]
			r30 = A.LocalPosAttr[3]
			r9 = (0.0 - r25)
			r25 = (r9 + 1.0)
			r9 = (0.0 - r31)
			r31 = (r9 + 1.0)
			r9 = fma(r22, r1, r32)
			r22 = fma(r23, 0, r19)
			r19 = fma(r29, r1, r3)
			r29 = fma(r18, r1, r22)
			r18 = fma(r17, r27, r13)
			r13 = fma(r17, r33, r14)
			r14 = fma(r17, r28, r6)
			r28 = fma(0, r10, r16)
			r10 = abs(r25)
			r25 = (r10 + (-0.0))
			r10 = fma(0, r24, r2)
			r24 = abs(r31)
			r31 = (r24 + (-0.0))
			r24 = fma(r18, r34, r30)
			r30 = fma(r14, r34, r21)
			r14 = fma(0, r25, r28)
			r25 = (r11 * 1)
			r11 = fma(0, r31, r10)
			r10 = fma(r13, r34, r26)
			r13 = (r14 * r25)
			r25 = (r11 * r15)
			r11 = cos(r9)
			r15 = sin(r19)
			r14 = cos(r19)
			r19 = cos(r29)
			r26 = sin(r29)
			r29 = (r10 * D[6][1])
			r34 = (r10 * D[4][1])
			r31 = (r10 * D[5][1])
			r10 = fma(r30, D[6][2], r29)
			r29 = fma(r30, D[4][2], r34)
			r34 = fma(r30, D[5][2], r31)
			r30 = sin(r9)
			K[22] = (r11 * r15)
			r9 = (r15 * r19)
			r31 = K[22]
			if K[8] then
				r28 = rsq(r5)
				r8 = r28
			end
			r28 = (r15 * r26)
			K[27] = (r11 * r26)
			r15 = (r26 * r14)
			K[28] = (r11 * r19)
			r26 = (r19 * r14)
			K[30] = (r11 * r14)
			K[29] = (r13 * D[3][2])
			r13 = fma(r24, D[4][3], r29)
			r29 = fma(r24, D[6][3], r10)
			r10 = fma(r24, D[5][3], r34)
			r34 = (0.0 - r9)
			K[31] = fma(r30, r15, r34)
			r34 = (0.0 - r15)
			K[21] = fma(r30, r9, r34)
			K[20] = (r25 * D[3][3])
			K[25] = fma(r30, r26, r28)
			K[19] = fma(r30, r28, r26)
			K[9] = (0.0 - r30)
			r30 = (r4 * 0)
			r4 = r30
			r30 = r8
			r26 = K[21]
			if K[7] then
				K[26] = rsq(K[15])
			end
			if r20 then
				r28 = rsq(r7)
				r7 = r28
			else
				r7 = 0
			end
			if K[8] then
				K[16] = (r8 * D[10][1])
			end
			if K[8] then
				r28 = (r8 * D[9][1])
				r4 = r28
			end
			K[14] = r4
			if K[8] then
				r4 = (r8 * D[8][1])
				r30 = r4
			end
			K[12] = r30
			if (not K[8]) then
				K[12] = 0
			end
			if (not K[8]) then
				K[14] = 0
			end
			if r20 then
				r30 = (r7 * D[8][3])
				r31 = r30
			end
			K[24] = r31
			if (not r20) then
				K[24] = 0
			end
			if r20 then
				r31 = (r7 * D[9][3])
				r12 = r31
			end
			K[17] = r12
			if (not r20) then
				K[17] = 0
			end
			if r20 then
				r12 = (r7 * D[10][3])
				r26 = r12
			end
			K[23] = r26
			if (not r20) then
				K[23] = 0
			end
			K[10] = (r13 + D[4][4])
			K[18] = (r29 + D[6][4])
			K[13] = (r10 + D[5][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r8 = fma(0.5, 0, r6)
			r6 = K[15]
			r9 = (K[11] * r7)
			r7 = fma(0.5, 0, r5)
			r5 = nz
			r10 = (K[29] * r7)
			r7 = (K[20] * r8)
			r8 = (r7 * K[9])
			r11 = (0.0 * r7)
			r12 = (r7 * K[28])
			r13 = (r7 * K[27])
			r7 = fma(r10, K[30], r8)
			r8 = fma(0.0, r10, r11)
			r14 = r11
			r11 = r5
			if K[7] then
				r14 = K[26]
			end
			r5 = fma(r10, K[25], r12)
			r12 = fma(r10, K[31], r13)
			r10 = r14
			if K[8] then
				r11 = K[16]
			end
			r13 = r11
			if (not K[8]) then
				r13 = 0
			end
			if K[7] then
				r11 = (r14 * D[8][2])
				r15 = r11
			else
				r15 = 0
			end
			r11 = r15
			if (not K[7]) then
				r11 = 0
			end
			r15 = fma(K[19], r9, r12)
			r12 = fma(K[22], r9, r7)
			if K[7] then
				r7 = (r14 * D[9][2])
				r6 = r7
			end
			r7 = r6
			if (not K[7]) then
				r7 = 0
			end
			r6 = fma(K[21], r9, r5)
			r5 = fma(0.0, r9, r8)
			if K[7] then
				r8 = (r14 * D[10][2])
				r10 = r8
			end
			r8 = r10
			if (not K[7]) then
				r8 = 0
			end
			r10 = (0.0 + r12)
			r12 = (r10 * K[14])
			r14 = (0.0 + r6)
			r6 = (r10 * K[12])
			r9 = (r10 * r13)
			r13 = fma(r14, r8, r9)
			r8 = fma(r14, r11, r6)
			r6 = fma(r14, r7, r12)
			r14 = (0.0 + r15)
			r15 = fma(r14, K[24], r8)
			r8 = (r5 + 1.0)
			r5 = fma(r14, K[23], r13)
			r13 = fma(r14, K[17], r6)
			r14 = fma(K[10], r8, r15)
			r15 = fma(K[18], r8, r5)
			r5 = fma(K[13], r8, r13)
			r8 = (r14 * W[9][1])
			r13 = (r14 * W[11][1])
			r6 = (r14 * W[10][1])
			r12 = (r14 * W[8][1])
			r14 = fma(r5, W[9][2], r8)
			r8 = fma(r5, W[11][2], r13)
			r13 = fma(r5, W[10][2], r6)
			r6 = fma(r5, W[8][2], r12)
			r5 = fma(r15, W[9][3], r14)
			r14 = fma(r15, W[11][3], r8)
			r8 = fma(r15, W[10][3], r13)
			r13 = fma(r15, W[8][3], r6)
			r6 = (r5 + W[9][4])
			r5 = (r14 + W[11][4])
			r14 = (r8 + W[10][4])
			r8 = (r13 + W[8][4])
			r2 = r8
			r4 = r6
			r1 = r14
			r3 = r5
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

