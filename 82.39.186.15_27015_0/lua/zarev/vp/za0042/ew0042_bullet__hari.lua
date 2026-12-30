-- oink.industries
-- lua source: lua/zarev/vp/za0042/ew0042_bullet__hari.lua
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
local tobit = H.tobit
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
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
			r3 = A.RandomAttr[1]
			r4 = A.RandomAttr[2]
			r5 = (D[9][1] * D[9][1])
			r6 = (D[10][1] * D[10][1])
			r7 = (D[8][1] * D[8][1])
			r8 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r6)
			r6 = fma(D[8][2], D[8][2], r7)
			r7 = (r3 + r2)
			r9 = (r3 + r4)
			r10 = (r4 + r2)
			r11 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = fma(r7, 0.5, (-0.5))
			r7 = A.ScaleAttr[1]
			r12 = A.ScaleAttr[2]
			r13 = A.ScaleAttr[3]
			r14 = fma(D[8][3], D[8][3], r6)
			r6 = (r4 * 2.0)
			r15 = floor(r6)
			r6 = (r2 > 0.5)
			r16 = (r2 * 2.0)
			r17 = floor(r16)
			r16 = mn(0.0, r3)
			r18 = (not r6)
			r6 = (true or r18)
			K[19] = (((r6 and tobit(-1) or 0)) ~= 0)
			r6 = (r3 * 2.0)
			r18 = floor(r6)
			r6 = fma(D[9][3], D[9][3], r8)
			r8 = sqrt(r6)
			r19 = (r15 < 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = (r12 * 1)
			r12 = (r13 * 1)
			r13 = (r16 + (-0.0))
			r16 = clamp(r13, 0.0, 1.0)
			r13 = (r15 > 0.0)
			r15 = (r13 and 1.0 or 0.0)
			r13 = fma(D[10][3], D[10][3], r5)
			K[22] = (r19 * D[3][3])
			K[24] = (r12 * D[3][4])
			r12 = (r16 + r7)
			r16 = (r17 < 0.0)
			r7 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r20)
			r20 = (r16 + r15)
			r16 = (r17 > 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = (r11 * 0)
			r11 = (r9 * 0)
			r9 = (r18 < 0.0)
			r15 = (r9 and 1.0 or 0.0)
			r9 = (r10 * 0)
			r10 = (r18 > 0.0)
			r18 = (r10 and 1.0 or 0.0)
			r10 = (0.0 - r7)
			r7 = (r10 + r17)
			r10 = sqrt(r14)
			r17 = r14
			r19 = r6
			r5 = r13
			r21 = fma(r16, 2.0, 0)
			r16 = fma(r11, 2.0, 0)
			r11 = fma(r9, 2.0, 0)
			r9 = (0.0 - r15)
			r15 = (r9 + r18)
			K[27] = (r10 > 0.0)
			K[28] = (r8 > 0.0)
			r8 = (r20 * 0)
			r20 = (r12 * 1)
			r12 = sqrt(r13)
			K[9] = (r20 * D[3][2])
			r20 = (r15 * 1)
			r15 = (r21 * r8)
			K[15] = (r12 > 0.0)
			r12 = (r7 * 1)
			r7 = A.InitRotateAttr[1]
			r10 = A.InitRotateAttr[2]
			r18 = A.InitRotateAttr[3]
			r9 = (r16 * r12)
			r22 = (r11 * r20)
			r23 = fma(r15, (-2.0), r21)
			r21 = (r1 + D[2][4])
			r15 = fma(r9, (-2.0), r16)
			r16 = fma(r22, (-2.0), r11)
			r11 = A.LocalVecAttr[1]
			r22 = A.LocalVecAttr[2]
			r9 = A.LocalVecAttr[3]
			r24 = (r21 * r21)
			r25 = (r12 * r10)
			r12 = (r8 * r7)
			r8 = (r24 * 0)
			r24 = (r20 * r18)
			r20 = fma(r12, (-2.0), r7)
			r7 = (r8 * 0.5)
			r12 = (r7 * (-1))
			r7 = fma(r24, (-2.0), r18)
			r24 = (r8 * 0.5)
			r18 = (r24 * 0)
			r24 = fma(r25, (-2.0), r10)
			r25 = (r8 * 0.5)
			r8 = (r25 * 0)
			r25 = (r2 + (-0.5))
			r2 = (r3 + (-0.5))
			r3 = (r4 + (-0.5))
			r10 = fma(r25, 0, r7)
			r25 = A.ScaleAttr[4]
			r7 = A.LocalPosAttr[1]
			r26 = A.LocalPosAttr[2]
			r27 = A.LocalPosAttr[3]
			r28 = fma(r2, 0, r20)
			r2 = fma(r3, 0, r24)
			r24 = fma(r21, r11, r8)
			r8 = fma(r16, r1, r10)
			r16 = fma(r23, r1, r28)
			r23 = fma(r21, r22, r12)
			r22 = fma(r21, r9, r18)
			r9 = fma(r15, r1, r2)
			r15 = fma(r24, r25, r7)
			if K[27] then
				r7 = rsq(r14)
				r17 = r7
			end
			if K[28] then
				r7 = rsq(r6)
				r19 = r7
			end
			r7 = fma(r23, r25, r26)
			r26 = r19
			if K[15] then
				r23 = rsq(r13)
				r5 = r23
			end
			r23 = fma(r22, r25, r27)
			r27 = cos(r9)
			r25 = sin(r9)
			r9 = sin(r16)
			r22 = fma(r4, 0, 0)
			r4 = cos(r8)
			r13 = cos(r16)
			r16 = (r15 * D[6][1])
			r6 = sin(r8)
			r8 = (r15 * D[4][1])
			r14 = (r15 * D[5][1])
			r15 = fma(r7, D[6][2], r16)
			r16 = fma(r7, D[4][2], r8)
			r8 = fma(r7, D[5][2], r14)
			r14 = (r27 * r9)
			K[14] = (r4 * r9)
			r7 = (r25 * r9)
			K[20] = (r4 * r25)
			K[17] = (r4 * r27)
			r9 = (r25 * r13)
			K[23] = (r4 * r13)
			r4 = (r27 * r13)
			r13 = fma(r23, D[6][3], r15)
			r15 = fma(r23, D[4][3], r16)
			r16 = fma(r23, D[5][3], r8)
			r23 = (0.0 - r9)
			K[25] = fma(r6, r14, r23)
			r23 = (0.0 - r14)
			K[32] = fma(r6, r9, r23)
			K[29] = (0.0 - r6)
			K[33] = fma(r6, r7, r4)
			K[7] = fma(r6, r4, r7)
			r6 = fma(r1, 0, r22)
			r22 = (0.0 - r6)
			K[35] = sin(r22)
			r22 = K[33]
			if K[27] then
				K[18] = (r17 * D[8][1])
			end
			if K[27] then
				r6 = (r17 * D[9][1])
				r22 = r6
			end
			K[11] = r22
			if K[27] then
				K[31] = (r17 * D[10][1])
			end
			if (not K[27]) then
				K[11] = 0
			end
			if K[28] then
				K[34] = (r19 * D[8][2])
			end
			if K[28] then
				K[10] = (r19 * D[9][2])
			end
			if K[28] then
				r17 = (r19 * D[10][2])
				r26 = r17
			end
			K[21] = r26
			if (not K[28]) then
				K[21] = 0
			end
			if K[15] then
				r26 = (r5 * D[8][3])
				r17 = r26
			else
				r17 = 1.4012984643248171e-45
			end
			K[16] = r17
			if K[15] then
				r17 = (r5 * D[9][3])
				r26 = r17
			else
				r26 = 0
			end
			K[13] = r26
			if K[15] then
				K[12] = (r5 * D[10][3])
			end
			if (not K[15]) then
				K[16] = 0
			end
			if (not K[15]) then
				K[13] = 0
			end
			K[30] = (r15 + D[4][4])
			K[26] = (r16 + D[5][4])
			K[8] = (r13 + D[6][4])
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
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = tv
			r9 = (K[24] * r7)
			r7 = (K[22] * r8)
			r8 = r5
			r10 = (K[9] * r6)
			if (not K[19]) then
				r6 = (0.0 - r5)
				r5 = (r6 + 1.0)
				r8 = r5
			end
			r5 = (r7 * K[29])
			r6 = (r7 * K[23])
			r11 = (r7 * K[14])
			r12 = (0.0 * r7)
			r7 = fma(r10, K[7], r6)
			r6 = fma(r10, K[17], r5)
			r5 = fma(0.0, r10, r12)
			r12 = fma(r10, K[25], r11)
			r10 = fma(K[20], r9, r6)
			r6 = fma(K[32], r9, r7)
			r7 = fma(1, r8, (-0.5))
			r8 = fma(0.0, r9, r5)
			r11 = fma(K[33], r9, r12)
			r9 = (r7 * K[35])
			r12 = r5
			r5 = r7
			r7 = r9
			r9 = r10
			if K[27] then
				r12 = K[18]
			end
			r13 = r12
			if (not K[27]) then
				r13 = 0
			end
			if K[27] then
				r5 = K[31]
			end
			r12 = r5
			if (not K[27]) then
				r12 = 0
			end
			r5 = (0.0 + r10)
			r10 = (r5 * r13)
			r13 = (r5 * K[11])
			r14 = (r5 * r12)
			r5 = r13
			if K[28] then
				r7 = K[34]
			end
			r12 = r7
			if (not K[28]) then
				r12 = 0
			end
			r7 = (0.0 + r6)
			if K[28] then
				r9 = K[10]
			end
			r6 = fma(r7, r12, r10)
			r12 = r9
			if (not K[28]) then
				r12 = 0
			end
			r9 = fma(r7, r12, r13)
			r13 = fma(r7, K[21], r14)
			if K[15] then
				r5 = K[12]
			end
			r7 = (0.0 + r11)
			r11 = r5
			if (not K[15]) then
				r11 = 0
			end
			r5 = fma(r7, K[16], r6)
			r6 = (r8 + 1.0)
			r8 = fma(r7, K[13], r9)
			r9 = fma(K[30], r6, r5)
			r5 = fma(r7, r11, r13)
			r7 = fma(K[26], r6, r8)
			r8 = (r9 * W[10][1])
			r13 = (r9 * W[9][1])
			r11 = (r9 * W[8][1])
			r14 = (r9 * W[11][1])
			r9 = fma(K[8], r6, r5)
			r6 = fma(r7, W[10][2], r8)
			r8 = fma(r7, W[9][2], r13)
			r13 = fma(r7, W[8][2], r11)
			r11 = fma(r7, W[11][2], r14)
			r14 = fma(r9, W[10][3], r6)
			r6 = fma(r9, W[9][3], r8)
			r8 = fma(r9, W[8][3], r13)
			r13 = fma(r9, W[11][3], r11)
			r9 = (r14 + W[10][4])
			r14 = (r6 + W[9][4])
			r6 = (r8 + W[8][4])
			r8 = (r13 + W[11][4])
			r4 = r6
			r3 = r14
			r1 = r9
			r2 = r8
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

