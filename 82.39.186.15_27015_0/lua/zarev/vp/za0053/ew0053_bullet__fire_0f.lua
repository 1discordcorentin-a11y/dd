-- oink.industries
-- lua source: lua/zarev/vp/za0053/ew0053_bullet__fire_0f.lua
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
			r3 = A.ScaleAttr[1]
			r4 = A.ScaleAttr[2]
			r5 = A.ScaleAttr[3]
			r6 = A.RandomAttr[2]
			r7 = A.RandomAttr[3]
			r8 = (r2 * 2.0)
			r9 = mn(0.0, r2)
			r10 = floor(r8)
			r8 = (r5 * 3)
			r5 = (r4 * 3)
			r4 = (r9 + (-0.0))
			r9 = clamp(r4, 0.0, 1.0)
			r4 = (r2 + r6)
			r11 = (D[8][1] * D[8][1])
			r12 = (r6 + r7)
			r13 = (r2 + r7)
			r14 = (r9 + r3)
			r9 = (r6 * 2.0)
			r3 = (r7 * 2.0)
			r15 = floor(r9)
			r9 = floor(r3)
			r3 = fma(r4, 0.5, (-0.5))
			r4 = fma(r12, 0.5, (-0.5))
			r12 = fma(r13, 0.5, (-0.5))
			r13 = (r1 * (-0.029146317580716615))
			r16 = (r3 * 0)
			r3 = (r12 * 0)
			r12 = (r4 * 0)
			r4 = (D[9][1] * D[9][1])
			r17 = (r15 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = (D[10][1] * D[10][1])
			r19 = (r15 > 0.0)
			r15 = (r19 and 1.0 or 0.0)
			r19 = fma(r16, 2.0, 0)
			r16 = fma(D[9][2], D[9][2], r4)
			r4 = (r9 < 0.0)
			r20 = (r4 and 1.0 or 0.0)
			r4 = (0.0 - r18)
			r18 = (r4 + r15)
			r4 = (r9 > 0.0)
			r9 = (r4 and 1.0 or 0.0)
			r4 = A.InitRotateAttr[1]
			r15 = A.InitRotateAttr[2]
			r21 = A.InitRotateAttr[3]
			r22 = fma(D[8][2], D[8][2], r11)
			r11 = (r10 < 0.0)
			r23 = (r11 and 1.0 or 0.0)
			r11 = (r10 > 0.0)
			r10 = (r11 and 1.0 or 0.0)
			r11 = (0.0 - r20)
			r20 = (r11 + r9)
			r9 = (r18 * 0)
			r18 = fma(r12, 2.0, 0)
			r12 = exp2(r13)
			r13 = (0.0 - r23)
			r23 = (r13 + r10)
			r13 = fma(r3, 2.0, 0.034906584769487381)
			r3 = (r20 * 0)
			r20 = fma(D[8][3], D[8][3], r22)
			r22 = sqrt(r20)
			r10 = (r23 * 0)
			r23 = fma(D[9][3], D[9][3], r16)
			r16 = (r19 * r9)
			r11 = (r9 * r4)
			r9 = (r18 * r3)
			r24 = (r3 * r15)
			r3 = (r13 * r10)
			r25 = (r10 * r21)
			K[10] = (r5 * D[3][3])
			r5 = fma(r11, (-2.0), r4)
			r11 = (r2 + (-0.5))
			r2 = fma(r24, (-2.0), r15)
			r15 = r20
			r24 = r23
			r4 = fma(r25, (-2.0), r21)
			r21 = (r7 + (-0.5))
			r7 = fma(r12, (-50.000047683761295), 50.000047683761295)
			r12 = fma(r16, (-2.0), r19)
			r19 = A.ScaleAttr[4]
			r16 = fma(r3, (-2.0), r13)
			r13 = (r6 + (-0.5))
			r6 = fma(r11, 0, r5)
			r11 = fma(r21, 6.2831854820251465, r4)
			r21 = fma(r9, (-2.0), r18)
			r9 = fma(D[10][2], D[10][2], r17)
			r17 = fma(r13, 0, r2)
			r2 = fma(r12, r7, r6)
			r12 = fma(r16, r7, r11)
			r16 = fma(D[10][3], D[10][3], r9)
			r9 = sqrt(r23)
			r11 = (r1 + D[2][4])
			r1 = sqrt(r16)
			r6 = fma(r21, r7, r17)
			r17 = A.LocalVecAttr[1]
			r7 = A.LocalVecAttr[2]
			r21 = A.LocalVecAttr[3]
			r13 = (r14 * 3)
			r14 = cos(r2)
			r18 = sin(r2)
			K[28] = (r8 * D[3][4])
			r8 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r4 = A.LocalPosAttr[3]
			r5 = cos(r12)
			r3 = (r22 > 0.0)
			r22 = sin(r12)
			r12 = sin(r6)
			K[30] = (r9 > 0.0)
			r9 = cos(r6)
			K[29] = (r13 * D[3][2])
			K[31] = (r1 > 0.0)
			r1 = (r18 * r5)
			r13 = (r14 * r5)
			r6 = (r14 * r22)
			r25 = (r22 * r18)
			r10 = (0.0 - r6)
			K[11] = fma(r12, r1, r10)
			r10 = ((-1/0) * r11)
			r26 = exp2(r10)
			r10 = fma((-0), r26, 0)
			r26 = (0.0 - r10)
			r10 = (r26 + r11)
			r26 = (r10 * 1)
			r10 = (r26 * 0)
			r26 = (r10 * 0)
			r27 = (r10 * (-1))
			r28 = (r10 * 0)
			r10 = ((-1/0) * r11)
			r11 = exp2(r10)
			r10 = fma(r11, (-1), 1)
			r11 = fma(r10, r17, r26)
			r26 = r10
			if r3 then
				r17 = rsq(r20)
				r15 = r17
			end
			K[9] = (r9 * r5)
			r5 = r15
			if K[30] then
				r17 = rsq(r23)
				r24 = r17
			end
			K[27] = fma(r12, r25, r13)
			r17 = fma(r10, r7, r27)
			K[15] = (r9 * r22)
			K[16] = fma(r12, r13, r25)
			K[17] = (r9 * r18)
			r18 = (0.0 - r1)
			K[22] = fma(r12, r6, r18)
			r18 = K[27]
			r6 = r24
			if (not r3) then
				r18 = 0
			end
			r1 = fma(r10, r21, r28)
			K[12] = r18
			if K[31] then
				r18 = rsq(r16)
				r26 = r18
			end
			if r3 then
				r18 = (r15 * D[8][1])
				K[12] = r18
			end
			K[7] = (r9 * r14)
			r14 = fma(r11, r19, r8)
			K[21] = (0.0 - r12)
			r12 = K[12]
			if K[30] then
				K[26] = (r24 * D[8][2])
			end
			if r3 then
				r8 = (r15 * D[10][1])
				r12 = r8
			end
			K[20] = r12
			if r3 then
				r12 = (r15 * D[9][1])
				r5 = r12
			end
			K[14] = r5
			if (not r3) then
				K[14] = 0
			end
			r5 = fma(r17, r19, r2)
			r2 = (r14 * D[6][1])
			r17 = (r14 * D[5][1])
			r12 = (r14 * D[4][1])
			r14 = fma(r1, r19, r4)
			if K[31] then
				K[23] = (r26 * D[8][3])
			end
			r19 = fma(r5, D[6][2], r2)
			r2 = fma(r5, D[5][2], r17)
			r17 = fma(r5, D[4][2], r12)
			if (not r3) then
				K[20] = 0
			end
			if K[30] then
				K[18] = (r24 * D[9][2])
			end
			r3 = fma(r14, D[4][3], r17)
			if K[30] then
				K[8] = (r24 * D[10][2])
			end
			if K[31] then
				r24 = (r26 * D[9][3])
				r6 = r24
			end
			K[19] = r6
			if (not K[31]) then
				K[19] = 0
			end
			r6 = fma(r14, D[5][3], r2)
			K[24] = (r3 + D[4][4])
			if K[31] then
				K[25] = (r26 * D[10][3])
			end
			r26 = fma(r14, D[6][3], r19)
			K[32] = (r6 + D[5][4])
			K[13] = (r26 + D[6][4])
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
			r8 = fma(0.5, (-1), r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[10] * r8)
			r8 = (K[28] * r7)
			r7 = r8
			r9 = (K[29] * r6)
			r6 = r9
			r10 = (r5 * K[11])
			r11 = (r5 * K[27])
			r12 = fma(r9, K[9], r10)
			r10 = (r5 * K[17])
			r13 = fma(r9, K[15], r11)
			r11 = fma(K[16], r8, r12)
			r12 = r13
			r14 = fma(r9, K[21], r10)
			r10 = fma(K[22], r8, r13)
			r13 = (0.0 + r11)
			if K[30] then
				r12 = K[26]
			end
			r11 = r12
			if (not K[30]) then
				r11 = 0
			end
			r12 = (0.0 * r5)
			r5 = fma(K[7], r8, r14)
			r14 = (0.0 + r10)
			r10 = (r13 * K[12])
			r15 = r11
			r16 = fma(0.0, r9, r12)
			r9 = fma(r14, r11, r10)
			r11 = (r13 * K[14])
			if K[31] then
				r6 = K[23]
			end
			r10 = r6
			if (not K[31]) then
				r10 = 0
			end
			r6 = (0.0 + r5)
			r5 = fma(0.0, r8, r16)
			if K[30] then
				r7 = K[18]
			end
			r16 = r7
			if (not K[30]) then
				r16 = 0
			end
			r7 = fma(r6, r10, r9)
			r9 = r16
			if K[30] then
				r15 = K[8]
			end
			r10 = (r13 * K[20])
			r13 = r15
			r15 = fma(r14, r16, r11)
			if (not K[30]) then
				r13 = 0
			end
			r16 = (r5 + 1.0)
			if K[31] then
				r9 = K[25]
			end
			r5 = fma(r14, r13, r10)
			r13 = r9
			if (not K[31]) then
				r13 = 0
			end
			r9 = fma(r6, K[19], r15)
			r15 = fma(K[24], r16, r7)
			r7 = fma(r6, r13, r5)
			r5 = fma(K[32], r16, r9)
			r9 = (r15 * W[0][1])
			r13 = (r15 * W[1][1])
			r6 = (r15 * W[2][1])
			r14 = (r15 * W[9][1])
			r10 = fma(K[13], r16, r7)
			r7 = fma(r5, W[0][2], r9)
			r9 = fma(r5, W[1][2], r13)
			r13 = fma(r5, W[2][2], r6)
			r6 = (r15 * W[3][1])
			r16 = fma(r5, W[9][2], r14)
			r14 = fma(r10, W[0][3], r7)
			r7 = fma(r10, W[1][3], r9)
			r9 = fma(r10, W[2][3], r13)
			r13 = fma(r5, W[3][2], r6)
			r6 = fma(r10, W[9][3], r16)
			r16 = (r14 + W[0][4])
			r14 = (r7 + W[1][4])
			r7 = (r9 + W[2][4])
			r9 = fma(r10, W[3][3], r13)
			r13 = (r16 * W[7][1])
			r11 = (r16 * W[6][1])
			r16 = (r7 + 0.10000000149011612)
			r7 = (r9 + W[3][4])
			r9 = fma(r14, W[7][2], r13)
			r13 = fma(r14, W[6][2], r11)
			r11 = (r15 * W[11][1])
			r14 = (r15 * W[8][1])
			r15 = fma(r16, W[7][3], r9)
			r9 = fma(r16, W[6][3], r13)
			r16 = fma(r5, W[11][2], r11)
			r11 = fma(r5, W[8][2], r14)
			r5 = fma(r7, W[7][4], r15)
			r15 = fma(r7, W[6][4], r9)
			r9 = (1.0 / r5)
			r5 = fma(r10, W[11][3], r16)
			r16 = fma(r10, W[8][3], r11)
			r11 = (r6 + W[9][4])
			r6 = (r5 + W[11][4])
			r5 = (r16 + W[8][4])
			r16 = (r15 * r9)
			r9 = (r16 * r6)
			r3 = r5
			r4 = r11
			r1 = r9
			r2 = r6
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

