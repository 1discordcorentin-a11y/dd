-- oink.industries
-- lua source: lua/zarev/vp/za0341/ew0341_bullet__core_web.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32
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
			r4 = A.RandomAttr[2]
			r5 = A.RandomAttr[3]
			r6 = A.ScaleAttr[1]
			r7 = A.ScaleAttr[2]
			r8 = A.ScaleAttr[3]
			r9 = (D[9][1] * D[9][1])
			r10 = (r2 * 0)
			r11 = (D[8][1] * D[8][1])
			r12 = fma(0.050000000000000003, r3, r10)
			r10 = fma(D[9][2], D[9][2], r9)
			r9 = fma(D[8][2], D[8][2], r11)
			r11 = mn(0.0, r2)
			r3 = (D[10][1] * D[10][1])
			r13 = (r4 * 2.0)
			r14 = (r11 + (-0.0))
			r11 = clamp(r14, 0.0, 1.0)
			r14 = floor(r13)
			r13 = (r5 * 2.0)
			r15 = (r7 * 1)
			r7 = floor(r13)
			r13 = (r11 + r6)
			r11 = (r2 * 2.0)
			r6 = floor(r11)
			r11 = fma(D[10][2], D[10][2], r3)
			r3 = fma(D[9][3], D[9][3], r10)
			r10 = (r14 > 0.0)
			r16 = (r10 and 1.0 or 0.0)
			r10 = sqrt(r3)
			r17 = (r14 < 0.0)
			r14 = (r17 and 1.0 or 0.0)
			r17 = (r7 > 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = fma(D[10][3], D[10][3], r11)
			r11 = floor(r12)
			r19 = (r7 < 0.0)
			r7 = (r19 and 1.0 or 0.0)
			r19 = (r2 + r5)
			r20 = (0.0 - r14)
			r14 = (r16 + r20)
			r16 = fma(D[8][3], D[8][3], r9)
			r9 = sqrt(r16)
			r20 = (0.0 - r7)
			r7 = (r18 + r20)
			r18 = (r6 > 0.0)
			r20 = (r18 and 1.0 or 0.0)
			r18 = (r6 < 0.0)
			r6 = (r18 and 1.0 or 0.0)
			r18 = (r2 + r4)
			r21 = (r4 + r5)
			r22 = (0.0 - r11)
			r11 = (r12 + r22)
			r22 = fma(r19, 0.5, (-0.5))
			K[16] = (r10 > 0.0)
			r10 = fma(r18, 0.5, (-0.5))
			r18 = fma(r21, 0.5, (-0.5))
			r21 = (r12 * 6.28318548)
			r12 = sqrt(r17)
			r19 = (0.0 - r6)
			r6 = (r20 + r19)
			r19 = (r22 * 0)
			r22 = (r10 * 0)
			r10 = (r18 * 0)
			r18 = (r14 * 0)
			r14 = r16
			r20 = r17
			r23 = cos(r21)
			r21 = fma(r22, 2.0, 0)
			r22 = fma(r10, 2.0, 0)
			r10 = (r6 * 0)
			r6 = (r11 >= 0.5)
			r24 = (r6 and 1.0 or 0.0)
			K[9] = (r12 > 0.0)
			r12 = (r7 * 0)
			r7 = fma(r23, 0.5, 0.5)
			r23 = fma(r24, (-0.20000000298023224), 0.20000000298023224)
			r24 = A.InitRotateAttr[1]
			r6 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r26 = fma(r19, 2.0, 0)
			K[33] = (r9 > 0.0)
			r9 = (r21 * r18)
			r19 = (r1 + D[2][4])
			r27 = (r22 * r12)
			r28 = (r12 * r6)
			r12 = fma(r27, (-2.0), r22)
			r22 = A.LocalVecAttr[1]
			r27 = A.LocalVecAttr[2]
			r29 = A.LocalVecAttr[3]
			r30 = (r26 * r10)
			r31 = fma(r9, (-2.0), r21)
			r9 = (r19 * r19)
			r21 = fma(r28, (-2.0), r6)
			r28 = (r18 * r24)
			r18 = fma(r30, (-2.0), r26)
			r30 = (r10 * r25)
			r10 = (r9 * 0)
			r9 = fma(r28, (-2.0), r24)
			r28 = (r8 * 1)
			r8 = fma(r30, (-2.0), r25)
			r30 = fma(r7, (-0.20000000298023224), 1.0)
			r7 = (r10 * 0.5)
			r25 = (r7 * 0)
			r7 = (r10 * 0.5)
			r24 = (r7 * (-1))
			r7 = (r10 * 0.5)
			r10 = (r7 * 0)
			r7 = (r30 * 1)
			r30 = A.ScaleAttr[4]
			r26 = (r2 + (-0.5))
			r2 = fma(r11, (-0.20000000298023224), 1.0)
			if K[33] then
				r11 = rsq(r16)
				r14 = r11
			end
			r11 = (r5 + (-0.5))
			r5 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r6 = A.LocalPosAttr[3]
			r32 = (r4 + (-0.5))
			if K[9] then
				r4 = rsq(r17)
				r20 = r4
			end
			r4 = fma(r26, 1.5707963705062866, r9)
			r9 = abs(r2)
			r2 = (r9 + (-0.0))
			r9 = fma(r11, 6.2657318115234375, r8)
			r8 = (0.0 - r23)
			r23 = (r8 + 1.0)
			r8 = fma(r19, r22, r25)
			r22 = fma(r19, r27, r24)
			r24 = fma(r32, 0, r21)
			r21 = fma(r31, r1, r4)
			r4 = fma(r18, r1, r9)
			r9 = fma(0, r2, r7)
			r2 = abs(r23)
			r23 = (r2 + (-0.0))
			r2 = fma(r12, r1, r24)
			r24 = sin(r4)
			r12 = fma(r8, r30, r5)
			r8 = sin(r21)
			r5 = fma(0, r23, r9)
			r9 = cos(r21)
			r21 = fma(r22, r30, r16)
			r22 = cos(r4)
			r4 = fma(r19, r29, r10)
			r19 = (r13 * 1)
			r13 = cos(r2)
			r29 = (r12 * D[6][1])
			r10 = (r5 * r15)
			r15 = (r12 * D[4][1])
			r16 = (r12 * D[5][1])
			r12 = fma(r21, D[6][2], r29)
			r29 = sin(r2)
			r2 = fma(r4, r30, r6)
			r30 = (r5 * r28)
			K[8] = (r10 * D[3][3])
			r10 = (r5 * r19)
			r19 = (r24 * r9)
			r5 = (r22 * r8)
			r28 = fma(r21, D[4][2], r15)
			r15 = fma(r21, D[5][2], r16)
			r16 = (r24 * r8)
			K[13] = (r24 * r13)
			K[14] = (r10 * D[3][2])
			K[29] = (r30 * D[3][4])
			r30 = (r22 * r9)
			r10 = (0.0 - r19)
			K[10] = fma(r29, r5, r10)
			r10 = fma(r2, D[6][3], r12)
			r12 = fma(r2, D[4][3], r28)
			K[18] = (r8 * r13)
			r8 = fma(r2, D[5][3], r15)
			K[30] = (r22 * r13)
			K[24] = fma(r29, r16, r30)
			K[27] = fma(r29, r30, r16)
			r16 = K[30]
			r30 = r29
			if K[16] then
				r22 = rsq(r3)
				r16 = r22
			end
			K[7] = (r9 * r13)
			K[28] = (0.0 - r29)
			r13 = (0.0 - r5)
			K[31] = fma(r29, r19, r13)
			r19 = K[7]
			if K[33] then
				K[11] = (r14 * D[9][1])
			end
			if K[33] then
				r29 = (r14 * D[8][1])
				r30 = r29
			end
			K[19] = r30
			if K[33] then
				K[32] = (r14 * D[10][1])
			end
			if (not K[33]) then
				K[19] = 0
			end
			r14 = K[19]
			if K[16] then
				K[26] = (r16 * D[8][2])
			end
			if K[16] then
				r30 = (r16 * D[9][2])
				r19 = r30
			end
			K[25] = r19
			if (not K[16]) then
				K[25] = 0
			end
			r19 = K[25]
			if K[16] then
				r30 = (r16 * D[10][2])
				r14 = r30
			end
			K[15] = r14
			if (not K[16]) then
				K[15] = 0
			end
			if K[9] then
				r14 = (r20 * D[9][3])
				r19 = r14
			end
			K[20] = r19
			if K[9] then
				r19 = (r20 * D[8][3])
				r14 = r19
			else
				r14 = 0
			end
			K[23] = r14
			if K[9] then
				K[17] = (r20 * D[10][3])
			end
			if (not K[9]) then
				K[20] = 0
			end
			if (not K[9]) then
				K[23] = 0
			end
			K[21] = (r8 + D[5][4])
			K[12] = (r12 + D[4][4])
			K[22] = (r10 + D[6][4])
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
			r8 = r7
			r9 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[8] * r5)
			r5 = (K[29] * r7)
			r7 = (K[14] * r9)
			r9 = (r6 * K[10])
			r10 = (r6 * K[18])
			r11 = fma(r7, K[30], r9)
			r9 = (r6 * K[24])
			r12 = fma(r7, K[28], r10)
			r10 = fma(r7, K[13], r9)
			r9 = fma(K[27], r5, r11)
			r11 = fma(r5, K[7], r12)
			r13 = r12
			r12 = r10
			if K[33] then
				r8 = K[11]
			end
			r14 = r8
			if K[33] then
				r13 = K[32]
			end
			r8 = fma(K[31], r5, r10)
			r10 = r13
			if (not K[33]) then
				r14 = 0
			end
			r13 = (0.0 + r9)
			if (not K[33]) then
				r10 = 0
			end
			r9 = (0.0 * r6)
			if K[16] then
				r12 = K[26]
			end
			r6 = r12
			r12 = (0.0 + r8)
			r8 = (r13 * r14)
			if (not K[16]) then
				r6 = 0
			end
			r14 = (r13 * K[19])
			r15 = (r13 * r10)
			r10 = r6
			r13 = fma(0.0, r7, r9)
			r7 = fma(r12, K[25], r8)
			r8 = fma(r12, r6, r14)
			if K[9] then
				r10 = K[17]
			end
			r6 = r10
			r10 = (0.0 + r11)
			r11 = fma(r12, K[15], r15)
			if (not K[9]) then
				r6 = 0
			end
			r12 = fma(0.0, r5, r13)
			r5 = fma(r10, K[20], r7)
			r7 = fma(r10, K[23], r8)
			r8 = fma(r10, r6, r11)
			r10 = (r12 + 1.0)
			r12 = fma(K[12], r10, r7)
			r7 = fma(K[21], r10, r5)
			r5 = (r12 * W[1][1])
			r11 = (r12 * W[0][1])
			r6 = fma(K[22], r10, r8)
			r10 = (r12 * W[2][1])
			r8 = fma(r7, W[0][2], r11)
			r11 = fma(r7, W[1][2], r5)
			r5 = fma(r7, W[2][2], r10)
			r10 = (r12 * W[3][1])
			r13 = fma(r6, W[0][3], r8)
			r8 = fma(r6, W[1][3], r11)
			r11 = fma(r6, W[2][3], r5)
			r5 = fma(r7, W[3][2], r10)
			r10 = (r13 + W[0][4])
			r13 = (r8 + W[1][4])
			r8 = (r11 + W[2][4])
			r11 = fma(r6, W[3][3], r5)
			r5 = (r10 * W[7][1])
			r15 = (r10 * W[6][1])
			r10 = (r8 + 0.60000002384185791)
			r8 = (r11 + W[3][4])
			r11 = (r12 * W[9][1])
			r14 = fma(r13, W[7][2], r5)
			r5 = fma(r13, W[6][2], r15)
			r13 = (r12 * W[8][1])
			r15 = (r12 * W[11][1])
			r12 = fma(r10, W[7][3], r14)
			r14 = fma(r10, W[6][3], r5)
			r5 = fma(r7, W[9][2], r11)
			r11 = fma(r7, W[8][2], r13)
			r13 = fma(r7, W[11][2], r15)
			r15 = fma(r8, W[7][4], r12)
			r12 = fma(r8, W[6][4], r14)
			r8 = (1.0 / r15)
			r15 = fma(r6, W[9][3], r5)
			r5 = fma(r6, W[8][3], r11)
			r11 = (r15 + W[9][4])
			r15 = fma(r6, W[11][3], r13)
			r6 = (r12 * r8)
			r8 = (r5 + W[8][4])
			r5 = (r15 + W[11][4])
			r15 = (r6 * r5)
			r3 = r8
			r4 = r11
			r1 = r15
			r2 = r5
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

