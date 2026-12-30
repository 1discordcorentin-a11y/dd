-- oink.industries
-- lua source: lua/zarev/vp/za0058/ew0058_muzzle__wind.lua
local H = ...
local abs = H.abs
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
			r4 = A.RandomAttr[3]
			r5 = A.ScaleAttr[1]
			r6 = A.ScaleAttr[2]
			r7 = A.ScaleAttr[3]
			r8 = (r7 * 1)
			K[28] = (r8 * D[3][4])
			r8 = (r1 + 0)
			r7 = (r3 * 1)
			r9 = (r1 + 0)
			r10 = (r3 * 0)
			r11 = fma(r8, 0.050000000000000003, r7)
			r8 = floor(r11)
			r7 = fma(0.050000000000000003, r9, r10)
			r10 = floor(r7)
			r9 = (D[9][1] * D[9][1])
			r12 = (D[8][1] * D[8][1])
			r13 = (r6 * 1)
			r6 = fma(D[9][2], D[9][2], r9)
			r9 = (D[10][1] * D[10][1])
			r14 = fma(D[8][2], D[8][2], r12)
			r12 = mn(0.0, r3)
			r15 = (r3 * 2.0)
			r16 = fma(D[10][2], D[10][2], r9)
			r9 = floor(r15)
			r15 = (r12 + (-0.0))
			r12 = clamp(r15, 0.0, 1.0)
			r15 = fma(D[9][3], D[9][3], r6)
			r6 = (r2 * 2.0)
			r17 = floor(r6)
			r6 = (r12 + r5)
			r5 = fma(D[8][3], D[8][3], r14)
			r14 = r5
			r12 = r15
			r18 = (r2 + r4)
			r19 = fma(D[10][3], D[10][3], r16)
			r16 = (r4 * 2.0)
			r20 = floor(r16)
			r16 = (r3 + r2)
			r21 = fma(r18, 0.5, (-0.5))
			r18 = (r9 < 0.0)
			r22 = (r18 and 1.0 or 0.0)
			r18 = (r9 > 0.0)
			r9 = (r18 and 1.0 or 0.0)
			r18 = fma(r16, 0.5, (-0.5))
			r16 = (r21 * 0)
			r21 = (r17 < 0.0)
			r23 = (r21 and 1.0 or 0.0)
			r21 = (0.0 - r8)
			r8 = (r11 + r21)
			r21 = (r17 > 0.0)
			r17 = (r21 and 1.0 or 0.0)
			r21 = (0.0 - r22)
			r22 = (r21 + r9)
			r9 = r19
			r21 = (r18 * 0)
			r18 = (r20 < 0.0)
			r24 = (r18 and 1.0 or 0.0)
			r18 = (0.0 - r23)
			r23 = (r18 + r17)
			r18 = sqrt(r15)
			r17 = (r20 > 0.0)
			r20 = (r17 and 1.0 or 0.0)
			r17 = fma(r21, 2.0, 0)
			r21 = sqrt(r5)
			r25 = (0.0 - r10)
			r10 = (r7 + r25)
			r25 = (r23 * 0)
			r23 = (0.0 - r24)
			r24 = (r23 + r20)
			r20 = sqrt(r19)
			r23 = (r18 > 0.0)
			r18 = (r21 > 0.0)
			r21 = (r11 * 6.28318548)
			r11 = (r7 * 6.28318548)
			r7 = (r3 + r4)
			r26 = (r20 > 0.0)
			r20 = (r24 * 0)
			r24 = fma(r7, 0.5, (-0.5))
			r7 = cos(r21)
			r21 = cos(r11)
			r11 = (r22 * 0)
			r22 = (r8 >= 0.5)
			r27 = (r22 and 1.0 or 0.0)
			r22 = (r24 * 0)
			r24 = fma(r7, 0.5, 0.5)
			r7 = fma(r21, 0.5, 0.5)
			r21 = A.InitRotateAttr[1]
			r28 = A.InitRotateAttr[2]
			r29 = A.InitRotateAttr[3]
			r30 = fma(r16, 2.0, 0)
			r16 = fma(r27, (-0.20000000298023224), 0.20000000298023224)
			r27 = fma(r22, 2.0, 0)
			r22 = (r10 >= 0.5)
			r31 = (r22 and 1.0 or 0.0)
			r22 = fma(r8, (-0.20000000298023224), 1.0)
			r8 = fma(r10, 0, 1.0)
			r10 = fma(r24, (-0.20000000298023224), 1.0)
			r24 = fma(r7, 0, 1.0)
			r7 = fma(r31, 0, 0)
			r31 = (r20 * r28)
			r32 = (r17 * r25)
			r33 = (r27 * r11)
			r34 = (r25 * r21)
			r25 = (r11 * r29)
			r11 = fma(r31, (-2.0), r28)
			r28 = fma(r33, (-2.0), r27)
			r33 = (r30 * r20)
			r20 = fma(r34, (-2.0), r21)
			r21 = (r1 + D[2][4])
			r34 = fma(r25, (-2.0), r29)
			r29 = A.LocalVecAttr[1]
			r25 = A.LocalVecAttr[2]
			r27 = A.LocalVecAttr[3]
			r31 = fma(r33, (-2.0), r30)
			r33 = (r21 * r21)
			r30 = fma(r32, (-2.0), r17)
			r32 = (r33 * 0)
			r33 = (1 * r10)
			r10 = (r24 * 1)
			r24 = (r32 * 0.5)
			r17 = (r24 * 0)
			r24 = (r32 * 0.5)
			r35 = (r24 * (-1))
			r24 = (r3 + (-0.5))
			r3 = (r4 + (-0.5))
			r4 = (r32 * 0.5)
			r32 = (r4 * 0)
			r4 = (r2 + (-0.5))
			r2 = fma(r24, 0, r20)
			r24 = A.ScaleAttr[4]
			r20 = fma(r3, 0, r34)
			r34 = abs(r22)
			r22 = (r34 + (-0.0))
			r34 = A.LocalPosAttr[1]
			r3 = A.LocalPosAttr[2]
			r36 = A.LocalPosAttr[3]
			r37 = fma(r4, 0, r11)
			r11 = (0.0 - r16)
			r16 = (r11 + 1.0)
			r11 = abs(r8)
			r8 = (r11 + (-0.0))
			r11 = (0.0 - r7)
			r7 = (r11 + 1.0)
			r11 = fma(r21, r29, r32)
			r29 = fma(0, r22, r33)
			r33 = fma(r21, r27, r17)
			r17 = abs(r16)
			r16 = (r17 + (-0.0))
			r17 = fma(0, r8, r10)
			r8 = fma(r21, r25, r35)
			r35 = abs(r7)
			r7 = (r35 + (-0.0))
			r35 = fma(0, r16, r29)
			r16 = fma(0, r7, r17)
			r17 = fma(r33, r24, r36)
			r36 = fma(r30, r1, r2)
			r2 = fma(r28, r1, r20)
			r20 = fma(r31, r1, r37)
			r37 = fma(r11, r24, r34)
			r34 = fma(r8, r24, r3)
			r24 = (r6 * 1)
			r6 = (r16 * r13)
			r16 = (r35 * r24)
			r35 = (r37 * D[4][1])
			r24 = cos(r2)
			r13 = (r37 * D[5][1])
			r8 = sin(r2)
			r2 = cos(r36)
			r3 = (r37 * D[6][1])
			r37 = sin(r36)
			r36 = cos(r20)
			K[30] = sin(r20)
			r20 = fma(r34, D[4][2], r35)
			r35 = fma(r34, D[5][2], r13)
			r13 = fma(r34, D[6][2], r3)
			if r18 then
				r3 = rsq(r5)
				r14 = r3
			end
			r3 = r14
			if r23 then
				r5 = rsq(r15)
				r12 = r5
			end
			K[20] = (r6 * D[3][3])
			K[29] = (r16 * D[3][2])
			r16 = fma(r17, D[4][3], r20)
			r20 = (r8 * r2)
			r6 = (r24 * r37)
			r5 = (r24 * r2)
			r15 = (r8 * r37)
			K[27] = (r36 * r24)
			K[15] = (r36 * r8)
			r8 = (0.0 - r20)
			K[14] = fma(K[30], r6, r8)
			r8 = (0.0 - r6)
			K[13] = fma(K[30], r20, r8)
			K[12] = (r36 * r2)
			K[11] = (r36 * r37)
			r37 = fma(r17, D[6][3], r13)
			r13 = fma(r17, D[5][3], r35)
			K[25] = fma(K[30], r5, r15)
			K[9] = fma(K[30], r15, r5)
			r15 = r12
			if r18 then
				r5 = (r14 * D[8][1])
				r35 = r5
			else
				r35 = 0
			end
			K[26] = r35
			if (not r18) then
				K[26] = 0
			end
			if r26 then
				r35 = rsq(r19)
				r19 = r35
			else
				r19 = 0
			end
			if r18 then
				r35 = (r14 * D[10][1])
				r5 = r35
			else
				r5 = 1.4012984643248171e-45
			end
			K[19] = r5
			if (not r18) then
				K[19] = 0
			end
			if r18 then
				r5 = (r14 * D[9][1])
				r14 = r5
			else
				r14 = 1.4012984643248171e-45
			end
			K[21] = r14
			if (not r18) then
				K[21] = 0
			end
			if r23 then
				r18 = (r12 * D[8][2])
				r3 = r18
			end
			K[10] = r3
			if (not r23) then
				K[10] = 0
			end
			if r23 then
				r3 = (r12 * D[10][2])
				r18 = r3
			else
				r18 = 0
			end
			K[8] = r18
			if (not r23) then
				K[8] = 0
			end
			if r23 then
				r18 = (r12 * D[9][2])
				r12 = r18
			else
				r12 = 0
			end
			K[7] = r12
			if (not r23) then
				K[7] = 0
			end
			if r26 then
				r23 = (r19 * D[10][3])
				r15 = r23
			end
			K[22] = r15
			if r26 then
				r15 = (r19 * D[8][3])
				r9 = r15
			end
			K[24] = r9
			if r26 then
				r9 = (r19 * D[9][3])
				r19 = r9
			else
				r19 = 0
			end
			K[18] = r19
			if (not r26) then
				K[24] = 0
			end
			if (not r26) then
				K[18] = 0
			end
			if (not r26) then
				K[22] = 0
			end
			K[16] = (r13 + D[5][4])
			K[23] = (r16 + D[4][4])
			K[17] = (r37 + D[6][4])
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
			r4 = 0
			r3 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = (K[28] * r7)
			r7 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[20] * r5)
			r5 = (K[29] * r7)
			r7 = (K[14] * r6)
			r9 = fma(K[27], r5, r7)
			r7 = (K[9] * r6)
			r10 = (K[11] * r6)
			r11 = (0.0 * r6)
			r6 = fma(K[15], r5, r7)
			r7 = (0.0 - r5)
			r12 = fma(K[30], r7, r10)
			r10 = fma(0.0, r5, r11)
			r5 = fma(K[25], r8, r9)
			r9 = fma(K[13], r8, r6)
			r6 = fma(K[12], r8, r12)
			r12 = fma(0.0, r8, r10)
			r10 = (0.0 + r5)
			r5 = (r10 * K[26])
			r8 = (0.0 + r9)
			r9 = (r10 * K[19])
			r11 = (r10 * K[21])
			r10 = fma(r8, K[10], r5)
			r5 = fma(r8, K[8], r9)
			r9 = fma(r8, K[7], r11)
			r8 = (0.0 + r6)
			r6 = fma(r8, K[24], r10)
			r10 = fma(r8, K[18], r9)
			r9 = fma(r8, K[22], r5)
			r5 = (r12 + 1.0)
			r12 = fma(K[23], r5, r6)
			r6 = fma(K[17], r5, r9)
			r9 = fma(K[16], r5, r10)
			r5 = (r12 * W[9][1])
			r10 = (r12 * W[10][1])
			r8 = fma(r9, W[9][2], r5)
			r5 = (r12 * W[8][1])
			r11 = fma(r6, W[9][3], r8)
			r8 = (r12 * W[11][1])
			r12 = fma(r9, W[8][2], r5)
			r5 = fma(r9, W[10][2], r10)
			r10 = fma(r9, W[11][2], r8)
			r9 = fma(r6, W[8][3], r12)
			r12 = (r11 + W[9][4])
			r11 = fma(r6, W[10][3], r5)
			r5 = fma(r6, W[11][3], r10)
			r10 = (r9 + W[8][4])
			r9 = (r11 + W[10][4])
			r11 = (r5 + W[11][4])
			r2 = r10
			r4 = r12
			r1 = r9
			r3 = r11
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

