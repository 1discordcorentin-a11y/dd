-- oink.industries
-- lua source: lua/zarev/vp/za0413/ew0413_bullet__bird_add.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28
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
			r2 = A.RandomAttr[1]
			r3 = A.RandomAttr[3]
			r4 = A.RandomAttr[2]
			r5 = (D[9][1] * D[9][1])
			r6 = (D[8][1] * D[8][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[8][2], D[8][2], r6)
			r6 = (D[10][1] * D[10][1])
			r8 = fma(D[10][2], D[10][2], r6)
			r6 = (r2 + r3)
			r9 = (r2 + r4)
			r10 = (r4 + r3)
			r11 = fma(r6, 0.5, (-0.5))
			r6 = fma(r9, 0.5, (-0.5))
			r9 = fma(r10, 0.5, (-0.5))
			r10 = A.ScaleAttr[1]
			r12 = A.ScaleAttr[2]
			r13 = A.ScaleAttr[3]
			r14 = (r6 * 0)
			r6 = (r3 * 2.0)
			r15 = floor(r6)
			r6 = (r4 * 2.0)
			r16 = floor(r6)
			r6 = fma(D[8][3], D[8][3], r5)
			r5 = mn(0.0, r2)
			r17 = fma(D[9][3], D[9][3], r7)
			r7 = (r13 * 1)
			r13 = (r12 * 1)
			r12 = (r2 * 2.0)
			r18 = (r5 + (-0.0))
			r5 = clamp(r18, 0.0, 1.0)
			r18 = floor(r12)
			K[9] = (r13 * D[3][3])
			r13 = (r15 < 0.0)
			r12 = (r13 and 1.0 or 0.0)
			K[12] = (r7 * D[3][4])
			r7 = (r15 > 0.0)
			r15 = (r7 and 1.0 or 0.0)
			r7 = fma(r14, 2.0, 0)
			r14 = sqrt(r6)
			r13 = (r16 < 0.0)
			r19 = (r13 and 1.0 or 0.0)
			r13 = (r5 + r10)
			r5 = (r16 > 0.0)
			r16 = (r5 and 1.0 or 0.0)
			r5 = (0.0 - r12)
			r12 = (r5 + r15)
			r5 = (0.0 - r19)
			r19 = (r5 + r16)
			K[18] = r6
			r5 = r17
			r16 = (r9 * 0)
			r9 = (r11 * 0)
			r11 = (r18 < 0.0)
			r15 = (r11 and 1.0 or 0.0)
			r11 = (r18 > 0.0)
			r18 = (r11 and 1.0 or 0.0)
			r11 = sqrt(r17)
			r10 = fma(r16, 2.0, 0)
			r16 = (0.0 - r15)
			r15 = (r16 + r18)
			r16 = fma(r9, 2.0, 0)
			r9 = fma(D[10][3], D[10][3], r8)
			r8 = sqrt(r9)
			r18 = (r14 > 0.0)
			K[10] = (r11 > 0.0)
			r11 = (r13 * 1)
			K[22] = (r8 > 0.0)
			r8 = (r19 * 0)
			K[26] = (r11 * D[3][2])
			r11 = (r12 * 0)
			r12 = A.InitRotateAttr[1]
			r19 = A.InitRotateAttr[2]
			r13 = A.InitRotateAttr[3]
			r14 = (r1 + D[2][4])
			r20 = (r15 * 0)
			r15 = (r7 * r8)
			r21 = (r10 * r11)
			r22 = fma(r15, (-2.0), r7)
			r15 = (r16 * r20)
			r7 = fma(r21, (-2.0), r10)
			r10 = (r8 * r12)
			r8 = A.ScaleAttr[4]
			r21 = fma(r15, (-2.0), r16)
			r15 = fma(r10, (-2.0), r12)
			r12 = A.LocalVecAttr[1]
			r10 = A.LocalVecAttr[2]
			r16 = A.LocalVecAttr[3]
			r23 = (r14 * r14)
			r24 = (r11 * r19)
			r11 = (r20 * r13)
			r20 = (r23 * 0)
			r23 = fma(r24, (-2.0), r19)
			r24 = (r20 * 0.5)
			r19 = (r24 * (-1))
			r24 = (r20 * 0.5)
			r25 = (r24 * 0)
			r24 = fma(r11, (-2.0), r13)
			r11 = (r20 * 0.5)
			r20 = (r11 * 0)
			r11 = (r2 + (-0.5))
			r13 = A.LocalPosAttr[1]
			r26 = A.LocalPosAttr[2]
			r27 = A.LocalPosAttr[3]
			r28 = (r4 + (-0.5))
			r4 = fma(r11, 0, r15)
			r15 = fma(r14, r10, r19)
			r19 = fma(r28, 0, r23)
			r28 = fma(r14, r12, r20)
			r12 = (r3 + (-0.5))
			r20 = fma(r14, r16, r25)
			r14 = fma(r22, r1, r4)
			r4 = fma(r7, r1, r19)
			r7 = fma(r12, 0, r24)
			r24 = fma(r15, r8, r26)
			r15 = fma(r28, r8, r13)
			r13 = fma(r21, r1, r7)
			r7 = fma(r20, r8, r27)
			r8 = cos(r13)
			r20 = (r15 * D[4][1])
			r27 = sin(r13)
			r13 = sin(r14)
			r1 = (r15 * D[6][1])
			r21 = cos(r14)
			r14 = (r15 * D[5][1])
			r15 = cos(r4)
			r28 = sin(r4)
			r4 = fma(r24, D[4][2], r20)
			r20 = fma(r24, D[6][2], r1)
			r1 = fma(r24, D[5][2], r14)
			if r18 then
				r24 = rsq(r6)
				K[18] = r24
			end
			r24 = fma(r7, D[4][3], r4)
			r4 = (r2 * 1)
			K[24] = (r8 * r13)
			K[8] = (r8 * r21)
			r2 = (r13 * r15)
			r6 = (r13 * r28)
			r13 = (r21 * r28)
			r14 = (r21 * r15)
			K[29] = (r8 * r28)
			r28 = fma(r7, D[6][3], r20)
			K[11] = fma(r27, r14, r6)
			K[30] = fma(r27, r6, r14)
			r14 = fma(r7, D[5][3], r1)
			K[25] = (r8 * r15)
			r15 = (0.0 - r13)
			K[13] = fma(r27, r2, r15)
			r15 = (0.0 - r2)
			K[15] = fma(r27, r13, r15)
			K[27] = (0.0 - r27)
			r27 = (r3 * 1)
			r3 = fma(r4, (-2.0), 1)
			K[32] = fma(r27, (-2.0), 1)
			r27 = r3
			if K[10] then
				K[28] = rsq(r17)
			end
			if r18 then
				r17 = (K[18] * D[10][1])
				r3 = r17
			else
				r3 = 0
			end
			K[16] = r3
			if r18 then
				r3 = (K[18] * D[9][1])
				r27 = r3
			end
			K[14] = r27
			if r18 then
				r27 = (K[18] * D[8][1])
				r5 = r27
			end
			K[23] = r5
			if (not r18) then
				K[16] = 0
			end
			if (not r18) then
				K[14] = 0
			end
			if (not r18) then
				K[23] = 0
			end
			if K[22] then
				r18 = rsq(r9)
				r9 = r18
			else
				r9 = 0
			end
			if K[22] then
				K[21] = (r9 * D[10][3])
			end
			if K[22] then
				K[20] = (r9 * D[8][3])
			end
			if K[22] then
				K[19] = (r9 * D[9][3])
			end
			K[7] = (r14 + D[5][4])
			K[31] = (r24 + D[4][4])
			K[17] = (r28 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16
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
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[12] * r7)
			r7 = (K[9] * r5)
			r5 = (K[26] * r8)
			r8 = nx
			r9 = ny
			r10 = (r7 * K[27])
			r11 = nz
			r12 = (r7 * K[8])
			r13 = (K[8] * r9)
			r9 = (r7 * K[24])
			r14 = (0.0 * r7)
			r7 = fma(r5, K[25], r10)
			r10 = fma(r5, K[11], r12)
			r12 = fma(K[11], r8, r13)
			r13 = fma(r5, K[13], r9)
			r9 = fma(0.0, r5, r14)
			r5 = fma(K[29], r6, r7)
			r7 = fma(0.0, r6, r9)
			r9 = fma(K[15], r6, r10)
			r10 = fma(K[30], r6, r13)
			r6 = fma(K[15], r11, r12)
			r12 = r11
			r11 = K[32]
			r13 = K[18]
			r14 = r6
			if K[10] then
				r12 = K[28]
			end
			r6 = r12
			r8 = (0.0 + r5)
			r5 = r8
			if K[10] then
				r15 = (r12 * D[10][2])
				r11 = r15
			end
			r15 = r11
			if K[10] then
				r11 = (r12 * D[9][2])
				r13 = r11
			end
			r11 = r13
			if K[10] then
				r13 = (r12 * D[8][2])
				r6 = r13
			end
			r13 = r6
			if (not K[10]) then
				r15 = 0
			end
			if (not K[10]) then
				r11 = 0
			end
			if (not K[10]) then
				r13 = 0
			end
			r6 = (0.0 + r9)
			r9 = (r8 * K[16])
			r12 = (r8 * K[23])
			r16 = (r8 * K[14])
			r8 = fma(r6, r15, r9)
			r15 = fma(r6, r13, r12)
			r13 = fma(r6, r11, r16)
			r16 = r12
			if K[22] then
				r16 = K[21]
			end
			r12 = r16
			if K[22] then
				r14 = K[20]
			end
			r16 = r14
			if (not K[22]) then
				r12 = 0
			end
			if (not K[22]) then
				r16 = 0
			end
			if K[22] then
				r5 = K[19]
			end
			r14 = r5
			if (not K[22]) then
				r14 = 0
			end
			r5 = (0.0 + r10)
			r10 = fma(r5, r14, r13)
			r14 = (r7 + 1.0)
			r7 = fma(r5, r16, r15)
			r16 = fma(K[7], r14, r10)
			r10 = fma(r5, r12, r8)
			r12 = fma(K[31], r14, r7)
			r7 = fma(K[17], r14, r10)
			r10 = (r12 * W[9][1])
			r14 = (r12 * W[8][1])
			r8 = (r12 * W[11][1])
			r5 = (r12 * W[10][1])
			r12 = fma(r16, W[9][2], r10)
			r10 = fma(r16, W[8][2], r14)
			r14 = fma(r16, W[11][2], r8)
			r8 = fma(r16, W[10][2], r5)
			r5 = fma(r7, W[9][3], r12)
			r12 = fma(r7, W[8][3], r10)
			r10 = fma(r7, W[11][3], r14)
			r14 = fma(r7, W[10][3], r8)
			r7 = (r5 + W[9][4])
			r5 = (r12 + W[8][4])
			r12 = (r14 + W[10][4])
			r14 = (r10 + W[11][4])
			r4 = r5
			r2 = r7
			r1 = r12
			r3 = r14
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

