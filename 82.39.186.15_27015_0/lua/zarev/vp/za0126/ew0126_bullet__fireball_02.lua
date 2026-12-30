-- oink.industries
-- lua source: lua/zarev/vp/za0126/ew0126_bullet__fireball_02.lua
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
		r3 = r1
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
			r2 = A.RandomAttr[3]
			r5 = A.RandomAttr[2]
			r6 = A.ScaleAttr[4]
			r7 = A.ScaleAttr[1]
			r8 = A.ScaleAttr[2]
			r9 = A.ScaleAttr[3]
			r10 = mn(0.0, r4)
			r11 = (r10 + (-0.0))
			r10 = clamp(r11, 0.0, 1.0)
			r11 = (r10 + r7)
			r7 = (D[9][1] * D[9][1])
			r10 = (r9 * 1)
			r9 = (D[8][1] * D[8][1])
			r12 = (r8 * 1)
			r8 = fma(D[9][2], D[9][2], r7)
			r7 = fma(D[8][2], D[8][2], r9)
			r9 = (D[10][1] * D[10][1])
			r13 = fma(D[10][2], D[10][2], r9)
			r9 = (r5 + r2)
			r14 = (r4 + r5)
			r15 = (r4 + r2)
			r16 = fma(r9, 0.5, (-0.5))
			r9 = (r5 * 2.0)
			r17 = fma(D[9][3], D[9][3], r8)
			r8 = floor(r9)
			r9 = fma(r14, 0.5, (-0.5))
			r14 = fma(r15, 0.5, (-0.5))
			r15 = (r4 * 2.0)
			r18 = floor(r15)
			K[7] = (r10 * D[3][4])
			r10 = (r16 * 0)
			r16 = (r2 * 2.0)
			r15 = floor(r16)
			r16 = fma(D[8][3], D[8][3], r7)
			r7 = fma(r10, 2.0, 0)
			r10 = (r9 * 0)
			r9 = (r8 < 0.0)
			r19 = (r9 and 1.0 or 0.0)
			r9 = fma(D[10][3], D[10][3], r13)
			r13 = r16
			r20 = r9
			r21 = fma(r10, 2.0, 0)
			r10 = sqrt(r16)
			r22 = (r8 > 0.0)
			r8 = (r22 and 1.0 or 0.0)
			r22 = (r18 < 0.0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = (r18 > 0.0)
			r18 = (r22 and 1.0 or 0.0)
			r22 = (0.0 - r19)
			r19 = (r22 + r8)
			r8 = (r15 < 0.0)
			r22 = (r8 and 1.0 or 0.0)
			r8 = sqrt(r9)
			r24 = (r15 > 0.0)
			r15 = (r24 and 1.0 or 0.0)
			r24 = (0.0 - r23)
			r23 = (r24 + r18)
			r24 = (0.0 - r22)
			r22 = (r24 + r15)
			r15 = (r10 > 0.0)
			r10 = sqrt(r17)
			r24 = (r14 * 0)
			r14 = (r10 > 0.0)
			r10 = (r8 > 0.0)
			r8 = A.InitRotateAttr[1]
			r18 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r26 = (r22 * 0)
			r22 = (r23 * 0)
			r23 = fma(r24, 2.0, 0)
			r24 = (r19 * 0)
			r19 = (r7 * r26)
			r27 = (r21 * r24)
			r28 = (r23 * r22)
			r29 = fma(r19, (-2.0), r7)
			r19 = (r26 * r18)
			r26 = fma(r27, (-2.0), r21)
			r27 = (r24 * r8)
			r24 = fma(r28, (-2.0), r23)
			r28 = (r22 * r25)
			r22 = fma(r27, (-2.0), r8)
			r27 = fma(r19, (-2.0), r18)
			r18 = (r1 + D[2][4])
			r19 = fma(r28, (-2.0), r25)
			r28 = A.LocalVecAttr[1]
			r25 = A.LocalVecAttr[2]
			r8 = A.LocalVecAttr[3]
			r23 = (r11 * 1)
			r11 = (r18 * r18)
			K[8] = (r12 * D[3][3])
			K[20] = (r23 * D[3][2])
			r23 = (r11 * 0)
			r11 = (r23 * 0.5)
			r12 = (r11 * (-1))
			r11 = (r23 * 0.5)
			r21 = (r11 * 0)
			r11 = (r23 * 0.5)
			r23 = (r11 * 0)
			r11 = (r2 + (-0.5))
			r7 = A.LocalPosAttr[1]
			r30 = A.LocalPosAttr[2]
			r31 = A.LocalPosAttr[3]
			r32 = (r4 + (-0.5))
			r4 = (r5 + (-0.5))
			r33 = fma(r11, 0, r19)
			r19 = fma(r32, 0, r22)
			r32 = fma(r4, 0, r27)
			r27 = fma(r18, r28, r23)
			r28 = fma(r18, r25, r12)
			r25 = fma(r26, r1, r19)
			r19 = fma(r24, r1, r33)
			r24 = fma(r29, r1, r32)
			r1 = fma(r18, r8, r21)
			r21 = fma(r28, r6, r30)
			r28 = fma(r27, r6, r7)
			r27 = fma(r1, r6, r31)
			r31 = fma(r5, 0, 3)
			r5 = fma(r2, 0, 0.20000000298023224)
			r2 = r31
			r31 = r5
			r5 = (r28 * D[6][1])
			r1 = cos(r19)
			r6 = (r28 * D[5][1])
			r7 = cos(r25)
			r30 = (r28 * D[4][1])
			r28 = sin(r25)
			r25 = sin(r24)
			r8 = cos(r24)
			r24 = fma(r21, D[6][2], r5)
			r5 = sin(r19)
			r19 = fma(r21, D[5][2], r6)
			r6 = fma(r21, D[4][2], r30)
			if r15 then
				r21 = rsq(r16)
				r13 = r21
			end
			r21 = fma(r27, D[6][3], r24)
			if r10 then
				r24 = rsq(r9)
				r20 = r24
			end
			r24 = fma(r27, D[5][3], r19)
			K[30] = (r1 * r7)
			K[11] = (r1 * r28)
			r19 = (r7 * r25)
			r9 = (r28 * r8)
			r16 = (r7 * r8)
			r7 = (r28 * r25)
			K[29] = (r1 * r8)
			K[28] = (r1 * r25)
			r25 = (0.0 - r19)
			K[15] = fma(r5, r9, r25)
			r25 = (0.0 - r9)
			K[16] = fma(r5, r19, r25)
			K[27] = fma(r5, r16, r7)
			K[17] = fma(r5, r7, r16)
			K[18] = (0.0 - r5)
			r5 = fma(r27, D[4][3], r6)
			if r14 then
				r27 = rsq(r17)
				r17 = r27
			else
				r17 = 0
			end
			if r15 then
				r27 = (r13 * D[9][1])
				r6 = r27
			else
				r6 = 0
			end
			K[14] = r6
			if r15 then
				r6 = (r13 * D[8][1])
				r27 = r6
			else
				r27 = 0
			end
			K[13] = r27
			if (not r15) then
				K[14] = 0
			end
			if (not r15) then
				K[13] = 0
			end
			if r15 then
				r27 = (r13 * D[10][1])
				r13 = r27
			else
				r13 = 0
			end
			K[10] = r13
			if (not r15) then
				K[10] = 0
			end
			if r14 then
				r15 = (r17 * D[8][2])
				r2 = r15
			end
			K[23] = r2
			if r14 then
				r2 = (r17 * D[9][2])
				r31 = r2
			end
			K[21] = r31
			if (not r14) then
				K[21] = 0
			end
			r31 = K[21]
			if (not r14) then
				K[23] = 0
			end
			r2 = K[23]
			if r14 then
				r15 = (r17 * D[10][2])
				r3 = r15
			end
			K[19] = r3
			if (not r14) then
				K[19] = 0
			end
			if r10 then
				r14 = (r20 * D[8][3])
				r3 = r14
			else
				r3 = 0
			end
			K[12] = r3
			if (not r10) then
				K[12] = 0
			end
			if r10 then
				r3 = (r20 * D[10][3])
				r31 = r3
			end
			K[26] = r31
			if r10 then
				r31 = (r20 * D[9][3])
				r2 = r31
			end
			K[9] = r2
			if (not r10) then
				K[26] = 0
			end
			if (not r10) then
				K[9] = 0
			end
			K[24] = (r24 + D[5][4])
			K[22] = (r21 + D[6][4])
			K[25] = (r5 + D[4][4])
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
			r8 = fma(0.5, 0.0099999997764825821, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[7] * r7)
			r7 = (K[20] * r6)
			r6 = (K[8] * r8)
			r8 = (r6 * K[18])
			r9 = fma(r7, K[29], r8)
			r8 = (r6 * K[30])
			r10 = (r6 * K[11])
			r11 = (0.0 * r6)
			r6 = fma(r7, K[15], r10)
			r10 = fma(0.0, r7, r11)
			r11 = fma(r7, K[27], r8)
			r8 = fma(K[28], r5, r9)
			r9 = fma(K[17], r5, r6)
			r6 = fma(K[16], r5, r11)
			r11 = (0.0 + r8)
			r8 = fma(0.0, r5, r10)
			r5 = (r11 * K[14])
			r10 = (r11 * K[13])
			r7 = (0.0 + r6)
			r6 = (r11 * K[10])
			r11 = fma(r7, K[21], r5)
			r5 = fma(r7, K[23], r10)
			r10 = (0.0 + r9)
			r9 = fma(r7, K[19], r6)
			r7 = fma(r10, K[12], r5)
			r5 = fma(r10, K[26], r9)
			r9 = fma(r10, K[9], r11)
			r11 = (r8 + 1.0)
			r8 = fma(K[22], r11, r5)
			r5 = fma(K[24], r11, r9)
			r9 = fma(K[25], r11, r7)
			r7 = (r9 * W[10][1])
			r11 = (r9 * W[11][1])
			r10 = (r9 * W[9][1])
			r6 = (r9 * W[8][1])
			r9 = fma(r5, W[10][2], r7)
			r7 = fma(r5, W[11][2], r11)
			r11 = fma(r5, W[9][2], r10)
			r10 = fma(r5, W[8][2], r6)
			r5 = fma(r8, W[10][3], r9)
			r9 = fma(r8, W[11][3], r7)
			r7 = fma(r8, W[9][3], r11)
			r11 = fma(r8, W[8][3], r10)
			r10 = (r5 + W[10][4])
			r5 = (r9 + W[11][4])
			r9 = (r7 + W[9][4])
			r7 = (r11 + W[8][4])
			r3 = r7
			r2 = r9
			r1 = r10
			r4 = r5
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

