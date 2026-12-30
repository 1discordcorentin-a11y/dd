-- oink.industries
-- lua source: lua/zarev/vp/za0092/ew0092_bullet__yuka_copy1.lua
local H = ...
local abs = H.abs
local arshift = H.arshift
local band = H.band
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local imul = H.imul
local lshift = H.lshift
local mn = H.mn
local mx = H.mx
local rshift = H.rshift
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local tobit = H.tobit
local toint = H.toint
local touint = H.touint
local trunc = H.trunc
local u32 = H.u32
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38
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
			r4 = A.RandomAttr[2]
			r2 = (1.0 / r3)
			r3 = A.RandomAttr[1]
			r5 = A.RandomAttr[3]
			r6 = (r3 * 1)
			r7 = (r1 * 1)
			r8 = trunc(r7)
			r7 = toint(r8)
			r8 = u32(r7)
			r9 = A.ScaleAttr[1]
			r10 = A.ScaleAttr[2]
			r11 = A.ScaleAttr[3]
			r12 = (r1 * 2)
			r13 = mn(0.0, r3)
			r14 = (r12 * r2)
			r2 = trunc(r14)
			r14 = toint(r2)
			r2 = (i2f(1056964606) * r8)
			r8 = trunc(r2)
			r2 = mx(r8, 0.0)
			r8 = touint(r2)
			r2 = (r11 * 1)
			K[30] = (r2 * D[3][4])
			r2 = imul(2, tobit(r8))
			r11 = (r1 + 0)
			r12 = tobit(0 - r2)
			r2 = tobit(r7 + r12)
			r12 = u32(r2)
			r2 = (r1 + 0)
			r15 = (r3 * 0)
			r16 = fma(0.017857142857142856, r11, r6)
			r11 = fma(r2, 0.050000000000000003, r15)
			r15 = (D[9][1] * D[9][1])
			r2 = (i2f(1056964606) * r12)
			r12 = trunc(r2)
			r2 = mx(r12, 0.0)
			r12 = touint(r2)
			r2 = (r13 + (-0.0))
			r13 = clamp(r2, 0.0, 1.0)
			r2 = fma(D[9][2], D[9][2], r15)
			r15 = (D[8][1] * D[8][1])
			r6 = (r13 + r9)
			r13 = (r4 * 2.0)
			r9 = tobit(tobit(r8) + tobit(r12))
			r8 = fma(D[8][2], D[8][2], r15)
			r15 = (D[10][1] * D[10][1])
			r12 = imul(2, r9)
			r17 = fma(D[10][2], D[10][2], r15)
			r15 = (r10 * 1)
			r10 = tobit(0 - r12)
			r12 = tobit(r7 + r10)
			r10 = fma(D[9][3], D[9][3], r2)
			r2 = (r5 * 2.0)
			r18 = floor(r2)
			r2 = (u32(r12) >= u32(2))
			r12 = (1.23456001 * r4)
			r19 = floor(r12)
			r20 = fma(D[10][3], D[10][3], r17)
			r17 = (r3 * 2.0)
			r21 = tobit(0 - r9)
			r9 = tobit(r21 + ((r2 and tobit(-1) or 0)))
			r2 = floor(r17)
			r17 = floor(r13)
			r13 = fma(D[8][3], D[8][3], r8)
			r8 = (r18 < 0.0)
			r21 = (r8 and 1.0 or 0.0)
			r8 = sqrt(r13)
			r22 = (r2 < 0.0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = imul(2, r9)
			r9 = (r18 > 0.0)
			r18 = (r9 and 1.0 or 0.0)
			r9 = (r4 + (-0.5))
			r24 = (r2 > 0.0)
			r2 = (r24 and 1.0 or 0.0)
			r24 = tobit(r7 + r22)
			r22 = (r3 + r5)
			r25 = (0.0 - r21)
			r21 = (r25 + r18)
			r25 = (r4 + r5)
			r18 = (0.0 - r23)
			r23 = (r18 + r2)
			r2 = (r3 + r4)
			r4 = (r7 >= 2)
			r18 = fma(r22, 0.5, (-0.5))
			r22 = abs(((r4 and tobit(-1) or 0)))
			r4 = r20
			r26 = r13
			r27 = r10
			r28 = fma(r2, 0.5, (-0.5))
			r2 = (r17 < 0.0)
			r29 = (r2 and 1.0 or 0.0)
			r2 = fma(r25, 0.5, (-0.5))
			r25 = (r18 * 0)
			r18 = (r17 > 0.0)
			r17 = (r18 and 1.0 or 0.0)
			r18 = (r28 * 0)
			r28 = (r2 * 0)
			r2 = fma(r25, 2.0, 0)
			r25 = (0.0 - r29)
			r29 = (r25 + r17)
			r25 = fma(r18, 2.0, 0)
			r18 = fma(r28, 2.0, 0.02617993950843811)
			r28 = tobit(0 - r22)
			r17 = tobit(r28 + 1)
			r28 = (true and r24 or tobit(-1))
			r24 = floor(r11)
			r30 = floor(r16)
			r31 = (r11 * 6.28318548)
			r32 = (r8 > 0.0)
			r8 = imul(r17, r28)
			r28 = (0.0 - r19)
			r19 = (r12 + r28)
			r12 = (0.0 - r24)
			r24 = (r11 + r12)
			r11 = (r16 * 6.28318548)
			r12 = (0.0 - r30)
			r30 = (r16 + r12)
			r16 = (2 * r19)
			r19 = sqrt(r20)
			r12 = (r21 * 0)
			r21 = trunc(r16)
			r16 = toint(r21)
			r21 = imul(r22, 1)
			r22 = tobit(r21 + r8)
			r8 = sqrt(r10)
			r21 = cos(r31)
			r31 = cos(r11)
			K[16] = (r19 > 0.0)
			r19 = imul(0, r22)
			r22 = (r8 > 0.0)
			r8 = (r29 * 0)
			r29 = (r23 * 0)
			r23 = imul(0, r16)
			r11 = tobit(r23 + r7)
			r23 = fma(r21, 0.5, 0.5)
			r21 = fma(r31, 0.5, 0.5)
			r31 = imul(0, r14)
			r14 = tobit(r31 + r19)
			r31 = A.InitRotateAttr[1]
			r19 = A.InitRotateAttr[2]
			r7 = A.InitRotateAttr[3]
			r28 = (r24 >= 0.5)
			r17 = (r28 and 1.0 or 0.0)
			r28 = (r30 >= 0.5)
			r33 = (r28 and 1.0 or 0.0)
			r28 = fma(r30, (-0.30000001192092896), 1.0)
			r30 = fma(r17, 0, 0)
			r17 = fma(r23, 0, 1.0)
			r23 = imul(0, r11)
			r11 = tobit(r23 + r14)
			r23 = (r25 * r8)
			r14 = fma(r24, 0, 1.0)
			r24 = (r18 * r12)
			r34 = fma(r23, (-2.0), r25)
			r23 = fma(r33, (-0.30000001192092896), 0.30000001192092896)
			r33 = imul(1, r16)
			r16 = tobit(r33 + r11)
			r33 = (r8 * r31)
			r8 = (r12 * r19)
			r12 = fma(r24, (-2.0), r18)
			r24 = u32(r16)
			r18 = (r29 * r7)
			r11 = (r2 * r29)
			r29 = fma(r21, (-0.30000001192092896), 1.0)
			r21 = fma(r33, (-2.0), r31)
			r31 = fma(r8, (-2.0), r19)
			r19 = (r1 + D[2][4])
			r8 = fma(r18, (-2.0), r7)
			r7 = A.LocalVecAttr[1]
			r18 = A.LocalVecAttr[2]
			r33 = A.LocalVecAttr[3]
			r25 = fma(r11, (-2.0), r2)
			r2 = (i2f(1056964606) * r24)
			r24 = trunc(r2)
			r2 = mx(r24, 0.0)
			r24 = touint(r2)
			r2 = (r19 * r19)
			r11 = (r2 * 0)
			r2 = (1 * r17)
			r17 = (r29 * 1)
			r29 = (r5 + (-0.5))
			r5 = (r11 * 0.5)
			r35 = (r5 * (-1))
			r5 = (r11 * 0.5)
			r36 = (r5 * 0)
			r5 = (r11 * 0.5)
			r11 = (r5 * 0)
			r5 = imul(2, tobit(r24))
			r37 = A.ScaleAttr[4]
			r38 = fma(r29, 0, r8)
			r29 = fma(r19, r18, r35)
			r18 = fma(r9, 6.2831854820251465, r31)
			r9 = abs(r14)
			r14 = (r9 + (-0.0))
			r9 = (0.0 - r30)
			r30 = (r9 + 1.0)
			r9 = tobit(0 - r5)
			r5 = tobit(r16 + r9)
			r9 = abs(r28)
			r28 = (r9 + (-0.0))
			r9 = A.LocalPosAttr[1]
			r31 = A.LocalPosAttr[2]
			r35 = A.LocalPosAttr[3]
			r8 = (0.0 - r23)
			r23 = (r8 + 1.0)
			r8 = u32(r5)
			r5 = fma(r19, r33, r36)
			r33 = abs(r30)
			r30 = (r33 + (-0.0))
			r33 = fma(0, r14, r2)
			r2 = fma(0, r28, r17)
			r17 = fma(r19, r7, r11)
			r7 = fma(0, r30, r33)
			r33 = (i2f(1056964606) * r8)
			r8 = abs(r23)
			r23 = (r8 + (-0.0))
			r8 = trunc(r33)
			r33 = mx(r8, 0.0)
			r8 = touint(r33)
			r33 = fma(r12, r1, r18)
			r18 = (r3 + (-0.5))
			r3 = fma(0, r23, r2)
			r2 = tobit(tobit(r24) + tobit(r8))
			r8 = fma(r18, 0, r21)
			r18 = fma(r17, r37, r9)
			r9 = fma(r29, r37, r31)
			r29 = fma(r5, r37, r35)
			r5 = fma(r25, r1, r38)
			r38 = imul(2, r2)
			r25 = fma(r34, r1, r8)
			r8 = (r6 * 1)
			r6 = tobit(0 - r38)
			r38 = tobit(r16 + r6)
			r6 = (u32(r38) >= u32(2))
			r38 = (r3 * r15)
			r3 = tobit(0 - r2)
			r2 = tobit(r3 + ((r6 and tobit(-1) or 0)))
			r6 = (r7 * r8)
			r8 = imul(2, r2)
			r2 = tobit(r16 + r8)
			r8 = (r18 * D[6][1])
			r16 = (r18 * D[4][1])
			r7 = (r18 * D[5][1])
			if K[16] then
				r18 = rsq(r20)
				r4 = r18
			end
			r18 = sin(r5)
			r20 = (true and r2 or tobit(-1))
			r2 = cos(r5)
			r5 = fma(r9, D[6][2], r8)
			r8 = fma(r9, D[4][2], r16)
			r16 = fma(r9, D[5][2], r7)
			r9 = sin(r33)
			r7 = arshift(r20, 31)
			r3 = cos(r33)
			K[14] = (r6 * D[3][2])
			r6 = cos(r25)
			K[15] = (r38 * D[3][3])
			K[12] = sin(r25)
			r25 = band(r7, 3)
			r7 = tobit(r20 + r25)
			r25 = (r18 * r9)
			r38 = (r2 * r9)
			r33 = (r2 * r3)
			r15 = (r3 * r18)
			K[10] = (r6 * r9)
			K[7] = (r6 * r18)
			K[26] = (r6 * r3)
			K[8] = (r6 * r2)
			r2 = arshift(r7, 2)
			r7 = band(r20, 3)
			r20 = fma(r29, D[6][3], r5)
			r5 = lshift(r2, 4)
			r2 = fma(r29, D[5][3], r16)
			r16 = tobit(r5 + 432)
			r6 = rshift(u32(r16), 2)
			r16 = rshift(r6, 2)
			r3 = band(tobit(r6), 3)
			r18 = S[tobit(r16)][r3 + 1]
			r3 = tobit(tobit(r6) + 1)
			r6 = rshift(u32(r3), 2)
			r16 = band(r3, 3)
			r3 = S[tobit(r6)][r16 + 1]
			r16 = tobit(r7 + tobit(-1))
			K[20] = fma(K[12], r33, r25)
			K[29] = fma(K[12], r25, r33)
			r25 = (0.0 - r15)
			K[22] = fma(K[12], r38, r25)
			r25 = (0.0 - r38)
			K[21] = fma(K[12], r15, r25)
			r25 = fma(r29, D[4][3], r8)
			r29 = (r16 >= 0)
			r8 = (r29 and 0 or 1)
			r29 = (r16 > 0)
			r16 = tobit(0 - ((r29 and tobit(-1) or 0)))
			r29 = tobit(0 - r8)
			r8 = tobit(r16 + r29)
			r16 = abs(r8)
			r8 = (r7 >= 0)
			r29 = (r8 and 0 or 1)
			r8 = (r7 > 0)
			r15 = tobit(0 - r16)
			r16 = tobit(r15 + 1)
			r15 = tobit(0 - ((r8 and tobit(-1) or 0)))
			r8 = tobit(0 - r29)
			r29 = tobit(r15 + r8)
			r15 = tobit(r5 + 440)
			r5 = rshift(u32(r15), 2)
			r15 = rshift(r5, 2)
			r8 = band(tobit(r5), 3)
			r38 = S[tobit(r15)][r8 + 1]
			r15 = tobit(tobit(r5) + 1)
			r5 = rshift(u32(r15), 2)
			r8 = band(r15, 3)
			r15 = S[tobit(r5)][r8 + 1]
			r5 = abs(r29)
			r29 = tobit(r7 + tobit(-2))
			r8 = (r29 >= 0)
			r33 = (r8 and 0 or 1)
			r8 = (r29 > 0)
			r29 = tobit(0 - ((r8 and tobit(-1) or 0)))
			r8 = tobit(0 - r33)
			r33 = tobit(r29 + r8)
			r29 = tobit(r7 + tobit(-3))
			r7 = abs(r33)
			r33 = imul(f2i(r3), r16)
			r3 = tobit(0 - r5)
			r5 = tobit(r3 + 1)
			r3 = (r29 >= 0)
			r16 = (r3 and 0 or 1)
			r3 = (r29 > 0)
			r29 = tobit(0 - r7)
			r7 = tobit(r29 + 1)
			r29 = tobit(0 - ((r3 and tobit(-1) or 0)))
			r3 = tobit(0 - r16)
			r16 = tobit(r29 + r3)
			r3 = imul(f2i(r18), r5)
			r18 = tobit(r3 + r33)
			r33 = abs(r16)
			r16 = imul(f2i(r38), r7)
			r38 = tobit(r16 + r18)
			r16 = tobit(0 - r33)
			r33 = tobit(r16 + 1)
			r16 = r15
			r18 = K[10]
			if r32 then
				r7 = rsq(r13)
				r16 = r7
			end
			r7 = imul(r33, f2i(r15))
			r33 = tobit(r7 + r38)
			r7 = r16
			if r22 then
				r38 = rsq(r10)
				r18 = r38
			end
			r38 = abs(r33)
			r33 = r18
			if r32 then
				r10 = (r16 * D[8][1])
				r26 = r10
			end
			K[19] = r26
			if (not r32) then
				r7 = 0
			end
			K[18] = r7
			if (not r32) then
				K[19] = 0
			end
			r26 = u32(r38)
			if r32 then
				r38 = (r7 * D[9][1])
				r10 = r38
			else
				r10 = 0
			end
			K[13] = r10
			if r32 then
				r10 = (r7 * D[10][1])
				K[18] = r10
			end
			if (not r32) then
				K[13] = 0
			end
			if r22 then
				r32 = (r18 * D[9][2])
				r10 = r32
			else
				r10 = 1
			end
			r32 = (i2f(1065353214) * r26)
			K[24] = r10
			r10 = r32
			if r22 then
				r32 = (r18 * D[10][2])
				r27 = r32
			end
			K[27] = r27
			if r22 then
				r27 = (r18 * D[8][2])
				r33 = r27
			end
			K[28] = r33
			if (not r22) then
				K[28] = 0
			end
			if (not r22) then
				K[24] = 0
			end
			if (not r22) then
				K[27] = 0
			end
			if K[16] then
				K[11] = (r4 * D[10][3])
			end
			if K[16] then
				K[9] = (r4 * D[9][3])
			end
			if K[16] then
				r22 = (r4 * D[8][3])
				r10 = r22
			end
			K[31] = r10
			if (not K[16]) then
				K[31] = 0
			end
			K[25] = (r25 + D[4][4])
			K[23] = (r20 + D[6][4])
			K[17] = (r2 + D[5][4])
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
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = (K[30] * r7)
			r7 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[14] * r7)
			r7 = (K[15] * r5)
			r5 = (K[22] * r7)
			r9 = fma(K[29], r6, r5)
			r5 = (K[8] * r7)
			r10 = (K[20] * r7)
			r11 = fma(K[7], r6, r5)
			r5 = (0.0 * r7)
			r7 = fma(K[21], r6, r10)
			r10 = fma(K[26], r8, r7)
			r7 = (0.0 - r8)
			r12 = fma(K[12], r7, r11)
			r11 = fma(0.0, r6, r5)
			r5 = fma(K[10], r8, r9)
			r9 = fma(0.0, r8, r11)
			r8 = (0.0 + r5)
			r5 = (r8 * K[13])
			r11 = r5
			r6 = (r8 * K[19])
			r7 = (0.0 + r12)
			r12 = r7
			r13 = (r8 * K[18])
			r8 = fma(r7, K[24], r5)
			r5 = fma(r7, K[27], r13)
			r13 = fma(r7, K[28], r6)
			if K[16] then
				r11 = K[11]
			end
			r6 = r11
			if K[16] then
				r12 = K[9]
			end
			r11 = r12
			r12 = (0.0 + r10)
			if (not K[16]) then
				r11 = 0
			end
			r10 = fma(r12, r11, r8)
			if (not K[16]) then
				r6 = 0
			end
			r11 = fma(r12, r6, r5)
			r5 = fma(r12, K[31], r13)
			r12 = (r9 + 1.0)
			r9 = fma(K[25], r12, r5)
			r5 = fma(K[23], r12, r11)
			r11 = fma(K[17], r12, r10)
			r10 = (r9 * W[9][1])
			r12 = (r9 * W[11][1])
			r13 = (r9 * W[10][1])
			r6 = (r9 * W[8][1])
			r9 = fma(r11, W[9][2], r10)
			r10 = fma(r11, W[11][2], r12)
			r12 = fma(r11, W[10][2], r13)
			r13 = fma(r11, W[8][2], r6)
			r6 = fma(r5, W[9][3], r9)
			r9 = fma(r5, W[11][3], r10)
			r10 = fma(r5, W[10][3], r12)
			r12 = fma(r5, W[8][3], r13)
			r13 = (r6 + W[9][4])
			r6 = (r9 + W[11][4])
			r9 = (r10 + W[10][4])
			r10 = (r12 + W[8][4])
			r2 = r10
			r3 = r13
			r1 = r9
			r4 = r6
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

