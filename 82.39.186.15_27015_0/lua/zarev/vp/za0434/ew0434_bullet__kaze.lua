-- oink.industries
-- lua source: lua/zarev/vp/za0434/ew0434_bullet__kaze.lua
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
			r2 = A.RandomAttr[2]
			r3 = A.RandomAttr[1]
			r4 = (D[8][1] * D[8][1])
			r5 = A.RandomAttr[3]
			r6 = (D[9][1] * D[9][1])
			r7 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r8 = fma(D[9][2], D[9][2], r6)
			r6 = fma(D[10][2], D[10][2], r4)
			r4 = (r2 * 0)
			r9 = (r3 + r2)
			r10 = fma(r4, (-2.0), 0)
			r4 = (r2 + r5)
			r11 = (r3 + r5)
			r12 = fma(r9, 0.5, (-0.5))
			r9 = fma(r4, 0.5, (-0.5))
			r4 = fma(r11, 0.5, (-0.5))
			r11 = (r5 * 2.0)
			r13 = floor(r11)
			r11 = A.ScaleAttr[1]
			r14 = A.ScaleAttr[2]
			r15 = A.ScaleAttr[3]
			r16 = fma(D[8][3], D[8][3], r7)
			r7 = mn(0.0, r3)
			r17 = (r12 * 0)
			r12 = fma(D[9][3], D[9][3], r8)
			r8 = fma(D[10][3], D[10][3], r6)
			r6 = (r2 * 2.0)
			r18 = (r3 * 2.0)
			r19 = floor(r6)
			r6 = floor(r18)
			r18 = (r4 * 0)
			r4 = (r15 * 1)
			r15 = (r7 + (-0.0))
			r7 = clamp(r15, 0.0, 1.0)
			r15 = (r14 * 1)
			r14 = (r9 * 0)
			K[11] = (r4 * D[3][4])
			r4 = (r7 + r11)
			K[17] = (r15 * D[3][3])
			r15 = r8
			r11 = r10
			r10 = r12
			r7 = fma(r17, 2.0, 0)
			r17 = sqrt(r16)
			r9 = (r6 < 0.0)
			r20 = (r9 and 1.0 or 0.0)
			r9 = (r6 > 0.0)
			r6 = (r9 and 1.0 or 0.0)
			r9 = (r13 < 0.0)
			r21 = (r9 and 1.0 or 0.0)
			r9 = fma(r14, 2.0, 0)
			r14 = (r13 > 0.0)
			r13 = (r14 and 1.0 or 0.0)
			r14 = (0.0 - r20)
			r20 = (r14 + r6)
			r14 = sqrt(r8)
			r6 = (r19 < 0.0)
			r22 = (r6 and 1.0 or 0.0)
			r6 = (r19 > 0.0)
			r19 = (r6 and 1.0 or 0.0)
			r6 = (0.0 - r21)
			r21 = (r6 + r13)
			r13 = sqrt(r12)
			r6 = (r17 > 0.0)
			r17 = (0.0 - r22)
			r22 = (r17 + r19)
			r17 = fma(r18, 2.0, 0.052359879016876221)
			K[25] = (r14 > 0.0)
			r14 = (r22 * 0)
			r22 = (r13 > 0.0)
			r13 = (r21 * 0)
			r21 = (r4 * 1)
			r4 = A.InitRotateAttr[1]
			r18 = A.InitRotateAttr[2]
			r19 = A.InitRotateAttr[3]
			K[26] = (r21 * D[3][2])
			r21 = (r20 * 0)
			r20 = (r7 * r14)
			r23 = (r9 * r13)
			r24 = (r1 + D[2][4])
			r25 = fma(r20, (-2.0), r7)
			r7 = fma(r23, (-2.0), r9)
			r23 = (r24 * r24)
			r9 = (r17 * r21)
			r20 = (r14 * r4)
			r14 = A.ScaleAttr[4]
			r26 = fma(r9, (-2.0), r17)
			r9 = fma(r20, (-2.0), r4)
			r20 = (r23 * 0)
			r23 = A.LocalVecAttr[1]
			r4 = A.LocalVecAttr[2]
			r17 = A.LocalVecAttr[3]
			r27 = (r13 * r18)
			r13 = (r21 * r19)
			r21 = fma(r13, (-2.0), r19)
			r13 = (r20 * 0.5)
			r19 = (r13 * (-1))
			r13 = (r20 * 0.5)
			r28 = (r13 * 0)
			r13 = fma(r27, (-2.0), r18)
			r18 = (r20 * 0.5)
			r20 = (r18 * 0)
			r18 = (r5 + (-0.5))
			r27 = A.LocalPosAttr[1]
			r29 = A.LocalPosAttr[2]
			r30 = A.LocalPosAttr[3]
			r31 = (r2 + (-0.5))
			r2 = (r3 + (-0.5))
			r32 = fma(r18, 0, r21)
			r18 = fma(r31, 0, r13)
			r31 = fma(r24, r4, r19)
			r4 = fma(r2, 0, r9)
			r9 = fma(r26, r1, r32)
			r32 = fma(r24, r23, r20)
			r20 = fma(r24, r17, r28)
			r24 = fma(r7, r1, r18)
			r18 = fma(r25, r1, r4)
			r25 = fma(r31, r14, r29)
			r31 = fma(r32, r14, r27)
			r27 = fma(r20, r14, r30)
			r30 = (r31 * D[6][1])
			r14 = cos(r9)
			r20 = (r31 * D[4][1])
			K[7] = sin(r9)
			r9 = sin(r18)
			r32 = (r31 * D[5][1])
			r31 = cos(r18)
			r18 = cos(r24)
			r29 = fma(r25, D[6][2], r30)
			r30 = sin(r24)
			r24 = fma(r25, D[4][2], r20)
			if K[25] then
				r20 = rsq(r8)
				r15 = r20
			end
			r20 = fma(r25, D[5][2], r32)
			r25 = fma(r27, D[4][3], r24)
			K[31] = (r14 * r9)
			r24 = (r31 * r18)
			r32 = (r9 * r18)
			r8 = (r9 * r30)
			r9 = (r31 * r30)
			K[32] = (r14 * r31)
			r31 = (r14 * r30)
			K[8] = (r14 * r18)
			K[34] = fma(K[7], r24, r8)
			r14 = (0.0 - r9)
			K[9] = fma(K[7], r32, r14)
			r14 = fma(K[7], r8, r24)
			r24 = (0.0 - r32)
			K[10] = fma(K[7], r9, r24)
			r9 = fma(r27, D[6][3], r29)
			r29 = fma(r27, D[5][3], r20)
			K[24] = (0.0 - r31)
			r31 = (r5 * 2)
			K[28] = (0.0 - K[10])
			r5 = fma(r31, (-2.0), 2)
			K[30] = (0.0 - r14)
			r14 = r5
			if r6 then
				r5 = rsq(r16)
				r11 = r5
			end
			r5 = r11
			if r22 then
				r16 = rsq(r12)
				r12 = r16
			else
				r12 = 0
			end
			r16 = (r3 * 1)
			if r6 then
				r31 = (r11 * D[10][1])
				r27 = r31
			else
				r27 = 0
			end
			K[22] = r27
			if r6 then
				r27 = (r11 * D[8][1])
				r10 = r27
			end
			K[20] = r10
			if r6 then
				r10 = (r11 * D[9][1])
				r5 = r10
			end
			K[19] = r5
			if (not r6) then
				K[22] = 0
			end
			if (not r6) then
				K[20] = 0
			end
			if (not r6) then
				K[19] = 0
			end
			r6 = fma(r3, 0, 3)
			r3 = fma(r16, (-2.0), 1)
			r16 = r6
			r6 = r3
			if r22 then
				r3 = (r12 * D[8][2])
				r16 = r3
			end
			K[33] = r16
			if (not r22) then
				K[33] = 0
			end
			if r22 then
				r16 = (r12 * D[10][2])
				r14 = r16
			end
			K[27] = r14
			if r22 then
				r14 = (r12 * D[9][2])
				r6 = r14
			end
			K[29] = r6
			if (not r22) then
				K[27] = 0
			end
			if (not r22) then
				K[29] = 0
			end
			if K[25] then
				K[23] = (r15 * D[10][3])
			end
			if K[25] then
				K[18] = (r15 * D[9][3])
			end
			if K[25] then
				r22 = (r15 * D[8][3])
				r15 = r22
			else
				r15 = 1.4012984643248171e-45
			end
			K[15] = r15
			if (not K[25]) then
				K[15] = 0
			end
			K[13] = (r25 + D[4][4])
			K[16] = (r9 + D[6][4])
			K[21] = (r29 + D[5][4])
			r29 = (K[13] * W[11][1])
			r9 = (K[13] * W[10][1])
			r25 = fma(K[21], W[11][2], r29)
			r29 = fma(K[21], W[10][2], r9)
			r9 = fma(K[16], W[11][3], r25)
			r25 = fma(K[16], W[10][3], r29)
			r29 = (r25 + W[10][4])
			r25 = (r9 + W[11][4])
			r9 = fma(0.0, r25, r29)
			r15 = fma(0.0, r29, r25)
			r25 = (1.0 / r15)
			r15 = (r9 * 0)
			r29 = (0.0 - r15)
			r15 = fma(r25, r29, 0)
			r29 = (0.0 - r15)
			r15 = (r9 + r29)
			r29 = (r25 * r15)
			r25 = (0.0 - W[18][2])
			r15 = fma(r29, W[18][4], r25)
			r29 = (1.0 / r15)
			r15 = (0.0 - W[18][3])
			r25 = fma(r29, r15, (-1))
			r29 = (r25 * 0.5)
			r25 = clamp(r29, 0.0, 1.0)
			K[12] = (r25 <= 0.0)
			if (not K[12]) then
			else
				K[14] = (W[18][2] * 5.0)
			end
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[11] * r7)
			r7 = (K[17] * r5)
			r5 = (K[26] * r8)
			r8 = nx
			r9 = ny
			r10 = nz
			r11 = (0.0 - r6)
			r12 = (K[7] * r11)
			r11 = fma(r5, K[8], r12)
			r12 = (K[32] * r10)
			r10 = (r6 * K[31])
			r13 = (r6 * K[32])
			r14 = (0.0 * r6)
			r6 = fma(r5, K[9], r10)
			r10 = fma(0.0, r5, r14)
			r14 = fma(r7, K[24], r11)
			r11 = fma(r5, K[34], r13)
			r13 = fma(K[34], r8, r12)
			r8 = fma(r7, K[28], r11)
			r11 = (0.0 - r7)
			r12 = fma(0.0, r11, r10)
			r11 = fma(r7, K[30], r6)
			r7 = (0.0 - r9)
			r9 = fma(K[10], r7, r13)
			r13 = r9
			r9 = (0.0 + r14)
			r14 = (r9 * K[19])
			r7 = (r9 * K[22])
			r6 = (0.0 + r8)
			r8 = (r9 * K[20])
			r9 = fma(r6, K[29], r14)
			r14 = fma(r6, K[27], r7)
			r7 = fma(r6, K[33], r8)
			r6 = r8
			if K[25] then
				r13 = K[23]
			end
			r8 = r13
			if K[25] then
				r6 = K[18]
			end
			r13 = r6
			if (not K[25]) then
				r8 = 0
			end
			if (not K[25]) then
				r13 = 0
			end
			r6 = (0.0 + r11)
			r11 = fma(r6, r13, r9)
			r9 = fma(r6, r8, r14)
			r14 = fma(r6, K[15], r7)
			r6 = (r12 + 1.0)
			r12 = fma(K[21], r6, r11)
			r11 = fma(K[16], r6, r9)
			r9 = fma(K[13], r6, r14)
			r6 = (r9 * W[1][1])
			r14 = (r9 * W[0][1])
			r7 = fma(r12, W[1][2], r6)
			r6 = fma(r12, W[0][2], r14)
			r14 = (r9 * W[2][1])
			r8 = fma(r11, W[0][3], r6)
			r6 = fma(r12, W[2][2], r14)
			r14 = fma(r11, W[1][3], r7)
			r7 = (r8 + W[0][4])
			r8 = fma(r11, W[2][3], r6)
			r6 = (r14 + W[1][4])
			r14 = (r8 + W[2][4])
			r8 = (r9 * W[11][1])
			r13 = (r9 * W[3][1])
			r10 = (r9 * W[9][1])
			r5 = (r9 * W[8][1])
			r9 = fma(r12, W[11][2], r8)
			r8 = fma(r12, W[3][2], r13)
			r13 = fma(r12, W[8][2], r5)
			r5 = fma(r12, W[9][2], r10)
			r10 = fma(r11, W[3][3], r8)
			r8 = (r14 + 0)
			r14 = (r7 * W[7][1])
			r12 = (r7 * W[6][1])
			r7 = fma(r6, W[7][2], r14)
			r14 = fma(r6, W[6][2], r12)
			r6 = (r10 + W[3][4])
			r10 = fma(r11, W[9][3], r5)
			r5 = fma(r8, W[7][3], r7)
			r7 = fma(r8, W[6][3], r14)
			r8 = fma(r6, W[7][4], r5)
			r5 = fma(r6, W[6][4], r7)
			r7 = (1.0 / r8)
			r8 = fma(r11, W[11][3], r9)
			r9 = fma(r11, W[8][3], r13)
			r11 = (r8 + W[11][4])
			r8 = (r10 + W[9][4])
			r10 = (r5 * r7)
			r5 = (r9 + W[8][4])
			r9 = (r10 * r11)
			r4 = r5
			r2 = r8
			r1 = r9
			r3 = r11
			if (not K[12]) then
			else
				r1 = K[14]
				r2 = 0
				r4 = 0
			end
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

