-- oink.industries
-- lua source: lua/zarev/vp/za0063/ew0063_charge__line_s.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r8)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r9)
			r10 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r11 = (r6 > 0.0)
			r6 = (r5 > 0.0)
			r5 = r7
			if r10 then
				r12 = rsq(r2)
				r2 = r12
			else
				r2 = 0
			end
			r12 = mn(0.0, r4)
			r13 = r2
			if r11 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r10) then
				r13 = 0
			end
			K[21] = r13
			if r6 then
				r14 = rsq(r9)
				r9 = r14
			else
				r9 = 0
			end
			r14 = (r12 + (-0.0))
			r12 = clamp(r14, 0.0, 1.0)
			r14 = r9
			if r10 then
				r15 = (r13 * D[9][1])
				K[28] = r15
			else
				K[28] = 0
			end
			if r11 then
				r15 = (r8 * D[8][2])
				r16 = r15
			else
				r16 = 0
			end
			K[31] = r16
			if r11 then
				r16 = (r8 * D[9][2])
				r15 = r16
			else
				r15 = 0
			end
			K[27] = r15
			if r11 then
				r15 = (r8 * D[10][2])
				r2 = r15
			end
			K[8] = r2
			if (not r11) then
				K[8] = 0
			end
			r2 = (r12 + r7)
			if r10 then
				r7 = (r13 * D[8][1])
				r5 = r7
			end
			K[18] = r5
			if r10 then
				r5 = (r13 * D[10][1])
				K[21] = r5
			end
			if (not r10) then
				K[18] = 0
			end
			if (not r11) then
				K[27] = 0
			end
			if (not r11) then
				K[31] = 0
			end
			if r6 then
				r11 = (r9 * D[8][3])
				r10 = r11
			else
				r10 = 0
			end
			K[24] = r10
			if r6 then
				r10 = (r9 * D[9][3])
				r11 = r10
			else
				r11 = 0
			end
			K[26] = r11
			if r6 then
				r11 = (r9 * D[10][3])
				r14 = r11
			end
			K[23] = r14
			if (not r6) then
				K[23] = 0
			end
			if (not r6) then
				K[26] = 0
			end
			if (not r6) then
				K[24] = 0
			end
			r6 = (1.0 / r3)
			r3 = (r1 * r6)
			r6 = A.RandomAttr[2]
			r14 = A.RandomAttr[3]
			r11 = A.ScaleAttr[3]
			r9 = (r4 * 2.0)
			r10 = floor(r9)
			r9 = (r4 + r6)
			r5 = (r6 + r14)
			r13 = (r4 + r14)
			r7 = fma(r9, 0.5, (-0.5))
			r9 = fma(r5, 0.5, (-0.5))
			r5 = fma(r13, 0.5, (-0.5))
			r13 = (r10 < 0.0)
			r12 = (r13 and 1.0 or 0.0)
			r13 = (r14 * 2.0)
			r15 = floor(r13)
			r13 = (r6 * 2.0)
			r8 = floor(r13)
			r13 = (r10 > 0.0)
			r10 = (r13 and 1.0 or 0.0)
			r13 = (r3 + 0)
			r16 = (r3 + (-0.5899999737739563))
			r17 = (0.0 - r12)
			r12 = (r17 + r10)
			r17 = fma(r13, (-0.25423725902674504), 1)
			r10 = fma(r13, (-0.25423725902674504), 1)
			r18 = fma(r13, (-0.25423725902674504), 1)
			r13 = fma(r16, (-2.0731706572458384), 0.85000002384185791)
			r19 = fma(r16, (-2.0731706572458384), 0.85000002384185791)
			r20 = fma(r16, (-2.0731706572458384), 0.85000002384185791)
			r16 = (r8 < 0.0)
			r21 = (r16 and 1.0 or 0.0)
			r16 = (r8 > 0.0)
			r8 = (r16 and 1.0 or 0.0)
			r16 = (r15 < 0.0)
			r22 = (r16 and 1.0 or 0.0)
			r16 = (r5 * 0)
			r5 = (r15 > 0.0)
			r15 = (r5 and 1.0 or 0.0)
			r5 = (r7 * 0)
			r7 = (r3 >= 0)
			r23 = (r7 and 1.0 or 0.0)
			r7 = (0.0 - r21)
			r21 = (r7 + r8)
			r8 = (r3 >= 0.5899999737739563)
			r7 = (r8 and 1.0 or 0.0)
			r8 = (0.0 - r22)
			r22 = (r8 + r15)
			r15 = fma(r23, (-1), 1)
			r8 = fma(r23, (-1), 1)
			r24 = (r3 >= 1)
			r3 = (r24 and 1.0 or 0.0)
			r24 = (0.0 - r7)
			r25 = fma(r23, r24, r23)
			r24 = fma(r23, (-1), 1)
			r23 = (r9 * 0)
			r9 = fma(r16, 2.0, 0)
			r16 = fma(r5, 2.0, 0)
			r5 = (0.0 - r3)
			r26 = fma(r7, r5, r7)
			r5 = fma(r17, r25, r8)
			r17 = fma(r18, r25, r15)
			r18 = fma(r23, 2.0, 0)
			r23 = A.InitRotateAttr[1]
			r15 = A.InitRotateAttr[2]
			r8 = A.InitRotateAttr[3]
			r7 = fma(r10, r25, r24)
			r25 = fma(r13, r26, r5)
			r13 = (r21 * 0)
			r21 = (r22 * 0)
			r22 = A.ScaleAttr[2]
			r5 = fma(r20, r26, r17)
			r20 = fma(r19, r26, r7)
			r19 = A.ScaleAttr[4]
			r26 = (r16 * r13)
			r7 = fma(r3, 0, r5)
			r5 = (r12 * 0)
			r12 = A.LocalVecAttr[1]
			r17 = A.LocalVecAttr[2]
			r10 = A.LocalVecAttr[3]
			r24 = fma(r3, 0, r25)
			r25 = fma(r3, 0, r20)
			r20 = fma(r26, (-2.0), r16)
			r16 = A.LocalPosAttr[1]
			r26 = A.LocalPosAttr[2]
			r3 = A.LocalPosAttr[3]
			r27 = (r1 + D[2][4])
			r28 = (r18 * r21)
			r29 = (r9 * r5)
			r30 = (r2 * r24)
			r2 = (r13 * r23)
			r13 = (r21 * r15)
			r21 = (r27 * r27)
			r24 = (r5 * r8)
			r5 = fma(r28, (-2.0), r18)
			r18 = fma(r29, (-2.0), r9)
			r9 = fma(r2, (-2.0), r23)
			r2 = fma(r13, (-2.0), r15)
			r13 = (r21 * 0)
			r21 = (r25 * r22)
			r25 = fma(r24, (-2.0), r8)
			r24 = (r7 * r11)
			r11 = (r4 + (-0.5))
			r4 = (r14 + (-0.5))
			r14 = (r6 + (-0.5))
			r6 = (r13 * 0.5)
			r7 = (r6 * (-1))
			r6 = (r13 * 0.5)
			r8 = (r6 * 0)
			r6 = (r13 * 0.5)
			r13 = (r6 * 0)
			r6 = fma(r11, 6.2831854820251465, r9)
			r11 = fma(r14, 6.2831854820251465, r2)
			r14 = fma(r4, 6.2831854820251465, r25)
			r4 = fma(r27, r12, r13)
			r12 = fma(r27, r17, r7)
			r7 = fma(r27, r10, r8)
			r27 = fma(r20, r1, r6)
			r20 = fma(r5, r1, r11)
			K[10] = (r30 * D[3][2])
			r30 = fma(r18, r1, r14)
			r18 = fma(r4, r19, r16)
			r16 = fma(r12, r19, r26)
			r26 = fma(r7, r19, r3)
			r3 = cos(r27)
			r19 = sin(r27)
			K[12] = (r21 * D[3][3])
			r21 = sin(r20)
			r27 = cos(r20)
			K[15] = (r24 * D[3][4])
			r24 = cos(r30)
			r20 = (r18 * D[4][1])
			r7 = (r18 * D[5][1])
			r12 = sin(r30)
			r30 = (r18 * D[6][1])
			r18 = fma(r16, D[4][2], r20)
			r20 = fma(r16, D[5][2], r7)
			r7 = (r19 * r21)
			r4 = (r3 * r27)
			r1 = fma(r16, D[6][2], r30)
			K[7] = (r24 * r3)
			r30 = (r3 * r21)
			K[30] = (r24 * r19)
			r3 = fma(r26, D[4][3], r18)
			r18 = (r19 * r27)
			K[32] = (r24 * r27)
			K[34] = fma(r12, r4, r7)
			K[11] = fma(r12, r7, r4)
			K[33] = (0.0 - r12)
			r4 = fma(r26, D[5][3], r20)
			K[25] = (r3 + D[4][4])
			K[9] = (r24 * r21)
			r24 = (0.0 - r30)
			K[17] = fma(r12, r18, r24)
			r24 = (0.0 - r18)
			K[13] = fma(r12, r30, r24)
			K[14] = (r4 + D[5][4])
			r4 = (0.0 - W[17][1])
			r30 = (K[25] + r4)
			r4 = fma(r26, D[6][3], r1)
			r1 = (0.0 - W[17][2])
			r26 = (K[14] + r1)
			r1 = (r30 * r30)
			K[20] = (r4 + D[6][4])
			r4 = fma(r26, r26, r1)
			r1 = (0.0 - W[17][3])
			r26 = (K[20] + r1)
			r1 = fma(r26, r26, r4)
			r26 = sqrt(r1)
			r1 = mn(r26, 3)
			K[16] = (r1 * 0.33333333333333331)
			K[22] = (0.0 - K[25])
			K[19] = (0.0 - K[14])
			K[29] = (0.0 - K[20])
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
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[10] * r8)
			r8 = (K[12] * r5)
			r5 = (K[15] * r7)
			r7 = (r8 * K[33])
			r9 = (r8 * K[7])
			r10 = fma(r6, K[32], r7)
			r7 = fma(r6, K[34], r9)
			r9 = fma(K[9], r5, r10)
			r10 = (r8 * K[30])
			r11 = fma(K[13], r5, r7)
			r7 = (0.0 + r9)
			r9 = fma(r6, K[17], r10)
			r10 = (0.0 * r8)
			r8 = (0.0 + r11)
			r11 = (r7 * K[18])
			r12 = fma(K[11], r5, r9)
			r9 = fma(0.0, r6, r10)
			r6 = (r7 * K[28])
			r10 = fma(r8, K[31], r11)
			r11 = (0.0 + r12)
			r12 = fma(0.0, r5, r9)
			r5 = (r7 * K[21])
			r7 = fma(r8, K[27], r6)
			r6 = fma(r11, K[24], r10)
			r10 = (r12 + 1.0)
			r12 = fma(r8, K[8], r5)
			r5 = fma(r11, K[26], r7)
			r7 = fma(K[25], r10, r6)
			r6 = fma(r11, K[23], r12)
			r12 = fma(K[14], r10, r5)
			r5 = (K[22] + r7)
			r7 = fma(K[20], r10, r6)
			r6 = (K[19] + r12)
			r12 = fma(K[16], r5, K[25])
			r5 = (K[29] + r7)
			r7 = fma(K[16], r6, K[14])
			r6 = (r12 * W[11][1])
			r10 = (r12 * W[10][1])
			r11 = (r12 * W[8][1])
			r8 = (r12 * W[9][1])
			r12 = fma(K[16], r5, K[20])
			r5 = fma(r7, W[11][2], r6)
			r6 = fma(r7, W[10][2], r10)
			r10 = fma(r7, W[8][2], r11)
			r11 = fma(r7, W[9][2], r8)
			r8 = fma(r12, W[11][3], r5)
			r5 = fma(r12, W[10][3], r6)
			r6 = fma(r12, W[8][3], r10)
			r10 = fma(r12, W[9][3], r11)
			r11 = (r8 + W[11][4])
			r8 = (r5 + W[10][4])
			r5 = (r6 + W[8][4])
			r6 = (r10 + W[9][4])
			r2 = r5
			r4 = r6
			r1 = r8
			r3 = r11
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

