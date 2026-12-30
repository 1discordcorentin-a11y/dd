-- oink.industries
-- lua source: lua/zarev/vp/za0399/ew0399_muzzle__ring_once.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37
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
			r5 = D[10][3]
			if r11 then
				r13 = rsq(r2)
				r2 = r13
			else
				r2 = 0
			end
			r13 = r2
			if (not r11) then
				r13 = 0
			end
			K[9] = r13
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
				r5 = r6
			end
			r6 = r5
			if r11 then
				r5 = (r13 * D[8][1])
				K[23] = r5
			else
				K[23] = 0
			end
			if r11 then
				r5 = (r13 * D[9][1])
				K[14] = r5
			else
				K[14] = 0
			end
			if r12 then
				r5 = (r2 * D[8][2])
				r10 = r5
			else
				r10 = 0
			end
			K[10] = r10
			if r12 then
				r10 = (r2 * D[9][2])
				r5 = r10
			else
				r5 = 0
			end
			r10 = (r8 + r7)
			K[25] = r5
			if r11 then
				r11 = (r13 * D[10][1])
				K[9] = r11
			end
			if r12 then
				r11 = (r2 * D[10][2])
				K[12] = r11
			end
			if (not r12) then
				K[25] = 0
			end
			if (not r12) then
				K[10] = 0
			end
			if (not r9) then
				r6 = 0
			end
			K[17] = r6
			if r9 then
				r12 = (r6 * D[8][3])
				K[26] = r12
			else
				K[26] = 0
			end
			if r9 then
				r12 = (r6 * D[9][3])
				K[7] = r12
			else
				K[7] = 0
			end
			if r9 then
				r9 = (r6 * D[10][3])
				K[17] = r9
			end
			r9 = (1.0 / r3)
			r3 = (r1 * r9)
			r9 = A.RandomAttr[3]
			r6 = A.RandomAttr[2]
			r12 = (r4 * 2.0)
			r11 = floor(r12)
			r12 = (r9 * 2.0)
			r2 = floor(r12)
			r12 = (r6 * 2.0)
			r13 = floor(r12)
			r12 = (r11 < 0.0)
			r5 = (r12 and 1.0 or 0.0)
			r12 = (r3 + (-0.20000000298023224))
			r7 = (r11 > 0.0)
			r11 = (r7 and 1.0 or 0.0)
			r7 = (r3 + (-0.10000000149011612))
			r8 = (r2 < 0.0)
			r14 = (r8 and 1.0 or 0.0)
			r8 = (r3 + (-0.34999999403953552))
			r15 = (0.0 - r5)
			r5 = (r15 + r11)
			r11 = (r3 + (-0.60000002384185791))
			r15 = (r2 > 0.0)
			r2 = (r15 and 1.0 or 0.0)
			r15 = (r3 + 0)
			r16 = fma(5.4545997760504514, r7, 0.91817998886108398)
			r17 = fma(5.4545997760504514, r7, 0.91817998886108398)
			r18 = fma(5.4545997760504514, r7, 0.91817998886108398)
			r7 = fma(0.95454996553361215, r11, 2.6181800365447998)
			r19 = (r13 < 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = fma(3.8181338996569654, r12, 1.4636399745941162)
			r21 = (r13 > 0.0)
			r13 = (r21 and 1.0 or 0.0)
			r21 = fma(3.8181338996569654, r12, 1.4636399745941162)
			r22 = fma(3.8181338996569654, r12, 1.4636399745941162)
			r12 = (0.0 - r14)
			r14 = (r12 + r2)
			r2 = (r3 >= 0)
			r12 = (r2 and 1.0 or 0.0)
			r2 = fma(2.3272797671222962, r8, 2.0363600254058838)
			r23 = (r3 >= 0.10000000149011612)
			r24 = (r23 and 1.0 or 0.0)
			r23 = fma(2.3272797671222962, r8, 2.0363600254058838)
			r25 = fma(r15, 6.1817996772855563, 0.30000001192092896)
			r26 = fma(r15, 6.1817996772855563, 0.30000001192092896)
			r27 = fma(r15, 6.1817996772855563, 0.30000001192092896)
			r15 = fma(2.3272797671222962, r8, 2.0363600254058838)
			r8 = fma(0.95454996553361215, r11, 2.6181800365447998)
			r28 = fma(0.95454996553361215, r11, 2.6181800365447998)
			r11 = (0.0 - r20)
			r20 = (r11 + r13)
			r13 = (r4 + r6)
			r11 = (r6 + r9)
			r29 = (r4 + r9)
			r30 = fma(r12, (-0.30000001192092896), 0.30000001192092896)
			r31 = (0.0 - r24)
			r32 = fma(r12, r31, r12)
			r31 = fma(r13, 0.5, (-0.5))
			r13 = fma(r11, 0.5, (-0.5))
			r11 = fma(r29, 0.5, (-0.5))
			r29 = fma(r12, (-0.30000001192092896), 0.30000001192092896)
			r33 = fma(r12, (-0.30000001192092896), 0.30000001192092896)
			r12 = fma(r25, r32, r30)
			r30 = A.InitRotateAttr[1]
			r25 = A.InitRotateAttr[2]
			r34 = A.InitRotateAttr[3]
			r35 = (r31 * 0)
			r31 = (r13 * 0)
			r13 = (r11 * 0)
			r11 = fma(r26, r32, r29)
			r29 = fma(r27, r32, r33)
			r33 = fma(r35, 2.0, 0)
			r35 = fma(r31, 2.0, 0)
			r31 = fma(r13, 2.0, 0)
			r13 = (r3 >= 0.20000000298023224)
			r32 = (r13 and 1.0 or 0.0)
			r13 = (r3 >= 0.34999999403953552)
			r27 = (r13 and 1.0 or 0.0)
			r13 = (r20 * 0)
			r20 = (r14 * 0)
			r14 = (r5 * 0)
			r5 = (r3 >= 0.60000002384185791)
			r26 = (r5 and 1.0 or 0.0)
			r5 = (0.0 - r27)
			r36 = fma(r32, r5, r32)
			r5 = (r33 * r13)
			r37 = (0.0 - r32)
			r32 = fma(r24, r37, r24)
			r37 = (r13 * r30)
			r13 = (r35 * r20)
			r24 = (r20 * r25)
			r20 = fma(r16, r32, r12)
			r16 = fma(r17, r32, r11)
			r17 = fma(r18, r32, r29)
			r18 = fma(r37, (-2.0), r30)
			r30 = (r3 >= 1)
			r3 = (r30 and 1.0 or 0.0)
			r30 = fma(r24, (-2.0), r25)
			r25 = fma(r19, r36, r20)
			r19 = fma(r21, r36, r16)
			r21 = fma(r22, r36, r17)
			r17 = A.ScaleAttr[2]
			r36 = (r31 * r14)
			r22 = (r14 * r34)
			r14 = (0.0 - r26)
			r16 = fma(r27, r14, r27)
			r27 = fma(r13, (-2.0), r35)
			r13 = (r4 + (-0.5))
			r4 = (r6 + (-0.5))
			r6 = fma(r22, (-2.0), r34)
			r34 = fma(r2, r16, r25)
			r2 = fma(r23, r16, r19)
			r19 = (r9 + (-0.5))
			r9 = (0.0 - r3)
			r23 = fma(r26, r9, r26)
			r9 = fma(r15, r16, r21)
			r15 = fma(r5, (-2.0), r33)
			r33 = fma(r36, (-2.0), r31)
			r31 = fma(r13, 0, r18)
			r18 = fma(r19, 0, r6)
			r19 = fma(r4, 0, r30)
			r30 = A.ScaleAttr[3]
			r4 = fma(r28, r23, r2)
			r2 = fma(r8, r23, r34)
			r34 = A.ScaleAttr[4]
			r8 = fma(r7, r23, r9)
			r23 = fma(r15, r1, r31)
			r31 = (r1 + D[2][4])
			r15 = fma(r3, 3, r4)
			r4 = fma(r33, r1, r18)
			r33 = fma(r27, r1, r19)
			r27 = A.LocalVecAttr[1]
			r19 = A.LocalVecAttr[2]
			r1 = A.LocalVecAttr[3]
			r18 = fma(r3, 3, r2)
			r2 = fma(r3, 3, r8)
			r8 = A.LocalPosAttr[1]
			r3 = A.LocalPosAttr[2]
			r9 = A.LocalPosAttr[3]
			r7 = (r15 * r17)
			r17 = (r10 * r18)
			r18 = cos(r23)
			r10 = sin(r23)
			r23 = cos(r33)
			K[8] = (r7 * D[3][3])
			r7 = sin(r33)
			r33 = sin(r4)
			r15 = (r2 * r30)
			r30 = cos(r4)
			K[16] = (r17 * D[3][2])
			r17 = ((-0.043943305035189187) * r31)
			r4 = exp2(r17)
			r17 = fma((-32.830826421560914), r4, 32.830826421560914)
			r4 = (0.0 - r17)
			r17 = (r4 + r31)
			r4 = (r17 * 33.33336512250753)
			r17 = (r4 * 0)
			r4 = (r17 * 0)
			r2 = (r17 * (-1))
			r28 = (r17 * 0)
			r17 = ((-0.043943305035189187) * r31)
			r31 = exp2(r17)
			r17 = fma(r31, (-33.33336512250753), 33.33336512250753)
			K[21] = (r15 * D[3][4])
			K[20] = (r30 * r23)
			K[19] = (0.0 - r33)
			r15 = (r18 * r23)
			r31 = (r10 * r7)
			K[22] = (r30 * r18)
			r6 = (r18 * r7)
			r18 = (r10 * r23)
			K[28] = fma(r33, r15, r31)
			K[30] = (r30 * r7)
			K[29] = (r30 * r10)
			r10 = fma(r17, r27, r4)
			r4 = (0.0 - r18)
			K[27] = fma(r33, r6, r4)
			r4 = (0.0 - r6)
			K[13] = fma(r33, r18, r4)
			r18 = fma(r17, r19, r2)
			r19 = fma(r10, r34, r8)
			r10 = fma(r17, r1, r28)
			K[18] = fma(r33, r31, r15)
			r33 = fma(r18, r34, r3)
			r18 = (r19 * D[4][1])
			r3 = (r19 * D[6][1])
			r15 = fma(r10, r34, r9)
			r9 = (r19 * D[5][1])
			r19 = fma(r33, D[4][2], r18)
			r18 = fma(r33, D[5][2], r9)
			r9 = fma(r15, D[4][3], r19)
			r19 = fma(r33, D[6][2], r3)
			r3 = fma(r15, D[5][3], r18)
			K[11] = (r9 + D[4][4])
			r9 = fma(r15, D[6][3], r19)
			K[15] = (r3 + D[5][4])
			K[24] = (r9 + D[6][4])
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
			r8 = fma(0.5, (-0.10000000149011612), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[8] * r8)
			r8 = (K[16] * r6)
			r6 = (r5 * K[19])
			r9 = (K[21] * r7)
			r7 = fma(r8, K[20], r6)
			r6 = (r5 * K[22])
			r10 = fma(r8, K[28], r6)
			r6 = fma(r9, K[30], r7)
			r7 = (r5 * K[29])
			r11 = fma(K[27], r9, r10)
			r10 = (0.0 + r6)
			r6 = fma(r8, K[13], r7)
			r7 = (0.0 * r5)
			r5 = (0.0 + r11)
			r11 = (r10 * K[23])
			r12 = fma(K[18], r9, r6)
			r6 = fma(0.0, r8, r7)
			r8 = (r10 * K[14])
			r7 = fma(r5, K[10], r11)
			r11 = (0.0 + r12)
			r12 = fma(0.0, r9, r6)
			r9 = (r10 * K[9])
			r10 = fma(r11, K[26], r7)
			r7 = fma(r5, K[25], r8)
			r8 = (r12 + 1.0)
			r12 = fma(r5, K[12], r9)
			r5 = fma(r11, K[7], r7)
			r7 = fma(K[11], r8, r10)
			r10 = fma(r11, K[17], r12)
			r11 = fma(K[15], r8, r5)
			r5 = (r7 * W[0][1])
			r12 = (r7 * W[1][1])
			r9 = fma(K[24], r8, r10)
			r10 = (r7 * W[2][1])
			r8 = (r7 * W[9][1])
			r6 = fma(r11, W[0][2], r5)
			r5 = fma(r11, W[1][2], r12)
			r12 = (r7 * W[3][1])
			r13 = fma(r11, W[2][2], r10)
			r10 = fma(r11, W[9][2], r8)
			r8 = fma(r9, W[0][3], r6)
			r6 = fma(r9, W[1][3], r5)
			r5 = fma(r11, W[3][2], r12)
			r12 = fma(r9, W[2][3], r13)
			r13 = fma(r9, W[9][3], r10)
			r10 = (r8 + W[0][4])
			r8 = (r6 + W[1][4])
			r6 = fma(r9, W[3][3], r5)
			r5 = (r12 + W[2][4])
			r12 = (r10 * W[7][1])
			r14 = (r10 * W[6][1])
			r10 = (r6 + W[3][4])
			r6 = (r5 + 0.20000000298023224)
			r5 = fma(r8, W[7][2], r12)
			r12 = fma(r8, W[6][2], r14)
			r14 = (r7 * W[11][1])
			r8 = (r7 * W[8][1])
			r7 = fma(r6, W[7][3], r5)
			r5 = fma(r6, W[6][3], r12)
			r12 = fma(r11, W[11][2], r14)
			r14 = fma(r11, W[8][2], r8)
			r11 = fma(r10, W[7][4], r7)
			r7 = fma(r10, W[6][4], r5)
			r5 = (1.0 / r11)
			r11 = fma(r9, W[11][3], r12)
			r12 = fma(r9, W[8][3], r14)
			r9 = (r11 + W[11][4])
			r11 = (r13 + W[9][4])
			r13 = (r12 + W[8][4])
			r12 = (r7 * r5)
			r7 = (r12 * r9)
			r2 = r13
			r3 = r11
			r1 = r7
			r4 = r9
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

