-- oink.industries
-- lua source: lua/zarev/vp/za0430/ew0430_bullet__core_03.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29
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
			r4 = (D[10][1] * D[10][1])
			r5 = A.RandomAttr[3]
			r6 = A.ScaleAttr[4]
			r7 = (D[9][1] * D[9][1])
			r8 = fma(D[10][2], D[10][2], r4)
			r4 = fma(D[9][2], D[9][2], r7)
			r7 = (D[8][1] * D[8][1])
			r9 = fma(D[8][2], D[8][2], r7)
			r7 = (r3 + r2)
			r10 = (r2 + r5)
			r11 = (r3 + r5)
			r12 = fma(r7, 0.5, (-0.5))
			r7 = fma(r10, 0.5, (-0.5))
			r10 = fma(r11, 0.5, (-0.5))
			r11 = A.ScaleAttr[1]
			r13 = A.ScaleAttr[2]
			r14 = A.ScaleAttr[3]
			r15 = fma(D[10][3], D[10][3], r8)
			r8 = (r12 * 0)
			r12 = mn(0.0, r3)
			r16 = (r13 * 1)
			r13 = (r14 * 1)
			r14 = (r12 + (-0.0))
			r12 = clamp(r14, 0.0, 1.0)
			r14 = (r7 * 0)
			r7 = (r12 + r11)
			r12 = fma(D[9][3], D[9][3], r4)
			r4 = fma(D[8][3], D[8][3], r9)
			r9 = (r2 * 2.0)
			r11 = sqrt(r4)
			r17 = floor(r9)
			r9 = (r3 * 2.0)
			r18 = (r5 * 2.0)
			r19 = floor(r9)
			r9 = floor(r18)
			r18 = r4
			r20 = r15
			r21 = r12
			K[22] = (r16 * D[3][3])
			K[20] = (r13 * D[3][4])
			r13 = (r10 * 0)
			r10 = fma(r8, 2.0, 0)
			r8 = (r17 > 0.0)
			r16 = (r8 and 1.0 or 0.0)
			r8 = fma(r14, 2.0, 0)
			r14 = (r17 < 0.0)
			r17 = (r14 and 1.0 or 0.0)
			r14 = (r19 > 0.0)
			r22 = (r14 and 1.0 or 0.0)
			r14 = (r19 < 0.0)
			r19 = (r14 and 1.0 or 0.0)
			r14 = (r9 > 0.0)
			r23 = (r14 and 1.0 or 0.0)
			r14 = fma(r13, 2.0, 0)
			r13 = (r9 < 0.0)
			r9 = (r13 and 1.0 or 0.0)
			r13 = (0.0 - r19)
			r19 = (r22 + r13)
			r13 = sqrt(r12)
			r22 = (0.0 - r9)
			r9 = (r23 + r22)
			r22 = sqrt(r15)
			r23 = (0.0 - r17)
			r17 = (r16 + r23)
			r16 = A.InitRotateAttr[1]
			r23 = A.InitRotateAttr[2]
			r24 = A.InitRotateAttr[3]
			r25 = (r17 * 0)
			r17 = (r19 * 0)
			r19 = (r7 * 1)
			r7 = (r22 > 0.0)
			r22 = (r9 * 0)
			K[21] = (r11 > 0.0)
			K[11] = (r19 * D[3][2])
			r19 = (r8 * r22)
			r11 = (r25 * r16)
			r9 = (r1 + D[2][4])
			K[29] = (r13 > 0.0)
			r13 = fma(r19, (-2.0), r8)
			r8 = fma(r11, (-2.0), r16)
			r11 = (r10 * r25)
			r25 = (r14 * r17)
			r16 = (r9 * r9)
			r19 = (r17 * r24)
			r17 = (r22 * r23)
			r22 = fma(r11, (-2.0), r10)
			r10 = fma(r25, (-2.0), r14)
			r14 = A.LocalVecAttr[1]
			r25 = A.LocalVecAttr[2]
			r11 = A.LocalVecAttr[3]
			r26 = fma(r19, (-2.0), r24)
			r24 = fma(r17, (-2.0), r23)
			r17 = (r16 * 0)
			r16 = A.LocalPosAttr[1]
			r23 = A.LocalPosAttr[2]
			r19 = A.LocalPosAttr[3]
			r27 = (r17 * 0.5)
			r28 = (r27 * (-1))
			r27 = (r17 * 0.5)
			r29 = (r27 * 0)
			r27 = (r3 + (-0.5))
			r3 = (r17 * 0.5)
			r17 = (r3 * 0)
			r3 = fma(r27, 0, r8)
			r8 = (r2 + (-0.5))
			r2 = fma(r9, r25, r28)
			r25 = fma(r8, 0, r24)
			r24 = fma(r9, r14, r29)
			r14 = fma(r9, r11, r17)
			r11 = (r5 + (-0.5))
			r5 = fma(r22, r1, r3)
			r22 = fma(r24, r6, r16)
			r24 = fma(r11, 0, r26)
			r26 = fma(r13, r1, r25)
			r25 = fma(r2, r6, r23)
			r2 = fma(r10, r1, r24)
			r10 = fma(r14, r6, r19)
			r14 = (r22 * D[6][1])
			r19 = cos(r26)
			r6 = (r22 * D[4][1])
			K[31] = sin(r26)
			r26 = sin(r2)
			r1 = (r22 * D[5][1])
			r22 = cos(r2)
			r2 = sin(r5)
			r24 = cos(r5)
			r5 = fma(r25, D[4][2], r6)
			r6 = fma(r25, D[6][2], r14)
			r14 = fma(r25, D[5][2], r1)
			if K[21] then
				r25 = rsq(r4)
				r18 = r25
			end
			r25 = r18
			if r7 then
				r4 = rsq(r15)
				r20 = r4
			end
			r4 = fma(r10, D[4][3], r5)
			K[7] = (r26 * r19)
			r5 = fma(r10, D[6][3], r6)
			r6 = (r26 * r2)
			r15 = (r26 * r24)
			r26 = (r22 * r24)
			K[8] = (r24 * r19)
			r24 = (r22 * r2)
			K[9] = (r2 * r19)
			K[10] = fma(K[31], r6, r26)
			K[30] = fma(K[31], r26, r6)
			r26 = fma(r10, D[5][3], r14)
			r14 = (0.0 - r15)
			K[12] = fma(K[31], r24, r14)
			r14 = (0.0 - r24)
			K[13] = fma(K[31], r15, r14)
			K[28] = (r22 * r19)
			if K[29] then
				r22 = rsq(r12)
				r12 = r22
			else
				r12 = 0
			end
			if K[21] then
				r22 = (r18 * D[9][1])
				r19 = r22
			else
				r19 = 0
			end
			K[19] = r19
			if (not K[21]) then
				K[19] = 0
			end
			if K[29] then
				r19 = (r12 * D[9][2])
				r21 = r19
			end
			K[17] = r21
			if K[21] then
				K[16] = (r18 * D[8][1])
			end
			if K[21] then
				K[14] = (r18 * D[10][1])
			end
			if (not K[29]) then
				K[17] = 0
			end
			if K[29] then
				r18 = (r12 * D[8][2])
				r25 = r18
			end
			K[25] = r25
			if (not K[29]) then
				K[25] = 0
			end
			if K[29] then
				K[32] = (r12 * D[10][2])
			end
			if r7 then
				r12 = (r20 * D[9][3])
				r25 = r12
			else
				r25 = 0
			end
			K[24] = r25
			if r7 then
				r25 = (r20 * D[8][3])
				r12 = r25
			else
				r12 = 0
			end
			K[23] = r12
			if (not r7) then
				K[23] = 0
			end
			if r7 then
				r12 = (r20 * D[10][3])
				r20 = r12
			else
				r20 = 0
			end
			K[15] = r20
			if (not r7) then
				K[15] = 0
			end
			if (not r7) then
				K[24] = 0
			end
			K[27] = (r26 + D[5][4])
			K[26] = (r4 + D[4][4])
			K[18] = (r5 + D[6][4])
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
			r6 = (K[22] * r5)
			r5 = (K[20] * r7)
			r7 = r5
			r9 = (K[11] * r8)
			r8 = (r6 * K[9])
			r10 = (0.0 - r9)
			r11 = fma(K[31], r10, r8)
			r8 = (r6 * K[12])
			r10 = (r6 * K[10])
			r12 = (0.0 * r6)
			r6 = fma(r9, K[28], r8)
			r8 = fma(r9, K[7], r10)
			r10 = fma(0.0, r9, r12)
			r9 = fma(K[30], r5, r6)
			r6 = fma(K[8], r5, r11)
			r11 = fma(K[13], r5, r8)
			r8 = (0.0 + r9)
			r9 = r10
			r12 = fma(0.0, r5, r10)
			if K[21] then
				r7 = K[16]
			end
			r10 = r7
			if (not K[21]) then
				r10 = 0
			end
			r7 = r10
			if K[21] then
				r9 = K[14]
			end
			r5 = r9
			if (not K[21]) then
				r5 = 0
			end
			r9 = (r8 * K[19])
			r13 = (0.0 + r11)
			r11 = (r8 * r10)
			r10 = (r8 * r5)
			r5 = fma(r13, K[17], r9)
			if K[29] then
				r7 = K[32]
			end
			r9 = r7
			if (not K[29]) then
				r9 = 0
			end
			r7 = fma(r13, K[25], r11)
			r11 = fma(r13, r9, r10)
			r9 = (0.0 + r6)
			r6 = fma(r9, K[23], r7)
			r7 = fma(r9, K[15], r11)
			r11 = fma(r9, K[24], r5)
			r9 = (r12 + 1.0)
			r12 = fma(K[27], r9, r11)
			r11 = fma(K[26], r9, r6)
			r6 = fma(K[18], r9, r7)
			r9 = (r11 * W[11][1])
			r7 = (r11 * W[9][1])
			r5 = (r11 * W[8][1])
			r13 = (r11 * W[10][1])
			r11 = fma(r12, W[11][2], r9)
			r9 = fma(r12, W[9][2], r7)
			r7 = fma(r12, W[8][2], r5)
			r5 = fma(r6, W[11][3], r11)
			r11 = fma(r12, W[10][2], r13)
			r13 = fma(r6, W[9][3], r9)
			r9 = fma(r6, W[8][3], r7)
			r7 = fma(r6, W[10][3], r11)
			r6 = (r5 + W[11][4])
			r5 = (r13 + W[9][4])
			r13 = (r9 + W[8][4])
			r9 = (r7 + W[10][4])
			r3 = r13
			r2 = r5
			r1 = r9
			r4 = r6
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

