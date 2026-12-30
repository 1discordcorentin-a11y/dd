-- oink.industries
-- lua source: lua/zarev/vp/za0250/ew0250_whirlpool__yuka_water.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33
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
			r2 = A.RandomAttr[1]
			r5 = A.RandomAttr[3]
			r6 = A.ScaleAttr[4]
			r7 = (r4 + (-0.5))
			r8 = (r2 + r4)
			r9 = (r2 + (-0.5))
			r10 = mn(0.0, r2)
			r11 = (r1 * 1)
			r12 = trunc(r11)
			r11 = toint(r12)
			r12 = (r4 + r5)
			r13 = (r2 + r5)
			r14 = u32(r11)
			r15 = fma(r8, 0.5, (-0.5))
			r8 = fma(r12, 0.5, (-0.5))
			r12 = fma(r13, 0.5, (-0.5))
			r13 = (r12 * 0)
			r12 = (r15 * 0)
			r15 = (i2f(1056964606) * r14)
			r14 = trunc(r15)
			r15 = mx(r14, 0.0)
			r14 = touint(r15)
			r15 = (r8 * 0)
			r8 = (r5 + (-0.5))
			r16 = imul(2, tobit(r14))
			r17 = tobit(0 - r16)
			r16 = tobit(r11 + r17)
			r17 = A.ScaleAttr[1]
			r18 = A.ScaleAttr[2]
			r19 = A.ScaleAttr[3]
			r20 = u32(r16)
			r16 = (i2f(1056964606) * r20)
			r20 = trunc(r16)
			r16 = mx(r20, 0.0)
			r20 = touint(r16)
			r16 = (r10 + (-0.0))
			r10 = clamp(r16, 0.0, 1.0)
			r16 = (r10 + r17)
			r17 = (r19 * 1)
			r19 = tobit(tobit(r14) + tobit(r20))
			r14 = (r18 * 1)
			r18 = (D[9][1] * D[9][1])
			r20 = (D[8][1] * D[8][1])
			K[14] = (r14 * D[3][3])
			r14 = imul(2, r19)
			r10 = fma(D[9][2], D[9][2], r18)
			r18 = tobit(0 - r14)
			r14 = tobit(r11 + r18)
			r18 = (D[10][1] * D[10][1])
			K[9] = (r17 * D[3][4])
			r17 = fma(D[8][2], D[8][2], r20)
			r20 = (u32(r14) >= u32(2))
			r14 = fma(D[10][2], D[10][2], r18)
			r18 = fma(D[8][3], D[8][3], r17)
			r17 = tobit(0 - r19)
			r19 = tobit(r17 + ((r20 and tobit(-1) or 0)))
			r20 = fma(D[10][3], D[10][3], r14)
			r14 = (r11 >= 2)
			r17 = r18
			r21 = r20
			r22 = abs(((r14 and tobit(-1) or 0)))
			r14 = imul(2, r19)
			r19 = (r4 * 2.0)
			r23 = tobit(r11 + r14)
			r14 = floor(r19)
			r19 = tobit(0 - r22)
			r24 = tobit(r19 + 1)
			r19 = (1.23456001 * r4)
			r4 = fma(D[9][3], D[9][3], r10)
			r10 = (true and r23 or tobit(-1))
			r23 = (r1 * 2)
			r25 = floor(r19)
			r26 = imul(r24, r10)
			r24 = (1.0 / r3)
			r3 = (r5 * 2.0)
			r5 = floor(r3)
			r3 = (r2 * 2.0)
			r2 = (r14 < 0.0)
			r10 = (r2 and 1.0 or 0.0)
			r2 = floor(r3)
			r3 = (r23 * r24)
			r23 = trunc(r3)
			r3 = toint(r23)
			r23 = (r14 > 0.0)
			r14 = (r23 and 1.0 or 0.0)
			r23 = (0.0 - r25)
			r25 = (r19 + r23)
			r19 = imul(r22, 1)
			r22 = tobit(r19 + r26)
			r19 = (0.0 - r10)
			r10 = (r19 + r14)
			r19 = (2 * r25)
			r25 = (r5 < 0.0)
			r14 = (r25 and 1.0 or 0.0)
			r25 = trunc(r19)
			r19 = toint(r25)
			r25 = (r5 > 0.0)
			r5 = (r25 and 1.0 or 0.0)
			r25 = (r2 < 0.0)
			r26 = (r25 and 1.0 or 0.0)
			r25 = (r2 > 0.0)
			r2 = (r25 and 1.0 or 0.0)
			r25 = (0.0 - r14)
			r14 = (r25 + r5)
			r5 = r4
			r25 = (0.0 - r26)
			r26 = (r25 + r2)
			r2 = imul(0, r22)
			r22 = imul(0, r19)
			r25 = tobit(r22 + r11)
			r11 = sqrt(r20)
			r22 = fma(r13, 2.0, 0)
			r13 = sqrt(r4)
			r23 = imul(0, r3)
			r3 = tobit(r23 + r2)
			r23 = sqrt(r18)
			r2 = fma(r12, 2.0, 0)
			r12 = fma(r15, 2.0, 0.02617993950843811)
			r15 = (r23 > 0.0)
			r23 = (r13 > 0.0)
			r13 = (r10 * 0)
			K[27] = (r11 > 0.0)
			r11 = imul(0, r25)
			r25 = tobit(r11 + r3)
			r3 = (r14 * 0)
			r14 = A.InitRotateAttr[1]
			r11 = A.InitRotateAttr[2]
			r10 = A.InitRotateAttr[3]
			r24 = (r16 * 1)
			r16 = (r26 * 0)
			r26 = (r2 * r13)
			r27 = imul(1, r19)
			r19 = tobit(r27 + r25)
			r27 = (r12 * r3)
			r25 = u32(r19)
			K[11] = (r24 * D[3][2])
			r24 = fma(r26, (-2.0), r2)
			r2 = (r22 * r16)
			r26 = fma(r27, (-2.0), r12)
			r12 = (r13 * r14)
			r13 = (i2f(1056964606) * r25)
			r25 = (r3 * r11)
			r3 = trunc(r13)
			r13 = mx(r3, 0.0)
			r3 = touint(r13)
			r13 = (r16 * r10)
			r16 = (r1 + D[2][4])
			r27 = fma(r2, (-2.0), r22)
			r22 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r28 = A.LocalPosAttr[3]
			r29 = fma(r12, (-2.0), r14)
			r12 = fma(r25, (-2.0), r11)
			r25 = fma(r13, (-2.0), r10)
			r10 = A.LocalVecAttr[1]
			r13 = A.LocalVecAttr[2]
			r11 = A.LocalVecAttr[3]
			r14 = (r16 * r16)
			r30 = imul(2, tobit(r3))
			r31 = (r14 * 0)
			r14 = tobit(0 - r30)
			r30 = tobit(r19 + r14)
			r14 = u32(r30)
			r30 = (r31 * 0.5)
			r32 = (r30 * (-1))
			r30 = (r31 * 0.5)
			r33 = (r30 * 0)
			r30 = (r31 * 0.5)
			r31 = (r30 * 0)
			r30 = (i2f(1056964606) * r14)
			r14 = fma(r16, r10, r31)
			r10 = trunc(r30)
			r30 = mx(r10, 0.0)
			r10 = touint(r30)
			r30 = fma(r9, 0, r29)
			r29 = fma(r8, 0, r25)
			r8 = fma(r7, 6.2831854820251465, r12)
			r12 = fma(r16, r13, r32)
			r13 = fma(r16, r11, r33)
			r33 = fma(r24, r1, r30)
			r30 = fma(r27, r1, r29)
			r27 = fma(r26, r1, r8)
			r1 = fma(r14, r6, r22)
			r22 = fma(r12, r6, r2)
			r2 = fma(r13, r6, r28)
			r6 = tobit(tobit(r3) + tobit(r10))
			r10 = imul(2, r6)
			r3 = tobit(0 - r10)
			r10 = tobit(r19 + r3)
			r3 = (u32(r10) >= u32(2))
			r10 = tobit(0 - r6)
			r6 = tobit(r10 + ((r3 and tobit(-1) or 0)))
			r10 = imul(2, r6)
			r6 = (r1 * D[4][1])
			r3 = sin(r27)
			r13 = (r1 * D[6][1])
			r28 = cos(r27)
			r27 = (r1 * D[5][1])
			if r15 then
				r1 = rsq(r18)
				r17 = r1
			end
			r1 = tobit(r19 + r10)
			if r23 then
				r10 = rsq(r4)
				r5 = r10
			end
			r10 = fma(r22, D[4][2], r6)
			if K[27] then
				r6 = rsq(r20)
				r21 = r6
			end
			r6 = fma(r22, D[6][2], r13)
			r13 = fma(r22, D[5][2], r27)
			r27 = (true and r1 or tobit(-1))
			r1 = fma(r2, D[4][3], r10)
			r10 = fma(r2, D[6][3], r6)
			r6 = fma(r2, D[5][3], r13)
			r13 = arshift(r27, 31)
			r2 = cos(r30)
			r22 = sin(r30)
			r30 = band(r13, 3)
			r13 = cos(r33)
			K[13] = sin(r33)
			r33 = tobit(r27 + r30)
			r30 = band(r27, 3)
			r27 = (r22 * r3)
			r20 = arshift(r33, 2)
			r33 = (r2 * r28)
			r4 = (r2 * r3)
			K[8] = (r13 * r3)
			r3 = (r28 * r22)
			r19 = lshift(r20, 4)
			K[30] = fma(K[13], r33, r27)
			r20 = tobit(r19 + 432)
			r18 = rshift(u32(r20), 2)
			r20 = rshift(r18, 2)
			r12 = band(tobit(r18), 3)
			r14 = S[tobit(r20)][r12 + 1]
			r20 = tobit(tobit(r18) + 1)
			r18 = rshift(u32(r20), 2)
			r12 = band(r20, 3)
			r20 = S[tobit(r18)][r12 + 1]
			K[26] = fma(K[13], r27, r33)
			K[23] = (r13 * r22)
			K[29] = (r13 * r28)
			r28 = (0.0 - r3)
			K[24] = fma(K[13], r4, r28)
			K[31] = (r13 * r2)
			r2 = (0.0 - r4)
			K[22] = fma(K[13], r3, r2)
			r2 = tobit(r30 + tobit(-1))
			r3 = (r2 >= 0)
			r4 = (r3 and 0 or 1)
			r3 = (r2 > 0)
			r2 = tobit(0 - ((r3 and tobit(-1) or 0)))
			r3 = tobit(0 - r4)
			r4 = tobit(r2 + r3)
			r3 = abs(r4)
			r4 = tobit(r19 + 440)
			r19 = rshift(u32(r4), 2)
			r4 = rshift(r19, 2)
			r2 = band(tobit(r19), 3)
			r13 = S[tobit(r4)][r2 + 1]
			r4 = tobit(tobit(r19) + 1)
			r19 = rshift(u32(r4), 2)
			r2 = band(r4, 3)
			r4 = S[tobit(r19)][r2 + 1]
			r19 = (r30 >= 0)
			r2 = (r19 and 0 or 1)
			r19 = (r30 > 0)
			r28 = tobit(r30 + tobit(-2))
			r30 = tobit(0 - r3)
			r3 = tobit(r30 + 1)
			r30 = tobit(0 - ((r19 and tobit(-1) or 0)))
			r19 = tobit(0 - r2)
			r2 = tobit(r30 + r19)
			r30 = abs(r2)
			r2 = (r28 >= 0)
			r19 = (r2 and 0 or 1)
			r2 = (r28 > 0)
			r28 = tobit(0 - ((r2 and tobit(-1) or 0)))
			r2 = tobit(0 - r19)
			r19 = tobit(r28 + r2)
			r2 = imul(f2i(r20), r3)
			r20 = abs(r19)
			r19 = tobit(0 - r30)
			r30 = tobit(r19 + 1)
			r19 = tobit(0 - r20)
			r20 = tobit(r19 + 1)
			r19 = imul(f2i(r14), r30)
			r14 = tobit(r19 + r2)
			r19 = imul(f2i(r13), r20)
			r20 = tobit(r19 + r14)
			r14 = r4
			r4 = i2f(r20)
			r20 = K[13]
			r19 = K[29]
			if r15 then
				r13 = (r17 * D[8][1])
				r2 = r13
			else
				r2 = 0
			end
			K[25] = r2
			if (not r15) then
				K[25] = 0
			end
			if r15 then
				r2 = (r17 * D[10][1])
				r14 = r2
			end
			K[21] = r14
			if r15 then
				r14 = (r17 * D[9][1])
				r4 = r14
			end
			K[16] = r4
			if (not r15) then
				K[16] = 0
			end
			if (not r15) then
				K[21] = 0
			end
			if r23 then
				r15 = (r5 * D[9][2])
				r20 = r15
			end
			K[12] = r20
			if r23 then
				r20 = (r5 * D[8][2])
				r19 = r20
			end
			K[7] = r19
			if r23 then
				r19 = (r5 * D[10][2])
				r5 = r19
			else
				r5 = 0
			end
			K[28] = r5
			if (not r23) then
				K[12] = 0
			end
			if (not r23) then
				K[28] = 0
			end
			if (not r23) then
				K[7] = 0
			end
			r23 = K[7]
			if K[27] then
				r5 = (r21 * D[9][3])
				r23 = r5
			end
			K[10] = r23
			if (not K[27]) then
				K[10] = 0
			end
			if K[27] then
				K[15] = (r21 * D[10][3])
			end
			if K[27] then
				r23 = (r21 * D[8][3])
				r21 = r23
			else
				r21 = 0
			end
			K[20] = r21
			if (not K[27]) then
				K[20] = 0
			end
			K[18] = (r6 + D[5][4])
			K[17] = (r10 + D[6][4])
			K[19] = (r1 + D[4][4])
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
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[14] * r8)
			r8 = (K[9] * r7)
			r7 = (K[11] * r6)
			r6 = (K[31] * r5)
			r9 = fma(K[23], r7, r6)
			r6 = (K[24] * r5)
			r10 = (K[30] * r5)
			r11 = (0.0 * r5)
			r5 = fma(K[26], r7, r6)
			r6 = fma(0.0, r7, r11)
			r11 = fma(K[22], r7, r10)
			r7 = (0.0 - r8)
			r10 = fma(K[13], r7, r9)
			r7 = fma(0.0, r8, r6)
			r6 = fma(K[8], r8, r5)
			r5 = fma(K[29], r8, r11)
			r8 = (0.0 + r6)
			r6 = (r8 * K[16])
			r11 = (r8 * K[25])
			r9 = (r8 * K[21])
			r8 = (0.0 + r10)
			r10 = r8
			r12 = fma(r8, K[12], r6)
			r6 = fma(r8, K[28], r9)
			r9 = fma(r8, K[7], r11)
			if K[27] then
				r10 = K[15]
			end
			r11 = r10
			if (not K[27]) then
				r11 = 0
			end
			r10 = (0.0 + r5)
			r5 = fma(r10, K[10], r12)
			r12 = (r7 + 1.0)
			r7 = fma(r10, K[20], r9)
			r9 = fma(r10, r11, r6)
			r10 = fma(K[18], r12, r5)
			r5 = fma(K[19], r12, r7)
			r7 = fma(K[17], r12, r9)
			r9 = (r5 * W[11][1])
			r12 = (r5 * W[8][1])
			r11 = (r5 * W[9][1])
			r6 = (r5 * W[10][1])
			r5 = fma(r10, W[9][2], r11)
			r11 = fma(r10, W[11][2], r9)
			r9 = fma(r10, W[10][2], r6)
			r6 = fma(r10, W[8][2], r12)
			r12 = fma(r7, W[9][3], r5)
			r5 = fma(r7, W[11][3], r11)
			r11 = fma(r7, W[10][3], r9)
			r9 = fma(r7, W[8][3], r6)
			r6 = (r12 + W[9][4])
			r12 = (r5 + W[11][4])
			r5 = (r11 + W[10][4])
			r11 = (r9 + W[8][4])
			r3 = r11
			r4 = r6
			r1 = r5
			r2 = r12
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

