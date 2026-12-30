-- oink.industries
-- lua source: lua/zarev/vp/za0188/ew0188_charge__main_s.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39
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
			r4 = A.ScaleAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[9][3], D[9][3], r7)
			r7 = A.RandomAttr[1]
			r8 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r2)
			r9 = sqrt(r6)
			r10 = sqrt(r8)
			r11 = (r5 > 0.0)
			r5 = (r9 > 0.0)
			r9 = (r10 > 0.0)
			r10 = mn(0.0, r7)
			if r11 then
				r12 = rsq(r2)
				r2 = r12
			else
				r2 = 0
			end
			r12 = r2
			if (not r11) then
				r12 = 0
			end
			K[33] = r12
			if r5 then
				r2 = rsq(r6)
				r6 = r2
			else
				r6 = 0
			end
			r2 = r6
			if r9 then
				r6 = rsq(r8)
				r8 = r6
			else
				r8 = 0
			end
			r6 = r8
			r8 = (r10 + (-0.0))
			r10 = clamp(r8, 0.0, 1.0)
			if (not r5) then
				r2 = 0
			end
			K[11] = r2
			if (not r9) then
				r6 = 0
			end
			K[26] = r6
			r8 = (r10 + r4)
			if r11 then
				r4 = (r12 * D[8][1])
				K[36] = r4
			else
				K[36] = 0
			end
			if r11 then
				r4 = (r12 * D[9][1])
				K[8] = r4
			else
				K[8] = 0
			end
			if r5 then
				r4 = (r2 * D[8][2])
				K[30] = r4
			else
				K[30] = 0
			end
			if r5 then
				r4 = (r2 * D[9][2])
				K[7] = r4
			else
				K[7] = 0
			end
			if r9 then
				r4 = (r6 * D[8][3])
				r10 = r4
			else
				r10 = 0
			end
			K[21] = r10
			if r9 then
				r10 = (r6 * D[9][3])
				K[15] = r10
			else
				K[15] = 0
			end
			if r11 then
				r11 = (r12 * D[10][1])
				K[33] = r11
			end
			if r5 then
				r5 = (r2 * D[10][2])
				K[11] = r5
			end
			if r9 then
				r5 = (r6 * D[10][3])
				K[26] = r5
			end
			if (not r9) then
				K[21] = 0
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = (r7 * 2.0)
			r5 = floor(r9)
			r9 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r2 = (r5 < 0.0)
			r11 = (r2 and 1.0 or 0.0)
			r2 = (r5 > 0.0)
			r5 = (r2 and 1.0 or 0.0)
			r2 = (r6 * 2.0)
			r12 = (0.0 - r11)
			r11 = (r12 + r5)
			r12 = floor(r2)
			r2 = (r9 * 2.0)
			r5 = floor(r2)
			r2 = (r3 + 0)
			r10 = (r3 + (-0.14000000059604645))
			r4 = (r3 + (-0.28999999165534973))
			r13 = fma(2.3085713288248804, r2, 0)
			r14 = fma(2.3085713288248804, r2, 0)
			r15 = fma(2.3085713288248804, r2, 0)
			r2 = fma(1.8651335556388033, r10, 0.32319998741149902)
			r16 = fma(1.8651335556388033, r10, 0.32319998741149902)
			r17 = fma(1.8651335556388033, r10, 0.32319998741149902)
			r10 = (r5 < 0.0)
			r18 = (r10 and 1.0 or 0.0)
			r10 = (r3 + (-0.74000000953674316))
			r19 = (r5 > 0.0)
			r5 = (r19 and 1.0 or 0.0)
			r19 = (r3 + (-0.92000001668930054))
			r20 = (r12 < 0.0)
			r21 = (r20 and 1.0 or 0.0)
			r20 = (r12 > 0.0)
			r12 = (r20 and 1.0 or 0.0)
			r20 = fma(2.2401663101977913, r10, 0.60297000408172607)
			r22 = fma(2.2401663101977913, r10, 0.60297000408172607)
			r23 = fma(2.2401663101977913, r10, 0.60297000408172607)
			r10 = (r3 + (-0.56999999284744263))
			r24 = fma((-12.577502073124483), r19, 1.0061999559402466)
			r25 = fma((-12.577502073124483), r19, 1.0061999559402466)
			r26 = fma((-12.577502073124483), r19, 1.0061999559402466)
			r19 = (0.0 - r18)
			r18 = (r19 + r5)
			r5 = (0.0 - r21)
			r21 = (r5 + r12)
			r5 = fma(0.57871426608428667, r4, 0.60297000408172607)
			r12 = fma(0.57871426608428667, r4, 0.60297000408172607)
			r19 = fma(0.57871426608428667, r4, 0.60297000408172607)
			r4 = (r7 + r9)
			r27 = (r9 + r6)
			r28 = (r7 + r6)
			r29 = fma((-0.9531763487390289), r10, 0.76500999927520752)
			r30 = fma((-0.9531763487390289), r10, 0.76500999927520752)
			r31 = fma((-0.9531763487390289), r10, 0.76500999927520752)
			r10 = (r3 >= 0)
			r32 = (r10 and 1.0 or 0.0)
			r10 = fma(r4, 0.5, (-0.5))
			r4 = (r3 >= 0.14000000059604645)
			r33 = (r4 and 1.0 or 0.0)
			r4 = fma(r27, 0.5, (-0.5))
			r27 = fma(r28, 0.5, (-0.5))
			r28 = fma(r32, 0, 0)
			r34 = fma(r32, 0, 0)
			r35 = fma(r32, 0, 0)
			r36 = (0.0 - r32)
			r37 = fma(r33, r36, r32)
			r36 = (r10 * 0)
			r10 = (r4 * 0)
			r4 = (r27 * 0)
			r27 = fma(r13, r37, r35)
			r35 = fma(r36, 2.0, 0)
			r36 = fma(r10, 2.0, 0)
			r10 = fma(r4, 2.0, 0)
			r4 = A.InitRotateAttr[1]
			r13 = A.InitRotateAttr[2]
			r32 = A.InitRotateAttr[3]
			r38 = fma(r15, r37, r34)
			r15 = (r3 >= 0.28999999165534973)
			r34 = (r15 and 1.0 or 0.0)
			r15 = (r18 * 0)
			r18 = (r3 >= 0.56999999284744263)
			r39 = (r18 and 1.0 or 0.0)
			r18 = fma(r14, r37, r28)
			r37 = (r11 * 0)
			r11 = (r21 * 0)
			r21 = (0.0 - r34)
			r14 = fma(r33, r21, r33)
			r33 = (r35 * r15)
			r21 = (0.0 - r39)
			r28 = fma(r34, r21, r34)
			r34 = (r3 >= 0.74000000953674316)
			r21 = (r34 and 1.0 or 0.0)
			r34 = fma(r17, r14, r38)
			r17 = fma(r16, r14, r18)
			r16 = fma(r33, (-2.0), r35)
			r33 = fma(r2, r14, r27)
			r14 = (0.0 - r21)
			r2 = fma(r39, r14, r39)
			r39 = (r3 >= 0.92000001668930054)
			r14 = (r39 and 1.0 or 0.0)
			r39 = fma(r19, r28, r34)
			r19 = (r10 * r37)
			r34 = fma(r12, r28, r17)
			r12 = (r15 * r4)
			r15 = (r37 * r32)
			r37 = (r36 * r11)
			r17 = (r11 * r13)
			r11 = fma(r5, r28, r33)
			r5 = A.ScaleAttr[2]
			r33 = fma(r19, (-2.0), r10)
			r19 = fma(r12, (-2.0), r4)
			r12 = fma(r15, (-2.0), r32)
			r32 = (r3 >= 1)
			r3 = (r32 and 1.0 or 0.0)
			r32 = (r6 + (-0.5))
			r6 = fma(r30, r2, r34)
			r30 = (0.0 - r14)
			r34 = fma(r21, r30, r21)
			r30 = fma(r17, (-2.0), r13)
			r17 = (r7 + (-0.5))
			r7 = (0.0 - r3)
			r13 = fma(r14, r7, r14)
			r7 = fma(r32, 6.2831854820251465, r12)
			r12 = fma(r29, r2, r11)
			r29 = fma(r22, r34, r6)
			r6 = (r9 + (-0.5))
			r9 = fma(r31, r2, r39)
			r39 = fma(r17, 0, r19)
			r17 = A.ScaleAttr[3]
			r19 = fma(r20, r34, r12)
			r20 = fma(r25, r13, r29)
			r25 = fma(r37, (-2.0), r36)
			r37 = fma(r6, 6.2831854820251465, r30)
			r30 = fma(r23, r34, r9)
			r23 = fma(r33, r1, r7)
			r33 = fma(r24, r13, r19)
			r24 = fma(r3, 0, r20)
			r20 = fma(r16, r1, r39)
			r16 = fma(r25, r1, r37)
			r1 = fma(r26, r13, r30)
			r13 = fma(r3, 0, r33)
			r33 = (r24 * r5)
			r5 = fma(r3, 0, r1)
			r3 = cos(r23)
			r1 = cos(r20)
			r24 = sin(r20)
			K[13] = (r33 * D[3][3])
			K[14] = sin(r23)
			r23 = (r8 * r13)
			r13 = sin(r16)
			r8 = (r5 * r17)
			r5 = cos(r16)
			r16 = A.LocalPosAttr[1]
			r17 = A.LocalPosAttr[2]
			r33 = A.LocalPosAttr[3]
			K[23] = (r23 * D[3][2])
			K[16] = (r1 * r3)
			K[17] = (r8 * D[3][4])
			r8 = (r1 * r13)
			r23 = (r1 * r5)
			r1 = (r24 * r13)
			K[35] = (r3 * r5)
			K[31] = (0.0 - K[14])
			K[25] = (r3 * r24)
			r20 = (r24 * r5)
			K[27] = (r3 * r13)
			K[37] = fma(K[14], r23, r1)
			r13 = (0.0 - r8)
			K[34] = fma(K[14], r20, r13)
			r13 = (0.0 - r20)
			K[10] = fma(K[14], r8, r13)
			K[9] = fma(K[14], r1, r23)
			r1 = (r16 * D[4][1])
			r23 = (r16 * D[6][1])
			r8 = (r16 * D[5][1])
			r16 = fma(r17, D[4][2], r1)
			r1 = fma(r17, D[5][2], r8)
			r8 = fma(r33, D[4][3], r16)
			r16 = fma(r17, D[6][2], r23)
			r17 = fma(r33, D[5][3], r1)
			K[28] = (r8 + D[4][4])
			r8 = fma(r33, D[6][3], r16)
			r33 = A.LocalDiffAttr[1]
			r16 = A.LocalDiffAttr[2]
			r1 = A.LocalDiffAttr[3]
			K[12] = (r17 + D[5][4])
			K[22] = (r8 + D[6][4])
			K[20] = (0.0 - K[28])
			K[24] = (0.0 - K[12])
			K[32] = (0.0 - K[22])
			r8 = (r33 * D[6][1])
			r17 = (r33 * D[5][1])
			r23 = (r33 * D[4][1])
			r33 = fma(r16, D[6][2], r8)
			r8 = fma(r16, D[5][2], r17)
			r17 = fma(r16, D[4][2], r23)
			r16 = fma(r1, D[6][3], r33)
			r33 = fma(r1, D[5][3], r8)
			r8 = fma(r1, D[4][3], r17)
			K[18] = (0.0 + r16)
			K[29] = (0.0 + r33)
			K[19] = (0.0 + r8)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24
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
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[13] * r8)
			r8 = (K[23] * r6)
			r6 = (r5 * K[31])
			r9 = (K[17] * r7)
			r7 = (r5 * K[16])
			r10 = fma(r8, K[35], r6)
			r6 = (r5 * K[25])
			r11 = (0.0 * r5)
			r5 = fma(r8, K[37], r7)
			r7 = fma(K[27], r9, r10)
			r10 = fma(r8, K[34], r6)
			r6 = fma(0.0, r8, r11)
			r8 = nx
			r11 = ny
			r12 = nz
			r13 = fma(K[10], r9, r5)
			r5 = (0.0 + r7)
			r7 = fma(K[9], r9, r10)
			r10 = fma(0.0, r9, r6)
			r9 = (0.0 + r13)
			r13 = (r5 * K[36])
			r6 = (r5 * K[8])
			r14 = (0.0 + r7)
			r7 = fma(r9, K[30], r13)
			r13 = fma(r9, K[7], r6)
			r6 = (r5 * K[33])
			r5 = (r10 + 1.0)
			r10 = fma(r14, K[21], r7)
			r7 = (0.0 - r11)
			r15 = (K[14] * r7)
			r7 = fma(r9, K[11], r6)
			r9 = fma(r14, K[15], r13)
			r13 = fma(K[28], r5, r10)
			r10 = (K[16] * r11)
			r6 = (K[25] * r11)
			r11 = fma(r14, K[26], r7)
			r14 = fma(K[12], r5, r9)
			r9 = (K[20] + r13)
			r7 = fma(K[35], r8, r15)
			r15 = fma(K[37], r8, r10)
			r10 = fma(K[34], r8, r6)
			r6 = fma(K[22], r5, r11)
			r11 = (K[24] + r14)
			r5 = (r9 * r9)
			r8 = fma(K[27], r12, r7)
			r7 = fma(K[10], r12, r15)
			r15 = fma(K[9], r12, r10)
			r12 = (K[32] + r6)
			r10 = fma(r11, r11, r5)
			r5 = (r8 * K[33])
			r16 = (r8 * K[36])
			r8 = fma(r12, r12, r10)
			r10 = sqrt(r8)
			r17 = fma(r7, K[11], r5)
			r5 = fma(r7, K[30], r16)
			r16 = fma(r15, K[26], r17)
			r17 = fma(r15, K[21], r5)
			r15 = (r10 > 0.0)
			r10 = r17
			r17 = r16
			r16 = r12
			r5 = r13
			r7 = r14
			r18 = r6
			if r15 then
				r15 = (K[19] * K[19])
				r19 = rsq(r8)
				r8 = (K[18] + 9.99999997E-07)
				r20 = (0.0 < D[2][4])
				r21 = fma(K[29], K[29], r15)
				r15 = fma(r8, r8, r21)
				r21 = (r9 * r19)
				r9 = sqrt(r15)
				r22 = (r11 * r19)
				r11 = (r12 * r19)
				if r20 then
					r10 = K[19]
				end
				r12 = r10
				if r20 then
					r17 = K[29]
				end
				r10 = r17
				if r20 then
					r16 = r8
				end
				r17 = (r9 > 0.0)
				r9 = r16
				if (not r20) then
					r20 = (K[19] * K[19])
					r16 = A.LocalVecAttr[1]
					r19 = A.LocalVecAttr[2]
					r23 = A.LocalVecAttr[3]
					r24 = fma(K[29], K[29], r20)
					r20 = (r16 * r16)
					r16 = fma(r19, r19, r20)
					r20 = fma(r8, r8, r24)
					r24 = rsq(r20)
					r20 = fma(r23, r23, r16)
					r16 = sqrt(r20)
					r20 = (K[19] * r24)
					r23 = (K[29] * r24)
					r19 = (r8 * r24)
					r24 = (r20 * r16)
					r20 = (r23 * r16)
					r23 = (r19 * r16)
					r9 = r23
					r12 = r24
					r10 = r20
				end
				if r17 then
					r17 = (r9 * 2)
					r9 = rsq(r15)
					r15 = (K[19] * r9)
					r20 = (K[29] * r9)
					r24 = (r15 * r21)
					r15 = (r8 * r9)
					r8 = (r12 * 2)
					r12 = fma(r20, r22, r24)
					r24 = fma(r15, r11, r12)
					r15 = (r10 * 2)
					r10 = fma(r24, r8, r13)
					r8 = fma(r24, r15, r14)
					r15 = fma(r24, r17, r6)
					r5 = r10
					r7 = r8
					r18 = r15
				end
			end
			r15 = (r5 * W[0][1])
			r8 = (r5 * W[1][1])
			r10 = (r5 * W[2][1])
			r17 = (r5 * W[8][1])
			r6 = fma(r7, W[0][2], r15)
			r15 = fma(r7, W[1][2], r8)
			r8 = fma(r7, W[2][2], r10)
			r10 = (r5 * W[3][1])
			r24 = fma(r7, W[8][2], r17)
			r17 = fma(r18, W[0][3], r6)
			r6 = fma(r18, W[1][3], r15)
			r15 = fma(r18, W[2][3], r8)
			r8 = fma(r7, W[3][2], r10)
			r10 = fma(r18, W[8][3], r24)
			r24 = (r17 + W[0][4])
			r17 = (r6 + W[1][4])
			r6 = (r15 + W[2][4])
			r15 = fma(r18, W[3][3], r8)
			r8 = (r24 * W[7][1])
			r14 = (r24 * W[6][1])
			r24 = (r6 + 0.30000001192092896)
			r6 = (r15 + W[3][4])
			r15 = fma(r17, W[7][2], r8)
			r8 = fma(r17, W[6][2], r14)
			r17 = fma(r24, W[7][3], r15)
			r15 = (r5 * W[11][1])
			r14 = (r5 * W[9][1])
			r5 = fma(r24, W[6][3], r8)
			r24 = fma(r6, W[7][4], r17)
			r17 = fma(r7, W[11][2], r15)
			r15 = (1.0 / r24)
			r24 = fma(r7, W[9][2], r14)
			r7 = fma(r6, W[6][4], r5)
			r6 = fma(r18, W[11][3], r17)
			r17 = fma(r18, W[9][3], r24)
			r24 = (r10 + W[8][4])
			r10 = (r6 + W[11][4])
			r6 = (r7 * r15)
			r15 = (r17 + W[9][4])
			r17 = (r6 * r10)
			r4 = r24
			r2 = r15
			r1 = r17
			r3 = r10
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

