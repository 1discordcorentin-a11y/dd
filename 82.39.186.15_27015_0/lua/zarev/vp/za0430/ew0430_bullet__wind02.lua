-- oink.industries
-- lua source: lua/zarev/vp/za0430/ew0430_bullet__wind02.lua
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
			r4 = A.RandomAttr[3]
			r5 = (D[9][1] * D[9][1])
			r6 = (D[8][1] * D[8][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[8][2], D[8][2], r6)
			r6 = (D[10][1] * D[10][1])
			r8 = (r3 + r2)
			r9 = (r2 + r4)
			r10 = (r3 + r4)
			r11 = fma(D[10][2], D[10][2], r6)
			r6 = fma(r8, 0.5, (-0.5))
			r8 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = (r3 * 2.0)
			r12 = floor(r10)
			r10 = A.ScaleAttr[1]
			r13 = A.ScaleAttr[2]
			r14 = A.ScaleAttr[3]
			r15 = fma(D[8][3], D[8][3], r5)
			r5 = (r2 * 2.0)
			r16 = fma(D[9][3], D[9][3], r7)
			r7 = floor(r5)
			r5 = mn(0.0, r3)
			r17 = fma(D[10][3], D[10][3], r11)
			r11 = (r4 * 2.0)
			r18 = floor(r11)
			r11 = (r6 * 0)
			r6 = (r13 * 1)
			r13 = (r5 + (-0.0))
			r5 = clamp(r13, 0.0, 1.0)
			r13 = (r14 * 1)
			r14 = (r8 * 0)
			r8 = (r9 * 0)
			K[17] = (r6 * D[3][3])
			r6 = (r5 + r10)
			K[30] = (r13 * D[3][4])
			r13 = (r7 < 0.0)
			r10 = (r13 and 1.0 or 0.0)
			r13 = (r7 > 0.0)
			r7 = (r13 and 1.0 or 0.0)
			r13 = (r12 < 0.0)
			r5 = (r13 and 1.0 or 0.0)
			r13 = r15
			r9 = r17
			r19 = (0.0 - r10)
			r10 = (r19 + r7)
			r19 = (r12 > 0.0)
			r12 = (r19 and 1.0 or 0.0)
			r19 = (r18 < 0.0)
			r7 = (r19 and 1.0 or 0.0)
			r19 = (r18 > 0.0)
			r18 = (r19 and 1.0 or 0.0)
			r19 = (0.0 - r5)
			r5 = (r19 + r12)
			r19 = fma(r11, 2.0, 0)
			r11 = fma(r14, 2.0, 0)
			r14 = sqrt(r16)
			r12 = fma(r8, 2.0, 0)
			r8 = (0.0 - r7)
			r7 = (r8 + r18)
			r8 = sqrt(r15)
			r18 = sqrt(r17)
			r20 = (r1 + D[2][4])
			r21 = (r8 > 0.0)
			r8 = (r6 * 1)
			r6 = (r14 > 0.0)
			r14 = (r18 > 0.0)
			r18 = (r10 * 0)
			r10 = A.InitRotateAttr[1]
			r22 = A.InitRotateAttr[2]
			r23 = A.InitRotateAttr[3]
			r24 = (r7 * 0)
			K[15] = (r8 * D[3][2])
			r8 = (r5 * 0)
			r5 = (r19 * r18)
			r7 = (r11 * r24)
			r25 = (r20 * r20)
			r26 = fma(r5, (-2.0), r19)
			r19 = fma(r7, (-2.0), r11)
			r7 = (r18 * r10)
			r18 = A.ScaleAttr[4]
			r11 = fma(r7, (-2.0), r10)
			r7 = (r25 * 0)
			r25 = A.LocalVecAttr[1]
			r10 = A.LocalVecAttr[2]
			r5 = A.LocalVecAttr[3]
			r27 = (r12 * r8)
			r28 = (r24 * r22)
			r24 = (r8 * r23)
			r8 = fma(r27, (-2.0), r12)
			r12 = (r7 * 0.5)
			r27 = (r12 * (-1))
			r12 = (r7 * 0.5)
			r29 = (r12 * 0)
			r12 = fma(r28, (-2.0), r22)
			r22 = fma(r24, (-2.0), r23)
			r23 = (r7 * 0.5)
			r7 = (r23 * 0)
			r23 = A.LocalPosAttr[1]
			r24 = A.LocalPosAttr[2]
			r28 = A.LocalPosAttr[3]
			r30 = (r3 + (-0.5))
			r3 = (r2 + (-0.5))
			r31 = (r4 + (-0.5))
			r32 = fma(r30, 0, r11)
			r30 = fma(r3, 0, r12)
			r12 = fma(r20, r10, r27)
			r27 = fma(r20, r25, r7)
			r25 = fma(r20, r5, r29)
			r20 = fma(r12, r18, r24)
			r12 = fma(r31, 0, r22)
			r31 = fma(r8, r1, r12)
			r8 = fma(r26, r1, r32)
			r32 = fma(r19, r1, r30)
			r30 = fma(r27, r18, r23)
			r27 = fma(r25, r18, r28)
			r18 = fma(r4, 0, 1)
			r4 = fma(r2, 0, 1)
			r25 = r4
			r4 = r18
			r18 = cos(r31)
			r28 = (r30 * D[6][1])
			K[26] = sin(r31)
			r31 = cos(r8)
			r23 = sin(r8)
			r8 = (r30 * D[5][1])
			r19 = cos(r32)
			r1 = sin(r32)
			r32 = (r30 * D[4][1])
			r30 = fma(r20, D[6][2], r28)
			if r21 then
				r28 = rsq(r15)
				r13 = r28
			end
			if r14 then
				r28 = rsq(r17)
				r9 = r28
			end
			r28 = fma(r20, D[5][2], r8)
			r8 = fma(r20, D[4][2], r32)
			K[19] = (r18 * r31)
			K[18] = (r18 * r23)
			r32 = (r31 * r19)
			K[24] = (r18 * r19)
			r20 = (r31 * r1)
			r31 = (r23 * r19)
			r19 = (r23 * r1)
			r23 = (r18 * r1)
			r18 = fma(r27, D[6][3], r30)
			r30 = fma(r27, D[5][3], r28)
			r28 = (0.0 - r20)
			K[27] = fma(K[26], r31, r28)
			K[8] = fma(K[26], r32, r19)
			r28 = fma(K[26], r19, r32)
			r19 = (0.0 - r31)
			r31 = fma(K[26], r20, r19)
			r20 = fma(r27, D[4][3], r8)
			r8 = fma(r2, 0, 1)
			K[14] = (0.0 - r23)
			K[22] = (0.0 - r31)
			r31 = K[8]
			r23 = r8
			r8 = r9
			if r6 then
				r2 = rsq(r16)
				r16 = r2
			else
				r16 = 0
			end
			if r21 then
				r2 = (r13 * D[9][1])
				r31 = r2
			end
			K[25] = r31
			if (not r21) then
				K[25] = 0
			end
			if r21 then
				r31 = (r13 * D[8][1])
				r2 = r31
			else
				r2 = 0
			end
			K[23] = r2
			if (not r21) then
				K[23] = 0
			end
			if r21 then
				r2 = (r13 * D[10][1])
				r13 = r2
			else
				r13 = 0
			end
			K[20] = r13
			if (not r21) then
				K[20] = 0
			end
			K[12] = (0.0 - r28)
			if r6 then
				r28 = (r16 * D[10][2])
				r23 = r28
			end
			K[9] = r23
			if (not r6) then
				K[9] = 0
			end
			if r6 then
				r23 = (r16 * D[8][2])
				r25 = r23
			end
			K[7] = r25
			if r6 then
				r25 = (r16 * D[9][2])
				r4 = r25
			end
			K[29] = r4
			if (not r6) then
				K[7] = 0
			end
			r4 = K[7]
			if (not r6) then
				K[29] = 0
			end
			r6 = K[29]
			if r14 then
				r25 = (r9 * D[8][3])
				r4 = r25
			end
			K[21] = r4
			if r14 then
				r4 = (r9 * D[9][3])
				r6 = r4
			end
			K[13] = r6
			if r14 then
				r6 = (r9 * D[10][3])
				r8 = r6
			end
			K[16] = r8
			if (not r14) then
				K[21] = 0
			end
			if (not r14) then
				K[16] = 0
			end
			if (not r14) then
				K[13] = 0
			end
			K[11] = (r30 + D[5][4])
			K[10] = (r18 + D[6][4])
			K[28] = (r20 + D[4][4])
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[17] * r5)
			r5 = (K[30] * r7)
			r7 = (K[15] * r8)
			r8 = (0.0 - r5)
			r9 = (K[26] * r8)
			r8 = fma(r7, K[24], r9)
			r9 = (K[19] * r5)
			r10 = (K[18] * r5)
			r11 = (0.0 * r5)
			r5 = fma(r7, K[8], r9)
			r9 = fma(0.0, r7, r11)
			r11 = fma(r7, K[27], r10)
			r10 = fma(r6, K[14], r8)
			r8 = fma(r6, K[22], r5)
			r5 = (0.0 + r10)
			r10 = (0.0 - r6)
			r7 = fma(0.0, r10, r9)
			r9 = fma(r6, K[12], r11)
			r11 = (r5 * K[23])
			r6 = (r5 * K[25])
			r10 = (r5 * K[20])
			r5 = (0.0 + r8)
			r8 = fma(r5, K[9], r10)
			r10 = fma(r5, K[7], r11)
			r11 = fma(r5, K[29], r6)
			r6 = (0.0 + r9)
			r9 = fma(r6, K[21], r10)
			r10 = fma(r6, K[16], r8)
			r8 = fma(r6, K[13], r11)
			r11 = (r7 + 1.0)
			r7 = fma(K[11], r11, r8)
			r8 = fma(K[10], r11, r10)
			r10 = fma(K[28], r11, r9)
			r11 = (r10 * W[3][1])
			r9 = (r10 * W[0][1])
			r6 = fma(r7, W[3][2], r11)
			r11 = fma(r7, W[0][2], r9)
			r9 = (r10 * W[1][1])
			r5 = (r10 * W[2][1])
			r12 = (r10 * W[11][1])
			r13 = (r10 * W[9][1])
			r14 = (r10 * W[8][1])
			r10 = fma(r7, W[2][2], r5)
			r5 = fma(r7, W[8][2], r14)
			r14 = fma(r8, W[2][3], r10)
			r10 = fma(r7, W[1][2], r9)
			r9 = fma(r7, W[11][2], r12)
			r12 = fma(r7, W[9][2], r13)
			r7 = fma(r8, W[3][3], r6)
			r6 = fma(r8, W[0][3], r11)
			r11 = fma(r8, W[1][3], r10)
			r10 = (r6 + W[0][4])
			r6 = (r14 + W[2][4])
			r14 = (r11 + W[1][4])
			r11 = (r10 * W[7][1])
			r13 = (r6 + 0.30000001192092896)
			r6 = (r10 * W[6][1])
			r10 = fma(r14, W[7][2], r11)
			r11 = (r7 + W[3][4])
			r7 = fma(r14, W[6][2], r6)
			r14 = fma(r13, W[7][3], r10)
			r10 = fma(r8, W[11][3], r9)
			r9 = fma(r13, W[6][3], r7)
			r13 = fma(r11, W[7][4], r14)
			r14 = (1.0 / r13)
			r13 = fma(r11, W[6][4], r9)
			r11 = fma(r8, W[9][3], r12)
			r12 = fma(r8, W[8][3], r5)
			r5 = (r13 * r14)
			r14 = (r10 + W[11][4])
			r10 = (r11 + W[9][4])
			r11 = (r12 + W[8][4])
			r12 = (r5 * r14)
			r3 = r11
			r2 = r10
			r1 = r12
			r4 = r14
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

