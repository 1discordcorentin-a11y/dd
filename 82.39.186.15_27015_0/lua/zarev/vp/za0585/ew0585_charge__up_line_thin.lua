-- oink.industries
-- lua source: lua/zarev/vp/za0585/ew0585_charge__up_line_thin.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27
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
			r6 = (D[10][1] * D[10][1])
			r7 = A.ScaleAttr[4]
			r8 = fma(D[9][2], D[9][2], r4)
			r4 = (D[8][1] * D[8][1])
			r9 = fma(D[10][2], D[10][2], r6)
			r6 = fma(D[8][2], D[8][2], r4)
			r4 = (r3 + r2)
			r10 = (r2 + r5)
			r11 = (r3 + r5)
			r12 = fma(r4, 0.5, (-0.5))
			r4 = fma(r10, 0.5, (-0.5))
			r10 = fma(r11, 0.5, (-0.5))
			r11 = (r3 * 2.0)
			r13 = A.ScaleAttr[1]
			r14 = A.ScaleAttr[2]
			r15 = A.ScaleAttr[3]
			r16 = (r12 * 0)
			r12 = fma(D[9][3], D[9][3], r8)
			r8 = fma(D[8][3], D[8][3], r6)
			r6 = (r5 * 2.0)
			r17 = (r4 * 0.01745329238474369)
			r4 = (r10 * 0)
			r10 = (r2 * 2.0)
			r18 = mn(0.0, r3)
			r19 = floor(r10)
			r10 = fma(r16, 2.0, 0)
			r16 = (r15 * 1.2799999713897705)
			r15 = floor(r6)
			r6 = (r14 * 1.2799999713897705)
			r14 = (r18 + (-0.0))
			r18 = clamp(r14, 0.0, 1.0)
			r14 = (r19 < 0.0)
			r20 = (r14 and 1.0 or 0.0)
			r14 = (r18 + r13)
			r13 = (r19 > 0.0)
			r19 = (r13 and 1.0 or 0.0)
			K[21] = (r6 * D[3][3])
			r6 = floor(r11)
			r11 = r12
			r13 = fma(D[10][3], D[10][3], r9)
			r9 = (r15 < 0.0)
			r18 = (r9 and 1.0 or 0.0)
			r9 = (r15 > 0.0)
			r15 = (r9 and 1.0 or 0.0)
			r9 = (0.0 - r20)
			r20 = (r9 + r19)
			r19 = (r1 * (-0.029146317580716615))
			K[9] = (r16 * D[3][4])
			r16 = sqrt(r13)
			r9 = sqrt(r8)
			r21 = (0.0 - r18)
			r18 = (r21 + r15)
			r21 = (r6 < 0.0)
			r15 = (r21 and 1.0 or 0.0)
			r21 = exp2(r19)
			r19 = (r6 > 0.0)
			r6 = (r19 and 1.0 or 0.0)
			r19 = (0.0 - r15)
			r15 = (r19 + r6)
			r6 = sqrt(r12)
			r19 = fma(r17, 2.0, 0)
			r17 = fma(r21, (-50.000047683761295), 50.000047683761295)
			r21 = fma(r4, 2.0, 0)
			K[15] = (r9 > 0.0)
			K[26] = (r6 > 0.0)
			r6 = (r14 * 1.2799999713897705)
			r14 = A.InitRotateAttr[1]
			r9 = A.InitRotateAttr[2]
			r4 = A.InitRotateAttr[3]
			r22 = (r16 > 0.0)
			r16 = (r20 * 0)
			r20 = (r18 * 1)
			K[11] = (r6 * D[3][2])
			r6 = (r15 * 0)
			r15 = (r1 + D[2][4])
			r1 = (r10 * r16)
			r18 = (r19 * r20)
			r23 = (r15 * r15)
			r24 = (r21 * r6)
			r25 = fma(r18, (-2.0), r19)
			r19 = fma(r1, (-2.0), r10)
			r1 = fma(r24, (-2.0), r21)
			r24 = (r23 * 0)
			r23 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r10 = A.LocalVecAttr[3]
			r18 = (r16 * r14)
			r16 = (r20 * r9)
			r20 = (r24 * 0.5)
			r26 = (r20 * 0)
			r20 = fma(r18, (-2.0), r14)
			r14 = (r6 * r4)
			r6 = (r24 * 0.5)
			r18 = (r6 * 1)
			r6 = fma(r16, (-2.0), r9)
			r9 = fma(r14, (-2.0), r4)
			r4 = (r24 * 0.5)
			r24 = (r4 * 0)
			r4 = (r2 + (-0.5))
			r2 = A.LocalPosAttr[1]
			r14 = A.LocalPosAttr[2]
			r16 = A.LocalPosAttr[3]
			r27 = (r3 + (-0.5))
			r3 = fma(r15, r23, r24)
			r24 = (r5 + (-0.5))
			r23 = fma(r4, 6.2831854820251465, r6)
			r4 = fma(r27, 0, r20)
			r20 = fma(r15, r21, r18)
			r18 = fma(r15, r10, r26)
			r10 = fma(r24, 0, r9)
			r9 = fma(r19, r17, r4)
			r4 = fma(r1, r17, r10)
			r10 = fma(r3, r7, r2)
			r2 = fma(r20, r7, r14)
			r20 = fma(r25, r17, r23)
			r17 = fma(r18, r7, r16)
			r7 = (r10 * D[6][1])
			r18 = cos(r4)
			r16 = (r10 * D[5][1])
			r23 = sin(r4)
			r4 = cos(r9)
			r25 = (r10 * D[4][1])
			r10 = sin(r9)
			r9 = sin(r20)
			r14 = fma(r2, D[6][2], r7)
			r7 = cos(r20)
			r20 = fma(r2, D[5][2], r16)
			r16 = fma(r2, D[4][2], r25)
			r2 = fma(r17, D[6][3], r14)
			if K[26] then
				r14 = rsq(r12)
				r11 = r14
			end
			r14 = fma(r17, D[5][3], r20)
			r20 = fma(r17, D[4][3], r16)
			r16 = (r4 * r9)
			r17 = (r10 * r7)
			K[30] = (r18 * r10)
			K[8] = (r18 * r4)
			r12 = (r4 * r7)
			r4 = (r10 * r9)
			r10 = (0.0 - r16)
			K[10] = fma(r23, r17, r10)
			r10 = (0.0 - r17)
			K[29] = fma(r23, r16, r10)
			K[27] = (r18 * r7)
			K[12] = (r18 * r9)
			K[13] = fma(r23, r12, r4)
			K[14] = (0.0 - r23)
			if K[15] then
				r18 = rsq(r8)
				r8 = r18
			else
				r8 = 0
			end
			K[20] = fma(r23, r4, r12)
			r12 = (r5 * 0)
			r5 = fma(r12, (-2.0), 0)
			r4 = r12
			r12 = r5
			if K[15] then
				r5 = (r8 * D[10][1])
				r4 = r5
			end
			K[25] = r4
			if K[15] then
				K[32] = (r8 * D[8][1])
			end
			if K[15] then
				r4 = (r8 * D[9][1])
				r8 = r4
			else
				r8 = 0
			end
			K[31] = r8
			if (not K[15]) then
				K[25] = 0
			end
			if (not K[15]) then
				K[31] = 0
			end
			if K[26] then
				K[19] = (r11 * D[10][2])
			end
			if K[26] then
				r8 = (r11 * D[9][2])
				r4 = r8
			else
				r4 = 0
			end
			K[16] = r4
			if K[26] then
				r4 = (r11 * D[8][2])
				r11 = r4
			else
				r11 = 0
			end
			K[28] = r11
			if (not K[26]) then
				K[16] = 0
			end
			if r22 then
				r11 = rsq(r13)
				r12 = r11
			end
			if (not K[26]) then
				K[28] = 0
			end
			if r22 then
				r11 = (r12 * D[10][3])
				r13 = r11
			else
				r13 = 1.4012984643248171e-45
			end
			K[18] = r13
			if (not r22) then
				K[18] = 0
			end
			if r22 then
				r13 = (r12 * D[9][3])
				K[17] = r13
			else
				K[17] = 0
			end
			if r22 then
				r13 = (r12 * D[8][3])
				r12 = r13
			else
				r12 = 1
			end
			K[24] = r12
			if (not r22) then
				K[24] = 0
			end
			K[23] = (r2 + D[6][4])
			K[22] = (r14 + D[5][4])
			K[7] = (r20 + D[4][4])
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
			r8 = fma(0.5, (-0.30000001192092896), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[21] * r8)
			r8 = (K[9] * r7)
			r7 = (K[11] * r6)
			r6 = (r5 * K[8])
			r9 = (r5 * K[14])
			r10 = (r5 * K[30])
			r11 = (0.0 * r5)
			r5 = fma(r7, K[13], r6)
			r6 = fma(r7, K[27], r9)
			r9 = fma(r7, K[10], r10)
			r10 = fma(0.0, r7, r11)
			r11 = fma(K[12], r8, r6)
			r6 = fma(K[20], r8, r9)
			r7 = r9
			r9 = fma(K[29], r8, r5)
			r5 = fma(0.0, r8, r10)
			if K[15] then
				r7 = K[32]
			end
			r10 = r7
			r7 = (0.0 + r11)
			r11 = r7
			if (not K[15]) then
				r10 = 0
			end
			r8 = (r7 * K[25])
			r12 = (r7 * K[31])
			r13 = (r7 * r10)
			if K[26] then
				r11 = K[19]
			end
			r10 = r11
			if (not K[26]) then
				r10 = 0
			end
			r11 = (0.0 + r9)
			r9 = fma(r11, r10, r8)
			r8 = (0.0 + r6)
			r6 = fma(r11, K[16], r12)
			r12 = fma(r11, K[28], r13)
			r13 = fma(r8, K[18], r9)
			r9 = fma(r8, K[24], r12)
			r12 = fma(r8, K[17], r6)
			r8 = (r5 + 1.0)
			r5 = fma(K[23], r8, r13)
			r13 = fma(K[22], r8, r12)
			r12 = fma(K[7], r8, r9)
			r9 = (r12 * W[9][1])
			r8 = (r12 * W[10][1])
			r6 = (r12 * W[11][1])
			r11 = (r12 * W[8][1])
			r12 = fma(r13, W[9][2], r9)
			r9 = fma(r13, W[11][2], r6)
			r6 = fma(r13, W[10][2], r8)
			r8 = fma(r13, W[8][2], r11)
			r13 = fma(r5, W[11][3], r9)
			r9 = fma(r5, W[9][3], r12)
			r12 = fma(r5, W[10][3], r6)
			r6 = fma(r5, W[8][3], r8)
			r8 = (r13 + W[11][4])
			r13 = (r12 + W[10][4])
			r12 = (r9 + W[9][4])
			r9 = (r6 + W[8][4])
			r3 = r9
			r2 = r12
			r1 = r13
			r4 = r8
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

