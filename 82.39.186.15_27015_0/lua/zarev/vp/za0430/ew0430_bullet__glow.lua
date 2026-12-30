-- oink.industries
-- lua source: lua/zarev/vp/za0430/ew0430_bullet__glow.lua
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
			r5 = (D[10][1] * D[10][1])
			r6 = fma(D[10][2], D[10][2], r5)
			r5 = (r4 * 2.0)
			r7 = (r3 + r4)
			r8 = (r2 + r4)
			r9 = (r4 + (-0.5))
			r4 = (r3 * 2.0)
			r10 = (r3 + r2)
			r11 = floor(r4)
			r4 = (r3 + (-0.5))
			r3 = (1 * r2)
			r12 = (0 * r2)
			r13 = trunc(r3)
			r3 = toint(r13)
			r13 = mn(0.0, r2)
			r14 = trunc(r12)
			r12 = toint(r14)
			r14 = (r2 * 2.0)
			r15 = (r2 + (-0.5))
			r2 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r17 = A.LocalPosAttr[3]
			r18 = (D[8][1] * D[8][1])
			r19 = fma(r10, 0.5, (-0.5))
			r10 = fma(r7, 0.5, (-0.5))
			r7 = (D[9][1] * D[9][1])
			r20 = A.ScaleAttr[1]
			r21 = A.ScaleAttr[2]
			r22 = A.ScaleAttr[3]
			r23 = fma(r8, 0.5, (-0.5))
			r8 = fma(D[8][2], D[8][2], r18)
			r18 = fma(D[9][2], D[9][2], r7)
			r7 = fma(D[10][3], D[10][3], r6)
			r6 = (r2 * D[6][1])
			r24 = (r2 * D[5][1])
			r25 = (r2 * D[4][1])
			r2 = fma(r16, D[6][2], r6)
			r6 = fma(r16, D[5][2], r24)
			r24 = fma(r16, D[4][2], r25)
			r25 = floor(r5)
			r5 = (r21 * 1)
			r21 = (r22 * 1)
			r22 = (r13 + (-0.0))
			r13 = clamp(r22, 0.0, 1.0)
			r22 = fma(r17, D[6][3], r2)
			K[33] = (r5 * D[3][3])
			K[9] = (r21 * D[3][4])
			r21 = (r13 + r20)
			r20 = (r11 > 0.0)
			r13 = (r20 and 1.0 or 0.0)
			r20 = floor(r14)
			r14 = (r11 < 0.0)
			r11 = (r14 and 1.0 or 0.0)
			r14 = fma(r17, D[5][3], r6)
			r6 = (r25 < 0.0)
			r5 = (r6 and 1.0 or 0.0)
			r6 = fma(r17, D[4][3], r24)
			r24 = (r25 > 0.0)
			r25 = (r24 and 1.0 or 0.0)
			r24 = fma(D[9][3], D[9][3], r18)
			r18 = fma(D[8][3], D[8][3], r8)
			r8 = A.InitRotateAttr[1]
			r17 = A.InitRotateAttr[2]
			r2 = A.InitRotateAttr[3]
			r16 = sqrt(r24)
			r26 = (0.0 - r11)
			r11 = (r26 + r13)
			r26 = (r20 < 0.0)
			r13 = (r26 and 1.0 or 0.0)
			r26 = (0.0 - r5)
			r5 = (r26 + r25)
			r25 = (r20 > 0.0)
			r20 = (r25 and 1.0 or 0.0)
			r25 = (r11 * 0)
			r11 = (r19 * 0)
			r19 = (0.0 - r13)
			r13 = (r19 + r20)
			r20 = (r23 * 0)
			r23 = (r10 * 0)
			r10 = (r5 * 0)
			r5 = r24
			r19 = r18
			r26 = r7
			r27 = i2f(r12)
			r12 = i2f(r3)
			r3 = fma(r11, 2.0, 0)
			r11 = (r13 * 0)
			r13 = fma(r20, 2.0, 0)
			r20 = fma(r23, 2.0, 0)
			r23 = (r21 * 1)
			K[16] = (r6 + D[4][4])
			r6 = (r10 * r17)
			r21 = (r11 * r2)
			r28 = (r25 * r8)
			r29 = (r13 * r11)
			r11 = (r3 * r25)
			r25 = (r20 * r10)
			r10 = fma(r6, (-2.0), r17)
			r6 = sqrt(r7)
			r17 = fma(r21, (-2.0), r2)
			r2 = fma(r28, (-2.0), r8)
			r8 = fma(r29, (-2.0), r13)
			r29 = fma(r11, (-2.0), r3)
			r3 = fma(r25, (-2.0), r20)
			r20 = fma(r9, 6.2831840515136719, r17)
			r9 = fma(r4, 0, r10)
			r10 = fma(r15, 0, r2)
			K[30] = (r23 * D[3][2])
			K[24] = (r16 > 0.0)
			r16 = fma(r8, r1, r20)
			r8 = fma(r3, r1, r9)
			r3 = fma(r29, r1, r10)
			r1 = sqrt(r18)
			if K[24] then
				r29 = rsq(r24)
				r5 = r29
			end
			r29 = cos(r3)
			r24 = sin(r3)
			r3 = sin(r8)
			r10 = cos(r8)
			K[18] = (r14 + D[5][4])
			r14 = cos(r16)
			K[21] = (r1 > 0.0)
			r1 = sin(r16)
			K[29] = (r6 > 0.0)
			r6 = (r29 * r3)
			if K[21] then
				r16 = rsq(r18)
				r19 = r16
			end
			r16 = (r24 * r10)
			r18 = r19
			if K[29] then
				r8 = rsq(r7)
				r26 = r8
			end
			K[27] = (r14 * r29)
			r8 = (r29 * r10)
			r29 = (r24 * r3)
			K[20] = (r14 * r24)
			K[22] = (r14 * r3)
			K[11] = (r14 * r10)
			r10 = (0.0 - r6)
			K[13] = fma(r1, r16, r10)
			r10 = (0.0 - r16)
			K[32] = fma(r1, r6, r10)
			K[7] = (0.0 - r1)
			K[10] = fma(r1, r8, r29)
			K[28] = fma(r1, r29, r8)
			if K[21] then
				K[31] = (r19 * D[8][1])
			end
			if K[21] then
				r29 = (r19 * D[9][1])
				r27 = r29
			end
			K[14] = r27
			if K[21] then
				r27 = (r19 * D[10][1])
				r18 = r27
			end
			K[12] = r18
			if (not K[21]) then
				K[12] = 0
			end
			if (not K[21]) then
				K[14] = 0
			end
			if K[24] then
				K[23] = (r5 * D[8][2])
			end
			if K[24] then
				K[8] = (r5 * D[9][2])
			end
			if K[24] then
				r18 = (r5 * D[10][2])
				r12 = r18
			end
			K[17] = r12
			if (not K[24]) then
				K[17] = 0
			end
			if K[29] then
				K[26] = (r26 * D[8][3])
			end
			if K[29] then
				K[25] = (r26 * D[10][3])
			end
			if K[29] then
				K[15] = (r26 * D[9][3])
			end
			K[19] = (r22 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16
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
			r6 = (K[33] * r5)
			r5 = (K[9] * r7)
			r7 = ny
			r9 = (K[30] * r8)
			r8 = (0.0 * r6)
			r10 = nx
			r11 = fma(0.0, r9, r8)
			r8 = (r6 * K[7])
			r12 = (r6 * K[27])
			r13 = (K[27] * r7)
			r7 = (r6 * K[20])
			r6 = fma(r9, K[11], r8)
			r14 = fma(r9, K[10], r12)
			r12 = fma(K[10], r10, r13)
			r13 = fma(r9, K[13], r7)
			r7 = fma(K[22], r5, r6)
			r6 = fma(K[32], r5, r14)
			r14 = r12
			r12 = r8
			r8 = r13
			r9 = r6
			if K[21] then
				r14 = K[31]
			end
			r10 = r14
			if (not K[21]) then
				r10 = 0
			end
			r14 = (0.0 + r7)
			r7 = fma(0.0, r5, r11)
			r11 = fma(K[28], r5, r13)
			r5 = r14
			if K[24] then
				r12 = K[23]
			end
			r13 = r12
			if K[24] then
				r8 = K[8]
			end
			r12 = r8
			if (not K[24]) then
				r13 = 0
			end
			r8 = (0.0 + r6)
			r6 = (r14 * r10)
			r10 = (r14 * K[12])
			r15 = r13
			r16 = (r14 * K[14])
			if (not K[24]) then
				r12 = 0
			end
			r14 = fma(r8, r13, r6)
			if K[29] then
				r9 = K[26]
			end
			r6 = r9
			if (not K[29]) then
				r6 = 0
			end
			r9 = (0.0 + r11)
			if K[29] then
				r15 = K[25]
			end
			r11 = fma(r8, K[17], r10)
			r10 = r15
			if (not K[29]) then
				r10 = 0
			end
			if K[29] then
				r5 = K[15]
			end
			r15 = fma(r8, r12, r16)
			r16 = r5
			if (not K[29]) then
				r16 = 0
			end
			r5 = fma(r9, r6, r14)
			r14 = fma(r9, r10, r11)
			r11 = fma(r9, r16, r15)
			r9 = (r7 + 1.0)
			r7 = fma(K[16], r9, r5)
			r5 = fma(K[19], r9, r14)
			r14 = fma(K[18], r9, r11)
			r9 = (r7 * W[9][1])
			r11 = (r7 * W[8][1])
			r15 = fma(r14, W[9][2], r9)
			r9 = (r7 * W[10][1])
			r16 = fma(r14, W[8][2], r11)
			r11 = fma(r5, W[9][3], r15)
			r15 = (r7 * W[11][1])
			r7 = fma(r14, W[10][2], r9)
			r9 = fma(r14, W[11][2], r15)
			r14 = fma(r5, W[8][3], r16)
			r16 = (r11 + W[9][4])
			r11 = fma(r5, W[10][3], r7)
			r7 = (r14 + W[8][4])
			r14 = fma(r5, W[11][3], r9)
			r9 = (r11 + W[10][4])
			r11 = (r14 + W[11][4])
			r3 = r7
			r2 = r16
			r1 = r9
			r4 = r11
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

