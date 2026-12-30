-- oink.industries
-- lua source: lua/zarev/vp/za0408/ew0408_end__dust00.lua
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
			r2 = A.RandomAttr[3]
			r3 = A.RandomAttr[2]
			r4 = A.RandomAttr[1]
			r5 = (D[10][1] * D[10][1])
			r6 = fma(D[10][2], D[10][2], r5)
			r5 = A.ScaleAttr[1]
			r7 = A.ScaleAttr[2]
			r8 = A.ScaleAttr[3]
			r9 = (D[9][1] * D[9][1])
			r10 = (D[8][1] * D[8][1])
			r11 = (r2 * 2.0)
			r12 = floor(r11)
			r11 = (r3 * 2.0)
			r13 = fma(D[9][2], D[9][2], r9)
			r9 = floor(r11)
			r11 = (r3 + r2)
			r14 = (r4 + r3)
			r15 = (r4 + r2)
			r16 = mn(0.0, r4)
			r17 = fma(r11, 0.5, (-0.5))
			r11 = (r4 * 2.0)
			r18 = floor(r11)
			r11 = fma(r14, 0.5, (-0.5))
			r14 = fma(r15, 0.5, (-0.5))
			r15 = fma(D[8][2], D[8][2], r10)
			r10 = (r12 < 0.0)
			r19 = (r10 and 1.0 or 0.0)
			r10 = (r12 > 0.0)
			r12 = (r10 and 1.0 or 0.0)
			r10 = (r16 + (-0.0))
			r16 = clamp(r10, 0.0, 1.0)
			r10 = fma(D[9][3], D[9][3], r13)
			r13 = (r9 < 0.0)
			r20 = (r13 and 1.0 or 0.0)
			r13 = (r16 + r5)
			r16 = (r9 > 0.0)
			r9 = (r16 and 1.0 or 0.0)
			r16 = fma(D[8][3], D[8][3], r15)
			r15 = (r14 * 0)
			r14 = (0.0 - r20)
			r20 = (r14 + r9)
			r9 = (0.0 - r19)
			r19 = (r9 + r12)
			r12 = (r1 * (-1/0))
			r9 = A.InitRotateAttr[1]
			r14 = A.InitRotateAttr[2]
			r5 = A.InitRotateAttr[3]
			r21 = (r18 < 0.0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = (r11 * 0)
			r11 = sqrt(r16)
			r23 = (r18 > 0.0)
			r18 = (r23 and 1.0 or 0.0)
			r23 = (r20 * 0)
			r20 = (r1 + D[2][4])
			r1 = r16
			r24 = r10
			r25 = sqrt(r10)
			r26 = (0.0 - r22)
			r22 = (r26 + r18)
			r18 = exp2(r12)
			r12 = (r17 * 0)
			r17 = (r19 * 0)
			r19 = (r22 * 0)
			r22 = A.ScaleAttr[4]
			r26 = fma(r21, 2.0, 0)
			r21 = fma(r12, 2.0, 0)
			r12 = (r25 > 0.0)
			r25 = (r11 > 0.0)
			r11 = fma(r15, 2.0, 0)
			r15 = (r26 * r23)
			r27 = fma(r18, (-1), 1)
			r18 = (r21 * r17)
			r28 = (r23 * r9)
			r23 = (r19 * r5)
			r29 = (r17 * r14)
			r17 = fma(r15, (-2.0), r26)
			r26 = fma(r18, (-2.0), r21)
			r18 = fma(r28, (-2.0), r9)
			r9 = A.LocalPosAttr[1]
			r28 = A.LocalPosAttr[2]
			r21 = A.LocalPosAttr[3]
			r15 = fma(r23, (-2.0), r5)
			r23 = A.LocalVecAttr[1]
			r5 = A.LocalVecAttr[2]
			r30 = A.LocalVecAttr[3]
			r31 = (r11 * r19)
			r19 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r4 = fma(r29, (-2.0), r14)
			r14 = (r3 + (-0.5))
			r3 = (r20 * r20)
			r29 = fma(r31, (-2.0), r11)
			r31 = fma(r19, 0, r15)
			r19 = fma(r2, 0, r18)
			r18 = fma(r14, 0, r4)
			r4 = (r3 * 0)
			r3 = (r7 * 1)
			r7 = fma(r29, r27, r31)
			r29 = (r8 * 1)
			r8 = fma(D[10][3], D[10][3], r6)
			r6 = fma(r17, r27, r19)
			r17 = fma(r26, r27, r18)
			r27 = r8
			r26 = (r4 * 0.5)
			r18 = (r26 * (-1))
			r26 = (r4 * 0.5)
			r19 = (r26 * 0)
			r26 = (r4 * 0.5)
			r4 = (r26 * 0)
			r26 = sin(r7)
			r31 = fma(r20, r23, r4)
			if r25 then
				r4 = rsq(r16)
				r1 = r4
			end
			r4 = cos(r6)
			r16 = (r13 * 1)
			r13 = sin(r6)
			K[27] = (r3 * D[3][3])
			r3 = cos(r7)
			K[7] = (r29 * D[3][4])
			r29 = cos(r17)
			r7 = fma(r20, r5, r18)
			r18 = sin(r17)
			r17 = fma(r20, r30, r19)
			r20 = sqrt(r8)
			r30 = fma(r31, r22, r9)
			r9 = r1
			r1 = r3
			r31 = r29
			if r12 then
				r19 = rsq(r10)
				r24 = r19
			end
			K[12] = (r16 * D[3][2])
			r16 = fma(r7, r22, r28)
			r7 = r24
			if (not r25) then
				r9 = 0
			end
			r28 = fma(r17, r22, r21)
			K[28] = (0.0 - r26)
			K[14] = (r3 * r4)
			r22 = (r4 * r29)
			r17 = (r13 * r18)
			K[16] = (r3 * r29)
			r21 = (r4 * r18)
			r4 = (r13 * r29)
			K[19] = (r3 * r18)
			K[8] = fma(r26, r22, r17)
			K[9] = (r3 * r13)
			K[10] = (r20 > 0.0)
			r20 = (0.0 - r4)
			K[11] = fma(r26, r21, r20)
			r20 = (0.0 - r21)
			K[13] = fma(r26, r4, r20)
			K[31] = r9
			if K[10] then
				r4 = rsq(r8)
				r27 = r4
			end
			r4 = r27
			if r25 then
				r8 = (r9 * D[8][1])
				r1 = r8
			end
			K[23] = r1
			if (not r25) then
				K[23] = 0
			end
			K[26] = fma(r26, r17, r22)
			r22 = K[23]
			if r12 then
				r17 = (r24 * D[8][2])
				r31 = r17
			end
			K[25] = r31
			if (not r12) then
				K[25] = 0
			end
			r31 = K[25]
			if r25 then
				r17 = (r9 * D[10][1])
				r22 = r17
			end
			K[15] = r22
			if r25 then
				r22 = (r9 * D[9][1])
				K[31] = r22
			end
			r22 = (r30 * D[6][1])
			r9 = (r30 * D[5][1])
			r17 = (r30 * D[4][1])
			r30 = r17
			if (not r25) then
				K[15] = 0
			end
			r25 = fma(r16, D[5][2], r9)
			r9 = fma(r16, D[4][2], r17)
			if r12 then
				r17 = (r24 * D[9][2])
				r31 = r17
			end
			K[30] = r31
			if K[10] then
				K[29] = (r27 * D[8][3])
			end
			if (not r12) then
				K[30] = 0
			end
			r31 = fma(r28, D[4][3], r9)
			if r12 then
				r9 = (r24 * D[10][2])
				r7 = r9
			end
			K[24] = r7
			if (not r12) then
				K[24] = 0
			end
			r12 = fma(r16, D[6][2], r22)
			if K[10] then
				r22 = (r27 * D[9][3])
				r30 = r22
			end
			K[22] = r30
			if (not K[10]) then
				K[22] = 0
			end
			r30 = fma(r28, D[5][3], r25)
			K[21] = (r31 + D[4][4])
			if K[10] then
				r31 = (r27 * D[10][3])
				r4 = r31
			end
			K[20] = r4
			if (not K[10]) then
				K[20] = 0
			end
			r4 = fma(r28, D[6][3], r12)
			K[18] = (r30 + D[5][4])
			K[17] = (r4 + D[6][4])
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
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[27] * r5)
			r5 = (K[7] * r7)
			r7 = (K[12] * r8)
			r8 = (r6 * K[28])
			r9 = (r6 * K[14])
			r10 = fma(r7, K[16], r8)
			r8 = fma(r7, K[8], r9)
			r9 = fma(K[19], r5, r10)
			r10 = (r6 * K[9])
			r11 = (0.0 * r6)
			r6 = fma(K[11], r5, r8)
			r8 = (0.0 + r9)
			r9 = fma(0.0, r7, r11)
			r11 = fma(r7, K[13], r10)
			r7 = (r8 * K[23])
			r10 = r7
			r12 = fma(0.0, r5, r9)
			r9 = fma(K[26], r5, r11)
			r5 = (0.0 + r6)
			r6 = (r8 * K[31])
			r11 = (0.0 + r9)
			r9 = fma(r5, K[25], r7)
			if K[10] then
				r10 = K[29]
			end
			r7 = r10
			if (not K[10]) then
				r7 = 0
			end
			r10 = (r8 * K[15])
			r8 = fma(r5, K[30], r6)
			r6 = fma(r11, r7, r9)
			r9 = (r12 + 1.0)
			r12 = fma(r5, K[24], r10)
			r5 = fma(r11, K[22], r8)
			r8 = fma(K[21], r9, r6)
			r6 = fma(r11, K[20], r12)
			r12 = fma(K[18], r9, r5)
			r5 = (r8 * W[10][1])
			r11 = (r8 * W[8][1])
			r10 = (r8 * W[9][1])
			r7 = (r8 * W[11][1])
			r8 = fma(K[17], r9, r6)
			r6 = fma(r12, W[10][2], r5)
			r5 = fma(r12, W[8][2], r11)
			r11 = fma(r12, W[9][2], r10)
			r10 = fma(r12, W[11][2], r7)
			r12 = fma(r8, W[10][3], r6)
			r6 = fma(r8, W[8][3], r5)
			r5 = fma(r8, W[9][3], r11)
			r11 = fma(r8, W[11][3], r10)
			r8 = (r12 + W[10][4])
			r12 = (r6 + W[8][4])
			r6 = (r5 + W[9][4])
			r5 = (r11 + W[11][4])
			r4 = r12
			r3 = r6
			r1 = r8
			r2 = r5
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

