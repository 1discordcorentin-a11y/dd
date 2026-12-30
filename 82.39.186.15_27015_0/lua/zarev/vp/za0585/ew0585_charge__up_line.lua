-- oink.industries
-- lua source: lua/zarev/vp/za0585/ew0585_charge__up_line.lua
local H = ...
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33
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
			r5 = A.ScaleAttr[1]
			r6 = A.ScaleAttr[2]
			r7 = A.ScaleAttr[3]
			r8 = (D[9][1] * D[9][1])
			r9 = fma(D[9][2], D[9][2], r8)
			r8 = mn(0.0, r2)
			r10 = (r2 + r3)
			r11 = fma(D[9][3], D[9][3], r9)
			r9 = (r8 + (-0.0))
			r8 = clamp(r9, 0.0, 1.0)
			r9 = (r3 + r4)
			r12 = (r2 + r4)
			r13 = fma(r10, 0.5, (-0.5))
			r10 = (r4 * 2.0)
			r14 = floor(r10)
			r10 = fma(r9, 0.5, (-0.5))
			r9 = (r8 + r5)
			r8 = fma(r12, 0.5, (-0.5))
			r12 = (r7 * 1.2799999713897705)
			r7 = (r3 * 2.0)
			r5 = floor(r7)
			r7 = (r4 + (-0.5))
			r4 = (D[8][1] * D[8][1])
			r15 = (r6 * 1.2799999713897705)
			r6 = fma(D[8][2], D[8][2], r4)
			K[21] = (r15 * D[3][3])
			r15 = (r2 * 2.0)
			r4 = floor(r15)
			r15 = (D[10][1] * D[10][1])
			r16 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r16)
			r17 = (r5 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = fma(D[10][2], D[10][2], r15)
			r15 = (r5 > 0.0)
			r5 = (r15 and 1.0 or 0.0)
			r15 = (r14 < 0.0)
			r19 = (r15 and 1.0 or 0.0)
			r15 = fma(D[10][3], D[10][3], r17)
			r17 = (r4 < 0.0)
			r20 = (r17 and 1.0 or 0.0)
			r17 = (0.0 - r18)
			r18 = (r17 + r5)
			r17 = (r4 > 0.0)
			r4 = (r17 and 1.0 or 0.0)
			r17 = (r13 * 0)
			r13 = sqrt(r15)
			K[19] = (r6 > 0.0)
			r6 = A.InitRotateAttr[1]
			r5 = A.InitRotateAttr[2]
			r21 = A.InitRotateAttr[3]
			r22 = (r1 * (-0.029146317580716615))
			r23 = (r14 > 0.0)
			r14 = (r23 and 1.0 or 0.0)
			r23 = r16
			r24 = r11
			r25 = r15
			r26 = sqrt(r11)
			r27 = (r18 * 0)
			r18 = (r8 * 0)
			r8 = (0.0 - r20)
			r20 = (r8 + r4)
			r4 = (0.0 - r19)
			r19 = (r4 + r14)
			r4 = exp2(r22)
			r22 = (r10 * 0.01745329238474369)
			r10 = fma(r17, 2.0, 0)
			r17 = (r20 * 0)
			r20 = fma(r22, 2.0, 0)
			r22 = (r10 * r27)
			r14 = (r19 * 1)
			r19 = fma(r18, 2.0, 0)
			r18 = A.ScaleAttr[4]
			r8 = (r13 > 0.0)
			r13 = A.LocalPosAttr[1]
			r28 = A.LocalPosAttr[2]
			r29 = A.LocalPosAttr[3]
			r30 = fma(r4, (-50.000047683761295), 50.000047683761295)
			r4 = (r17 * r21)
			r31 = (r1 + D[2][4])
			K[27] = (r26 > 0.0)
			r26 = A.LocalVecAttr[1]
			r1 = A.LocalVecAttr[2]
			r32 = A.LocalVecAttr[3]
			r33 = fma(r22, (-2.0), r10)
			r22 = (r19 * r17)
			r17 = (r27 * r6)
			r27 = fma(r4, (-2.0), r21)
			r4 = (r20 * r14)
			r21 = (r31 * r31)
			r10 = (r14 * r5)
			r14 = fma(r17, (-2.0), r6)
			r6 = fma(r4, (-2.0), r20)
			r4 = fma(r22, (-2.0), r19)
			r22 = (r21 * 0)
			r21 = fma(r10, (-2.0), r5)
			r10 = fma(r7, 0, r27)
			r7 = (r2 + (-0.5))
			r2 = (r3 + (-0.5))
			r3 = (r22 * 0.5)
			r27 = (r3 * 1)
			r3 = (r22 * 0.5)
			r5 = (r3 * 0)
			r3 = (r22 * 0.5)
			r22 = (r3 * 0)
			r3 = fma(r2, 6.2831854820251465, r21)
			if K[19] then
				r21 = rsq(r16)
				r23 = r21
			end
			r21 = fma(r7, 0, r14)
			r7 = r23
			if K[27] then
				r23 = rsq(r11)
				r24 = r23
			end
			r23 = fma(r4, r30, r10)
			r4 = r24
			if r8 then
				r24 = rsq(r15)
				r25 = r24
			end
			r24 = (r9 * 1.2799999713897705)
			r9 = fma(r31, r26, r22)
			r26 = fma(r31, r1, r27)
			r1 = fma(r6, r30, r3)
			r6 = fma(r33, r30, r21)
			r21 = fma(r31, r32, r5)
			K[17] = (r24 * D[3][2])
			r24 = cos(r23)
			r5 = sin(r23)
			r23 = fma(r9, r18, r13)
			r9 = cos(r1)
			r13 = sin(r1)
			r1 = fma(r26, r18, r28)
			r26 = cos(r6)
			r28 = sin(r6)
			r6 = fma(r21, r18, r29)
			r18 = (r23 * D[5][1])
			r29 = (r23 * D[6][1])
			r21 = (r23 * D[4][1])
			K[29] = (r12 * D[3][4])
			r12 = r5
			r23 = r25
			if (not K[19]) then
				r7 = 0
			end
			K[26] = r7
			if (not K[27]) then
				r4 = 0
			end
			r31 = fma(r1, D[5][2], r18)
			K[20] = (r24 * r9)
			K[30] = (0.0 - r5)
			r18 = fma(r1, D[6][2], r29)
			r29 = fma(r1, D[4][2], r21)
			r21 = (r26 * r9)
			K[12] = (r24 * r26)
			r1 = (r28 * r13)
			r32 = (r28 * r9)
			K[31] = (r24 * r28)
			r28 = (r26 * r13)
			K[7] = (r24 * r13)
			K[8] = fma(r5, r21, r1)
			r24 = (0.0 - r28)
			K[23] = fma(r5, r32, r24)
			r24 = (0.0 - r32)
			K[25] = fma(r5, r28, r24)
			K[13] = fma(r5, r1, r21)
			r1 = r28
			K[11] = r4
			if K[19] then
				r28 = (r7 * D[8][1])
				r12 = r28
			end
			K[9] = r12
			if (not K[19]) then
				K[9] = 0
			end
			r12 = K[9]
			if K[19] then
				K[28] = (r7 * D[9][1])
			end
			if K[27] then
				r28 = (r4 * D[8][2])
				r1 = r28
			end
			K[22] = r1
			if (not K[27]) then
				K[22] = 0
			end
			r1 = K[22]
			if K[27] then
				K[32] = (r4 * D[9][2])
			end
			if r8 then
				r28 = (r25 * D[8][3])
				r12 = r28
			end
			K[10] = r12
			if (not r8) then
				K[10] = 0
			end
			r12 = fma(r6, D[4][3], r29)
			if K[19] then
				r29 = (r7 * D[10][1])
				K[26] = r29
			end
			if r8 then
				r29 = (r25 * D[9][3])
				r1 = r29
			end
			K[24] = r1
			if (not r8) then
				K[24] = 0
			end
			r1 = fma(r6, D[5][3], r31)
			if K[27] then
				r31 = (r4 * D[10][2])
				K[11] = r31
			end
			K[18] = (r12 + D[4][4])
			K[16] = (r1 + D[5][4])
			r1 = fma(r6, D[6][3], r18)
			if r8 then
				r18 = (r25 * D[10][3])
				r23 = r18
			end
			K[14] = r23
			if (not r8) then
				K[14] = 0
			end
			K[15] = (r1 + D[6][4])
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
			r4 = 1
			r3 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[21] * r8)
			r8 = (K[17] * r6)
			r6 = r8
			r9 = (r5 * K[30])
			r10 = fma(r8, K[20], r9)
			r9 = (K[29] * r7)
			r7 = (r5 * K[12])
			r11 = (r5 * K[31])
			r12 = fma(K[7], r9, r10)
			r10 = (0.0 * r5)
			r5 = fma(r8, K[8], r7)
			r7 = fma(r8, K[23], r11)
			r11 = r10
			r13 = (0.0 + r12)
			r12 = fma(K[25], r9, r5)
			r5 = fma(0.0, r8, r10)
			if K[19] then
				r6 = K[28]
			end
			r10 = r6
			if (not K[19]) then
				r10 = 0
			end
			r6 = (0.0 + r12)
			r12 = (r13 * K[9])
			r8 = fma(K[13], r9, r7)
			if K[27] then
				r11 = K[32]
			end
			r7 = r11
			if (not K[27]) then
				r7 = 0
			end
			r11 = (r13 * r10)
			r10 = fma(r6, K[22], r12)
			r12 = (0.0 + r8)
			r8 = fma(0.0, r9, r5)
			r5 = fma(r6, r7, r11)
			r7 = fma(r12, K[10], r10)
			r10 = (r8 + 1.0)
			r8 = (r13 * K[26])
			r13 = fma(r12, K[24], r5)
			r5 = fma(r6, K[11], r8)
			r6 = fma(K[18], r10, r7)
			r7 = fma(K[16], r10, r13)
			r13 = fma(r12, K[14], r5)
			r12 = (r6 * W[11][1])
			r5 = (r6 * W[9][1])
			r8 = (r6 * W[8][1])
			r11 = (r6 * W[10][1])
			r6 = fma(K[15], r10, r13)
			r13 = fma(r7, W[11][2], r12)
			r12 = fma(r7, W[9][2], r5)
			r5 = fma(r7, W[8][2], r8)
			r8 = fma(r7, W[10][2], r11)
			r7 = fma(r6, W[11][3], r13)
			r13 = fma(r6, W[9][3], r12)
			r12 = fma(r6, W[8][3], r5)
			r5 = fma(r6, W[10][3], r8)
			r6 = (r7 + W[11][4])
			r7 = (r13 + W[9][4])
			r13 = (r12 + W[8][4])
			r12 = (r5 + W[10][4])
			r3 = r13
			r2 = r7
			r1 = r12
			r4 = r6
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

