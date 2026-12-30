-- oink.industries
-- lua source: lua/zarev/vp/za0056/ew0056_beam__core.lua
local H = ...
local abs = H.abs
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36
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
			r3 = A.RandomAttr[3]
			r4 = A.RandomAttr[2]
			r5 = (D[8][1] * D[8][1])
			r6 = fma(D[8][2], D[8][2], r5)
			r5 = A.ScaleAttr[1]
			r7 = A.ScaleAttr[2]
			r8 = A.ScaleAttr[3]
			r9 = (r8 * 1)
			K[27] = (r9 * D[3][4])
			r9 = (r1 + 0)
			r8 = fma(D[8][3], D[8][3], r6)
			r6 = (r2 * 0)
			r10 = sqrt(r8)
			r11 = fma(r9, 0.083333333333333329, r6)
			r6 = (D[10][1] * D[10][1])
			r9 = (D[9][1] * D[9][1])
			r12 = (r7 * 1)
			r7 = (r4 * 2.0)
			r13 = (r1 + 0)
			r14 = floor(r7)
			r7 = (r10 > 0.0)
			r10 = fma(D[10][2], D[10][2], r6)
			r6 = mn(0.0, r2)
			r15 = (r1 * 0)
			r16 = (r2 * 0)
			r17 = fma(D[9][2], D[9][2], r9)
			r9 = r8
			if r7 then
				r18 = rsq(r8)
				r9 = r18
			end
			r18 = (r6 + (-0.0))
			r6 = clamp(r18, 0.0, 1.0)
			r18 = exp2(r15)
			r15 = fma(0.050000000000000003, r13, r16)
			r13 = fma(D[9][3], D[9][3], r17)
			r17 = (r6 + r5)
			r5 = sqrt(r13)
			r6 = fma(D[10][3], D[10][3], r10)
			r10 = (r14 < 0.0)
			r16 = (r10 and 1.0 or 0.0)
			r10 = (r14 > 0.0)
			r14 = (r10 and 1.0 or 0.0)
			r10 = r18
			r18 = r13
			r8 = r6
			if r7 then
				r19 = (r9 * D[10][1])
				r10 = r19
			end
			r19 = (0.0 - r16)
			r16 = (r19 + r14)
			r14 = sqrt(r6)
			r19 = (r1 + D[2][4])
			K[9] = r10
			if (not r7) then
				K[9] = 0
			end
			r10 = (r2 * 2.0)
			r20 = floor(r10)
			r10 = (r5 > 0.0)
			r5 = (r3 * 2.0)
			if r7 then
				r21 = (r9 * D[9][1])
				r22 = r21
			else
				r22 = 0
			end
			K[24] = r22
			if r7 then
				r22 = (r9 * D[8][1])
				r9 = r22
			else
				r9 = 0
			end
			r22 = floor(r5)
			K[14] = r9
			if (not r7) then
				K[24] = 0
			end
			if (not r7) then
				K[14] = 0
			end
			K[12] = (r14 > 0.0)
			r14 = (r19 * r19)
			r7 = (r20 < 0.0)
			r9 = (r7 and 1.0 or 0.0)
			r7 = (r20 > 0.0)
			r20 = (r7 and 1.0 or 0.0)
			r7 = (r14 * 0)
			r14 = (0.0 - r9)
			r9 = (r14 + r20)
			r20 = (r22 < 0.0)
			r14 = (r20 and 1.0 or 0.0)
			r20 = (r7 * 0.5)
			r5 = (r20 * (-1))
			r20 = (r7 * 0.5)
			r21 = (r20 * 0)
			r20 = (r22 > 0.0)
			r22 = (r20 and 1.0 or 0.0)
			r20 = (r7 * 0.5)
			r7 = (r20 * 0)
			r20 = (0.0 - r14)
			r14 = (r20 + r22)
			r22 = (r2 + r4)
			r20 = (r4 + r3)
			r23 = (r2 + r3)
			r24 = fma(r22, 0.5, (-0.5))
			r22 = fma(r20, 0.5, (-0.5))
			r20 = fma(r23, 0.5, (-0.5))
			r23 = floor(r15)
			r25 = floor(r11)
			r26 = (r3 + (-0.5))
			r27 = (r24 * 0)
			r24 = (r22 * 0)
			r22 = (r4 + (-0.5))
			r4 = (r20 * 0)
			r20 = (r17 * 1)
			r17 = fma(r27, 2.0, 0)
			r27 = (0.0 - r23)
			r23 = (r15 + r27)
			r27 = (r15 * 6.28318548)
			r15 = (0.0 - r25)
			r25 = (r11 + r15)
			r15 = (r11 * 6.28318548)
			r11 = (r16 * 0)
			r16 = (r9 * 0)
			r9 = A.InitRotateAttr[1]
			r28 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r30 = fma(r24, 2.0, 0.087266460061073303)
			r24 = cos(r27)
			r27 = fma(r4, 2.0, 0)
			r4 = (r14 * 0)
			r14 = cos(r15)
			r15 = (r25 >= 0.5)
			r31 = (r15 and 1.0 or 0.0)
			r15 = (r27 * r16)
			r32 = fma(r31, (-0.20000000298023224), 0.20000000298023224)
			r31 = (r30 * r4)
			r33 = fma(r24, 0.5, 0.5)
			r24 = fma(r14, 0.5, 0.5)
			r14 = (r17 * r11)
			r34 = fma(r25, (-0.20000000298023224), 1.0)
			r25 = (r23 >= 0.5)
			r35 = (r25 and 1.0 or 0.0)
			r25 = fma(r23, 0, 1.0)
			r23 = fma(r24, (-0.20000000298023224), 1.0)
			r24 = fma(r33, 0, 1.0)
			r33 = fma(r14, (-2.0), r17)
			r17 = fma(r31, (-2.0), r30)
			r31 = (r16 * r29)
			r16 = fma(r35, 0, 0)
			r35 = (r4 * r28)
			r4 = (r11 * r9)
			r11 = fma(r35, (-2.0), r28)
			r35 = fma(r31, (-2.0), r29)
			r31 = fma(r4, (-2.0), r9)
			r9 = A.LocalVecAttr[1]
			r4 = A.LocalVecAttr[2]
			r29 = A.LocalVecAttr[3]
			r28 = fma(r15, (-2.0), r27)
			r15 = fma(r26, 0, r35)
			r26 = (r23 * 1)
			r23 = (r24 * 1)
			r24 = A.ScaleAttr[4]
			r35 = abs(r34)
			r34 = (r35 + (-0.0))
			r35 = A.LocalPosAttr[1]
			r27 = A.LocalPosAttr[2]
			r30 = A.LocalPosAttr[3]
			r14 = (r2 + (-0.5))
			r36 = (0.0 - r32)
			r32 = (r36 + 1.0)
			r36 = fma(r22, 0, r11)
			r11 = fma(r19, r9, r7)
			r7 = abs(r25)
			r25 = (r7 + (-0.0))
			r7 = fma(r14, 0, r31)
			r14 = (0.0 - r16)
			r16 = (r14 + 1.0)
			r14 = fma(r19, r4, r5)
			r5 = fma(r19, r29, r21)
			r19 = abs(r32)
			r32 = (r19 + (-0.0))
			r19 = fma(0, r25, r23)
			r23 = abs(r16)
			r16 = (r23 + (-0.0))
			r23 = fma(r11, r24, r35)
			r35 = fma(0, r16, r19)
			r16 = fma(0, r34, r26)
			r34 = fma(r14, r24, r27)
			r14 = fma(r5, r24, r30)
			r5 = fma(r17, r1, r36)
			r17 = fma(r33, r1, r7)
			r33 = fma(r28, r1, r15)
			r1 = fma(0, r32, r16)
			r32 = (r35 * r12)
			r12 = (r1 * r20)
			r20 = (r23 * D[6][1])
			r1 = cos(r33)
			r35 = (r23 * D[4][1])
			r16 = sin(r33)
			r33 = sin(r17)
			r15 = (r23 * D[5][1])
			r23 = cos(r17)
			r17 = cos(r5)
			r28 = fma(r34, D[6][2], r20)
			r20 = sin(r5)
			K[22] = (r12 * D[3][2])
			r12 = fma(r34, D[4][2], r35)
			if r10 then
				r35 = rsq(r13)
				r18 = r35
			end
			r35 = fma(r34, D[5][2], r15)
			K[30] = (r1 * r33)
			K[28] = (r1 * r23)
			K[25] = (r1 * r17)
			K[31] = (r1 * r20)
			r1 = fma(r14, D[6][3], r28)
			r28 = fma(r14, D[4][3], r12)
			r12 = fma(r14, D[5][3], r35)
			r14 = (r33 * r17)
			r35 = (r23 * r20)
			r15 = (r33 * r20)
			r33 = (r23 * r17)
			r17 = (0.0 - r35)
			K[19] = fma(r16, r14, r17)
			r17 = (0.0 - r14)
			K[26] = fma(r16, r35, r17)
			K[18] = (r32 * D[3][3])
			K[17] = fma(r16, r33, r15)
			K[29] = fma(r16, r15, r33)
			r15 = fma(r2, 0, 1)
			K[10] = (0.0 - r16)
			r16 = (r3 * 0)
			r3 = fma(r16, (-2.0), 0)
			r16 = r3
			r3 = r15
			r15 = K[31]
			r2 = K[26]
			r33 = K[29]
			if K[12] then
				r32 = rsq(r6)
				r16 = r32
			end
			if r10 then
				r32 = (r18 * D[9][2])
				r3 = r32
			end
			K[23] = r3
			if (not r10) then
				K[23] = 0
			end
			if r10 then
				r3 = (r18 * D[10][2])
				r15 = r3
			end
			K[11] = r15
			if (not r10) then
				K[11] = 0
			end
			if r10 then
				r15 = (r18 * D[8][2])
				r2 = r15
			end
			K[21] = r2
			if (not r10) then
				K[21] = 0
			end
			if K[12] then
				r10 = (r16 * D[8][3])
				r33 = r10
			end
			K[8] = r33
			if K[12] then
				r33 = (r16 * D[10][3])
				r8 = r33
			end
			K[16] = r8
			if K[12] then
				K[7] = (r16 * D[9][3])
			end
			if (not K[12]) then
				K[8] = 0
			end
			K[20] = (r28 + D[4][4])
			if (not K[12]) then
				K[16] = 0
			end
			K[15] = (r12 + D[5][4])
			K[13] = (r1 + D[6][4])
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
			r8 = (K[27] * r7)
			r7 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = r8
			r9 = (K[22] * r7)
			r7 = (K[18] * r5)
			r5 = (r7 * K[10])
			r10 = (r7 * K[28])
			r11 = (r7 * K[30])
			r12 = (0.0 * r7)
			r7 = fma(r9, K[25], r5)
			r5 = fma(r9, K[19], r11)
			r11 = fma(0.0, r9, r12)
			r12 = fma(r9, K[17], r10)
			r9 = fma(K[31], r8, r7)
			r7 = fma(K[26], r8, r12)
			r12 = fma(K[29], r8, r5)
			r5 = fma(0.0, r8, r11)
			if K[12] then
				r6 = K[7]
			end
			r8 = (0.0 + r9)
			r9 = (0.0 + r7)
			r7 = r6
			if (not K[12]) then
				r7 = 0
			end
			r6 = (0.0 + r12)
			r12 = (r8 * K[14])
			r11 = (r8 * K[24])
			r10 = (r8 * K[9])
			r8 = fma(r9, K[23], r11)
			r11 = fma(r9, K[21], r12)
			r12 = (r5 + 1.0)
			r5 = fma(r6, r7, r8)
			r7 = fma(r6, K[8], r11)
			r11 = fma(r9, K[11], r10)
			r9 = fma(K[20], r12, r7)
			r7 = fma(r6, K[16], r11)
			r11 = fma(K[15], r12, r5)
			r5 = fma(K[13], r12, r7)
			r12 = (r9 * W[11][1])
			r7 = (r9 * W[9][1])
			r6 = (r9 * W[10][1])
			r10 = (r9 * W[8][1])
			r9 = fma(r11, W[11][2], r12)
			r12 = fma(r11, W[10][2], r6)
			r6 = fma(r11, W[8][2], r10)
			r10 = fma(r11, W[9][2], r7)
			r7 = fma(r5, W[10][3], r12)
			r12 = fma(r5, W[8][3], r6)
			r6 = fma(r5, W[11][3], r9)
			r9 = fma(r5, W[9][3], r10)
			r5 = (r7 + W[10][4])
			r7 = (r12 + W[8][4])
			r12 = (r6 + W[11][4])
			r6 = (r9 + W[9][4])
			r2 = r7
			r3 = r6
			r1 = r5
			r4 = r12
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

