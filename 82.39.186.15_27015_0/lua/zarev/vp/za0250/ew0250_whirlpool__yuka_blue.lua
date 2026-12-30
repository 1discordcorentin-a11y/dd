-- oink.industries
-- lua source: lua/zarev/vp/za0250/ew0250_whirlpool__yuka_blue.lua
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
			r2 = A.RandomAttr[1]
			r3 = A.RandomAttr[2]
			r4 = A.RandomAttr[3]
			r5 = (D[10][1] * D[10][1])
			r6 = A.ScaleAttr[4]
			r7 = (D[8][1] * D[8][1])
			r8 = (D[9][1] * D[9][1])
			r9 = fma(D[10][2], D[10][2], r5)
			r5 = fma(D[8][2], D[8][2], r7)
			r7 = fma(D[9][2], D[9][2], r8)
			r8 = (r2 + r3)
			r10 = (r3 + r4)
			r11 = (r2 + r4)
			r12 = fma(r8, 0.5, (-0.5))
			r8 = fma(r10, 0.5, (-0.5))
			r10 = fma(r11, 0.5, (-0.5))
			r11 = A.ScaleAttr[1]
			r13 = A.ScaleAttr[2]
			r14 = A.ScaleAttr[3]
			r15 = (r10 * 0)
			r10 = fma(D[9][3], D[9][3], r7)
			r7 = (r12 * 0)
			r12 = fma(D[8][3], D[8][3], r5)
			r5 = (r3 * 2.0)
			r16 = floor(r5)
			r5 = (r13 * 1)
			r13 = (r14 * 1)
			r14 = mn(0.0, r2)
			r17 = (r8 * 0)
			r8 = (r4 * 2.0)
			K[7] = (r5 * D[3][3])
			r5 = floor(r8)
			K[24] = (r13 * D[3][4])
			r13 = (r16 < 0.0)
			r8 = (r13 and 1.0 or 0.0)
			r13 = (r14 + (-0.0))
			r14 = clamp(r13, 0.0, 1.0)
			r13 = (r16 > 0.0)
			r16 = (r13 and 1.0 or 0.0)
			r13 = (r14 + r11)
			r14 = (r2 * 2.0)
			r11 = (0.0 - r8)
			r8 = (r11 + r16)
			r11 = fma(D[10][3], D[10][3], r9)
			r9 = floor(r14)
			r14 = (r5 < 0.0)
			r16 = (r14 and 1.0 or 0.0)
			r14 = r12
			r18 = r11
			r19 = (r5 > 0.0)
			r5 = (r19 and 1.0 or 0.0)
			r19 = sqrt(r12)
			r20 = (0.0 - r16)
			r16 = (r20 + r5)
			r5 = (r9 < 0.0)
			r20 = (r5 and 1.0 or 0.0)
			r5 = fma(r15, 2.0, 0)
			r15 = fma(r7, 2.0, 0)
			r7 = sqrt(r10)
			r21 = fma(r17, 2.0, 0)
			r17 = sqrt(r11)
			r22 = (r9 > 0.0)
			r9 = (r22 and 1.0 or 0.0)
			r22 = (r19 > 0.0)
			r19 = (0.0 - r20)
			r20 = (r19 + r9)
			r19 = (r7 > 0.0)
			r7 = (r17 > 0.0)
			r17 = (r13 * 1)
			r13 = (r16 * 0)
			r16 = (r20 * 0)
			K[25] = (r17 * D[3][2])
			r17 = (r8 * 0)
			r8 = A.InitRotateAttr[1]
			r20 = A.InitRotateAttr[2]
			r9 = A.InitRotateAttr[3]
			r23 = (r15 * r17)
			r24 = (r21 * r13)
			r25 = (r5 * r16)
			r26 = fma(r23, (-2.0), r15)
			r15 = (r13 * r20)
			r13 = fma(r24, (-2.0), r21)
			r21 = (r1 + D[2][4])
			r24 = fma(r25, (-2.0), r5)
			r5 = (r17 * r8)
			r17 = A.LocalVecAttr[1]
			r25 = A.LocalVecAttr[2]
			r23 = A.LocalVecAttr[3]
			r27 = fma(r15, (-2.0), r20)
			r15 = A.LocalPosAttr[1]
			r20 = A.LocalPosAttr[2]
			r28 = A.LocalPosAttr[3]
			r29 = (r21 * r21)
			r30 = fma(r5, (-2.0), r8)
			r8 = (r16 * r9)
			r16 = (r29 * 0)
			r29 = fma(r8, (-2.0), r9)
			r9 = (r16 * 0.5)
			r8 = (r9 * (-1))
			r9 = (r16 * 0.5)
			r5 = (r9 * 0)
			r9 = (r2 + (-0.5))
			r31 = (r16 * 0.5)
			r16 = (r31 * 0)
			r31 = (r4 + (-0.5))
			r4 = fma(r9, 0, r30)
			r30 = fma(r31, 0, r29)
			r31 = fma(r21, r25, r8)
			r25 = (r3 + (-0.5))
			r3 = fma(r21, r17, r16)
			r16 = fma(r21, r23, r5)
			r23 = fma(r26, r1, r4)
			r26 = fma(r24, r1, r30)
			r24 = fma(r31, r6, r20)
			r20 = fma(r25, 0, r27)
			r27 = fma(r13, r1, r20)
			r20 = fma(r3, r6, r15)
			r15 = fma(r16, r6, r28)
			r28 = cos(r26)
			r16 = (r20 * D[6][1])
			r6 = sin(r26)
			r26 = sin(r23)
			r3 = (r20 * D[5][1])
			r13 = cos(r23)
			r23 = (r20 * D[4][1])
			r20 = cos(r27)
			r1 = sin(r27)
			r27 = fma(r24, D[6][2], r16)
			r16 = fma(r24, D[5][2], r3)
			r3 = fma(r24, D[4][2], r23)
			r24 = fma(r15, D[6][3], r27)
			K[30] = (r28 * r26)
			r27 = fma(r15, D[5][3], r16)
			r16 = (r26 * r20)
			r23 = (r13 * r1)
			r25 = (r13 * r20)
			r31 = (r26 * r1)
			K[29] = (r28 * r1)
			K[11] = (r28 * r20)
			r20 = (0.0 - r23)
			K[28] = fma(r6, r16, r20)
			r20 = (0.0 - r16)
			K[14] = fma(r6, r23, r20)
			K[27] = fma(r6, r25, r31)
			K[15] = fma(r6, r31, r25)
			K[18] = (0.0 - r6)
			r6 = fma(r15, D[4][3], r3)
			K[16] = (r28 * r13)
			r13 = fma(r2, 0, 4)
			r2 = r13
			if r22 then
				r13 = rsq(r12)
				r12 = r13
			else
				r12 = 0
			end
			r13 = r12
			if r19 then
				r28 = rsq(r10)
				r14 = r28
			end
			r28 = r14
			if r22 then
				r10 = (r12 * D[8][1])
				r3 = r10
			else
				r3 = 0
			end
			K[13] = r3
			if r22 then
				r3 = (r12 * D[9][1])
				r10 = r3
			else
				r10 = 0
			end
			K[10] = r10
			if r22 then
				r10 = (r12 * D[10][1])
				r13 = r10
			end
			K[8] = r13
			if (not r22) then
				K[8] = 0
			end
			if (not r22) then
				K[10] = 0
			end
			if (not r22) then
				K[13] = 0
			end
			if r7 then
				r22 = rsq(r11)
				r11 = r22
			else
				r11 = 0
			end
			if r19 then
				r22 = (r14 * D[9][2])
				r13 = r22
			else
				r13 = 0
			end
			K[22] = r13
			if (not r19) then
				K[22] = 0
			end
			if r19 then
				r13 = (r14 * D[10][2])
				r2 = r13
			end
			K[19] = r2
			if r19 then
				r2 = (r14 * D[8][2])
				r28 = r2
			end
			K[17] = r28
			if (not r19) then
				K[17] = 0
			end
			if (not r19) then
				K[19] = 0
			end
			if r7 then
				r19 = (r11 * D[10][3])
				r18 = r19
			end
			K[23] = r18
			if r7 then
				r18 = (r11 * D[9][3])
				r19 = r18
			else
				r19 = 1.4012984643248171e-45
			end
			K[12] = r19
			if r7 then
				r19 = (r11 * D[8][3])
				r11 = r19
			else
				r11 = 1.4012984643248171e-45
			end
			K[9] = r11
			if (not r7) then
				K[23] = 0
			end
			if (not r7) then
				K[12] = 0
			end
			if (not r7) then
				K[9] = 0
			end
			K[21] = (r24 + D[6][4])
			K[20] = (r27 + D[5][4])
			K[26] = (r6 + D[4][4])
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, (-1), r6)
			r6 = (K[7] * r5)
			r5 = (K[24] * r7)
			r7 = (K[25] * r8)
			r8 = (r6 * K[18])
			r9 = fma(r7, K[11], r8)
			r8 = (r6 * K[16])
			r10 = (r6 * K[30])
			r11 = (0.0 * r6)
			r6 = fma(r7, K[28], r10)
			r10 = fma(0.0, r7, r11)
			r11 = fma(r7, K[27], r8)
			r7 = fma(K[29], r5, r9)
			r9 = fma(K[14], r5, r11)
			r11 = fma(0.0, r5, r10)
			r10 = fma(K[15], r5, r6)
			r6 = (0.0 + r7)
			r7 = (r6 * K[8])
			r5 = (r6 * K[10])
			r8 = (r6 * K[13])
			r6 = (0.0 + r9)
			r9 = fma(r6, K[22], r5)
			r5 = fma(r6, K[17], r8)
			r8 = fma(r6, K[19], r7)
			r6 = (0.0 + r10)
			r10 = (r11 + 1.0)
			r11 = fma(r6, K[23], r8)
			r8 = fma(r6, K[12], r9)
			r9 = fma(r6, K[9], r5)
			r6 = fma(K[21], r10, r11)
			r11 = fma(K[20], r10, r8)
			r8 = fma(K[26], r10, r9)
			r10 = (r8 * W[9][1])
			r9 = (r8 * W[11][1])
			r5 = fma(r11, W[9][2], r10)
			r10 = (r8 * W[10][1])
			r7 = fma(r11, W[11][2], r9)
			r9 = fma(r11, W[10][2], r10)
			r10 = fma(r6, W[11][3], r7)
			r7 = fma(r6, W[9][3], r5)
			r5 = (r8 * W[8][1])
			r8 = fma(r11, W[8][2], r5)
			r11 = fma(r6, W[10][3], r9)
			r9 = fma(r6, W[8][3], r8)
			r6 = (r10 + W[11][4])
			r10 = (r11 + W[10][4])
			r11 = (r7 + W[9][4])
			r7 = (r9 + W[8][4])
			r3 = r7
			r4 = r11
			r1 = r10
			r2 = r6
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

