-- oink.industries
-- lua source: lua/zarev/vp/za0430/ew0430_charge__core_01.lua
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
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.RandomAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r2)
			r8 = mn(0.0, r4)
			r9 = sqrt(r6)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r8 + (-0.0))
			r8 = clamp(r11, 0.0, 1.0)
			r11 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r12 = (r9 > 0.0)
			r9 = (r5 > 0.0)
			if r11 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = r2
			if (not r11) then
				r5 = 0
			end
			K[14] = r5
			if r12 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if (not r12) then
				r2 = 0
			end
			K[12] = r2
			if r9 then
				r6 = rsq(r10)
				r10 = r6
			else
				r10 = 0
			end
			r6 = r10
			if r11 then
				r10 = (r5 * D[8][1])
				K[30] = r10
			else
				K[30] = 0
			end
			if r11 then
				r10 = (r5 * D[9][1])
				K[18] = r10
			else
				K[18] = 0
			end
			if r12 then
				r10 = (r2 * D[8][2])
				r13 = r10
			else
				r13 = 0
			end
			K[10] = r13
			if r12 then
				r13 = (r2 * D[9][2])
				r10 = r13
			else
				r10 = 0
			end
			r13 = (r8 + r7)
			K[23] = r10
			if r11 then
				r11 = (r5 * D[10][1])
				K[14] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[12] = r11
			end
			if (not r12) then
				K[23] = 0
			end
			if (not r12) then
				K[10] = 0
			end
			if (not r9) then
				r6 = 0
			end
			K[15] = r6
			if r9 then
				r12 = (r6 * D[8][3])
				K[13] = r12
			else
				K[13] = 0
			end
			if r9 then
				r12 = (r6 * D[9][3])
				K[7] = r12
			else
				K[7] = 0
			end
			if r9 then
				r9 = (r6 * D[10][3])
				K[15] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r12 = A.ScaleAttr[2]
			r11 = A.ScaleAttr[3]
			r2 = (r4 + r9)
			r5 = (r9 + r6)
			r10 = (r4 + r6)
			r7 = fma(r2, 0.5, (-0.5))
			r2 = fma(r5, 0.5, (-0.5))
			r5 = fma(r10, 0.5, (-0.5))
			r10 = (r4 * 2.0)
			r8 = floor(r10)
			r10 = (r8 > 0.0)
			r14 = (r10 and 1.0 or 0.0)
			r10 = (r6 * 2.0)
			r15 = (r8 < 0.0)
			r8 = (r15 and 1.0 or 0.0)
			r15 = floor(r10)
			r10 = (r9 * 2.0)
			r16 = (r7 * 0)
			r7 = floor(r10)
			r10 = (0.0 - r8)
			r8 = (r14 + r10)
			r14 = (r3 + 0)
			r10 = fma(r16, 2.0, 0)
			r16 = (r15 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = (r2 * 0)
			r2 = fma(1.2499999813735487, r14, 0)
			r18 = fma(1.2499999813735487, r14, 0)
			r19 = fma(1.2499999813735487, r14, 0)
			r14 = (r15 > 0.0)
			r15 = (r14 and 1.0 or 0.0)
			r14 = (r3 + (-0.80000001192092896))
			r20 = (r7 > 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = (r7 < 0.0)
			r7 = (r20 and 1.0 or 0.0)
			r20 = (r5 * 0)
			r5 = (0.0 - r17)
			r17 = (r15 + r5)
			r15 = fma(r14, (-5.0000002980232416), 1)
			r5 = fma(r14, (-5.0000002980232416), 1)
			r22 = fma(r14, (-5.0000002980232416), 1)
			r14 = (0.0 - r7)
			r7 = (r21 + r14)
			r21 = (r3 >= 0)
			r14 = (r21 and 1.0 or 0.0)
			r21 = fma(r16, 2.0, 0)
			r16 = (r3 >= 0.80000001192092896)
			r23 = (r16 and 1.0 or 0.0)
			r16 = fma(r14, 0, 0)
			r24 = fma(r20, 2.0, 0)
			r20 = fma(r14, 0, 0)
			r25 = fma(r14, 0, 0)
			r26 = (0.0 - r23)
			r27 = fma(r14, r26, r14)
			r14 = (r3 >= 1)
			r3 = (r14 and 1.0 or 0.0)
			r14 = fma(r2, r27, r20)
			r2 = fma(r18, r27, r25)
			r25 = (r7 * 0)
			r7 = fma(r19, r27, r16)
			r16 = (r17 * 0)
			r17 = (0.0 - r3)
			r27 = fma(r23, r17, r23)
			r23 = (r10 * r25)
			r17 = fma(r27, r5, r2)
			r5 = A.InitRotateAttr[1]
			r2 = A.InitRotateAttr[2]
			r19 = A.InitRotateAttr[3]
			r18 = fma(r27, r15, r14)
			r14 = fma(r23, (-2.0), r10)
			r10 = fma(r27, r22, r7)
			r7 = (r8 * 0)
			r8 = fma(r3, 0, r17)
			r17 = fma(r3, 0, r18)
			r18 = fma(r3, 0, r10)
			r3 = (r24 * r7)
			r10 = (r25 * r5)
			r25 = fma(r3, (-2.0), r24)
			r3 = (r7 * r19)
			r7 = (r16 * r2)
			r24 = (r21 * r16)
			r16 = (r1 + D[2][4])
			r22 = fma(r10, (-2.0), r5)
			r5 = fma(r3, (-2.0), r19)
			r19 = fma(r7, (-2.0), r2)
			r2 = A.LocalVecAttr[1]
			r7 = A.LocalVecAttr[2]
			r3 = A.LocalVecAttr[3]
			r10 = fma(r24, (-2.0), r21)
			r24 = (r16 * r16)
			r21 = (r24 * 0)
			r24 = (r21 * 0.5)
			r27 = (r24 * 0)
			r24 = (r21 * 0.5)
			r23 = (r24 * (-1))
			r24 = (r21 * 0.5)
			r21 = (r24 * 0)
			r24 = (r13 * r17)
			r17 = A.ScaleAttr[4]
			r13 = (r8 * r12)
			r12 = (r4 + (-0.5))
			r4 = A.LocalPosAttr[1]
			r8 = A.LocalPosAttr[2]
			r15 = A.LocalPosAttr[3]
			r20 = (r9 + (-0.5))
			r9 = (r6 + (-0.5))
			r6 = fma(r16, r3, r21)
			r21 = fma(r12, 0, r22)
			r12 = fma(r20, 0, r19)
			r20 = (r18 * r11)
			r11 = fma(r9, 0, r5)
			r5 = fma(r16, r2, r27)
			r2 = fma(r14, r1, r21)
			r14 = fma(r16, r7, r23)
			r23 = fma(r10, r1, r12)
			r10 = fma(r25, r1, r11)
			K[17] = (r13 * D[3][3])
			K[19] = (r24 * D[3][2])
			r24 = fma(r5, r17, r4)
			r5 = fma(r14, r17, r8)
			r8 = fma(r6, r17, r15)
			K[9] = (r20 * D[3][4])
			r20 = sin(r10)
			r15 = cos(r10)
			r10 = cos(r23)
			r17 = cos(r2)
			r6 = sin(r2)
			r2 = (r24 * D[6][1])
			r14 = (r24 * D[4][1])
			r4 = (r24 * D[5][1])
			r24 = fma(r5, D[4][2], r14)
			r14 = fma(r5, D[5][2], r4)
			K[20] = sin(r23)
			r23 = (r20 * r6)
			r4 = (r20 * r17)
			K[16] = (r20 * r10)
			r20 = (r15 * r6)
			r13 = (r15 * r17)
			r25 = fma(r8, D[4][3], r24)
			r24 = (0.0 - r4)
			K[26] = fma(K[20], r20, r24)
			r24 = (0.0 - r20)
			K[8] = fma(K[20], r4, r24)
			r24 = fma(r5, D[6][2], r2)
			K[29] = (r6 * r10)
			K[28] = fma(K[20], r23, r13)
			K[27] = fma(K[20], r13, r23)
			K[24] = (r15 * r10)
			K[25] = (r17 * r10)
			r17 = fma(r8, D[6][3], r24)
			r24 = fma(r8, D[5][3], r14)
			K[22] = (r24 + D[5][4])
			K[11] = (r17 + D[6][4])
			K[21] = (r25 + D[4][4])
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[17] * r5)
			r5 = (K[19] * r8)
			r8 = (K[9] * r7)
			r7 = (r6 * K[29])
			r9 = (0.0 - r5)
			r10 = fma(K[20], r9, r7)
			r9 = (r6 * K[26])
			r7 = (r6 * K[28])
			r11 = (0.0 * r6)
			r6 = fma(r5, K[24], r9)
			r9 = fma(0.0, r5, r11)
			r11 = fma(r5, K[16], r7)
			r5 = fma(K[27], r8, r6)
			r6 = fma(K[25], r8, r10)
			r10 = fma(0.0, r8, r9)
			r9 = fma(r8, K[8], r11)
			r11 = (0.0 + r5)
			r5 = (0.0 + r9)
			r9 = (r11 * K[14])
			r8 = (r11 * K[18])
			r7 = (r11 * K[30])
			r11 = fma(r5, K[12], r9)
			r9 = fma(r5, K[23], r8)
			r8 = (0.0 + r6)
			r6 = fma(r8, K[15], r11)
			r11 = fma(r5, K[10], r7)
			r7 = fma(r8, K[7], r9)
			r9 = fma(r8, K[13], r11)
			r11 = (r10 + 1.0)
			r10 = fma(K[11], r11, r6)
			r6 = fma(K[22], r11, r7)
			r7 = fma(K[21], r11, r9)
			r9 = (r7 * W[9][1])
			r11 = (r7 * W[11][1])
			r8 = (r7 * W[10][1])
			r5 = (r7 * W[8][1])
			r7 = fma(r6, W[9][2], r9)
			r9 = fma(r6, W[11][2], r11)
			r11 = fma(r6, W[10][2], r8)
			r8 = fma(r6, W[8][2], r5)
			r6 = fma(r10, W[11][3], r9)
			r9 = fma(r10, W[10][3], r11)
			r11 = fma(r10, W[9][3], r7)
			r7 = fma(r10, W[8][3], r8)
			r8 = (r6 + W[11][4])
			r6 = (r9 + W[10][4])
			r9 = (r11 + W[9][4])
			r11 = (r7 + W[8][4])
			r3 = r11
			r2 = r9
			r1 = r6
			r4 = r8
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

