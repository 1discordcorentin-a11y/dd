-- oink.industries
-- lua source: lua/zarev/vp/za0430/ew0430_bullet__core_02.lua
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
			r4 = (D[9][1] * D[9][1])
			r5 = A.RandomAttr[3]
			r6 = A.ScaleAttr[4]
			r7 = fma(D[9][2], D[9][2], r4)
			r4 = (D[8][1] * D[8][1])
			r8 = (D[10][1] * D[10][1])
			r9 = fma(D[8][2], D[8][2], r4)
			r4 = fma(D[10][2], D[10][2], r8)
			r8 = (r3 + r2)
			r10 = (r2 + r5)
			r11 = (r3 + r5)
			r12 = fma(r8, 0.5, (-0.5))
			r8 = fma(r10, 0.5, (-0.5))
			r10 = fma(r11, 0.5, (-0.5))
			r11 = A.ScaleAttr[1]
			r13 = A.ScaleAttr[2]
			r14 = A.ScaleAttr[3]
			r15 = (r12 * 0)
			r12 = (r8 * 0)
			r8 = (r10 * 0)
			r10 = mn(0.0, r3)
			r16 = fma(r15, 2.0, 0)
			r15 = (r10 + (-0.0))
			r10 = clamp(r15, 0.0, 1.0)
			r15 = (r13 * 1)
			r13 = (r10 + r11)
			r11 = fma(D[8][3], D[8][3], r9)
			r9 = sqrt(r11)
			r10 = (r2 * 2.0)
			r17 = fma(D[9][3], D[9][3], r7)
			r7 = floor(r10)
			r10 = (r14 * 1)
			r14 = fma(D[10][3], D[10][3], r4)
			r4 = (r3 * 2.0)
			r18 = (r5 * 2.0)
			r19 = floor(r4)
			r4 = r14
			r20 = r11
			r21 = r17
			r22 = floor(r18)
			K[8] = (r15 * D[3][3])
			K[28] = (r10 * D[3][4])
			r10 = fma(r12, 2.0, 0)
			r12 = (r7 > 0.0)
			r15 = (r12 and 1.0 or 0.0)
			r12 = fma(r8, 2.0, 0)
			r8 = (r7 < 0.0)
			r7 = (r8 and 1.0 or 0.0)
			r8 = (r19 > 0.0)
			r18 = (r8 and 1.0 or 0.0)
			r8 = (r22 > 0.0)
			r23 = (r8 and 1.0 or 0.0)
			r8 = (0.0 - r7)
			r7 = (r15 + r8)
			r8 = (r19 < 0.0)
			r19 = (r8 and 1.0 or 0.0)
			r8 = (r22 < 0.0)
			r22 = (r8 and 1.0 or 0.0)
			r8 = (0.0 - r19)
			r19 = (r18 + r8)
			r8 = sqrt(r17)
			r18 = (0.0 - r22)
			r22 = (r23 + r18)
			r23 = A.InitRotateAttr[1]
			r18 = A.InitRotateAttr[2]
			r15 = A.InitRotateAttr[3]
			r24 = (r8 > 0.0)
			r8 = sqrt(r14)
			r25 = (r13 * 1)
			r13 = (r7 * 0)
			r7 = (r19 * 0)
			r19 = (r8 > 0.0)
			r8 = (r22 * 0)
			K[12] = (r25 * D[3][2])
			r25 = (r16 * r13)
			r22 = (r13 * r23)
			r13 = (r1 + D[2][4])
			r26 = (r10 * r8)
			r27 = (r9 > 0.0)
			r9 = fma(r25, (-2.0), r16)
			r16 = fma(r22, (-2.0), r23)
			r22 = (r12 * r7)
			r23 = (r13 * r13)
			r25 = (r7 * r15)
			r7 = (r8 * r18)
			r8 = fma(r26, (-2.0), r10)
			r26 = fma(r22, (-2.0), r12)
			r12 = A.LocalVecAttr[1]
			r22 = A.LocalVecAttr[2]
			r10 = A.LocalVecAttr[3]
			r28 = fma(r25, (-2.0), r15)
			r15 = fma(r7, (-2.0), r18)
			r18 = (r23 * 0)
			r23 = A.LocalPosAttr[1]
			r7 = A.LocalPosAttr[2]
			r25 = A.LocalPosAttr[3]
			r29 = (r18 * 0.5)
			r30 = (r29 * 0)
			r29 = (r18 * 0.5)
			r31 = (r29 * (-1))
			r29 = (r3 + (-0.5))
			r3 = (r18 * 0.5)
			r18 = (r3 * 0)
			r3 = fma(r29, 0, r16)
			r29 = (r2 + (-0.5))
			r16 = fma(r13, r22, r31)
			r31 = fma(r13, r10, r18)
			r10 = fma(r29, 0, r15)
			r29 = (r5 + (-0.5))
			r5 = fma(r13, r12, r30)
			r30 = fma(r16, r6, r7)
			r16 = fma(r29, 0, r28)
			r29 = fma(r9, r1, r3)
			r9 = fma(r5, r6, r23)
			r23 = fma(r26, r1, r16)
			r16 = fma(r8, r1, r10)
			r1 = fma(r31, r6, r25)
			r31 = fma(r2, 0, 2)
			r2 = r31
			r31 = cos(r16)
			r25 = (r9 * D[4][1])
			r6 = sin(r23)
			r10 = cos(r23)
			r23 = (r9 * D[6][1])
			r8 = sin(r29)
			r26 = (r9 * D[5][1])
			r9 = cos(r29)
			r29 = fma(r30, D[4][2], r25)
			K[14] = sin(r16)
			r16 = fma(r30, D[6][2], r23)
			if r19 then
				r23 = rsq(r14)
				r4 = r23
			end
			r23 = fma(r30, D[5][2], r26)
			K[32] = (r6 * r31)
			r26 = fma(r1, D[6][3], r16)
			r16 = (r6 * r8)
			r30 = (r6 * r9)
			r6 = (r10 * r9)
			K[7] = (r9 * r31)
			r9 = fma(r1, D[4][3], r29)
			r29 = fma(r1, D[5][3], r23)
			K[9] = (r8 * r31)
			r1 = (r10 * r8)
			K[10] = (r10 * r31)
			K[30] = fma(K[14], r16, r6)
			r10 = (0.0 - r30)
			K[15] = fma(K[14], r1, r10)
			r10 = (0.0 - r1)
			K[16] = fma(K[14], r30, r10)
			K[22] = fma(K[14], r6, r16)
			if r27 then
				r6 = rsq(r11)
				r2 = r6
			end
			r6 = r2
			if r27 then
				r11 = (r2 * D[10][1])
				r20 = r11
			end
			K[27] = r20
			if r27 then
				r20 = (r2 * D[9][1])
				r11 = r20
			else
				r11 = 0
			end
			K[26] = r11
			if r27 then
				r11 = (r2 * D[8][1])
				r6 = r11
			end
			K[23] = r6
			if (not r27) then
				K[23] = 0
			end
			if (not r27) then
				K[27] = 0
			end
			r6 = K[27]
			if (not r27) then
				K[26] = 0
			end
			K[17] = (r9 + D[4][4])
			if r24 then
				r9 = rsq(r17)
				r17 = r9
			else
				r17 = 1.4012984643248171e-45
			end
			K[21] = (r29 + D[5][4])
			r29 = (K[17] * W[11][1])
			r9 = (K[17] * W[10][1])
			K[13] = (r26 + D[6][4])
			r26 = r17
			if (not r24) then
				r21 = 0
			end
			r27 = fma(K[21], W[11][2], r29)
			r29 = fma(K[21], W[10][2], r9)
			K[11] = r21
			if r24 then
				r21 = (r17 * D[10][2])
				K[11] = r21
			end
			if r24 then
				r21 = (r17 * D[9][2])
				r6 = r21
			end
			K[29] = r6
			if r24 then
				r6 = (r17 * D[8][2])
				r26 = r6
			end
			K[20] = r26
			if (not r24) then
				K[29] = 0
			end
			if (not r24) then
				K[20] = 0
			end
			r24 = fma(K[13], W[11][3], r27)
			r27 = fma(K[13], W[10][3], r29)
			r29 = (r24 + W[11][4])
			r24 = (r27 + W[10][4])
			r27 = fma(0.0, r29, r24)
			r26 = fma(0.0, r24, r29)
			r24 = (1.0 / r26)
			if r19 then
				r26 = (r4 * D[10][3])
				r29 = r26
			else
				r29 = 1.4012984643248171e-45
			end
			K[18] = r29
			if (not r19) then
				K[18] = 0
			end
			if r19 then
				r29 = (r4 * D[9][3])
				r26 = r29
			else
				r26 = 0
			end
			K[24] = r26
			if (not r19) then
				K[24] = 0
			end
			if r19 then
				r26 = (r4 * D[8][3])
				r4 = r26
			else
				r4 = 1.4012984643248171e-45
			end
			K[31] = r4
			if (not r19) then
				K[31] = 0
			end
			r19 = (r27 * r24)
			r24 = (0.0 - W[18][2])
			r27 = fma(r19, W[18][4], r24)
			r19 = (1.0 / r27)
			r27 = (0.0 - W[18][3])
			r24 = fma(r19, r27, (-0.0099999997764825821))
			r19 = (r24 * 1.0101010098729544)
			r24 = clamp(r19, 0.0, 1.0)
			K[25] = (r24 <= 0.0)
			if (not K[25]) then
			else
				K[19] = (W[18][2] * 5.0)
			end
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[28] * r7)
			r7 = (K[8] * r8)
			r8 = (K[12] * r6)
			r6 = (r7 * K[9])
			r9 = (0.0 - r8)
			r10 = fma(K[14], r9, r6)
			r9 = (r7 * K[30])
			r6 = (r7 * K[15])
			r11 = (0.0 * r7)
			r7 = fma(r8, K[32], r9)
			r9 = fma(r8, K[10], r6)
			r6 = fma(0.0, r8, r11)
			r11 = fma(K[22], r5, r9)
			r9 = fma(K[7], r5, r10)
			r10 = fma(0.0, r5, r6)
			r6 = fma(K[16], r5, r7)
			r5 = (0.0 + r11)
			r11 = (r5 * K[23])
			r7 = (r5 * K[27])
			r8 = (r5 * K[26])
			r5 = (0.0 + r6)
			r6 = fma(r5, K[11], r7)
			r7 = fma(r5, K[29], r8)
			r8 = fma(r5, K[20], r11)
			r5 = (0.0 + r9)
			r9 = fma(r5, K[18], r6)
			r6 = fma(r5, K[24], r7)
			r7 = (r10 + 1.0)
			r10 = fma(r5, K[31], r8)
			r8 = fma(K[17], r7, r10)
			r10 = fma(K[13], r7, r9)
			r9 = fma(K[21], r7, r6)
			r6 = (r8 * W[11][1])
			r7 = (r8 * W[10][1])
			r5 = (r8 * W[8][1])
			r11 = (r8 * W[9][1])
			r8 = fma(r9, W[11][2], r6)
			r6 = fma(r9, W[10][2], r7)
			r7 = fma(r9, W[8][2], r5)
			r5 = fma(r9, W[9][2], r11)
			r9 = fma(r10, W[11][3], r8)
			r8 = fma(r10, W[10][3], r6)
			r6 = fma(r10, W[8][3], r7)
			r7 = fma(r10, W[9][3], r5)
			r5 = (r8 + W[10][4])
			r8 = (r9 + W[11][4])
			r9 = (r6 + W[8][4])
			r6 = (r7 + W[9][4])
			r3 = r9
			r2 = r6
			r1 = r5
			r4 = r8
			if (not K[25]) then
			else
				r1 = K[19]
				r2 = 0
				r3 = 0
			end
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

