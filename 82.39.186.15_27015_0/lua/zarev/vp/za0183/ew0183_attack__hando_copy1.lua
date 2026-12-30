-- oink.industries
-- lua source: lua/zarev/vp/za0183/ew0183_attack__hando_copy1.lua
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
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32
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
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.RandomAttr[3]
			r2 = A.LocalPosAttr[1]
			r7 = A.LocalPosAttr[2]
			r8 = A.LocalPosAttr[3]
			r9 = A.RandomAttr[2]
			r10 = (r4 * 2.0)
			r11 = floor(r10)
			r10 = (r4 + r5)
			r12 = (r2 * D[6][1])
			r13 = (r2 * D[4][1])
			r14 = (r2 * D[5][1])
			r2 = fma(r10, 0.5, (-0.5))
			r10 = (r4 + r9)
			r15 = fma(r7, D[6][2], r12)
			r12 = fma(r7, D[4][2], r13)
			r13 = fma(r7, D[5][2], r14)
			r7 = (r9 + r5)
			r14 = fma(r10, 0.5, (-0.5))
			r10 = fma(r7, 0.5, (-0.5))
			r7 = (r5 * 2.0)
			r16 = floor(r7)
			r7 = (r11 < 0.0)
			r17 = (r7 and 1.0 or 0.0)
			r7 = (r11 > 0.0)
			r11 = (r7 and 1.0 or 0.0)
			r7 = fma(r8, D[6][3], r15)
			r15 = fma(r8, D[4][3], r12)
			r12 = fma(r8, D[5][3], r13)
			r8 = (r3 + (-0.10999999940395355))
			r13 = (r9 * 2.0)
			r18 = floor(r13)
			r13 = fma((-0.049999997671693518), r8, 0.014999999664723873)
			r19 = fma((-0.049999997671693518), r8, 0.014999999664723873)
			r20 = fma((-0.049999997671693518), r8, 0.014999999664723873)
			r8 = (r16 < 0.0)
			r21 = (r8 and 1.0 or 0.0)
			r8 = (r16 > 0.0)
			r16 = (r8 and 1.0 or 0.0)
			r8 = (r3 >= 0)
			r22 = (r8 and 1.0 or 0.0)
			r8 = (0.0 - r21)
			r21 = (r8 + r16)
			r16 = (r3 >= 0.10999999940395355)
			r8 = (r16 and 1.0 or 0.0)
			r16 = (r3 + 0)
			r23 = fma(r22, (-0.004999999888241291), 0.004999999888241291)
			r24 = (0.0 - r17)
			r17 = (r24 + r11)
			r24 = fma(r22, (-0.004999999888241291), 0.004999999888241291)
			r11 = (r18 < 0.0)
			r25 = (r11 and 1.0 or 0.0)
			r11 = fma(r22, (-0.004999999888241291), 0.004999999888241291)
			r26 = (r2 * 0)
			r2 = (0.0 - r22)
			r27 = fma(r8, r2, r22)
			r2 = A.InitRotateAttr[1]
			r22 = A.InitRotateAttr[2]
			r28 = A.InitRotateAttr[3]
			r29 = fma(0.090909089369714743, r16, 0.004999999888241291)
			r30 = fma(0.090909089369714743, r16, 0.004999999888241291)
			r31 = fma(0.090909089369714743, r16, 0.004999999888241291)
			K[16] = (r15 + D[4][4])
			r15 = (r18 > 0.0)
			r18 = (r15 and 1.0 or 0.0)
			r15 = (r3 + (-0.18999999761581421))
			r16 = (r3 >= 0.18999999761581421)
			r32 = (r16 and 1.0 or 0.0)
			r16 = (r21 * 0)
			r21 = fma(r29, r27, r23)
			r29 = fma(r30, r27, r24)
			r30 = (0.0 - r25)
			r25 = (r30 + r18)
			r18 = fma(r31, r27, r11)
			r11 = (0.0 - r32)
			r27 = fma(r8, r11, r8)
			r8 = (r17 * 0)
			r17 = (r3 >= 0.41999998688697815)
			r3 = (r17 and 1.0 or 0.0)
			K[15] = (r12 + D[5][4])
			r12 = (0.0 - K[16])
			r17 = (r12 + W[17][1])
			r12 = fma(0, r15, 0.010999999940395355)
			r11 = fma(0, r15, 0.010999999940395355)
			r31 = fma(0, r15, 0.010999999940395355)
			r15 = (r25 * 0)
			r25 = fma(r13, r27, r21)
			r13 = (0.0 - r3)
			r21 = fma(r32, r13, r32)
			r32 = fma(r19, r27, r29)
			r19 = fma(r20, r27, r18)
			K[14] = (r7 + D[6][4])
			r7 = (0.0 - K[15])
			r20 = (r7 + W[17][2])
			r7 = (r17 * r17)
			r18 = (r14 * 0)
			r14 = fma(r12, r21, r25)
			r12 = fma(r11, r21, r32)
			r11 = fma(r31, r21, r19)
			r31 = (0.0 - K[14])
			r21 = (r31 + W[17][3])
			r31 = fma(r20, r20, r7)
			r7 = (r10 * 0)
			r10 = fma(r18, 2.0, 0)
			r18 = (r8 * r28)
			r19 = (r15 * r2)
			r32 = (r16 * r22)
			r25 = fma(r21, r21, r31)
			r31 = fma(r7, 2.0, 0)
			r7 = rsq(r25)
			r25 = fma(r26, 2.0, 0)
			r26 = fma(r18, (-2.0), r28)
			r18 = (r10 * r15)
			r15 = fma(r19, (-2.0), r2)
			r2 = A.ScaleAttr[2]
			r19 = (r4 + (-0.5))
			r4 = (r5 + (-0.5))
			r5 = (r25 * r8)
			r8 = fma(r18, (-2.0), r10)
			r18 = fma(r19, 0, r15)
			r15 = fma(r3, 0.010999999940395355, r14)
			r14 = fma(r32, (-2.0), r22)
			r32 = A.ScaleAttr[3]
			r22 = fma(r5, (-2.0), r25)
			r25 = fma(r4, 0.087266460061073303, r26)
			r26 = fma(r3, 0.010999999940395355, r12)
			r12 = fma(r3, 0.010999999940395355, r11)
			K[19] = (r21 * r7)
			r21 = (r6 * r15)
			r6 = (r31 * r16)
			r16 = (r9 + (-0.5))
			r9 = fma(r22, r1, r25)
			K[21] = (r17 * r7)
			K[9] = (r20 * r7)
			r20 = (0.0 - W[1][2])
			r7 = (K[19] * r20)
			K[25] = (r21 * D[3][2])
			r21 = fma(r6, (-2.0), r31)
			r31 = fma(r16, 0, r14)
			r14 = (0.0 - W[1][3])
			r16 = (K[21] * r14)
			r14 = fma(r8, r1, r18)
			r8 = (0.0 - W[1][3])
			r18 = (0.0 - r7)
			r7 = fma(K[9], r8, r18)
			r18 = (0.0 - W[1][1])
			r8 = (K[9] * r18)
			r18 = (r26 * r2)
			r2 = fma(r21, r1, r31)
			r31 = (0.0 - W[1][1])
			r21 = (0.0 - r16)
			r16 = fma(K[19], r31, r21)
			r21 = (r7 * r7)
			r31 = cos(r9)
			r1 = (r12 * r32)
			r12 = cos(r14)
			r32 = sin(r14)
			r14 = (0.0 - W[1][2])
			r26 = (0.0 - r8)
			r8 = fma(K[21], r14, r26)
			r14 = sin(r2)
			r26 = fma(r16, r16, r21)
			r21 = cos(r2)
			K[10] = (r18 * D[3][3])
			r18 = sin(r9)
			K[18] = (r1 * D[3][4])
			r1 = fma(r8, r8, r26)
			r26 = rsq(r1)
			K[12] = (r31 * r12)
			K[26] = (r32 * r31)
			r1 = (r32 * r14)
			r9 = (r12 * r21)
			K[23] = (r31 * r21)
			K[22] = (0.0 - r18)
			r2 = (r12 * r14)
			r12 = (r32 * r21)
			K[8] = fma(r18, r9, r1)
			K[7] = (r31 * r14)
			K[30] = (r16 * r26)
			r16 = (0.0 - r12)
			K[28] = fma(r18, r2, r16)
			K[27] = (r8 * r26)
			r8 = (0.0 - r2)
			K[11] = fma(r18, r12, r8)
			K[29] = (r7 * r26)
			r7 = (K[19] * K[30])
			r26 = (K[21] * K[27])
			K[17] = fma(r18, r1, r9)
			r1 = (0.0 - r7)
			K[13] = fma(K[9], K[27], r1)
			r1 = (K[9] * K[29])
			r7 = (0.0 - r26)
			K[24] = fma(K[19], K[29], r7)
			r7 = (0.0 - r1)
			K[20] = fma(K[21], K[30], r7)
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
			r3 = 0
			r2 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[25] * r8)
			r8 = (K[10] * r5)
			r5 = (K[18] * r7)
			r7 = (r8 * K[22])
			r9 = (r8 * K[12])
			r10 = fma(r6, K[23], r7)
			r7 = fma(r6, K[8], r9)
			r9 = (r8 * K[26])
			r8 = fma(K[7], r5, r10)
			r10 = fma(K[28], r5, r7)
			r7 = fma(r6, K[11], r9)
			r9 = (K[29] * r8)
			r6 = (K[30] * r8)
			r11 = fma(K[17], r5, r7)
			r7 = (K[27] * r8)
			r8 = fma(K[13], r10, r9)
			r9 = fma(K[24], r10, r6)
			r6 = fma(K[21], r11, r8)
			r8 = fma(K[20], r10, r7)
			r7 = fma(K[9], r11, r9)
			r9 = (0.0 + r6)
			r6 = fma(K[19], r11, r8)
			r11 = (0.0 + r7)
			r7 = (K[16] + r9)
			r9 = (0.0 + r6)
			r6 = (K[15] + r11)
			r11 = (r7 * W[0][1])
			r8 = (K[14] + r9)
			r9 = (r7 * W[1][1])
			r10 = (r7 * W[2][1])
			r5 = fma(r6, W[0][2], r11)
			r11 = (r7 * W[3][1])
			r12 = fma(r6, W[1][2], r9)
			r9 = fma(r6, W[2][2], r10)
			r10 = fma(r8, W[0][3], r5)
			r5 = fma(r8, W[1][3], r12)
			r12 = fma(r8, W[2][3], r9)
			r9 = (r10 + W[0][4])
			r10 = fma(r6, W[3][2], r11)
			r11 = (r5 + W[1][4])
			r5 = (r12 + W[2][4])
			r12 = (r9 * W[7][1])
			r13 = fma(r8, W[3][3], r10)
			r10 = (r9 * W[6][1])
			r9 = (r5 + 0.20000000298023224)
			r5 = fma(r11, W[7][2], r12)
			r12 = (r7 * W[11][1])
			r14 = (r13 + W[3][4])
			r13 = fma(r11, W[6][2], r10)
			r10 = fma(r9, W[7][3], r5)
			r5 = (r7 * W[9][1])
			r11 = (r7 * W[8][1])
			r7 = fma(r9, W[6][3], r13)
			r13 = fma(r14, W[7][4], r10)
			r10 = (1.0 / r13)
			r13 = fma(r6, W[11][2], r12)
			r12 = fma(r6, W[9][2], r5)
			r5 = fma(r6, W[8][2], r11)
			r6 = fma(r14, W[6][4], r7)
			r14 = fma(r8, W[11][3], r13)
			r13 = fma(r8, W[9][3], r12)
			r12 = fma(r8, W[8][3], r5)
			r5 = (r6 * r10)
			r10 = (r14 + W[11][4])
			r2 = r10
			r14 = (r13 + W[9][4])
			r13 = (r12 + W[8][4])
			r3 = r14
			r14 = (r5 * r10)
			r4 = r13
			r1 = r14
		end
	end
	return r4, r3, r1, r2
end
return {pre = pre, vert = vert}

