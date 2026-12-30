-- oink.industries
-- lua source: lua/zarev/vp/za0250/ew0250_whirlpool__soto_usu.lua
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
			r2 = A.RandomAttr[1]
			r3 = A.RandomAttr[2]
			r4 = A.RandomAttr[3]
			r5 = (D[9][1] * D[9][1])
			r6 = A.ScaleAttr[4]
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = (D[10][1] * D[10][1])
			r8 = (D[8][1] * D[8][1])
			r9 = fma(D[10][2], D[10][2], r5)
			r5 = (r2 + r3)
			r10 = fma(D[8][2], D[8][2], r8)
			r8 = (r3 * 0)
			r11 = (r3 + r4)
			r12 = (r2 + r4)
			r13 = fma(r5, 0.5, (-0.5))
			r5 = fma(r11, 0.5, (-0.5))
			r11 = fma(r12, 0.5, (-0.5))
			r12 = fma(r8, (-2.0), 0)
			r8 = A.ScaleAttr[1]
			r14 = A.ScaleAttr[2]
			r15 = A.ScaleAttr[3]
			r16 = (r2 * 2.0)
			r17 = floor(r16)
			r16 = fma(D[9][3], D[9][3], r7)
			r7 = (r3 * 2.0)
			r18 = fma(D[8][3], D[8][3], r10)
			r10 = floor(r7)
			r7 = (r4 * 2.0)
			r19 = floor(r7)
			r7 = (r13 * 0)
			r13 = (r5 * 0)
			r5 = (r14 * 1)
			r14 = mn(0.0, r2)
			r20 = (r15 * 1)
			r15 = fma(D[10][3], D[10][3], r9)
			r9 = (r10 > 0.0)
			r21 = (r9 and 1.0 or 0.0)
			r9 = (r11 * 0)
			r11 = (r14 + (-0.0))
			r14 = clamp(r11, 0.0, 1.0)
			K[11] = (r20 * D[3][4])
			r20 = (r10 < 0.0)
			r10 = (r20 and 1.0 or 0.0)
			r20 = (r14 + r8)
			r8 = (r19 < 0.0)
			r14 = (r8 and 1.0 or 0.0)
			K[12] = (r5 * D[3][3])
			r5 = (r19 > 0.0)
			r19 = (r5 and 1.0 or 0.0)
			r5 = r16
			r8 = r15
			r11 = r12
			r12 = (0.0 - r10)
			r10 = (r12 + r21)
			r12 = (0.0 - r14)
			r14 = (r12 + r19)
			r12 = (r17 < 0.0)
			r19 = (r12 and 1.0 or 0.0)
			r12 = (r17 > 0.0)
			r17 = (r12 and 1.0 or 0.0)
			r12 = fma(r7, 2.0, 0)
			r7 = (0.0 - r19)
			r19 = (r7 + r17)
			r17 = sqrt(r16)
			r16 = fma(r13, 2.0, 0.01745329238474369)
			r13 = fma(r9, 2.0, 0)
			r9 = sqrt(r18)
			r7 = sqrt(r15)
			K[24] = (r9 > 0.0)
			r9 = (r10 * 0)
			r10 = (r17 > 0.0)
			r17 = (r20 * 1)
			r20 = A.InitRotateAttr[1]
			r15 = A.InitRotateAttr[2]
			r21 = A.InitRotateAttr[3]
			r22 = (r14 * 0)
			r14 = (r19 * 0)
			r19 = (r12 * r9)
			r23 = (r1 + D[2][4])
			K[13] = (r17 * D[3][2])
			r17 = (r7 > 0.0)
			r7 = (r16 * r22)
			r24 = fma(r19, (-2.0), r12)
			r12 = (r23 * r23)
			r19 = (r9 * r20)
			r9 = fma(r7, (-2.0), r16)
			r16 = (r13 * r14)
			r7 = fma(r19, (-2.0), r20)
			r20 = (r12 * 0)
			r12 = fma(r16, (-2.0), r13)
			r16 = A.LocalVecAttr[1]
			r13 = A.LocalVecAttr[2]
			r19 = A.LocalVecAttr[3]
			r25 = (r14 * r21)
			r14 = (r22 * r15)
			r22 = fma(r25, (-2.0), r21)
			r25 = (r20 * 0.5)
			r21 = (r25 * (-1))
			r25 = (r20 * 0.5)
			r26 = (r25 * 0)
			r25 = fma(r14, (-2.0), r15)
			r15 = (r20 * 0.5)
			r20 = (r15 * 0)
			r15 = (r3 + (-0.5))
			r14 = A.LocalPosAttr[1]
			r27 = A.LocalPosAttr[2]
			r28 = A.LocalPosAttr[3]
			r29 = (r4 + (-0.5))
			r4 = fma(r15, 0, r25)
			r15 = (r2 + (-0.5))
			r25 = fma(r23, r16, r20)
			r20 = fma(r29, 0, r22)
			r22 = fma(r15, 0, r7)
			r7 = fma(r23, r13, r21)
			r13 = fma(r23, r19, r26)
			r23 = fma(r9, r1, r4)
			r9 = fma(r12, r1, r20)
			r20 = fma(r24, r1, r22)
			r22 = fma(r25, r6, r14)
			r25 = fma(r7, r6, r27)
			r7 = fma(r13, r6, r28)
			r13 = fma(r3, 0, 2)
			r28 = r13
			r13 = (r22 * D[5][1])
			r6 = cos(r9)
			r27 = (r22 * D[6][1])
			r14 = cos(r20)
			r24 = (r22 * D[4][1])
			r22 = sin(r20)
			r20 = sin(r23)
			r1 = cos(r23)
			r23 = sin(r9)
			r9 = fma(r25, D[6][2], r27)
			r27 = fma(r25, D[5][2], r13)
			r13 = fma(r25, D[4][2], r24)
			if (not r10) then
				r5 = 0
			end
			K[17] = (r6 * r14)
			K[20] = r5
			if (not r17) then
				r8 = 0
			end
			r24 = (r14 * r20)
			r25 = (r14 * r1)
			r14 = (r22 * r1)
			r12 = (r22 * r20)
			K[26] = (r6 * r1)
			K[25] = (r6 * r22)
			K[29] = (r6 * r20)
			r6 = (0.0 - r24)
			K[7] = fma(r23, r14, r6)
			K[8] = fma(r23, r25, r12)
			r6 = (0.0 - r14)
			K[9] = fma(r23, r24, r6)
			K[31] = fma(r23, r12, r25)
			K[10] = (0.0 - r23)
			r23 = fma(r7, D[6][3], r9)
			r9 = fma(r7, D[5][3], r27)
			r27 = fma(r7, D[4][3], r13)
			r13 = fma(r3, 0, 4)
			r3 = (r2 * 7)
			r2 = r3
			r3 = r13
			K[16] = r8
			if K[24] then
				r13 = rsq(r18)
				r2 = r13
			end
			if K[24] then
				r13 = (r2 * D[10][1])
				r18 = r13
			else
				r18 = 0
			end
			K[27] = r18
			if K[24] then
				K[28] = (r2 * D[9][1])
			end
			if K[24] then
				r18 = (r2 * D[8][1])
				r11 = r18
			end
			K[30] = r11
			if (not K[24]) then
				K[27] = 0
			end
			if (not K[24]) then
				K[30] = 0
			end
			r11 = K[30]
			if r10 then
				r18 = rsq(r5)
				r5 = r18
			else
				r5 = 0
			end
			if (not r10) then
				r28 = 0
			end
			K[18] = r28
			if (not r10) then
				r11 = 0
			end
			K[23] = r11
			if r17 then
				r11 = rsq(r8)
				r3 = r11
			end
			if r10 then
				r11 = (r5 * D[10][2])
				K[20] = r11
			end
			if r10 then
				r11 = (r5 * D[9][2])
				K[23] = r11
			end
			r11 = K[23]
			if r10 then
				r10 = (r5 * D[8][2])
				K[18] = r10
			end
			r10 = K[18]
			if r17 then
				r5 = (r3 * D[10][3])
				r11 = r5
			end
			K[22] = r11
			if r17 then
				r11 = (r3 * D[9][3])
				K[16] = r11
			end
			if r17 then
				r11 = (r3 * D[8][3])
				r10 = r11
			end
			K[21] = r10
			if (not r17) then
				K[22] = 0
			end
			if (not r17) then
				K[21] = 0
			end
			K[19] = (r23 + D[6][4])
			K[15] = (r9 + D[5][4])
			K[14] = (r27 + D[4][4])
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
			r5 = fma(0.5, 0, r6)
			r6 = (K[11] * r7)
			r7 = (K[12] * r5)
			r5 = (K[13] * r8)
			r8 = (r7 * K[10])
			r9 = (r7 * K[17])
			r10 = (r7 * K[25])
			r11 = (0.0 * r7)
			r7 = fma(r5, K[7], r10)
			r10 = fma(0.0, r5, r11)
			r11 = fma(r5, K[26], r8)
			r8 = fma(r5, K[8], r9)
			r5 = r8
			r9 = fma(K[9], r6, r8)
			r8 = fma(K[29], r6, r11)
			if K[24] then
				r5 = K[28]
			end
			r11 = r5
			if (not K[24]) then
				r11 = 0
			end
			r5 = fma(K[31], r6, r7)
			r7 = (0.0 + r8)
			r8 = fma(0.0, r6, r10)
			r10 = (r7 * K[27])
			r6 = (r7 * r11)
			r11 = (r7 * K[30])
			r7 = (0.0 + r9)
			r9 = fma(r7, K[23], r6)
			r6 = fma(r7, K[20], r10)
			r10 = fma(r7, K[18], r11)
			r7 = (0.0 + r5)
			r5 = (r8 + 1.0)
			r8 = fma(r7, K[22], r6)
			r6 = fma(r7, K[16], r9)
			r9 = fma(r7, K[21], r10)
			r7 = fma(K[19], r5, r8)
			r8 = fma(K[15], r5, r6)
			r6 = fma(K[14], r5, r9)
			r9 = (r6 * W[11][1])
			r5 = (r6 * W[10][1])
			r10 = (r6 * W[9][1])
			r11 = (r6 * W[8][1])
			r6 = fma(r8, W[11][2], r9)
			r9 = fma(r8, W[10][2], r5)
			r5 = fma(r8, W[9][2], r10)
			r10 = fma(r8, W[8][2], r11)
			r8 = fma(r7, W[10][3], r9)
			r9 = fma(r7, W[9][3], r5)
			r5 = fma(r7, W[11][3], r6)
			r6 = fma(r7, W[8][3], r10)
			r10 = (r5 + W[11][4])
			r5 = (r8 + W[10][4])
			r8 = (r9 + W[9][4])
			r9 = (r6 + W[8][4])
			r3 = r9
			r4 = r8
			r1 = r5
			r2 = r10
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

