-- oink.industries
-- lua source: lua/zarev/vp/za0056/ew0056_beam__core_ura.lua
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
			r3 = A.RandomAttr[3]
			r4 = A.RandomAttr[2]
			r5 = (r2 * 0)
			r6 = A.ScaleAttr[1]
			r7 = A.ScaleAttr[2]
			r8 = A.ScaleAttr[3]
			r9 = (r1 + 0)
			r10 = mn(0.0, r2)
			r11 = (r8 * 1)
			r8 = (r2 * 0)
			r12 = (r1 + 0)
			r13 = (r10 + (-0.0))
			r10 = clamp(r13, 0.0, 1.0)
			K[9] = (r11 * D[3][4])
			r11 = fma(0.050000000000000003, r9, r8)
			r8 = fma(r12, 0.083333333333333329, r5)
			r12 = floor(r11)
			r5 = (r10 + r6)
			r10 = (D[9][1] * D[9][1])
			r6 = (0.0 - r12)
			r12 = (r11 + r6)
			r6 = (D[8][1] * D[8][1])
			r9 = (r4 * 2.0)
			r13 = fma(D[9][2], D[9][2], r10)
			r10 = floor(r9)
			r9 = fma(D[8][2], D[8][2], r6)
			r6 = (D[10][1] * D[10][1])
			r14 = (r11 * 6.28318548)
			r11 = (r3 * 2.0)
			r15 = floor(r11)
			r11 = fma(D[9][3], D[9][3], r13)
			r13 = (r7 * 1)
			r7 = fma(D[10][2], D[10][2], r6)
			r6 = (r10 < 0.0)
			r16 = (r6 and 1.0 or 0.0)
			r6 = (r10 > 0.0)
			r10 = (r6 and 1.0 or 0.0)
			r6 = (r2 * 2.0)
			r17 = floor(r6)
			r6 = (r15 < 0.0)
			r18 = (r6 and 1.0 or 0.0)
			r6 = (0.0 - r16)
			r16 = (r6 + r10)
			r10 = (r15 > 0.0)
			r15 = (r10 and 1.0 or 0.0)
			r10 = (r2 + r4)
			r6 = (r4 + r3)
			r19 = (r2 + r3)
			r20 = fma(D[10][3], D[10][3], r7)
			r7 = fma(D[8][3], D[8][3], r9)
			r9 = (0.0 - r18)
			r18 = (r9 + r15)
			r15 = sqrt(r7)
			r9 = fma(r10, 0.5, (-0.5))
			r10 = fma(r6, 0.5, (-0.5))
			r6 = fma(r19, 0.5, (-0.5))
			r19 = (r17 < 0.0)
			r21 = (r19 and 1.0 or 0.0)
			r19 = r11
			r22 = r7
			r23 = (r17 > 0.0)
			r17 = (r23 and 1.0 or 0.0)
			r23 = (r9 * 0)
			r9 = sqrt(r11)
			r24 = (r10 * 0)
			r10 = (r6 * 0)
			r6 = (0.0 - r21)
			r21 = (r6 + r17)
			r17 = fma(r23, 2.0, 0)
			r23 = fma(r24, 2.0, 0.087266460061073303)
			r24 = fma(r10, 2.0, 0)
			r10 = floor(r8)
			r6 = (r16 * 0)
			r16 = (r15 > 0.0)
			r15 = (r21 * 0)
			r21 = sqrt(r20)
			K[11] = (r9 > 0.0)
			r9 = (0.0 - r10)
			r10 = (r8 + r9)
			r9 = (r8 * 6.28318548)
			r8 = cos(r14)
			r14 = (r18 * 0)
			r18 = A.InitRotateAttr[1]
			r25 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r27 = cos(r9)
			K[14] = (r21 > 0.0)
			r21 = (r12 >= 0.5)
			r9 = (r21 and 1.0 or 0.0)
			r21 = (r10 >= 0.5)
			r28 = (r21 and 1.0 or 0.0)
			r21 = fma(r8, 0.5, 0.5)
			r8 = fma(r12, 0, 1.0)
			r12 = (r24 * r15)
			r29 = fma(r27, 0.5, 0.5)
			r27 = fma(r10, (-0.20000000298023224), 1.0)
			r10 = (r23 * r14)
			r30 = fma(r28, (-0.20000000298023224), 0.20000000298023224)
			r28 = fma(r12, (-2.0), r24)
			r24 = (r17 * r6)
			r12 = fma(r9, 0, 0)
			r9 = fma(r10, (-2.0), r23)
			r10 = fma(r29, (-0.20000000298023224), 1.0)
			r29 = (r14 * r25)
			r14 = (r6 * r18)
			r6 = (r15 * r26)
			r15 = fma(r24, (-2.0), r17)
			r17 = fma(r29, (-2.0), r25)
			r25 = fma(r14, (-2.0), r18)
			r18 = fma(r6, (-2.0), r26)
			r26 = A.LocalVecAttr[1]
			r6 = A.LocalVecAttr[2]
			r14 = A.LocalVecAttr[3]
			r29 = (r1 + D[2][4])
			r24 = fma(r21, 0, 1.0)
			r21 = (r29 * r29)
			r23 = (r21 * 0)
			r21 = (r10 * 1)
			r10 = (r24 * 1)
			r24 = (r4 + (-0.5))
			r31 = (r23 * 0.5)
			r32 = (r31 * (-1))
			r31 = (r23 * 0.5)
			r33 = (r31 * 0)
			r31 = (r23 * 0.5)
			r23 = (r31 * 0)
			r31 = abs(r8)
			r8 = (r31 + (-0.0))
			r31 = fma(r24, 0, r17)
			r17 = A.ScaleAttr[4]
			r24 = (r2 + (-0.5))
			r2 = (r3 + (-0.5))
			r3 = abs(r27)
			r27 = (r3 + (-0.0))
			r3 = fma(0, r8, r10)
			r10 = A.LocalPosAttr[1]
			r8 = A.LocalPosAttr[2]
			r34 = A.LocalPosAttr[3]
			r35 = fma(r29, r26, r23)
			r26 = fma(r24, 0, r25)
			r25 = fma(r2, 0, r18)
			r18 = fma(r29, r6, r32)
			r32 = fma(r29, r14, r33)
			r29 = fma(r9, r1, r31)
			r9 = fma(r15, r1, r26)
			r15 = fma(r28, r1, r25)
			r28 = (0.0 - r12)
			r12 = (r28 + 1.0)
			r28 = (0.0 - r30)
			r30 = (r28 + 1.0)
			r28 = fma(0, r27, r21)
			r21 = abs(r12)
			r12 = (r21 + (-0.0))
			r21 = abs(r30)
			r30 = (r21 + (-0.0))
			r21 = fma(r35, r17, r10)
			r35 = fma(r18, r17, r8)
			r18 = fma(r32, r17, r34)
			r32 = cos(r15)
			K[23] = sin(r15)
			r15 = cos(r9)
			r34 = fma(r4, 0, 1)
			r4 = sin(r29)
			r17 = fma(0, r30, r28)
			r30 = sin(r9)
			r9 = fma(0, r12, r3)
			r12 = (r21 * D[6][1])
			r3 = (r21 * D[4][1])
			r28 = (r21 * D[5][1])
			r21 = (r5 * 1)
			r5 = cos(r29)
			r29 = fma(r35, D[6][2], r12)
			r12 = fma(r35, D[4][2], r3)
			r3 = fma(r35, D[5][2], r28)
			K[8] = (r32 * r4)
			r28 = (r4 * r15)
			r35 = (r4 * r30)
			r4 = (r17 * r21)
			r21 = (r9 * r13)
			K[16] = (r32 * r30)
			K[21] = (r32 * r15)
			r9 = (r30 * r5)
			r30 = (r15 * r5)
			K[20] = (r32 * r5)
			K[25] = (r4 * D[3][2])
			r4 = fma(r18, D[6][3], r29)
			r29 = fma(r18, D[4][3], r12)
			r12 = fma(r18, D[5][3], r3)
			K[30] = (r21 * D[3][3])
			r21 = (0.0 - r28)
			K[33] = fma(K[23], r9, r21)
			r21 = (0.0 - r9)
			K[31] = fma(K[23], r28, r21)
			K[7] = fma(K[23], r30, r35)
			r28 = r34
			r34 = K[20]
			r21 = K[8]
			if r16 then
				r9 = rsq(r7)
				r28 = r9
			end
			K[32] = (0.0 - K[23])
			K[24] = fma(K[23], r35, r30)
			r30 = r28
			if K[11] then
				r35 = rsq(r11)
				r34 = r35
			end
			if r16 then
				r35 = (r28 * D[9][1])
				r11 = r35
			else
				r11 = 0
			end
			K[15] = r11
			if (not r16) then
				K[15] = 0
			end
			if K[11] then
				r11 = (r34 * D[9][2])
				r19 = r11
			end
			K[19] = r19
			if (not K[11]) then
				K[19] = 0
			end
			if K[14] then
				r19 = rsq(r20)
				r21 = r19
			end
			r19 = r21
			if r16 then
				r20 = (r28 * D[8][1])
				r22 = r20
			end
			K[17] = r22
			if K[11] then
				K[18] = (r34 * D[10][2])
			end
			if (not r16) then
				K[17] = 0
			end
			if K[11] then
				K[29] = (r34 * D[8][2])
			end
			if r16 then
				r34 = (r28 * D[10][1])
				r30 = r34
			end
			K[27] = r30
			if (not r16) then
				K[27] = 0
			end
			if K[14] then
				K[22] = (r21 * D[8][3])
			end
			if K[14] then
				r16 = (r21 * D[9][3])
				r30 = r16
			else
				r30 = 1.4012984643248171e-45
			end
			K[28] = r30
			if (not K[14]) then
				K[28] = 0
			end
			if K[14] then
				r30 = (r21 * D[10][3])
				r19 = r30
			end
			K[26] = r19
			if (not K[14]) then
				K[26] = 0
			end
			K[13] = (r29 + D[4][4])
			K[12] = (r12 + D[5][4])
			K[10] = (r4 + D[6][4])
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
			r8 = (K[9] * r7)
			r7 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = nx
			r9 = ny
			r10 = nz
			r11 = (K[25] * r7)
			r7 = (K[30] * r5)
			r5 = r11
			r12 = (0.0 - r9)
			r9 = (K[23] * r12)
			r12 = (r7 * K[32])
			r13 = (r7 * K[21])
			r14 = fma(K[20], r6, r9)
			r6 = fma(r11, K[20], r12)
			r12 = (r7 * K[16])
			r9 = fma(r11, K[7], r13)
			r13 = fma(K[8], r10, r14)
			r10 = fma(K[31], r8, r9)
			r9 = r12
			r14 = fma(K[8], r8, r6)
			r6 = (0.0 * r7)
			r7 = fma(r11, K[33], r12)
			if K[11] then
				r9 = K[18]
			end
			r12 = r9
			if (not K[11]) then
				r12 = 0
			end
			r9 = fma(0.0, r11, r6)
			if K[11] then
				r5 = K[29]
			end
			r6 = r5
			if (not K[11]) then
				r6 = 0
			end
			r5 = (0.0 + r14)
			r14 = (r13 * K[17])
			r13 = (0.0 + r10)
			r10 = fma(K[24], r8, r7)
			r7 = fma(0.0, r8, r9)
			r9 = (r5 * K[15])
			r8 = (r5 * K[17])
			r11 = (r5 * K[27])
			r5 = r14
			if K[14] then
				r5 = K[22]
			end
			r14 = r5
			if (not K[14]) then
				r14 = 0
			end
			r5 = fma(r13, r6, r8)
			r6 = fma(r13, K[19], r9)
			r9 = fma(r13, r12, r11)
			r11 = (0.0 + r10)
			r10 = fma(r11, K[28], r6)
			r6 = fma(r11, K[26], r9)
			r9 = fma(r11, r14, r5)
			r14 = (r7 + 1.0)
			r7 = fma(K[13], r14, r9)
			r9 = fma(K[12], r14, r10)
			r10 = (r7 * W[9][1])
			r5 = (r7 * W[11][1])
			r11 = (r7 * W[10][1])
			r13 = (r7 * W[8][1])
			r7 = fma(K[10], r14, r6)
			r6 = fma(r9, W[9][2], r10)
			r10 = fma(r9, W[11][2], r5)
			r5 = fma(r7, W[9][3], r6)
			r6 = fma(r7, W[11][3], r10)
			r10 = fma(r9, W[10][2], r11)
			r11 = fma(r9, W[8][2], r13)
			r9 = (r5 + W[9][4])
			r5 = fma(r7, W[10][3], r10)
			r10 = fma(r7, W[8][3], r11)
			r7 = (r6 + W[11][4])
			r6 = (r5 + W[10][4])
			r5 = (r10 + W[8][4])
			r2 = r5
			r3 = r9
			r1 = r6
			r4 = r7
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

